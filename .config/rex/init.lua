-- Rex for Mac: keep startup side-effect free; open layouts explicitly from the palette or leader keys.
local leader = 'ctrl+s>'

local layouts = {
   personal = {
      label = 'Personal',
      focus = 1,
      tabs = {
         { 'Dotfiles', '/Repos/dotfiles' },
         { 'VimWiki', '/Repos/vimwiki' },
         { 'neotest-dmctest', '/Repos/neotest-dmctest' },
         { 'neotest-ctest', '/Repos/neotest-ctest' },
         { 'contentdev-lsp', '/Repos/SSE/Tools/Compiler/contentdev-lsp' },
      },
   },
   development = {
      label = 'Development',
      focus = 2,
      tabs = {
         { 'Shell', '', 'fastfetch\n' },
         { 'SSE master', '/Repos/SSE/Dev' },
         { 'SSE helpjson', '/Repos/SSE-helpjson/Dev' },
         { 'SSEOnline', '/Repos/steuertipps_app' },
         { 'Content StP repo', '/Repos/Content/StP/repo' },
         { 'Content StP 32', '/Repos/Content/StP/32' },
         { 'Tools', '/Repos/SSE/Tools' },
         { 'Tools dmc', '/Repos/SSE/Tools_dmc/dmc' },
      },
   },
}

local function checked(result, err)
   if not result then
      error(err or 'Rex did not return a result', 0)
   end
   return result
end

local function open_layout(ctx, layout)
   if not ctx.client_id then
      error('Open this layout from a Rex client', 0)
   end

   local existing = checked(rex.call('session.list', {}))
   local session_id
   for _, session in ipairs(existing.sessions or {}) do
      if session.label == layout.label then
         if session_id then
            error('Multiple sessions named ' .. layout.label .. '; rename one before opening this layout', 0)
         end
         session_id = session.session_id
      end
   end

   if session_id then
      -- Do not reset focus, restart programs, or recreate tabs in an existing session.
      rex.client.queue('session.select', { session_id = session_id })
      return
   end

   local home = os.getenv('HOME')
   if not home or home == '' then
      error('HOME is required to open this layout', 0)
   end

   local windows = {}
   for _, tab in ipairs(layout.tabs) do
      windows[#windows + 1] = {
         window_label = tab[1],
         layout = rex.layout.block({
            flavor = 'com.superlogical.terminal.shell',
            options = {
               cwd = home .. tab[2],
               -- Start an interactive shell and leave it available after Neovim exits, like WezTerm.
               initial_input = tab[3] or 'nvim\n',
            },
         }),
      }
   end

   -- Create all tabs atomically: a failed block must not leave a half-built session behind.
   local created = checked(rex.call('session.create', { label = layout.label, initial_windows = windows }))
   rex.client.queue('session.select', {
      session_id = created.session_id,
      window_id = created.initial_windows[layout.focus].window_id,
   })
end

for name, layout in pairs(layouts) do
   rex.action({
      name = 'open_' .. name,
      title = 'Open ' .. layout.label .. ' Layout',
      category = 'Layouts',
      description = 'Reuse the named session, or create its WezTerm tabs and start their programs.',
      run = function(ctx)
         open_layout(ctx, layout)
      end,
   })
end
-- The Updates layout remains disabled, as in the WezTerm configuration.

rex.action({
   name = 'setup_wezterm_appearance',
   title = 'Apply WezTerm Appearance Basics',
   category = 'Settings',
   description = 'Set the font, dark appearance, and top toolbar. Import Gruvbox and adjust font size manually.',
   run = function()
      -- These are persistent client preferences, deliberately applied only on explicit request.
      rex.client.queue('client.setting.terminal.typography.font', { value = 'JetBrainsMono Nerd Font Propo' })
      rex.client.queue('client.setting.terminal.typography.style', { value = 'Medium' })
      rex.client.queue('client.setting.interface.appearance.scheme', { value = 'dark' })
      rex.client.queue('client.setting.interface.toolbar.layout', { value = 'above' })
      rex.client.queue('client.setting.interface.panes.headers', { value = 'hidden' })
   end,
})

rex.bind(leader .. 'p', 'open_personal')
rex.bind(leader .. 'd', 'open_development')
rex.bind(leader .. 'space', 'client.palette.toggle')
rex.bind(leader .. 'c', 'pane.copy_mode.enter')
rex.bind(leader .. 's', 'pane.split', { direction = 'down' })
rex.bind(leader .. 'v', 'pane.split', { direction = 'right' })
rex.bind(leader .. 'q', 'pane.close')
rex.bind(leader .. 'z', 'pane.zoom')
rex.bind(leader .. 'e', 'client.tab.rename')
rex.bind(leader .. 't', 'client.tab.new')
rex.bind(leader .. 'w', 'session.switch')
rex.bind('f11', 'client.window.fullscreen.toggle')
rex.unbind('alt+enter')

for _, key in ipairs({ 's', 'l', 'k' }) do
   rex.bind(leader .. 'ctrl+' .. key, 'pane.send_key', { key = 'ctrl+' .. key })
end

rex.bind('cmd+left', 'client.tab.previous')
rex.bind('cmd+right', 'client.tab.next')
rex.bind('ctrl+shift+left', 'client.tab.move', { direction = 'backward' })
rex.bind('ctrl+shift+right', 'client.tab.move', { direction = 'forward' })
rex.bind('cmd+up', 'session.next')
rex.bind('cmd+down', 'session.previous')

for index = 1, 9 do
   rex.bind(leader .. tostring(index), 'client.tab.goto', { index = index })
end

rex.mode('resize_pane', { exclusive = true })
rex.mode('move_tab', { exclusive = true })
rex.bind(leader .. 'ctrl+r', 'client.mode.enter', { name = 'resize_pane' })
rex.bind(leader .. 'm', 'client.mode.enter', { name = 'move_tab' })

for key, direction in pairs({ h = 'left', j = 'down', k = 'up', l = 'right' }) do
   -- Leave Ctrl+h/j/k/l to Neovim; Rex has no configured Smart-Splits bridge.
   rex.unbind('ctrl+' .. key)
   rex.bind(leader .. key, 'pane.focus', { direction = direction, wrap = false })
   -- Rex measures resize steps in percent, not WezTerm cells.
   rex.bind('alt+' .. key, 'pane.resize', { direction = direction, amount = 1 })
   rex.bind('resize_pane/' .. key, 'pane.resize', { direction = direction, amount = 1 })
   rex.bind('move_tab/' .. key, 'client.tab.move', {
      direction = (key == 'h' or key == 'j') and 'backward' or 'forward',
   })
end

for _, mode in ipairs({ 'resize_pane', 'move_tab' }) do
   rex.bind(mode .. '/escape', 'client.mode.exit')
   rex.bind(mode .. '/enter', 'client.mode.exit')
end

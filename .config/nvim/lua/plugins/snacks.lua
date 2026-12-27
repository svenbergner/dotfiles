--[===[
Snacks.nvim: A collection of small QoL plugins for Neovim
https://github.com/folke/snacks.nvim
--]===]

local file_opts = {
   hidden = true,
}

local config_path = {
   cwd = vim.fn.expand('$HOME') .. '/Repos/dotfiles/.config/nvim',
}

local buffers_opts = {
   sort_lastused = false,
   format = function(item, picker)
      local ret = Snacks.picker.format.buffer(item, picker)
      local diagnostics = vim.diagnostic.count(item.buf)
      local virtual_text = {}

      for severity, name in ipairs({ 'Error', 'Warn', 'Info', 'Hint' }) do
         local count = diagnostics[severity] or 0
         if count > 0 then
            virtual_text[#virtual_text + 1] = {
               picker.opts.icons.diagnostics[name] .. count .. ' ',
               'Diagnostic' .. name,
            }
         end
      end

      if #virtual_text > 0 then
         ret[#ret + 1] = {
            col = 0,
            virt_text = virtual_text,
            virt_text_pos = 'right_align',
            hl_mode = 'combine',
         }
      end

      return ret
   end,
}

local help_opts = {
   win = {
      input = {
         keys = {
            ['<return>'] = {
               'edit_vsplit',
               desc = 'Edit Vsplit',
               mode = { 'n', 'i' },
            },
         },
      },
   },
}

local marks_opts = {
   finder = 'vim_marks',
   format = 'file',
   global = true,
   ['local'] = true,
}

local noice_opts = {
   supports_live = true,
}

local zen_opts = {
   enter = true,
   fixbuf = false,
   minimal = false,
   width = 260,
   height = 0,
   backdrop = { transparent = false, blend = 1 },
   keys = { q = false },
   zindex = 40,
   wo = {
      winhighlight = 'NormalFloat:Normal',
   },
   w = {
      snacks_main = true,
   },
}

local indent_opts = {
   enabled = true,
   indent = {
      priority = 1,
      enabeled = true,
      only_scope = true,
      only_current = true,
      char = '▎',
      blank = '·',
      hl = {
         'SnacksIndent1',
         'SnacksIndent2',
         'SnacksIndent3',
         'SnacksIndent4',
         'SnacksIndent5',
         'SnacksIndent6',
         'SnacksIndent7',
         'SnacksIndent8',
      },
   },
   scope = {
      char = '▎',
   },
   blank = {
      char = '·',
      hl = 'SnacksIndentBlank', ---@type string | string[] hl group for blank spaces
   },
}

---@param name string Name of the plugin or 'Neovim'
---@param dir string
---@param file string Path relative to dir
---@return snacks.picker.Item
local function doc_item(name, dir, file)
   local filename = vim.fs.basename(file)
   return {
      text = name .. ' ' .. filename,
      name = name,
      filename = filename,
      title = name .. ': ' .. filename,
      file = vim.fs.joinpath(dir, file),
   }
end

---Find documents in the root and doc directories of all installed plugins, including plugins that are not loaded yet.
---@param names string[] Lowercase paths relative to the plugin directory, matched case-insensitively
---@return snacks.picker.Item[] items Sorted by plugin name, then by the order of names
local function find_plugin_docs(names)
   local plugins = require('lazy').plugins()
   table.sort(plugins, function(a, b)
      return a.name:lower() < b.name:lower()
   end)

   local items = {}
   for _, plugin in ipairs(plugins) do
      local found = {}
      for _, subdir in ipairs({ '', 'doc/' }) do
         for file in vim.fs.dir(vim.fs.joinpath(plugin.dir, subdir)) do
            found[(subdir .. file):lower()] = subdir .. file
         end
      end
      for _, name in ipairs(names) do
         if found[name] then
            items[#items + 1] = doc_item(plugin.name, plugin.dir, found[name])
         end
      end
   end
   return items
end

---Find the current news, the deprecations and the news of the previous release of Neovim.
---@return snacks.picker.Item[]
local function find_neovim_news()
   local version = vim.version()
   local previous_news = ('doc/news-%d.%d.txt'):format(version.major, version.minor - 1)

   local items = {}
   for _, file in ipairs({ 'doc/news.txt', 'doc/deprecated.txt', previous_news }) do
      if vim.uv.fs_stat(vim.fs.joinpath(vim.env.VIMRUNTIME, file)) then
         items[#items + 1] = doc_item('Neovim', vim.env.VIMRUNTIME, file)
      end
   end
   return items
end

---Fit the width of the current window to its longest line, limited to half of the screen width.
local function fit_width()
   local is_markdown = vim.bo.filetype == 'markdown'
   local width = 0
   for _, line in ipairs(vim.api.nvim_buf_get_lines(0, 0, -1, false)) do
      if is_markdown then
         line = line:gsub('%]%b()', ']') -- link targets are concealed
      end
      width = math.max(width, vim.fn.strdisplaywidth(line))
   end

   local win = vim.api.nvim_get_current_win()
   width = width + vim.fn.getwininfo(win)[1].textoff
   vim.api.nvim_win_resize(win, math.min(width, math.floor(vim.o.columns / 2)), vim.api.nvim_win_get_height(win))
end

---Open a document in a floating window or in a split of the current window.
---@param item snacks.picker.Item
---@param position? 'bottom'|'right' Open in a horizontal or vertical split instead of a floating window
local function open_doc(item, position)
   -- The mappings belong to the buffer and outlive the window, so they have to act on the current window.
   local function move_to(new_position)
      return function()
         local view = vim.fn.winsaveview()
         vim.cmd.close()
         open_doc(item, new_position)
         vim.fn.winrestview(view)
      end
   end

   local win = Snacks.win({
      file = item.file,
      position = position or 'float',
      relative = position and 'win' or 'editor',
      width = position and 0.5 or 100,
      height = position and 0.5 or 0.8,
      border = 'rounded',
      footer_keys = true,
      keys = {
         q = {
            'q',
            function()
               vim.cmd.close()
            end,
            desc = 'Close',
         },
         s = { 's', move_to('bottom'), desc = 'Horizontal split' },
         v = { 'v', move_to('right'), desc = 'Vertical split' },
      },
      wo = {
         spell = false,
         wrap = false,
         signcolumn = 'yes',
         statuscolumn = ' ',
         conceallevel = 3,
      },
   })
   if not position then
      win:set_title(item.title, 'center')
   elseif position == 'right' then
      fit_width()
   end
end

---Open a single document directly, otherwise select it in a picker with preview.
---@param title string
---@param items snacks.picker.Item[]
local function pick_doc(title, items)
   if #items == 0 then
      Snacks.notify.warn('No documents found for ' .. title)
      return
   end
   if #items == 1 then
      open_doc(items[1])
      return
   end

   Snacks.picker.pick({
      title = title,
      items = items,
      format = function(item)
         return {
            { item.name },
            { ' ' },
            { item.filename, 'SnacksPickerDir' },
         }
      end,
      preview = 'file',
      -- Also called by the default picker mappings <C-s> (split) and <C-v> (vsplit)
      confirm = function(picker, item, action)
         local position = ({ split = 'bottom', vsplit = 'right' })[action and action.cmd]
         picker:close()
         if item then
            vim.schedule(function()
               open_doc(item, position)
            end)
         end
      end,
   })
end

local function show_news()
   local items = find_neovim_news()
   vim.list_extend(items, find_plugin_docs({ 'doc/news.txt', 'news.md', 'changelog.md' }))
   pick_doc('News', items)
end

local function show_readmes()
   pick_doc('Plugin READMEs', find_plugin_docs({ 'readme.md', 'readme.markdown' }))
end

return {
   'folke/snacks.nvim',
   priority = 1000,
   lazy = false,
   ---@class snacks.Config
   opts = {
      bigfile = { enabled = true },
      bufdelete = { enabled = true },
      dim = { enabled = true },
      git = { enabled = true },
      gitbrowse = { enabled = true },
      image = { enabled = true },
      indent = indent_opts,
      input = { enabled = true },
      lazygit = { enabled = true },
      notify = { enabled = true },
      notifier = { enabled = true },
      picker = {
         enabled = true,
         win = {
            input = {
               keys = {
                  ['<a-s>'] = { 'flash', mode = { 'n', 'i' } },
                  ['<s>'] = { 'flash' },
               },
            },
         },
         actions = {
            flash = function(picker)
               require('flash').jump({
                  pattern = '^',
                  label = { after = { 0, 0 } },
                  search = {
                     mode = 'search',
                     exclude = {
                        function(win)
                           return vim.bo[vim.api.nvim_win_get_buf(win)].filetype ~= 'snacks_picker_list'
                        end,
                     },
                  },
                  action = function(match)
                     local idx = picker.list:row2idx(match.pos[1])
                     picker.list:_move(idx, true, true)
                  end,
               })
            end,
         },
         layout = {
            preset = 'telescope',
            reverse = false,
         },
         matcher = {
            frecency = true,
         },
      },
      quickfile = { enabled = true },
      rename = { enabled = true },
      scope = { enabled = true },
      scroll = { enabled = true },
      statuscolumn = {
         enabled = true,
         left = { 'mark', 'sign' }, -- Priority of signs on the left (high to low)
         right = { 'fold', 'git' }, -- Priority of signs on the right (high to low)
         folds = {
            open = true, -- show open fold icons
            git_hl = true, -- Use Git Signs hl for fold icons
         },
         git = {
            -- patterns to match Git signs
            patterns = { 'GitSign', 'MiniDiffSign' },
         },
         refresh = 50, -- refresh at most every 50 milliseconds
      },
      terminal = { enabled = true },
      toggle = { enabled = true },
      words = { enabled = true },
      zen = { enabled = true },
   },

   keys = {
      {
         '<leader>.',
         function()
            Snacks.scratch()
         end,
         desc = 'Toggle Scratch Buffer',
      },
      {
         '<leader>S',
         function()
            Snacks.scratch.select()
         end,
         desc = '[S]elect Scratch Buffer',
      },
      {
         '<leader>nh',
         function()
            Snacks.notifier.show_history()
         end,
         desc = 'Notification History',
      },
      {
         '<leader>bd',
         function()
            Snacks.bufdelete()
         end,
         desc = 'Delete Buffer',
      },
      {
         '<leader>:',
         function()
            Snacks.picker.command_history()
         end,
         desc = '[p] Show command history',
      },
      {
         '<leader>h',
         function()
            Snacks.notifier.hide()
         end,
         desc = '[h]ide all notifications',
      },
      {
         '<leader>zm',
         function()
            Snacks.zen(zen_opts)
         end,
         desc = 'Toggle [z]en [m]ode',
      },
      {
         '<leader>zz',
         function()
            Snacks.zen.zoom()
         end,
         desc = '[z]oom [z]en',
      },
      -- Picker
      {
         '<leader>fp',
         function()
            Snacks.picker.pickers()
         end,
         desc = '[f]ind [p]ickers',
      },
      {
         '<leader>fa',
         function()
            Snacks.picker.autocmds()
         end,
         desc = '[f]ind [a]utocommands',
      },
      {
         '<leader>fb',
         function()
            Snacks.picker.buffers(buffers_opts)
         end,
         desc = '[f]ind [b]uffers',
      },
      {
         '<leader>fc',
         function()
            Snacks.picker.files(config_path)
         end,
         desc = '[f]ind [c]onfig files',
      },
      {
         '<leader>fC',
         function()
            Snacks.picker.colorschemes()
         end,
         desc = '[f]ind [C]olorschemes',
      },
      {
         '<leader>fd',
         function()
            Snacks.picker.diagnostics()
         end,
         desc = '[f]ind [d]iagnostics',
      },
      {
         '<leader>fD',
         function()
            Snacks.picker.diagnostics_buffer()
         end,
         desc = '[f]ind all [d]iagnostics of git repo',
      },
      {
         '<leader>fe',
         function()
            Snacks.picker.explorer()
         end,
         desc = '[f]ind [e]xplorer',
      },
      {
         '<leader>ff',
         function()
            Snacks.picker.files(file_opts)
         end,
         desc = '[f]ind [f]iles',
      },
      {
         '<leader>fF',
         function()
            Snacks.picker.smart()
         end,
         desc = '[f]ind [F]iles smart',
      },
      {
         '<leader>fg',
         function()
            Snacks.picker.grep(file_opts)
         end,
         desc = '[f]ind [g]rep',
      },
      {
         '<leader>fG',
         function()
            Snacks.picker.grep_buffers()
         end,
         desc = '[f]ind [G]rep in open buffers',
      },
      {
         '<leader>fw',
         function()
            Snacks.picker.grep_word(file_opts)
         end,
         desc = '[f]ind [w]ord under cursor',
      },
      {
         '<leader>fh',
         function()
            Snacks.picker.help(help_opts)
         end,
         desc = '[f]ind [h]elp',
      },
      {
         '<leader>fH',
         function()
            Snacks.picker.highlights()
         end,
         desc = '[f]ind [H]ighlights',
      },
      {
         '<leader>fj',
         function()
            Snacks.picker.jumps()
         end,
         desc = '[f]ind [j]umps',
      },
      {
         '<leader>fk',
         function()
            Snacks.picker.keymaps()
         end,
         desc = '[f]ind [k]eymaps',
      },
      {
         '<leader>fl',
         function()
            Snacks.picker.lazy()
         end,
         desc = '[f]ind [l]azy plugins specs',
      },
      {
         '<leader>/',
         function()
            Snacks.picker.lines()
         end,
         desc = '[/] fuzzy search in buffer',
      },
      {
         '<leader>fm',
         function()
            Snacks.picker.marks(marks_opts)
         end,
         desc = '[f]ind [m]arks',
      },
      {
         '<leader>fn',
         function()
            Snacks.picker.pick('noice', noice_opts)
         end,
         desc = '[f]ind [n]oice messages',
      },
      {
         '<leader>fo',
         function()
            Snacks.picker.recent()
         end,
         desc = '[f]ind [o]ld files',
      },
      {
         '<leader>fr',
         function()
            Snacks.picker.resume()
         end,
         desc = '[f]ind [r]esume last search',
      },
      {
         '<leader>fR',
         function()
            Snacks.picker.registers()
         end,
         desc = '[f]ind [r]egisters',
      },
      {
         '<leader>ft',
         function()
            Snacks.picker.pick('todo_comments')
         end,
         desc = '[f]ind [t]odos',
      },
      {
         '<leader>fT',
         function()
            Snacks.picker.treesitter()
         end,
         desc = '[f]ind [T]reesitter',
      },
      {
         '<leader>fu',
         function()
            Snacks.picker.undo()
         end,
         desc = '[f]ind [u]ndo history',
      },
      {
         '<leader>fz',
         function()
            Snacks.picker.zoxide()
         end,
         desc = '[f]ind [z]oxide',
      },
      {
         '<leader>fi',
         function()
            Snacks.picker.icons()
         end,
         desc = '[f]ind [i]cons',
      },
      {
         '<leader>z=',
         function()
            Snacks.picker.spelling()
         end,
         desc = 'Show spellings',
      },
      -- Show latest Neovim and plugin News
      {
         '<leader>NN',
         show_news,
         desc = '[N]eovim and plugin [N]ews',
      },
      -- Show READMEs of the installed plugins
      {
         '<leader>NR',
         show_readmes,
         desc = '[N]eovim plugin [R]EADMEs',
      },
      -- LSP
      {
         'gC',
         function()
            Snacks.picker.lsp_config()
         end,
         desc = 'LSP: [g]oto [C]onfig',
      },
      {
         'gD',
         function()
            Snacks.picker.lsp_declarations()
         end,
         desc = 'LSP: [g]oto [D]eclaration',
      },
      {
         'gd',
         function()
            Snacks.picker.lsp_definitions({
               include_current = vim.tbl_contains(require('contentdev').filetypes, vim.bo.filetype),
            })
         end,
         desc = 'LSP: [g]oto [d]efinition',
      },
      {
         'gri',
         function()
            Snacks.picker.lsp_implementations()
         end,
         desc = 'LSP: [G]oto [i]mplementation',
      },
      {
         'grr',
         function()
            Snacks.picker.lsp_references()
         end,
         desc = 'LSP: [g]oto [r]eferences',
         nowait = true,
      },
      {
         'gt',
         function()
            Snacks.picker.lsp_type_definitions()
         end,
         desc = 'LSP: [g]oto [t]ype Definition',
      },
      {
         '<leader>fs',
         function()
            Snacks.picker.lsp_symbols()
         end,
         desc = 'LSP: [f]ind [s]ymbols in current file',
      },
      {
         '<leader>fS',
         function()
            Snacks.picker.lsp_workspace_symbols()
         end,
         desc = 'LSP: [f]ind [S]ymbols in workspace ',
      },
      -- git / lazygit
      -- { "<leader>gB", function() Snacks.picker.git_branches() end,          desc = "show [g]it [B]ranches" },
      {
         '<leader>gC',
         function()
            Snacks.lazygit.log()
         end,
         desc = 'lazy[g]it [C]ommits',
      },
      {
         '<leader>gd',
         function()
            Snacks.picker.git_diff()
         end,
         desc = '[g]it [d]iff (Hunks)',
      },
      {
         '<leader>gf',
         function()
            Snacks.lazygit.log_file()
         end,
         desc = 'lazy[g]it current [f]ile log',
      },
      {
         '<leader>gg',
         function()
            vim.cmd('wa')
            Snacks.lazygit()
         end,
         desc = 'lazy[g]it',
      },
      -- GitHub PRs and Issues (requires GitHub CLI)
      -- { "<leader>gi", function() Snacks.picker.gh_issue() end,                  desc = "GitHub Issues (open)" },
      -- { "<leader>gI", function() Snacks.picker.gh_issue({ state = "all" }) end, desc = "GitHub Issues (all)" },
      -- { "<leader>gP", function() Snacks.picker.gh_pr() end,                     desc = "GitHub [P]ull Requests (open)" },
      -- { "<leader>gP", function() Snacks.picker.gh_pr({ state = "all" }) end,    desc = "GitHub Pull Requests (all)" },

      {
         '<leader>gl',
         function()
            Snacks.picker.git_log_line()
         end,
         desc = '[g]it [L]og current line',
      },
      -- { '<leader>gs', function() Snacks.picker.git_status() end,   desc = '[g]it [s]tatus' },
      {
         '<leader>gL',
         function()
            Snacks.picker.git_log()
         end,
         desc = 'search all [g]it [L]ogs',
      },
      {
         '<leader>gx',
         function()
            Snacks.gitbrowse()
         end,
         desc = 'open [g]it repo in e[x]tern browser',
      },
   },
   init = function()
      vim.api.nvim_create_autocmd('User', {
         pattern = 'VeryLazy',
         callback = function()
            -- Setup some globals for debugging (lazy-loaded)
            _G.dd = function(...)
               Snacks.debug.inspect(...)
            end
            _G.bt = function()
               Snacks.debug.backtrace()
            end
            vim.print = _G.dd -- Override print to use snacks for `:=` command

            -- Create some toggle mappings
            Snacks.toggle.animate():map('<leader>Ta')
            Snacks.toggle.diagnostics():map('<leader>Td')
            Snacks.toggle.dim():map('<leader>TD')
            Snacks.toggle.indent():map('<leader>Tg')
            Snacks.toggle.inlay_hints():map('<leader>Th')
            Snacks.toggle.line_number():map('<leader>TL')
            Snacks.toggle
               .option('background', { off = 'light', on = 'dark', name = 'Dark Background' })
               :map('<leader>Tb')
            Snacks.toggle
               .option('conceallevel', { off = 0, on = vim.o.conceallevel > 0 and vim.o.conceallevel or 2 })
               :map('<leader>Tc')
            Snacks.toggle.option('relativenumber', { name = 'Relative Number' }):map('<leader>Tl')
            Snacks.toggle.option('spell', { name = 'Spelling' }):map('<leader>Ts')
            Snacks.toggle.option('wrap', { name = 'Wrap' }):map('<leader>Tw')
            -- Snacks.toggle.test():map("<leader>TT")
            Snacks.toggle.treesitter():map('<leader>Tt')
            Snacks.toggle.scroll():map('<leader>TS')
            Snacks.toggle.words():map('<leader>TW')
            Snacks.toggle.zen():map('<leader>Tz')
            Snacks.toggle.zoom():map('<leader>TZ')
         end,
      })
   end,
}

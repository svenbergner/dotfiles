# My Neovim Config

*IMPORTANT:* This is my personal neovim config and is in no way intended to be
used by someone else without knowing what it does. 
It is a collection of plugins and settings that I like to use. Take it as an
inspiration or a starting point for your own config.
**Use at your own risk!**

The config is written in lua. External packages are getting installed and updated
using the lazy.nvim package manager.

LSP servers managed by mason. You can open mason with <leader>mm.

# Recommended Youtube Videos

## Kickstarter
- [The Only Video You Need to Get Started with Neovim](https://www.youtube.com/watch?v=m8C0Cq9Uv9o)

## The starting point: init.lua

It's the main entry point of the config. It sets up the package manager and
requires the other lua files (autocmds, globals, keymaps and options) in the 
config folder.

## File type detection

In the subfolder `ftdetect` there are some files to detect the file type of some
files that are not detected by default.

- Treat files ending with aavdrm as dosini files to get proper syntax highlighting.
- Set explicitly *.pri and *.pro files to qmake syntax.
- Set explicitly *.yaml and *.yml files to filetype yaml.

## lua

### Plugins Folder

Each plugin has a header comment with a link to the github repo and a short 
description of what it does and how to use it.
To open a link just put the cursor over the link and press `gx` to open it in 
your system browser.
 
## Spellchecking

The folder spell contains spell checking files for the German language.

## Syntax Highlighting

The folder syntax contains a vimscript file which adds syntax highlighting for
Qt qmake files.

## ContentDev product keys

Use `:ContentDevProductKeys` or `<leader>Ck` (Space, Shift+C, k) to open
`~/Repos/Content/StP/32/Doku/Arbeitsumgebung/ProductKeys.txt` in a read-only popup.
Switch lists directly in the popup with `1` for StP, `2` for NK, or `3` for EP.
The title shows the active product. NK and EP lists are discovered recursively
as `ProductKeys.txt` under `~/Repos/Content/NK` and `~/Repos/Content/EP`.
When multiple files are found, the list in the highest numbered version folder
directly below the product root opens automatically (for example, `10` over `9`).
Missing or unreadable lists produce a notification without replacing the current list;
the popup still opens if the initial StP list is unavailable.

Move the cursor onto a product key and press `y` to copy only that key to the
system clipboard (`+` register). Letters, digits, hyphens, and underscores form
a single token; surrounding quotes, separators, and whitespace are not copied.
Normal navigation and search work in the popup. Press `q` or `Esc` to close it.

The popup uses an unlisted scratch buffer without swap or undo history and
wipes it when closed. Keys are not included in notifications. Copying requires
a working Neovim clipboard provider (for example, `pbcopy` on macOS).

## Remote document opening

The `remote_open` Lua module allows an external program to select a running
Neovim instance by project directory and open a document at a source position.
It is loaded from `init.lua` and activates only when `WEZTERM_PANE` is present.
Other Neovim sessions keep their normal startup behavior.

During startup the module records the normalized initial working directory,
WezTerm pane ID, WezTerm GUI socket, and a focus timestamp. It starts a unique
Neovim RPC Unix socket below `stdpath('cache')/remote-open`. `FocusGained`
updates the timestamp, while `VimLeavePre` stops the server and removes its
socket.

The module exposes two functions to trusted local RPC clients:

- `info()` returns the project root, pane ID, WezTerm socket, focus timestamp,
  and protocol version used for instance selection.
- `open(payload)` decodes a Base64-encoded JSON payload, validates the existing
  file and positive position, uses `:drop` to reuse an existing buffer where
  possible, and moves the cursor.

The cache directory is created with user-only permissions. Encoding the payload
and using Neovim's structured command API avoids constructing Ex commands from
the document path.

The companion `~/scripts/nvim-open` command discovers these sockets, ignores and
removes unreachable entries, chooses the longest matching project root, and
focuses the registered pane after a successful RPC call. User-facing setup,
examples, Qt integration, and troubleshooting are documented in the
[main README](../../README.md#nvim-open).

The SonarLint plugin configuration registers a handler for the language
server's `sonarlint/showIssue` notification. It converts the SonarQube file URI
and source range to `nvim-open` arguments so that SonarQube's **Open in IDE**
button opens and focuses the matching Neovim instance. Each instance registers
with its project path beginning at the `Repos` directory, for example
`Repos/SSE/Dev`.
Connected Mode is enabled only for `~/Repos/SSE/Dev`; all other projects use
SonarLint's local analysis.

Press `<leader>cq` in a SonarLint-enabled buffer to open the SonarQube issue on
the current line. If there is no server issue on that line, the bound project's
dashboard is opened instead. Resolving SonarLint's internal issue ID to the
server issue uses a read-only Web API request and requires `curl` and
`SONAR_TOKEN`.

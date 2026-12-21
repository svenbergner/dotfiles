# dotfiles

<!--toc:start-->
- [dotfiles](#dotfiles)
  - [Active used configs](#active-used-configs)
    - [Neovim lua config](#neovim-lua-config)
    - [lazygit](#lazygit)
    - [wezterm](#wezterm)
    - [Rex](#rex)
    - [eza](#eza)
    - [zoxide](#zoxide)
    - [delta](#delta)
    - [bat](#bat)
    - [stow](#stow)
  - [Colors](#colors)
  - [Scripts](#scripts)
    - [cht.sh](#chtsh)
    - [macos-disable-ctrl-f7](#macos-disable-ctrl-f7)
    - [nvim-open](#nvim-open)
  - [Fallback config](#fallback-config)
    - [vimrc](#vimrc)
<!--toc:end-->

My config files

## Active used configs

### Neovim lua config
After using several IDEs and Vim I ended up using Neovim as my PDE (Personal Development Environment.)
[Neovim Readme](.config/nvim/README.md)

On macOS, the `Ctrl+F7` keyboard navigation shortcut can also intercept
`Ctrl+Shift+F7`, which opens the CMake preset and target picker in Normal mode
(`:RunCMakeBuildWithTarget`). On a new Mac, [disable the system shortcut](#macos-disable-ctrl-f7).

In Neovim's command line, `Tab` / `Shift+Tab` cycle through completion candidates.
`Return` accepts an explicitly selected candidate and executes the command immediately.
Without a selection, it executes a valid command as typed, preserving native abbreviations
such as `:w` (`:write`) and `:wa` (`:wall`). If the command is not yet valid, it accepts
the first completion candidate and executes it instead.
The right arrow accepts a candidate without executing.
With the completion menu open, `Space` accepts the candidate and appends a space;
without the menu, it inserts a normal space. Without an active completion,
`Return` executes the command and `Right` moves the cursor as usual.

### lazygit
My preferred way to deal with my git repos. I even have a neovim plugin to have it all the time right at my
fingertips.
Lazygit is integrated into my neovim config using snacks.nvim and I use it as a git client.
[lazygit config](./config/lazygit/config.yml)
On MacOS is the config located at '~/Library/Application Support/lazygit/config.yml'

```bash
ln -s ~/Repos/dotfiles/.config/lazygit/config.yml ~/Library/Application Support/lazygit/config.yml
```

### wezterm
After using a bunch of terminal emulators and multiplexers I'm currently using wezterm.
Following points were my reason to switch:
 - configuration is written in lua. Same as neovim.
 - highly customizable using lua
 - no need to use a multiplexer
 - supports kitty image protocol
 - fast and lightweight

`Ctrl+h/j/k/l` moves between Neovim windows and WezTerm panes. Smart-Splits v3
needs its WezTerm backend in both Neovim and WezTerm. After updating the dotfiles,
restart WezTerm and Neovim so both plugins load. If navigation does not cross a
pane boundary, run `:checkhealth smart-splits` in Neovim.

### Rex

[The Rex configuration](.config/rex/init.lua) ports the supported parts of the
WezTerm setup to Rex for Mac. Validated with Rex app 1.0.1-preview.2 and server
CLI 1.0.2-preview.2; WezTerm remains unchanged.

Install Rex separately from [the official site](https://www.superlogical.com/rex/).
The layouts require the existing repositories below `~/Repos`, `nvim`, and
`fastfetch`; the commands and JetBrainsMono Nerd Font are already in the Brewfile.
Link the configuration using the [Stow workflow](#stow), checking conflicts first
with `stow --simulate --verbose .`. Rex reads `~/.config/rex/init.lua` by default;
`XDG_CONFIG_HOME` or `REX_CONFIG` can override that location.

Validate from the repository root without changing the running configuration:

```bash
rex --autostart=false config check .config/rex/init.lua --json
```

If `rex` is not on `PATH`, the current beta bundles it at
`/Applications/Rex Beta.app/Contents/Helpers/Rex Server.rex/Contents/MacOS/rex`.
After linking and checking, explicitly activate it with
`rex --autostart=false config reload`. Rex does not watch the file for changes.
Loading/reloading only registers bindings and actions: it does not open sessions
or launch programs.

`Leader` below means press `Ctrl+s`, release it, then press the listed key.
`Esc` cancels a pending sequence; WezTerm's 1000 ms leader timeout is not configured.

| Keys | Action |
| --- | --- |
| Leader `p` / `d` | Open Personal / Development layout |
| Leader `Space` | Command palette |
| Leader `w` | Session switcher |
| Leader `c` | Rex copy mode (native selection/copy bindings) |
| Leader `s` / `v` | Split below / right |
| Leader `q` / `z` | Close / zoom pane |
| Leader `h/j/k/l` | Focus pane left/down/up/right |
| `Alt+h/j/k/l` | Resize pane by 1 percent |
| Leader `Ctrl+r` | Resize mode: `h/j/k/l`, then `Esc` or `Enter` to exit |
| Leader `m` | Move-tab mode: `h/j` backward, `k/l` forward; `Esc` or `Enter` to exit |
| Leader `t` / `e` | New / rename tab |
| Leader `1`–`9` | Select tab by 1-based index |
| `Cmd+Left/Right` | Previous / next tab |
| `Ctrl+Shift+Left/Right` | Move tab backward / forward |
| `Cmd+Up/Down` | Next / previous session |
| `F11` | Toggle fullscreen (`Alt+Enter` is unbound) |
| Leader `Ctrl+s`, `Ctrl+l`, or `Ctrl+k` | Send that control key to the terminal |

The palette actions **Open Personal Layout** and **Open Development Layout**
reuse an existing session with the matching label without resetting tabs, focus,
or programs. Duplicate labels produce an error rather than choosing arbitrarily.
For a new session, Personal creates the five WezTerm tabs and focuses Dotfiles;
Development creates its eight tabs and focuses SSE master. Each tab contains one
shell pane. The original working directories are retained; all tabs start `nvim`
except Development's Shell tab, which runs `fastfetch`. Updates stays disabled.
Session creation is atomic: a failed tab does not leave a partial session.

For appearance, explicitly run **Apply WezTerm Appearance Basics** in the palette.
It persistently sets JetBrainsMono Nerd Font Propo Medium, dark appearance, a top
toolbar, and hidden pane headers. Nothing changes visually just by loading the
file. Import `GruvboxDark.itermcolors` through Rex's theme settings and select it
manually; also adjust font size/line height and pane padding there. WezTerm's font
scale of 1.2 has no direct size equivalent here.

#### Backgrounds

Rex app 1.0.1-preview.2 exposes no background-image setting in its client action
catalog, and the documented Lua API provides none. The WezTerm backgrounds
(`OnoSendaiCyberspace7.jpg` at half size in the top-right corner and the alternative
`Matrix-Wallpaper.gif`, both with brightness 0.3) therefore cannot currently be
ported through the supported configuration API. Image placement, layering, GIF
playback, and the background toggle remain WezTerm-only; no nonfunctional Rex
bindings or duplicate image files are added.

The [Mac settings reference](https://www.superlogical.com/rex/docs/reference/mac-settings#override-window-appearance)
describes transparency, blur, saturation, and brightness of the **desktop behind
the window**, not a terminal background image. Those controls are not an equivalent
replacement. `rex.set` currently configures resume rules, not arbitrary Ghostty
or appearance options.

Differences intentionally left out of this port:

- No Smart-Splits bridge: `Ctrl+h/j/k/l` is left to Neovim; use Leader navigation
  to cross Rex panes. Resize steps are percentages rather than WezTerm cells.
- Custom tab titles/status rendering, background images/toggling, inactive-pane
  dimming, borders, bells, scrollback limits, FPS, and graphics settings are not
  reproduced by this file.
- Pane rotation, screen-filling window sizing, and emulator-specific window
  resizing (`Leader+R/f/r/b/B` in WezTerm) are not mapped. Close confirmation and
  copy-mode details follow Rex behavior rather than emulating WezTerm.
- `scripts/nvim-open` and SonarQube's **Open in IDE** still depend on WezTerm;
  this port does not replace that integration or its workspace-switch event.
- Session actions use the server's `HOME`; the personal layouts target a local
  Mac server, not arbitrary remote hosts or Windows paths.

### eza
A modern replacement for the ls command. It is written in rust and has a lot of features.
I use it as my default ls command. 

### zoxide
A smarter cd command with memory. It is written in rust and I use it as a in-place replacement cd command.

### delta
A viewer for git and diff output. I use it as my default git diff viewer.

### bat
A cat clone with syntax highlighting and git integration. I use it as my default cat command.

### stow
I use stow to manage my dotfiles. It is a symlink farm manager. I reorganized my dotfiles to use stow.
Youtube Video
https://youtu.be/y6XCebnB9gs?si=cisaCuaYR3tC28Qm

Usage: 
```bash
cd ~/Repos/dotfiles/
stow .
```

## Colors

My preferred colorscheme is **gruvbox dark**. Therefore I have the colors as iTerm colors and in a simply json format.
I use these colors in my wezterm statusbar, lazygit, bat, delta and neovim.

## Scripts

### cht.sh

This script can be used to look up information from the cht.sh website.

### macos-disable-ctrl-f7

Close System Settings and run this once from the repository root as your usual user:

```sh
./scripts/macos-disable-ctrl-f7
```

The script disables the macOS `Ctrl+F7` shortcut (`AppleSymbolicHotKeys` entry `13`)
and skips it if already disabled or reassigned. If the change does not take effect
immediately, log out and back in.

To do this manually, open **System Settings → Keyboard → Keyboard Shortcuts → Keyboard**
and uncheck `⌃F7`. Check it again to restore the shortcut.

To verify, run `:echo keytrans(getcharstr())` in Neovim, then press `Ctrl+Shift+F7`.
Both `<F43>` and `<C-S-F7>` are mapped to the CMake picker.

### nvim-open

`nvim-open` opens an existing document in the matching running Neovim instance,
moves the cursor to a requested line and column, switches to the pane's WezTerm
workspace, and focuses the pane that contains that instance. It is intended for
integrations with desktop tools that know a document path and source position.

The Neovim SonarLint configuration also uses this command for SonarQube's
**Open in IDE** button. The project must be open in a remote-enabled Neovim
instance and bound to the same SonarQube project in Connected Mode. Restart
Neovim after installing or updating the configuration so that the custom
`sonarlint/showIssue` handler is registered.
SonarQube identifies each running Neovim instance by its project path beginning
at the `Repos` directory, for example `Repos/SSE/Dev`.
Connected Mode is enabled only for `~/Repos/SSE/Dev`; SonarLint analyzes all
other projects in local mode.

If **Open in IDE** does nothing, restart the Neovim instance. SonarLint handles
these requests one at a time, so one request to SonarQube that hangs blocks all
the ones after it. The configuration limits each HTTP response to two minutes
so the queue clears without a restart.

Within a SonarLint-enabled buffer, `<leader>cq` opens the SonarQube issue on the
current line or falls back to the bound project's dashboard.

#### Requirements and installation

The integration is designed for local Neovim instances running in WezTerm on
macOS. It requires `nvim`, `wezterm`, `jq`, and `curl`; all four are included in
the Brewfile. Install the dotfiles links and restart the relevant Neovim
instances:

```bash
cd ~/Repos/dotfiles
stow .
```

Stow exposes the executable as `~/scripts/nvim-open`. A desktop application
should use the absolute path because applications launched by macOS do not
necessarily inherit the interactive shell's `PATH`.

#### Command-line usage

```text
nvim-open <file> <line> [column]
```

Line and column are 1-based; the column defaults to `1`:

```bash
~/scripts/nvim-open ~/Repos/example/src/main.cpp 42
~/scripts/nvim-open ~/Repos/example/src/main.cpp 42 7
```

The document must already exist. The command never starts a new Neovim
instance. On success it exits with status `0`. Invalid arguments, no matching
instance, RPC failures, and WezTerm focus failures are written to standard error
and return a non-zero status. Run `nvim-open --help` for a short reference.

Each Neovim instance treats its startup directory as its project root. The
dispatcher selects the longest root that contains the requested document, so a
nested project wins over its parent project. If several instances use the same
root, the currently focused matching WezTerm pane wins; otherwise the Neovim
instance most recently receiving focus is used.

#### Calling it from Qt

Use `QProcess::start()` with a program and a `QStringList`, not `system()`,
`startCommand()`, or a manually quoted command string. This preserves paths with
spaces and other special characters as a single argument and provides stderr
and the exit status asynchronously.

The following example assumes that `showEditorError()` displays a non-modal
toast or status message:

```cpp
#include <QDir>
#include <QProcess>
#include <QTimer>

void EditorBridge::openDocument(const QString& file, int line, int column)
{
    auto* process = new QProcess(this);
    auto* timeout = new QTimer(process);
    timeout->setSingleShot(true);

    process->setProgram(QDir::home().filePath("scripts/nvim-open"));
    process->setArguments({
        file,
        QString::number(line),
        QString::number(column),
    });

    connect(timeout, &QTimer::timeout, process, [process]() {
        process->setProperty("nvimOpenTimedOut", true);
        process->terminate();
        QTimer::singleShot(500, process, [process]() {
            if (process->state() != QProcess::NotRunning)
                process->kill();
        });
    });

    connect(process, &QProcess::errorOccurred, this,
            [this, process, timeout](QProcess::ProcessError error) {
        if (error != QProcess::FailedToStart)
            return;

        timeout->stop();
        showEditorError(tr("Could not start Neovim integration: %1")
                            .arg(process->errorString()));
        process->deleteLater();
    });

    connect(process,
            qOverload<int, QProcess::ExitStatus>(&QProcess::finished), this,
            [this, process, timeout](int exitCode,
                                     QProcess::ExitStatus exitStatus) {
        timeout->stop();
        const bool timedOut = process->property("nvimOpenTimedOut").toBool();
        if (timedOut) {
            showEditorError(tr("Opening the document in Neovim timed out."));
        } else if (exitStatus != QProcess::NormalExit || exitCode != 0) {
            QString message = QString::fromUtf8(process->readAllStandardError()).trimmed();
            if (message.isEmpty())
                message = tr("Could not open the document in Neovim.");
            showEditorError(message);
        }
        process->deleteLater();
    });

    process->start();
    timeout->start(5000);
}
```

If column information is unavailable, pass `1` or omit the third argument when
constructing the argument list.

#### Troubleshooting

- **No remote-enabled Neovim instances:** run `stow .`, restart Neovim inside
  WezTerm, and verify that `~/.cache/nvim/remote-open` contains a socket.
- **No matching instance:** ensure the document is located below the directory
  from which the intended Neovim instance was started. A later `:cd` does not
  change that registered root.
- **The helper cannot be started:** verify that `~/scripts/nvim-open` exists and
  is executable. Use its absolute path from a desktop application.
- **The file opens but WezTerm is not focused:** ensure the instance is local,
  its original WezTerm GUI is still running, and `wezterm cli list` succeeds.
- **Stale sockets after a crash:** the next invocation probes and removes
  unreachable sockets automatically.

For tests or non-standard installations, dependency paths can be overridden
with `NVIM_OPEN_NVIM`, `NVIM_OPEN_WEZTERM`, `NVIM_OPEN_JQ`, and
`NVIM_OPEN_OPEN`. `NVIM_OPEN_SOCKET_DIR` overrides the registry directory.
The Neovim-side implementation is described in
[the Neovim configuration README](.config/nvim/README.md#remote-document-opening).

## Fallback config

### vimrc
I stripped down my .vimrc to a minimal one-file configuration without any external
dependencies. No package manager is used. So it can easily be copied to any
machine and I have a really good base to work with within seconds.

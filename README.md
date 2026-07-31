# herdr claude-launcher

A tiny [herdr](https://herdr.dev) plugin that opens a new tab with [Claude Code](https://code.claude.com) already running, like the "New Claude Code terminal" button in the JetBrains IDEs. One keypress, and the tab starts directly in Claude Code: no shell prompt flashing by, no `claude` command being typed on screen.

The new tab opens in the focused workspace and inherits the focused pane's working directory, so Claude Code starts wherever you currently are.

## Requirements

- herdr >= 0.7.0
- `jq` on your PATH (preinstalled on macOS)
- the `claude` CLI on your login shell's PATH
- `/bin/zsh` (default on macOS; on Linux, edit the `[[panes]]` command in `herdr-plugin.toml` to your shell)

## Install

```sh
herdr plugin install lucasleon2107/herdr-claude-launcher
```

Or for local development:

```sh
git clone https://github.com/lucasleon2107/herdr-claude-launcher
herdr plugin link ./herdr-claude-launcher
```

## Keybinding

herdr 0.7.x plugin manifests cannot register keybindings, so add one to `~/.config/herdr/config.toml` yourself:

```toml
[[keys.command]]
key = "prefix+shift+c"
type = "plugin_action"
command = "claude-launcher.new-tab"
description = "new Claude Code tab"
```

Then apply it to the running server (keybindings live in the herdr server, so restarting the client window is not enough):

```sh
herdr server reload-config
```

Without a keybinding you can still trigger it from any pane:

```sh
herdr plugin action invoke claude-launcher.new-tab
```

## How it works

The action script resolves the focused pane's workspace and directory over the socket API, then opens the plugin's `[[panes]]` entrypoint with `placement = "tab"`. herdr runs the pane command directly (no interactive shell), which is why the launch is invisible. The command is `/bin/zsh -lc "exec claude"`: the login shell resolves your PATH and then replaces itself with Claude Code, so herdr's agent detection sees `claude` as the pane process.

## Behavior notes

- Works well together with [herdr-tab-title-sync](https://github.com/lucasleon2107/herdr-tab-title-sync): the tab starts labeled "Claude Code" and picks up the conversation title once Claude Code sets one.
- Since there is no shell underneath, quitting Claude Code ends the pane's process instead of dropping to a prompt. The tab stays in the layout; close it as usual.
- If nothing opens, check `herdr plugin log list --plugin claude-launcher`.

## Manage

```sh
herdr plugin list
herdr plugin disable claude-launcher
herdr plugin log list --plugin claude-launcher
```

## License

MIT

# Macro Recording Indicator

**Date:** 2026-12-26

## Context

The which-key popup stopped appearing in one Neovim session (`proxmox-setup`). That session was recording a macro into
register `j`, most likely from a stray `qj`. which-key removes its triggers on `RecordingEnter` and restores them when
the recording stops, so nothing was broken. Nothing on screen said so either: noice's default routes skip every
`msg_showmode` event, which includes Neovim's own `recording @j`, and the statusline had no recording component.

## Decisions

- **A noice route for `recording @` only.** Routing all of `msg_showmode` would also show `-- INSERT --` on every insert.
- **A `popup` view, not `notify` or `mini`.** Those two time out after a few seconds, and a forgotten recording is the
  case that matters. A popup stays until noice removes the message, which happens when the recording stops.
- **`● REC @j` in lualine as well.** It sits where the eye goes for mode information, and never covers text.
- **One highlight group, `RecordingMacro`** (white on red), set in `lua/plugins/noice.lua` and used by both. It is set
  again on `ColorScheme`.
- **lualine refreshes on `RecordingEnter` and `RecordingLeave`.** On its own timer, `REC @j` could outlive the recording
  by up to a second.

In insert mode the box reads `-- INSERT --recording @j`, because Neovim sends both as one message.

## Verification

- Smoke case `lua`, checks `recording:message` and `recording:statusline`: both red on the old config, green after.
- In a real terminal (tmux): the box and the marker appeared after `qj`, were still there 8 seconds later in insert
  mode, stayed with nvim-tree focused, and went away on `q`.
- `python` and `sql` fail on this Mac with and without this change: six Mason tools (basedpyright, black, isort, sqlfluff,
  yamlfix, yamllint) have virtual environments built on pyenv's Python 3.10.12, which is no longer installed. With
  basedpyright and sqlfluff rebuilt on Python 3.13 inside the smoke sandbox, all 12 cases and every self-test pass.

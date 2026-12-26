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
- `scripts/smoke` passes for all 12 cases, and `gate-selftest` catches every case.

## Found on the Way

`python` and `sql` failed on this Mac before the change too. Six Mason tools (basedpyright, black, isort, sqlfluff,
yamlfix, yamllint) had virtual environments built on pyenv's Python 3.10.12, which had been uninstalled. The fix was
`:MasonInstall --force` for all six, which rebuilt them on 3.13.2. The smoke sandbox keeps its own copy of the Mason
directory and `--seed-from` never overwrites it, so `~/.cache/nvim-smoke/<version>/data/nvim/mason` has to be moved away
and seeded again after such a repair.

CI had the same class of fault. `ubuntu-latest` moved from Ubuntu 24.04 to 26.04, and the cache key named only the OS
family and architecture, so the x86_64 job restored virtual environments built on the old image's Python. The weekly run
on `main` had failed since 2026-11-23. The key now uses the runner's `ImageOS`.

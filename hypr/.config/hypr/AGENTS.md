# Hyprland config (Omarchy, Lua)

Personal overrides on top of Omarchy. `hyprland.lua` loads Omarchy's defaults
(`require("default.hypr.omarchy")`, from `$OMARCHY_PATH`, i.e.
`/usr/share/omarchy/default/hypr/`), then the files here. Edit only this
directory; `/usr/share/omarchy` is the package and an update overwrites it.

## Keybindings

- Hyprland fires **every** bind that matches a chord. Before binding a key
  Omarchy already uses, `hl.unbind("MODS + KEY")` it, or use `o.rebind`.
- A key can be bound by name or by keycode (`grave` and `code:49` are the same
  key), so check the live table rather than grepping names:
  `hyprctl binds -j`, normalising `keycode` to its key.
- After a change: `hyprctl reload`, then `hyprctl configerrors` and
  `hyprctl binds -j` grouped by modmask + key, to confirm no chord does two
  things. Omarchy's ALT + TAB and ALT + SHIFT + TAB pairs are intentional.

## Workspaces

Omarchy gives each monitor a block of ten workspace ids
(`default/hypr/monitor-workspaces.lua`); reach a slot with
`o.workspaces.focus(slot)`, not a raw id. `workspace-reconnect.lua` works
around an upstream bug that moves workspaces up a number when the only monitor
disconnects in sleep; it explains itself and when to delete it.

## Moved out of Hyprland

Idle, lock and night light run in the Omarchy shell now: idle times are in
`~/.config/omarchy/shell.json` → `idle`. `hypridle.conf`, `hyprlock.conf` and
`hyprsunset.conf` here are not read. The bar's workspace widget is the
personal clone `~/.config/omarchy/plugins/ray.workspaces`.

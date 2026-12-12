-- DWM-Style Keybindings (migrated from ~/.config/hypr/bindings.conf).
-- Loaded after Omarchy's defaults via require("hypr.bindings") in hyprland.lua.

-- =========================================================================
-- Unbind Omarchy defaults we are overriding below.
-- =========================================================================
hl.unbind("SUPER + W")              -- was: Close window      -> Browser
hl.unbind("SUPER + J")              -- was: Toggle window split -> Move focus down
hl.unbind("SUPER + K")              -- was: Show keybindings  -> Move focus up
hl.unbind("SUPER + P")              -- was: Pseudo window     -> Show keybindings menu
hl.unbind("SUPER + T")              -- was: Toggle window floating/tiling -> Toggle top bar
hl.unbind("SUPER + TAB")            -- was: Next workspace    -> Switch to previous workspace
hl.unbind("SUPER + SHIFT + SPACE")  -- was: Toggle top bar    -> Toggle floating
hl.unbind("SUPER + SPACE")          -- was: Omarchy menu      -> moved to SUPER + D
hl.unbind("SUPER + SHIFT + RETURN") -- was: Browser           -> Promote to master
hl.unbind("SUPER + BACKSPACE")      -- was: Toggle window transparency -> System menu
hl.unbind("SUPER + code:49")        -- was: Toggle Quake console (agent) -> Emoji picker
hl.unbind("SUPER + SHIFT + code:49") -- was: Move window to Quake console; unreachable without the toggle

-- =========================================================================
-- Omarchy menu on DWM-style key
-- =========================================================================
o.bind("SUPER + D", "Omarchy menu", "omarchy-menu")

-- =========================================================================
-- File manager and Browser
-- =========================================================================
o.bind("SUPER + E", "File manager", "omarchy-launch-files")
o.bind("SUPER + W", "Browser", "omarchy-launch-browser")

-- =========================================================================
-- DWM muscle-memory apps
-- =========================================================================
o.bind("SUPER + R", "Terminal File Manager", "uwsm-app -- xdg-terminal-exec -- ranger")

-- Close window is SUPER + Q, which Omarchy binds itself.

-- =========================================================================
-- Vim-style focus (vertical only)
-- =========================================================================
o.bind("SUPER + K", "Move focus up", hl.dsp.focus({ direction = "u" }))
o.bind("SUPER + J", "Move focus down", hl.dsp.focus({ direction = "d" }))

-- =========================================================================
-- DWM master layout controls
-- =========================================================================
-- Hyprland's layout messages are per layout and reject the others' names, so
-- layout-msg dispatches the token for whichever layout the workspace is on.
-- See ~/.local/bin/layout-msg.
-- rebind, not bind: Omarchy still has SUPER + I on "Switch input language", and
-- Hyprland fires every bind that matches a chord, so both would run.
o.rebind("SUPER + I", "Toggle window split", "layout-msg togglesplit")
o.bind("SUPER + SHIFT + RETURN", "Promote window to master", "layout-msg promote")

-- =========================================================================
-- DWM floating and top bar (note: toggles swapped vs Omarchy defaults)
-- =========================================================================
o.bind("SUPER + SHIFT + SPACE", "Toggle floating", hl.dsp.window.float({ action = "toggle" }))
o.bind_toggle("SUPER + T", "Toggle top bar", "bar")

-- =========================================================================
-- Workspace navigation (DWM-style)
-- =========================================================================
-- Steps by number and wraps at both ends of its range, rather than skipping
-- over empty workspaces the way Hyprland's own relative selectors do. See
-- ~/.local/bin/workspace-step for the reasoning.
o.bind("SUPER + N", "Next workspace", "workspace-step 1")
o.bind("SUPER + B", "Previous workspace", "workspace-step -1")

-- DWM Alt-Tab behavior: toggle between current and previous workspace
o.bind("SUPER + TAB", "Switch to previous workspace", hl.dsp.focus({ workspace = "previous" }))

-- =========================================================================
-- Menus
-- =========================================================================
o.bind("SUPER + BACKSPACE", "System menu", "omarchy menu toggle system")
-- grave and code:49 are the same key; Omarchy's console bind on code:49 is
-- unbound above so this is the only thing it does.
o.bind("SUPER + grave", "Emoji picker", "omarchy menu toggle emoji")
o.bind("SUPER + P", "Show key bindings", "omarchy-menu-keybindings")

-- Notifications use Omarchy's SUPER + comma family. The old CTRL + SPACE and
-- CTRL + grave binds took those keys from every app, including tmux's
-- C-Space prefix.

-- Dictation uses Omarchy's defaults: ALT + SPACE toggles, hold Right Alt to
-- talk. The old SUPER + CTRL + X / F9 keys are gone, which gives SUPER + CTRL + X
-- back to Omarchy's Agents panel and F9 back to applications.

-- Extra autostart processes.
-- o.launch_on_start("my-service")

-- Workspace assignments.
-- 1 = browser, 2 = Teams, 3 = t3code, 8 = Discord, 9 = chat (Telegram +
-- WhatsApp), 10 = mail (Thunderbird; the bar renders workspace 10 as "0", so
-- it's reached via key 0).
--
-- Everything except the browser opens without taking focus, and that needs two
-- rules beyond the workspace assignment:
--
--   no_initial_focus           Hyprland focuses a new window by default, and
--                              focus follows the window onto its workspace,
--                              which jumps the desktop there.
--   suppress_event activate    An app that finishes loading a second later can
--          activatefocus       ask to be focused (xdg_activation), and that
--                              jumps the desktop too. Discord's window mapped
--                              silently 21.7s after login and still dragged the
--                              desktop to workspace 8 at 28.2s.
--
-- "silent" is none of those. It only drops the workspace-switch animation, and
-- for years it was the only flag here, so every one of these apps stole focus
-- at login despite the rules looking correct.
--
-- The field names are snake_cased here even though Hyprland's own config syntax
-- spells them "noinitialfocus" and "suppressevent". hl.window_rule rejects the
-- unsnake_cased spellings, and hl.window_rule is the only way to set any of
-- this from Lua.
local function quiet_window(match, workspace)
  o.window(match, {
    workspace = workspace .. " silent",
    no_initial_focus = true,
    suppress_event = "activate activatefocus",
  })
end

-- The browser is anchored to workspace 1. The ^...$ anchors keep browser-based
-- web apps out of it: their class is "<engine>-<host>-Default" (e.g.
-- chrome-web.whatsapp.com__-Default), which the bare "chrome" alternation would
-- otherwise swallow. It therefore has to come before the web app rules below,
-- since the last matching rule wins.
--
-- The browser deliberately keeps its focus. It is the one window you want
-- focused at login, and suppressing it would leave the session starting on
-- workspace 1 with nothing focused.
o.window(
  "^((google-)?[cC]hrom(e|ium)|[bB]rave-browser|[mM]icrosoft-edge|Vivaldi-stable|helium|[fF]irefox|zen|librewolf)$",
  { workspace = "1 silent" }
)

quiet_window("org.telegram.desktop", "9")
quiet_window("chrome-web.whatsapp.com__-Default", "9")

-- Thunderbird reports "org.mozilla.Thunderbird" on Wayland; plain "thunderbird"
-- is its legacy X11 class. Hyprland matches case-sensitively, so the original
-- "thunderbird" pattern never matched and the window opened wherever you were.
quiet_window("org.mozilla.Thunderbird", "10")
quiet_window("^thunderbird$", "10")

-- Teams lives on workspace 2.
--
-- The window rule applies at spawn, which is the case that matters:
-- a scheduled script quits and relaunches Teams twice a day, and without this
-- each relaunch would open a window in whichever workspace you happened to be
-- in. quiet_window is what keeps a scheduled relaunch from switching the
-- desktop out from under you mid-sentence.
--
-- This does not drag an already-open Teams window back if you move it on
-- purpose: Hyprland's window rules are spawn-only. A dispatch can target a
-- window by class if you ever want that on a keybind, e.g.
quiet_window("teams-for-linux", "2")

-- t3code lives on workspace 3. It runs as an AppImage, and Electron derives
-- WM_CLASS from the app id rather than the binary name, so the class is the
-- reverse-DNS "com.t3tools.T3Code". Matching the launcher name never matches.
quiet_window("^com.t3tools.T3Code$", "3")

-- Discord lives on workspace 8. Same Electron caveat as t3code in principle,
-- but Discord's desktop entry sets StartupWMClass=discord, so the plain
-- lowercase name is the real class. Anchored so it can't match a future app
-- with "discord" somewhere in its class.
quiet_window("^discord$", "8")

o.launch_on_start("Telegram -startintray")
o.launch_on_start("omarchy-launch-webapp 'https://web.whatsapp.com'")
o.launch_on_start("thunderbird")
o.launch_on_start("omarchy-launch-browser")

-- Launched, not just window-ruled: the rules above only fire when a window is
-- created, so without these the apps only land on the right workspace after
-- you open them by hand. Both are Electron-style single-instance apps, so a
-- relaunch while they're already running focuses the existing window instead
-- of opening a second one.
--
-- teams-for-linux and discord live in /usr/bin and are always on PATH. t3code
-- does not: it is ~/bin/t3code, and ~/bin is absent from the PATH Hyprland
-- itself was started with, so exec_on_start resolves "t3code" against that
-- PATH and uwsm-app answers "Command not found". A bare command looks fine in
-- your shell and still fails at login -- only the absolute path survives.
o.launch_on_start("teams-for-linux")
o.launch_on_start("discord")
o.launch_on_start((os.getenv("HOME") or "") .. "/bin/t3code")

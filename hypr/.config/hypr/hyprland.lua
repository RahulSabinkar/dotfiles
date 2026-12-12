-- Learn how to configure Hyprland: https://wiki.hypr.land/Configuring/Start/

-- Omarchy's bootstrap keeps path setup out of this user config.
dofile((os.getenv("OMARCHY_PATH") or "/usr/share/omarchy") .. "/default/hypr/bootstrap.lua")

-- Disable all Omarchy default bindings. Add your own in hypr/bindings.lua.
-- omarchy_default_bindings = false
--
-- Or disable only bindings for Omarchy's preinstalled apps/web apps while
-- keeping core window-manager bindings:
-- omarchy_preinstalled_bindings = false

-- Load Omarchy defaults.
require("default.hypr.omarchy")

-- Put your personal overrides in these files. They're loaded after Omarchy's
-- defaults so package updates can improve the defaults without rewriting your
-- ~/.config/hypr files.
require("hypr.monitors")
require("hypr.input")
require("hypr.bindings")
require("hypr.looknfeel")
require("hypr.autostart")
require("hypr.envs")

-- Stops workspaces moving up a number when the monitor wakes from sleep. See
-- the file for why; remove once Omarchy fixes it upstream.
require("hypr.workspace-reconnect")

-- Toggle config flags dynamically.
require("default.hypr.toggles")

-- Add any other personal Hyprland configuration below.
-- o.window("qemu", { workspace = "5" })

-- Browsers (Chromium- and Firefox-based) tell Hyprland not to count them as
-- idle when they're fullscreen, so watching a video won't trigger the
-- screensaver.
o.window(
  "((google-)?[cC]hrom(e|ium)|[bB]rave-browser|[mM]icrosoft-edge|Vivaldi-stable|helium|[fF]irefox|zen|librewolf)",
  { idle_inhibit = "fullscreen" }
)

-- Game launchers and emulators: games and emulators don't post Wayland
-- idle-inhibit locks themselves, and a controller-only session produces no
-- keyboard/mouse activity, so hypridle would otherwise lock the screen
-- mid-game. Treat any fullscreen window launched from these as inhibiting
-- idle. See hyprwm/Hyprland#9170 and basecamp/omarchy#1269.
o.window(
  "(steam(_app_.*)?|albion-online|heroic.*|lutris|bottles|dolphin-emu|pcsx2|ryujinx|yuzu|suyu|umu-launcher|wine|azahar|citra)",
  { idle_inhibit = "fullscreen" }
)

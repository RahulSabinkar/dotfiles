-- Keep workspace numbers when the only monitor drops out and comes back.
--
-- The Acer on DP-1 disconnects when the display sleeps. Hyprland swaps in its
-- FALLBACK monitor, and Omarchy's per-monitor workspaces
-- (default/hypr/monitor-workspaces.lua) renumber 1, 2, 3... to 11, 12, 13...
-- on it, remembering the old numbers. When DP-1 returns, Hyprland first parks
-- it on a fresh empty workspace with the lowest free number, 1. Omarchy's
-- restore then finds 1 taken and puts every workspace one slot up: the browser
-- lands on 2, Teams on 3, and so on, until a gap in the numbers.
--
-- This wraps o.workspaces.reconcile: before Omarchy restores, the empty
-- placeholder is renumbered onto a spare slot so the old numbers are free, and
-- afterwards the monitor is moved off the placeholder (which Hyprland then
-- drops) onto the restored workspace that number belonged to.
--
-- Delete this file and its require in hyprland.lua once upstream fixes
-- restore() in monitor-workspaces.lua.

local paths = require("default.hypr.paths")

local SLOTS = o.workspaces.slots
local MERGED_FILE = paths.state_home .. "/omarchy/monitors/workspaces-merged"

-- Old workspace numbers waiting to be restored to a monitor, keyed by number.
local function pending_origins(identity)
  local origins = {}
  local file = io.open(MERGED_FILE, "r")
  if not file then
    return origins
  end

  for line in file:lines() do
    local origin, owner = line:match("^%d+\t(%d+)\t(.+)$")
    if origin and owner == identity then
      origins[tonumber(origin)] = true
    end
  end
  file:close()

  return origins
end

-- The highest free slot in the placeholder's block that no workspace is
-- waiting to get back.
local function spare_id(id, origins)
  local base = (id - 1) // SLOTS * SLOTS
  for candidate = base + SLOTS, base + 1, -1 do
    if not origins[candidate] and not hl.get_workspace(candidate) then
      return candidate
    end
  end
end

-- Renumber the empty workspace Hyprland parked a returning monitor on, when
-- its number is one a workspace is waiting to get back. Returns the old and new
-- numbers, or nothing when there is nothing to free.
local function free_placeholder(added)
  local monitor = added and hl.get_monitor(added)
  local placeholder = monitor and monitor.active_workspace
  if not placeholder or placeholder.special or placeholder.id < 1 or (placeholder.windows or 0) > 0 then
    return
  end

  -- Read the number now: the workspace object reports its id live, so after the
  -- rename below it would already read the spare one.
  local original = placeholder.id
  local origins = pending_origins(o.workspaces.identities()[added])
  local spare = origins[original] and spare_id(original, origins)
  if not spare then
    return
  end

  hl.dispatch(hl.dsp.workspace.change_id({ workspace = tostring(original), id = spare }))
  return original, spare
end

local reconcile = o.workspaces.reconcile

o.workspaces.reconcile = function(added, gone)
  local original, spare = free_placeholder(added)
  reconcile(added, gone)
  if not spare then
    return
  end

  -- Omarchy leaves the monitor on the placeholder, since it is in its own
  -- block. Show the workspace that came back under the placeholder's number.
  local monitor = hl.get_monitor(added)
  local restored = hl.get_workspace(original)
  if monitor and monitor.active_workspace and monitor.active_workspace.id == spare
    and restored and restored.monitor and restored.monitor.name == added then
    monitor:set_workspace({ workspace = restored.name })
  end
end

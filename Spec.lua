-- The Forever has one talent tree per class (the three classic trees side by
-- side on one map), so "spec" is worked out from where the points are: nodes
-- are grouped by map column (a wide gap = a new tree) and points are summed.
local _, ns = ...
local Spec = {}
ns.Spec = Spec

local GAP = 1500   -- columns of one tree are ~600 apart; trees are ~2200 apart (seen in probe3)
Spec.points, Spec.index = nil, nil

local function detect()
  if not (C_ClassTalents and C_ClassTalents.GetActiveConfigID and C_Traits) then return nil end
  local cfg = C_ClassTalents.GetActiveConfigID()
  if not cfg then return nil end
  local info = C_Traits.GetConfigInfo(cfg)
  local treeID = info and info.treeIDs and info.treeIDs[1]
  if not treeID then return nil end
  local list = {}
  for _, nodeID in ipairs(C_Traits.GetTreeNodes(treeID) or {}) do
    local n = C_Traits.GetNodeInfo(cfg, nodeID)
    if n and type(n.posX) == "number" then list[#list + 1] = { x = n.posX, r = n.currentRank or 0 } end
  end
  table.sort(list, function(a, b) return a.x < b.x end)
  local group, points = 1, { 0 }
  for i, n in ipairs(list) do
    if i > 1 and n.x - list[i - 1].x > GAP then group = group + 1; points[group] = 0 end
    points[group] = points[group] + n.r
  end
  return points
end

-- Call out of combat (talent data can be restricted in a fight).
function Spec.Refresh()
  if InCombatLockdown() then return end
  local ok, points = pcall(detect)
  if not ok or not points then return end
  Spec.points = points
  local best, idx, tie = 0, nil, false
  for i, p in ipairs(points) do
    if p > best then best, idx, tie = p, i, false elseif p == best and p > 0 then tie = true end
  end
  Spec.index = (not tie) and idx or nil    -- a tie or no points: no single tree
end

-- The stat priority list and a label for it.
function Spec.Priority()
  local db = ns.db
  if type(db.manualStats) == "table" then return db.manualStats, "manual" end
  local _, class = UnitClass("player")
  local prof = ns.STAT_PROFILES[class]
  if not prof then return {}, nil end
  local entry = Spec.index and prof[Spec.index]
  if entry then return entry.stats, entry.name end
  return prof.default or {}, "default"
end

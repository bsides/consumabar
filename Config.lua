-- One place that answers "what is this setting?". With Daylight UI's plugin
-- panel active the value comes from its profile; otherwise from ConsumaBarDB.
local _, ns = ...
local L = ns.L

local Cfg = {}
ns.Cfg = Cfg

local function api()
  local D = _G.DaylightUI
  return D and D.API
end

local function walk(t, key)
  for part in key:gmatch("[^%.]+") do
    if type(t) ~= "table" then return nil end
    t = t[part]
  end
  return t
end

-- true while Daylight UI's panel holds the settings
function Cfg.UsingPanel()
  local A = api()
  if not (ns.plugin and A and A.GetSetting) then return false end
  local ok, v = pcall(A.GetSetting, "ConsumaBar", "followBar")
  return ok and v ~= nil
end

function Cfg.Get(key)
  if ns.plugin then
    local A = api()
    local ok, v = pcall(A.GetSetting, "ConsumaBar", key)
    if ok and v ~= nil then return v end
  end
  local v = walk(ns.db, key)
  if v == nil then v = walk(ns.panelDefaults, key) end
  return v
end

-- Returns false (and says why) when the panel owns the settings.
function Cfg.Set(key, value)
  if Cfg.UsingPanel() then
    ns.Print(L["This setting lives in the Daylight UI options: Plugins > ConsumaBar."])
    return false
  end
  local t, parts = ns.db, {}
  for part in key:gmatch("[^%.]+") do parts[#parts + 1] = part end
  for i = 1, #parts - 1 do
    if type(t[parts[i]]) ~= "table" then t[parts[i]] = {} end
    t = t[parts[i]]
  end
  t[parts[#parts]] = value
  return true
end

function Cfg.FollowBar()
  local v = Cfg.Get("followBar")
  if v == false or v == "off" or v == nil then return nil end
  return v
end

function Cfg.Enabled(cat) return Cfg.Get("show." .. cat) == true end

-- Categories in the order the player chose; anything missing goes last.
function Cfg.Order()
  local out, seen = {}, {}
  for i = 1, #ns.CATEGORIES do
    local c = Cfg.Get("order.slot" .. i)
    if ns.CATEGORY_LABEL[c] and not seen[c] then out[#out + 1] = c; seen[c] = true end
  end
  for _, c in ipairs(ns.CATEGORIES) do
    if not seen[c] then out[#out + 1] = c end
  end
  return out
end

-- Manual buff-food priority, or nil for automatic (class and talent tree).
function Cfg.ManualStats()
  if Cfg.Get("statMode") ~= "manual" then return nil end
  local list = {}
  for _, k in ipairs({ "first", "second", "third" }) do
    local s = Cfg.Get("stat." .. k)
    if type(s) == "string" and s ~= "none" then list[#list + 1] = s end
  end
  return list
end

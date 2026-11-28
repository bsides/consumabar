-- Decides what a consumable item is, from the client's own data:
-- item class/subclass first, then the tooltip text for the details.
local _, ns = ...
local L = ns.L

local Classifier = {}
ns.Classifier = Classifier

local CONSUMABLE = 0
local SUB_POTION, SUB_FOOD, SUB_BANDAGE = 1, 5, 7   -- seen in the probe

local cache = {}   -- itemID -> info table, or false (not a consumable we care about)
local tries = {}   -- itemID -> how many times its tooltip came back without an effect line
local MAX_TRIES = 4
local USE = (ITEM_SPELL_TRIGGER_ONUSE or "Use:"):lower()

-- Lowercased effect lines (the item name, line 1, is skipped so a name like
-- "Mana Potion" cannot be mistaken for an effect).
local function readTooltip(itemID)
  if not (C_TooltipInfo and C_TooltipInfo.GetItemByID) then return nil end
  local data = C_TooltipInfo.GetItemByID(itemID)
  if not data or not data.lines or #data.lines == 0 then return nil end
  local name, rest = "", {}
  for i, line in ipairs(data.lines) do
    local s = line.leftText
    if type(s) ~= "string" or (issecretvalue and issecretvalue(s)) then s = "" end
    s = s:lower()
    if i == 1 then name = s else rest[#rest + 1] = s end
  end
  local text = table.concat(rest, "\n"):gsub("(%d),(%d)", "%1%2")
  return name, text, #rest
end

local function minLevelOf(itemID, text)
  local _, _, _, _, lvl = C_Item.GetItemInfo(itemID)
  if type(lvl) == "number" then return lvl end
  return tonumber(text:match(L["PAT_REQUIRES_LEVEL"])) or 0
end

local function restoreValue(text)
  local a, b = text:match(L["PAT_RESTORES_RANGE"])
  if a then return (tonumber(a) + tonumber(b)) / 2 end
  return tonumber(text:match(L["PAT_RESTORES"]) or text:match(L["PAT_HEALS"])) or 0
end

-- Returns an info table, false (not relevant), or nil (tooltip not loaded yet).
function Classifier.Get(itemID)
  local hit = cache[itemID]
  if hit ~= nil then return hit end

  local _, _, _, _, _, classID, subID = C_Item.GetItemInfoInstant(itemID)
  if classID ~= CONSUMABLE then cache[itemID] = false; return false end

  local name, text, nlines = readTooltip(itemID)
  if not name then
    if C_Item.RequestLoadItemDataByID then C_Item.RequestLoadItemDataByID(itemID) end
    return nil
  end

  -- A food, potion or bandage always has a "Use:" line. If it is missing, the
  -- client probably has not filled the tooltip in yet: ask again later
  -- instead of remembering an empty answer.
  if (subID == SUB_POTION or subID == SUB_FOOD or subID == SUB_BANDAGE)
      and not text:find(USE, 1, true) then
    tries[itemID] = (tries[itemID] or 0) + 1
    if tries[itemID] <= MAX_TRIES then
      if C_Item.RequestLoadItemDataByID then C_Item.RequestLoadItemDataByID(itemID) end
      return nil
    end
  end

  local hasHealth = text:find(L["PAT_RESTORES_HEALTH"]) ~= nil or text:find(L["PAT_RESTORES_HEALTH_RANGE"]) ~= nil
  local hasMana = text:find(L["PAT_RESTORES_MANA"]) ~= nil or text:find(L["PAT_RESTORES_MANA_RANGE"]) ~= nil
  local info = {
    id = itemID, subID = subID, cats = {}, value = restoreValue(text), nlines = nlines,
    minLevel = minLevelOf(itemID, text),
    conjured = name:find("^" .. L["PAT_CONJURED"]) ~= nil
      or (ITEM_CONJURED ~= nil and text:find(ITEM_CONJURED:lower(), 1, true) ~= nil),
    buff = false,
  }

  if subID == SUB_FOOD then
    info.buff = text:find(L["PAT_WELLFED"]) ~= nil or text:find(L["PAT_INCREASES"]) ~= nil
    if hasHealth then info.cats.food = true end
    if hasMana then info.cats.water = true end
    if info.buff then info.cats.buffFood = true end   -- also its own category, for the buff-food mode
  elseif subID == SUB_POTION then
    if hasHealth then info.cats.healthPotion = true end
    if hasMana then info.cats.manaPotion = true end
  elseif subID == SUB_BANDAGE then
    info.cats.bandage = true
  end

  cache[itemID] = info
  return info
end

function Classifier.Wipe() wipe(cache); wipe(tries) end

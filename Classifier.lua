-- Decides what a consumable item is, from the client's own data:
-- item class/subclass first, then the tooltip text for the details.
local _, ns = ...
local L = ns.L

local Classifier = {}
ns.Classifier = Classifier

local CONSUMABLE = 0
local SUB_POTION, SUB_FOOD, SUB_BANDAGE = 1, 5, 7   -- seen in the probe
local STATS = { "intellect", "spirit", "stamina", "strength", "agility", "attackpower", "spellpower" }

local cache = {}      -- itemID -> info table, or false (not a consumable we care about)
local tries = {}      -- itemID -> how many times its text looked unfinished
local nextTry = {}
local MAX_TRIES = 4
local USE = (ITEM_SPELL_TRIGGER_ONUSE or "Use:"):lower()

local function requestLoad(itemID)
  pcall(function()
    if C_Item.RequestLoadItemDataByID then C_Item.RequestLoadItemDataByID(itemID) end
    if C_Item.GetItemSpell and C_Spell.RequestLoadSpellData then
      local _, spellID = C_Item.GetItemSpell(itemID)
      if spellID then C_Spell.RequestLoadSpellData(spellID) end   -- the "Restores N" text comes from spell data
    end
  end)
end

-- true while the item's text may still be incomplete (gives up after MAX_TRIES, at most 1 per second)
local function stillLoading(itemID)
  local n = tries[itemID] or 0
  if n >= MAX_TRIES then return false end
  local now = GetTime()
  if (nextTry[itemID] or 0) <= now then
    tries[itemID] = n + 1
    nextTry[itemID] = now + 1
    requestLoad(itemID)
  end
  return true
end

-- Lowercased effect lines (line 1, the item name, is separate so a name like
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
  local text = table.concat(rest, "\n")
  text = text:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):gsub("\194\160", " "):gsub("(%d),(%d)", "%1%2")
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

local function parseStats(text)
  local out = {}
  for _, stat in ipairs(STATS) do
    local pats = L["PAT_STAT_" .. stat]
    if type(pats) == "table" then
      for _, p in ipairs(pats) do
        local n = text:match(p)
        if n then out[stat] = tonumber(n); break end
      end
    end
  end
  return out
end

-- Returns an info table, false (not relevant), or nil (data not loaded yet).
function Classifier.Get(itemID)
  local hit = cache[itemID]
  if hit ~= nil then return hit end

  local _, _, _, _, _, classID, subID = C_Item.GetItemInfoInstant(itemID)
  if classID ~= CONSUMABLE then cache[itemID] = false; return false end

  local name, text, nlines = readTooltip(itemID)
  if not name then requestLoad(itemID); return nil end

  local hasHealth = text:find(L["PAT_RESTORES_HEALTH"]) ~= nil or text:find(L["PAT_RESTORES_HEALTH_RANGE"]) ~= nil
  local hasMana = text:find(L["PAT_RESTORES_MANA"]) ~= nil or text:find(L["PAT_RESTORES_MANA_RANGE"]) ~= nil
  local hasHeal = text:find(L["PAT_HEALS"]) ~= nil

  -- Food, potions and bandages always say what they restore. If no such text
  -- is there, the client probably has not finished the tooltip: ask again later.
  local stats = parseStats(text)
  -- A pure buff item (Raptor Punch) has stats but no restore text and no
  -- "well fed" / "remain seated": nothing is missing, so no need to wait.
  local buffOnly = next(stats) ~= nil and not text:find(L["PAT_WELLFED"]) and not text:find(L["PAT_SEATED"])
  local wanted = subID == SUB_POTION or subID == SUB_FOOD or subID == SUB_BANDAGE
  if wanted and not (hasHealth or hasMana or hasHeal or buffOnly) and stillLoading(itemID) then
    return nil
  end

  local info = {
    id = itemID, subID = subID, cats = {}, value = restoreValue(text), nlines = nlines,
    minLevel = minLevelOf(itemID, text), stats = stats, buff = false,
    conjured = name:find("^" .. L["PAT_CONJURED"]) ~= nil
      or (ITEM_CONJURED ~= nil and text:find(ITEM_CONJURED:lower(), 1, true) ~= nil),
  }

  if subID == SUB_FOOD then
    local wellFed = text:find(L["PAT_WELLFED"]) ~= nil
    info.buff = wellFed or text:find(L["PAT_INCREASES"]) ~= nil or next(stats) ~= nil
    if hasHealth then info.cats.food = true end
    if hasMana then info.cats.water = true end
    if wellFed then
      info.cats.buffFood = true      -- the usual "Well Fed" food
    elseif info.buff then
      info.cats.miscBuff = true      -- a buff without Well Fed (Raptor Punch, a stat drink)
    end
  elseif subID == SUB_POTION then
    if hasHealth then info.cats.healthPotion = true end
    if hasMana then info.cats.manaPotion = true end
  elseif subID == SUB_BANDAGE then
    info.cats.bandage = true
  end

  cache[itemID] = info
  return info
end

function Classifier.Wipe() wipe(cache); wipe(tries); wipe(nextTry) end

-- /cbar dump <itemID|link> : the raw tooltip lines, for when a class looks wrong.
function Classifier.Dump(arg)
  local id = tonumber(arg) or tonumber((arg or ""):match("item:(%d+)"))
  if not id then ns.Print("usage: /cbar dump <itemID or item link>"); return end
  local data = C_TooltipInfo.GetItemByID(id)
  if not data or not data.lines then ns.Print("no tooltip data for " .. id); return end
  for i, line in ipairs(data.lines) do
    local s = line.leftText
    if type(s) ~= "string" or (issecretvalue and issecretvalue(s)) then s = "<secret/nil>" end
    ns.Print(("%d: %q"):format(i, s))
  end
end

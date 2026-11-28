-- Looks in the bags and picks the single best item per category.
local _, ns = ...
local Scanner = {}
ns.Scanner = Scanner

local MAX_BAG = 5

local function bagItemIDs()
  local ids = {}
  for bag = 0, MAX_BAG do
    for slot = 1, (C_Container.GetContainerNumSlots(bag) or 0) do
      local info = C_Container.GetContainerItemInfo(bag, slot)
      local id = info and info.itemID
      if id and not (issecretvalue and issecretvalue(id)) then ids[id] = true end
    end
  end
  return ids
end

local function better(a, b)
  if a.value ~= b.value then return a.value > b.value end
  if a.minLevel ~= b.minLevel then return a.minLevel > b.minLevel end
  return a.id > b.id
end

-- Buff food: the first stat in the priority list that differs decides.
local function betterBuff(a, b, prio)
  for _, stat in ipairs(prio) do
    local x, y = a.stats[stat] or 0, b.stats[stat] or 0
    if x ~= y then return x > y end
  end
  return better(a, b)
end

local function matchesPriority(info, prio)
  if #prio == 0 then return true end      -- no profile for this class: accept any buff
  for _, stat in ipairs(prio) do
    if (info.stats[stat] or 0) > 0 then return true end
  end
  return false
end

local function spellKnown(spellID)
  return C_SpellBook and C_SpellBook.IsSpellKnown and C_SpellBook.IsSpellKnown(spellID) == true
end

-- Returns entries (in category order) and a flag: true when some item's data
-- was not loaded yet and a later rescan may change the result.
function Scanner.Scan()
  local Cfg, level = ns.Cfg, UnitLevel("player")
  local _, class = UnitClass("player")
  local byCat, waiting = {}, false

  for id in pairs(bagItemIDs()) do
    local info = ns.Classifier.Get(id)
    if info == nil then
      waiting = true
    elseif info and info.minLevel <= level then
      for cat in pairs(info.cats) do
        byCat[cat] = byCat[cat] or {}
        table.insert(byCat[cat], info)
      end
    end
  end

  local prio = ns.Spec.Priority()
  local entries, taken = {}, {}
  for _, cat in ipairs(Cfg.Order()) do
    if Cfg.Enabled(cat) then
      local pool = byCat[cat] or {}
      local spellID = class == "MAGE" and Cfg.Get("mageConjuredFirst") and ns.MAGE_SPELLS[cat] or nil
      if spellID and not spellKnown(spellID) then spellID = nil end
      if spellID then   -- mages: only their own conjured items count
        local conjured = {}
        for _, it in ipairs(pool) do if it.conjured then conjured[#conjured + 1] = it end end
        pool = conjured
      end
      local best
      for _, it in ipairs(pool) do
        if cat == "buffFood" or cat == "miscBuff" then
          if matchesPriority(it, prio) and (not best or betterBuff(it, best, prio)) then best = it end
        elseif not best or better(it, best) then
          best = it
        end
      end
      if best and not taken[best.id] then      -- the same item never gets two buttons
        taken[best.id] = true
        entries[#entries + 1] = { cat = cat, itemID = best.id, count = C_Item.GetItemCount(best.id) }
      elseif not best and spellID then
        local info = C_Spell.GetSpellInfo(spellID)
        if info then
          entries[#entries + 1] = { cat = cat, spellID = spellID, spell = info.name, icon = info.iconID }
        end
      end
    end
  end
  return entries, waiting
end

-- /cbar scan : what the classifier makes of every consumable in the bags.
function Scanner.Debug()
  local n = 0
  for id in pairs(bagItemIDs()) do
    local info = ns.Classifier.Get(id)
    if info == nil then
      ns.Print(("%d: data not loaded yet"):format(id)); n = n + 1
    elseif info then
      local cats, stats = {}, {}
      for c in pairs(info.cats) do cats[#cats + 1] = c end
      for s, v in pairs(info.stats) do stats[#stats + 1] = s .. "=" .. v end
      table.sort(cats); table.sort(stats)
      if #cats > 0 or #stats > 0 then
        ns.Print(("%s: cats=[%s] value=%s minLvl=%s conjured=%s stats=[%s]"):format(
          select(2, C_Item.GetItemInfo(id)) or id, table.concat(cats, ","),
          info.value, info.minLevel, tostring(info.conjured), table.concat(stats, ",")))
        n = n + 1
      end
    end
  end
  if n == 0 then ns.Print("no food, potions or bandages in bags") end
end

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

local function spellKnown(spellID)
  return C_SpellBook and C_SpellBook.IsSpellKnown and C_SpellBook.IsSpellKnown(spellID) == true
end

-- Returns entries (in category order) and a flag: true when some item's data
-- was not loaded yet and a later rescan may change the result.
function Scanner.Scan()
  local db, level = ns.db, UnitLevel("player")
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

  local entries = {}
  for _, cat in ipairs(ns.CATEGORIES) do
    if db.categories[cat] then
      local pool = byCat[cat] or {}
      local spellID = class == "MAGE" and db.mageConjuredFirst and ns.MAGE_SPELLS[cat] or nil
      if spellID and not spellKnown(spellID) then spellID = nil end
      if spellID then   -- mages: only their own conjured items count
        local conjured = {}
        for _, it in ipairs(pool) do if it.conjured then conjured[#conjured + 1] = it end end
        pool = conjured
      end
      local best
      for _, it in ipairs(pool) do if not best or better(it, best) then best = it end end
      if best then
        entries[#entries + 1] = { cat = cat, itemID = best.id, count = C_Item.GetItemCount(best.id) }
      elseif spellID then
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
      ns.Print(("%d: tooltip not loaded yet"):format(id)); n = n + 1
    elseif info then
      local cats = {}
      for c in pairs(info.cats) do cats[#cats + 1] = c end
      table.sort(cats)
      ns.Print(("%s: sub %s cats=[%s] value=%s minLvl=%s conjured=%s buff=%s lines=%s"):format(
        select(2, C_Item.GetItemInfo(id)) or id, info.subID, table.concat(cats, ","),
        info.value, info.minLevel, tostring(info.conjured), tostring(info.buff), tostring(info.nlines)))
      n = n + 1
    end
  end
  if n == 0 then ns.Print("no consumables in bags") end
end

-- /cbar probe : reports which APIs this client really has (talents, bags,
-- tooltips, spells, DaylightUI hooks, secret values). No gameplay effect.
local _, ns = ...
local L = ns.L

local out = {}
local function add(s) out[#out + 1] = s end

local function resolve(path)
  local t = _G
  for key in path:gmatch("[^%.]+") do
    if type(t) ~= "table" then return nil end
    t = t[key]
  end
  return t
end

-- Turns any return values into one line; secret values are never stringified.
local function raw(...)
  local parts = {}
  for i = 1, select("#", ...) do
    local v = select(i, ...)
    if issecretvalue and issecretvalue(v) then
      parts[#parts + 1] = "<secret>"
    elseif type(v) == "table" then
      parts[#parts + 1] = "<table>"
    else
      parts[#parts + 1] = tostring(v)
    end
  end
  return table.concat(parts, ", ")
end

local function try(label, fn, ...)
  local res = { pcall(fn, ...) }
  if res[1] then
    add(("  %s -> %s"):format(label, raw(unpack(res, 2))))
  else
    add(("  %s -> ERROR %s"):format(label, tostring(res[2])))
  end
end

local function section(title, fn)
  add("")
  add("== " .. title .. " ==")
  local ok, err = pcall(fn)
  if not ok then add("  section error: " .. tostring(err)) end
end

local APIS = {
  "C_Item.GetItemInfo", "C_Item.GetItemInfoInstant", "C_Item.GetItemCount",
  "C_Container.GetContainerNumSlots", "C_Container.GetContainerItemInfo",
  "C_Spell.GetSpellInfo", "C_SpellBook.IsSpellKnown", "C_SpellBook.IsSpellInSpellBook",
  "C_TooltipInfo.GetBagItem", "C_TooltipInfo.GetItemByID", "TooltipUtil.SurfaceArgs",
  "C_Traits.GetConfigInfo", "C_ClassTalents.GetActiveConfigID",
  "C_SpecializationInfo.GetSpecialization", "GetSpecialization",
  "GetNumTalentTabs", "GetTalentTabInfo", "GetNumTalents", "GetTalentInfo",
  "C_Timer.After", "InCombatLockdown", "issecretvalue",
  "Settings.RegisterCanvasLayoutCategory", "C_AddOns.IsAddOnLoaded",
}

local function player()
  try("GetBuildInfo", GetBuildInfo)
  try("GetLocale", GetLocale)
  try("UnitClass", UnitClass, "player")
  try("UnitLevel", UnitLevel, "player")
  try("InCombatLockdown", InCombatLockdown)
end

local function apis()
  for _, path in ipairs(APIS) do
    add(("  %-42s %s"):format(path, type(resolve(path)) == "nil" and "--" or "OK"))
  end
end

local function talents()
  if GetNumTalentTabs then
    try("GetNumTalentTabs()", GetNumTalentTabs)
    local n = GetNumTalentTabs() or 0
    if issecretvalue and issecretvalue(n) then n = 0 end
    for i = 1, n do try("GetTalentTabInfo(" .. i .. ")", GetTalentTabInfo, i) end
  end
  if GetSpecialization then try("GetSpecialization()", GetSpecialization) end
  if C_ClassTalents and C_ClassTalents.GetActiveConfigID then
    try("C_ClassTalents.GetActiveConfigID()", C_ClassTalents.GetActiveConfigID)
  end
end

local function spells()
  for _, name in ipairs({ "Conjure Water", "Conjure Food", "Conjure Refreshment" }) do
    local info = C_Spell and C_Spell.GetSpellInfo and C_Spell.GetSpellInfo(name)
    if info then
      add(("  %s -> spellID %s, icon %s"):format(name, raw(info.spellID), raw(info.iconID)))
      if C_SpellBook and C_SpellBook.IsSpellKnown then
        try("  IsSpellKnown(" .. name .. ")", C_SpellBook.IsSpellKnown, info.spellID)
      end
    else
      add("  " .. name .. " -> not found by name")
    end
  end
end

local function bags()
  if not (C_Container and C_Container.GetContainerNumSlots) then add("  no C_Container"); return end
  local shown, tips = 0, 0
  for bag = 0, 5 do
    for slot = 1, (C_Container.GetContainerNumSlots(bag) or 0) do
      local info = C_Container.GetContainerItemInfo(bag, slot)
      if info and info.itemID then
        local _, _, _, _, _, classID, subID = C_Item.GetItemInfoInstant(info.itemID)
        if classID == 0 and shown < 25 then
          shown = shown + 1
          add(("  [%d:%d] id %s class %s/%s x%s %s"):format(bag, slot, raw(info.itemID),
            raw(classID), raw(subID), raw(info.stackCount), raw(info.hyperlink)))
          if tips < 4 and C_TooltipInfo and C_TooltipInfo.GetBagItem then
            tips = tips + 1
            local data = C_TooltipInfo.GetBagItem(bag, slot)
            if data then
              if TooltipUtil and TooltipUtil.SurfaceArgs then TooltipUtil.SurfaceArgs(data) end
              for i, line in ipairs(data.lines or {}) do
                if i > 12 then break end
                if TooltipUtil and TooltipUtil.SurfaceArgs then TooltipUtil.SurfaceArgs(line) end
                add("      tip: " .. raw(line.leftText))
              end
            end
          end
        end
      end
    end
  end
  if shown == 0 then add("  no consumables (class 0) found in bags 0-5") end
end

local function daylight()
  local D = _G.DaylightUI
  add("  DaylightUI global: " .. (type(D) == "table" and "OK" or "--"))
  if type(D) ~= "table" then return end
  for _, k in ipairs({ "Style", "Pixel", "ActionButtonLook", "On", "Fire", "AfterCombat", "SafeCall" }) do
    add(("  DaylightUI.%-18s %s"):format(k, type(D[k])))
  end
  if type(D.ActionButtonLook) == "table" then
    local keys = {}
    for k in pairs(D.ActionButtonLook) do keys[#keys + 1] = tostring(k) end
    table.sort(keys)
    add("  ActionButtonLook keys: " .. table.concat(keys, ", "))
  end
  if C_AddOns and C_AddOns.IsAddOnLoaded then
    try("ActionBars loaded", C_AddOns.IsAddOnLoaded, "DaylightUI_ActionBars")
  end
end

local function show(text)
  local ok = pcall(function()
    local f = ns.probeFrame
    if not f then
      f = CreateFrame("Frame", "ConsumaBarProbeFrame", UIParent, "BasicFrameTemplateWithInset")
      f:SetSize(640, 440); f:SetPoint("CENTER"); f:SetFrameStrata("DIALOG")
      f:SetMovable(true); f:EnableMouse(true); f:RegisterForDrag("LeftButton")
      f:SetScript("OnDragStart", f.StartMoving)
      f:SetScript("OnDragStop", f.StopMovingOrSizing)
      local sf = CreateFrame("ScrollFrame", nil, f, "UIPanelScrollFrameTemplate")
      sf:SetPoint("TOPLEFT", 12, -32); sf:SetPoint("BOTTOMRIGHT", -32, 12)
      local eb = CreateFrame("EditBox", nil, sf)
      eb:SetMultiLine(true); eb:SetFontObject("ChatFontNormal")
      eb:SetWidth(580); eb:SetAutoFocus(false)
      eb:SetScript("OnEscapePressed", eb.ClearFocus)
      sf:SetScrollChild(eb)
      f.edit = eb
      ns.probeFrame = f
    end
    f.edit:SetText(text)
    f:Show()
  end)
  if not ok then
    ns.Print(L["Probe window could not open; output printed to chat."])
    for _, line in ipairs(out) do print(line) end
  end
end

ns.commands["probe"] = function()
  wipe(out)
  add("ConsumaBar probe  (" .. L["Probe"] .. ")")
  section("Player / client", player)
  section("API availability", apis)
  section("Talents / specs (raw returns)", talents)
  section("Mage spells", spells)
  section("Consumables in bags + tooltip lines", bags)
  section("DaylightUI hooks", daylight)
  show(table.concat(out, "\n"))
  ns.Print(L["Probe finished. Copy the text from the window and send it back."])
end

-- ---------------------------------------------------------------------------
-- /cbar probe2 : talent trees (C_Traits) and the tooltip text of food, potions
-- and bandages, which the classifier depends on.
-- ---------------------------------------------------------------------------
local function kv(t)
  if type(t) ~= "table" then return raw(t) end
  local parts = {}
  for k, v in pairs(t) do
    local tv = type(v)
    if tv == "number" or tv == "string" or tv == "boolean" then
      parts[#parts + 1] = tostring(k) .. "=" .. raw(v)
    elseif tv == "table" then
      parts[#parts + 1] = tostring(k) .. "=<table:" .. #v .. ">"
    end
  end
  table.sort(parts)
  return table.concat(parts, " ")
end

local function tryKV(label, fn, ...)
  local ok, res = pcall(fn, ...)
  add(("  %s -> %s"):format(label, ok and kv(res) or ("ERROR " .. tostring(res))))
end

local function traits(all)
  if not (C_ClassTalents and C_ClassTalents.GetActiveConfigID and C_Traits) then
    add("  no C_Traits / C_ClassTalents"); return
  end
  local cfg = C_ClassTalents.GetActiveConfigID()
  add("  configID " .. raw(cfg))
  if C_SpecializationInfo and C_SpecializationInfo.GetSpecialization then
    try("C_SpecializationInfo.GetSpecialization()", C_SpecializationInfo.GetSpecialization)
  end
  local info = C_Traits.GetConfigInfo(cfg)
  add("  config: " .. kv(info))
  for _, treeID in ipairs(info and info.treeIDs or {}) do
    add("  tree " .. raw(treeID))
    tryKV("  GetTreeInfo", C_Traits.GetTreeInfo, cfg, treeID)
    local cur = C_Traits.GetTreeCurrencyInfo and C_Traits.GetTreeCurrencyInfo(cfg, treeID, false)
    for i, c in ipairs(cur or {}) do add("   currency " .. i .. ": " .. kv(c)) end
    local nodes = C_Traits.GetTreeNodes(treeID) or {}
    add("   nodes in tree: " .. #nodes)
    local bought, shown = 0, 0
    for _, nodeID in ipairs(nodes) do
      local n = C_Traits.GetNodeInfo(cfg, nodeID)
      if n and (all or (n.currentRank or 0) > 0) then
        if (n.currentRank or 0) > 0 then bought = bought + 1 end
        if shown < 120 then
          shown = shown + 1
          local name = "?"
          local entryID = (n.activeEntry and n.activeEntry.entryID) or (n.entryIDs and n.entryIDs[1])
          if entryID then
            local e = C_Traits.GetEntryInfo(cfg, entryID)
            local d = e and e.definitionID and C_Traits.GetDefinitionInfo(e.definitionID)
            local sid = d and (d.spellID or d.overriddenSpellID)
            local si = sid and C_Spell.GetSpellInfo(sid)
            name = si and si.name or ("def " .. raw(e and e.definitionID))
          end
          add(("   node %s rank %s/%s %s posX=%s posY=%s sub=%s"):format(raw(nodeID),
            raw(n.currentRank), raw(n.maxRanks), name, raw(n.posX), raw(n.posY), raw(n.subTreeID)))
        end
      end
    end
    add("   purchased nodes: " .. bought)
  end
end

local function tooltips()
  local WANT = { [1] = true, [5] = true, [7] = true }   -- potion, food/drink, bandage
  local seen, count = {}, 0
  for bag = 0, 5 do
    for slot = 1, (C_Container.GetContainerNumSlots(bag) or 0) do
      local info = C_Container.GetContainerItemInfo(bag, slot)
      local id = info and info.itemID
      if id and not seen[id] and count < 10 then
        local _, _, _, _, _, classID, subID = C_Item.GetItemInfoInstant(id)
        if classID == 0 and WANT[subID] then
          seen[id] = true; count = count + 1
          add(("  item %s sub %s %s"):format(raw(id), raw(subID), raw(info.hyperlink)))
          local data = C_TooltipInfo.GetItemByID(id)
          for i, line in ipairs(data and data.lines or {}) do
            if i > 14 then break end
            add(("      L: %s | R: %s"):format(raw(line.leftText), raw(line.rightText)))
          end
        end
      end
    end
  end
  add("  GlobalString ITEM_CONJURED = " .. raw(_G.ITEM_CONJURED))
  add("  GlobalString ITEM_MIN_LEVEL = " .. raw(_G.ITEM_MIN_LEVEL))
end

ns.commands["probe2"] = function()
  wipe(out)
  add("ConsumaBar probe2")
  section("Talent trees (C_Traits)", traits)
  section("Tooltips of food / potions / bandages", tooltips)
  show(table.concat(out, "\n"))
  ns.Print(L["Probe finished. Copy the text from the window and send it back."])
end

-- /cbar probe3 : every talent node of the class (with its map position) and the
-- specialization calls, to work out how to tell the "spec" apart.
ns.commands["probe3"] = function()
  wipe(out)
  add("ConsumaBar probe3")
  section("All talent nodes (rank 0 = not bought)", function() traits(true) end)
  section("Specialization calls", function()
    local S = C_SpecializationInfo
    if not S then add("  no C_SpecializationInfo"); return end
    for _, fname in ipairs({ "GetNumSpecializations", "GetSpecialization" }) do
      if S[fname] then try("C_SpecializationInfo." .. fname .. "()", S[fname]) end
    end
    if S.GetSpecializationInfo then
      for i = 1, 4 do try("GetSpecializationInfo(" .. i .. ")", S.GetSpecializationInfo, i) end
    end
  end)
  show(table.concat(out, "\n"))
  ns.Print(L["Probe finished. Copy the text from the window and send it back."])
end

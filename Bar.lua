local _, ns = ...
local L = ns.L

local Bar = {}
ns.Bar = Bar

local frame = CreateFrame("Frame", "ConsumaBarFrame", UIParent)
frame:SetSize(40, 40)
frame:SetMovable(true)
frame:SetClampedToScreen(true)
Bar.frame = frame

local handle = CreateFrame("Frame", nil, frame)   -- drag handle, only without DaylightUI's mover
handle:SetSize(14, 14)
handle:SetPoint("BOTTOMLEFT", frame, "TOPLEFT", 0, 2)
handle.tex = handle:CreateTexture(nil, "OVERLAY")
handle.tex:SetAllPoints()
handle.tex:SetColorTexture(0, 1, 0, 0.7)
handle:EnableMouse(true)
handle:RegisterForDrag("LeftButton")
handle:SetScript("OnDragStart", function() frame:StartMoving() end)
handle:SetScript("OnDragStop", function()
  frame:StopMovingOrSizing()
  local p, _, _, x, y = frame:GetPoint()
  ns.db.point, ns.db.x, ns.db.y = p, x, y
end)

local buttons, dirty, retries = {}, false, 0
local moverRegistered = false

local function newButton(i)
  local b = CreateFrame("Button", "ConsumaBarButton" .. i, frame, "SecureActionButtonTemplate")
  b:RegisterForClicks("AnyUp")
  b:SetAttribute("useOnKeyDown", false)
  b:SetAttribute("type", "macro")
  ns.Skin.Setup(b)
  b:SetScript("OnEnter", function(self)
    local e = self.entry
    if not e then return end
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    if e.itemID then pcall(GameTooltip.SetItemByID, GameTooltip, e.itemID)
    elseif e.spellID then pcall(GameTooltip.SetSpellByID, GameTooltip, e.spellID) end
    GameTooltip:Show()
  end)
  b:SetScript("OnLeave", function() GameTooltip:Hide() end)
  buttons[i] = b
  return b
end

local function apply(b, e)
  b.entry = e
  if e.itemID then
    b:SetAttribute("macrotext", "/use item:" .. e.itemID)
    b.icon:SetTexture(C_Item.GetItemIconByID(e.itemID))
    b.count:SetText(e.count or "")
  else
    b:SetAttribute("macrotext", "/cast " .. e.spell)
    b.icon:SetTexture(e.icon)
    b.count:SetText("")
  end
end

function Bar.UpdateCooldowns()
  for _, b in ipairs(buttons) do
    local e = b:IsShown() and b.entry
    if e then
      pcall(function()
        if e.itemID then
          local start, duration = C_Container.GetItemCooldown(e.itemID)
          b.cooldown:SetCooldown(start, duration)
        else
          local cd = C_Spell.GetSpellCooldown(e.spellID)
          if cd then b.cooldown:SetCooldown(cd.startTime, cd.duration) end
        end
      end)
    end
  end
end

function Bar.Refresh()
  dirty = false
  if InCombatLockdown() then return end    -- redone at PLAYER_REGEN_ENABLED
  local db = ns.db
  local entries, waiting = ns.Scanner.Scan()

  local size, gap = db.size, db.spacing
  for i = 1, math.max(#entries, #buttons) do
    local e = entries[i]
    local b = buttons[i] or newButton(i)
    if e then
      local off = (i - 1) * (size + gap)
      b:SetSize(size, size)
      b:ClearAllPoints()
      if db.vertical then b:SetPoint("TOPLEFT", frame, "TOPLEFT", 0, -off)
      else b:SetPoint("TOPLEFT", frame, "TOPLEFT", off, 0) end
      apply(b, e)
      ns.Skin.Restyle(b)
      b:Show()
    else
      b.entry = nil
      b:Hide()
    end
  end
  local len = math.max(#entries, 1) * (size + gap) - gap
  if db.vertical then frame:SetSize(size, len) else frame:SetSize(len, size) end
  Bar.UpdateCooldowns()

  if waiting and retries < 5 then   -- an item's tooltip was not loaded yet
    retries = retries + 1
    C_Timer.After(1.5, Bar.Request)
  elseif not waiting then
    retries = 0
  end
end

function Bar.Request()
  if dirty then return end
  dirty = true
  C_Timer.After(0.2, Bar.Refresh)
end

function Bar.ApplyPosition()
  local db = ns.db
  if not moverRegistered then
    frame:ClearAllPoints()
    frame:SetPoint(db.point, UIParent, db.point, db.x, db.y)
  end
  handle:SetShown(not moverRegistered and not db.locked)
end

local function tryRegisterMover()
  if moverRegistered then return end
  local A = ns.Skin.API()
  if not A or not A.For then return end
  local ok, res = pcall(function()
    return A.For("ConsumaBar").RegisterMover(frame, "consumabar", "Consuma bar",
      { "CENTER", UIParent, "CENTER", 0, -200 })
  end)
  if ok and res then moverRegistered = true; Bar.ApplyPosition() end
end

ns.OnInit(function()
  Bar.ApplyPosition()
  tryRegisterMover()
  local A = ns.Skin.API()
  if A and A.On then
    pcall(A.On, "Login", tryRegisterMover, "ConsumaBar")
    pcall(A.On, "StyleChanged", Bar.Request, "ConsumaBar")
  end

  local ev = CreateFrame("Frame")
  for _, name in ipairs({ "BAG_UPDATE_DELAYED", "SPELLS_CHANGED", "PLAYER_LEVEL_UP",
      "GET_ITEM_INFO_RECEIVED", "PLAYER_REGEN_ENABLED", "BAG_UPDATE_COOLDOWN" }) do
    pcall(ev.RegisterEvent, ev, name)
  end
  ev:SetScript("OnEvent", function(_, name)
    if name == "BAG_UPDATE_COOLDOWN" then Bar.UpdateCooldowns() else Bar.Request() end
  end)
  Bar.Request()
end)

-- Slash commands
local cmds = ns.commands
cmds["refresh"] = function() ns.Classifier.Wipe(); retries = 0; Bar.Request() end
cmds["scan"] = function() ns.Scanner.Debug() end
cmds["lock"] = function() ns.db.locked = true; Bar.ApplyPosition() end
cmds["unlock"] = function() ns.db.locked = false; Bar.ApplyPosition() end
cmds["vertical"] = function() ns.db.vertical = not ns.db.vertical; Bar.Request() end
cmds["size"] = function(a) local n = tonumber(a); if n then ns.db.size = n; Bar.Request() end end
cmds["spacing"] = function(a) local n = tonumber(a); if n then ns.db.spacing = n; Bar.Request() end end
cmds["toggle"] = function(a)
  if ns.CATEGORY_LABEL[a] and ns.db.categories[a] ~= nil then
    ns.db.categories[a] = not ns.db.categories[a]
    ns.Print(a .. ": " .. tostring(ns.db.categories[a]))
    Bar.Request()
  else
    ns.Print("toggle: food, water, healthPotion, manaPotion, bandage")
  end
end

local _, ns = ...
local L = ns.L

local Bar = {}
ns.Bar = Bar

local frame = CreateFrame("Frame", "ConsumaBarFrame", UIParent)
frame:SetSize(40, 40)
frame:SetMovable(true)
frame:SetClampedToScreen(true)
Bar.frame = frame

local handle = CreateFrame("Frame", nil, frame)   -- drag handle, used when DaylightUI's mover is not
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

local buttons = {}                 -- category -> button, made once at login
local dirty, retries = false, 0
local moverRegistered = false

-- ---------------------------------------------------------------- buttons
local function bindingName(cat) return "CLICK ConsumaBarBtn_" .. cat .. ":LeftButton" end

local function makeButtons()
  for _, cat in ipairs(ns.CATEGORIES) do
    local b = CreateFrame("Button", "ConsumaBarBtn_" .. cat, frame, "SecureActionButtonTemplate")
    b.cat = cat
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
    b:Hide()
    buttons[cat] = b
  end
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

function Bar.UpdateKeys()
  for cat, b in pairs(buttons) do
    local key = ns.Cfg.Get("keys") and GetBindingKey(bindingName(cat)) or nil
    ns.Skin.SetKey(b, key)
  end
end

function Bar.UpdateCooldowns()
  for _, b in pairs(buttons) do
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

-- Button size and spacing, from the followed Daylight UI action bar when asked.
local function currentSize()
  local A, bar = ns.Skin.API(), ns.Cfg.FollowBar()
  local size, gap
  if A and bar then
    pcall(function()
      local b = A.GetActionButton(bar, 1)
      local w = b and b:GetWidth()
      if w and w > 8 then size = w * b:GetEffectiveScale() / UIParent:GetEffectiveScale() end
      local pad = A.GetSetting("ActionBars", "bars." .. bar .. ".pad")
      if type(pad) == "number" then gap = pad end
    end)
  end
  return size or ns.Cfg.Get("size"), gap or ns.Cfg.Get("spacing")
end

function Bar.Refresh()
  dirty = false
  if InCombatLockdown() then return end     -- redone at PLAYER_REGEN_ENABLED
  local vertical = ns.Cfg.Get("vertical")
  local entries, waiting = ns.Scanner.Scan()
  local size, gap = currentSize()
  Bar.ReadFade()

  local used = {}
  for i, e in ipairs(entries) do
    local b = buttons[e.cat]
    used[b] = true
    local off = (i - 1) * (size + gap)
    b:SetSize(size, size)
    b:ClearAllPoints()
    if vertical then b:SetPoint("TOPLEFT", frame, "TOPLEFT", 0, -off)
    else b:SetPoint("TOPLEFT", frame, "TOPLEFT", off, 0) end
    apply(b, e)
    ns.Skin.Restyle(b)
    b:Show()
  end
  for _, b in pairs(buttons) do
    if not used[b] then b.entry = nil; b:SetAttribute("macrotext", nil); b:Hide() end
  end
  local len = math.max(#entries, 1) * (size + gap) - gap
  if vertical then frame:SetSize(size, len) else frame:SetSize(len, size) end
  Bar.UpdateKeys()
  Bar.UpdateCooldowns()

  if waiting and retries < 6 then       -- some item's data was not loaded yet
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

-- ---------------------------------------------------------------- position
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

-- ---------------------------------------------------------------- fade
local alpha, lastOver = 1, 0
local fadeCfg = { mode = "never", alpha = 0.35, delay = 1.5 }
function Bar.ReadFade()
  fadeCfg.mode = ns.Cfg.Get("fadeMode") or "never"
  fadeCfg.alpha = ns.Cfg.Get("fadeAlpha") or 0.35
  fadeCfg.delay = ns.Cfg.Get("fadeDelay") or 1.5
end
local function fadeTick()
  local f = fadeCfg
  local now = GetTime()
  if frame:IsMouseOver() then lastOver = now end
  local combat = UnitAffectingCombat("player")
  local faded = f.mode == "always" or (f.mode == "ooc" and not combat) or (f.mode == "combat" and combat)
  if not ns.db.locked then faded = false end      -- moving it: keep it visible
  local target = (faded and (now - lastOver) > f.delay) and f.alpha or 1
  if math.abs(alpha - target) > 0.01 then
    alpha = alpha + (target - alpha) * 0.3
    frame:SetAlpha(alpha)
  elseif alpha ~= target then
    alpha = target
    frame:SetAlpha(alpha)
  end
end

-- ---------------------------------------------------------------- startup
ns.OnInit(function()
  makeButtons()
  Bar.ApplyPosition()
  tryRegisterMover()
  local A = ns.Skin.API()
  if A and A.On then
    pcall(A.On, "Login", tryRegisterMover, "ConsumaBar")
    pcall(A.On, "StyleChanged", Bar.Request, "ConsumaBar")
    pcall(A.On, "SettingChanged", function(scope)
      if scope == "ActionBars" or scope == "general" or scope == "ConsumaBar" then Bar.Request() end
    end, "ConsumaBar")
  end

  local ev = CreateFrame("Frame")
  for _, name in ipairs({ "BAG_UPDATE_DELAYED", "SPELLS_CHANGED", "PLAYER_LEVEL_UP",
      "GET_ITEM_INFO_RECEIVED", "SPELL_DATA_LOAD_RESULT", "PLAYER_REGEN_ENABLED",
      "BAG_UPDATE_COOLDOWN", "UPDATE_BINDINGS", "TRAIT_CONFIG_UPDATED",
      "ACTIVE_PLAYER_SPECIALIZATION_CHANGED", "PLAYER_TALENT_UPDATE" }) do
    pcall(ev.RegisterEvent, ev, name)
  end
  ev:SetScript("OnEvent", function(_, name)
    if name == "BAG_UPDATE_COOLDOWN" then Bar.UpdateCooldowns()
    elseif name == "UPDATE_BINDINGS" then Bar.UpdateKeys()
    else
      if name ~= "GET_ITEM_INFO_RECEIVED" and name ~= "SPELL_DATA_LOAD_RESULT" and name ~= "BAG_UPDATE_DELAYED" then
        ns.Spec.Refresh()
      end
      Bar.Request()
    end
  end)
  C_Timer.NewTicker(0.05, function() pcall(fadeTick) end)
  ns.Spec.Refresh()
  Bar.Request()
end)

-- ---------------------------------------------------------------- commands
-- With Daylight UI's panel active these only read; settings are changed there
-- (Cfg.Set says so). Without it they are the way to configure the bar.
local cmds, Cfg = ns.commands, ns.Cfg
local function num(a) return tonumber(a) end
local function set(key, value) if Cfg.Set(key, value) then Bar.Request() end end

cmds["refresh"] = function() ns.Classifier.Wipe(); retries = 0; ns.Spec.Refresh(); Bar.Request() end
cmds["scan"] = function() ns.Scanner.Debug() end
cmds["dump"] = function(a) ns.Classifier.Dump(a) end
cmds["vertical"] = function() set("vertical", not Cfg.Get("vertical")) end
cmds["size"] = function(a) if num(a) then set("size", num(a)) end end
cmds["spacing"] = function(a) if num(a) then set("spacing", num(a)) end end
cmds["alpha"] = function(a) local n = num(a); if n then set("fadeAlpha", math.max(0, math.min(1, n))) end end
cmds["keys"] = function() set("keys", not Cfg.Get("keys")) end

cmds["unlock"] = function()
  if moverRegistered then
    ns.Print("Daylight UI holds this bar's position: use /dui unlock (grid and magnets), then /dui unlock again to lock.")
    return
  end
  ns.db.locked = false; Bar.ApplyPosition()
end
cmds["lock"] = function() ns.db.locked = true; Bar.ApplyPosition() end

cmds["follow"] = function(a)
  a = a:lower()
  if a == "" then ns.Print("follow <bar>: main, bar2, left, right, bar5-bar8 | follow off") return end
  set("followBar", a)
end

cmds["fade"] = function(a)
  a = a:lower()
  if a == "never" or a == "ooc" or a == "combat" or a == "always" then set("fadeMode", a)
  else ns.Print("fade never | ooc (faded out of combat) | combat (faded in combat) | always; mouse over = opaque") end
end

cmds["toggle"] = function(a)
  if ns.CATEGORY_LABEL[a] then set("show." .. a, not Cfg.Enabled(a))
  else ns.Print("toggle: " .. table.concat(ns.CATEGORIES, ", ")) end
end

-- /cbar order food,water,buffFood,...
cmds["order"] = function(a)
  local i = 0
  for c in a:gmatch("[%w]+") do
    for _, known in ipairs(ns.CATEGORIES) do
      if known:lower() == c:lower() then i = i + 1; Cfg.Set("order.slot" .. i, known) end
    end
  end
  if i == 0 then ns.Print("order <list>: " .. table.concat(ns.CATEGORIES, ",")) else Bar.Request() end
end

cmds["spec"] = function()
  ns.Spec.Refresh()
  local prio, label = ns.Spec.Priority()
  local pts = ns.Spec.points and table.concat(ns.Spec.points, "/") or "?"
  ns.Print(("talent points per tree: %s  ->  %s  |  buff-food priority: %s"):format(
    pts, tostring(label), table.concat(prio, " > ")))
end

-- /cbar stats intellect,spellpower,spirit  |  /cbar stats auto
cmds["stats"] = function(a)
  if a == "" or a == "auto" then
    set("statMode", "auto")
  else
    local n = 0
    for s in a:gmatch("[%a]+") do
      n = n + 1
      if n <= 3 then Cfg.Set("stat." .. ({ "first", "second", "third" })[n], s:lower()) end
    end
    set("statMode", "manual")
  end
  cmds["spec"]()
end

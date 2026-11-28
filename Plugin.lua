-- Daylight UI plugin: puts the settings on Daylight UI's options window (a
-- "ConsumaBar" page under Plugins). Does nothing when Daylight UI is absent
-- or too old; the addon then keeps its settings in ConsumaBarDB.
local _, ns = ...
local L = ns.L

local D = _G.DaylightUI
local API = D and D.API
if type(API) ~= "table" or API.major ~= 1 or (API.minor or 0) < 3 then return end
if not (D.RegisterPlugin and D.RegisterModule) then return end

local function categoryValues()
  local v = {}
  for _, c in ipairs(ns.CATEGORIES) do v[c] = ns.CATEGORY_LABEL[c] end
  return v
end

local STATS = {
  none = L["(none)"], intellect = L["Intellect"], spirit = L["Spirit"], stamina = L["Stamina"],
  strength = L["Strength"], agility = L["Agility"], attackpower = L["Attack power"],
  spellpower = L["Spell power"],
}
local BARS = {
  off = L["Manual size"], main = L["Main bar"], bar2 = L["Bar 2"], left = L["Left bar"],
  right = L["Right bar"], bar5 = L["Bar 5"], bar6 = L["Bar 6"], bar7 = L["Bar 7"], bar8 = L["Bar 8"],
}

local function toggles()
  local items = {}
  for _, c in ipairs(ns.CATEGORIES) do
    items[#items + 1] = { type = "toggle", key = "show." .. c, label = ns.CATEGORY_LABEL[c] }
  end
  items[#items + 1] = { type = "toggle", key = "keys", label = L["Show key bindings"],
    desc = L["Set the keys in Options > Key Bindings > AddOns > ConsumaBar."] }
  return items
end

local function slots()
  local items = {}
  for i = 1, #ns.CATEGORIES do
    items[#items + 1] = { type = "dropdown", key = "order.slot" .. i,
      label = L["Position"] .. " " .. i, values = categoryValues() }
  end
  return items
end

local function notFollowingOff(get) return get("followBar") ~= "off" end
local function notMage() return select(2, UnitClass("player")) ~= "MAGE" end

local page = {
  id = "main",
  label = L["Consuma bar"],
  desc = L["The best food, water, potion and bandage in your bags, one button each."],
  groups = {
    { label = L["Layout"], items = {
      { type = "toggle", key = "vertical", label = L["Vertical"], desc = L["Stack the buttons top to bottom."] },
      { type = "dropdown", key = "followBar", label = L["Size follows"],
        desc = L["Use the button size and spacing of a Daylight UI action bar."], values = BARS },
      { type = "slider", key = "size", label = L["Button size"], min = 20, max = 80, step = 1, unit = "px",
        disabled = notFollowingOff },
      { type = "slider", key = "spacing", label = L["Spacing"], min = 0, max = 20, step = 1, unit = "px",
        disabled = notFollowingOff },
    } },
    { label = L["Fade"], items = {
      { type = "dropdown", key = "fadeMode", label = L["Fade when"],
        desc = L["The mouse over the bar always makes it opaque."],
        values = { never = L["Never"], ooc = L["Out of combat"], combat = L["In combat"], always = L["Always"] } },
      { type = "slider", key = "fadeAlpha", label = L["Faded opacity"], min = 0, max = 1, step = 0.05,
        disabled = function(get) return get("fadeMode") == "never" end },
      { type = "slider", key = "fadeDelay", label = L["Delay before fading"], min = 0, max = 5, step = 0.5,
        disabled = function(get) return get("fadeMode") == "never" end },
    } },
    { label = L["Buttons"], items = toggles() },
    { label = L["Order"], items = slots() },
    { label = L["Mage"], items = {
      { type = "toggle", key = "mageConjuredFirst", label = L["Conjured first"],
        desc = L["Use your conjured food and water; with none left, show the conjure spell."],
        hidden = notMage },
    } },
    { label = L["Buff food"], items = {
      { type = "dropdown", key = "statMode", label = L["Stat priority"],
        desc = L["Automatic follows your class and the talent tree with the most points."],
        values = { auto = L["Automatic"], manual = L["Manual"] } },
      { type = "dropdown", key = "stat.first", label = L["First stat"], values = STATS,
        disabled = function(get) return get("statMode") ~= "manual" end },
      { type = "dropdown", key = "stat.second", label = L["Second stat"], values = STATS,
        disabled = function(get) return get("statMode") ~= "manual" end },
      { type = "dropdown", key = "stat.third", label = L["Third stat"], values = STATS,
        disabled = function(get) return get("statMode") ~= "manual" end },
      { type = "button", label = L["Show detected talent tree"], func = function() ns.commands["spec"]() end },
    } },
  },
}

local ok, err = pcall(function()
  D:RegisterPlugin("ConsumaBar", {
    needs = { 1, 3 },
    short = L["Consum."],
    color = "66ccff",
    blurb = L["The best food, water, potion and bandage in your bags, one button each."],
  })
  D:RegisterModule("ConsumaBar", {
    plugin = "ConsumaBar",
    label = L["Consuma bar"],
    defaults = ns.panelDefaults,
    options = { pages = { page } },
  })
end)
if ok then
  ns.plugin = true
else
  ns.Print("Daylight UI plugin registration failed: " .. tostring(err))
end

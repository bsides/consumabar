local _, ns = ...
local L = ns.L

-- Default order on the bar is the order of this list (changeable in the options).
ns.CATEGORIES = { "food", "water", "buffFood", "healthPotion", "manaPotion", "bandage", "miscBuff" }
ns.CATEGORY_LABEL = {
  food = L["Food"], buffFood = L["Buff food"], water = L["Water"],
  healthPotion = L["Health potion"], manaPotion = L["Mana potion"], bandage = L["Bandage"], miscBuff = L["Other buffs"],
}

-- Key binding names (Bindings.xml): one per category button.
BINDING_HEADER_CONSUMABAR = "ConsumaBar"
for _, cat in ipairs(ns.CATEGORIES) do
  _G["BINDING_NAME_CLICK ConsumaBarBtn_" .. cat .. ":LeftButton"] = ns.CATEGORY_LABEL[cat]
end

-- Mage conjure spells, by rank-1 spell ID (seen in the probe). The client gives
-- the localized name from the ID, and casting by name uses the highest rank.
ns.MAGE_SPELLS = { food = 990, water = 5506 }

-- Buff-food stat priorities, best first, per class and talent tree (trees are
-- numbered left to right, as in the talent window). A first draft: edit freely,
-- or override it for good with /cbar stats a,b,c. Stat keys: intellect, spirit,
-- stamina, strength, agility, attackpower, spellpower.
local CASTER = { "spellpower", "intellect", "spirit", "stamina" }
local HEALER = { "spirit", "intellect", "spellpower", "stamina" }
local MELEE  = { "strength", "attackpower", "agility", "stamina" }
local AGI    = { "agility", "attackpower", "strength", "stamina" }
local TANK   = { "stamina", "strength", "agility" }
ns.STAT_PROFILES = {
  MAGE    = { { name = "Arcane", stats = { "intellect", "spellpower", "spirit", "stamina" } },
              { name = "Fire",   stats = CASTER },
              { name = "Frost",  stats = CASTER }, default = CASTER },
  WARLOCK = { { name = "Affliction", stats = { "spellpower", "stamina", "intellect", "spirit" } },
              { name = "Demonology", stats = { "spellpower", "stamina", "intellect", "spirit" } },
              { name = "Destruction", stats = { "spellpower", "intellect", "stamina", "spirit" } },
              default = CASTER },
  PRIEST  = { { name = "Discipline", stats = { "intellect", "spirit", "spellpower", "stamina" } },
              { name = "Holy", stats = HEALER },
              { name = "Shadow", stats = { "spellpower", "spirit", "intellect", "stamina" } }, default = HEALER },
  PALADIN = { { name = "Holy", stats = { "intellect", "spirit", "spellpower", "stamina" } },
              { name = "Protection", stats = TANK },
              { name = "Retribution", stats = MELEE }, default = MELEE },
  SHAMAN  = { { name = "Elemental", stats = CASTER },
              { name = "Enhancement", stats = MELEE },
              { name = "Restoration", stats = HEALER }, default = CASTER },
  DRUID   = { { name = "Balance", stats = CASTER },
              { name = "Feral", stats = AGI },
              { name = "Restoration", stats = HEALER }, default = HEALER },
  WARRIOR = { { name = "Arms", stats = MELEE }, { name = "Fury", stats = MELEE },
              { name = "Protection", stats = TANK }, default = MELEE },
  ROGUE   = { { name = "Assassination", stats = AGI }, { name = "Combat", stats = AGI },
              { name = "Subtlety", stats = AGI }, default = AGI },
  HUNTER  = { { name = "Beast Mastery", stats = AGI }, { name = "Marksmanship", stats = AGI },
              { name = "Survival", stats = AGI }, default = AGI },
}

-- Everything the options panel can change. With Daylight UI these live in its
-- profile; without it they are kept in ConsumaBarDB.
ns.panelDefaults = {
  vertical = false,
  followBar = "main",         -- "off" = use size/spacing below; or a Daylight UI action bar key
  size = 36, spacing = 4,
  keys = true,                -- key binding text on the buttons
  fadeMode = "never",         -- never | ooc | combat | always
  fadeAlpha = 0.35, fadeDelay = 1.5,
  mageConjuredFirst = true,
  statMode = "auto",          -- auto = by class and talent tree | manual = the three stats below
  stat = { first = "intellect", second = "spellpower", third = "spirit" },
  show = { food = true, water = true, buffFood = true, healthPotion = true,
           manaPotion = true, bandage = true, miscBuff = false },
  order = {},                 -- filled below: slot1..slotN = ns.CATEGORIES
}
for i, cat in ipairs(ns.CATEGORIES) do ns.panelDefaults.order["slot" .. i] = cat end

-- Panel settings plus what only the addon itself keeps (position, lock).
ns.defaults = {
  point = "CENTER", x = 0, y = -200, locked = true,
}
local function copyInto(dst, src)
  for k, v in pairs(src) do
    if type(v) == "table" then dst[k] = {}; copyInto(dst[k], v) else dst[k] = v end
  end
end
copyInto(ns.defaults, ns.panelDefaults)

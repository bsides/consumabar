local _, ns = ...
local L = ns.L

ns.CATEGORIES = { "food", "buffFood", "water", "healthPotion", "manaPotion", "bandage" }
ns.CATEGORY_LABEL = {
  food = L["Food"], buffFood = L["Buff food"], water = L["Water"],
  healthPotion = L["Health potion"], manaPotion = L["Mana potion"], bandage = L["Bandage"],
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

ns.defaults = {
  size = 36, spacing = 4, vertical = false, locked = true,
  point = "CENTER", x = 0, y = -200,
  followBar = "main",         -- size and spacing follow this Daylight UI action bar; false = manual
  keys = true,                -- show key binding text on the buttons
  fade = { mode = "never", alpha = 0.35, delay = 1.5 },   -- never | ooc | combat | always
  mageConjuredFirst = true,
  manualStats = false,        -- false = automatic by class and talent tree; or a list of stat keys
  categories = { food = true, buffFood = true, water = true, healthPotion = true, manaPotion = true, bandage = true },
}

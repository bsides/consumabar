local _, ns = ...
local L = ns.L

ns.CATEGORIES = { "food", "water", "healthPotion", "manaPotion", "bandage" }
ns.CATEGORY_LABEL = {
  food = L["Food"], water = L["Water"], healthPotion = L["Health potion"],
  manaPotion = L["Mana potion"], bandage = L["Bandage"], buffFood = L["Buff food"],
}

-- Mage conjure spells, by rank-1 spell ID (seen in the probe). The client gives
-- the localized name from the ID, and casting by name uses the highest rank.
ns.MAGE_SPELLS = { food = 990, water = 5506 }

ns.defaults = {
  size = 36, spacing = 4, vertical = false, locked = true,
  point = "CENTER", x = 0, y = -200,
  mageConjuredFirst = true,
  categories = { food = true, water = true, healthPotion = true, manaPotion = true, bandage = true },
}

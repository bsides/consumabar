-- Source strings. The key IS the English text; this file lists them in one
-- place for translators. A translation lives in Locales/<locale>.lua and only
-- needs the keys it changes.
local _, ns = ...
local L = ns.L

L["Commands:"] = "Commands:"
L["Food"] = "Food"
L["Water"] = "Water"
L["Health potion"] = "Health potion"
L["Mana potion"] = "Mana potion"
L["Bandage"] = "Bandage"
L["Buff food"] = "Buff food"
L["Other buffs"] = "Other buffs"
L["Probe"] = "Probe"
L["Probe finished. Copy the text from the window and send it back."] = "Probe finished. Copy the text from the window and send it back."
L["Probe window could not open; output printed to chat."] = "Probe window could not open; output printed to chat."

-- Options panel (Plugin.lua) and messages
for _, k in ipairs({
  "(none)", "Intellect", "Spirit", "Stamina", "Strength", "Agility", "Attack power", "Spell power",
  "Manual size", "Main bar", "Bar 2", "Left bar", "Right bar", "Bar 5", "Bar 6", "Bar 7", "Bar 8",
  "Show key bindings", "Set the keys in Options > Key Bindings > AddOns > ConsumaBar.",
  "Position", "Consuma bar", "The best food, water, potion and bandage in your bags, one button each.",
  "Layout", "Vertical", "Stack the buttons top to bottom.", "Size follows",
  "Use the button size and spacing of a Daylight UI action bar.", "Button size", "Spacing",
  "Fade", "Fade when", "The mouse over the bar always makes it opaque.", "Never", "Out of combat",
  "In combat", "Always", "Faded opacity", "Delay before fading", "Buttons", "Order", "Mage",
  "Conjured first", "Use your conjured food and water; with none left, show the conjure spell.",
  "Stat priority", "Automatic follows your class and the talent tree with the most points.",
  "Automatic", "Manual", "First stat", "Second stat", "Third stat", "Show detected talent tree",
  "Consum.", "This setting lives in the Daylight UI options: Plugins > ConsumaBar.",
}) do L[k] = k end

-- Tooltip patterns. Lowercase Lua patterns matched against the lowercased
-- tooltip text. Translate these for a non-English client, or item
-- classification will not work there.
L["PAT_RESTORES_HEALTH"] = "restores %d+ health"
L["PAT_RESTORES_HEALTH_RANGE"] = "restores %d+ to %d+ health"
L["PAT_RESTORES_MANA"] = "restores %d+ mana"
L["PAT_RESTORES_MANA_RANGE"] = "restores %d+ to %d+ mana"
L["PAT_WELLFED"] = "well fed"
L["PAT_INCREASES"] = "increases "
L["PAT_CONJURED"] = "conjured"
L["PAT_SEATED"] = "remain seated"
L["PAT_RESTORES_RANGE"] = "restores (%d+) to (%d+)"
L["PAT_RESTORES"] = "restores (%d+)"
L["PAT_HEALS"] = "heals (%d+)"
L["PAT_REQUIRES_LEVEL"] = "requires level (%d+)"

-- Buff stats: lowercase Lua patterns with ONE capture (the amount). Only
-- positive effects are listed, so "decreases your stamina by 5" is ignored.
L["PAT_STAT_intellect"] = { "increases your intellect by (%d+)", "increases intellect by (%d+)", "gain (%d+) intellect" }
L["PAT_STAT_spirit"] = { "increases your spirit by (%d+)", "increases spirit by (%d+)", "gain (%d+) spirit" }
L["PAT_STAT_stamina"] = { "increases your stamina by (%d+)", "increases stamina by (%d+)", "gain (%d+) stamina" }
L["PAT_STAT_strength"] = { "increases your strength by (%d+)", "increases strength by (%d+)", "gain (%d+) strength" }
L["PAT_STAT_agility"] = { "increases your agility by (%d+)", "increases agility by (%d+)", "gain (%d+) agility" }
L["PAT_STAT_attackpower"] = { "gain (%d+) attack power", "increases attack power by (%d+)", "increases your attack power by (%d+)" }
L["PAT_STAT_spellpower"] = { "magical spells and effects by up to (%d+)", "gain (%d+) spell power", "increases spell power by (%d+)", "increases your spell power by (%d+)" }

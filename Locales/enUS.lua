-- Source strings. The key IS the English text; this file lists them in one
-- place for translators. A translation lives in Locales/<locale>.lua and only
-- needs the keys it changes.
local _, ns = ...
local L = ns.L

L["Commands: scan, refresh, spec, stats, dump, lock, unlock, size, spacing, follow, vertical, fade, alpha, keys, toggle, probe, probe2, probe3"] = "Commands: scan, refresh, spec, stats, dump, lock, unlock, size, spacing, follow, vertical, fade, alpha, keys, toggle, probe, probe2, probe3"
L["Food"] = "Food"
L["Water"] = "Water"
L["Health potion"] = "Health potion"
L["Mana potion"] = "Mana potion"
L["Bandage"] = "Bandage"
L["Buff food"] = "Buff food"
L["Probe"] = "Probe"
L["Probe finished. Copy the text from the window and send it back."] = "Probe finished. Copy the text from the window and send it back."
L["Probe window could not open; output printed to chat."] = "Probe window could not open; output printed to chat."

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

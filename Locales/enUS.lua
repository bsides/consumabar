-- Source strings. The key IS the English text; this file lists them in one
-- place for translators. A translation lives in Locales/<locale>.lua and only
-- needs the keys it changes.
local _, ns = ...
local L = ns.L

L["Commands: scan, refresh, lock, unlock, size N, spacing N, vertical, toggle <category>, probe, probe2, probe3"] = "Commands: scan, refresh, lock, unlock, size N, spacing N, vertical, toggle <category>, probe, probe2, probe3"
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
L["PAT_RESTORES_RANGE"] = "restores (%d+) to (%d+)"
L["PAT_RESTORES"] = "restores (%d+)"
L["PAT_HEALS"] = "heals (%d+)"
L["PAT_REQUIRES_LEVEL"] = "requires level (%d+)"

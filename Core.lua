local ADDON, ns = ...
ns.name = ADDON

-- Every user-facing string goes through ns.L. A missing translation falls back
-- to the key itself, which is the English text, so enUS never breaks.
ns.L = setmetatable({}, { __index = function(_, key) return key end })
local L = ns.L

ns.commands = {}   -- name -> function(args); modules add theirs

function ns.Print(...)
  print("|cff66ccffConsumaBar|r:", ...)
end

local frame = CreateFrame("Frame")
frame:RegisterEvent("ADDON_LOADED")
frame:SetScript("OnEvent", function(_, _, name)
  if name ~= ADDON then return end
  ConsumaBarDB = ConsumaBarDB or {}
  ns.db = ConsumaBarDB
end)

SLASH_CONSUMABAR1, SLASH_CONSUMABAR2 = "/cbar", "/consumabar"
SlashCmdList["CONSUMABAR"] = function(msg)
  local cmd, args = (msg or ""):match("^(%S*)%s*(.-)$")
  local fn = ns.commands[cmd:lower()]
  if fn then
    fn(args)
  else
    ns.Print(L["Usage: /cbar probe"])
  end
end

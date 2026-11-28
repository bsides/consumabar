local ADDON, ns = ...
ns.name = ADDON

-- Every user-facing string goes through ns.L. A missing translation falls back
-- to the key itself (the English text), so enUS never breaks.
ns.L = setmetatable({}, { __index = function(_, key) return key end })

ns.commands = {}   -- name -> function(args); modules add theirs
ns.inits = {}      -- run once at PLAYER_LOGIN, in file order
function ns.OnInit(fn) ns.inits[#ns.inits + 1] = fn end

function ns.Print(...)
  print("|cff66ccffConsumaBar|r:", ...)
end

local function merge(dst, src)
  for k, v in pairs(src) do
    if type(v) == "table" then
      if type(dst[k]) ~= "table" then dst[k] = {} end
      merge(dst[k], v)
    elseif dst[k] == nil then
      dst[k] = v
    end
  end
end

local frame = CreateFrame("Frame")
frame:RegisterEvent("ADDON_LOADED")
frame:RegisterEvent("PLAYER_LOGIN")
frame:SetScript("OnEvent", function(_, event, name)
  if event == "ADDON_LOADED" and name == ADDON then
    ConsumaBarDB = ConsumaBarDB or {}
    merge(ConsumaBarDB, ns.defaults)
    ns.db = ConsumaBarDB
  elseif event == "PLAYER_LOGIN" then
    for _, fn in ipairs(ns.inits) do
      local ok, err = pcall(fn)
      if not ok then ns.Print("init error: " .. tostring(err)) end
    end
  end
end)

SLASH_CONSUMABAR1, SLASH_CONSUMABAR2 = "/cbar", "/consumabar"
SlashCmdList["CONSUMABAR"] = function(msg)
  local cmd, args = (msg or ""):match("^(%S*)%s*(.-)$")
  local fn = ns.commands[cmd:lower()]
  if fn then
    fn(args)
  else
    ns.Print(ns.L["Commands:"] .. " scan, refresh, spec, stats, order, dump, lock, unlock, size, spacing, follow, vertical, fade, alpha, keys, toggle, probe, probe2, probe3")
  end
end

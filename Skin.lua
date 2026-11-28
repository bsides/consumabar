-- Button look. With DaylightUI installed the buttons wear its shell, font and
-- colors through its public DaylightUI.API; without it, a plain dark frame.
local _, ns = ...
local Skin = {}
ns.Skin = Skin

local BORDER = 2

function Skin.API()
  local D = _G.DaylightUI
  local A = D and D.API
  if type(A) == "table" and A.major == 1 then return A end
end

-- Once per button, out of combat.
function Skin.Setup(btn)
  local art = CreateFrame("Frame", nil, btn)   -- our pieces sit above any shell
  art:SetAllPoints(btn)
  art:SetFrameLevel(btn:GetFrameLevel() + 5)
  art:EnableMouse(false)
  btn.art = art

  btn.icon = art:CreateTexture(nil, "ARTWORK")
  btn.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)

  btn.cooldown = CreateFrame("Cooldown", nil, art, "CooldownFrameTemplate")
  btn.cooldown:SetDrawEdge(false)
  btn.cooldown:EnableMouse(false)

  btn.count = art:CreateFontString(nil, "OVERLAY")
  btn.count:SetPoint("BOTTOMRIGHT", -3, 3)
  btn.key = art:CreateFontString(nil, "OVERLAY")
  btn.key:SetPoint("TOPLEFT", 3, -3)

  btn.bg = btn:CreateTexture(nil, "BACKGROUND")
  btn.bg:SetAllPoints()
  btn.bg:SetColorTexture(0, 0, 0, 0.8)

  Skin.Restyle(btn)
end

-- After a size change or when the player changes DaylightUI's look; out of combat.
function Skin.Restyle(btn)
  local A = Skin.API()
  btn.icon:ClearAllPoints()
  btn.icon:SetPoint("TOPLEFT", BORDER, -BORDER)
  btn.icon:SetPoint("BOTTOMRIGHT", -BORDER, BORDER)
  btn.cooldown:ClearAllPoints()
  btn.cooldown:SetAllPoints(btn.icon)
  btn.bg:SetShown(A == nil)
  local fontSet = false
  if A then
    pcall(A.Skin, btn, { borderPx = BORDER })
    fontSet = pcall(function()
      local font = A.Font()
      btn.count:SetFont(font, 13, "OUTLINE")
      btn.key:SetFont(font, 11, "OUTLINE")
      local c = A.Colors().VALUE
      local r, g, b = c[1] or c.r, c[2] or c.g, c[3] or c.b
      btn.count:SetTextColor(r, g, b)
      btn.key:SetTextColor(r, g, b)
    end)
  end
  if not fontSet then
    btn.count:SetFontObject("NumberFontNormal")
    btn.key:SetFontObject("NumberFontNormalSmall")
  end
end

local function short(key)
  return (key:gsub("ALT%-", "A"):gsub("CTRL%-", "C"):gsub("SHIFT%-", "S")
             :gsub("NUMPAD", "N"):gsub("BUTTON", "M"):gsub("MOUSEWHEELUP", "WU"):gsub("MOUSEWHEELDOWN", "WD"))
end

function Skin.SetKey(btn, key)
  btn.key:SetText(key and short(key) or "")
end

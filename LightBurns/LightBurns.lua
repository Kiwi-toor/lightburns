local HOLY = 2
local COOLDOWN = 30
local CHANCE = 0.35

local EMOTES = { "CRY", "MOAN", "GROAN", "GASP", "WHINE" }
local LINES = {
  "The Light sears your rotting flesh!",
  "Your bones smoulder.",
  "It burns... it always burns.",
  "Something in your ribcage sizzles.",
  "The Light remembers what you are.",
  "Faith hurts. Literally.",
}

local enabled, last, flash = false, 0, nil

local function isUndeadPaladin()
  local _, class = UnitClass("player")
  local _, race = UnitRace("player")
  return class == "PALADIN" and race == "Scourge"
end

local function showFlash()
  if not flash then
    flash = CreateFrame("Frame", nil, UIParent)
    flash:SetAllPoints(UIParent)
    flash:SetFrameStrata("BACKGROUND")
    local t = flash:CreateTexture(nil, "BACKGROUND")
    t:SetAllPoints()
    t:SetColorTexture(1, 0.55, 0.15, 0.25)
    flash:SetScript("OnUpdate", function(self, elapsed)
      local a = self:GetAlpha() - elapsed * 1.5
      if a <= 0 then self:Hide() else self:SetAlpha(a) end
    end)
  end
  flash:SetAlpha(1)
  flash:Show()
end

local function burn(force)
  local now = GetTime()
  if not force then
    if now - last < COOLDOWN or math.random() > CHANCE then return end
  end
  last = now
  DoEmote(EMOTES[math.random(#EMOTES)])
  UIErrorsFrame:AddMessage(LINES[math.random(#LINES)], 1, 0.45, 0.1)
  showFlash()
end

local f = CreateFrame("Frame")
f:RegisterEvent("PLAYER_LOGIN")
f:RegisterEvent("COMBAT_LOG_EVENT_UNFILTERED")
f:SetScript("OnEvent", function(_, event)
  if event == "PLAYER_LOGIN" then
    LightBurnsDB = LightBurnsDB or { on = true }
    enabled = isUndeadPaladin()
    return
  end
  if not enabled or not LightBurnsDB.on then return end
  local _, sub, _, sourceGUID, _, _, _, _, _, _, _, _, _, school = CombatLogGetCurrentEventInfo()
  if sub == "SPELL_CAST_SUCCESS" and sourceGUID == UnitGUID("player")
    and school and bit.band(school, HOLY) > 0 then
    burn(false)
  end
end)

SLASH_LIGHTBURNS1 = "/lightburns"
SlashCmdList.LIGHTBURNS = function(msg)
  msg = (msg or ""):lower()
  if msg == "test" then
    burn(true)
  else
    LightBurnsDB.on = not LightBurnsDB.on
    print("LightBurns " .. (LightBurnsDB.on and "on" or "off")
      .. (enabled and "" or " (only works on Undead paladins)"))
  end
end

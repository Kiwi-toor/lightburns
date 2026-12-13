local ADDON = ...

local SCHOOL_HOLY = 2
local DEFAULTS = { on = true, chance = 35, cooldown = 30 }

local EMOTES = { "CRY", "MOAN", "GROAN", "GASP", "WHINE" }
local LINES = {
  "The Light sears your rotting flesh!",
  "Your bones smoulder.",
  "It burns... it always burns.",
  "Something in your ribcage sizzles.",
  "The Light remembers what you are.",
  "Faith hurts. Literally.",
}

local db
local active, playerGUID = false, nil
local lastBurn = 0
local lastPick = {}
local flash

local function say(msg) print("|cffF28C28LightBurns|r " .. msg) end

local function isUndeadPaladin()
  local _, class = UnitClass("player")
  local _, race = UnitRace("player")
  return class == "PALADIN" and race == "Scourge"
end

local function pick(list)
  local i = math.random(#list)
  if #list > 1 and i == lastPick[list] then i = i % #list + 1 end
  lastPick[list] = i
  return list[i]
end

local function showFlash()
  if not flash then
    flash = CreateFrame("Frame", nil, UIParent)
    flash:SetAllPoints(UIParent)
    flash:SetFrameStrata("BACKGROUND")
    local texture = flash:CreateTexture(nil, "BACKGROUND")
    texture:SetAllPoints()
    texture:SetColorTexture(1, 0.55, 0.15, 0.25)
    flash:SetScript("OnUpdate", function(self, elapsed)
      local alpha = self:GetAlpha() - elapsed * 1.5
      if alpha <= 0 then self:Hide() else self:SetAlpha(alpha) end
    end)
  end
  flash:SetAlpha(1)
  flash:Show()
end

local function burn()
  lastBurn = GetTime()
  DoEmote(pick(EMOTES))
  UIErrorsFrame:AddMessage(pick(LINES), 1, 0.45, 0.1)
  showFlash()
end

local function maybeBurn()
  if not db.on or GetTime() - lastBurn < db.cooldown then return end
  if math.random() * 100 >= db.chance then return end
  burn()
end

local handlers = {}

function handlers.ADDON_LOADED(frame, name)
  if name ~= ADDON then return end
  LightBurnsDB = LightBurnsDB or {}
  for k, v in pairs(DEFAULTS) do
    if LightBurnsDB[k] == nil then LightBurnsDB[k] = v end
  end
  db = LightBurnsDB
  frame:UnregisterEvent("ADDON_LOADED")
end

function handlers.PLAYER_LOGIN(frame)
  active = isUndeadPaladin()
  if active then
    playerGUID = UnitGUID("player")
    frame:RegisterEvent("COMBAT_LOG_EVENT_UNFILTERED")
  end
end

function handlers.COMBAT_LOG_EVENT_UNFILTERED()
  local _, subevent, _, sourceGUID, _, _, _, _, _, _, _, _, _, school = CombatLogGetCurrentEventInfo()
  if subevent ~= "SPELL_CAST_SUCCESS" or sourceGUID ~= playerGUID then return end
  if school and bit.band(school, SCHOOL_HOLY) ~= 0 then maybeBurn() end
end

local frame = CreateFrame("Frame")
frame:RegisterEvent("ADDON_LOADED")
frame:RegisterEvent("PLAYER_LOGIN")
frame:SetScript("OnEvent", function(self, event, ...) handlers[event](self, ...) end)

local function setNumber(key, arg, min, max, label, unit)
  local value = tonumber(arg)
  if not value or value < min or value > max then
    return say(("%s is %d%s. Change it with /lightburns %s <%d-%d>"):format(label, db[key], unit, key, min, max))
  end
  db[key] = math.floor(value)
  say(("%s set to %d%s"):format(label, db[key], unit))
end

local commands = {}

function commands.on() db.on = true; say("on") end
function commands.off() db.on = false; say("off") end
function commands.test() burn() end
function commands.chance(arg) setNumber("chance", arg, 0, 100, "chance per Holy cast", "%") end
function commands.cooldown(arg) setNumber("cooldown", arg, 0, 3600, "cooldown", "s") end

local function help()
  say((db.on and "is on" or "is off") .. (active and "" or ", but only reacts on Undead paladins"))
  print(("  chance %d%% per Holy cast, at most once every %ds"):format(db.chance, db.cooldown))
  print("  /lightburns on | off")
  print("  /lightburns test: react right now")
  print("  /lightburns chance <0-100>")
  print("  /lightburns cooldown <seconds>")
end

SLASH_LIGHTBURNS1 = "/lightburns"
SlashCmdList.LIGHTBURNS = function(msg)
  local cmd, arg = (msg or ""):lower():match("^%s*(%S*)%s*(.-)%s*$")
  local run = commands[cmd]
  if run then run(arg) else help() end
end

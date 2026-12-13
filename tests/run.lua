local dir = arg[0]:match("(.*/)tests/") or "./"

local now, rand = 1000, 0
local class, race = "PALADIN", "Scourge"
local emotes, messages, cleu, handler = {}, {}, {}, nil

local function frame()
  local fr = {}
  function fr:RegisterEvent() end
  function fr:SetScript(name, fn) if name == "OnEvent" then handler = handler or fn end end
  function fr:SetAllPoints() end
  function fr:SetFrameStrata() end
  function fr:SetAlpha(a) self.alpha = a end
  function fr:GetAlpha() return self.alpha or 1 end
  function fr:Show() self.shown = true end
  function fr:Hide() self.shown = false end
  function fr:CreateTexture() return { SetAllPoints = function() end, SetColorTexture = function() end } end
  return fr
end

function GetTime() return now end
function UnitClass() return "Paladin", class end
function UnitRace() return "Undead", race end
function UnitGUID() return "Player-1" end
function DoEmote(t) emotes[#emotes + 1] = t end
function CreateFrame() return frame() end
function CombatLogGetCurrentEventInfo() return table.unpack(cleu) end
function print() end
UIParent = {}
UIErrorsFrame = { AddMessage = function(_, m) messages[#messages + 1] = m end }
bit = { band = function(a, b) return a & b end }
SlashCmdList = {}
math.random = function(n) if n then return 1 end return rand end

dofile(dir .. "LightBurns/LightBurns.lua")

local function cast(school, sub, source)
  cleu = { 0, sub or "SPELL_CAST_SUCCESS", false, source or "Player-1", "Me", 0, 0, "", "", 0, 0, 0, "Holy Light", school }
  handler(nil, "COMBAT_LOG_EVENT_UNFILTERED")
end
local function login() handler(nil, "PLAYER_LOGIN") end

local passed, failed = 0, 0
local function test(name, fn)
  for k in pairs(emotes) do emotes[k] = nil end
  for k in pairs(messages) do messages[k] = nil end
  now, rand, class, race = now + 1000, 0, "PALADIN", "Scourge"
  login()
  local ok, err = pcall(fn)
  if ok then passed = passed + 1; io.write("ok   ", name, "\n")
  else failed = failed + 1; io.write("FAIL ", name, ": ", tostring(err), "\n") end
end
local function eq(a, b, m) if a ~= b then error((m or "") .. " expected " .. tostring(b) .. ", got " .. tostring(a), 2) end end

test("Holy cast by an Undead paladin burns", function()
  cast(2)
  eq(#emotes, 1); eq(emotes[1], "CRY"); eq(#messages, 1)
end)

test("multi-school spell with Holy counts", function()
  cast(2 | 4)
  eq(#emotes, 1)
end)

test("non-Holy spells do nothing", function()
  cast(1); cast(4)
  eq(#emotes, 0)
end)

test("other subevents and other casters are ignored", function()
  cast(2, "SPELL_HEAL"); cast(2, nil, "Player-2")
  eq(#emotes, 0)
end)

test("silent on non-Undead paladins", function()
  race = "Human"; login()
  cast(2)
  eq(#emotes, 0)
end)

test("silent on Undead non-paladins", function()
  class = "PRIEST"; login()
  cast(2)
  eq(#emotes, 0)
end)

test("respects the 35% chance", function()
  rand = 0.5
  cast(2)
  eq(#emotes, 0)
end)

test("30 s cooldown", function()
  cast(2)
  now = now + 29; cast(2)
  eq(#emotes, 1, "within 30 s")
  now = now + 2; cast(2)
  eq(#emotes, 2, "after 30 s")
end)

test("/lightburns toggles and /lightburns test forces a burn", function()
  SlashCmdList.LIGHTBURNS("")
  cast(2)
  eq(#emotes, 0, "while off")
  SlashCmdList.LIGHTBURNS("test")
  eq(#emotes, 1, "test ignores chance and cooldown")
  SlashCmdList.LIGHTBURNS("")
end)

io.write(("\n%d passed, %d failed\n"):format(passed, failed))
os.exit(failed == 0 and 0 or 1)

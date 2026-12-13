local dir = arg[0]:match("(.*/)tests/") or "./"
local unpack = table.unpack or unpack

local now, rand = 1000, 0
local class, race = "PALADIN", "Scourge"
local emotes, messages, printed, cleu = {}, {}, {}, {}
local handler, mainFrame

local function wipe(t) for k in pairs(t) do t[k] = nil end return t end

local function newFrame()
  local fr = { events = {} }
  function fr:RegisterEvent(e) self.events[e] = true end
  function fr:UnregisterEvent(e) self.events[e] = nil end
  function fr:SetScript(name, fn) if name == "OnEvent" then handler = fn end end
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
function CreateFrame() local fr = newFrame(); mainFrame = mainFrame or fr; return fr end
function CombatLogGetCurrentEventInfo() return unpack(cleu, 1, 14) end
function print(s) printed[#printed + 1] = s end
UIParent = {}
UIErrorsFrame = { AddMessage = function(_, m) messages[#messages + 1] = m end }
bit = { band = function(a, b)
  local r, p = 0, 1
  while a > 0 and b > 0 do
    if a % 2 == 1 and b % 2 == 1 then r = r + p end
    a, b, p = math.floor(a / 2), math.floor(b / 2), p * 2
  end
  return r
end }
SlashCmdList = {}

local randomInts = {}
math.random = function(n)
  if n then return table.remove(randomInts, 1) or 1 end
  return rand
end

local chunk = assert(loadfile(dir .. "LightBurns/LightBurns.lua"))
chunk("LightBurns")

local function fire(event, ...) handler(mainFrame, event, ...) end
local function cast(school, subevent, source)
  cleu = { 0, subevent or "SPELL_CAST_SUCCESS", false, source or "Player-1", "Me", 0, 0, "", "", 0, 0, 0, "Holy Light", school }
  fire("COMBAT_LOG_EVENT_UNFILTERED")
end
local function login()
  mainFrame.events.COMBAT_LOG_EVENT_UNFILTERED = nil
  fire("PLAYER_LOGIN")
end
local function slash(s) SlashCmdList.LIGHTBURNS(s) end

fire("ADDON_LOADED", "OtherAddon")
assert(LightBurnsDB == nil, "ignores other addons loading")
LightBurnsDB = { on = true, cooldown = 30 }
fire("ADDON_LOADED", "LightBurns")

local passed, failed = 0, 0
local function test(name, fn)
  wipe(emotes); wipe(messages); wipe(printed); wipe(randomInts)
  now, rand, class, race = now + 1000, 0, "PALADIN", "Scourge"
  login()
  local ok, err = pcall(fn)
  if ok then passed = passed + 1; io.write("ok   ", name, "\n")
  else failed = failed + 1; io.write("FAIL ", name, ": ", tostring(err), "\n") end
end
local function eq(a, b, m) if a ~= b then error((m or "") .. " expected " .. tostring(b) .. ", got " .. tostring(a), 2) end end

test("fills in missing settings and stops listening for ADDON_LOADED", function()
  eq(LightBurnsDB.chance, 35)
  eq(LightBurnsDB.cooldown, 30)
  eq(mainFrame.events.ADDON_LOADED, nil)
end)

test("Holy cast by an Undead paladin burns", function()
  cast(2)
  eq(#emotes, 1); eq(emotes[1], "CRY"); eq(#messages, 1)
end)

test("multi-school spell with Holy counts", function()
  cast(2 + 4)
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

test("only listens to the combat log on Undead paladins", function()
  eq(mainFrame.events.COMBAT_LOG_EVENT_UNFILTERED, true, "undead paladin")
  race = "Human"; login()
  eq(mainFrame.events.COMBAT_LOG_EVENT_UNFILTERED, nil, "human paladin")
  race, class = "Scourge", "PRIEST"; login()
  eq(mainFrame.events.COMBAT_LOG_EVENT_UNFILTERED, nil, "undead priest")
end)

test("respects the 35% chance", function()
  rand = 0.36
  cast(2)
  eq(#emotes, 0, "roll 36")
  rand = 0.34
  cast(2)
  eq(#emotes, 1, "roll 34")
end)

test("30 s cooldown", function()
  cast(2)
  now = now + 29; cast(2)
  eq(#emotes, 1, "within 30 s")
  now = now + 2; cast(2)
  eq(#emotes, 2, "after 30 s")
end)

test("never repeats the same emote or line twice in a row", function()
  randomInts[1], randomInts[2] = 2, 3
  slash("test")
  randomInts[1], randomInts[2] = 2, 3
  slash("test")
  eq(emotes[1], "MOAN"); eq(emotes[2], "GROAN")
  assert(messages[1] ~= messages[2], "lines differ")
end)

test("/lightburns chance and cooldown change the settings", function()
  slash("chance 100")
  rand = 0.99
  cast(2)
  eq(#emotes, 1, "100% always burns")
  slash("cooldown 0")
  cast(2)
  eq(#emotes, 2, "no cooldown")
  slash("chance 150")
  eq(LightBurnsDB.chance, 100, "ignores out-of-range")
  slash("chance 35"); slash("cooldown 30")
end)

test("/lightburns off and on", function()
  slash("off")
  cast(2)
  eq(#emotes, 0, "while off")
  slash("on")
  cast(2)
  eq(#emotes, 1, "after turning back on")
end)

test("/lightburns test forces a burn, ignoring chance and cooldown", function()
  rand = 0.99
  slash("test"); slash("test")
  eq(#emotes, 2)
end)

test("unknown commands show help instead of toggling", function()
  slash("tset")
  eq(LightBurnsDB.on, true)
  assert(#printed > 1, "printed help")
end)

io.write(("\n%d passed, %d failed\n"):format(passed, failed))
os.exit(failed == 0 and 0 or 1)

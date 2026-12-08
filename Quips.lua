--[[
    Korum Wasted - quips

    Short captions for moments of the game, picked at random from a list of well-known lines: low health, a streak of deaths,
    a rare item, a dungeon, the hearthstone... Each moment has its own switch, a minimum time between two captions, and for
    the common ones (mounting up) a chance instead of every time. A caption never covers a big sign: it is dropped.

    The lines of each moment come from Locales.lua (KW.QUIP_LINES, per language); the player may write their own in the window
    (db.quipLines[id], one per line), and then those are used whatever the language. A sound file named quip_<id> in Sounds/
    plays with the caption when it is there (none comes with the addon).

    Nothing here reads the combat log (this client keeps it from addons): only the player's own state and the game's events.
]]

local addonName, KW = ...
local Q = {}
KW.Quips = Q

-- id, seconds between two captions of it, chance (nil = always)
Q.MOMENTS = {
    {id = "lowhp", cooldown = 120},
    {id = "deaths", cooldown = 300},
    {id = "partydeath", cooldown = 60},
    {id = "wipe", cooldown = 120},
    {id = "revive", cooldown = 60},
    {id = "breath", cooldown = 120},
    {id = "fall", cooldown = 60},
    {id = "loot", cooldown = 60},
    {id = "spend", cooldown = 300},
    {id = "bagsfull", cooldown = 300},
    {id = "login", cooldown = 0},
    {id = "dungeon", cooldown = 120},
    {id = "highzone", cooldown = 300},
    {id = "hearth", cooldown = 60},
    {id = "mount", cooldown = 180},
    {id = "afk", cooldown = 120},
    {id = "rest", cooldown = 180},
    {id = "gather", cooldown = 180},
    {id = "buff", cooldown = 180},
    {id = "potion", cooldown = 60},
    {id = "profup", cooldown = 240},
    {id = "lowmana", cooldown = 120},
    {id = "bank", cooldown = 300},
    {id = "vendor", cooldown = 300},
    {id = "city", cooldown = 600},
    {id = "inn", cooldown = 600},
    {id = "random", cooldown = 420},
    {id = "drunk", cooldown = 25},
    {id = "sober", cooldown = 60},
    -- in a fight: a chance at each blow, and never two combat lines within Q.COMBAT_GAP seconds
    {id = "mycrit", cooldown = 90, chance = 0.25, combat = true},
    {id = "mymiss", cooldown = 90, chance = 0.25, combat = true},
    {id = "foeblock", cooldown = 90, chance = 0.25, combat = true},
    {id = "foemiss", cooldown = 90, chance = 0.25, combat = true},
    {id = "myblock", cooldown = 90, chance = 0.25, combat = true},
    {id = "foecrit", cooldown = 90, chance = 0.25, combat = true},
}
local BY_ID = {}
for _, m in ipairs(Q.MOMENTS) do BY_ID[m.id] = m end

local function Now() return GetTime and GetTime() or 0 end
local last = {}
Q.COMBAT_GAP = 30
local combatLast

function Q:Enabled(id)
    local db = KW.db
    if not (db and db.quips ~= false) then return false end
    return not (db.quipOff and db.quipOff[id])
end

-- the lines of a moment: the player's own, else the ones of the language
function Q:Lines(id)
    local own = KW.db and KW.db.quipLines and KW.db.quipLines[id]
    if type(own) == "table" and #own > 0 then return own, true end
    local lang = KW.QUIP_LINES[KW.Lang()] or KW.QUIP_LINES.enUS
    return lang[id] or KW.QUIP_LINES.enUS[id] or {}, false
end

function Q:SetLines(id, text)
    local db = KW.db
    db.quipLines = db.quipLines or {}
    local lines = {}
    for line in tostring(text or ""):gmatch("[^\r\n]+") do
        line = line:gsub("^%s+", ""):gsub("%s+$", "")
        if line ~= "" then lines[#lines + 1] = line end
    end
    db.quipLines[id] = #lines > 0 and lines or nil
end

local pick = 0
local function Pick(lines)
    if #lines == 0 then return nil end
    local roll = (KW.Random or math.random)(#lines)
    -- not the same one twice in a row, when there is another
    if #lines > 1 and roll == pick then roll = roll % #lines + 1 end
    pick = roll
    return lines[roll], roll
end

-- ----------------------------------------------------------------------------
-- The voice: each line of the addon's lists is said in a voice of the character's race and sex (a "body"), from files
-- made beforehand (ferramentas/gerar_vozes.py). The races of Forever have their own; the others take the closest one.
-- ----------------------------------------------------------------------------
Q.RACE_BODY = {
    Human = "human", Dwarf = "dwarf", Gnome = "gnome", NightElf = "nightelf",
    Orc = "orc", Troll = "troll", Tauren = "tauren", Scourge = "scourge",
    BloodElf = "nightelf", VoidElf = "nightelf", Nightborne = "nightelf",
    Draenei = "human", LightforgedDraenei = "human", Worgen = "human", KulTiran = "human", Dracthyr = "human",
    Goblin = "gnome", Mechagnome = "gnome", Vulpera = "gnome",
    Pandaren = "dwarf", DarkIronDwarf = "dwarf", EarthenDwarf = "dwarf",
    MagharOrc = "orc", ZandalariTroll = "troll", HighmountainTauren = "tauren",
}

function Q.Body()
    local ok, _, race = pcall(UnitRace, "player")
    local body = ok and type(race) == "string" and Q.RACE_BODY[race] or "human"
    local okSex, sex = pcall(UnitSex, "player")
    return body .. ((okSex and sex == 3) and "-female" or "-male")
end

-- the file of a line of the addon's list (nil for the player's own lines: there is no voice for them)
function Q.VoicePath(id, n)
    return KW.DIR .. "Voices\\" .. KW.Lang() .. "\\" .. Q.Body() .. "\\" .. id .. "_" .. n .. ".ogg"
end

-- The diagnosis (a switch in the window): each moment noticed is told in the chat, with what stopped it. Always false.
function Q.Tell(id, why)
    if KW.db and KW.db.diag then KW.Print("|cffaaaaaa" .. (KW.T("q_" .. id) or id) .. ":|r " .. tostring(why)) end
    return false
end

-- what the moments need from the game, and what this game lacks of it
Q.NEEDS = {
    {"IsMounted", function() return IsMounted end}, {"UnitIsAFK", function() return UnitIsAFK end},
    {"UnitCastingInfo", function() return UnitCastingInfo end}, {"IsSubmerged", function() return IsSubmerged end},
    {"IsFalling", function() return IsFalling end}, {"UnitIsDeadOrGhost", function() return UnitIsDeadOrGhost end},
    {"GetNumGroupMembers", function() return GetNumGroupMembers end}, {"UnitAffectingCombat", function() return UnitAffectingCombat end},
    {"GetUnitSpeed", function() return GetUnitSpeed end}, {"C_UnitAuras", function() return C_UnitAuras and C_UnitAuras.GetAuraDataByIndex end},
    {"GetMoney", function() return GetMoney end}, {"IsInInstance", function() return IsInInstance end},
    {"C_Map.GetMapLevels", function() return C_Map and C_Map.GetMapLevels end},
    {"C_MountJournal.GetMountFromSpell", function() return C_MountJournal and C_MountJournal.GetMountFromSpell end},
}
function Q.Missing()
    local out = {}
    for _, need in ipairs(Q.NEEDS) do
        local ok, got = pcall(need[2])
        if not (ok and got) then out[#out + 1] = need[1] end
    end
    return out
end
function Q.TellMissing()
    local missing = Q.Missing()
    if #missing > 0 then KW.Print(KW.T("diagMissing"):format(table.concat(missing, ", ")))
    else KW.Print(KW.T("diagAll")) end
end

-- Says a line of the moment, when it may. force: the test button (no cooldown, no chance). arg: what "%s" becomes.
-- how: for a combat line, what happened (PARRY, DODGE, BLOCK), shown before it.
function Q:Say(id, arg, force, how)
    local m = BY_ID[id]
    if not m or not KW.db then return false end
    if not force then
        if not self:Enabled(id) then return Q.Tell(id, KW.T("diagOff")) end
        if last[id] and Now() - last[id] < m.cooldown then
            return Q.Tell(id, KW.T("diagWait"):format(math.ceil(m.cooldown - (Now() - last[id]))))
        end
        if m.combat and combatLast and Now() - combatLast < Q.COMBAT_GAP then
            return Q.Tell(id, KW.T("diagWait"):format(math.ceil(Q.COMBAT_GAP - (Now() - combatLast))))
        end
        if m.chance and (KW.Roll or math.random)() > m.chance then return Q.Tell(id, KW.T("diagChance")) end
        if KW.Screen:Busy() or KW.Screen.moving then return Q.Tell(id, KW.T("diagBusy")) end
    end
    local lines, own = self:Lines(id)
    local line, n = Pick(lines)
    if not line then return false end
    -- said out loud when it is one of the addon's lines (and the voice is on); taken when the sound plays
    Q.voiceNext = (not own and KW.db.voice ~= false and not line:find("%%s")) and Q.VoicePath(id, n) or nil
    if line:find("%%s") then
        local ok, done = pcall(string.format, line, tostring(arg or "..."))
        line = ok and done or line
    end
    -- drunk: the text slurred, as the game does with a drunk's chat (the voice says the line as written, slowly)
    if id == "drunk" then line = Q.Slur(line) end
    -- a combat line says first what happened, or it would come out of nowhere: [Missed] - My hand slipped.
    if m.combat then line = "[" .. Q.Cue(id, how) .. "] - " .. line end
    last[id] = Now()
    if m.combat and not force then combatLast = Now() end
    if not force then Q.Tell(id, KW.T("diagSaid")) end
    -- said in the chat for real (when the player wants it), else in a balloon or a caption only the player sees
    if not force and Q.Chat(id, line) then
        KW:Play("quip_" .. id)
        return true
    end
    if KW.db.quipStyle == "caption" then
        KW.Screen:Caption(line, "", "quip_" .. id)
    else
        KW.Screen:Bubble(line, "quip_" .. id)
    end
    return true
end

-- The chat for real (a switch, off by default). The game lets an addon /say only inside an instance (outside, only a
-- click of the player may); outside there is the emote, or the balloon. One line every CHAT_GAP seconds at most: the
-- others are shown only to the player. Some moments are never sent (AFK: nobody is there to say it).
Q.CHAT_GAP = 120
Q.CHAT_NEVER = {afk = true}
local chatLast
function Q.ChatChannel()
    local ok, inside, kind = pcall(IsInInstance)
    if ok and inside and kind ~= "none" then return "SAY" end
    if KW.db.quipChatOutside == "balloon" then return nil end
    return "EMOTE"
end
function Q.Chat(id, line)
    if not KW.db.quipChat or Q.CHAT_NEVER[id] then return false end
    local channel = Q.ChatChannel()
    if not channel then return false end
    if chatLast and Now() - chatLast < Q.CHAT_GAP then
        Q.Tell(id, KW.T("diagChatGap"):format(math.ceil(Q.CHAT_GAP - (Now() - chatLast))))
        return false
    end
    local send = (C_ChatInfo and C_ChatInfo.SendChatMessage) or _G.SendChatMessage
    if not send then return false end
    local text = channel == "EMOTE" and KW.T("chatEmoteText"):format(line) or line
    Q.blocked = false
    local ok = pcall(send, text, channel)
    if not ok or Q.blocked then
        Q.Tell(id, KW.T("diagChatBlocked"))
        -- this game does not let an addon use the emote outside instances: say so once, and keep the balloon from now on
        -- (the switch on the screen shows it), so the game's "an addon was blocked" error is not seen again
        if channel == "EMOTE" then
            KW.db.quipChatOutside = "balloon"
            KW.Print(KW.T("chatEmoteBlocked"))
        end
        return false
    end
    chatLast = Now()
    Q.Tell(id, KW.T("diagChat"):format(channel == "SAY" and "/s" or "/e"))
    return true
end
-- a message the game would not let go: told by the diagnosis, and the line is shown to the player instead
local function Blocked(_, addon)
    if addon == "KorumWasted" then Q.blocked = true end
end
KW:On("ADDON_ACTION_BLOCKED", Blocked)
KW:On("ADDON_ACTION_FORBIDDEN", Blocked)

-- every moment may have a sound of the player's own
local function TakeVoice()
    local path = Q.voiceNext
    Q.voiceNext = nil
    return path
end
for _, m in ipairs(Q.MOMENTS) do KW.SOUNDS["quip_" .. m.id] = {file = "quip_" .. m.id, voice = TakeVoice} end

-- ----------------------------------------------------------------------------
-- The moments
-- ----------------------------------------------------------------------------
local function Safe(fn, ...)
    local ok, a, b = pcall(fn, ...)
    if ok then return a, b end
    return nil
end

-- low health in a fight
KW:On("UNIT_HEALTH", function(_, unit)
    if unit == "player" then
        if Q.LowHealth() then Q:Say("lowhp") end
        return
    end
    -- someone of the group died (in a fight the game may hide who and how: then nothing is said)
    if type(unit) == "string" and (unit:find("^party%d") or unit:find("^raid%d")) then pcall(Q.CheckGroup, Q, unit) end
end)

-- Is the player low on health, in a fight? In a fight this client hands the health as a secret number: it cannot be
-- compared, and trying is an error. Then the answer is the game's own low-health warning (the red edge of the screen).
local function HealthLow()
    local hp, max = UnitHealth("player"), UnitHealthMax("player")
    return max > 0 and hp > 0 and hp / max < 0.2
end
function Q.LowHealth()
    local okFight, fight = pcall(function() return UnitAffectingCombat("player") and true or false end)
    if not (okFight and fight) then return false end
    local ok, low = pcall(HealthLow)
    if ok then return low and true or false end
    local warn = _G.LowHealthFrame
    local okShown, shown = pcall(function() return warn and warn:IsShown() and true or false end)
    return okShown and shown or false
end

local deadMates = {}
function Q:CheckGroup(unit)
    local guid = Safe(UnitGUID, unit)
    if type(guid) ~= "string" then return end
    local dead = Safe(UnitIsDeadOrGhost, unit) and true or false
    if dead and not deadMates[guid] then
        deadMates[guid] = true
        if not (UnitIsUnit and Safe(UnitIsUnit, unit, "player")) then self:Say("partydeath") end
    elseif not dead then
        deadMates[guid] = nil
    end
end

-- Is the whole group dead (and is there a group)?
function Q:Wiped()
    local n = (GetNumGroupMembers and Safe(GetNumGroupMembers)) or 0
    if type(n) ~= "number" or n < 2 then return false end
    local raid = IsInRaid and Safe(IsInRaid)
    for i = 1, raid and n or (n - 1) do
        local unit = (raid and "raid" or "party") .. i
        if Safe(UnitExists, unit) and not Safe(UnitIsDeadOrGhost, unit) then return false end
    end
    return true
end

-- deaths: three in ten minutes. The caption waits for the graveyard (the big sign is on the screen when dying):
-- KW asks Q:AfterDeath() what to say there in place of the usual line.
local deaths = {}
local pending
KW:On("PLAYER_DEAD", function()
    local now = Now()
    deaths[#deaths + 1] = now
    while deaths[1] and now - deaths[1] > 600 do table.remove(deaths, 1) end
    local okWipe, wiped = pcall(Q.Wiped, Q)
    if okWipe and wiped then pending = "wipe"
    elseif #deaths >= 3 then pending = "deaths"; deaths = {}
    else pending = nil end
    Q.wasDead = true
end)

-- The moment to say at the graveyard in place of the usual line, or nil. Consumed.
function Q:AfterDeath()
    local id = pending
    pending = nil
    if id and self:Enabled(id) and not (last[id] and Now() - last[id] < BY_ID[id].cooldown) then return id end
    return nil
end

-- back on the spot (resurrected, not by walking as a ghost)
KW:On("PLAYER_ALIVE", function()
    if not Q.wasDead then return end
    if UnitIsGhost and Safe(UnitIsGhost, "player") then return end
    Q.wasDead = false
    pending = nil
    KW.After(1.2, function() Q:Say("revive") end)
end)
KW:On("PLAYER_UNGHOST", function() Q.wasDead = false end)

-- breath running out: asked a while after going under
KW:On("MIRROR_TIMER_START", function(_, timer, value)
    if timer ~= "BREATH" or type(value) ~= "number" then return end
    local wait = math.max(2, value / 1000 * 0.6)
    KW.After(wait, function()
        local under = (IsSubmerged and Safe(IsSubmerged)) or (IsSwimming and Safe(IsSwimming))
        local left = GetMirrorTimerProgress and Safe(GetMirrorTimerProgress, "BREATH")
        if under and (type(left) ~= "number" or left > 0) then Q:Say("breath") end
    end)
end)

-- a long fall, mounting up: looked at a few times a second
local watcher = CreateFrame("Frame")
local acc, falling, said, eatAcc = 0, 0, false, 0
local Watch
watcher:SetScript("OnUpdate", function(_, elapsed)
    acc = acc + (elapsed or 0)
    if acc < 0.25 then return end
    local step = acc
    acc = 0
    -- this client may hand any of these as a secret value: an error here is told once, never at every frame
    local ok, err = pcall(Watch, step)
    if not ok then KW.Told(err) end
end)
function Watch(step)
    if IsFalling and Safe(IsFalling) and not (IsFlying and Safe(IsFlying)) then
        falling = falling + step
        if falling >= 2 and not said then said = true; Q:Say("fall") end
    else
        falling, said = 0, false
    end
    if Q.CheckMount then Q.CheckMount(); Q.CheckAfk(); Q.CheckCast() end
    Q.CheckBody(step)
    Q.CheckActive(step)
    eatAcc = eatAcc + step
    if eatAcc >= 1 and Q.CheckEating then eatAcc = 0; Q.CheckEating() end
end

-- now and then, out in the world: after each minute of walking or fighting, a chance of a loose line
local active = 0
function Q.CheckActive(step)
    -- the speed may be a secret number (it cannot be compared): then "moving" is asked the other way
    local okM, moving = pcall(function() return GetUnitSpeed("player") > 0 end)
    if not okM then okM, moving = pcall(function() return IsPlayerMoving() and true or false end) end
    moving = okM and moving or false
    local okF, fight = pcall(function() return UnitAffectingCombat("player") and true or false end)
    if not (moving or (okF and fight)) then return end
    active = active + (step or 0)
    if active < 60 then return end
    active = 0
    if (KW.Roll or math.random)() <= 0.3 then Q:Say("random") end
end

-- the rest that an event may fail to tell, looked at with the fall: low health, a mate down, back to life, a long dive
local wasLow, wasLowMana, wasDeadNow, under, dived = false, false, nil, 0, false
function Q.CheckBody(step)
    local okLow, low = pcall(Q.LowHealth)
    low = okLow and low or false
    if low and not wasLow then Q:Say("lowhp") end
    wasLow = low
    -- low on mana (under a fifth), for those who have mana; a secret number in a fight is left alone
    local okMana, lowMana = pcall(function()
        local max = UnitPowerMax("player", 0)
        return max > 0 and UnitPower("player", 0) / max < 0.2
    end)
    if okMana then
        lowMana = lowMana and true or false
        if lowMana and not wasLowMana then Q:Say("lowmana") end
        wasLowMana = lowMana
    end
    local n = (GetNumGroupMembers and Safe(GetNumGroupMembers)) or 0
    if type(n) == "number" and n > 1 then
        local raid = IsInRaid and Safe(IsInRaid)
        for i = 1, raid and math.min(n, 40) or math.min(n - 1, 4) do pcall(Q.CheckGroup, Q, (raid and "raid" or "party") .. i) end
    end
    -- back to life in any way: resurrected, at the corpse, at the spirit healer
    local dead = UnitIsDeadOrGhost and Safe(UnitIsDeadOrGhost, "player") and true or false
    if wasDeadNow and not dead then KW.After(1.2, function() Q:Say("revive") end) end
    wasDeadNow = dead
    local wet = (IsSubmerged and Safe(IsSubmerged)) and true or false
    if wet and not dead then
        under = under + (step or 0)
        if under >= 20 and not dived then dived = true; Q:Say("breath") end
    else
        under, dived = 0, false
    end
end
Q.watcher = watcher

-- a rare item or better: the quality is in the link ("|cnIQ3:" in the new links, the colour in the old ones)
local COLOR_QUALITY = {["0070dd"] = 3, ["a335ee"] = 4, ["ff8000"] = 5}
function Q.LinkQuality(text)
    if type(text) ~= "string" then return nil end
    local q = text:match("|cnIQ(%d):")
    if q then return tonumber(q) end
    local hex = text:match("|c%x%x(%x%x%x%x%x%x)|Hitem:")
    return hex and COLOR_QUALITY[hex:lower()] or nil
end

KW:On("CHAT_MSG_LOOT", function(_, text, _, _, _, who, _, _, _, _, _, _, guid)
    local q = Q.LinkQuality(text)
    if not q or q < 3 then return end
    local me, myName = Safe(UnitGUID, "player"), Safe(UnitName, "player")
    local mine = (type(guid) == "string" and guid == me) or (type(who) == "string" and myName and who:match("^[^-]+") == myName)
    if mine then Q:Say("loot") end
end)

-- an expensive purchase or repair: the gold drops a lot at once, with a merchant or a trainer open
local money
KW:On("PLAYER_MONEY", function()
    local now = GetMoney and Safe(GetMoney)
    if type(now) ~= "number" then return end
    local before = money
    money = now
    if not before or now >= before then return end
    local spent = before - now
    local shop = (_G.MerchantFrame and MerchantFrame:IsShown()) or (_G.ClassTrainerFrame and ClassTrainerFrame:IsShown())
    if shop and spent >= 5000 and spent >= before * 0.05 then Q:Say("spend") end
end)

KW:On("UI_ERROR_MESSAGE", function(_, _, text)
    if type(text) == "string" and (text == _G.ERR_INV_FULL or text == _G.INVENTORY_FULL) then Q:Say("bagsfull") end
end)

-- ----------------------------------------------------------------------------
-- Drunk: the game says it in the chat ("You feel drunk", "...completely smashed", "You feel sober again"). From drunk on,
-- a line every so often while it lasts (more often when smashed); a last one when it is gone.
-- ----------------------------------------------------------------------------
function Q.Slur(line)
    line = tostring(line):gsub("ss", "s"):gsub("SS", "S")
    line = line:gsub("([Ss])(h?)", function(s, h)
        if h == "h" then return s .. h end
        return s == "S" and "Sh" or "sh"
    end)
    if (KW.Roll or math.random)() < 0.5 then line = line .. " ...hic!" end
    return line
end

-- the game's own sentences, as patterns ("%s" is the drink's name); level 1 sober, 2 tipsy, 3 drunk, 4 smashed
local function Pattern(text)
    text = text:gsub("%%%d?%$?s", "\1"):gsub("%%%d?%$?d", "\2")
    text = text:gsub("([%%%(%)%.%+%-%*%?%[%]%^%$])", "%%%1"):gsub("\1", ".+"):gsub("\2", "%%d+")
    return "^%s*" .. text .. "%s*$"
end
function Q.DrunkLevel(text)
    if type(text) ~= "string" then return nil end
    for level = 1, 4 do
        for _, key in ipairs({"DRUNK_MESSAGE_SELF" .. level, "DRUNK_MESSAGE_ITEM_SELF" .. level}) do
            local s = _G[key]
            if type(s) == "string" and s ~= "" and text:match(Pattern(s)) then return level end
        end
    end
    return nil
end

Q.drunk = 0
local drunkTurn = 0
local function DrunkLine(turn)
    if turn ~= drunkTurn or Q.drunk < 3 then return end
    local dead = UnitIsDeadOrGhost and Safe(UnitIsDeadOrGhost, "player")
    if not dead then Q:Say("drunk") end
    local r = (KW.Roll or math.random)()
    KW.After((Q.drunk >= 4 and 30 or 45) + r * 20, function() DrunkLine(turn) end)
end
function Q.SetDrunk(level)
    local before = Q.drunk
    Q.drunk = level
    if level >= 3 and before < 3 then
        drunkTurn = drunkTurn + 1
        local turn = drunkTurn
        KW.After(3, function() DrunkLine(turn) end)
    elseif level < 3 and before >= 3 then
        drunkTurn = drunkTurn + 1
        if level == 1 then KW.After(2, function() Q:Say("sober") end) end
    end
end
KW:On("CHAT_MSG_SYSTEM", function(_, text)
    local level = Q.DrunkLevel(text)
    if level then Q.SetDrunk(level) end
end)

-- ----------------------------------------------------------------------------
-- In a fight. The combat log is closed to addons on this client, but the game still tells how each blow on a unit
-- went (UNIT_COMBAT: hit, critical, miss, parry, dodge, block); only the amount is a secret. On the target it does not
-- say who struck: alone it is always the player, in a group a friend's crit counts too.
-- ----------------------------------------------------------------------------
local DEFENDED = {PARRY = true, DODGE = true, BLOCK = true}
function Q.Cue(id, how)
    if id == "foeblock" or id == "myblock" then return KW.T("cue_" .. id .. "_" .. (DEFENDED[how] and how or "PARRY")) end
    return KW.T("cue_" .. id)
end
function Q.CombatMoment(unit, action, flag)
    if type(action) ~= "string" then return nil end
    local crit = flag == "CRITICAL"
    if unit == "target" then
        if not (UnitCanAttack and Safe(UnitCanAttack, "player", "target")) then return nil end
        if action == "WOUND" and crit then return "mycrit" end
        if action == "MISS" then return "mymiss" end
        if DEFENDED[action] then return "foeblock" end
    elseif unit == "player" then
        if action == "MISS" then return "foemiss" end
        if DEFENDED[action] then return "myblock" end
        if action == "WOUND" and crit then return "foecrit" end
    end
    return nil
end
KW:On("UNIT_COMBAT", function(_, unit, action, flag)
    if unit ~= "target" and unit ~= "player" then return end
    local ok, id = pcall(Q.CombatMoment, unit, action, flag)
    if ok and id then Q:Say(id, nil, false, action) end
end)

-- logging in, walking into a dungeon
local inside
KW:On("PLAYER_ENTERING_WORLD", function(_, initial)
    money = GetMoney and Safe(GetMoney) or money
    local inInstance, kind = false, nil
    if IsInInstance then inInstance, kind = Safe(IsInInstance) end
    local dungeon = inInstance and (kind == "party" or kind == "raid") or false
    if initial then
        KW.After(6, function() Q:Say("login") end)
    elseif dungeon and inside == false then
        KW.After(2, function() Q:Say("dungeon") end)
    end
    inside = dungeon
end)

-- a zone well above the character's level
KW:On("ZONE_CHANGED_NEW_AREA", function()
    if not (_G.C_Map and C_Map.GetBestMapForUnit and C_Map.GetMapLevels) then return end
    local map = Safe(C_Map.GetBestMapForUnit, "player")
    if not map then return end
    local low = Safe(C_Map.GetMapLevels, map)
    local level = UnitLevel and Safe(UnitLevel, "player")
    if type(low) == "number" and type(level) == "number" and low >= level + 4 then
        Q:Say("highzone", (GetRealZoneText and Safe(GetRealZoneText)) or "")
    end
end)

-- the hearthstone
-- the stone itself, the shaman's Astral Recall, the Dalaran and Garrison stones; the toys of Retail are told by the name
local HEARTH = {[8690] = true, [556] = true, [222695] = true, [171253] = true}
local hearthName
local function IsHearth(spell)
    if HEARTH[spell] then return true end
    if hearthName == nil then
        local info = C_Spell and C_Spell.GetSpellInfo and Safe(C_Spell.GetSpellInfo, 8690)
        hearthName = (type(info) == "table" and info.name) or (GetSpellInfo and Safe(GetSpellInfo, 8690)) or false
    end
    local name = spell
    if type(spell) == "number" then
        local info = C_Spell and C_Spell.GetSpellInfo and Safe(C_Spell.GetSpellInfo, spell)
        name = (type(info) == "table" and info.name) or (GetSpellInfo and Safe(GetSpellInfo, spell))
    end
    if type(name) ~= "string" then return false end
    if hearthName and name:find(hearthName, 1, true) then return true end
    -- the stone's own name (the item), when the client gives the spell no name
    local stone = (C_Item and C_Item.GetItemNameByID and Safe(C_Item.GetItemNameByID, 6948))
        or (GetItemInfo and Safe(GetItemInfo, 6948))
    return type(stone) == "string" and stone ~= "" and name:find(stone, 1, true) ~= nil
end
Q.IsHearth = IsHearth
-- gathering: mining, herbs, skinning, fishing; told by the name of the first rank's spell (so in any language, any rank)
local GATHER = {2575, 2366, 8613, 7620}
local gatherNames
local function SpellName(spell)
    if type(spell) ~= "number" then return spell end
    local info = C_Spell and C_Spell.GetSpellInfo and Safe(C_Spell.GetSpellInfo, spell)
    return (type(info) == "table" and info.name) or (GetSpellInfo and Safe(GetSpellInfo, spell))
end
function Q.IsGather(spell)
    if not gatherNames then
        gatherNames = {}
        for _, id in ipairs(GATHER) do
            local name = SpellName(id)
            if type(name) == "string" and name ~= "" then gatherNames[name] = true end
        end
    end
    for _, id in ipairs(GATHER) do if spell == id then return true end end
    local name = SpellName(spell)
    return type(name) == "string" and gatherNames[name] == true
end

local function CastStarted(spell)
    local ok, yes = pcall(IsHearth, spell)
    if ok and yes then Q:Say("hearth"); return end
    local okG, gather = pcall(Q.IsGather, spell)
    if okG and gather then Q:Say("gather") end
end
KW:On("UNIT_SPELLCAST_CHANNEL_START", function(_, unit, _, spell)
    if unit == "player" and spell then CastStarted(spell) end
end)

-- a buff from someone else: a helpful aura of a while (a minute or more) that the player did not put on themself.
-- The game names who put it only when that one has a name for the player (the group, the target): a stranger's buff,
-- or an NPC's, comes with no source, and is a buff all the same
function Q.FromSomeone(aura)
    if type(aura) ~= "table" or not aura.isHelpful then return false end
    if not (type(aura.duration) == "number" and aura.duration >= 60) then return false end
    local src = aura.sourceUnit
    if type(src) == "string" and UnitIsUnit and (Safe(UnitIsUnit, src, "player") or Safe(UnitIsUnit, src, "pet")) then
        return false
    end
    return true
end
-- a mount is a buff too: the game tells which spells are mounts (the mount journal)
function Q.IsMountAura(aura)
    if type(aura) ~= "table" or not aura.spellId then return false end
    local get = C_MountJournal and C_MountJournal.GetMountFromSpell
    return get and get(aura.spellId) ~= nil or false
end
KW:On("UNIT_AURA", function(_, unit, info)
    if unit ~= "player" then return end
    -- in a fight the game may hand the list as a secret: then it cannot be read, and nothing is said
    pcall(function()
        if type(info) ~= "table" or type(info.addedAuras) ~= "table" then return end
        for _, aura in ipairs(info.addedAuras) do
            if Q.IsMountAura(aura) then Q:Say("mount"); return end
            if Q.FromSomeone(aura) then Q:Say("buff"); return end
        end
    end)
end)

-- a potion: the spells of the potions in the bags are known beforehand (no hook on the action buttons: those are the
-- game's protected ones); when one of those spells goes off, a potion was drunk
local potionSpells = {}
function Q.IsPotion(item)
    if not item then return false end
    local get = (C_Item and C_Item.GetItemInfoInstant) or GetItemInfoInstant
    if not get then return false end
    local _, _, _, _, _, class, sub = get(item)
    return class == 0 and sub == 1
end
function Q.ScanPotions()
    if not (C_Container and C_Container.GetContainerNumSlots and C_Item and C_Item.GetItemSpell) then return end
    local found = {}
    for bag = 0, 4 do
        for slot = 1, Safe(C_Container.GetContainerNumSlots, bag) or 0 do
            local info = Safe(C_Container.GetContainerItemInfo, bag, slot)
            local id = type(info) == "table" and info.itemID
            if id and Safe(Q.IsPotion, id) then
                local _, spell = Safe(C_Item.GetItemSpell, id)
                if spell then found[spell] = true end
            end
        end
    end
    potionSpells = found
end
Q.potionSpells = function() return potionSpells end
local scanning
KW:On("BAG_UPDATE_DELAYED", function()
    if scanning then return end
    scanning = true
    KW.After(1, function() scanning = false; pcall(Q.ScanPotions) end)
end)
KW:On("PLAYER_ENTERING_WORLD", function() KW.After(3, function() pcall(Q.ScanPotions) end) end)
KW:On("UNIT_SPELLCAST_SUCCEEDED", function(_, unit, _, spell)
    if unit ~= "player" then return end
    local ok, yes = pcall(function() return potionSpells[spell] == true end)
    if ok and yes then Q:Say("potion") end
end)

-- walking into a capital city (its map, or a map inside it). The old clients number the maps their own way.
local CITIES_OLD = {[1453] = true, [1454] = true, [1455] = true, [1456] = true, [1457] = true, [1458] = true}
local CITIES = {[84] = true, [85] = true, [86] = true, [87] = true, [88] = true, [89] = true, [90] = true, [103] = true,
    [110] = true, [111] = true, [125] = true, [391] = true, [392] = true, [393] = true, [394] = true, [627] = true,
    [628] = true, [1161] = true, [1165] = true, [1670] = true, [2112] = true, [2339] = true}
function Q.InCity()
    local build = GetBuildInfo and select(4, GetBuildInfo())
    local list = (type(build) == "number" and build < 20000) and CITIES_OLD or CITIES
    local map = C_Map and C_Map.GetBestMapForUnit and C_Map.GetBestMapForUnit("player")
    for _ = 1, 4 do
        if not map then return false end
        if list[map] then return true end
        local info = C_Map.GetMapInfo and C_Map.GetMapInfo(map)
        map = type(info) == "table" and info.parentMapID or nil
    end
    return false
end
local inCity
local function CityCheck()
    local ok, now = pcall(Q.InCity)
    now = ok and now or false
    if now and inCity == false then Q:Say("city") end
    inCity = now
end
KW:On("ZONE_CHANGED_NEW_AREA", CityCheck)
KW:On("ZONE_CHANGED", CityCheck)
KW:On("PLAYER_ENTERING_WORLD", CityCheck)

-- walking into an inn: resting starts outside a capital city
local resting
KW:On("PLAYER_UPDATE_RESTING", function()
    local ok, now = pcall(function() return IsResting() and true or false end)
    if not ok then return end
    local okCity, city = pcall(Q.InCity)
    if now and resting == false and not (okCity and city) then Q:Say("inn") end
    resting = now
end)
KW:On("PLAYER_ENTERING_WORLD", function()
    local ok, now = pcall(function() return IsResting() and true or false end)
    resting = ok and now or false
end)

-- the bank, a vendor
KW:On("BANKFRAME_OPENED", function() Q:Say("bank") end)
KW:On("MERCHANT_SHOW", function() Q:Say("vendor") end)

-- a profession goes up: the game's "Your skill in %s has increased to %d." line, when the skill is a profession
-- (the weapon skills of the old clients go up all the time: they are left out)
function Q.SkillUp(text)
    local form = _G.SKILL_RANK_UP
    if type(text) ~= "string" or type(form) ~= "string" then return nil end
    local pattern = "^" .. form:gsub("([%(%)%.%+%-%*%?%[%]%^%$])", "%%%1"):gsub("%%s", "(.-)"):gsub("%%d", "%%d+") .. "$"
    return text:match(pattern)
end
function Q.IsProfession(name)
    if not (GetProfessions and GetProfessionInfo) then return true end
    local list = {Safe(GetProfessions)}
    local okAll, all = pcall(function() return {GetProfessions()} end)
    if okAll then list = all end
    for i = 1, 6 do
        local index = list[i]
        if index then
            local prof = Safe(GetProfessionInfo, index)
            if prof == name then return true end
        end
    end
    return false
end
KW:On("CHAT_MSG_SKILL", function(_, text)
    local name = Q.SkillUp(text)
    if name and Q.IsProfession(name) then Q:Say("profup") end
end)

-- resting: sitting down (the sit key, /sit), eating or drinking (the Food and Drink auras, by their names)
local sitting = false
local function SitDown()
    if sitting then return end
    sitting = true
    Q:Say("rest")
end
local function Airborne()
    return (IsMounted and Safe(IsMounted)) or (IsFlying and Safe(IsFlying)) or (IsSwimming and Safe(IsSwimming))
        or (IsFalling and Safe(IsFalling))
end
if hooksecurefunc then
    pcall(hooksecurefunc, "SitStandOrDescendStart", function()
        if sitting then sitting = false elseif not Airborne() then SitDown() end
    end)
    pcall(hooksecurefunc, "DoEmote", function(token)
        if type(token) == "string" and token:upper() == "SIT" then SitDown() end
    end)
end
KW:On("PLAYER_STARTED_MOVING", function() sitting = false end)
KW:On("PLAYER_REGEN_DISABLED", function() sitting = false end)

local REST_AURAS = {433, 430, 167152}   -- Food, Drink, Refreshment
local restNames, eating
function Q.Eating()
    if not (C_UnitAuras and C_UnitAuras.GetAuraDataByIndex) then return false end
    if not restNames then
        restNames = {}
        for _, id in ipairs(REST_AURAS) do
            local name = SpellName(id)
            if type(name) == "string" and name ~= "" then restNames[name] = true end
        end
    end
    for i = 1, 40 do
        local aura = Safe(C_UnitAuras.GetAuraDataByIndex, "player", i, "HELPFUL")
        if type(aura) ~= "table" then return false end
        local ok, hit = pcall(function() return restNames[aura.name] == true end)
        if ok and hit then return true end
    end
    return false
end
function Q.CheckEating()
    local now = Q.Eating()
    if now and not eating then SitDown() end
    eating = now
end
KW:On("UNIT_SPELLCAST_START", function(_, unit, _, spell)
    if unit == "player" and spell then CastStarted(spell) end
end)

-- mounting up and going away: told by their events, and also looked at with the long fall (some clients send no event)
local wasMounted, wasAfk, lastCast = nil, false, nil
function Q.CheckMount()
    if not IsMounted then return end
    local up = Safe(IsMounted) and true or false
    if up and wasMounted == false then Q:Say("mount") end
    wasMounted = up
end
function Q.CheckAfk()
    if not UnitIsAFK then return end
    local afk = Safe(UnitIsAFK, "player") and true or false
    if afk and not wasAfk then Q:Say("afk") end
    wasAfk = afk
end
function Q.CheckCast()
    if not UnitCastingInfo then return end
    local ok, name, _, _, _, _, _, castID, _, spell = pcall(UnitCastingInfo, "player")
    if not (ok and name) then lastCast = nil; return end
    local key = tostring(castID or name)
    if key == lastCast then return end
    lastCast = key
    CastStarted(spell or name)
end
KW:On("PLAYER_MOUNT_DISPLAY_CHANGED", Q.CheckMount)
KW:On("PLAYER_FLAGS_CHANGED", function(_, unit) if unit == "player" then Q.CheckAfk() end end)

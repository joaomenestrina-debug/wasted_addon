"""Korum Wasted: the GTA-like signs on death, quest hand-in and level up."""
import pathlib
import sys
import unittest

from lupa import lua51

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
from client_mock import CLIENT  # noqa: E402

ADDON = pathlib.Path(__file__).resolve().parent.parent


class Wasted(unittest.TestCase):
    def setUp(self):
        self.lua = lua51.LuaRuntime(unpack_returned_tuples=True)
        self.lua.execute(CLIENT)
        self.lua.execute("""
            NOW = 0
            GetTime = function() return NOW end
            UISpecialFrames = {}
            tinsert = table.insert
            SlashCmdList = {}
            PLAYED = {}
            PlaySoundFile = function(path) PLAYED[#PLAYED + 1] = path; return HAVE_FILES end
            PlaySound = function(kit) PLAYED[#PLAYED + 1] = "kit:" .. tostring(kit) end
            SOUNDKIT = {RAID_WARNING = 8959}
            UnitLevel = function() return 20 end
            GetLocale = function() return "ptBR" end
            function Fire(event, ...)
                for _, f in ipairs(FRAMES) do
                    if f._events[event] and f._scripts.OnEvent then f._scripts.OnEvent(f, event, ...) end
                end
            end
            function Advance(seconds)
                for _ = 1, math.floor(seconds * 20) do
                    NOW = NOW + 0.05
                    for _, f in ipairs(FRAMES) do
                        if f._scripts.OnUpdate and (f._shown or f == KorumWasted.Screen.driver) then f._scripts.OnUpdate(f, 0.05) end
                    end
                end
            end
            NS = {}
        """)
        for name in ("Core.lua", "Locales.lua", "Kit.lua", "Screen.lua", "Quips.lua", "Options.lua"):
            src = (ADDON / name).read_text(encoding="utf-8")
            self.lua.eval("function(src, name) assert(loadstring(src, name))('KorumWasted', NS) end")(src, name)
        self.lua.execute("Fire('ADDON_LOADED', 'KorumWasted'); Fire('PLAYER_LOGIN')")

    def state(self):
        return self.lua.eval("NS.Screen:State()")

    def test_death_grays_the_screen_and_shows_the_sign_until_alive(self):
        self.lua.execute("Fire('PLAYER_DEAD')")
        self.lua.execute("Advance(2)")
        st = self.state()
        self.assertTrue(st.gray)
        self.assertTrue(st.sign)
        self.assertEqual(st.text, "SE FODEU!")
        self.assertIn("kit:8959", list(self.lua.eval("PLAYED").values()))      # no file of yours: the game's sound
        self.lua.execute("Advance(10)")
        self.assertFalse(self.state().sign)                                       # the sign goes after its time
        self.assertTrue(self.state().gray)                                        # the gray stays while dead
        self.lua.execute("Fire('PLAYER_UNGHOST'); Advance(2)")
        self.assertFalse(self.state().gray)

    def test_the_signs_use_your_font_then_the_addons_then_the_games(self):
        # the game takes a font only when its file exists; GetFont tells which one it took
        self.lua.execute("""
            FONT_FILES = {}
            local FS = getmetatable(NewFrame())
            function FS:SetFont(path, size)
                local name = path:match("[^\\\\]+$")
                if path:find("FRIZQT") or FONT_FILES[name] then self._font, self._size = path, size; return true end
                return false
            end
            function FS:GetFont() return self._font, self._size end
        """)
        cases = [({}, None), ({"BowlbyOne.ttf": True}, "Bowlby One"),
                 ({"BowlbyOne.ttf": True, "sign.otf": True}, "Fonts/sign.otf")]
        for files, expected in cases:
            self.lua.execute("FONT_FILES = {}")
            for name in files:
                self.lua.execute(f"FONT_FILES['{name}'] = true")
            self.lua.execute("NS.Screen:Wasted(true); Advance(1)")
            self.assertEqual(self.lua.eval("NS.Screen.font"), expected)
            self.lua.execute("Advance(12)")
        self.lua.execute("FONT_FILES = {['BowlbyOne.ttf'] = true}; NS.Screen:Wasted(true); Advance(1)")
        self.assertLess(self.lua.eval("select(2, KorumWastedSign.text:GetFont())") or 0, 92)   # wider letters, smaller size

    def test_your_sound_file_plays_when_it_is_there(self):
        self.lua.execute("HAVE_FILES = true; Fire('QUEST_TURNED_IN', 1, 100, 50); Advance(1)")
        played = list(self.lua.eval("PLAYED").values())
        self.assertTrue(played[0].endswith("Sounds\\mission_passed.ogg"))
        self.assertEqual(self.lua.eval("NS.found.mission_passed"), ".ogg")
        st = self.state()
        self.assertEqual((st.text, st.sub), ("MISSÃO CUMPRIDA!", "RESPEITO +"))

    def test_level_up_and_the_switches(self):
        self.lua.execute("Fire('PLAYER_LEVEL_UP', 21); Advance(1)")
        st = self.state()
        self.assertEqual((st.text, st.sub), ("RESPEITO +", "NÍVEL 21"))
        self.lua.execute("Advance(6); NS.db.quest = false; Fire('QUEST_TURNED_IN', 1); Advance(1)")
        self.assertFalse(self.state().sign)

    def test_releasing_the_spirit_says_the_line_but_a_resurrection_does_not(self):
        self.lua.execute("HAVE_FILES = true; Fire('PLAYER_DEAD'); Advance(2)")
        self.lua.execute("UnitIsGhost = function() return true end; Fire('PLAYER_ALIVE'); Advance(1)")
        st = self.state()
        self.assertEqual(st.text, "Ah, merda, lá vamos nós de novo.")       # the test client is in Portuguese
        self.assertEqual(self.lua.eval("NS.L.enUS.sign_ghostText"), "Ah shit, here we go again.")
        self.assertEqual(st.sub, "- CJ")
        self.assertFalse(st.gray)
        self.assertTrue(st.sign)
        self.assertTrue(list(self.lua.eval("PLAYED").values())[-1].endswith("graveyard.ogg"))
        self.lua.execute("Advance(8); PLAYED = {}; Fire('PLAYER_DEAD'); Advance(12)")
        self.lua.execute("PLAYED = {}; UnitIsGhost = function() return false end; Fire('PLAYER_ALIVE'); Advance(1)")
        self.assertFalse(self.state().sign)                                       # resurrected on the spot: no line
        self.assertEqual(len(list(self.lua.eval("PLAYED").values())), 0)

    def test_english_by_the_game_or_by_choice_and_typed_texts_stay(self):
        self.lua.execute("NS.db.lang = 'enUS'; Fire('PLAYER_DEAD'); Advance(2)")
        self.assertEqual(self.state().text, "WASTED")
        self.lua.execute("Fire('PLAYER_UNGHOST'); Advance(9); Fire('QUEST_TURNED_IN', 1); Advance(1)")
        st = self.state()
        self.assertEqual((st.text, st.sub), ("MISSION PASSED!", "RESPECT +"))
        self.assertEqual(self.lua.eval("NS.T('tab_general')"), "General")
        self.lua.execute("NS:SetSignText('deathText', 'BUSTED'); NS.db.lang = 'ptBR'")
        self.assertEqual(self.lua.eval("NS:SignText('deathText')"), "BUSTED")       # what was typed follows no language
        self.assertEqual(self.lua.eval("NS:SignText('questText')"), "MISSÃO CUMPRIDA!")
        self.lua.execute("NS:SetSignText('deathText', '')")                          # emptied: back to the default
        self.assertEqual(self.lua.eval("NS:SignText('deathText')"), "SE FODEU!")
        self.lua.execute("NS.db.questText = 'MISSÃO CUMPRIDA!'; NS:MigrateTexts()")  # a save from before the languages
        self.assertIsNone(self.lua.eval("NS.db.questText"))

    def test_a_guard_or_a_player_busts_you_and_a_wolf_wastes_you(self):
        self.lua.execute("""
            UNITS = {}
            UnitExists = function(u) return UNITS[u] ~= nil end
            UnitCanAttack = function(u) return UNITS[u] and UNITS[u].hostile or false end
            UnitIsUnit = function(a, b) return b == "player" and UNITS[a:gsub("target$", "")] ~= nil and UNITS[a:gsub("target$", "")].onMe or false end
            UnitIsPlayer = function(u) return UNITS[u] and UNITS[u].player or false end
            UnitName = function(u) return UNITS[u] and UNITS[u].name end
            function Attacker(name, player) UNITS = {nameplate3 = {name = name, hostile = true, onMe = true, player = player}} end
        """)
        self.assertNotIn("COMBAT_LOG", (ADDON / "Core.lua").read_text(encoding="utf-8").upper().replace("THE COMBAT LOG", ""))
        self.lua.execute("Attacker('Guarda de Orgrimmar'); Fire('PLAYER_REGEN_DISABLED'); Advance(1); Fire('PLAYER_DEAD'); Advance(2)")
        self.assertEqual(self.state().text, "PRESO!")
        self.assertIn("busted", " ".join(str(x) for x in self.lua.eval("PLAYED").values()))
        self.lua.execute("Fire('PLAYER_UNGHOST'); Advance(9); Attacker('Lobo da Floresta'); Fire('PLAYER_DEAD'); Advance(2)")
        self.assertEqual(self.state().text, "SE FODEU!")
        self.lua.execute("Fire('PLAYER_UNGHOST'); Advance(9); Attacker('Fulano', true); Fire('PLAYER_DEAD'); Advance(2)")
        self.assertEqual(self.state().text, "PRESO!")                               # a hostile player
        self.lua.execute("Fire('PLAYER_UNGHOST'); Advance(9); NS.db.busted = false; Attacker('Guarda'); Fire('PLAYER_DEAD'); Advance(2)")
        self.assertEqual(self.state().text, "SE FODEU!")                            # switched off
        self.lua.execute("Fire('PLAYER_UNGHOST'); Advance(9); NS.db.busted = true; UnitName = function() error('secret') end")
        self.lua.execute("Attacker('Guarda'); Fire('PLAYER_DEAD'); Advance(2)")      # the game hides the name: a plain death
        self.assertEqual(self.state().text, "SE FODEU!")

    def test_an_abandoned_or_failed_quest_is_a_mission_failed(self):
        self.lua.execute("ERR_QUEST_FAILED_S = '%s falhou.'")
        self.lua.execute("Fire('UI_INFO_MESSAGE', 1, 'A Caçada falhou.'); Advance(1)")
        st = self.state()
        self.assertEqual((st.text, st.sub), ("MISSÃO FRACASSADA!", "A Caçada"))
        self.lua.execute("Advance(6); Fire('UI_INFO_MESSAGE', 1, 'Outra coisa qualquer.'); Advance(1)")
        self.assertFalse(self.state().sign)
        self.lua.execute("NS:Failed('Abandonada'); Advance(1)")
        self.assertEqual(self.state().sub, "Abandonada")

    def test_retail_abandon_takes_the_name_from_the_quest_id_and_toy_hearthstones_count(self):
        self.lua.execute("""
            hooksecurefunc = function(t, k, fn)
                if type(t) == 'string' then t, k, fn = _G, t, k end
                local orig = t[k]
                t[k] = function(...) local r = orig(...); fn(...); return r end
            end
            local marked
            C_QuestLog = {SetAbandonQuest = function() marked = 77 end, GetAbandonQuest = function() return marked or 0 end,
                          AbandonQuest = function() marked = nil end, GetTitleForQuestID = function(id) return id == 77 and 'A Caçada' or nil end}
            GetAbandonQuestName = nil
            Fire('PLAYER_LOGIN')
            C_QuestLog.SetAbandonQuest(); C_QuestLog.AbandonQuest(); Advance(1)""")
        self.assertEqual((self.state().text, self.state().sub), ("MISSÃO FRACASSADA!", "A Caçada"))
        self.lua.execute("""Advance(8); NS.db.quipStyle = 'caption'; NS.Random = function(n) return 1 end
            C_Spell = {GetSpellInfo = function(id) local n = ({[8690] = 'Pedra de Regresso', [9999] = 'Pedra de Regresso do Viajante', [133] = 'Bola de Fogo'})[id]; return n and {name = n} end}
            Fire('UNIT_SPELLCAST_START', 'player', 'x', 133); Advance(1)""")
        self.assertFalse(self.state().sign)                                       # not a hearthstone
        self.lua.execute("Fire('UNIT_SPELLCAST_START', 'player', 'x', 9999); Advance(1)")
        self.assertEqual(self.state().text, "Fui.")

    def test_busted_and_failed_play_the_death_sound_when_they_have_no_file(self):
        self.lua.execute("PlaySoundFile = function(path) PLAYED[#PLAYED + 1] = path; return path:find('wasted') ~= nil end")
        self.assertEqual(self.lua.eval("NS:Play('failed')"), "file")
        self.assertTrue(list(self.lua.eval("PLAYED").values())[-1].endswith("wasted.ogg"))
        self.assertEqual(self.lua.eval("NS.found.mission_failed"), "wasted.ogg")
        self.lua.execute("PLAYED = {}")
        self.assertEqual(self.lua.eval("NS:Play('busted')"), "file")
        self.assertNotIn("kit:8959", list(self.lua.eval("PLAYED").values()))

    def test_the_addons_own_sound_plays_when_there_is_no_file_of_yours(self):
        self.lua.execute("PlaySoundFile = function(path) PLAYED[#PLAYED + 1] = path; return path:find('default_') ~= nil end")
        self.assertEqual(self.lua.eval("NS:Play('quest')"), "included")
        self.assertTrue(list(self.lua.eval("PLAYED").values())[-1].endswith("default_mission_passed.ogg"))
        self.assertEqual(self.lua.eval("NS:Play('busted')"), "included")       # no busted, no wasted of yours: the addon's
        self.assertTrue(list(self.lua.eval("PLAYED").values())[-1].endswith("default_wasted.ogg"))
        self.assertEqual(self.lua.eval("NS.found.busted"), "included")
        for name in ("wasted", "mission_passed", "respect", "graveyard"):
            self.assertTrue((ADDON / "Sounds" / f"default_{name}.ogg").exists(), name)

    def test_nothing_of_anyone_else_is_named_in_the_addon(self):
        for path in list(ADDON.glob("*.lua")) + list(ADDON.glob("*.toc")) + list(ADDON.glob("Sounds/*.txt")):
            text = path.read_text(encoding="utf-8").lower()
            for word in ("gta", "rockstar", "grand theft", "pricedown"):
                self.assertNotIn(word, text, f"{path.name}: {word}")

    def test_each_kind_of_sign_goes_where_the_player_put_it(self):
        self.lua.execute("C_Timer = nil; NS.Screen:Quote(); Advance(1)")
        st = self.state()
        self.assertEqual((st.kind, st.x, st.y), ("caption", 0, -230))             # the usual place
        self.lua.execute("NS.Screen:SetPos('caption', 120.4, 300); NS.Screen:SetPos('card', -200, 50)")
        self.lua.execute("NS.Screen:Quote(); Advance(1)")
        st = self.state()
        self.assertEqual((st.kind, st.x, st.y), ("caption", 120, 300))
        self.lua.execute("NS.Screen:Mission(); Advance(1)")
        st = self.state()
        self.assertEqual((st.kind, st.x, st.y), ("card", -200, 50))
        self.lua.execute("NS.Screen:Wasted(true); Advance(2)")
        st = self.state()
        self.assertEqual((st.kind, st.x, st.y), ("death", 0, 40))                 # not moved: where it always was
        # the boxes: shown, nothing is said over them, and putting them away calls back
        self.lua.execute("BACK = 0; NS.Screen:Movers(true, function() BACK = BACK + 1 end)")
        self.assertFalse(self.state().sign)
        self.assertTrue(self.lua.eval("NS.Screen.movers.caption._shown"))
        self.lua.execute("UnitIsAFK = function() return true end; Fire('PLAYER_FLAGS_CHANGED', 'player'); Advance(1)")
        self.assertFalse(self.state().sign)
        self.lua.execute("NS.Screen:Movers(false)")
        self.assertEqual(self.lua.eval("BACK"), 1)
        self.assertFalse(self.lua.eval("NS.Screen.movers.caption._shown"))
        self.lua.execute("NS.Screen:ResetPos(); NS.Screen:Quote(); Advance(1)")
        self.assertEqual(self.state().y, -230)
        self.lua.execute("NS.Options:Toggle('general')")                           # the card of the places builds

    def test_a_quip_is_said_in_a_balloon_over_the_character_unless_captions_are_chosen(self):
        self.lua.execute("NS.Random = function(n) return 1 end; C_Timer = nil; UnitIsAFK = function() return true end")
        self.lua.execute("Fire('PLAYER_FLAGS_CHANGED', 'player'); Advance(1)")
        st = self.state()
        self.assertEqual(st.bubble, "Continua...")                                # the balloon, not the caption
        self.assertFalse(st.sign)
        self.assertEqual((st.kind, st.x, st.y), ("bubble", 0, 59))                      # over the head, by the zoom of the camera
        self.lua.execute("GetCameraZoom = function() return 5 end; Advance(0.2)")
        self.assertEqual(self.lua.eval("NS.Screen:HeadY()"), 126)                 # closer: the head is taller on the screen
        self.lua.execute("Advance(8)")
        self.assertFalse(self.state().bubble)                                     # it goes by itself
        self.lua.execute("NS.Screen:SetPos('bubble', 40, 200); NS.Quips:Say('afk', nil, true); Advance(1)")
        st = self.state()
        self.assertEqual((st.x, st.y), (40, 200))
        self.lua.execute("Fire('PLAYER_LEVEL_UP', 21); Advance(1)")               # a big sign takes its place
        self.assertFalse(self.state().bubble)
        self.lua.execute("NS.Options:Toggle('quips')")                            # the choice builds in the window

    def test_secret_health_in_a_fight_is_no_error_and_the_games_warning_answers(self):
        # in a fight the client hands the health as a value that cannot be compared: comparing it is an error
        self.lua.execute("NS.db.quipStyle = 'caption'; NS.Random = function(n) return 1 end; C_Timer = nil; PRINTED = 0")
        self.lua.execute("local p = print; print = function(...) PRINTED = PRINTED + 1; p(...) end")
        self.lua.execute("UnitHealth = function() return {} end; UnitHealthMax = function() return {} end")
        self.lua.execute("UnitAffectingCombat = function() return true end; LowHealthFrame = nil")
        self.lua.execute("Fire('UNIT_HEALTH', 'player'); Advance(1)")
        self.assertFalse(self.state().sign)
        self.assertEqual(self.lua.eval("PRINTED"), 0)
        self.lua.execute("LowHealthFrame = {IsShown = function() return true end}")
        self.lua.execute("Fire('UNIT_HEALTH', 'player'); Advance(1)")
        self.assertEqual(self.state().text, "Tá tudo bem.")

    def test_quips_say_a_line_of_the_moment_with_a_cooldown_and_a_switch(self):
        self.lua.execute("NS.db.quipStyle = 'caption'; NS.Random = function(n) return 1 end; C_Timer = nil")
        self.lua.execute("UnitHealth = function() return 10 end; UnitHealthMax = function() return 100 end; UnitAffectingCombat = function() return true end")
        self.lua.execute("Fire('UNIT_HEALTH', 'player'); Advance(1)")
        self.assertEqual(self.state().text, "Tá tudo bem.")
        self.lua.execute("Advance(6); Fire('UNIT_HEALTH', 'player'); Advance(1)")
        self.assertFalse(self.state().sign)                                       # the cooldown
        self.lua.execute("NOW = NOW + 200; NS.db.quipOff = {lowhp = true}; Fire('UNIT_HEALTH', 'player'); Advance(1)")
        self.assertFalse(self.state().sign)                                       # switched off
        self.lua.execute("NS.db.quipOff = nil; NS.db.quips = false; Fire('UNIT_HEALTH', 'player'); Advance(1)")
        self.assertFalse(self.state().sign)                                       # all of them off
        self.lua.execute("NS.db.quips = true; NS.db.lang = 'enUS'; UnitIsAFK = function() return true end")
        self.lua.execute("Fire('PLAYER_FLAGS_CHANGED', 'player'); Advance(1)")
        self.assertEqual(self.state().text, "Directed by Robert B. Weide.")   # not the first again: no line twice in a row
        self.assertEqual(len(self.lua.eval("NS.Quips.MOMENTS")), 35)
        for m in self.lua.eval("NS.Quips.MOMENTS").values():                      # every moment has lines and a name, in both
            for lang in ("enUS", "ptBR"):
                self.assertTrue(self.lua.eval(f"#NS.QUIP_LINES.{lang}.{m.id}") >= 1, m.id)
                self.assertIsNotNone(self.lua.eval(f"NS.L.{lang}.q_{m.id}"), m.id)

    def test_a_quip_never_covers_a_sign_and_three_deaths_change_the_graveyard_line(self):
        self.lua.execute("NS.db.quipStyle = 'caption'; NS.Random = function(n) return 1 end; C_Timer = nil; UnitIsAFK = function() return true end")
        self.lua.execute("Fire('PLAYER_LEVEL_UP', 21); Advance(1); Fire('PLAYER_FLAGS_CHANGED', 'player'); Advance(0.5)")
        self.assertEqual(self.state().text, "RESPEITO +")                         # the sign stays
        self.lua.execute("Advance(8)")
        for _ in range(3):
            self.lua.execute("UnitIsGhost = function() return false end; Fire('PLAYER_DEAD'); Advance(1)")
            self.lua.execute("UnitIsGhost = function() return true end; Fire('PLAYER_ALIVE'); Advance(1)")
            last = self.state().text
            self.lua.execute("Fire('PLAYER_UNGHOST'); Advance(8); NOW = NOW + 20")
        self.assertEqual(last, "Já acabou, Jéssica?")                             # the third death in ten minutes

    def test_the_lines_can_be_rewritten_and_the_zone_goes_into_the_line(self):
        self.lua.execute("NS.db.quipStyle = 'caption'; NS.Random = function(n) return 1 end")
        self.lua.execute("NS.Quips:SetLines('mount', 'Vrum!' .. string.char(10, 10) .. '  Segura peão!  ')")
        lines = list(self.lua.eval("(NS.Quips:Lines('mount'))").values())
        self.assertEqual(lines, ["Vrum!", "Segura peão!"])
        self.lua.execute("NS.Quips:SetLines('mount', '')")
        self.assertEqual(self.lua.eval("NS.Quips:Lines('mount')[1]"), "Eu sou a velocidade.")
        self.lua.execute("NS.Quips:Say('highzone', 'Tanaris', true); Advance(1)")
        self.assertEqual(self.state().text, "Não se entra simplesmente em Tanaris.")
        self.assertEqual(self.lua.eval("NS.Quips.LinkQuality('|cnIQ4:|Hitem:1::|h[X]|h|r')"), 4)
        self.assertEqual(self.lua.eval("NS.Quips.LinkQuality('|cff0070dd|Hitem:1::|h[X]|h|r')"), 3)
        self.assertIsNone(self.lua.eval("NS.Quips.LinkQuality('|cffffffff|Hitem:1::|h[X]|h|r')"))

    def test_a_quip_is_said_out_loud_in_a_voice_of_the_characters_race(self):
        self.lua.execute("""NS.db.quipStyle = 'bubble'; NS.Random = function(n) return 1 end
            UnitRace = function() return 'Orc', 'Orc' end; UnitSex = function() return 3 end
            PlaySoundFile = function(path, channel) PLAYED[#PLAYED + 1] = path .. '|' .. tostring(channel); return path:find('Voices') ~= nil end
            NS.Quips:Say('lowhp', nil, true)""")
        played = list(self.lua.eval("PLAYED").values())
        self.assertTrue(played[-1].endswith(r"Voices\ptBR\orc-female\lowhp_1.ogg|Dialog"), played)
        self.lua.execute("PLAYED = {}; UnitRace = function() return 'Goblin', 'Goblin' end; UnitSex = function() return 2 end")
        self.lua.execute("NS.Quips:Say('mount', nil, true)")                  # a race of Retail takes the closest body
        self.assertIn(r"gnome-male\mount_", list(self.lua.eval("PLAYED").values())[-1])
        self.lua.execute("PLAYED = {}; NS.Quips:SetLines('mount', 'Vrum!'); NS.Quips:Say('mount', nil, true)")
        self.assertFalse(any("Voices" in p for p in self.lua.eval("PLAYED").values()))   # your own lines: no voice
        self.lua.execute("PLAYED = {}; NS.Quips:SetLines('mount', ''); NS.db.voice = false; NS.Quips:Say('mount', nil, true)")
        self.assertFalse(any("Voices" in p for p in self.lua.eval("PLAYED").values()))   # the switch
        self.lua.execute("PLAYED = {}; NS.db.voice = true; NS.Quips:Say('highzone', 'Tanaris', true)")
        self.assertFalse(any("Voices" in p for p in self.lua.eval("PLAYED").values()))   # the zone's name has no voice

    def test_the_voices_are_a_beta_told_once_on_the_screen_and_switched_off_there(self):
        self.lua.execute("C_Timer = nil; Fire('PLAYER_ENTERING_WORLD', true)")
        self.assertTrue(self.lua.eval("NS.Options.notice and NS.Options.notice:IsShown()"))
        self.lua.execute("NS.Options.notice.off._scripts.OnClick()")                        # "switch the voices off"
        self.assertFalse(self.lua.eval("NS.db.voice"))
        self.assertFalse(self.lua.eval("NS.Options.notice:IsShown()"))
        self.lua.execute("Fire('PLAYER_ENTERING_WORLD', true)")
        self.assertFalse(self.lua.eval("NS.Options.notice:IsShown()"))       # told once
        self.lua.execute("NS.Options:SetVoice(true)")                             # the switch of the window and the menu
        self.assertTrue(self.lua.eval("NS.db.voice"))
        self.lua.execute("NS.db.voiceNotice = nil; Fire('PLAYER_ENTERING_WORLD', true); NS.Options.notice.keep._scripts.OnClick()")
        self.assertTrue(self.lua.eval("NS.db.voice and NS.db.voiceNotice"))       # kept, and not told again

    def test_mounting_going_away_and_the_hearthstone_are_seen_even_with_no_event(self):
        self.lua.execute("""NS.db.quipStyle = 'caption'; NS.db.lang = 'ptBR'; NS.Random = function(n) return 1 end; C_Timer = nil
            MOUNTED = false; IsMounted = function() return MOUNTED end
            function Tick() NS.Quips.watcher._scripts.OnUpdate(nil, 0.3); Advance(1) end
            Tick(); MOUNTED = true; Tick()""")
        self.assertEqual(self.state().text, "Eu sou a velocidade.")              # every time it mounts (with its wait)
        self.lua.execute("Advance(8); UnitIsAFK = function() return true end; Tick()")
        self.assertTrue(self.state().sign)
        self.lua.execute("""Advance(8); UnitIsAFK = function() return false end; C_Spell = nil; GetSpellInfo = nil
            C_Item = {GetItemNameByID = function(id) return id == 6948 and 'Pedra de Regresso' or nil end}
            UnitCastingInfo = function() return 'Pedra de Regresso', '', '', 0, 0, false, 'c1', false, nil end; Tick()""")
        self.assertEqual(self.state().text, "Fui.")                              # the cast is told by the stone's name
        # back to life at the corpse (no PLAYER_ALIVE), a long dive
        self.lua.execute("""Advance(8); UnitCastingInfo = nil; DEAD = true; UnitIsDeadOrGhost = function(u) return u == 'player' and DEAD end
            Tick(); DEAD = false; Tick(); Advance(2)""")
        self.assertEqual(self.state().text, "Receba!")                           # (not the same place twice in a row)
        self.lua.execute("Advance(8); IsSubmerged = function() return true end; for i = 1, 70 do NS.Quips.watcher._scripts.OnUpdate(nil, 0.3) end; Advance(1)")
        self.assertEqual(self.state().text, "Não sei o que estou fazendo.")

    def test_resting_and_gathering_have_their_quips(self):
        self.lua.execute("""NS.db.quipStyle = 'caption'; NS.db.lang = 'ptBR'; NS.Random = function(n) return 1 end; C_Timer = nil
            C_Spell = {GetSpellInfo = function(id) local n = ({[2575] = 'Mineração', [433] = 'Comida', [133] = 'Bola de Fogo', [99] = 'Mineração'})[id]; return n and {name = n} end}
            Fire('UNIT_SPELLCAST_START', 'player', 'x', 133); Advance(1)""")
        self.assertFalse(self.state().sign)
        self.lua.execute("Fire('UNIT_SPELLCAST_START', 'player', 'x', 99); Advance(1)")    # another rank of Mining
        self.assertEqual(self.state().text, "Não é muito, mas é trabalho honesto.")
        self.lua.execute("""Advance(8); AURAS = {}
            C_UnitAuras = {GetAuraDataByIndex = function(u, i) return AURAS[i] end}
            for i = 1, 5 do NS.Quips.watcher._scripts.OnUpdate(nil, 0.3) end; Advance(1)""")
        self.assertFalse(self.state().sign)
        self.lua.execute("AURAS = {{name = 'Comida'}}; for i = 1, 5 do NS.Quips.watcher._scripts.OnUpdate(nil, 0.3) end; Advance(1)")
        self.assertEqual(self.state().text, "Só mais cinco minutinhos...")       # (not the same place twice in a row)

    def test_a_buff_from_another_player_and_a_potion(self):
        self.lua.execute("""NS.db.quipStyle = 'caption'; NS.db.lang = 'ptBR'; NS.Random = function(n) return 1 end; C_Timer = nil
            UnitIsUnit = function(a, b) return a == b end
            Fire('UNIT_AURA', 'player', {addedAuras = {{isHelpful = true, sourceUnit = 'player', duration = 1800}}})
            Fire('UNIT_AURA', 'player', {addedAuras = {{isHelpful = true, sourceUnit = 'pet', duration = 1800}}})
            Fire('UNIT_AURA', 'player', {addedAuras = {{isHelpful = true, sourceUnit = 'party1', duration = 12}}})
            Fire('UNIT_AURA', 'player', {addedAuras = {{isHelpful = false, duration = 1800}}}); Advance(1)""")
        self.assertFalse(self.state().sign)                     # own buff, the pet's, a short heal, a debuff: nothing
        self.lua.execute("Fire('UNIT_AURA', 'player', {addedAuras = {{isHelpful = true, sourceUnit = 'party1', duration = 1800}}}); Advance(1)")
        self.assertEqual(self.state().text, "Valeu, tava precisando.")
        self.lua.execute("C_Item = {GetItemInfoInstant = function(id) if id == 929 then return 929, '', '', '', 0, 0, 1 end return id, '', '', '', 0, 2, 0 end}")
        self.assertTrue(self.lua.eval("NS.Quips.IsPotion(929)"))
        self.assertFalse(self.lua.eval("NS.Quips.IsPotion(25)"))
        # the potion's spell, known from the bags, goes off; a secret list of auras in a fight is no error
        self.lua.execute("""Advance(200); PRINTS = {}
            C_Item.GetItemSpell = function(id) if id == 929 then return 'Poção', 4042 end end
            C_Container = {GetContainerNumSlots = function(b) return b == 0 and 2 or 0 end,
                           GetContainerItemInfo = function(b, s) return ({{itemID = 25}, {itemID = 929}})[s] end}
            NS.Quips.ScanPotions(); Fire('UNIT_SPELLCAST_SUCCEEDED', 'player', 'x', 133); Advance(1)""")
        self.assertFalse(self.state().sign)
        self.lua.execute("Fire('UNIT_SPELLCAST_SUCCEEDED', 'player', 'x', 4042); Advance(1)")
        self.assertEqual(self.state().text, "Desce redondo.")
        self.lua.execute("Advance(8); Fire('UNIT_AURA', 'player', {addedAuras = setmetatable({}, {__index = function() error('secret') end, __len = function() error('secret') end})})")
        self.assertEqual(len(self.lua.eval("PRINTS")), 0)
        # a profession goes up; a weapon skill does not count
        self.lua.execute("""Advance(8); SKILL_RANK_UP = 'Sua perícia em %s aumentou para %d.'
            GetProfessions = function() return 3, nil end; GetProfessionInfo = function(i) return i == 3 and 'Mineração' or nil end
            Fire('CHAT_MSG_SKILL', 'Sua perícia em Espadas aumentou para 41.'); Advance(1)""")
        self.assertFalse(self.state().sign)
        self.lua.execute("Fire('CHAT_MSG_SKILL', 'Sua perícia em Mineração aumentou para 41.'); Advance(1)")
        self.assertEqual(self.state().text, "Subi! Mais ou menos.")
        # low on mana, once on the way down; a secret number is no error
        self.lua.execute("""Advance(8); MANA = 100; UnitPowerMax = function() return 100 end; UnitPower = function() return MANA end
            NS.Quips.watcher._scripts.OnUpdate(nil, 0.3); MANA = 10; NS.Quips.watcher._scripts.OnUpdate(nil, 0.3); Advance(1)""")
        self.assertEqual(self.state().text, "Preciso de uma bebida.")             # (not the same place twice in a row)
        self.lua.execute("PRINTS = {}; UnitPower = function() error('secret') end; NS.Quips.watcher._scripts.OnUpdate(nil, 0.3)")
        self.assertEqual(len(self.lua.eval("PRINTS")), 0)
        # a stranger's buff (not in the group, not targeted) comes with no source
        self.lua.execute("Advance(200); NS.db.quipStyle = 'caption'; Fire('UNIT_AURA', 'player', {addedAuras = {{isHelpful = true, duration = 3600}}}); Advance(1)")
        self.assertTrue(self.state().sign)

    def test_the_error_speech_of_the_game_is_silenced_and_given_back(self):
        self.lua.execute("""CV = {Sound_EnableErrorSpeech = '1'}
            C_CVar = {SetCVar = function(k, v) CV[k] = v end, GetCVar = function(k) return CV[k] end}
            NS:MuteErrors(true)""")
        self.assertEqual(self.lua.eval("CV.Sound_EnableErrorSpeech"), "0")
        self.lua.execute("NS:MuteErrors(true); NS:MuteErrors(false)")                # twice on: the first value is kept
        self.assertEqual(self.lua.eval("CV.Sound_EnableErrorSpeech"), "1")

    def test_a_secret_speed_is_no_error_and_an_error_of_the_watcher_is_told_once(self):
        self.lua.execute("""PRINTS = {}; GetUnitSpeed = function() return {} end; IsPlayerMoving = function() return true end
            for i = 1, 400 do NS.Quips.watcher._scripts.OnUpdate(nil, 0.3) end""")
        self.assertEqual(len(self.lua.eval("PRINTS")), 0)                        # a table cannot be compared: asked the other way
        self.lua.execute("IsFalling = function() error('boom') end; for i = 1, 20 do NS.Quips.watcher._scripts.OnUpdate(nil, 0.3) end")
        self.assertEqual(len(self.lua.eval("PRINTS")), 0)                        # Safe() swallows it
        self.lua.execute("IsFalling = nil; IsMounted = function() return {} end; NS.Quips.CheckMount = function() error('x') end; for i = 1, 20 do NS.Quips.watcher._scripts.OnUpdate(nil, 0.3) end")
        self.assertEqual(len(self.lua.eval("PRINTS")), 1)                        # told once, not at every frame

    def test_a_mount_is_seen_by_its_buff(self):
        self.lua.execute("""NS.db.quipStyle = 'caption'; NS.db.lang = 'ptBR'; NS.Random = function(n) return 1 end; C_Timer = nil
            C_MountJournal = {GetMountFromSpell = function(id) return id == 580 and 7 or nil end}
            Fire('UNIT_AURA', 'player', {addedAuras = {{spellId = 1459, isHelpful = true}}}); Advance(1)""")
        self.assertFalse(self.state().sign)
        self.lua.execute("Fire('UNIT_AURA', 'player', {addedAuras = {{spellId = 580, isHelpful = true}}}); Advance(1)")
        self.assertEqual(self.state().text, "Eu sou a velocidade.")

    def test_the_bank_and_a_vendor(self):
        self.lua.execute("""NS.db.quipStyle = 'caption'; NS.db.lang = 'ptBR'; NS.Random = function(n) return 1 end; C_Timer = nil
            Fire('BANKFRAME_OPENED'); Advance(1)""")
        self.assertEqual(self.state().text, "Cadê o meu dinheiro?")
        self.lua.execute("Advance(8); Fire('MERCHANT_SHOW'); Advance(1)")
        self.assertEqual(self.state().text, "Tem desconto?")                     # (not the same place twice in a row)

    def test_the_lines_said_in_the_chat_for_real(self):
        self.lua.execute("""NS.db.quipStyle = 'caption'; NS.db.lang = 'ptBR'; NS.Random = function(n) return 1 end; C_Timer = nil
            SENT = {}; SendChatMessage = function(text, channel) SENT[#SENT + 1] = channel .. ':' .. text end
            INSIDE = false; IsInInstance = function() return INSIDE, INSIDE and 'party' or 'none' end
            Fire('BANKFRAME_OPENED'); Advance(1)""")
        self.assertEqual(self.lua.eval("#SENT"), 0)                               # off by default
        self.assertEqual(self.state().text, "Cadê o meu dinheiro?")
        self.lua.execute("Advance(8); NS.db.quipChat = true; Fire('MERCHANT_SHOW'); Advance(1)")
        self.assertEqual(self.lua.eval("SENT[1]"), 'EMOTE:diz: "Tem desconto?"')   # outside: the emote, no balloon
        self.assertFalse(self.state().sign)
        self.lua.execute("Advance(8); INSIDE = true; NS.Quips:Say('city'); Advance(1)")
        self.assertEqual(self.lua.eval("#SENT"), 1)                               # two minutes between: shown to the player
        self.assertTrue(self.state().sign)
        self.lua.execute("Advance(200); NS.Quips:Say('rest'); Advance(1)")
        self.assertTrue(self.lua.eval("SENT[2]:find('^SAY:') ~= nil"))           # in a dungeon: /say
        self.lua.execute("Advance(200); NS.Quips:Say('afk'); Advance(1)")
        self.assertEqual(self.lua.eval("#SENT"), 2)                               # never the AFK ones
        self.lua.execute("Advance(200); INSIDE = false; NS.db.quipChatOutside = 'balloon'; NS.Quips:Say('bank'); Advance(1)")
        self.assertEqual(self.lua.eval("#SENT"), 2)                               # outside, the balloon was chosen
        self.lua.execute("Advance(200); INSIDE = true; SendChatMessage = function() error('blocked') end; NS.Quips:Say('potion'); Advance(1)")
        self.assertTrue(self.state().sign)                                        # blocked by the game: shown to the player
        self.assertEqual(self.lua.eval("NS.db.quipChatOutside"), "balloon")      # a block inside a dungeon keeps the choice
        self.lua.execute("""NS.db.quipChatOutside = nil; Advance(200); INSIDE = false; TRIES = 0
            SendChatMessage = function() TRIES = TRIES + 1; Fire('ADDON_ACTION_BLOCKED', 'KorumWasted', 'SendChatMessage') end
            NS.Quips:Say('bank'); Advance(1)""")
        self.assertEqual(self.lua.eval("NS.db.quipChatOutside"), "balloon")      # the emote blocked: the balloon from now on
        self.assertTrue(self.state().sign)
        self.lua.execute("Advance(200); NS.Quips:Say('merchant'); Advance(1)")
        self.assertEqual(self.lua.eval("TRIES"), 1)                               # and the game's error is not seen again

    def test_drunk_lines_while_it_lasts(self):
        self.lua.execute("""NS.db.quipStyle = 'caption'; NS.db.lang = 'ptBR'; NS.Random = function(n) return 4 end
            NS.Roll = function() return 0.9 end
            TIMERS = {}; C_Timer = {After = function(s, fn) TIMERS[#TIMERS + 1] = {at = NOW + s, fn = fn} end}
            local advance = Advance
            Advance = function(seconds)
                for _ = 1, math.floor(seconds * 4) do
                    advance(0.25)
                    for i = #TIMERS, 1, -1 do
                        local tm = TIMERS[i]
                        if tm and NOW >= tm.at then table.remove(TIMERS, i); tm.fn() end
                    end
                end
            end
            DRUNK_MESSAGE_SELF1 = "Você se sente sóbrio novamente."; DRUNK_MESSAGE_SELF2 = "Você se sente alegrinho. Uhul!"
            DRUNK_MESSAGE_SELF3 = "Você se sente bêbado. Uau!"; DRUNK_MESSAGE_SELF4 = "Você se sente completamente chumbado."
            DRUNK_MESSAGE_ITEM_SELF3 = "Você bebe %s e se sente bêbado."
            Fire('CHAT_MSG_SYSTEM', 'Você se sente alegrinho. Uhul!'); Advance(10)""")
        self.assertFalse(self.state().sign)                                       # tipsy: nothing yet
        self.lua.execute("Fire('CHAT_MSG_SYSTEM', 'Você bebe Cerveja Anã (x2) e se sente bêbado.'); Advance(4)")
        self.assertEqual(self.state().text, "Eu te amo, cara. É shério.")         # drunk: slurred
        self.lua.execute("Advance(8); NS.Roll = function() return 0.1 end; Advance(55)")
        self.assertTrue(self.lua.eval("NS.Quips.drunk") == 3)
        self.assertTrue(self.state().sign and self.state().text.endswith("...hic!"))  # again while it lasts
        self.lua.execute("Advance(8); Fire('CHAT_MSG_SYSTEM', 'Você se sente sóbrio novamente.'); Advance(3)")
        self.assertIn(self.state().text, list(self.lua.eval("NS.QUIP_LINES.ptBR.sober").values()))  # a last one, plain
        self.lua.execute("Advance(8); Advance(200)")
        self.assertFalse(self.state().sign)                                       # and no more
        self.assertEqual(self.lua.eval("NS.Quips.Slur('Sossego, Shh...')"), "Shoshego, Shh... ...hic!")

    def test_combat_lines(self):
        self.lua.execute("""NS.db.quipStyle = 'caption'; NS.db.lang = 'ptBR'; NS.Random = function(n) return 1 end; C_Timer = nil
            NS.Roll = function() return 0.9 end; HOSTILE = true; UnitCanAttack = function() return HOSTILE end
            Fire('UNIT_COMBAT', 'target', 'WOUND', 'CRITICAL', 10, 1); Advance(1)""")
        self.assertFalse(self.state().sign)                                       # the chance said no
        self.lua.execute("NS.Roll = function() return 0.1 end; Fire('UNIT_COMBAT', 'target', 'WOUND', '', 10, 1); Advance(1)")
        self.assertFalse(self.state().sign)                                       # a plain hit: nothing
        self.lua.execute("Fire('UNIT_COMBAT', 'target', 'WOUND', 'CRITICAL', 10, 1); Advance(1)")
        self.assertTrue(self.state().text.startswith('[Crítico] - '))
        self.assertIn(self.state().text[12:], list(self.lua.eval("NS.QUIP_LINES.ptBR.mycrit").values()))
        self.lua.execute("Advance(8); Fire('UNIT_COMBAT', 'player', 'MISS', '', 0, 1); Advance(1)")
        self.assertFalse(self.state().sign)                                       # 30 s between combat lines
        self.lua.execute("Advance(25); Fire('UNIT_COMBAT', 'player', 'MISS', '', 0, 1); Advance(1)")
        self.assertTrue(self.state().text.startswith('[O inimigo errou] - '))
        self.lua.execute("Advance(40); HOSTILE = false; Fire('UNIT_COMBAT', 'target', 'PARRY', '', 0, 1); Advance(1)")
        self.assertFalse(self.state().sign)                                       # a friend as target: nothing
        self.lua.execute("HOSTILE = true; Fire('UNIT_COMBAT', 'target', 'DODGE', '', 0, 1); Advance(1)")
        self.assertTrue(self.state().text.startswith('[O inimigo se esquivou] - '))
        self.lua.execute("Advance(40); Fire('UNIT_COMBAT', 'nameplate3', 'MISS', '', 0, 1); Advance(1)")
        self.assertFalse(self.state().sign)                                       # other units: nothing

    def test_walking_into_a_capital_city(self):
        self.lua.execute("""NS.db.quipStyle = 'caption'; NS.db.lang = 'ptBR'; NS.Random = function(n) return 1 end; C_Timer = nil
            GetBuildInfo = function() return '1.60', '1', '', 16001 end; MAP = 1429
            C_Map = {GetBestMapForUnit = function() return MAP end, GetMapInfo = function(m) return {parentMapID = m == 9001 and 1453 or nil} end}
            Fire('ZONE_CHANGED_NEW_AREA'); MAP = 9001; Fire('ZONE_CHANGED'); Advance(1)""")
        self.assertEqual(self.state().text, "Civilização, finalmente!")          # a district inside Stormwind
        self.lua.execute("Advance(8); MAP = 1453; Fire('ZONE_CHANGED'); Advance(1)")
        self.assertFalse(self.state().sign)                                       # still the same city: once
        # resting starts in the city: no inn; resting starts out in the world: an inn
        self.lua.execute("RESTING = false; IsResting = function() return RESTING end; Fire('PLAYER_ENTERING_WORLD'); RESTING = true; Fire('PLAYER_UPDATE_RESTING'); Advance(1)")
        self.assertFalse(self.state().sign)
        self.lua.execute("RESTING = false; Fire('PLAYER_UPDATE_RESTING'); MAP = 1429; Fire('ZONE_CHANGED'); RESTING = true; Fire('PLAYER_UPDATE_RESTING'); Advance(1)")
        self.assertEqual(self.state().text, "A rodada é por minha conta! Brincadeira.")   # (not the same place twice in a row)

    def test_the_diagnosis_tells_in_the_chat_why_a_quip_was_said_or_not(self):
        self.lua.execute("""NS.db.lang = 'ptBR'; NS.db.diag = true; C_Timer = nil; PRINTS = {}; IsMounted = nil; C_Map = nil
            NS.Quips.TellMissing(); NS.Quips:Say('afk'); NS.Quips:Say('afk')""")
        said = "\n".join(self.lua.eval("PRINTS").values())
        self.assertIn("IsMounted", said)
        self.assertIn("C_Map.GetMapLevels", said)
        self.assertIn("Ao ficar ausente (AFK):|r falou", said)
        self.assertIn("Ao ficar ausente (AFK):|r esperando (120 s)", said)
        self.lua.execute("NS.db.diag = false; PRINTS = {}; NS.Quips:Say('afk')")
        self.assertEqual(len(self.lua.eval("PRINTS")), 0)

    def test_the_window_opens(self):
        self.lua.execute("SlashCmdList.KORUMWASTED('')")
        self.assertTrue(self.lua.eval("KorumWastedOptions:IsShown()"))


if __name__ == "__main__":
    unittest.main()

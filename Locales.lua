--[[
    Korum Wasted - the words, in English and in Brazilian Portuguese

    KW.T(key, ...) gives the text in the language chosen in the window (db.lang: "auto" follows the game's language).
    The signs have a default per language (the "sign_" keys); what the player types in the window takes their place.
]]

local addonName, KW = ...

local L = {}
KW.L = L

L.enUS = {
    -- the signs
    sign_deathText = "WASTED", sign_deathSub = "", sign_questText = "MISSION PASSED!", sign_respectText = "RESPECT +",
    sign_levelText = "LEVEL %d", sign_ghostText = "Ah shit, here we go again.", sign_ghostSub = "- CJ",
    sign_bustedText = "BUSTED", sign_failedText = "MISSION FAILED!",
    busted = "Busted", bustedD = "A blue sign when a guard or a player kills you",
    failed = "Mission failed", failedD = "When a quest is abandoned, or the game says it failed",
    test_busted = "Busted", test_failed = "Mission failed", m_busted = "Busted", m_failed = "Mission failed",
    f_bustedText = "Killed by a guard or a player", f_bustedTextD = "The blue sign",
    f_failedText = "Quest abandoned or failed", f_failedTextD = "The red sign, with the quest's name under it",
    -- the quips
    tab_quips = "Quips", tab_quipsD = "Lines for the moments",
    quipBubble = "Speech balloon", quipCaption = "Caption on the screen",
    diag = "Show in the chat why each quip was said or not", diagD = "To check the moments in your game: each one it notices, and what stopped it",
    diagSaid = "said", diagOff = "switched off", diagWait = "waiting (%d s)", diagChance = "not this time (chance)", diagBusy = "a big sign is on the screen",
    chat = "Speak in the chat for real", chatD = "Others see the lines: /say in dungeons (the game's balloon). One every two minutes at most",
    chatEmote = "Outside: emote (/e)", chatBalloon = "Outside: balloon only for me", chatEmoteText = "says: \"%s\"",
    chatEmoteBlocked = "this game does not let addons use the emote outside dungeons, so out there the lines stay in your balloon (you can change it in /wasted).",
    diagChat = "in the chat (%s)", diagChatGap = "the chat rests (%d s): shown only to you", diagChatBlocked = "the game blocked the chat message: shown only to you",
    diagMissing = "this game does not give the addon: %s (these moments may stay silent)", diagAll = "every check the moments need is there",
    muteErrors = "Silence the character's error speech", muteErrorsD = "The game's \"Not enough mana\", \"I can't do that yet\"... that talk over the quips (given back as it was when switched off)",
    voice = "Voices (beta)", voiceD = "Your character says the quips out loud, in a voice of its race (the game's Dialog volume)",
    voiceNoticeTitle = "Korum Wasted: voices (beta)",
    voiceNotice = "Your character now says the quips out loud, in a voice of its race. The voices are in beta: if you do not like them, switch them off here, or later in /wasted or in Options > AddOns > Korum Wasted.",
    voiceKeep = "Keep the voices", voiceOff = "Switch the voices off", voiceOn = "Switch the voices on",
    voiceOffDone = "Voices switched off. Switch them on again in /wasted or in Options > AddOns > Korum Wasted.",
    mover_bubble = "The speech balloon of the quips\n(it follows the head of your character by itself; drag me only to fix it somewhere)",
    card_quips = "Quips", quips = "Quips", quipsD = "Your character says well-known lines at moments of the game",
    card_moments = "Moments", quipTest = "Try", quipEdit = "Edit",
    quipEditTitle = "Lines of: %s", quipEditHint = "One line each. Empty goes back to the lines of the addon. %s is the zone, where there is one.",
    quipSave = "Save", quipDefault = "Addon's lines", quipCancel = "Cancel", quipOwn = "your lines",
    q_lowhp = "Low health in a fight", q_deaths = "Three deaths in ten minutes", q_partydeath = "Someone of the group dies",
    q_wipe = "The whole group dead", q_revive = "Back to life", q_breath = "Long under water",
    q_fall = "A long fall", q_loot = "A rare item or better", q_spend = "An expensive purchase or repair",
    q_bagsfull = "Bags full", q_login = "Logging in", q_dungeon = "Walking into a dungeon",
    q_highzone = "A zone above your level", q_hearth = "Using the hearthstone", q_mount = "Mounting up",
    q_afk = "Going away (AFK)",
    q_rest = "Sitting down, eating or drinking", q_gather = "Mining, herbs, skinning, fishing",
    q_buff = "Getting a buff from someone", q_potion = "Drinking a potion", q_profup = "A profession goes up", q_lowmana = "Low on mana", q_bank = "Opening the bank", q_vendor = "Talking to a vendor", q_city = "Walking into a capital city", q_inn = "Walking into an inn",
    q_random = "Now and then, out in the world (walking, farming)",
    q_drunk = "Drunk (a line now and then, slurred, while it lasts)", q_sober = "Sober again",
    q_mycrit = "In a fight: you land a critical hit", q_mymiss = "In a fight: you miss",
    q_foeblock = "In a fight: the enemy parries, dodges or blocks", q_foemiss = "In a fight: the enemy misses you",
    q_myblock = "In a fight: you parry, dodge or block", q_foecrit = "In a fight: you take a critical hit",
    -- what happened, shown before a combat line
    cue_mycrit = "Critical hit", cue_mymiss = "Missed", cue_foemiss = "Enemy missed",
    cue_foecrit = "Critical hit taken", cue_foeblock_PARRY = "Enemy parried", cue_foeblock_DODGE = "Enemy dodged",
    cue_foeblock_BLOCK = "Enemy blocked", cue_myblock_PARRY = "You parried", cue_myblock_DODGE = "You dodged",
    cue_myblock_BLOCK = "You blocked",
    -- the window
    subtitle = "Your character knows all the memes",
    tab_general = "General", tab_generalD = "What shows up",
    tab_texts = "Texts", tab_textsD = "What the signs say",
    tab_sounds = "Sounds", tab_soundsD = "Your files",
    card_pos = "Where the signs go", posHint = "Drag each kind of sign to where you want it on the screen.",
    posMove = "Move the signs", posReset = "Back to the usual places",
    mover_death = "The sign of the death\n(drag me)", mover_card = "Mission passed, mission failed, level up\n(drag me)",
    mover_caption = "The line of the graveyard and the quips as captions\n(drag me)",
    moverHint = "Drag the boxes to where each sign should appear. The dark band follows the height of the death sign.",
    moverDone = "Done",
    card_death = "On death", card_quests = "Quests and level", card_sound = "Sound", card_test = "Try it", card_lang = "Language",
    death = "Sign", deathD = "The big words in the middle of the screen, with the dark band behind",
    gray = "Gray screen", grayD = "The world goes gray until you release the spirit or come back; the windows do not",
    ghost = "Line on the way to the graveyard", ghostD = "When you release the spirit: a line and its caption",
    quest = "Mission passed", questD = "When a quest is handed in: the golden sign and the respect line",
    level = "Respect + on level up", levelD = "With the new level under it",
    sound = "Sounds", soundD = "The addon's own sounds, or your files in the Sounds folder",
    lang_auto = "Game's language", lang_en = "English", lang_pt = "Português",
    test_death = "Death", test_quest = "Mission passed", test_level = "Level up", test_ghost = "Graveyard",
    card_texts = "What each sign says",
    f_deathText = "On death", f_deathTextD = "The red sign",
    f_deathSub = "Line under it (death)", f_deathSubD = "Optional, in white",
    f_ghostText = "On the way to the graveyard", f_ghostTextD = "The caption of the line",
    f_ghostSub = "Credit of the line", f_ghostSubD = "Under the caption",
    f_questText = "Quest handed in", f_questTextD = "The golden sign",
    f_respectText = "Respect", f_respectTextD = "Under the mission, and the title on level up",
    f_levelText = "Level", f_levelTextD = "%d becomes the new level",
    f_hold = "Seconds of the death sign", f_holdD = "From 1 to 30",
    textsNote = "Enter keeps the text; an empty box goes back to the default. Try it with the buttons in General.",
    card_files = "Your files", card_howto = "How to use your own sounds",
    m_death = "Death", m_ghost = "Graveyard", m_quest = "Mission passed", m_level = "Level up",
    orMp3 = "(or .mp3)", play = "Play",
    notYet = "not played yet", yourFile = "your file (%s)", sameFile = "the same as the death (%s)", gameSound = "game sound (file not found)", included = "the addon's own sound",
    noSound = "file not found (no sound)",
    howto = "1. Put the .ogg or .mp3 files in Interface\\AddOns\\KorumWasted\\Sounds, with the names above.\n"
        .. "2. Close and open the game: it only sees new files when it starts (a /reload is not enough).\n"
        .. "3. Click Play: the line says whether your file or the addon's own sound played.\n\n"
        .. "Your own font for the signs (optional): Fonts\\sign.ttf or sign.otf. Only use sounds and fonts you have "
        .. "the right to use.",
    fontLine = "Font of the signs: %s", fontGame = "the game's (shown here after the first sign)",
    openWindow = "Open the window", panelDesc = "Your character knows all the memes.",
    error = "error",
}

L.ptBR = {
    sign_deathText = "SE FODEU!", sign_deathSub = "", sign_questText = "MISSÃO CUMPRIDA!", sign_respectText = "RESPEITO +",
    sign_levelText = "NÍVEL %d", sign_ghostText = "Ah, merda, lá vamos nós de novo.", sign_ghostSub = "- CJ",
    sign_bustedText = "PRESO!", sign_failedText = "MISSÃO FRACASSADA!",
    tab_quips = "Falas", tab_quipsD = "Frases para os momentos",
    quipBubble = "Balão de fala", quipCaption = "Legenda na tela",
    diag = "Mostrar no chat por que cada fala saiu ou não", diagD = "Para conferir os momentos no seu jogo: cada um que ele percebe, e o que o impediu",
    diagSaid = "falou", diagOff = "desligado", diagWait = "esperando (%d s)", diagChance = "não desta vez (sorte)", diagBusy = "há um letreiro grande na tela",
    chat = "Falar no chat de verdade", chatD = "Os outros veem as falas: /dizer em masmorras (o balão do jogo). No máximo uma a cada dois minutos",
    chatEmote = "Fora: emote (/e)", chatBalloon = "Fora: balão só para mim", chatEmoteText = "diz: \"%s\"",
    chatEmoteBlocked = "este jogo não deixa addons usarem o emote fora das masmorras, então lá fora as falas ficam no seu balão (dá para mudar no /wasted).",
    diagChat = "no chat (%s)", diagChatGap = "o chat descansa (%d s): mostrado só para você", diagChatBlocked = "o jogo bloqueou a mensagem no chat: mostrado só para você",
    diagMissing = "este jogo não dá ao addon: %s (esses momentos podem ficar calados)", diagAll = "tudo o que os momentos precisam está aqui",
    muteErrors = "Silenciar as falas de erro do personagem", muteErrorsD = "O \"Mana insuficiente\", \"Ainda não posso fazer isso\"... do jogo, que falam por cima das falas (voltam como eram ao desligar)",
    voice = "Vozes (beta)", voiceD = "O seu personagem diz as falas em voz alta, numa voz da raça dele (volume de Diálogo do jogo)",
    voiceNoticeTitle = "Korum Wasted: vozes (beta)",
    voiceNotice = "Agora o seu personagem diz as falas em voz alta, numa voz da raça dele. As vozes estão em beta: se não gostar, desative aqui, ou depois em /wasted ou em Opções > AddOns > Korum Wasted.",
    voiceKeep = "Manter as vozes", voiceOff = "Desativar as vozes", voiceOn = "Ativar as vozes",
    voiceOffDone = "Vozes desativadas. Para ligar de novo: /wasted ou Opções > AddOns > Korum Wasted.",
    mover_bubble = "O balão das falas\n(acompanha a cabeça do personagem sozinho; arraste só para fixar num lugar)",
    card_quips = "Falas", quips = "Falas", quipsD = "O seu personagem solta frases conhecidas em momentos do jogo",
    card_moments = "Momentos", quipTest = "Testar", quipEdit = "Editar",
    quipEditTitle = "Frases de: %s", quipEditHint = "Uma por linha. Vazio volta às frases do addon. %s é a zona, onde houver.",
    quipSave = "Guardar", quipDefault = "Frases do addon", quipCancel = "Cancelar", quipOwn = "suas frases",
    q_lowhp = "Vida baixa em combate", q_deaths = "Três mortes em dez minutos", q_partydeath = "Alguém do grupo morre",
    q_wipe = "O grupo inteiro morto", q_revive = "Ao voltar à vida", q_breath = "Muito tempo debaixo d'água",
    q_fall = "Queda longa", q_loot = "Item raro ou melhor", q_spend = "Compra ou conserto caro",
    q_bagsfull = "Bolsas cheias", q_login = "Ao entrar no jogo", q_dungeon = "Ao entrar em masmorra",
    q_highzone = "Zona acima do seu nível", q_hearth = "Ao usar a pedra de regresso", q_mount = "Ao montar",
    q_afk = "Ao ficar ausente (AFK)",
    q_rest = "Ao sentar, comer ou beber", q_gather = "Ao minerar, colher, esfolar, pescar",
    q_buff = "Ao receber um buff de alguém", q_potion = "Ao tomar uma poção", q_profup = "Ao subir de profissão", q_lowmana = "Mana baixa", q_bank = "Ao abrir o banco", q_vendor = "Ao falar com um vendedor", q_city = "Ao entrar numa capital", q_inn = "Ao entrar numa taverna",
    q_random = "De vez em quando, pelo mundo (andando, farmando)",
    q_drunk = "Bêbado (uma fala de vez em quando, enrolada, enquanto durar)", q_sober = "Quando passa o porre",
    q_mycrit = "Em combate: você acerta um crítico", q_mymiss = "Em combate: você erra o golpe",
    q_foeblock = "Em combate: o inimigo apara, se esquiva ou bloqueia", q_foemiss = "Em combate: o inimigo erra em você",
    q_myblock = "Em combate: você apara, se esquiva ou bloqueia", q_foecrit = "Em combate: você leva um crítico",
    cue_mycrit = "Crítico", cue_mymiss = "Errou", cue_foemiss = "O inimigo errou",
    cue_foecrit = "Levou um crítico", cue_foeblock_PARRY = "O inimigo aparou", cue_foeblock_DODGE = "O inimigo se esquivou",
    cue_foeblock_BLOCK = "O inimigo bloqueou", cue_myblock_PARRY = "Você aparou", cue_myblock_DODGE = "Você se esquivou",
    cue_myblock_BLOCK = "Você bloqueou",
    busted = "Preso", bustedD = "Letreiro azul quando quem mata você é um guarda ou um jogador",
    failed = "Missão fracassada", failedD = "Ao abandonar uma missão, ou quando o jogo diz que ela falhou",
    test_busted = "Preso", test_failed = "Missão fracassada", m_busted = "Preso", m_failed = "Missão fracassada",
    f_bustedText = "Morto por guarda ou jogador", f_bustedTextD = "O letreiro azul",
    f_failedText = "Missão abandonada ou falhada", f_failedTextD = "O letreiro vermelho, com o nome da missão embaixo",
    subtitle = "O seu personagem sabe todos os memes",
    tab_general = "Geral", tab_generalD = "O que aparece",
    tab_texts = "Textos", tab_textsD = "O que os letreiros dizem",
    tab_sounds = "Sons", tab_soundsD = "Os seus arquivos",
    card_pos = "Onde os letreiros aparecem", posHint = "Arraste cada tipo de letreiro para onde quiser na tela.",
    posMove = "Mover os letreiros", posReset = "Voltar aos lugares de sempre",
    mover_death = "O letreiro da morte\n(arraste)", mover_card = "Missão cumprida, missão fracassada, subir de nível\n(arraste)",
    mover_caption = "A fala do cemitério e as falas em legenda\n(arraste)",
    moverHint = "Arraste as caixas para onde cada letreiro deve aparecer. A faixa escura acompanha a altura do letreiro da morte.",
    moverDone = "Concluir",
    card_death = "Ao morrer", card_quests = "Missões e nível", card_sound = "Som", card_test = "Testar", card_lang = "Idioma",
    death = "Letreiro", deathD = "O texto grande no meio da tela, com a faixa escura atrás",
    gray = "Tela cinza", grayD = "O mundo fica cinza até você soltar o espírito ou reviver; as janelas não",
    ghost = "Fala ao ir para o cemitério", ghostD = "Ao soltar o espírito: uma fala e a legenda embaixo",
    quest = "Missão cumprida", questD = "Ao entregar uma missão: o letreiro dourado e a linha do respeito",
    level = "Respeito + ao subir de nível", levelD = "Com o nível novo embaixo",
    sound = "Sons", soundD = "Os sons do próprio addon, ou os seus arquivos da pasta Sounds",
    lang_auto = "Idioma do jogo", lang_en = "English", lang_pt = "Português",
    test_death = "Morte", test_quest = "Missão cumprida", test_level = "Subir de nível", test_ghost = "Cemitério",
    card_texts = "O que cada letreiro diz",
    f_deathText = "Ao morrer", f_deathTextD = "O letreiro vermelho",
    f_deathSub = "Linha embaixo (morte)", f_deathSubD = "Opcional, em branco",
    f_ghostText = "Ao ir para o cemitério", f_ghostTextD = "A legenda da fala",
    f_ghostSub = "Crédito da fala", f_ghostSubD = "Embaixo da legenda",
    f_questText = "Missão entregue", f_questTextD = "O letreiro dourado",
    f_respectText = "Respeito", f_respectTextD = "Embaixo da missão, e o título ao subir de nível",
    f_levelText = "Nível", f_levelTextD = "%d é trocado pelo nível novo",
    f_hold = "Segundos do letreiro da morte", f_holdD = "De 1 a 30",
    textsNote = "Enter guarda o texto; a caixa vazia volta ao padrão. Use os botões de testar, em Geral, para ver como fica.",
    card_files = "Os seus arquivos", card_howto = "Como usar os seus sons",
    m_death = "Morte", m_ghost = "Ir para o cemitério", m_quest = "Missão cumprida", m_level = "Subir de nível",
    orMp3 = "(ou .mp3)", play = "Tocar",
    notYet = "ainda não tocou", yourFile = "seu arquivo (%s)", sameFile = "o mesmo da morte (%s)", gameSound = "som do jogo (arquivo não achado)", included = "som do próprio addon",
    noSound = "arquivo não achado (fica sem som)",
    howto = "1. Ponha os arquivos .ogg ou .mp3 na pasta Interface\\AddOns\\KorumWasted\\Sounds, com os nomes acima.\n"
        .. "2. Feche e abra o jogo: ele só enxerga arquivos novos ao iniciar (um /reload não basta).\n"
        .. "3. Clique em Tocar: a linha diz se tocou o seu arquivo ou o som do próprio addon.\n\n"
        .. "A sua fonte para os letreiros (opcional): Fonts\\sign.ttf ou sign.otf. Use só sons e fontes que você "
        .. "tem o direito de usar.",
    fontLine = "Fonte dos letreiros: %s", fontGame = "a do jogo (aparece aqui depois do primeiro letreiro)",
    openWindow = "Abrir a janela", panelDesc = "O seu personagem sabe todos os memes.",
    error = "erro",
}

-- ----------------------------------------------------------------------------
-- The quips: the lines of each moment, per language
-- ----------------------------------------------------------------------------
KW.QUIP_LINES = {}
KW.QUIP_LINES.enUS = {
    lowhp = {"This is fine.", "I'm in danger.", "Emotional damage!", "Bro is cooked.", "Not like this.", "It's joever.", "Lock in. LOCK IN."},
    deaths = {"Why are we still here? Just to suffer?", "Task failed successfully.", "Skill issue.", "-1000 aura.", "It's so over.", "We're cooked.", "You died. Again."},
    partydeath = {"Press F to pay respects.", "F.", "Rest in pepperoni.", "Bro got cooked.", "Oof.", "Another one bites the dust."},
    wipe = {"Mission failed. We'll get 'em next time.", "It's joever.", "GG, go next.", "Well, that escalated quickly.", "Sad violin noises.", "Everything is fine. Nothing is ruined."},
    revive = {"Not today.", "I lived.", "We're so back.", "I'm back, baby!", "Built different.", "+1000 aura.", "Main character energy."},
    breath = {"I have no idea what I'm doing.", "Just keep swimming.", "Glub glub.", "Should have been a fish."},
    fall = {"Parkour!", "I believe I can fly.", "Yeet!", "To infinity and beyond!", "Bombardiro crocodilo!", "Gravity always wins."},
    loot = {"Stonks.", "It's free real estate.", "Sheesh!", "Big W.", "+1000 aura.", "Let him cook.", "Jackpot!"},
    spend = {"Shut up and take my money!", "Not stonks.", "Emotional damage.", "My wallet is crying.", "Bankruptcy speedrun.", "Broke era begins."},
    bagsfull = {"It ain't much, but it's honest work.", "I can stop anytime.", "Do I need all this? Yes.", "Hoarder era.", "Inventory management is my passion."},
    login = {"Hello there.", "Lock in.", "I'm back, baby!", "We're so back.", "Wake up, it's grinding time.", "Main character has entered the chat."},
    dungeon = {"Leeroy Jenkins!", "Brace yourselves.", "Let him cook.", "Lock in.", "This is where the fun begins.", "Tung tung tung sahur!"},
    highzone = {"One does not simply walk into %s.", "Bro thinks he can survive in %s.", "%s? Skill issue incoming.", "I'm not supposed to be in %s, am I?", "%s looks friendly. Surely."},
    hearth = {"Ight, imma head out.", "Peace out.", "I'm out.", "Home, sweet home.", "Gotta go, bye!"},
    mount = {"I am speed.", "Gotta go fast!", "Kachow!", "Vroom vroom.", "Tralalero tralala!", "Ride or die."},
    afk = {"To be continued...", "Directed by Robert B. Weide.", "Brb, touching grass.", "Just a chill guy.", "NPC mode on.", "6 7."},
    rest = {"I'm not made of iron.", "Five more minutes...", "Snack time!", "I'm tired, boss.", "Hydrate or diedrate.", "Self-care day.", "Just a chill guy, chilling."},
    gather = {"It ain't much, but it's honest work.", "Rise and grind.", "Straight to the auction house.", "Stonks incoming.", "Hard work pays off.", "Grindset activated.", "Ka-ching!"},
    buff = {"Thanks, I needed that.", "Buffed and ready.", "I can feel the power!", "Unlimited power!", "Now I'm OP.", "Who needs skill when you have buffs?", "Teamwork makes the dream work."},
    potion = {"Glug glug glug.", "Bottoms up!", "Tastes like victory.", "Don't ask what's in it.", "Doctor's orders.", "Ah, the good stuff.", "Tastes like strawberries. Mostly."},
    profup = {"Level up! Well, sort of.", "Getting better at this.", "Practice makes perfect.", "Master craftsman in the making.", "Ten thousand hours, here I come.", "Big brain move.", "Skill issue? Not anymore."},
    lowmana = {"And that was my last drop of mana.", "I need a drink.", "Running on empty.", "OOM. Again.", "Mana? Never heard of her.", "My mana bar is just decoration.", "Battery at one percent."},
    bank = {"Show me the money!", "My precious...", "Time to count my riches.", "Hoarder mode: on.", "Everything I own, safe and sound.", "This will be useful one day.", "Storage wars."},
    vendor = {"What are you selling?", "Do you have a discount?", "Just browsing.", "I'll take everything.", "Selling my trash, buying more trash.", "How much? Never mind.", "Is this the best price?"},
    city = {"Civilization, finally!", "The big city lights.", "Time to show off my gear.", "Look at all these noobs.", "Home sweet home.", "Mailbox, here I come.", "Ah, the smell of the auction house."},
    inn = {"A pint, please!", "Drinks are on me! Just kidding.", "Finally, a warm bed.", "Barkeep, the usual.", "Rested XP, here I come.", "Best place in Azeroth.", "Who's buying the next round?"},
    random = {"Ten boars, and not one of them has a liver.", "Why do bears never drop paws?", "Who keeps all this stuff inside a bear?", "Just one more quest.", "An MMO, and here I am, alone.", "My bags are a museum of gray items.", "The quest giver could have done this himself.", "Respawn timers are my enemy.", "Where is the flight master when you need one?", "Somewhere, a mob is waiting for me.", "Ding soon. I can feel it.", "Anyone up for a group?", "Hogger is still out there. Somewhere.", "Murlocs. Why is it always murlocs?", "I bet Ragnaros never takes a day off.", "One day I will face Onyxia. From far away.", "Gnomes build it, goblins sell it, I farm it.", "Who cleans up the Deadmines, anyway?"},
    drunk = {"I'm not drunk, you're drunk.", "Who moved the floor?", "This murloc is my best friend now.", "I love you, man. I really mean it.", "One more round, barkeep!", "I can fly. Watch this.", "Why are there two moons? Were there always two moons?", "Hold my beer.", "I'm gonna tell the Lich King what I think of him.", "Where's my horse? Did I come on a horse?", "Nobody respects me in this tavern.", "I'm fine. I'm totally fine. Everything is fine.", "Come at me, raid boss! One on one!", "This round's on me! ...Or not.", "Party at the inn! Everybody's invited!", "I should text my ex.", "Wait, am I Alliance or Horde?", "I'm gonna dance on this table.", "Shh... the guards are listening.", "I know kung fu.", "Leeroy... Jenkins... wait, who's Leeroy?", "Hey, mage! Conjure me another one of these.", "I'm the king of the world!", "I killed ten boars. Or one boar ten times.", "It's not me spinning, it's the world."},
    sober = {"I'm never drinking again.", "My head... who rang that bell?", "What happened last night? Where are my pants?", "Dwarven hangover hits different."},
    mycrit = {"CRIT!", "Emotional damage!", "Sit down, here comes the damage.", "That was personal.", "Get rekt.", "Built different.", "Absolutely demolished."},
    mymiss = {"Missed. Obviously.", "That was on purpose.", "I was aiming at the wind.", "It was lag, I swear!", "My hand slipped.", "Nobody saw that.", "Air ball."},
    foeblock = {"Did this thing take fencing lessons?", "Oh, come on.", "Stop dodging, coward!", "He's hacking.", "Respect my swing!", "Even the boar has reflexes.", "What kind of defense is that?"},
    foemiss = {"Didn't even touch me.", "Missed me!", "Where are you even aiming?", "Not today, champ.", "Hit me properly.", "Glasses, buddy. Glasses.", "So close. Not really."},
    myblock = {"Matrix.", "Cat reflexes.", "Dodged it.", "Thought it'd be easy?", "Too ninja for you.", "Not on my watch.", "Can't touch this."},
    foecrit = {"That hurt my soul.", "Ow, ow, ow!", "Are you crazy?!", "Right in the liver.", "Was that necessary?", "Somebody call a healer!", "I'm seeing stars."},
}
KW.QUIP_LINES.ptBR = {
    lowhp = {"Tá tudo bem.", "Deu ruim.", "Calma, calabreso!", "Dano emocional!", "Ihhh, rapaz...", "Socorro!", "Tô morrendo, mas tô bem."},
    deaths = {"Já acabou, Jéssica?", "Errou feio, errou rude.", "Errou!", "Que fase...", "Sem condições.", "-1000 de aura.", "Paciência, né."},
    partydeath = {"Aperte F para prestar respeito.", "Eita, Giovana.", "F.", "Oloco, meu!", "Já era.", "Vai com Deus, guerreiro."},
    wipe = {"Missão falhou. Na próxima a gente pega.", "Que fase...", "Inacreditável.", "GG, próxima.", "Acabou pra nós.", "Rapaz... não foi dessa vez."},
    revive = {"Hoje não.", "Receba!", "Voltamos!", "O pai tá on.", "+1000 de aura.", "Hoje não, morte.", "Ressuscitei, bebê!"},
    breath = {"Não sei o que estou fazendo.", "Continue a nadar.", "Glub glub.", "Devia ter nascido peixe."},
    fall = {"Parkour!", "Confia.", "Ai, minha coluna!", "Lá vou eu!", "Bombardiro crocodilo!", "A gravidade venceu."},
    loot = {"Stonks.", "É os guri.", "Sou rica!", "Ai, que delícia!", "Chama!", "+1000 de aura.", "Hoje é dia de festa."},
    spend = {"Cala a boca e pega meu dinheiro!", "Not stonks.", "Cadê o dinheiro que tava aqui?", "Dano emocional.", "Tô liso.", "Vou ter que vender um rim."},
    bagsfull = {"Não é muito, mas é trabalho honesto.", "Não cabe mais nada.", "Vai que precisa, né?", "Acumuladora? Eu? Imagina.", "É tudo útil, juro."},
    login = {"Olá.", "Acorda, Pedrinho!", "O pai tá on!", "Voltei, meu povo!", "Bora, bora!", "Chegou quem faltava."},
    dungeon = {"Leeroy Jenkins!", "Taca-lhe pau, Marcos!", "Bora, Bill!", "Agora é sério.", "Vai dar bom. Confia.", "Tung tung tung sahur!"},
    highzone = {"Não se entra simplesmente em %s.", "Que isso, meu filho, calma! Isso aqui é %s!", "Acho que eu não devia estar em %s.", "Sabe de nada, inocente. Isto é %s.", "%s parece tranquilo. Parece."},
    hearth = {"Fui.", "Só os loucos sabem.", "Partiu casa!", "Tchau, tchau!", "Vazei."},
    mount = {"Eu sou a velocidade.", "Sai da frente!", "Vrum vrum!", "Kachow!", "Tralalero tralalá!", "Pisa fundo!"},
    afk = {"Continua...", "Senhor? Senhor?", "Já volto.", "Fui tocar grama.", "Modo NPC.", "6 7."},
    rest = {"Descansar, que ninguém é de ferro.", "Só mais cinco minutinhos...", "Hora do lanche!", "Tô cansado, chefe.", "Pausa pro café.", "Deixa eu sentar aqui rapidinho.", "Ninguém é de ferro."},
    gather = {"Não é muito, mas é trabalho honesto.", "Trabalhe enquanto eles dormem.", "Foco, força e fé.", "Direto pro leilão.", "Isso aqui vale ouro.", "Bora trabalhar!", "Dinheiro no bolso."},
    buff = {"Valeu, tava precisando.", "Agora sim!", "Tô sentindo o poder!", "Poder ilimitado!", "Agora eu tô roubado.", "Quem precisa de talento com um buff desses?", "Juntos somos mais fortes."},
    potion = {"Glub glub glub.", "Desce redondo.", "Não pergunta o que tem dentro.", "Gosto de vitória.", "Saúde!", "Receita do médico.", "Isso que é suco."},
    profup = {"Subi! Mais ou menos.", "Tô ficando bom nisso.", "A prática leva à perfeição.", "Profissão subindo, bolso enchendo.", "Futuro mestre artesão.", "Só mais dez mil horas.", "Jogada de mestre."},
    lowmana = {"Tô sem mana!", "Preciso de uma bebida.", "Rodando no vazio.", "OOM. De novo.", "Mana? Nem conheço.", "Minha barra de mana é só enfeite.", "Bateria em um por cento."},
    bank = {"Cadê o meu dinheiro?", "Meu precioso...", "Hora de contar a fortuna.", "Guardando pra quando precisar.", "Isso aqui ainda vai servir.", "O cofre tá cheio de tralha.", "Meu tesouro."},
    vendor = {"Faz um precinho?", "Tem desconto?", "Só tô olhando.", "Me vê tudo.", "Vendendo lixo, comprando mais lixo.", "Quanto custa? Ah, deixa.", "Aceita fiado?"},
    city = {"Civilização, finalmente!", "Cidade grande, hein?", "Hora de desfilar com meu equipamento.", "Olha quanto noob.", "Lar, doce lar.", "Correio, aí vou eu.", "Ah, o cheirinho de leilão."},
    inn = {"Uma cerveja, por favor!", "A rodada é por minha conta! Brincadeira.", "Finalmente, uma cama quente.", "O de sempre, taberneiro.", "Descanso garantido.", "Melhor lugar de Azeroth.", "Quem paga a próxima rodada?"},
    random = {"Dez javalis, e nenhum tem fígado.", "Por que urso nunca dropa pata?", "Quem guarda tanta coisa dentro de um urso?", "Só mais uma missão.", "Um MMO, e eu aqui sozinho.", "Minhas bolsas são um museu de item cinza.", "O NPC podia fazer isso sozinho, né?", "O respawn é meu inimigo.", "Cadê o mestre de voo quando a gente precisa?", "Em algum lugar, um bicho está me esperando.", "Tô sentindo, o up tá vindo.", "Alguém aí quer grupo?", "O Hogger ainda está por aí. Em algum lugar.", "Murloc. Por que sempre murloc?", "Aposto que o Ragnaros nunca tira folga.", "Um dia eu encaro a Onyxia. De longe.", "Gnomo inventa, goblin vende, eu farmo.", "Quem será que limpa as Minas Mortas?"},
    drunk = {"Eu não tô bêbado, você que tá.", "Quem mexeu no chão?", "Esse murloc agora é meu melhor amigo.", "Eu te amo, cara. É sério.", "Desce mais uma, taberneiro!", "Eu consigo voar. Olha só.", "Por que tem duas luas? Sempre teve duas luas?", "Segura minha cerveja.", "Vou falar umas verdades pro Lich Rei.", "Cadê meu cavalo? Eu vim de cavalo?", "Ninguém me respeita nessa taverna.", "Tá tudo bem. Tá tudo ótimo. Tô de boa.", "Bora, chefão! No x1!", "Essa rodada é por minha conta! ...Ou não.", "Hoje tem festa na taverna! Todo mundo convidado!", "Vou mandar mensagem pra minha ex.", "Calma, calabreso... calma eu.", "Pera, eu sou da Aliança ou da Horda?", "Vou subir nessa mesa e dançar.", "Shh... os guardas tão ouvindo.", "O pai tá on. O pai tá muito on.", "Ô, mago! Conjura mais uma dessa aí.", "Eu sou o rei do mundo!", "Amanhã eu paro de beber. E começo a dieta.", "Não sou eu que tô girando, é o mundo."},
    sober = {"Nunca mais eu bebo.", "Minha cabeça... quem tocou esse sino?", "O que aconteceu ontem? Cadê minha calça?", "Ressaca de anão é outro nível."},
    mycrit = {"CRITOU!", "Dano emocional!", "Senta que lá vem dano.", "Isso foi pessoal.", "Tá pago.", "Aqui é físico!", "Que pancada, meu Deus."},
    mymiss = {"Errou feio, errou rude.", "Foi de propósito.", "Eu tava mirando no vento.", "O lag, foi o lag!", "Minha mão escorregou.", "Ninguém viu isso.", "Errar é humano. Errar três vezes sou eu."},
    foeblock = {"Esse bicho fez aula de esgrima?", "Ah, para né.", "Desvia não, covarde!", "Ele tá de hack.", "Respeita meu golpe!", "Até o javali tem reflexo.", "Que defesa é essa?"},
    foemiss = {"Nem encostou.", "Errou!", "Tá mirando onde?", "Hoje não, campeão.", "Bate direito, rapaz.", "Óculos, amigão. Óculos.", "Quase, hein."},
    myblock = {"Matrix.", "Reflexo de gato.", "Desviei, otário.", "Achou que ia ser fácil?", "Ninja demais.", "Aqui não, violão.", "Tô liso."},
    foecrit = {"Isso doeu na alma.", "Ai, ai, ai!", "Tá maluco?!", "Essa foi no fígado.", "Precisava disso?", "Chama o curandeiro!", "Tô vendo estrelas."},
}

-- the keys of the signs the player may rewrite
KW.SIGN_KEYS = {"deathText", "deathSub", "questText", "respectText", "levelText", "ghostText", "ghostSub", "bustedText", "failedText"}

function KW.Lang()
    local chosen = KW.db and KW.db.lang
    if chosen == "enUS" or chosen == "ptBR" then return chosen end
    return (GetLocale and GetLocale() == "ptBR") and "ptBR" or "enUS"
end

function KW.T(key, ...)
    local text = L[KW.Lang()][key] or L.enUS[key] or key
    if select("#", ...) > 0 then return string.format(text, ...) end
    return text
end

-- what a sign says: what the player wrote, else the default of the language
function KW:SignText(key)
    local own = self.db and self.db[key]
    if own ~= nil then return own end
    return L[KW.Lang()]["sign_" .. key] or ""
end

-- a text typed in the window: kept only when it is not the default (so the default follows the language)
function KW:SetSignText(key, text)
    text = text or ""
    if text == "" and key ~= "deathSub" and key ~= "ghostSub" then text = nil end
    if text == L[KW.Lang()]["sign_" .. key] then text = nil end
    self.db[key] = text
end

-- saves from before the languages kept the Portuguese defaults as if typed: they become "the default" again
function KW:MigrateTexts()
    for _, key in ipairs(KW.SIGN_KEYS) do
        local v = self.db[key]
        if v ~= nil and (v == L.ptBR["sign_" .. key] or v == L.enUS["sign_" .. key]) then self.db[key] = nil end
    end
end

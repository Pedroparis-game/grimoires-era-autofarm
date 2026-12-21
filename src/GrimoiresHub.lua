--[[
    Grimoires Hub v3 - arquivo unico (cole no executor; sem dependencias externas)
    Jogo: https://www.roblox.com/games/120299741604934  (grupo "Grimoires Era", lancado em out/2026)

    PUBLICADO nas wikis de fas (nao medido por este projeto): NPCs, niveis, mobs, quantidades, teclas
    (M1, 2 = magia, Z X C V = skills, E = interagir, L = mapa, M = menu) e o botao "Repeat Quest".
    VISTO num print do jogo (21/12/2026, "Release V0.4"): interface em portugues ("Fale com o Guardiao da
    Estrada"), marcador "Mission 1452m" na bussola, barra "Nivel 60 . 3.7M / 4.1M", espada no slot 1, grimorio no 2.
    VISTO em print e video da v2: dialogo com "2 CANCELAR" e "1 ACEITAR"; o mob "Bandit Scout" aparece como "Batedor Bandido
    [Nv. 10]"; M1 e skills Z e X tiram vida com o slot 2; 1 m da tela = 1 stud; voando 6 studs acima do mob, de corpo
    reto, boa parte dos golpes passa por cima dele.
    DESCONHECIDO: remotes, pastas do Workspace, layout da GUI e posicoes. O hub nao chuta nada disso:
    acha NPCs e mobs pelo nome, le a missao pelo texto da tela e aprende posicoes quando voce passa por perto.

    Teclas: F6 liga/desliga o farm | RightControl minimiza | End encerra o hub.
]]

local VERSION = 3
-- GameId e PlaceId batem entre si num rastreador publico (dez/2026); o PlaceId tambem aparece nas wikis.
local GAME = { GameId = 10770749098, PlaceId = 120299741604934 }

------------------------------------------------------------------------------------------------
-- Rota de missoes. Fonte: grimoires-era.wiki e grimoireseras.wiki, consultadas em 21/12/2026.
-- count = nil quando a wiki nao informa. manual = passo que o hub nao faz (fica fora do automatico).
------------------------------------------------------------------------------------------------
local ROUTE = {
    { level = 1, giver = "Bandit Hunter", mobs = { "Bandit" }, count = 5 },
    { level = 10, giver = "Road Warden", mobs = { "Bandit Scout" }, count = 6 },
    { level = 16, giver = "Bandit Chief Hunter", mobs = { "Bandit Chief" }, count = 1, boss = true },
    { level = 20, giver = "Caravan Guard", mobs = { "Bandit Brute", "Brutal Bandit" }, count = 6 },
    { level = 26, giver = "Village Elder", mobs = { "Rogue Mage" }, count = 1, boss = true },
    { level = 30, giver = "Grimoire Guardian", mobs = { "Grimoire Thief" }, count = 1, boss = true },
    { level = 40, giver = "Kikawa Guard", mobs = { "Bandit Veteran" }, count = 7 },
    { level = 46, giver = "Knight Recruiter", mobs = { "Bandit Warlord" }, count = 1, boss = true },
    { level = 50, giver = "Capital Patrol", mobs = { "Bandit Raider" }, count = 8 },
    { level = 60, giver = "Capital Gatekeeper", mobs = { "Bandit Elite" }, count = 8 },
    { level = 70, giver = "Farmer", mobs = { "Boar" }, count = 5 },
    { level = 80, giver = "Old Farmer", mobs = { "Boar Boss" }, count = 1, boss = true },
    { level = 110, giver = "Ward Keeper", mobs = { "Corrupted Wizard" }, count = 6, manual = "pede 4 Iron Ore" },
    { level = 150, giver = "Outpost Captain", mobs = { "Orc" } },
    { level = 200, giver = "Veteran Captain", mobs = { "Orc King" }, count = 1, boss = true },
    { level = 480, giver = "Frontier Guard", mobs = { "Corrupt Nobleman" }, count = 7 },
    { level = 620, giver = "Mine Foreman", mobs = { "Earth Knight Captain" }, count = 1, boss = true },
}
for _, e in ipairs(ROUTE) do e.id = e.mobs[1] end

-- Ativos segundo destructoid.com em 21/12/2026. O jogo pede entrar no grupo do Roblox para resgatar.
local CODES = { "RELEASE!!", "NewEventSoon??", "5MVisits!!", "5.5MVisits!!" }

local DEFAULT_CONFIG = {
    Farm = {
        Mode = "Auto",      -- "Auto" (missao pelo nivel) | "Current" (a missao que esta na tela) | "Mobs" (so mata)
        Mobs = {},          -- modo "Mobs": { ["Bandit"] = true }
        ExtraMobs = "",     -- nomes extras separados por virgula
        SearchRadius = 300, -- ate onde procura o mob em volta do NPC ou do acampamento
        LootChests = true,
        LootRadius = 30,
    },
    Quest = { Level = 0, AutoRepeat = true, Bosses = true }, -- Level 0 = ler do jogo
    Move = { Mode = "Walk", FlyWhenStuck = true, FlySpeed = 60, FlyAltitude = 40, FlyPosition = "Side", FlyHeight = 6, SprintKey = "None" },
    Combat = {
        Range = 7, Interval = 0.25, NoDamage = 5,
        Slot = "Auto",      -- "Auto" (descobre) | "None" | "1" | "2" (2 = magia, segundo a wiki)
        Plan = "",          -- metodo de ataque que ja tirou vida (salvo sozinho)
        Skills = true, SkillKeys = { Z = true, X = true, C = true, V = true }, SkillInterval = 6, SkillRange = 25,
    },
    Safety = { RestBelow = 30, ResumeAt = 80, MaxDeaths = 4, StopAfterMin = 0, AntiAfk = true },
    Esp = { Targets = false, Bosses = false, Givers = false, Distance = 600 },
    UI = { Scale = 1, StatusBar = true, Minimized = false },
    Codes = { Tried = {} },
    Places = {},            -- [PlaceId] = { givers = { nome = {x,y,z} }, mobs = { nome = {x,y,z} } }
}

------------------------------------------------------------------------------------------------
-- Servicos e estado
------------------------------------------------------------------------------------------------
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local PathfindingService = game:GetService("PathfindingService")
local VirtualInputManager = game:GetService("VirtualInputManager")
local VirtualUser = game:GetService("VirtualUser")
local HttpService = game:GetService("HttpService")
local GuiService = game:GetService("GuiService")
local StarterGui = game:GetService("StarterGui")
local LocalPlayer = Players.LocalPlayer

local env = (getgenv and getgenv()) or _G
if env.__GrimoiresHub and env.__GrimoiresHub.Unload then pcall(env.__GrimoiresHub.Unload) end

local State = {
    running = true, farming = false, status = "Parado", hint = nil,
    kills = 0, missions = 0, farmStart = 0, farmTime = 0,
    quest = nil,          -- { entry, mob, cur, max, source = "tela"|"contado", done, doneAt, since }
    blocked = {},         -- [entry.id] = os.clock() ate quando pular
    deaths = {}, entryDeaths = {},
    connections = {}, hubFrames = {}, spiral = {},
    repeatAt = -100,
    skipMob = setmetatable({}, { __mode = "k" }), -- mobs inalcancaveis -> ate quando pular
}

local function connect(signal, fn)
    local c = signal:Connect(fn)
    table.insert(State.connections, c)
    return c
end

local function notify(msg)
    pcall(function() StarterGui:SetCore("SendNotification", { Title = "Grimoires Hub", Text = msg, Duration = 6 }) end)
end

------------------------------------------------------------------------------------------------
-- Logica pura (sem acesso ao jogo: verificada em tests/)
------------------------------------------------------------------------------------------------
local Logic = {}

function Logic.trim(s) return (string.gsub(s, "^%s*(.-)%s*$", "%1")) end

-- Tira tags e acentos (a interface do jogo pode estar em portugues); o que sobrar fora do ASCII vira espaco.
local ACCENTS = {}
for base, list in pairs({ a = "áàâã", e = "éê", i = "í", o = "óôõ", u = "úü", c = "ç", A = "ÁÀÂÃ", E = "ÉÊ", I = "Í", O = "ÓÔÕ", U = "ÚÜ", C = "Ç" }) do
    for _, code in utf8.codes(list) do ACCENTS[utf8.char(code)] = base end
end
function Logic.plain(s)
    s = string.gsub(tostring(s), "<[^>]->", " ")
    s = string.gsub(s, "[\194-\244][\128-\191]+", function(ch) return ACCENTS[ch] or " " end)
    return s
end
local foldCache, foldCount = {}, 0
function Logic.fold(raw)
    local s = foldCache[raw]
    if s then return s end
    s = Logic.trim((string.gsub(string.lower(Logic.plain(raw)), "%s+", " ")))
    foldCount += 1
    if foldCount > 4000 then foldCache, foldCount = {}, 0 end
    foldCache[raw] = s
    return s
end

local function singular(w)
    if string.find(w, "[dt]ores$") then return string.sub(w, 1, -3) end -- batedores -> batedor
    if string.sub(w, -3) == "oes" then return string.sub(w, 1, -4) .. "ao" end -- ladroes -> ladrao
    if string.sub(w, -3) == "men" then return string.sub(w, 1, -4) .. "man" end
    if #w > 3 and string.sub(w, -1) == "s" and string.sub(w, -2) ~= "ss" then return string.sub(w, 1, -2) end
    return w
end

-- "Bandit Scouts [Lv. 10]", "BanditScout-1a2b3c4d-..." e "<b>bandit scout</b>" viram "bandit scout".
local keyCache, keyCount = {}, 0
function Logic.key(raw)
    raw = tostring(raw)
    if keyCache[raw] then return keyCache[raw] end
    local s = Logic.plain(raw)
    s = string.gsub(s, "%-%x%x%x%x%x%x%x%x%-[%x%-]*$", " ")
    s = string.gsub(s, "(%l)(%u)", "%1 %2")
    s = " " .. string.lower(s)
    s = string.gsub(s, "%f[%a]lvl?%.?%s*%d+", " ")
    s = string.gsub(s, "%f[%a]nv%.?%s*%d+", " ")
    s = string.gsub(s, "%f[%a]level%s*%d+", " ")
    s = string.gsub(s, "%f[%a]nivel%s*%d+", " ")
    s = string.gsub(s, "[%d%p]", " ")
    local words = {}
    for w in string.gmatch(s, "%S+") do table.insert(words, singular(w)) end
    keyCount += 1
    if keyCount > 4000 then keyCache, keyCount = {}, 0 end -- plaquinhas de vida geram textos sem fim
    keyCache[raw] = table.concat(words, " ")
    return keyCache[raw]
end

function Logic.matchesAny(name, list)
    local k = Logic.key(name)
    if k == "" then return false end
    for _, target in ipairs(list) do if Logic.key(target) == k then return true end end
    return false
end

-- Nome mais longo da lista que aparece (palavras inteiras) no texto: "Bandit Scouts" nunca vira "Bandit".
function Logic.findName(text, names)
    local hay = " " .. Logic.key(text) .. " "
    local best, bestLen
    for _, n in ipairs(names) do
        local k = Logic.key(n)
        if k ~= "" and (not bestLen or #k > bestLen) and string.find(hay, " " .. k .. " ", 1, true) then
            best, bestLen = n, #k
        end
    end
    return best
end

function Logic.parseCount(text)
    local a, b = string.match(string.gsub(text, "<[^>]->", ""), "(%d+)%s*/%s*(%d+)")
    a, b = tonumber(a), tonumber(b)
    if not a or b < 1 or b > 999 then return nil end
    return a, b
end

-- Objetivos que nao sao de matar (falar, coletar, minerar) sao ignorados.
function Logic.isKillText(text)
    local k = " " .. Logic.key(text) .. " "
    for _, w in ipairs({ "talk", "speak", "collect", "gather", "mine", "deliver", "return",
        "fale", "converse", "colete", "minere", "entregue", "volte", "retorne" }) do
        if string.find(k, " " .. w .. " ", 1, true) then return false end
    end
    return true
end

local VERBS = {
    talk = { "fale com ", "converse com ", "volte para ", "volte ate ", "retorne para ", "retorne a ", "retorne ao ",
        "talk to ", "speak to ", "speak with ", "return to ", "report to " },
    kill = { "derrote ", "mate ", "elimine ", "cace ", "espante ", "afugente ", "expulse ", "enfrente ", "venca ", "ataque ", "destrua ",
        "acabe com ", "defeat ", "kill ", "slay ", "hunt ", "eliminate ", "drive off ", "fight ", "beat ", "destroy ", "clear " },
    other = { "colete ", "pegue ", "reuna ", "va ate ", "va para ", "siga ", "encontre ", "procure ", "investigue ", "minere ", "entregue ",
        "liberte ", "resgate ", "salve ", "solte ", "abra ", "use ", "interaja com ", "examine ", "inspecione ", "chegue ", "visite ",
        "escolte ", "proteja ", "defenda ", "ative ", "recupere ", "leve ", "traga ", "entre ", "explore ", "localize ",
        "free ", "rescue ", "save ", "release ", "open ", "interact with ", "inspect ", "visit ", "escort ", "protect ", "defend ",
        "activate ", "recover ", "bring ", "take ", "enter ", "locate ",
        "collect ", "gather ", "go to ", "follow ", "find ", "search ", "investigate ", "mine ", "deliver ", "reach " },
}
-- "Fale com o Guardiao da Estrada" -> "talk", "guardiao da estrada". Texto que nao comeca por verbo de missao -> nil.
function Logic.objective(text)
    local t = string.gsub(Logic.fold(text), "^[^%a]+", "")
    for kind, list in pairs(VERBS) do
        for _, v in ipairs(list) do
            if string.sub(t, 1, #v) == v then
                local subject = string.gsub(string.sub(t, #v + 1), "^%a+ ", function(w)
                    return (w == "o " or w == "a " or w == "os " or w == "as " or w == "the ") and "" or w
                end)
                subject = string.gsub(subject, "%s*[%(%[]?%d+%s*/%s*%d+[%)%]]?$", "")
                if #subject >= 2 then return kind, subject end
            end
        end
    end
    return nil
end

-- "Mission 1452m", "Missao 1,452 m" ou "Quest 1.4km" -> metros.
function Logic.markerDistance(text)
    local word, n, unit = string.match(Logic.fold(text), "^(%a+)%s*:?%s*(%d[%d%.,]*)%s*(k?m)$")
    if word ~= "mission" and word ~= "missao" and word ~= "quest" and word ~= "objective" and word ~= "objetivo" then return nil end
    if unit == "km" then
        n = tonumber((string.gsub(n, ",", ".")))
        return n and n * 1000
    end
    return tonumber((string.gsub(n, "[%.,]", "")))
end

-- Nivel escrito na tela. O segundo retorno diz se veio da barra de XP ("Nivel 60 . 3.7M / 4.1M"), a fonte mais confiavel.
function Logic.levelFromText(text)
    local s = string.gsub(Logic.fold(text), "(%d),(%d%d%d)", "%1%2")
    local word, n, rest = string.match(s, "^(%a+)%.?%s*:?%s*(%d+)(.*)$")
    if word ~= "nivel" and word ~= "level" and word ~= "lv" and word ~= "lvl" then return nil end
    if rest == "" then return tonumber(n), false end
    if string.find(rest, "%d.*/.*%d") then return tonumber(n), true end
    return nil
end

-- Ajusta d = c + gx.x + gz.z nas amostras { x, z, d }. O objetivo fica na direcao -(gx, gz) e o tamanho do vetor
-- diz quantos "metros" da tela valem 1 stud. nil quando as amostras estao em linha ou nao fazem sentido.
function Logic.gradient(samples)
    local n, mx, mz, md = #samples, 0, 0, 0
    if n < 3 then return nil end
    for _, p in ipairs(samples) do mx += p.x / n; mz += p.z / n; md += p.d / n end
    local xx, zz, xz, xd, zd = 0, 0, 0, 0, 0
    for _, p in ipairs(samples) do
        local x, z, d = p.x - mx, p.z - mz, p.d - md
        xx += x * x; zz += z * z; xz += x * z; xd += x * d; zd += z * d
    end
    local det, trace = xx * zz - xz * xz, xx + zz
    local spread = (trace - math.sqrt(math.max(trace * trace - 4 * det, 0))) / 2 -- menor autovalor: abertura fora da linha
    if spread < 6 then return nil end
    local gx, gz = (xd * zz - zd * xz) / det, (zd * xx - xd * xz) / det
    local k = math.sqrt(gx * gx + gz * gz)
    if k < 0.12 or k > 1.6 then return nil end
    return gx, gz, k
end

-- Missao mais alta que o nivel permite. o = { bosses, blocked, now, known = function(entry) }
function Logic.pickQuest(route, level, o)
    local best
    for _, e in ipairs(route) do
        if e.level <= level and not e.manual and (o.bosses or not e.boss) and (o.blocked[e.id] or 0) <= o.now
            and (not o.known or o.known(e)) and (not best or e.level > best.level) then
            best = e
        end
    end
    return best
end

-- Botoes que o hub nunca aperta (compras, gastos e coisas que apagam progresso).
function Logic.isSafeButton(text)
    local s = Logic.fold(text)
    for _, w in ipairs({ "robux", "r$", "buy", "purchase", "comprar", "gamepass", "reset", "sell", "delete", "spin",
        "ignore", "decline", "cancel", "vender", "resetar", "redefinir", "excluir", "girar", "ignorar", "recusar", "loja", "shop" }) do
        if string.find(s, w, 1, true) then return false end
    end
    return true
end

-- Texto de um botao sem o atalho de teclado: "1 ACEITAR", "[1] Aceitar" e "ACEITAR 1" -> "aceitar", "1".
function Logic.choice(text)
    local f = Logic.fold(text)
    local digit, rest = string.match(f, "^[%[%(]?(%d)[%]%)%.:]*%s+(.+)$")
    if not digit then rest, digit = string.match(f, "^(.+)%s+[%[%(]?(%d)[%]%)]?$") end
    return (string.gsub(rest or f, "[%.!>]+%s*$", "")), digit
end

-- Indice do primeiro texto que casa, na ordem de prioridade das palavras.
function Logic.pickButton(texts, words)
    for _, w in ipairs(words) do
        for i, t in ipairs(texts) do
            if Logic.isSafeButton(t) and Logic.trim((Logic.choice(t))) == w then return i end
        end
    end
    return nil
end

-- Opcao de dialogo desconhecida: a primeira segura que tenha texto e nao feche a conversa.
function Logic.pickAnyChoice(texts)
    local closing = { fechar = true, close = true, sair = true, leave = true, exit = true, nao = true, no = true, bye = true, tchau = true, x = true }
    for i, t in ipairs(texts) do
        local f = Logic.fold(t)
        if #f >= 2 and string.find(f, "%a%a") and Logic.isSafeButton(t) and not closing[string.match(f, "%a+")] then return i end
    end
    return nil
end

-- Pontos de busca em volta de um centro: aneis de `step` em `step` studs ate `radius`.
function Logic.ringPoint(n, step, radius)
    if n == 0 then return 0, 0 end
    local ring, left = 1, n - 1
    while left >= ring * 6 do left -= ring * 6; ring += 1 end
    if ring * step > radius then return nil end
    local a = left / (ring * 6) * math.pi * 2
    return math.cos(a) * ring * step, math.sin(a) * ring * step
end

-- Para onde fugir: das 12 direcoes, a que passa mais longe de todos os mobs nos primeiros `dist` studs.
function Logic.escape(from, mobs, dist)
    local best, bestGap
    for i = 0, 11 do
        local a = i / 12 * math.pi * 2
        local dir, gap = Vector3.new(math.cos(a), 0, math.sin(a)), math.huge
        for d = 6, dist, 6 do
            for _, m in ipairs(mobs) do gap = math.min(gap, (from + dir * d - m).Magnitude) end
        end
        if not best or gap > bestGap then best, bestGap = from + dir * dist, gap end
    end
    return best
end

-- Trechos de voo: perto vai direto; longe sobe, atravessa e desce.
function Logic.flyLegs(from, goal, altitude)
    local flat = Vector3.new(goal.X - from.X, 0, goal.Z - from.Z).Magnitude
    if flat <= 80 then return { goal } end
    local y = math.max(from.Y, goal.Y) + altitude
    return { Vector3.new(from.X, y, from.Z), Vector3.new(goal.X, y, goal.Z), goal }
end

-- Proxima acao do ciclo.
function Logic.decide(o)
    if o.lowHealth then return "REST" end
    if o.mode == "Mobs" then
        if not o.hasMobs then return "BLOCKED", "Escolha pelo menos um mob na aba Missões" end
        return o.targetVisible and "FIGHT" or "SEARCH"
    end
    local tracked = o.tracked
    local complete = tracked and tracked.kind == "kill" and tracked.cur and tracked.cur >= tracked.max
    if complete then tracked = nil end
    if o.mode == "Current" and tracked and tracked.kind ~= "kill" then return "TRACK" end
    if o.quest and not o.quest.done then return o.targetVisible and "FIGHT" or "SEARCH" end
    if o.quest and o.quest.done and o.autoRepeat and o.now - o.quest.doneAt < 2.5 then return "WAIT_REPEAT" end
    if o.mode == "Current" then
        if tracked then return "TRACK" end
        if complete then return "BLOCKED", "Objetivo completo: esperando o jogo mostrar o próximo" end
        return "BLOCKED", "Não achei missão na tela. No menu Missões do jogo, escolha uma e ligue o Rastrear"
    end
    if not o.level then return "BLOCKED", "Não consegui ler seu nível: digite em Missões > Meu nível" end
    if not o.entry and tracked then return "TRACK" end -- a historia passa pelos NPCs que faltam gravar
    if not o.entry then
        return "BLOCKED", o.best and ("Vá uma vez até %s (mapa: tecla L) para o hub gravar o lugar"):format(o.best.giver)
            or "Nenhuma missão disponível agora para o seu nível"
    end
    return "GET_QUEST"
end

function Logic.formatTime(s)
    s = math.floor(s)
    if s >= 3600 then return ("%dh%02d"):format(s // 3600, s % 3600 // 60) end
    return ("%dm%02d"):format(s // 60, s % 60)
end

-- Copia para `dst` so o que existe em `def` com o mesmo tipo (arquivo salvo pode estar velho ou quebrado).
function Logic.merge(def, saved)
    local out = {}
    for k, v in pairs(def) do
        local s = type(saved) == "table" and saved[k] or nil
        if type(v) == "table" then
            if next(v) == nil or k == "SkillKeys" then
                out[k] = table.clone(type(s) == "table" and s or v)
            else
                out[k] = Logic.merge(v, s)
            end
        elseif type(s) == type(v) and s == s then
            out[k] = s
        else
            out[k] = v
        end
    end
    return out
end

------------------------------------------------------------------------------------------------
-- Config salva em GrimoiresHub/config.json
------------------------------------------------------------------------------------------------
local Store = { dir = "GrimoiresHub", path = "GrimoiresHub/config.json", dirty = false }
Store.available = type(writefile) == "function" and type(readfile) == "function" and type(isfile) == "function"

function Store.load()
    local saved
    if Store.available and isfile(Store.path) then
        local ok, data = pcall(function() return HttpService:JSONDecode(readfile(Store.path)) end)
        if ok then saved = data else notify("Config salva estava ilegível; usando o padrão.") end
    end
    return Logic.merge(DEFAULT_CONFIG, saved)
end

local CONFIG = Store.load()

function Store.save()
    if not Store.available or not Store.dirty then return end
    Store.dirty = false
    pcall(function()
        if type(isfolder) == "function" and type(makefolder) == "function" and not isfolder(Store.dir) then makefolder(Store.dir) end
        writefile(Store.path, HttpService:JSONEncode(CONFIG))
    end)
end

local function markDirty() Store.dirty = true end

function Store.place()
    local id = tostring(game.PlaceId)
    local p = CONFIG.Places[id]
    if type(p) ~= "table" or type(p.givers) ~= "table" or type(p.mobs) ~= "table" then
        p = { givers = {}, mobs = {} }
        CONFIG.Places[id] = p
    end
    if type(p.alias) ~= "table" then p.alias = {} end -- texto do objetivo -> nome do mob (aprendido quando o contador sobe)
    return p
end

function Store.position(kind, name)
    local v = Store.place()[kind][Logic.key(name)]
    if type(v) ~= "table" or type(v[1]) ~= "number" or type(v[2]) ~= "number" or type(v[3]) ~= "number" then return nil end
    return Vector3.new(v[1], v[2], v[3])
end

function Store.remember(kind, name, pos)
    local old = Store.position(kind, name)
    if old and (old - pos).Magnitude < 25 then return end
    Store.place()[kind][Logic.key(name)] = { math.floor(pos.X + 0.5), math.floor(pos.Y + 0.5), math.floor(pos.Z + 0.5) }
    markDirty()
end

------------------------------------------------------------------------------------------------
-- Mundo: personagem, mobs e NPCs achados pelo nome
------------------------------------------------------------------------------------------------
local World = { humanoids = {}, prompts = {}, names = setmetatable({}, { __mode = "k" }) }

function World.track(inst)
    if inst:IsA("Humanoid") then World.humanoids[inst] = true
    elseif inst:IsA("ProximityPrompt") then World.prompts[inst] = true end
end
for _, d in ipairs(workspace:GetDescendants()) do World.track(d) end
connect(workspace.DescendantAdded, World.track)
connect(workspace.DescendantRemoving, function(inst)
    World.humanoids[inst] = nil
    World.prompts[inst] = nil
end)

function World.character()
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not hum or not root or hum.Health <= 0 then return nil end
    return char, hum, root
end

function World.rootOf(model)
    local r = model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart or model:FindFirstChildWhichIsA("BasePart", true)
    if not r or not r:IsA("BasePart") then return nil end
    local p = r.Position
    if p.X ~= p.X or p.Y ~= p.Y or p.Z ~= p.Z or p.Magnitude > 1e6 then return nil end
    return r
end

-- Nomes possiveis de um Model: nome, DisplayName, atributos de nome e texto da plaquinha em cima dele.
function World.namesOf(model)
    local c = World.names[model]
    if c and os.clock() - c.at < 5 then return c.list end
    local list = { model.Name }
    local hum = model:FindFirstChildOfClass("Humanoid")
    if hum and type(hum.DisplayName) == "string" and hum.DisplayName ~= "" then table.insert(list, hum.DisplayName) end
    for k, v in pairs(model:GetAttributes()) do
        if type(v) == "string" and string.find(string.lower(k), "name", 1, true) then table.insert(list, v) end
    end
    for _, d in ipairs(model:GetDescendants()) do
        if d:IsA("TextLabel") and d:FindFirstAncestorOfClass("BillboardGui") then table.insert(list, d.Text) end
    end
    World.names[model] = { at = os.clock(), list = list }
    return list
end

function World.isNamed(model, targets)
    for _, n in ipairs(World.namesOf(model)) do if Logic.matchesAny(n, targets) then return true end end
    return false
end

function World.isPlayer(model)
    return model == LocalPlayer.Character or Players:GetPlayerFromCharacter(model) ~= nil
end

-- Mobs vivos com um dos nomes, do mais perto ao mais longe. Jogadores nunca entram.
function World.mobs(targets, from, maxDist)
    local out = {}
    for hum in pairs(World.humanoids) do
        local model = hum.Parent
        if model and model:IsA("Model") and hum.Health > 0 and not World.isPlayer(model) and World.isNamed(model, targets) then
            local root = World.rootOf(model)
            local dist = root and (root.Position - from).Magnitude
            if dist and dist <= maxDist and (State.skipMob[model] or 0) <= os.clock() then
                table.insert(out, { model = model, hum = hum, root = root, dist = dist })
            end
        end
    end
    table.sort(out, function(a, b) return a.dist < b.dist end)
    return out
end

function World.promptPos(prompt)
    local p = prompt.Parent
    if not p then return nil end
    if p:IsA("Attachment") then return p.WorldPosition end
    if p:IsA("BasePart") then return p.Position end
    if p:IsA("Model") then local r = World.rootOf(p); return r and r.Position end
    return nil
end

-- Ponto fixo que o proprio jogo guarda com o nome do NPC ou do mob (CFrameValue, marcador, spawn). Existe mesmo quando o
-- NPC ainda nao carregou. Uma varredura do jogo serve para todos os nomes e vale por 2 minutos.
World.anchorAt, World.anchorNames, World.anchors = nil, {}, {}
function World.anchor(name)
    local key = string.lower(name)
    if World.anchorNames[key] and World.anchorAt and os.clock() - World.anchorAt < 120 then return World.anchors[key] end
    World.anchorNames[key] = true
    for _, e in ipairs(ROUTE) do
        World.anchorNames[string.lower(e.giver)] = true
        for _, m in ipairs(e.mobs) do World.anchorNames[string.lower(m)] = true end
    end
    World.anchorAt, World.anchors = os.clock(), {}
    for _, holder in ipairs({ game:GetService("ReplicatedStorage"), workspace }) do
        for _, d in ipairs(holder:GetDescendants()) do
            local k = string.lower(d.Name)
            if World.anchorNames[k] and not World.anchors[k] then
                local pos
                if d:IsA("CFrameValue") then pos = d.Value.Position
                elseif d:IsA("Vector3Value") then pos = d.Value
                elseif holder == workspace and d:IsA("BasePart") then pos = d.Position
                elseif holder == workspace and d:IsA("Attachment") then pos = d.WorldPosition
                elseif holder == workspace and d:IsA("Model") and not World.isPlayer(d) then pos = d:GetPivot().Position end
                if pos and pos.Magnitude > 1 then World.anchors[k] = pos end
            end
        end
    end
    return World.anchors[key]
end

-- NPC pelo nome: primeiro o prompt dele, depois o Model. Fora do alcance do streaming devolve so um ponto (`saved`):
-- a posicao gravada ou a que o jogo guarda.
function World.findGiver(name)
    for prompt in pairs(World.prompts) do
        local pos = World.promptPos(prompt)
        if pos then
            local model = prompt:FindFirstAncestorOfClass("Model")
            if Logic.matchesAny(prompt.ObjectText, { name }) or Logic.matchesAny(prompt.ActionText, { name })
                or (model and model ~= workspace and World.isNamed(model, { name })) then
                return { pos = pos, prompt = prompt }
            end
        end
    end
    for hum in pairs(World.humanoids) do
        local model = hum.Parent
        if model and model:IsA("Model") and not World.isPlayer(model) and World.isNamed(model, { name }) then
            local root = World.rootOf(model)
            if root then return { pos = root.Position } end
        end
    end
    local saved = Store.position("givers", name) or World.anchor(name)
    return saved and { pos = saved, saved = true } or nil
end

World.giverCache = {}
function World.giver(name, fresh)
    local c = World.giverCache[name]
    if fresh or not c or os.clock() - c.at > 1 then
        c = { at = os.clock(), found = World.findGiver(name) }
        World.giverCache[name] = c
    end
    return c.found
end

function World.nearestPrompt(pos, radius, skip)
    local best, bestD = nil, radius
    for prompt in pairs(World.prompts) do
        local p = prompt.Enabled and not (skip and skip[prompt]) and World.promptPos(prompt)
        if p and (p - pos).Magnitude < bestD then best, bestD = prompt, (p - pos).Magnitude end
    end
    return best
end

-- Grava sozinho onde estao os NPCs e os acampamentos que aparecerem por perto.
function World.learn()
    local _, _, root = World.character()
    if not root then return end
    for _, e in ipairs(ROUTE) do
        local g = World.giver(e.giver)
        if g and not g.saved then Store.remember("givers", e.giver, g.pos) end
        if not Store.position("mobs", e.id) then
            local m = World.mobs(e.mobs, root.Position, 2000)[1]
            if m then Store.remember("mobs", e.id, m.root.Position) end
        end
    end
end

------------------------------------------------------------------------------------------------
-- Tela do jogo: textos e botoes visiveis (a do hub fica de fora)
------------------------------------------------------------------------------------------------
local Screen = { at = -1, texts = {}, buttons = {} }

function Screen.isVisible(g)
    local cur = g
    while cur and not cur:IsA("LayerCollector") do
        if cur:IsA("GuiObject") and not cur.Visible then return false end
        if cur:IsA("CanvasGroup") and cur.GroupTransparency > 0.95 then return false end
        cur = cur.Parent
    end
    return cur ~= nil and cur.Enabled ~= false
end

function Screen.buttonText(b)
    local parts = {}
    if b:IsA("TextButton") and b.Text ~= "" then table.insert(parts, b.Text) end
    for _, d in ipairs(b:GetDescendants()) do -- texto repetido e sombra do proprio texto
        if d:IsA("TextLabel") and d.Visible and d.Text ~= "" and not table.find(parts, d.Text) then table.insert(parts, d.Text) end
    end
    return Logic.trim((string.gsub(table.concat(parts, " "), "<[^>]->", "")))
end

function Screen.scan(fresh)
    if not fresh and os.clock() - Screen.at < 0.3 then return Screen end
    Screen.at, Screen.texts, Screen.buttons = os.clock(), {}, {}
    local pg = LocalPlayer:FindFirstChildOfClass("PlayerGui")
    if not pg then return Screen end
    for _, d in ipairs(pg:GetDescendants()) do
        local isText, isButton = d:IsA("TextLabel") or d:IsA("TextButton"), d:IsA("GuiButton")
        if (isText or isButton) and not (State.gui and d:IsDescendantOf(State.gui)) and Screen.isVisible(d) then
            if isText and d.Text ~= "" and (d.TextTransparency or 0) < 0.95 then table.insert(Screen.texts, d) end
            if isButton then table.insert(Screen.buttons, d) end
        end
    end
    return Screen
end

-- Botao do jogo cujo texto e uma das palavras (na ordem de prioridade); `skip` = botoes ja apertados.
function Screen.findButton(words, skip)
    local list, texts = {}, {}
    for _, b in ipairs(Screen.scan(true).buttons) do
        if not (skip and skip[b]) then
            table.insert(list, b)
            table.insert(texts, Screen.buttonText(b))
        end
    end
    local i = Logic.pickButton(texts, words)
    return i and list[i] or nil
end

-- Jogos escondem telas empurrando para fora do monitor; Visible continua verdadeiro.
function Screen.onScreen(g)
    local size, inset, vp = g.AbsoluteSize, GuiService:GetGuiInset(), workspace.CurrentCamera.ViewportSize
    local c = g.AbsolutePosition + size / 2
    return size.X >= 4 and size.Y >= 4 and c.X >= 0 and c.X <= vp.X and c.Y >= -inset.Y and c.Y <= vp.Y - inset.Y
end

-- Tudo que da para escolher na tela: { gui, text, word, digit, button }. O texto pode estar dentro do botao ou solto em
-- cima de um botao sem texto; o numero do atalho pode estar num texto separado, ao lado.
function Screen.choices()
    local out, empty, digits = {}, {}, {}
    for _, b in ipairs(Screen.buttons) do
        if Screen.onScreen(b) then
            local text = Screen.buttonText(b)
            if string.find(Logic.plain(text), "%a") then
                table.insert(out, { gui = b, text = text, button = true })
            else
                table.insert(empty, b)
            end
        end
    end
    for _, t in ipairs(Screen.texts) do
        local inButton, cur = false, t
        while cur and not inButton do inButton, cur = cur:IsA("GuiButton"), cur.Parent end
        if not inButton and Screen.onScreen(t) then
            local c, size = t.AbsolutePosition + t.AbsoluteSize / 2, t.AbsoluteSize
            if string.match(t.Text, "^%W*%d%W*$") then
                table.insert(digits, { text = string.match(t.Text, "%d"), x = c.X, y = c.Y })
            elseif #t.Text < 60 then
                local under
                for _, b in ipairs(empty) do
                    local p, z = b.AbsolutePosition, b.AbsoluteSize
                    if c.X >= p.X and c.X <= p.X + z.X and c.Y >= p.Y and c.Y <= p.Y + z.Y and z.Y <= size.Y * 4 + 20
                        and (not under or z.X * z.Y < under.AbsoluteSize.X * under.AbsoluteSize.Y) then
                        under = b
                    end
                end
                table.insert(out, { gui = under or t, text = t.Text, button = under ~= nil })
            end
        end
    end
    for _, c in ipairs(out) do
        c.word, c.digit = Logic.choice(c.text)
        if not c.digit then
            local p, best = c.gui.AbsolutePosition + c.gui.AbsoluteSize / 2, 160
            for _, d in ipairs(digits) do
                if math.abs(d.y - p.Y) < 24 and math.abs(d.x - p.X) < best then c.digit, best = d.text, math.abs(d.x - p.X) end
            end
        end
    end
    return out
end

------------------------------------------------------------------------------------------------
-- Entrada: mouse, teclas, botoes e prompts
------------------------------------------------------------------------------------------------
local Input = {}
local SPOTS = { { 0.5, 0.45 }, { 0.5, 0.62 }, { 0.65, 0.5 }, { 0.35, 0.5 }, { 0.78, 0.4 }, { 0.22, 0.4 }, { 0.8, 0.65 }, { 0.2, 0.65 } }

-- x, y contam a barra do topo; AbsolutePosition e GetGuiObjectsAtPosition nao contam.
function Input.hubCovers(x, y)
    local inset = GuiService:GetGuiInset()
    x, y = x - inset.X, y - inset.Y
    for _, f in ipairs(State.hubFrames) do
        if f.Visible and f.Parent then
            local p, s = f.AbsolutePosition, f.AbsoluteSize
            if x >= p.X - 8 and x <= p.X + s.X + 8 and y >= p.Y - 8 and y <= p.Y + s.Y + 8 then return true end
        end
    end
    return false
end

function Input.isFree(x, y)
    if Input.hubCovers(x, y) then return false end
    local inset = GuiService:GetGuiInset()
    x, y = x - inset.X, y - inset.Y
    local pg = LocalPlayer:FindFirstChildOfClass("PlayerGui")
    local ok, objs = pcall(function() return pg:GetGuiObjectsAtPosition(x, y) end)
    if ok and type(objs) == "table" then
        for _, o in ipairs(objs) do if o.Visible and (o:IsA("GuiButton") or o.Active) then return false end end
    end
    return true
end

-- Ponto do clique: em cima do alvo se ele estiver na tela e livre; senao um ponto sem interface.
function Input.clickPoint(targetPos)
    local cam = workspace.CurrentCamera
    if targetPos then
        local p, onScreen = cam:WorldToViewportPoint(targetPos)
        if onScreen and p.Z > 0 and Input.isFree(p.X, p.Y) then return p.X, p.Y end
    end
    for _, s in ipairs(SPOTS) do
        local x, y = cam.ViewportSize.X * s[1], cam.ViewportSize.Y * s[2]
        if Input.isFree(x, y) then return x, y end
    end
    return nil
end

-- Poe o mouse em cima do mob: skills de grimorio saem na direcao dele.
function Input.aim(targetPos)
    local p, onScreen = workspace.CurrentCamera:WorldToViewportPoint(targetPos)
    if onScreen and p.Z > 0 then VirtualInputManager:SendMouseMoveEvent(p.X, p.Y, game) end
end

function Input.click(targetPos)
    local x, y = Input.clickPoint(targetPos)
    if not x then return false end
    VirtualInputManager:SendMouseMoveEvent(x, y, game)
    VirtualInputManager:SendMouseButtonEvent(x, y, 0, true, game, 0)
    task.wait(0.05)
    VirtualInputManager:SendMouseButtonEvent(x, y, 0, false, game, 0)
    return true
end

function Input.key(name)
    local key = Enum.KeyCode[name]
    VirtualInputManager:SendKeyEvent(true, key, false, game)
    task.wait(0.07)
    VirtualInputManager:SendKeyEvent(false, key, false, game)
end

function Input.sprint(on)
    local k = CONFIG.Move.SprintKey
    if on and k ~= "None" and not Input.sprinting then
        Input.sprinting = k
        VirtualInputManager:SendKeyEvent(true, Enum.KeyCode[k], false, game)
    elseif not on and Input.sprinting then
        VirtualInputManager:SendKeyEvent(false, Enum.KeyCode[Input.sprinting], false, game)
        Input.sprinting = nil
    end
end

-- Chama direto as funcoes ligadas ao botao. false se nao houver nenhuma.
function Input.signal(btn)
    if type(getconnections) ~= "function" or not btn:IsA("GuiButton") then return false end
    for _, sig in ipairs({ "Activated", "MouseButton1Click", "MouseButton1Down" }) do
        local fired = false
        local ok, conns = pcall(getconnections, btn[sig])
        if ok and type(conns) == "table" then
            for _, c in ipairs(conns) do
                if c.Function then task.spawn(c.Function); fired = true end
            end
        end
        if fired then return true end
    end
    return false
end

-- Clique de mouse no centro. Se a HUD do hub estiver por cima, ela some durante o clique.
function Input.clickGui(g)
    local c = g.AbsolutePosition + g.AbsoluteSize / 2 + GuiService:GetGuiInset()
    local covered = Input.hubCovers(c.X, c.Y)
    if covered then State.gui.Enabled = false end
    VirtualInputManager:SendMouseMoveEvent(c.X, c.Y, game)
    task.wait(0.05)
    VirtualInputManager:SendMouseButtonEvent(c.X, c.Y, 0, true, game, 0)
    task.wait(0.06)
    VirtualInputManager:SendMouseButtonEvent(c.X, c.Y, 0, false, game, 0)
    if covered then State.gui.Enabled = true end
end

function Input.press(btn)
    if not Input.signal(btn) then Input.clickGui(btn) end
end

-- Escolhe uma opcao do jogo. Nao da para saber de fora qual forma o jogo aceita, entao cada nova tentativa no mesmo botao
-- usa outra: clique, tecla do atalho, funcao do botao. A que funcionar (Input.worked) passa a ser a primeira.
local DIGIT_KEYS = { ["1"] = "One", ["2"] = "Two", ["3"] = "Three", ["4"] = "Four", ["5"] = "Five" }
Input.tries, Input.log = setmetatable({}, { __mode = "k" }), {}
function Input.choose(c)
    local order = { "clique" }
    if DIGIT_KEYS[c.digit or ""] then table.insert(order, "tecla " .. c.digit) end
    if c.gui:IsA("GuiButton") then table.insert(order, "funcao") end
    for i, how in ipairs(order) do
        if Input.best and string.sub(how, 1, #Input.best) == Input.best then table.insert(order, 1, table.remove(order, i)); break end
    end
    local n = Input.tries[c.gui] or 0
    Input.tries[c.gui] = n + 1
    local how = order[n % #order + 1]
    if how == "clique" then
        Input.clickGui(c.gui)
    elseif how == "funcao" then
        Input.signal(c.gui)
    else
        Input.key(DIGIT_KEYS[c.digit])
    end
    c.how = how
    table.insert(Input.log, ("%s em '%s'"):format(how, c.text))
    if #Input.log > 15 then table.remove(Input.log, 1) end
end

function Input.worked(c)
    Input.tries[c.gui] = nil
    Input.best = string.match(c.how, "^%a+")
    Input.log[#Input.log] = Input.log[#Input.log] .. " -> funcionou"
end

function Input.prompt(prompt)
    if type(fireproximityprompt) == "function" then
        fireproximityprompt(prompt)
    else
        prompt:InputHoldBegin()
        task.wait(prompt.HoldDuration + 0.1)
        prompt:InputHoldEnd()
    end
end

------------------------------------------------------------------------------------------------
-- Movimento: andar (Pathfinding) ou voar (velocidade limitada, sem colisao)
------------------------------------------------------------------------------------------------
local Move = { goal = nil, follow = nil, side = Vector3.new(0, 0, 1), collide = {}, pulls = {}, slow = 1 }

local function flatDist(a, b) return Vector3.new(a.X - b.X, 0, a.Z - b.Z).Magnitude end

function Move.stop()
    Move.goal, Move.follow, Move.last = nil, nil, nil
    if Move.tilted then -- estava olhando para baixo: fica em pe antes de cair
        Move.tilted = false
        local _, _, root = World.character()
        if root then root.CFrame = CFrame.lookAt(root.Position, root.Position + Move.side * -1) end
    end
    for part, was in pairs(Move.collide) do if part.Parent then part.CanCollide = was end end
    table.clear(Move.collide)
    Input.sprint(false)
end

connect(RunService.Stepped, function()
    if not (Move.goal or Move.follow) then return end
    local char = World.character()
    if not char then return end
    for _, p in ipairs(char:GetDescendants()) do
        if p:IsA("BasePart") and p.CanCollide then
            Move.collide[p] = true
            p.CanCollide = false
        end
    end
end)

-- O servidor puxou de volta: desacelera e, se continuar, volta para o modo Andar.
function Move.onPull()
    local now = os.clock()
    table.insert(Move.pulls, now)
    while now - Move.pulls[1] > 10 do table.remove(Move.pulls, 1) end
    if #Move.pulls < 3 then return end
    table.clear(Move.pulls)
    if Move.hopping then
        CONFIG.Move.FlyWhenStuck, Move.hopping = false, false
        markDirty()
        Move.stop()
        notify("O jogo puxou o personagem de volta. Desliguei Voar quando travar.")
        return
    end
    Move.slow *= 0.75
    if Move.slow < 0.45 then
        Move.slow = 1
        CONFIG.Move.Mode = "Walk"
        markDirty()
        Move.stop()
        notify("O jogo está puxando o personagem de volta. Troquei Voar por Andar.")
    end
end

connect(RunService.Heartbeat, function(dt)
    local goal, look = Move.goal, nil
    if Move.follow then
        if not Move.follow.Parent then Move.follow = nil; return end
        look = Move.follow.Position
        goal = look + (CONFIG.Move.FlyPosition == "Above" and Vector3.new(0, CONFIG.Move.FlyHeight, 0) or Move.side * 4)
    end
    if not goal then return end
    local _, _, root = World.character()
    if not root then return end
    local pos = root.Position
    if Move.last and (pos - Move.last).Magnitude > 8 then
        Move.onPull()
        if not (Move.goal or Move.follow) then return end
    end
    local delta = goal - pos
    local step = CONFIG.Move.FlySpeed * Move.slow * math.min(dt, 0.1)
    local new = delta.Magnitude <= step and goal or pos + delta.Unit * step
    if look and (look - new).Magnitude > 0.5 then
        -- O golpe sai na frente do personagem: vira o corpo inteiro para o mob, inclusive para baixo.
        local dir = (look - new).Unit
        Move.tilted = math.abs(dir.Y) > 0.3
        root.CFrame = CFrame.lookAt(new, look, math.abs(dir.Y) > 0.98 and Move.side * -1 or Vector3.new(0, 1, 0))
    else
        local face = new + Vector3.new(delta.X, 0, delta.Z)
        if (face - new).Magnitude < 0.05 then
            local flat = Vector3.new(root.CFrame.LookVector.X, 0, root.CFrame.LookVector.Z)
            face = new + (flat.Magnitude > 0.05 and flat or Move.side * -1)
        end
        root.CFrame = CFrame.lookAt(new, face)
    end
    root.AssemblyLinearVelocity = Vector3.zero
    root.AssemblyAngularVelocity = Vector3.zero
    Move.last = new
end)

local function groundAt(x, z, fromY)
    local params = RaycastParams.new()
    params.FilterDescendantsInstances = { LocalPlayer.Character }
    local hit = workspace:Raycast(Vector3.new(x, fromY + 120, z), Vector3.new(0, -1000, 0), params)
    return hit and hit.Position.Y
end

-- toGround: a altura do destino e desconhecida, entao mede o chao quando ja esta em cima dele.
function Move.flyTo(goal, within, alive, toGround)
    local _, _, root = World.character()
    if not root then return false end
    local legs = Logic.flyLegs(root.Position, goal, CONFIG.Move.FlyAltitude)
    if Move.hopping and #legs == 1 then -- por cima do obstaculo, nunca por dentro dele
        local top = math.max(root.Position.Y, goal.Y) + CONFIG.Move.FlyAltitude
        legs = { Vector3.new(root.Position.X, top, root.Position.Z), Vector3.new(goal.X, top, goal.Z), goal }
    end
    for i, leg in ipairs(legs) do
        if toGround and i == #legs and i > 1 then
            leg = Vector3.new(goal.X, (groundAt(goal.X, goal.Z, root.Position.Y) or goal.Y) + 3, goal.Z)
        end
        local reach = i == #legs and within or 3
        local limit = os.clock() + (leg - root.Position).Magnitude / (CONFIG.Move.FlySpeed * Move.slow) * 2 + 6
        Move.goal, Move.follow = leg, nil
        while (root.Position - leg).Magnitude > reach do
            if not alive() or not root.Parent or not (CONFIG.Move.Mode == "Fly" or Move.hopping) or os.clock() > limit then
                Move.stop()
                return false
            end
            task.wait(0.05)
        end
    end
    Move.stop()
    return true
end

-- Segue uma lista de pontos; false se travar.
function Move.followPoints(points, goal, within, alive)
    for _, wp in ipairs(points) do
        local _, hum, root = World.character()
        if not hum then return false end
        if wp.jump then hum.Jump = true end
        hum:MoveTo(wp.pos)
        local lastPos, lastAt = root.Position, os.clock()
        while flatDist(root.Position, wp.pos) > 3.5 do
            if not alive() or not root.Parent then return false end
            if flatDist(root.Position, goal) <= within then return true end
            task.wait(0.1)
            if os.clock() - lastAt > 1.2 then
                if (root.Position - lastPos).Magnitude < 1.5 then return false end
                lastPos, lastAt = root.Position, os.clock()
                hum:MoveTo(wp.pos)
            end
        end
    end
    return true
end

function Move.path(from, to)
    local path = PathfindingService:CreatePath({ AgentRadius = 2, AgentHeight = 5, AgentCanJump = true })
    local ok = pcall(function() path:ComputeAsync(from, to) end)
    if not ok or path.Status ~= Enum.PathStatus.Success then return nil end
    local pts = {}
    for _, w in ipairs(path:GetWaypoints()) do
        table.insert(pts, { pos = w.Position, jump = w.Action == Enum.PathWaypointAction.Jump })
    end
    return pts
end

function Move.walkTo(goal, within, alive)
    local _, hum, root = World.character()
    if not hum then return false end
    local limit = os.clock() + 20 + flatDist(root.Position, goal) / math.max(hum.WalkSpeed, 8) * 2.5
    local fails = 0
    Input.sprint(true)
    while alive() and root.Parent and os.clock() < limit do
        local dist = flatDist(root.Position, goal)
        if dist <= within then
            hum:MoveTo(root.Position)
            Input.sprint(false)
            return true
        end
        local leg = goal
        if dist > 180 then -- longe demais para uma rota so: anda em trechos de 150 studs
            local dir = Vector3.new(goal.X - root.Position.X, 0, goal.Z - root.Position.Z).Unit * 150
            local x, z = root.Position.X + dir.X, root.Position.Z + dir.Z
            leg = Vector3.new(x, groundAt(x, z, root.Position.Y) or root.Position.Y, z)
        end
        if not Move.followPoints(Move.path(root.Position, leg) or { { pos = leg } }, goal, within, alive) then
            fails += 1
            if fails > 6 or not alive() then break end
            hum.Jump = true
            local side = root.CFrame.RightVector * (fails % 2 == 0 and 8 or -8)
            hum:MoveTo(root.Position + side)
            task.wait(0.6)
        end
    end
    Input.sprint(false)
    return false
end

-- Pede ao Roblox para carregar o destino antes de chegar (sem esperar a resposta).
function Move.preload(pos)
    task.spawn(function() pcall(LocalPlayer.RequestStreamAroundAsync, LocalPlayer, pos, 3) end)
end

function Move.to(goal, within, alive, toGround)
    local _, _, root = World.character()
    if root and flatDist(root.Position, goal) > 150 then Move.preload(goal) end
    if CONFIG.Move.Mode == "Fly" then return Move.flyTo(goal, within, alive, toGround) end
    -- acabou de travar andando: por 20 s vai direto por cima, em vez de insistir na mesma parede
    local blocked = CONFIG.Move.FlyWhenStuck and Move.blockedAt and os.clock() - Move.blockedAt < 20
    if not blocked and Move.walkTo(goal, within, alive) then return true end
    if not blocked and alive() then Move.blockedAt = os.clock() end
    return Move.hop(goal, within, alive)
end

-- No modo Andar: passa voando por cima de onde travou e pousa no chao do destino.
function Move.hop(goal, within, alive)
    if not CONFIG.Move.FlyWhenStuck or not alive() then return false end
    Move.hopping = true
    local ok = Move.flyTo(goal, within, alive, true)
    Move.hopping = false
    return ok
end

------------------------------------------------------------------------------------------------
-- Nivel e missao (lidos do jogo)
------------------------------------------------------------------------------------------------
local Quest = {}

function Quest.readLevel()
    for _, t in ipairs(Screen.scan().texts) do
        local n, fromBar = Logic.levelFromText(t.Text)
        if fromBar then
            Quest.barLevel = n
            break
        end
    end
    if Quest.barLevel then return Quest.barLevel, "barra de XP" end -- vale mesmo com a barra escondida por um dialogo
    local holders = { LocalPlayer }
    if LocalPlayer.Character then table.insert(holders, LocalPlayer.Character) end
    for _, holder in ipairs(holders) do
        for k, v in pairs(holder:GetAttributes()) do
            local n = string.lower(k)
            if (n == "level" or n == "lvl") and type(v) == "number" then return v, "atributo " .. k end
        end
    end
    for _, d in ipairs(LocalPlayer:GetDescendants()) do
        if d:IsA("ValueBase") then
            local n = string.lower(d.Name)
            local v = (n == "level" or n == "lvl") and tonumber(d.Value)
            if v then return v, d:GetFullName() end
        end
    end
    local found -- na tela so vale se todos os textos "Lv. N" concordarem (marcadores de missao tambem usam isso)
    for _, t in ipairs(Screen.scan().texts) do
        local n = Logic.levelFromText(t.Text)
        if n and found and found ~= n then return nil end
        found = found or n
    end
    return found, found and "tela" or nil
end

function Quest.level()
    if CONFIG.Quest.Level > 0 then return CONFIG.Quest.Level, "digitado" end
    if not Quest.levelAt or os.clock() - Quest.levelAt > 1.5 then -- a varredura e pesada para rodar a cada volta
        Quest.levelAt = os.clock()
        Quest.levelValue, Quest.levelSource = Quest.readLevel()
    end
    return Quest.levelValue, Quest.levelSource
end

function Quest.extraMobs()
    local list = {}
    for part in string.gmatch(CONFIG.Farm.ExtraMobs, "[^,]+") do
        local n = Logic.trim(part)
        if n ~= "" then table.insert(list, n) end
    end
    return list
end

function Quest.selectedMobs()
    local list = Quest.extraMobs()
    for name, on in pairs(CONFIG.Farm.Mobs) do if on then table.insert(list, name) end end
    return list
end

function Quest.knownNames()
    local names = Quest.extraMobs()
    for _, e in ipairs(ROUTE) do for _, m in ipairs(e.mobs) do table.insert(names, m) end end
    for hum in pairs(World.humanoids) do
        local model = hum.Parent
        if model and model:IsA("Model") and not World.isPlayer(model) and not model:FindFirstChildWhichIsA("ProximityPrompt", true) then
            table.insert(names, model.Name)
        end
    end
    return names
end

local function labelsUnder(parent)
    local parts = {}
    for _, d in ipairs(parent:GetDescendants()) do
        if d:IsA("TextLabel") and d.Text ~= "" and d.Visible then table.insert(parts, d.Text) end
        if #parts > 12 then return nil end
    end
    return table.concat(parts, " ")
end

-- Objetivos de matar que estao na tela: { mob, cur, max }. O nome pode estar no mesmo texto ou ao lado dele.
function Quest.objectives()
    local out, names = {}, nil
    for _, t in ipairs(Screen.scan().texts) do
        local cur, max = Logic.parseCount(t.Text)
        if cur then
            names = names or Quest.knownNames()
            local text, mob = t.Text, Logic.findName(t.Text, names)
            local parent = t.Parent
            for _ = 1, 2 do
                if mob or not parent or parent:IsA("LayerCollector") then break end
                text = labelsUnder(parent) or ""
                mob = Logic.findName(text, names)
                parent = parent.Parent
            end
            if mob and Logic.isKillText(text) then table.insert(out, { mob = mob, cur = cur, max = max }) end
        end
    end
    local t = State.tracked
    local alias = t and t.kind == "kill" and t.cur and Store.place().alias[t.key]
    if alias then table.insert(out, 1, { mob = alias, cur = t.cur, max = t.max }) end
    return out
end

-- Missao rastreada: o texto que comeca por verbo de missao, de preferencia no painel que mostra a recompensa em XP.
function Quest.readTracked()
    local best, bestScore
    for _, t in ipairs(Screen.scan().texts) do
        local kind, subject = Logic.objective(t.Text)
        if kind and t:IsA("TextLabel") and not string.find(t.Text, "<s>", 1, true) then
            local cur, max = Logic.parseCount(t.Text)
            local score, box = kind == "other" and 0 or 1, t.Parent
            if cur and cur >= max then score -= 1.5 end -- etapa pronta: a proxima linha vale mais
            for _ = 1, 4 do
                if not box or box:IsA("LayerCollector") then break end
                local around = labelsUnder(box)
                if not around then break end
                if not cur then cur, max = Logic.parseCount(around) end
                if string.find(" " .. Logic.fold(around) .. " ", "%Wxp%W") then score += 2; break end
                box = box.Parent
            end
            if score > (bestScore or 0) then
                best, bestScore = { kind = kind, subject = subject, text = Logic.trim((string.gsub(t.Text, "<[^>]->", ""))), key = Logic.key(t.Text), cur = cur, max = max, label = t }, score
            end
        end
    end
    return best or Quest.readPanel()
end

-- Objetivo com verbo desconhecido: no painel que mostra "XP 8,209,260", o texto mais baixo com duas palavras ou mais que
-- nao seja o titulo nem a recompensa.
function Quest.readPanel()
    for _, t in ipairs(Screen.scan().texts) do
        if string.find(Logic.fold(t.Text), "^xp [%d%.,]+$") then
            local box = t.Parent
            for _ = 1, 3 do
                if not box or box:IsA("LayerCollector") or not labelsUnder(box) then break end
                local pick
                for _, d in ipairs(box:GetDescendants()) do
                    local f = d:IsA("TextLabel") and Screen.isVisible(d) and Logic.fold(d.Text) or ""
                    if #f >= 8 and string.find(f, "%a+ %a") and not string.find(f, "^capitulo") and not string.find(f, "^chapter")
                        and not string.find(f, "^rastrear") and not string.find(f, "^track") and not string.find(f, "^xp ")
                        and (not pick or d.AbsolutePosition.Y > pick.AbsolutePosition.Y) then
                        pick = d
                    end
                end
                if pick then
                    local cur, max = Logic.parseCount(pick.Text)
                    return { kind = "other", subject = Logic.fold(pick.Text), text = Logic.trim((string.gsub(pick.Text, "<[^>]->", ""))),
                        key = Logic.key(pick.Text), cur = cur, max = max, label = pick }
                end
                box = box.Parent
            end
        end
    end
    return nil
end

function Quest.entryOf(mob)
    for _, e in ipairs(ROUTE) do if Logic.matchesAny(mob, e.mobs) then return e end end
    return nil
end

function Quest.start(entry, mob, cur, max, source)
    State.quest = { entry = entry, mob = mob, cur = cur, max = max, source = source, since = os.clock() }
    State.spiral = {}
end

function Quest.finish()
    local q = State.quest
    if not q or q.done then return end
    q.done, q.doneAt, q.cur = true, os.clock(), q.max or q.cur
    State.missions += 1
end

function Quest.targets()
    if CONFIG.Farm.Mode == "Mobs" then return Quest.selectedMobs() end
    local q = State.quest
    if not q then return {} end
    return q.entry and q.entry.mobs or { q.mob }
end

function Quest.refresh()
    local list, q = Quest.objectives(), State.quest
    local pick
    for _, o in ipairs(list) do
        local stale = o.cur >= o.max and os.clock() - State.repeatAt < 3 -- contador antigo logo depois de repetir
        if not stale then
            local same = q and Logic.matchesAny(o.mob, q.entry and q.entry.mobs or { q.mob })
            if same then pick = o; break end
            if not pick and o.cur < o.max then pick = o end
        end
    end
    if pick then
        local same = q and Logic.matchesAny(pick.mob, q.entry and q.entry.mobs or { q.mob })
        if not same or (q.done and pick.cur < pick.max) then
            Quest.start(Quest.entryOf(pick.mob), pick.mob, pick.cur, pick.max, "tela")
            q = State.quest
        end
        q.source, q.cur, q.max, q.seenAt = "tela", pick.cur, pick.max, os.clock()
        Quest.readable = true
        if pick.cur >= pick.max then Quest.finish() end
    elseif q and q.source == "tela" and not q.done and os.clock() - q.seenAt > 1.5 then
        -- sumiu da tela: no ultimo abate conta como completa; antes disso foi abandonada
        if q.max and q.cur >= q.max - 1 then Quest.finish() else State.quest = nil end
    end
end

function Quest.known(entry) return World.giver(entry.giver) ~= nil end

-- Melhor missao que da para pegar agora (NPC ja visto) e a melhor do nivel (mesmo sem o NPC visto).
function Quest.best(level)
    if not level then return nil, nil end
    local o = { bosses = CONFIG.Quest.Bosses, blocked = State.blocked, now = os.clock() }
    local best = Logic.pickQuest(ROUTE, level, o)
    if not best or Quest.known(best) then return best, best end
    o.known = Quest.known
    return Logic.pickQuest(ROUTE, level, o), best
end

-- Sem acento e em minusculas, como Logic.fold devolve.
local REPEAT_WORDS = { "repeat quest", "repeat", "repetir missao", "repetir" }
local ACCEPT_WORDS = { "accept quest", "accept", "accept job", "take quest", "start quest", "yes", "intervene",
    "aceitar missao", "aceitar", "iniciar missao", "sim", "intervir" }
local NEXT_WORDS = { "next", "continue", "proximo", "proxima", "continuar", "avancar", "seguinte" }

-- O aviso de missao completa fica poucos segundos na tela.
function Quest.tryRepeat()
    if not State.farming or not CONFIG.Quest.AutoRepeat or CONFIG.Farm.Mode == "Mobs" then return end
    local q, since, last = State.quest, os.clock() - State.repeatAt, Quest.repeatBtn
    if not q or since < (last and 1.2 or 3) then return end
    local btn = Quest.pickWord(Screen.choices(), REPEAT_WORDS)
    if last then
        if btn and btn.gui == last.gui and since < 8 then -- o aviso continua la: tenta de outro jeito
            State.repeatAt, Quest.repeatBtn = os.clock(), btn
            Input.choose(btn)
            return
        end
        if not btn and since < 2.5 then Input.worked(last) end
        Quest.repeatBtn = nil
    end
    if not btn or since < 3 then return end
    Quest.finish()
    if CONFIG.Farm.Mode == "Auto" then
        local entry = Quest.best((Quest.level()))
        if entry and q.entry and entry.id ~= q.entry.id then return end -- subiu de nivel: troca de missao
    end
    State.repeatAt, Quest.repeatBtn = os.clock(), btn
    Input.choose(btn)
    Quest.start(q.entry, q.mob, 0, q.max, "contado")
end

function Quest.hasOnScreen(entry)
    for _, o in ipairs(Quest.objectives()) do
        if o.cur < o.max and Logic.matchesAny(o.mob, entry.mobs) then return o end
    end
    return nil
end

-- Primeira opcao cujo texto e uma das palavras, na ordem de prioridade.
function Quest.pickWord(choices, words, skip)
    for _, w in ipairs(words) do
        for _, c in ipairs(choices) do
            if c.word == w and not (skip and skip[c.gui]) and Logic.isSafeButton(c.text) then return c end
        end
    end
    return nil
end

local CLOSE_WORDS = { cancelar = true, cancel = true, recusar = true, decline = true, adeus = true, goodbye = true }

-- O que apertar agora: aceitar, avancar ou, depois de 1,5 s sem reconhecer nada, a primeira opcao que nao feche a conversa.
-- `before` = o que ja estava na tela; so vale se for uma opcao ao lado de um "Cancelar" ou se nada novo aparecer.
function Quest.pickChoice(choices, before, idle)
    local c = Quest.pickWord(choices, ACCEPT_WORDS, before) or idle > 1 and Quest.pickWord(choices, ACCEPT_WORDS)
    if c then return c, true end
    c = Quest.pickWord(choices, NEXT_WORDS, before) or idle > 3 and Quest.pickWord(choices, NEXT_WORDS)
    if c or idle < 1.5 then return c or nil, false end
    local box
    for _, x in ipairs(choices) do if CLOSE_WORDS[x.word] then box = x.gui.Parent end end
    local list, texts = {}, {}
    for _, x in ipairs(choices) do
        if x.button and (not before[x.gui] or box and x.gui.Parent == box) then
            table.insert(list, x)
            table.insert(texts, x.text)
        end
    end
    local i = Logic.pickAnyChoice(texts)
    return i and list[i] or nil, false
end

-- Conversa com um NPC ate done() dar verdadeiro. Depois de cada toque confere se o botao saiu da tela; se ficou, tenta de
-- outra forma. Devolve "done", "accepted" ou "timeout" (`quiet` = segundos sem abrir nada para desistir).
function Quest.dialog(prompt, alive, done, quiet)
    Screen.scan(true)
    local before, open = {}, false
    for _, c in ipairs(Screen.choices()) do
        before[c.gui] = true
        open = open or CLOSE_WORDS[c.word] == true
    end
    local started, idleAt = os.clock(), os.clock()
    local fired, opened, accepted, last, waits = false, false, false, nil, 0
    if not open then -- conversa ja aberta: apertar o NPC de novo poderia fecha-la
        fired = true
        Input.prompt(prompt)
    end
    while alive() and os.clock() - started < 40 do
        task.wait(0.35)
        Screen.scan(true)
        if done() then
            if last then Input.worked(last) end
            return "done"
        end
        local choices, still, closer = Screen.choices(), false, false
        for _, c in ipairs(choices) do
            still = still or last ~= nil and c.gui == last.gui and c.text == last.text
            closer = closer or CLOSE_WORDS[c.word] == true
        end
        if last and not still then
            Input.worked(last)
            accepted = accepted or last.accept
            last, idleAt = nil, os.clock()
        end
        if not last or os.clock() - last.at > 1.2 then
            local idle = os.clock() - idleAt
            local c, accept = Quest.pickChoice(choices, before, last and 9 or idle)
            if c and (Input.tries[c.gui] or 0) < 9 then
                Input.choose(c)
                c.accept, c.at, opened = accept, os.clock(), true
                last, idleAt = c, os.clock()
                State.lastChoice = c.text
            elseif accepted and idle > 4 then
                return "accepted"
            elseif not fired and idle > 2 then
                fired = true
                Input.prompt(prompt)
            elseif idle > 3 and not closer and waits < 3 and not quiet then
                waits += 1
                Input.key("E") -- conversa sem botao: avanca pela tecla de interagir
                idleAt = os.clock() - 1.5
            elseif not opened and os.clock() - started > (quiet or 12) then
                return "timeout" -- nenhuma opcao apareceu: nao abriu conversa
            end
        end
    end
    return accepted and "accepted" or "timeout"
end

function Quest.accept(entry, alive)
    local g = World.giver(entry.giver)
    if not g then return false end
    State.status = "Indo até " .. entry.giver
    if (World.character()) == nil or not Move.to(g.pos, 7, alive) then return false, "não consegui chegar em " .. entry.giver end
    task.wait(0.4)
    g = World.giver(entry.giver, true)
    if not g or not g.prompt then return false, entry.giver .. " não apareceu com botão de interagir" end
    State.status = "Falando com " .. entry.giver
    local got
    local result = Quest.dialog(g.prompt, alive, function()
        got = Quest.hasOnScreen(entry)
        return got ~= nil
    end)
    if result == "done" then
        Quest.start(entry, got.mob, got.cur, got.max, "tela")
        State.quest.seenAt = os.clock()
        return true
    elseif result == "accepted" then
        -- o contador ja foi lido antes e agora nao apareceu: o NPC nao deu a missao
        if Quest.readable or not entry.count then return false, entry.giver .. " não deu a missão" end
        Quest.start(entry, entry.id, 0, entry.count, "contado")
        return true
    end
    return false, "não achei o botão de aceitar de " .. entry.giver
end

------------------------------------------------------------------------------------------------
-- Combate: M1 com troca automatica de metodo quando nao sai dano, e skills
------------------------------------------------------------------------------------------------
local Combat = { nextSkill = {}, slotFor = {} }
Combat.PLANS = {
    { name = "Clique", method = "Click" },
    { name = "Clique + slot 1", method = "Click", slot = "1" },
    { name = "Clique + slot 2", method = "Click", slot = "2" },
    { name = "Arma da mochila", method = "Tool" },
    { name = "Botão Attack", method = "Button" },
}
local SLOT_KEYS = { ["1"] = "One", ["2"] = "Two" }

function Combat.reset()
    Combat.index, Combat.tried, Combat.verified = 1, 0, false
    if UserInputService.TouchEnabled and not UserInputService.MouseEnabled then Combat.index = 5 end
    for i, p in ipairs(Combat.PLANS) do if p.name == CONFIG.Combat.Plan then Combat.index = i end end
end
Combat.reset()

function Combat.plan() return Combat.PLANS[Combat.index] end

function Combat.nextPlan()
    Combat.verified = false
    Combat.tried += 1
    Combat.index = Combat.index % #Combat.PLANS + 1
    if Combat.tried % #Combat.PLANS == 0 then
        if CONFIG.Move.Mode == "Fly" and CONFIG.Move.FlyPosition == "Above" then
            CONFIG.Move.FlyPosition = "Side"
            markDirty()
        else
            State.hint = "Nenhum ataque tirou vida. Mande o relatório (aba Extras) para eu ajustar."
        end
    end
end

function Combat.confirm()
    Combat.tried, State.hint = 0, nil
    if Combat.verified then return end
    Combat.verified = true
    if CONFIG.Combat.Plan ~= Combat.plan().name then
        CONFIG.Combat.Plan = Combat.plan().name
        markDirty()
    end
end

-- Aperta a tecla do slot uma vez por vida (apertar de novo poderia guardar a arma).
function Combat.ensureSlot(char)
    local slot = CONFIG.Combat.Slot
    if slot == "Auto" then slot = Combat.plan().slot end
    if not slot or slot == "None" or Combat.slotFor.char == char and Combat.slotFor.slot == slot then return end
    Combat.slotFor = { char = char, slot = slot }
    Input.key(SLOT_KEYS[slot])
    task.wait(0.4)
end

function Combat.tool(char, hum)
    local held = char:FindFirstChildOfClass("Tool")
    if held then return held end
    local bp = LocalPlayer:FindFirstChildOfClass("Backpack")
    for _, t in ipairs(bp and bp:GetChildren() or {}) do
        local k = Logic.key(t.Name)
        if t:IsA("Tool") and not (string.find(k, "potion") or string.find(k, "juice") or string.find(k, "chest")) then
            hum:EquipTool(t)
            return t
        end
    end
    return nil
end

function Combat.hit(target, char, hum)
    Combat.ensureSlot(char)
    local method = Combat.plan().method
    if method == "Click" then
        Input.click(target.root.Position)
    elseif method == "Tool" then
        local t = Combat.tool(char, hum)
        if t then t:Activate() end
    else
        local b = Screen.findButton({ "attack", "atacar", "m1" })
        if b then Input.press(b) end
    end
end

function Combat.skills(dist, target)
    if not CONFIG.Combat.Skills or dist > CONFIG.Combat.SkillRange then return end
    for _, k in ipairs({ "Z", "X", "C", "V", "E", "B", "G" }) do
        if CONFIG.Combat.SkillKeys[k] and os.clock() >= (Combat.nextSkill[k] or 0) then
            Combat.nextSkill[k] = os.clock() + CONFIG.Combat.SkillInterval
            Input.aim(target.root.Position)
            Input.key(k)
            return
        end
    end
end

function Combat.lowHealth(hum)
    return hum.MaxHealth > 0 and hum.Health / hum.MaxHealth * 100 < CONFIG.Safety.RestBelow
end

function Combat.above() return CONFIG.Move.Mode == "Fly" and CONFIG.Move.FlyPosition == "Above" end

-- Mantem distancia e direcao do alvo. Voando, o motor de voo segue o mob sozinho.
function Combat.hold(target, hum, root)
    if CONFIG.Move.Mode == "Fly" then
        if Move.follow ~= target.root then
            local d = Vector3.new(root.Position.X - target.root.Position.X, 0, root.Position.Z - target.root.Position.Z)
            Move.side = d.Magnitude > 0.1 and d.Unit or Vector3.new(0, 0, 1)
            Move.goal, Move.follow = nil, target.root
        end
        return
    end
    local pos = target.root.Position
    if flatDist(root.Position, pos) > CONFIG.Combat.Range * 0.7 then
        hum:MoveTo(pos)
    else
        hum:MoveTo(root.Position)
        local look = Vector3.new(pos.X, root.Position.Y, pos.Z)
        if (look - root.Position).Magnitude > 0.5 then root.CFrame = CFrame.lookAt(root.Position, look) end
    end
end

-- probe: mob que talvez nem possa apanhar (NPC amigo). Se o ataque ja funcionou antes, desiste dele em vez de trocar o ataque.
function Combat.fight(target, maxTime, alive, probe)
    local started, lastHp = os.clock(), target.hum.Health
    local lastDamage, nextHit, dealt, farSince = os.clock(), 0, false, os.clock()
    local reach = CONFIG.Combat.Range + (Combat.above() and CONFIG.Move.FlyHeight or 1)
    local result = "parado"
    while alive() do
        local char, hum, root = World.character()
        if not char then result = "morto"; break end
        local hp = target.hum.Health
        if hp <= 0 or not target.model.Parent then
            result = (dealt or hp <= 0) and "abate" or "sumiu"
            break
        end
        if Combat.lowHealth(hum) then result = "vida"; break end
        if os.clock() - started > maxTime then result = "tempo"; break end
        Combat.hold(target, hum, root)
        local dist = (target.root.Position - root.Position).Magnitude
        if dist <= reach then
            if farSince then lastDamage, farSince = os.clock(), nil end
            if os.clock() >= nextHit then
                nextHit = os.clock() + CONFIG.Combat.Interval
                Combat.hit(target, char, hum)
            end
            Combat.skills(dist, target)
            if target.hum.Health < lastHp then
                dealt, lastDamage = true, os.clock()
                Combat.confirm()
            elseif probe and Combat.verified and os.clock() - lastDamage > 4 then
                result = "imune"
                break
            elseif not probe and CONFIG.Combat.Plan ~= "" and Combat.above() and CONFIG.Move.FlyHeight > 3 and os.clock() - lastDamage > 2.5 then
                CONFIG.Move.FlyHeight = math.max(3, CONFIG.Move.FlyHeight - 1) -- golpe nao alcanca: desce 1 stud
                markDirty()
                lastDamage = os.clock()
            elseif os.clock() - lastDamage > CONFIG.Combat.NoDamage then
                Combat.nextPlan()
                lastDamage = os.clock()
            end
        else
            farSince = farSince or os.clock()
            Combat.skills(dist, target)
            if os.clock() - farSince > 5 then -- parede ou desnivel no caminho
                Move.stop()
                if not Move.to(target.root.Position, CONFIG.Combat.Range * 0.7, alive) then result = "tempo"; break end
                farSince = os.clock()
            end
        end
        lastHp = target.hum.Health
        task.wait(0.05)
    end
    Move.stop()
    return result
end

------------------------------------------------------------------------------------------------
-- Ciclo do farm
------------------------------------------------------------------------------------------------
local Farm = {}

function Farm.alive() return State.running and State.farming end

function Farm.wait(seconds)
    local t = os.clock() + seconds
    while Farm.alive() and os.clock() < t do task.wait(0.1) end
end

function Farm.set(on)
    if on and not Farm.gameOk() then
        State.hint = "Este não é o Grimoires Era novo (place " .. GAME.PlaceId .. ")."
        return
    end
    if on == State.farming then return end
    State.farming = on
    if on then
        State.farmStart, State.hint, State.deaths = os.clock(), nil, {}
        State.status = "Começando"
    else
        State.farmTime += os.clock() - State.farmStart
        State.status = "Parado"
        Move.stop()
        local _, hum, root = World.character()
        if hum then hum:MoveTo(root.Position) end
    end
end

function Farm.elapsed()
    return State.farmTime + (State.farming and os.clock() - State.farmStart or 0)
end

function Farm.gameOk() return game.GameId == GAME.GameId or game.PlaceId == GAME.PlaceId end

function Farm.onDeath()
    if not State.farming then return end
    local now = os.clock()
    table.insert(State.deaths, now)
    while now - State.deaths[1] > 300 do table.remove(State.deaths, 1) end
    local e = State.quest and State.quest.entry
    if e and e.boss then -- boss forte demais: volta para a missao comum por 15 min
        State.entryDeaths[e.id] = (State.entryDeaths[e.id] or 0) + 1
        if State.entryDeaths[e.id] >= 2 then
            State.blocked[e.id], State.entryDeaths[e.id], State.quest = now + 900, 0, nil
        end
    end
    if CONFIG.Safety.MaxDeaths > 0 and #State.deaths >= CONFIG.Safety.MaxDeaths then
        Farm.set(false)
        State.hint = ("Parei: %d mortes em 5 minutos."):format(#State.deaths)
        notify(State.hint)
    end
end

function Farm.rest(hum, root)
    State.status = "Descansando para recuperar vida"
    for _ = 1, 5 do
        local near = {}
        for _, m in ipairs(World.mobs(Quest.targets(), root.Position, 80)) do table.insert(near, m.root.Position) end
        if #near == 0 then break end
        local started, hp = os.clock(), hum.Health
        local arrived = Move.to(Logic.escape(root.Position, near, 60), 6, function()
            if os.clock() - started < 1 then hp = hum.Health end
            return Farm.alive() and hum.Health > 0 and hum.Health > hp - hum.MaxHealth * 0.05 -- apanhou na fuga: escolhe outro lado
        end)
        if arrived or not Farm.alive() or hum.Health <= 0 then break end
    end
    local limit = os.clock() + 60
    while Farm.alive() and hum.Health > 0 and os.clock() < limit and hum.Health / hum.MaxHealth * 100 < CONFIG.Safety.ResumeAt do
        task.wait(0.3)
    end
end

function Farm.loot(pos)
    if not CONFIG.Farm.LootChests then return end
    for prompt in pairs(World.prompts) do
        local p = World.promptPos(prompt)
        local label = string.lower(prompt.ObjectText .. " " .. prompt.ActionText)
        if p and prompt.Enabled and (p - pos).Magnitude <= CONFIG.Farm.LootRadius
            and (string.find(label, "chest", 1, true) or string.find(label, "loot", 1, true) or string.find(label, "pick up", 1, true)) then
            State.status = "Pegando baú"
            if Move.to(p, 6, Farm.alive) then Input.prompt(prompt) end
            return
        end
    end
end

function Farm.fight(targets, root)
    local mob = World.mobs(targets, root.Position, CONFIG.Farm.SearchRadius)[1]
    if not mob then return end
    local entry = Quest.entryOf(targets[1])
    State.status = "Lutando com " .. targets[1]
    if mob.dist > 25 and not Move.to(mob.root.Position, 12, Farm.alive) then
        State.skipMob[mob.model] = os.clock() + 60 -- inalcancavel agora: tenta outro
        return
    end
    local pos = mob.root.Position
    local result = Combat.fight(mob, entry and entry.boss and 300 or 60, Farm.alive)
    if result == "abate" then
        State.kills += 1
        local q = State.quest
        if q and q.source == "contado" and not q.done then
            q.cur += 1
            if q.max and q.cur >= q.max then Quest.finish() end
        end
        Farm.loot(pos)
    elseif result == "tempo" then
        State.skipMob[mob.model] = os.clock() + 60
    end
end

------------------------------------------------------------------------------------------------
-- Ir ate o marcador da bussola. O jogo so mostra a distancia ("Mission 1452m"), entao o hub anda um pouco em duas
-- direcoes, ve para que lado o numero cai e segue por ali, corrigindo a cada trecho.
------------------------------------------------------------------------------------------------
local Nav = {}

function Nav.distance()
    local l = Nav.label
    if l and l.Parent and Screen.isVisible(l) then
        local d = Logic.markerDistance(l.Text)
        if d then return d end
    end
    Nav.label = nil
    for _, t in ipairs(Screen.scan().texts) do
        local d = Logic.markerDistance(t.Text)
        if d then Nav.label = t; return d end
    end
    for _, t in ipairs(Screen.texts) do -- "Mission" e "1452m" em textos separados
        local around = string.find(t.Text, "%d%s*k?m%s*$") and t.Parent and not t.Parent:IsA("LayerCollector") and labelsUnder(t.Parent)
        local d = around and Logic.markerDistance(around)
        if d then return d end
    end
    return nil
end

-- No modo Voar segura o personagem no lugar enquanto o numero da tela atualiza.
local function settle(root)
    if CONFIG.Move.Mode == "Fly" then Move.goal, Move.follow = root.Position, nil end
    task.wait(0.5)
end

-- Vai ate ficar a `stopAt` studs do marcador. Devolve true, ou false e o motivo.
function Nav.approach(stopAt, alive)
    local dir, ratio, stuck, bestD, left = nil, nil, 0, math.huge, math.huge
    for _ = 1, 60 do
        local _, _, root = World.character()
        if not root or not alive() then return false end
        settle(root) -- parado, para o numero da tela alcancar a posicao
        local d = Nav.distance()
        if not d and left <= 40 then return true end -- o jogo pode esconder o marcador de quem ja chegou
        if not d then return false, "O marcador da missão não está na bússola. Ligue o Rastrear no jogo" end
        if d <= 5 or ratio and d / ratio <= stopAt + 6 then return true end
        if d < bestD * 0.95 then bestD, stuck = d, 0 else stuck += 1 end
        if stuck >= 5 then
            return false, CONFIG.Move.Mode == "Walk" and "Travei no caminho. Em Início > Como se mover, ligue Voar quando travar" or "Não consegui chegar no marcador"
        end
        left = d
        local samples = { { x = root.Position.X, z = root.Position.Z, d = d } }
        local fwd = dir or Vector3.new(root.CFrame.LookVector.X, 0, root.CFrame.LookVector.Z)
        fwd = fwd.Magnitude > 0.1 and fwd.Unit or Vector3.new(0, 0, -1)
        local right, step = Vector3.new(-fwd.Z, 0, fwd.X), math.clamp(d * 0.15, 12, 30)
        for _, way in ipairs({ fwd, right, -right }) do
            if #samples < 3 then
                local from = root.Position
                Move.to(from + way * step, 4, alive)
                if not alive() or not root.Parent then return false end
                if flatDist(root.Position, from) > step * 0.4 then
                    settle(root)
                    d = Nav.distance()
                    if not d and left <= 40 then return true end
                    if not d then return false, "O marcador da missão sumiu da bússola" end
                    left = d
                    table.insert(samples, { x = root.Position.X, z = root.Position.Z, d = d })
                end
            end
        end
        local gx, gz, k = Logic.gradient(samples)
        if not gx then
            dir = right -- encostado em algo ou leitura ruim: tenta por outro lado
        else
            dir, ratio, State.hint = Vector3.new(-gx, 0, -gz).Unit, k, nil
            local range = d / k
            Nav.info = ("%d m na tela = %d studs"):format(d, range)
            if range <= stopAt then return true end
            local leg = math.min(range * (range < 120 and 0.85 or 0.65), 400)
            local goal = root.Position + dir * leg
            Move.to(Vector3.new(goal.X, groundAt(goal.X, goal.Z, root.Position.Y) or root.Position.Y, goal.Z), 6, alive, true)
            left = range - leg
        end
    end
    return false, "Não consegui chegar no marcador"
end

function Nav.go(stopAt, alive)
    local ok, why = Nav.approach(stopAt, alive)
    Move.stop()
    return ok, why
end

local Track = { fails = {}, misses = {}, prompts = {}, useMarker = {} }

function Track.same(obj)
    local t = State.tracked
    return t == nil or t.key == obj.key -- nil: o painel some durante os dialogos
end

function Track.changed(obj)
    State.tracked = Quest.readTracked()
    return not Track.same(obj)
end

function Track.alive(obj)
    return function() return Farm.alive() and Track.same(obj) end
end

function Track.fail(obj, why)
    Track.fails[obj.key] = (Track.fails[obj.key] or 0) + 1
    State.hint = why
    Farm.wait(Track.fails[obj.key] >= 3 and 10 or 2)
end

function Track.talk(obj)
    local alive = Track.alive(obj)
    local g = World.giver(obj.subject, true)
    if g and g.saved and Track.useMarker[obj.key] then g = nil end
    State.status = "Indo até a missão"
    if g then
        if not Move.to(g.pos, 7, alive) then
            if alive() then Track.fail(obj, "Não consegui chegar em " .. obj.subject) end
            return
        end
    else
        local ok, why = Nav.go(12, function()
            local seen = World.giver(obj.subject)
            return alive() and not (seen and seen.prompt)
        end)
        g = World.giver(obj.subject, true)
        if not ok and not (g and g.prompt) then
            if alive() and why then Track.fail(obj, why) end
            return
        end
        if g and not Move.to(g.pos, 7, alive) then return end
    end
    local _, _, root = World.character()
    if not root then return end
    task.wait(0.5)
    g = World.giver(obj.subject, true)
    local tried = Track.prompts[obj.key] or {}
    Track.prompts[obj.key] = tried
    local prompt = g and g.prompt or World.nearestPrompt(root.Position, 45, tried)
    local pos = prompt and World.promptPos(prompt)
    if not pos then
        Track.prompts[obj.key], Track.useMarker[obj.key] = nil, true
        Track.fail(obj, "Cheguei no marcador, mas não apareceu ninguém para conversar")
        return
    end
    if (pos - root.Position).Magnitude > 8 then Move.to(pos, 6, alive) end
    State.status = "Conversando"
    local result = Quest.dialog(prompt, Farm.alive, function() return Track.changed(obj) end)
    if result == "done" then
        Track.fails[obj.key], Track.prompts[obj.key], State.hint = nil, nil, nil
        Store.remember("givers", obj.subject, pos)
    elseif Farm.alive() then
        tried[prompt], Track.useMarker[obj.key] = result ~= "accepted" or nil, true -- na proxima vez tenta outro NPC perto do marcador
        Track.fail(obj, "Conversei, mas a missão não avançou. Mande o relatório com o diálogo aberto")
    end
end

-- Alguem para bater perto do personagem: humanoide vivo, sem prompt, que nao seja jogador. Se o texto cita um mob
-- conhecido, so ele serve; senao qualquer um que ainda nao tenha sido descartado por nao contar para a missao.
function Track.nearestMob(obj, maxDist)
    local _, _, root = World.character()
    if not root then return nil end
    local named = Store.place().alias[obj.key] or Logic.findName(obj.text, Quest.knownNames())
    if not named and obj.kind == "kill" then -- a plaquinha em cima do mob usa o mesmo idioma da missao
        for hum in pairs(World.humanoids) do
            local model = hum.Parent
            if model and model:IsA("Model") and not World.isPlayer(model) and World.isNamed(model, { obj.subject }) then named = obj.subject; break end
        end
    end
    local maxMisses = obj.cur and 1 or 4 -- sem contador na tela, um abate so nao prova que o mob e o errado
    local near
    for hum in pairs(World.humanoids) do
        local model = hum.Parent
        if model and model:IsA("Model") and hum.Health > 0 and not World.isPlayer(model)
            and not (obj.kind == "other" and World.isNamed(model, { obj.subject })) -- quem precisa ser libertado nao e alvo
            and (named and World.isNamed(model, { named }) or not named and (Track.misses[obj.key .. "/" .. Logic.key(model.Name)] or 0) < maxMisses)
            and (State.skipMob[model] or 0) <= os.clock() and not model:FindFirstChildWhichIsA("ProximityPrompt", true) then
            local r = World.rootOf(model)
            local dist = r and (r.Position - root.Position).Magnitude
            if dist and dist < (maxDist or 150) and (not near or dist < near.dist) then
                near = { model = model, hum = hum, root = r, dist = dist, named = named ~= nil }
            end
        end
    end
    return near
end

-- Missao de matar com nome que o hub nao conhece (ex.: traduzido): testa os mobs do local e, quando o contador sobe,
-- grava qual mob corresponde ao texto.
function Track.kill(obj)
    local alive = Track.alive(obj)
    local far = Nav.distance()
    if far and far > 60 then
        State.status = "Indo até a missão"
        local ok, why = Nav.go(45, alive)
        if not ok then
            if alive() and why then Track.fail(obj, why) end
            return
        end
    end
    local near = Track.nearestMob(obj)
    if not near and far and far > 20 then
        Nav.go(20, function() return alive() and Track.nearestMob(obj) == nil end)
        near = Track.nearestMob(obj)
    end
    if not near then
        Track.forget(obj)
        Track.fail(obj, "Não achei os mobs dessa missão por perto")
        return
    end
    Track.hit(obj, near)
end

-- Esquece o que ja foi testado nessa etapa, para tentar tudo de novo.
function Track.forget(obj)
    Track.prompts[obj.key] = nil
    for id in pairs(Track.misses) do if string.sub(id, 1, #obj.key + 1) == obj.key .. "/" then Track.misses[id] = nil end end
end

function Track.hit(obj, near)
    local alive = Track.alive(obj)
    State.status = "Lutando com " .. near.model.Name
    if near.dist > 25 and not Move.to(near.root.Position, 12, alive) then
        State.skipMob[near.model] = os.clock() + 60
        return
    end
    local name = near.model.Name
    local id = obj.key .. "/" .. Logic.key(name)
    local result = Combat.fight(near, near.named and 60 or 30, alive, not near.named)
    if result == "imune" then Track.misses[id] = 4 end
    if result ~= "abate" then
        if result ~= "vida" and result ~= "parado" then State.skipMob[near.model] = os.clock() + 60 end
        return
    end
    State.kills += 1
    for _ = 1, 8 do
        task.wait(0.25)
        Screen.scan(true)
        local changed, now = Track.changed(obj), State.tracked
        if changed or now and (now.cur or 0) > (obj.cur or 0) or not now and obj.cur and obj.cur >= obj.max - 1 then
            if obj.kind == "kill" then
                Store.place().alias[obj.key] = name
                markDirty()
            end
            State.hint = nil
            return
        end
    end
    Track.misses[id] = (Track.misses[id] or 0) + 1
end

-- Encontrar, libertar, coletar etc.: vai ate o marcador, luta com quem estiver em cima e usa o botao de interagir.
function Track.other(obj)
    local alive = Track.alive(obj)
    State.status = "Indo até a missão"
    if Nav.distance() and not Track.nearestMob(obj, 40) then
        local ok, why = Nav.go(10, function() return alive() and Track.nearestMob(obj, 40) == nil end)
        if not ok and not Track.nearestMob(obj, 40) then
            if alive() and why then Track.fail(obj, why) end
            return
        end
    end
    local _, _, root = World.character()
    if not root or not alive() then return end
    local near = Track.nearestMob(obj, 60)
    if near then
        Track.hit(obj, near)
        return
    end
    local tried = Track.prompts[obj.key] or {}
    Track.prompts[obj.key] = tried
    local prompt = World.nearestPrompt(root.Position, 45, tried)
    if prompt then
        tried[prompt] = true
        State.status = "Interagindo"
        if not Move.to(World.promptPos(prompt), 6, alive) then return end
        local result = Quest.dialog(prompt, Farm.alive, function()
            return Track.changed(obj) or State.tracked ~= nil and (State.tracked.cur or 0) > (obj.cur or 0)
        end, 4)
        if result == "done" then Track.fails[obj.key], State.hint = nil, nil end
        return
    end
    Track.forget(obj)
    Track.fail(obj, "Essa etapa talvez precise ser feita na mão: " .. obj.text)
end

function Track.run(obj)
    if Track.key ~= obj.key then Track.key, State.hint = obj.key, nil end
    Track[obj.kind](obj)
end

-- Procura o mob em aneis em volta do acampamento gravado, do NPC ou de onde o farm comecou.
function Farm.search(targets, root)
    local id = targets[1]
    local entry = Quest.entryOf(id)
    local s = State.spiral
    if s.id ~= id then
        local g = entry and World.giver(entry.giver)
        s = { id = id, n = 0, center = Store.position("mobs", id) or World.anchor(id) or (g and g.pos) or root.Position }
        State.spiral = s
    end
    State.status = "Procurando " .. id
    local boss = entry and entry.boss
    local far = CONFIG.Farm.Mode ~= "Mobs" and s.n == 0 and not Store.position("mobs", id) and not World.anchor(id) and Nav.distance()
    if far and far > 60 then -- acampamento desconhecido, mas a bussola sabe onde e
        Nav.go(45, function()
            local _, _, r = World.character()
            return Farm.alive() and r ~= nil and #World.mobs(targets, r.Position, 80) == 0
        end)
        s.center = root.Position
        s.n = 1
        return
    end
    local dx, dz = Logic.ringPoint(s.n, boss and 30 or 60, boss and 30 or CONFIG.Farm.SearchRadius)
    if not dx then
        s.n = 0
        if boss and Store.position("mobs", id) then -- a wiki fala em 30 s para o boss renascer: espera na arena
            State.status = "Esperando " .. id .. " nascer"
            Farm.wait(5)
            return
        end
        State.hint = ("Não achei %s por perto. Vá até o acampamento dele uma vez que eu gravo."):format(id)
        Farm.wait(8)
        return
    end
    s.n += 1
    local x, z = s.center.X + dx, s.center.Z + dz
    Move.to(Vector3.new(x, (groundAt(x, z, s.center.Y) or s.center.Y) + 3, z), 10, function()
        return Farm.alive() and #World.mobs(targets, root.Position, 80) == 0
    end)
end

function Farm.step()
    if CONFIG.Safety.StopAfterMin > 0 and os.clock() - State.farmStart > CONFIG.Safety.StopAfterMin * 60 then
        Farm.set(false)
        State.hint = "Tempo de farm terminou."
        return
    end
    local _, hum, root = World.character()
    if not hum then
        State.status = "Esperando renascer"
        Farm.wait(1)
        return
    end
    local targets, level = Quest.targets(), (Quest.level())
    local entry, best = Quest.best(level)
    local action, why = Logic.decide({
        mode = CONFIG.Farm.Mode, lowHealth = Combat.lowHealth(hum), hasMobs = #targets > 0, quest = State.quest,
        targetVisible = #targets > 0 and #World.mobs(targets, root.Position, CONFIG.Farm.SearchRadius) > 0,
        autoRepeat = CONFIG.Quest.AutoRepeat, now = os.clock(), level = level, entry = entry, best = best, tracked = State.tracked,
    })
    if action == "REST" then
        Farm.rest(hum, root)
    elseif action == "FIGHT" then
        Farm.fight(targets, root)
    elseif action == "SEARCH" then
        Farm.search(targets, root)
    elseif action == "TRACK" then
        Track.run(State.tracked)
    elseif action == "WAIT_REPEAT" then
        State.status = "Missão completa"
        Farm.wait(0.3)
    elseif action == "GET_QUEST" then
        State.hint = best ~= entry and ("Melhor para o seu nível: %s, com %s. Vá até lá uma vez para eu gravar."):format(best.id, best.giver) or nil
        local ok, err = Quest.accept(entry, Farm.alive)
        if not ok and Farm.alive() then
            State.blocked[entry.id] = os.clock() + 120
            State.hint = (err or "Falhou") .. ". Tento de novo em 2 minutos."
        end
    else
        State.status, State.hint = "Esperando você", why
        Farm.wait(1)
    end
end

------------------------------------------------------------------------------------------------
-- Codigos, ESP e relatorio
------------------------------------------------------------------------------------------------
local Codes = { busy = false, status = "" }

function Codes.box()
    local pg = LocalPlayer:FindFirstChildOfClass("PlayerGui")
    for _, d in ipairs(pg:GetDescendants()) do
        if d:IsA("TextBox") and not (State.gui and d:IsDescendantOf(State.gui)) and Screen.isVisible(d)
            and string.find(string.lower(d.PlaceholderText .. " " .. d.Name), "code", 1, true) then return d end
    end
    return nil
end

function Codes.button(box)
    local parent = box.Parent
    for _ = 1, 4 do
        if not parent or parent:IsA("LayerCollector") then return nil end
        for _, d in ipairs(parent:GetDescendants()) do
            if d:IsA("GuiButton") and Logic.pickButton({ Screen.buttonText(d) }, { "go", "redeem", "submit", "resgatar" }) then return d end
        end
        parent = parent.Parent
    end
    return nil
end

function Codes.redeem(list)
    if Codes.busy then return end
    local box = Codes.box()
    local btn = box and Codes.button(box)
    if not btn then
        Codes.status = "Abra o menu do jogo (M) em Info, com o campo de código na tela, e aperte de novo."
        return
    end
    Codes.busy = true
    local sent = 0
    for i, code in ipairs(list) do
        if not State.running or not box.Parent then break end
        if not CONFIG.Codes.Tried[code] then
            Codes.status = ("Enviando %d de %d: %s"):format(i, #list, code)
            box.Text = code
            task.wait(0.3)
            Input.press(btn)
            CONFIG.Codes.Tried[code] = true
            markDirty()
            sent += 1
            task.wait(2)
        end
    end
    Codes.busy = false
    Codes.status = sent > 0 and ("%d código(s) enviado(s). Confira no jogo se foram aceitos."):format(sent) or "Todos já foram enviados antes."
end

local Esp = { marks = {} }

function Esp.mark(model, root, label, color)
    local m = Esp.marks[model]
    if not m then
        local bb = Instance.new("BillboardGui")
        bb.AlwaysOnTop = true
        bb.Size = UDim2.fromOffset(170, 32)
        bb.StudsOffset = Vector3.new(0, 4, 0)
        bb.Adornee = root
        local t = Instance.new("TextLabel")
        t.Size = UDim2.fromScale(1, 1)
        t.BackgroundTransparency = 1
        t.Font = Enum.Font.GothamBold
        t.TextSize = 13
        t.TextStrokeTransparency = 0.4
        t.TextColor3 = color
        t.Parent = bb
        bb.Parent = State.espFolder
        local hl = Instance.new("Highlight")
        hl.Adornee = model
        hl.FillColor, hl.OutlineColor = color, color
        hl.FillTransparency = 0.75
        hl.Parent = State.espFolder
        m = { bb = bb, text = t, hl = hl }
        Esp.marks[model] = m
    end
    m.text.Text, m.seen = label, true
end

function Esp.tick()
    local _, _, root = World.character()
    for _, m in pairs(Esp.marks) do m.seen = false end
    local c, targets, bosses = CONFIG.Esp, Quest.targets(), {}
    for _, e in ipairs(ROUTE) do if e.boss then table.insert(bosses, e.id) end end
    local function show(list, color)
        for _, m in ipairs(World.mobs(list, root.Position, c.Distance)) do
            Esp.mark(m.model, m.root, ("%s\n%d vida · %d st"):format(m.model.Name, m.hum.Health, m.dist), color)
        end
    end
    if root and c.Targets and #targets > 0 then show(targets, Color3.fromRGB(196, 164, 255)) end
    if root and c.Bosses then show(bosses, Color3.fromRGB(255, 110, 110)) end
    if root and c.Givers then
        for _, e in ipairs(ROUTE) do
            local g = World.giver(e.giver)
            local model = g and g.prompt and g.prompt:FindFirstAncestorOfClass("Model")
            local dist = g and (g.pos - root.Position).Magnitude
            if model and model ~= workspace and dist <= c.Distance then
                Esp.mark(model, World.rootOf(model), ("%s\nmissão nv %d · %d st"):format(e.giver, e.level, dist), Color3.fromRGB(245, 196, 81))
            end
        end
    end
    for model, m in pairs(Esp.marks) do
        if not m.seen or not model.Parent then
            m.bb:Destroy()
            m.hl:Destroy()
            Esp.marks[model] = nil
        end
    end
end

-- Tabela em texto, com limite de profundidade e de tamanho.
function Logic.dump(value, depth, limit)
    local out, size, seen = {}, 0, {}
    local function put(s) table.insert(out, s); size += #s end
    local function walk(v, level)
        if type(v) ~= "table" then
            put(type(v) == "string" and ("%q"):format(string.sub(v, 1, 80)) or tostring(v))
            return
        end
        if seen[v] or level > depth then put("{...}"); return end
        seen[v] = true
        put("{")
        for k, item in pairs(v) do
            if size > limit then put(" ..."); break end
            put(" " .. tostring(k) .. "=")
            walk(item, level + 1)
            put(",")
        end
        put("}")
        seen[v] = nil
    end
    walk(value, 1)
    return table.concat(out)
end

-- Modulos do jogo com nome de missao, NPC, mob ou combate; dos que ja estao carregados, tambem o conteudo.
-- E o que falta para o hub usar os dados do proprio jogo em vez de ler a tela.
function Farm.gameData()
    local names, data, loaded = {}, {}, {}
    if type(getloadedmodules) == "function" then
        local ok, list = pcall(getloadedmodules)
        for _, m in ipairs(ok and list or {}) do loaded[m] = true end
    end
    for _, d in ipairs(game:GetService("ReplicatedStorage"):GetDescendants()) do
        if d:IsA("ModuleScript") then
            local n = string.lower(d.Name)
            local quest = string.find(n, "quest", 1, true) or string.find(n, "mission", 1, true) or string.find(n, "objective", 1, true)
            local other = string.find(n, "npc", 1, true) or string.find(n, "mob", 1, true) or string.find(n, "enem", 1, true)
                or string.find(n, "boss", 1, true) or string.find(n, "combat", 1, true) or string.find(n, "marker", 1, true)
                or string.find(n, "waypoint", 1, true) or string.find(n, "network", 1, true)
            if quest or other then table.insert(names, d:GetFullName() .. (loaded[d] and " (carregado)" or "")) end
            if (quest or other) and loaded[d] and #data < 12 then
                local ok, value = pcall(require, d)
                if ok and type(value) == "table" then
                    table.insert(data, d:GetFullName() .. " = " .. Logic.dump(value, 5, quest and 4000 or 1200))
                end
            end
        end
    end
    return names, data
end

-- Tudo que falta medir no jogo, em texto, para ajustar a proxima versao.
function Farm.report()
    local out = {}
    local function add(...) table.insert(out, string.format(...)) end
    local function section(title, items, max)
        add("\n== %s (%d)", title, #items)
        for i = 1, math.min(#items, max) do table.insert(out, items[i]) end
    end
    local lvl, src = Quest.level()
    add("Grimoires Hub v%d | GameId %s | PlaceId %s | PlaceVersion %s", VERSION, tostring(game.GameId), tostring(game.PlaceId), tostring(game.PlaceVersion))
    add("Nivel: %s (%s) | modo %s | movimento %s | status: %s | aviso: %s", tostring(lvl), tostring(src), CONFIG.Farm.Mode,
        CONFIG.Move.Mode, State.status, tostring(State.hint))
    add("Ataque: %s | tirou vida: %s | abates %d | missoes %d", Combat.plan().name, tostring(Combat.verified), State.kills, State.missions)
    local q = State.quest
    add("Missao: %s", q and ("%s %s/%s (%s)"):format(q.mob, tostring(q.cur), tostring(q.max), q.source) or "nenhuma")

    local tr = Quest.readTracked()
    add("Rastreada: %s | bussola: %s m (%s) | ultima opcao de dialogo: %s", tr and ("%s [%s] %s/%s em %s"):format(tr.text, tr.kind,
        tostring(tr.cur), tostring(tr.max), tr.label:GetFullName()) or "nenhuma", tostring(Nav.distance()), tostring(Nav.info), tostring(State.lastChoice))

    add("Escolhas apertadas: %s", #Input.log > 0 and table.concat(Input.log, " | ") or "nenhuma")

    local _, _, root = World.character()
    local from = root and root.Position or Vector3.zero
    local npcs, prompts, seen = {}, {}, {}
    for hum in pairs(World.humanoids) do
        local model = hum.Parent
        if model and model:IsA("Model") and not World.isPlayer(model) then
            local r = World.rootOf(model)
            local parent = model.Parent and model.Parent:GetFullName() or "?"
            local id = parent .. "/" .. Logic.key(model.Name)
            if r and not seen[id] then
                seen[id] = true
                table.insert(npcs, ("%s | em %s | vida %d/%d | %d st | nomes: %s"):format(model.Name, parent, hum.Health, hum.MaxHealth,
                    (r.Position - from).Magnitude, table.concat(World.namesOf(model), " ; ")))
            end
        end
    end
    for p in pairs(World.prompts) do
        local pos = World.promptPos(p)
        if pos and (pos - from).Magnitude < 300 then
            table.insert(prompts, ("%s | objeto '%s' | acao '%s' | segurar %.1fs"):format(p:GetFullName(), p.ObjectText, p.ActionText, p.HoldDuration))
        end
    end
    local texts, buttons, boxes, remotes, tools, levels, beams = {}, {}, {}, {}, {}, {}, {}
    local s = Screen.scan(true)
    for _, t in ipairs(s.texts) do
        if Logic.parseCount(t.Text) or Logic.levelFromText(t.Text) or Logic.objective(t.Text) or Logic.markerDistance(t.Text) then
            table.insert(texts, ("'%s' em %s"):format(t.Text, t:GetFullName()))
        end
    end
    for _, holder in ipairs({ LocalPlayer, LocalPlayer.Character or LocalPlayer }) do
        for k, v in pairs(holder:GetAttributes()) do
            if string.find(string.lower(k), "level", 1, true) or string.find(string.lower(k), "lvl", 1, true) then
                table.insert(levels, ("atributo %s = %s em %s"):format(k, tostring(v), holder.Name))
            end
        end
    end
    for _, d in ipairs(workspace:GetDescendants()) do
        if d:IsA("Beam") and d.Enabled and d.Attachment1 and #beams < 30 then
            table.insert(beams, ("%s | fim a %d st"):format(d:GetFullName(), (d.Attachment1.WorldPosition - from).Magnitude))
        end
    end
    local markers = {}
    for _, d in ipairs(LocalPlayer:GetDescendants()) do
        if d:IsA("BillboardGui") and d.Adornee then
            local words = {}
            for _, t in ipairs(d:GetDescendants()) do if t:IsA("TextLabel") and t.Text ~= "" then table.insert(words, t.Text) end end
            table.insert(markers, ("%s | em %s | '%s'"):format(d:GetFullName(), d.Adornee:GetFullName(), table.concat(words, " ")))
        end
    end
    local choices = {}
    for _, c in ipairs(Screen.choices()) do
        if c.digit or CLOSE_WORDS[c.word] or Quest.pickWord({ c }, ACCEPT_WORDS) then
            table.insert(choices, ("'%s' tecla %s | %s %s"):format(c.text, tostring(c.digit), c.gui.ClassName, c.gui:GetFullName()))
        end
    end
    for _, b in ipairs(s.buttons) do table.insert(buttons, ("'%s' em %s"):format(Screen.buttonText(b), b:GetFullName())) end
    for _, d in ipairs(LocalPlayer:GetDescendants()) do
        if d:IsA("TextBox") then table.insert(boxes, ("'%s' em %s"):format(d.PlaceholderText, d:GetFullName())) end
        if d:IsA("Tool") then table.insert(tools, d.Name) end
        if d:IsA("ValueBase") and (string.find(string.lower(d.Name), "level", 1, true) or string.find(string.lower(d.Name), "lvl", 1, true)) then
            table.insert(levels, ("%s = %s"):format(d:GetFullName(), tostring(d.Value)))
        end
    end
    for _, d in ipairs(game:GetService("ReplicatedStorage"):GetDescendants()) do
        if d:IsA("RemoteEvent") or d:IsA("RemoteFunction") then table.insert(remotes, d.ClassName .. " " .. d:GetFullName()) end
    end
    section("NPCs e mobs", npcs, 80)
    section("Prompts a menos de 300 st", prompts, 60)
    section("Missoes, contadores e niveis na tela", texts, 60)
    section("Valores com nome de nivel", levels, 30)
    section("Linhas (Beam) no mapa", beams, 30)
    section("Marcadores presos a algo", markers, 40)
    section("Escolhas do dialogo", choices, 20)
    section("Botoes na tela", buttons, 80)
    section("Campos de texto", boxes, 20)
    section("Itens na mochila", tools, 40)
    section("Remotes (so nomes)", remotes, 150)
    local names, data = Farm.gameData()
    section("Modulos do jogo", names, 120)
    section("Dados dos modulos", data, 12)
    World.anchorAt = nil
    World.anchor("")
    local anchors = {}
    for name, pos in pairs(World.anchors) do table.insert(anchors, ("%s em %d, %d, %d"):format(name, pos.X, pos.Y, pos.Z)) end
    section("Pontos com nome de NPC ou mob", anchors, 60)
    local text = table.concat(out, "\n")
    if Store.available then pcall(writefile, Store.dir .. "/relatorio.txt", text) end
    local copied = type(setclipboard) == "function" and pcall(setclipboard, text)
    return text, copied
end

------------------------------------------------------------------------------------------------
-- Interface
------------------------------------------------------------------------------------------------
local UI = { updaters = {}, tabs = {}, tabButtons = {}, controls = {} }

function UI.build()
    local C = {
        bg = Color3.fromRGB(17, 15, 27), side = Color3.fromRGB(23, 20, 37), card = Color3.fromRGB(31, 27, 49),
        item = Color3.fromRGB(45, 39, 71), stroke = Color3.fromRGB(62, 54, 96),
        text = Color3.fromRGB(243, 240, 252), dim = Color3.fromRGB(163, 155, 190),
        accent = Color3.fromRGB(139, 92, 246), accent2 = Color3.fromRGB(192, 110, 248),
        gold = Color3.fromRGB(245, 196, 81), gold2 = Color3.fromRGB(255, 226, 150),
        good = Color3.fromRGB(74, 222, 150), danger = Color3.fromRGB(232, 72, 85), danger2 = Color3.fromRGB(246, 120, 100),
    }
    local WHITE = Color3.new(1, 1, 1)
    local BOLD, MEDIUM, REGULAR = Enum.Font.GothamBold, Enum.Font.GothamMedium, Enum.Font.Gotham

    local function guiParent()
        if type(gethui) == "function" then
            local ok, h = pcall(gethui)
            if ok and h then return h end
        end
        local ok, core = pcall(function()
            local cg = game:GetService("CoreGui")
            local probe = Instance.new("Folder")
            probe.Parent = cg
            probe:Destroy()
            return cg
        end)
        return ok and core or LocalPlayer:WaitForChild("PlayerGui")
    end

    local gui = Instance.new("ScreenGui")
    gui.Name = "GrimoiresHub"
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = true
    gui.DisplayOrder = 50
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    gui.Parent = guiParent()
    State.gui = gui
    State.espFolder = Instance.new("Folder")
    State.espFolder.Name = "Esp"
    State.espFolder.Parent = gui
    local uiScale = Instance.new("UIScale")
    uiScale.Parent = gui

    ---------------- pecas ----------------
    local function make(class, parent, props)
        local i = Instance.new(class)
        for k, v in pairs(props) do i[k] = v end
        i.Parent = parent
        return i
    end
    local function round(inst, r) make("UICorner", inst, { CornerRadius = UDim.new(0, r) }) end
    local function outline(inst, color, t)
        return make("UIStroke", inst, { Color = color, Thickness = t or 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border })
    end
    local function gradient(inst, a, b, rot)
        return make("UIGradient", inst, { Color = ColorSequence.new(a, b), Rotation = rot or 0 })
    end
    local function pad(inst, x, y)
        make("UIPadding", inst, { PaddingLeft = UDim.new(0, x), PaddingRight = UDim.new(0, x), PaddingTop = UDim.new(0, y), PaddingBottom = UDim.new(0, y) })
    end
    local function list(inst, gap)
        make("UIListLayout", inst, { Padding = UDim.new(0, gap), SortOrder = Enum.SortOrder.LayoutOrder })
    end
    local function frame(parent, props)
        props.BorderSizePixel = 0
        return make("Frame", parent, props)
    end
    local function label(parent, str, size, color, font, props)
        local l = make("TextLabel", parent, {
            BackgroundTransparency = 1, Text = str, TextSize = size, TextColor3 = color or C.text, Font = font or REGULAR,
            TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
        })
        for k, v in pairs(props or {}) do l[k] = v end
        return l
    end
    local function textButton(parent, str, size, props)
        local b = make("TextButton", parent, {
            Text = str, TextSize = size, Font = BOLD, TextColor3 = C.text, BackgroundColor3 = C.item, AutoButtonColor = false, BorderSizePixel = 0,
        })
        for k, v in pairs(props or {}) do b[k] = v end
        return b
    end
    local function anim(inst, props)
        TweenService:Create(inst, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props):Play()
    end
    -- Atualiza so quando o valor muda (evita recriar tweens a cada volta).
    local function watch(get, apply)
        local last = {}
        table.insert(UI.updaters, function()
            local v = get()
            if v ~= last[1] then last[1] = v; apply(v) end
        end)
    end

    local function isPress(i) return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch end
    local function isMove(i) return i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch end

    -- Arrasta com mouse ou toque sem deixar sair da tela; onTap quando quase nao houve movimento.
    local function draggable(handle, target, onTap)
        local from, origin, moved
        connect(handle.InputBegan, function(i)
            if isPress(i) then from, origin, moved = i.Position, target.AbsolutePosition + GuiService:GetGuiInset(), false end
        end)
        connect(UserInputService.InputChanged, function(i)
            if not from or not isMove(i) then return end
            local d = i.Position - from
            if math.abs(d.X) + math.abs(d.Y) > 8 then moved = true end
            if not moved then return end
            local vp, sz, s = workspace.CurrentCamera.ViewportSize, target.AbsoluteSize, uiScale.Scale
            local x = math.clamp(origin.X + d.X, 0, math.max(0, vp.X - sz.X))
            local y = math.clamp(origin.Y + d.Y, 0, math.max(0, vp.Y - sz.Y))
            target.Position = UDim2.fromOffset(x / s, y / s)
        end)
        connect(UserInputService.InputEnded, function(i)
            if from and isPress(i) then
                from = nil
                if not moved and onTap then onTap() end
            end
        end)
    end

    ---------------- janela ----------------
    local W, H = 520, 356
    local window = frame(gui, { Name = "Window", Size = UDim2.fromOffset(W, H), BackgroundColor3 = C.bg, Active = true })
    round(window, 14)
    outline(window, C.stroke)

    local header = frame(window, { Name = "Header", Size = UDim2.new(1, 0, 0, 50), BackgroundTransparency = 1, Active = true })
    local logo = frame(header, { Size = UDim2.fromOffset(32, 32), Position = UDim2.fromOffset(12, 9), BackgroundColor3 = WHITE })
    round(logo, 9)
    gradient(logo, C.gold2, C.gold, 60)
    label(logo, "G", 19, C.bg, BOLD, { Size = UDim2.fromScale(1, 1), TextXAlignment = Enum.TextXAlignment.Center })
    label(header, "Grimoires Hub", 16, C.text, BOLD, { Position = UDim2.fromOffset(54, 8), Size = UDim2.fromOffset(200, 18) })
    label(header, "Grimoires Era  ·  v" .. VERSION, 11, C.dim, MEDIUM, { Position = UDim2.fromOffset(54, 27), Size = UDim2.fromOffset(200, 14) })

    local pill = frame(header, { Size = UDim2.fromOffset(92, 24), Position = UDim2.new(1, -144, 0, 13), BackgroundColor3 = C.card })
    round(pill, 12)
    local pillDot = frame(pill, { Size = UDim2.fromOffset(8, 8), Position = UDim2.fromOffset(12, 8), BackgroundColor3 = C.dim })
    round(pillDot, 4)
    local pillText = label(pill, "PARADO", 11, C.dim, BOLD, { Position = UDim2.fromOffset(27, 0), Size = UDim2.new(1, -30, 1, 0) })

    local minBtn = textButton(header, "–", 18, { Name = "Minimize", Size = UDim2.fromOffset(32, 28), Position = UDim2.new(1, -44, 0, 11) })
    round(minBtn, 8)
    frame(window, { Size = UDim2.new(1, 0, 0, 1), Position = UDim2.fromOffset(0, 50), BackgroundColor3 = C.stroke })

    local side = frame(window, { Size = UDim2.new(0, 112, 1, -51), Position = UDim2.fromOffset(0, 51), BackgroundTransparency = 1 })
    pad(side, 10, 10)
    list(side, 4)
    local content = frame(window, { Size = UDim2.new(1, -122, 1, -61), Position = UDim2.fromOffset(112, 61), BackgroundTransparency = 1 })

    ---------------- bolinha e barra (hub minimizado) ----------------
    local bubble = textButton(gui, "", 14, { Name = "Bubble", Size = UDim2.fromOffset(58, 58), Position = UDim2.new(0, 18, 0.62, 0), BackgroundColor3 = WHITE, Visible = false }) -- abaixo do painel da missao
    round(bubble, 29)
    gradient(bubble, C.accent2, C.accent, 60)
    local ring = outline(bubble, C.stroke, 3)
    label(bubble, "G", 22, WHITE, BOLD, { Size = UDim2.new(1, 0, 0, 38), Position = UDim2.fromOffset(0, 4), TextXAlignment = Enum.TextXAlignment.Center })
    local bubbleCount = label(bubble, "", 11, C.gold2, BOLD, { Size = UDim2.new(1, 0, 0, 14), Position = UDim2.fromOffset(0, 36), TextXAlignment = Enum.TextXAlignment.Center })

    local bar = frame(gui, { Name = "StatusBar", Size = UDim2.fromOffset(360, 30), Position = UDim2.new(0.5, -180, 0.1, 0), BackgroundColor3 = C.bg, BackgroundTransparency = 0.15, Visible = false })
    round(bar, 15)
    outline(bar, C.stroke)
    local barText = label(bar, "", 12, C.text, MEDIUM, { Size = UDim2.new(1, -28, 1, 0), Position = UDim2.fromOffset(14, 0), TextXAlignment = Enum.TextXAlignment.Center })
    State.hubFrames = { window, bubble, bar }

    local function fit()
        local vp = workspace.CurrentCamera.ViewportSize
        uiScale.Scale = math.clamp(math.min(vp.X / 860, vp.Y / 480), 0.6, 1.15) * CONFIG.UI.Scale
    end
    local function center()
        local vp, s = workspace.CurrentCamera.ViewportSize, uiScale.Scale
        window.Position = UDim2.fromOffset(math.max(0, (vp.X / s - W) / 2), math.max(0, (vp.Y / s - H) / 2))
    end
    fit()
    center()
    connect(workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"), function() fit(); center() end)

    function UI.setMinimized(on)
        CONFIG.UI.Minimized = on
        markDirty()
        window.Visible, bubble.Visible = not on, on
        bar.Visible = on and CONFIG.UI.StatusBar
    end
    connect(minBtn.MouseButton1Click, function() UI.setMinimized(true) end)
    draggable(header, window)
    draggable(bubble, bubble, function() UI.setMinimized(false) end)

    ---------------- abas e controles ----------------
    local function selectTab(name)
        for n, page in pairs(UI.tabs) do
            local on = n == name
            page.Visible = on
            anim(UI.tabButtons[n], { BackgroundTransparency = on and 0 or 1, TextColor3 = on and C.text or C.dim })
            UI.tabButtons[n]:FindFirstChild("Mark").Visible = on
        end
    end
    local order = 0
    local function nextOrder() order += 1; return order end

    local function tab(name)
        local b = textButton(side, "   " .. name, 13, {
            Size = UDim2.new(1, 0, 0, 32), BackgroundColor3 = C.card, BackgroundTransparency = 1, Font = MEDIUM, TextColor3 = C.dim,
            TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = nextOrder(),
        })
        round(b, 8)
        local mark = frame(b, { Name = "Mark", Size = UDim2.fromOffset(3, 16), Position = UDim2.fromOffset(0, 8), BackgroundColor3 = C.gold, Visible = false })
        round(mark, 2)
        local page = make("ScrollingFrame", content, {
            Name = name, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3,
            ScrollBarImageColor3 = C.stroke, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, Visible = false,
        })
        make("UIPadding", page, { PaddingRight = UDim.new(0, 8), PaddingBottom = UDim.new(0, 10) })
        list(page, 8)
        UI.tabs[name], UI.tabButtons[name] = page, b
        connect(b.MouseButton1Click, function() selectTab(name) end)
        return page
    end

    local function card(page, title)
        local f = frame(page, { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = C.card, LayoutOrder = nextOrder() })
        round(f, 10)
        pad(f, 12, 10)
        list(f, 8)
        if title then label(f, title, 13, C.text, BOLD, { Size = UDim2.new(1, 0, 0, 16), LayoutOrder = nextOrder() }) end
        return f
    end
    local function row(c, h) return frame(c, { Size = UDim2.new(1, 0, 0, h), BackgroundTransparency = 1, LayoutOrder = nextOrder() }) end
    local function rowText(r, name, desc, right)
        label(r, name, 13, C.text, MEDIUM, { Size = UDim2.new(1, -right, 0, desc and 16 or 28), TextTruncate = Enum.TextTruncate.AtEnd })
        if desc then label(r, desc, 11, C.dim, REGULAR, { Size = UDim2.new(1, -right, 0, 14), Position = UDim2.fromOffset(0, 17) }) end
    end
    local function note(c, get, color)
        local l = label(c, "", 12, color or C.dim, REGULAR, { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, TextWrapped = true, TextTruncate = Enum.TextTruncate.None, Visible = false, LayoutOrder = nextOrder() })
        watch(get, function(v) l.Text = v or ""; l.Visible = v ~= nil and v ~= "" end)
        return l
    end

    local function toggle(c, name, desc, tbl, key, after)
        local r = row(c, desc and 32 or 28)
        rowText(r, name, desc, 52)
        local sw = textButton(r, "", 12, { Size = UDim2.fromOffset(42, 24), Position = UDim2.new(1, -42, 0.5, -12) })
        round(sw, 12)
        local knob = frame(sw, { Size = UDim2.fromOffset(18, 18), Position = UDim2.fromOffset(3, 3), BackgroundColor3 = WHITE })
        round(knob, 9)
        connect(sw.MouseButton1Click, function()
            tbl[key] = not tbl[key]
            markDirty()
            if after then after(tbl[key]) end
        end)
        watch(function() return tbl[key] == true end, function(on)
            anim(sw, { BackgroundColor3 = on and C.accent or C.item })
            anim(knob, { Position = UDim2.fromOffset(on and 21 or 3, 3) })
        end)
        UI.controls[name] = sw
    end

    local function slider(c, name, tbl, key, min, max, step, suffix, after)
        local r = row(c, 36)
        rowText(r, name, nil, 80)
        local val = label(r, "", 12, C.gold, BOLD, { Size = UDim2.fromOffset(76, 28), Position = UDim2.new(1, -76, 0, 0), TextXAlignment = Enum.TextXAlignment.Right })
        local track = textButton(r, "", 12, { Size = UDim2.new(1, 0, 0, 6), Position = UDim2.new(0, 0, 1, -7) })
        round(track, 3)
        local fill = frame(track, { Size = UDim2.fromScale(0, 1), BackgroundColor3 = C.accent })
        round(fill, 3)
        local knob = frame(track, { Size = UDim2.fromOffset(14, 14), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0, 0.5), BackgroundColor3 = WHITE })
        round(knob, 7)
        local dragging = false
        local function fromX(x)
            local w = track.AbsoluteSize.X
            if w <= 0 then return end
            local rel = math.clamp((x - track.AbsolutePosition.X) / w, 0, 1)
            tbl[key] = math.clamp(min + math.floor(rel * (max - min) / step + 0.5) * step, min, max)
            markDirty()
            if after then after() end
        end
        connect(track.InputBegan, function(i) if isPress(i) then dragging = true; fromX(i.Position.X) end end)
        connect(UserInputService.InputChanged, function(i) if dragging and isMove(i) then fromX(i.Position.X) end end)
        connect(UserInputService.InputEnded, function(i) if isPress(i) then dragging = false end end)
        watch(function() return tbl[key] end, function(v)
            local rel = math.clamp((v - min) / (max - min), 0, 1)
            fill.Size, knob.Position = UDim2.fromScale(rel, 1), UDim2.fromScale(rel, 0.5)
            val.Text = (step < 1 and ("%.2f"):format(v) or tostring(math.floor(v + 0.5))) .. suffix
        end)
        UI.controls[name] = track
    end

    -- Botoes lado a lado; so um fica marcado.
    local function choice(c, name, options, tbl, key, after)
        local f = frame(c, { Size = UDim2.new(1, 0, 0, 32), BackgroundColor3 = C.bg, LayoutOrder = nextOrder() })
        round(f, 9)
        for i, o in ipairs(options) do
            local b = textButton(f, o[2], 12, {
                Size = UDim2.new(1 / #options, -6, 1, -6), Position = UDim2.new((i - 1) / #options, 3, 0, 3), BackgroundColor3 = C.accent, Font = MEDIUM,
            })
            round(b, 7)
            connect(b.MouseButton1Click, function()
                tbl[key] = o[1]
                markDirty()
                if after then after() end
            end)
            watch(function() return tbl[key] == o[1] end, function(on)
                anim(b, { BackgroundTransparency = on and 0 or 1, TextColor3 = on and WHITE or C.dim })
            end)
            UI.controls[name .. "/" .. o[1]] = b
        end
    end

    -- Etiquetas que ligam e desligam, em linhas de `per`.
    local function chips(c, names, tbl, per, size)
        for start = 1, #names, per do
            local r = row(c, 26)
            for i = 0, per - 1 do
                local n = names[start + i]
                if n then
                    local b = textButton(r, n, size or 11, { Size = UDim2.new(1 / per, -4, 1, 0), Position = UDim2.new(i / per, 2, 0, 0), Font = MEDIUM, TextTruncate = Enum.TextTruncate.AtEnd })
                    round(b, 7)
                    connect(b.MouseButton1Click, function()
                        tbl[n] = not tbl[n] or nil
                        markDirty()
                    end)
                    watch(function() return tbl[n] == true end, function(on)
                        anim(b, { BackgroundColor3 = on and C.accent or C.item, TextColor3 = on and WHITE or C.dim })
                    end)
                    UI.controls["chip/" .. n] = b
                end
            end
        end
    end

    local function input(c, name, desc, placeholder, get, set)
        local r = row(c, 32)
        rowText(r, name, desc, 150)
        local box = make("TextBox", r, {
            Size = UDim2.fromOffset(140, 28), Position = UDim2.new(1, -140, 0.5, -14), BackgroundColor3 = C.bg, BorderSizePixel = 0, Font = MEDIUM,
            TextSize = 12, TextColor3 = C.text, PlaceholderText = placeholder, PlaceholderColor3 = C.dim, ClearTextOnFocus = false, Text = get(),
            TextTruncate = Enum.TextTruncate.AtEnd,
        })
        round(box, 7)
        outline(box, C.stroke)
        connect(box.FocusLost, function()
            set(box.Text)
            box.Text = get()
            markDirty()
        end)
        UI.controls[name] = box
        return box
    end

    local function action(c, str, fn, style)
        local b = textButton(c, str, 13, { Size = UDim2.new(1, 0, 0, 34), LayoutOrder = nextOrder(), BackgroundColor3 = style == "danger" and C.danger or C.item })
        round(b, 9)
        connect(b.MouseButton1Click, function() fn(b) end)
        UI.controls[str] = b
        return b
    end

    ---------------- Inicio ----------------
    local home = tab("Início")
    local live = card(home)
    local r1 = row(live, 18)
    local statusText = label(r1, "", 14, C.text, BOLD, { Size = UDim2.new(1, -70, 1, 0) })
    local timeText = label(r1, "", 12, C.dim, MEDIUM, { Size = UDim2.fromOffset(66, 18), Position = UDim2.new(1, -66, 0, 0), TextXAlignment = Enum.TextXAlignment.Right })
    local r2 = row(live, 28)
    local missionText = label(r2, "", 12, C.dim, MEDIUM, { Size = UDim2.new(1, -60, 0, 16) })
    local missionCount = label(r2, "", 12, C.gold, BOLD, { Size = UDim2.fromOffset(56, 16), Position = UDim2.new(1, -56, 0, 0), TextXAlignment = Enum.TextXAlignment.Right })
    local track = frame(r2, { Size = UDim2.new(1, 0, 0, 7), Position = UDim2.fromOffset(0, 21), BackgroundColor3 = C.bg })
    round(track, 4)
    local progress = frame(track, { Size = UDim2.fromScale(0, 1), BackgroundColor3 = WHITE })
    round(progress, 4)
    gradient(progress, C.gold, C.gold2)
    note(live, function() return State.hint end, C.gold)

    local tiles = row(home, 50)
    local function tile(i, name, get)
        local t = frame(tiles, { Size = UDim2.new(0.25, -6, 1, 0), Position = UDim2.new((i - 1) * 0.25, (i - 1) * 2, 0, 0), BackgroundColor3 = C.card })
        round(t, 10)
        local v = label(t, "", 17, C.text, BOLD, { Size = UDim2.new(1, 0, 0, 20), Position = UDim2.fromOffset(0, 8), TextXAlignment = Enum.TextXAlignment.Center })
        label(t, name, 11, C.dim, MEDIUM, { Size = UDim2.new(1, 0, 0, 12), Position = UDim2.fromOffset(0, 30), TextXAlignment = Enum.TextXAlignment.Center })
        watch(get, function(x) v.Text = x end)
    end
    tile(1, "Nível", function() return tostring(Quest.level() or "?") end)
    tile(2, "Abates", function() return tostring(State.kills) end)
    tile(3, "Missões", function() return tostring(State.missions) end)
    tile(4, "Vida", function()
        local _, hum = World.character()
        return hum and hum.MaxHealth > 0 and ("%d%%"):format(hum.Health / hum.MaxHealth * 100) or "-"
    end)

    -- UIGradient tambem pinta o texto do proprio objeto: por isso o texto fica num TextLabel filho
    local startBtn = textButton(home, "", 15, { Name = "Start", Size = UDim2.new(1, 0, 0, 42), BackgroundColor3 = WHITE, LayoutOrder = nextOrder() })
    local startText = label(startBtn, "", 15, WHITE, BOLD, { Size = UDim2.fromScale(1, 1), TextXAlignment = Enum.TextXAlignment.Center })
    round(startBtn, 11)
    local startFill = gradient(startBtn, C.accent, C.accent2)
    connect(startBtn.MouseButton1Click, function() Farm.set(not State.farming) end)
    UI.controls.Start = startBtn

    local what = card(home, "O que fazer")
    choice(what, "Modo", { { "Auto", "Por nível" }, { "Current", "Missão atual" }, { "Mobs", "Só mobs" } }, CONFIG.Farm, "Mode", function() State.quest = nil end)
    note(what, function()
        return ({ Auto = "Pega a melhor missão para o seu nível, mata os mobs e repete.",
            Current = "Segue a missão rastreada no jogo: vai até o NPC, conversa e mata o que ela pedir.",
            Mobs = "Sem missão: mata os mobs marcados na aba Missões." })[CONFIG.Farm.Mode]
    end)
    local how = card(home, "Como se mover")
    choice(how, "Movimento", { { "Walk", "Andar" }, { "Fly", "Voar" } }, CONFIG.Move, "Mode", Move.stop)
    note(how, function()
        return CONFIG.Move.Mode == "Walk" and "Anda pelo chão como um jogador. Mais lento e menos arriscado."
            or "Atravessa paredes e chega rápido, mas é o que mais chama a atenção do anticheat."
    end)
    toggle(how, "Voar quando travar", "Andando: passa por cima do obstáculo e volta a andar", CONFIG.Move, "FlyWhenStuck")

    ---------------- Missoes ----------------
    local missions = tab("Missões")
    local prefs = card(missions, "Preferências")
    input(prefs, "Meu nível", "Vazio: o hub lê do jogo", "automático", function()
        return CONFIG.Quest.Level > 0 and tostring(CONFIG.Quest.Level) or ""
    end, function(t)
        local n = tonumber(t)
        CONFIG.Quest.Level = n and math.clamp(math.floor(n), 0, 100000) or 0
    end)
    toggle(prefs, "Repetir missão", "Aperta Repeat Quest quando a missão termina", CONFIG.Quest, "AutoRepeat")
    toggle(prefs, "Missões de boss", "Duas mortes num boss: volta às comuns por 15 min", CONFIG.Quest, "Bosses")
    slider(prefs, "Distância de busca", CONFIG.Farm, "SearchRadius", 100, 800, 50, " st")

    local pickMobs = card(missions, "Mobs do modo Só mobs")
    local mobNames = {}
    for _, e in ipairs(ROUTE) do table.insert(mobNames, e.id) end
    chips(pickMobs, mobNames, CONFIG.Farm.Mobs, 3)
    input(pickMobs, "Outros mobs", "Separe por vírgula", "nome do mob", function() return CONFIG.Farm.ExtraMobs end, function(t) CONFIG.Farm.ExtraMobs = string.sub(t, 1, 200) end)

    local routeCard = card(missions, "Rota por nível")
    note(routeCard, function() return "Ponto verde: NPC já gravado. Cinza: passe perto dele uma vez." end)
    for _, e in ipairs(ROUTE) do
        local r = row(routeCard, 30)
        local dot = frame(r, { Size = UDim2.fromOffset(8, 8), Position = UDim2.fromOffset(2, 11), BackgroundColor3 = C.item })
        round(dot, 4)
        label(r, tostring(e.level), 12, C.gold, BOLD, { Size = UDim2.new(0, 30, 1, 0), Position = UDim2.fromOffset(18, 0) })
        local name = label(r, e.id .. (e.count and (" ×%d"):format(e.count) or "") .. (e.boss and "  (boss)" or ""), 12, C.text, MEDIUM, { Size = UDim2.new(0.55, -50, 1, 0), Position = UDim2.fromOffset(50, 0) })
        label(r, e.manual and "manual: " .. e.manual or e.giver, 11, C.dim, REGULAR, { Size = UDim2.new(0.45, 0, 1, 0), Position = UDim2.fromScale(0.55, 0), TextXAlignment = Enum.TextXAlignment.Right })
        watch(function() return World.giver(e.giver) ~= nil end, function(on) dot.BackgroundColor3 = on and C.good or C.item end)
        watch(function() return State.quest ~= nil and State.quest.entry == e end, function(on) name.TextColor3 = on and C.gold or C.text end)
    end

    ---------------- Combate ----------------
    local combat = tab("Combate")
    local atk = card(combat, "Ataque")
    slider(atk, "Tempo entre golpes", CONFIG.Combat, "Interval", 0.1, 1, 0.05, " s")
    slider(atk, "Alcance do golpe", CONFIG.Combat, "Range", 4, 20, 1, " st")
    label(atk, "Slot da arma ou magia", 13, C.text, MEDIUM, { Size = UDim2.new(1, 0, 0, 16), LayoutOrder = nextOrder() })
    choice(atk, "Slot", { { "Auto", "Auto" }, { "None", "Nenhum" }, { "1", "Tecla 1" }, { "2", "Tecla 2" } }, CONFIG.Combat, "Slot", function() Combat.slotFor = {} end)
    note(atk, function()
        return ("Método: %s%s"):format(Combat.plan().name, Combat.verified and " (tirou vida)" or " (ainda testando)")
    end)
    local sk = card(combat, "Skills")
    toggle(sk, "Usar skills", "Aperta as teclas marcadas durante a luta", CONFIG.Combat, "Skills")
    chips(sk, { "Z", "X", "C", "V", "E", "B", "G" }, CONFIG.Combat.SkillKeys, 7, 13)
    slider(sk, "Repetir cada skill a cada", CONFIG.Combat, "SkillInterval", 1, 30, 1, " s")
    slider(sk, "Alcance das skills", CONFIG.Combat, "SkillRange", 5, 100, 5, " st")
    local fly = card(combat, "Voo")
    choice(fly, "Posição", { { "Side", "Do lado do mob" }, { "Above", "Em cima do mob" } }, CONFIG.Move, "FlyPosition")
    slider(fly, "Velocidade do voo", CONFIG.Move, "FlySpeed", 20, 120, 5, " st/s")
    slider(fly, "Altura em cima do mob", CONFIG.Move, "FlyHeight", 3, 12, 1, " st")
    local safe = card(combat, "Segurança")
    slider(safe, "Descansar com vida abaixo de", CONFIG.Safety, "RestBelow", 0, 80, 5, "%")
    slider(safe, "Voltar com vida em", CONFIG.Safety, "ResumeAt", 30, 100, 5, "%")
    slider(safe, "Parar após mortes em 5 min", CONFIG.Safety, "MaxDeaths", 0, 10, 1, "")

    ---------------- Visual ----------------
    local visual = tab("Visual")
    local espCard = card(visual, "Marcadores (ESP)")
    toggle(espCard, "Mobs da missão", "Nome, vida e distância", CONFIG.Esp, "Targets")
    toggle(espCard, "Bosses", "Os bosses da rota que estiverem carregados", CONFIG.Esp, "Bosses")
    toggle(espCard, "NPCs de missão", "Quem dá cada missão e o nível dela", CONFIG.Esp, "Givers")
    slider(espCard, "Distância", CONFIG.Esp, "Distance", 100, 2000, 100, " st")

    ---------------- Extras ----------------
    local extras = tab("Extras")
    local codes = card(extras, "Códigos")
    note(codes, function() return "No jogo, abra o menu (M) em Info e deixe o campo de código na tela." end)
    action(codes, "Resgatar códigos ativos", function() task.spawn(Codes.redeem, CODES) end)
    input(codes, "Outro código", "Digite e aperte Enter", "código", function() return "" end, function(t)
        t = Logic.trim(t)
        if t ~= "" then task.spawn(Codes.redeem, { t }) end
    end)
    note(codes, function() return Codes.status end, C.gold)
    local rep = card(extras, "Relatório para ajustes")
    note(rep, function() return "Lista os nomes que o jogo usa (mobs, NPCs, botões). Rode perto de um NPC de missão, com o diálogo aberto." end)
    action(rep, "Copiar relatório", function(b)
        local _, copied = Farm.report()
        b.Text = copied and "Copiado! Cole no chat" or (Store.available and "Salvo em GrimoiresHub/relatorio.txt" or "Seu executor não copia nem salva")
        task.delay(4, function() b.Text = "Copiar relatório" end)
    end)
    local other = card(extras, "Outros")
    toggle(other, "Abrir baús perto do abate", "Baús com botão de interagir", CONFIG.Farm, "LootChests")
    toggle(other, "Anti-AFK", "Evita cair por inatividade", CONFIG.Safety, "AntiAfk")

    ---------------- Ajustes ----------------
    local settings = tab("Ajustes")
    local look = card(settings, "Janela")
    slider(look, "Tamanho", CONFIG.UI, "Scale", 0.7, 1.3, 0.05, "x", fit)
    toggle(look, "Barra de status", "Aparece no topo com o hub minimizado", CONFIG.UI, "StatusBar")
    note(look, function() return "F6 liga e desliga o farm. Ctrl direito minimiza. End encerra." end)
    local lim = card(settings, "Limites")
    slider(lim, "Parar o farm após", CONFIG.Safety, "StopAfterMin", 0, 480, 15, " min")
    note(lim, function() return CONFIG.Safety.StopAfterMin == 0 and "0 = sem limite de tempo." or nil end)
    label(lim, "Tecla de correr", 13, C.text, MEDIUM, { Size = UDim2.new(1, 0, 0, 16), LayoutOrder = nextOrder() })
    choice(lim, "Correr", { { "None", "Nenhuma" }, { "LeftShift", "Shift" }, { "LeftControl", "Ctrl" } }, CONFIG.Move, "SprintKey")
    local bye = card(settings, "Encerrar")
    local confirmAt = 0
    action(bye, "Encerrar hub", function(b)
        if os.clock() - confirmAt < 3 then
            State.unload()
            return
        end
        confirmAt = os.clock()
        b.Text = "Toque de novo para confirmar"
        task.delay(3, function() b.Text = "Encerrar hub" end)
    end, "danger")

    ---------------- textos ao vivo ----------------
    watch(function() return State.farming end, function(on)
        startText.Text = on and "PARAR FARM" or "INICIAR FARM"
        startFill.Color = on and ColorSequence.new(C.danger, C.danger2) or ColorSequence.new(C.accent, C.accent2)
        pillText.Text, pillText.TextColor3 = on and "LIGADO" or "PARADO", on and C.good or C.dim
        pillDot.BackgroundColor3 = on and C.good or C.dim
        ring.Color = on and C.good or C.stroke
    end)
    watch(function() return State.status end, function(v) statusText.Text = v end)
    watch(function() return Logic.formatTime(Farm.elapsed()) end, function(v) timeText.Text = v end)
    local function missionLine()
        local q = State.quest
        local t = State.tracked
        if not q or (t and t.kind ~= "kill" and CONFIG.Farm.Mode == "Current") then
            local d = t and Nav.distance()
            return t and t.text or "Nenhuma missão ativa", d and ("%d m"):format(d) or "", 0
        end
        local rel = q.max and math.clamp(q.cur / q.max, 0, 1) or 0
        return q.mob .. (q.entry and "  ·  " .. q.entry.giver or ""), ("%d/%s"):format(q.cur, tostring(q.max or "?")), rel
    end
    table.insert(UI.updaters, function()
        local name, count, rel = missionLine()
        missionText.Text, missionCount.Text = name, count
        progress.Size = UDim2.fromScale(rel, 1)
        bubbleCount.Text = count
        bar.Visible = CONFIG.UI.Minimized and CONFIG.UI.StatusBar
        barText.Text = count ~= "" and ("%s   |   %s"):format(State.status, count) or State.status
    end)

    selectTab("Início")
    UI.setMinimized(CONFIG.UI.Minimized)
    UI.selectTab, UI.window, UI.bubble, UI.bar, UI.minimize = selectTab, window, bubble, bar, minBtn
end

function UI.refresh()
    for _, fn in ipairs(UI.updaters) do fn() end
end

------------------------------------------------------------------------------------------------
-- Inicio e encerramento
------------------------------------------------------------------------------------------------
function State.unload()
    if not State.running then return end
    Farm.set(false)
    Move.stop()
    Store.dirty = true
    Store.save()
    State.running = false
    for _, c in ipairs(State.connections) do c:Disconnect() end
    if State.gui then State.gui:Destroy() end
    env.__GrimoiresHub = nil
end

UI.build()

local function every(seconds, name, fn)
    task.spawn(function()
        while State.running do
            local ok, err = pcall(fn)
            if not ok then warn(("[Grimoires Hub] %s: %s"):format(name, tostring(err))) end
            task.wait(seconds)
        end
    end)
end

every(0.25, "interface", UI.refresh)
every(0.4, "missao", function()
    State.tracked = Quest.readTracked()
    Quest.refresh()
    Quest.tryRepeat()
end)
every(2, "mapa", World.learn)
every(0.5, "esp", Esp.tick)
every(5, "config", Store.save)
every(0.1, "farm", function()
    if not State.farming then return end
    local ok, err = pcall(Farm.step)
    if not ok then
        Move.stop()
        State.hint = "Erro no farm: " .. tostring(err)
        warn("[Grimoires Hub] farm: " .. tostring(err))
        task.wait(1)
    end
end)

connect(LocalPlayer.Idled, function()
    if not CONFIG.Safety.AntiAfk then return end
    VirtualUser:CaptureController()
    VirtualUser:ClickButton2(Vector2.new())
end)

local function watchDeath(char)
    local hum = char:WaitForChild("Humanoid", 10)
    if hum then connect(hum.Died, Farm.onDeath) end
end
if LocalPlayer.Character then task.spawn(watchDeath, LocalPlayer.Character) end
connect(LocalPlayer.CharacterAdded, watchDeath)

connect(UserInputService.InputBegan, function(i, processed)
    if processed then return end
    if i.KeyCode == Enum.KeyCode.F6 then Farm.set(not State.farming)
    elseif i.KeyCode == Enum.KeyCode.RightControl then UI.setMinimized(not CONFIG.UI.Minimized)
    elseif i.KeyCode == Enum.KeyCode.End then State.unload() end
end)

env.__GrimoiresHub = {
    Version = VERSION, Unload = State.unload, Config = CONFIG, State = State, Report = Farm.report,
    _test = { Logic = Logic, World = World, Screen = Screen, Quest = Quest, Combat = Combat, Move = Move, Farm = Farm, Codes = Codes, UI = UI, Store = Store, Input = Input, Nav = Nav, Track = Track, ROUTE = ROUTE },
}

if not Farm.gameOk() then State.hint = "Este não é o Grimoires Era novo (place " .. GAME.PlaceId .. "). O farm fica travado aqui." end
notify("Grimoires Hub v" .. VERSION .. " carregado. Aperte INICIAR FARM ou F6.")

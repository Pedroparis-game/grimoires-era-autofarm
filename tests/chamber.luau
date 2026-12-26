---------------- testes da camara AFK: sinais de presenca, troca de place, volta e farm religado ----------------
-- Medido pelo Pedro: a camara e outro lugar e o hub fecha na ida. Inventados para exercitar o hub: o PlaceId e o nome da camara, a tela
-- de aviso, o menu inicial com PLAY e os tempos. Cada troca de place fecha o hub e abre de novo so com o que sobra de verdade: os
-- arquivos e o codigo que ficou na fila do executor.
local passed, failed = 0, 0
local function check(name, ok, detail)
    if ok then passed += 1 else
        failed += 1
        print(("FALHOU: %s%s"):format(name, detail ~= nil and "  -> " .. tostring(detail) or ""))
    end
end
print = realPrint
local HOME, CHAMBER = 120299741604934, 555000111
local FILE = "GrimoiresHub/afk.json"
local Teleports, State = service("TeleportService"), Enum.TeleportState
SIM.placeNames = { [CHAMBER] = "AFK Place", [HOME] = "Grimoires Era", [777] = "Grimoires Era - Volcano", [888] = "Lobby" }

local queue, fetches = {}, 0
queue_on_teleport = function(src) table.insert(queue, src) end -- global, como o executor entrega
INST[game].extra.HttpGet = function(_, url) fetches += 1; SIM.lastUrl = url; return "HUB" end
INST[game].extra.IsLoaded = function() return true end
game.JobId = "job-0"

local person = { away = true }
service("RunService").Heartbeat:Connect(function()
    if person.away then return end
    if person.typing then UIS.InputBegan:Fire({ UserInputType = Enum.UserInputType.Keyboard, KeyCode = Enum.KeyCode.T }, true) end
    UIS.InputChanged:Fire({ UserInputType = Enum.UserInputType.MouseMovement })
end)
local keys = {}
SIM.onKey = function(down, name)
    if down then keys[name] = (keys[name] or 0) + 1 end
    if down and (name == "One" or name == "Two") then W.wield(W.slot ~= name and name or nil) end
    UIS.InputBegan:Fire({ UserInputType = Enum.UserInputType.Keyboard, KeyCode = Enum.KeyCode[name] }, false) -- o jogo ve a tecla do hub como outra qualquer
end

local H, T, C, S, A
local function open()
    SCRIPT()
    H = genv.__GrimoiresHub
    T, C, S = H._test, H.Config, H.State
    A = T.Afk
end
local function until_(limit, fn)
    local t = SIM.time
    while SIM.time - t < limit do
        runSim(0.25)
        if fn() then return true, SIM.time - t end
    end
    return false, limit
end
local npcFolder = workspace:FindFirstChild("Npcs")
if not npcFolder then
    npcFolder = Instance.new("Folder")
    npcFolder.Name = "Npcs"
end
for m in pairs(W.mobs) do m.Parent = npcFolder end
local jobs = 0
-- O Roblox troca de place: o hub velho some sem avisar nada, e so o que estava na fila roda do outro lado.
local function travel(place, o)
    o = o or {}
    local old = genv.__GrimoiresHub
    if old then
        old.State.running = false
        for _, c in ipairs(old.State.connections) do c:Disconnect() end
        if old.State.gui then old.State.gui:Destroy() end
    end
    runSim(1)
    if not o.sameEnv then genv.__GrimoiresHub = nil elseif old then old.Unload = function() SIM.unloadedDead = true end end
    jobs += 1
    game.PlaceId, game.JobId, game.GameId = place, "job-" .. jobs, o.game or 10770749098
    npcFolder.Parent = (place == HOME or o.mobs) and workspace or nil
    SIM.time += o.gap or 5
    H = nil
    local ran = queue
    queue = {}
    if o.auto then open() end
    for _, src in ipairs(ran) do
        local fn = loadstring(src)
        setfenv(fn, { game = game, task = task, pcall = pcall, getgenv = getgenv, loadstring = function(s) return s == "HUB" and open or nil end })
        task.spawn(fn)
    end
    runSim(0.5)
end
-- O jogo leva o jogador, com os avisos que o Roblox da ao cliente.
local function taken(place)
    for _, st in ipairs({ "RequestedFromServer", "Started", "InProgress" }) do
        LocalPlayer.OnTeleport:Fire(State[st], place, "")
        runSim(0.1)
    end
end
local function saved() return SIM.files[FILE] and HttpService:JSONDecode(SIM.files[FILE]) or {} end
local function fresh() -- tudo do zero, no jogo, com o farm desligado
    if S and S.running then S.unload() end
    queue, SIM.files[FILE], SIM.teleports, SIM.onTeleport = {}, nil, {}, nil
    person.away, person.typing, SIM.typing = true, nil, nil
    travel(HOME)
    queue = {}
    open()
    runSim(1)
    keys, SIM.idleClicks, SIM.teleports = {}, 0, {}
end

---------------- sinais de presenca ----------------
fresh()
check("abre no jogo: nao se acha na camara nem liga sozinho", A.here == nil and not S.farming and #SIM.teleports == 0)
check("ligado de fabrica", C.Safety.AntiAfk == true)
T.Farm.set(true)
runSim(300)
check("jogador fora: aperta W e S e da o clique vazio", (keys.S or 0) >= 3 and keys.W >= keys.S and SIM.idleClicks >= 5, tostring(keys.W) .. " " .. tostring(keys.S) .. " " .. tostring(SIM.idleClicks))
check("e nao mais do que precisa", keys.S <= 8 and SIM.idleClicks <= 8, keys.W .. " " .. SIM.idleClicks)
check("o farm segue", S.farming and S.kills > 5, S.kills .. " " .. S.status)
check("a tecla do hub nao conta como jogador", os.clock() - T.Input.pressedAt > 290, os.clock() - T.Input.pressedAt)
check("o farm ligado fica guardado", saved().beat ~= nil and os.time() - saved().beat <= 65 and saved().place == tostring(HOME))
keys, SIM.idleClicks = {}, 0
LocalPlayer.Idled:Fire(120)
runSim(1)
check("Roblox avisa que esta parado: sinal na hora", (keys.W or 0) >= 1 and SIM.idleClicks >= 1)

T.Farm.set(false)
keys, SIM.idleClicks = {}, 0
runSim(200)
check("farm desligado, hub aberto: tambem da sinal", (keys.W or 0) >= 3 and SIM.idleClicks >= 3, tostring(keys.W))
person.away, person.typing = false, true
runSim(60)
keys, SIM.idleClicks = {}, 0
runSim(200)
check("jogador apertando teclas: o hub nao se mete", not keys.W and SIM.idleClicks == 0, tostring(keys.W) .. " " .. SIM.idleClicks)
person.typing = nil
runSim(200)
check("so mexendo no mouse: teclas sim, clique nao", (keys.W or 0) >= 3 and SIM.idleClicks == 0, tostring(keys.W) .. " " .. SIM.idleClicks)
person.away, SIM.typing = true, Instance.new("TextBox")
keys, SIM.idleClicks = {}, 0
runSim(150)
check("caixa de texto aberta: nao escreve W nela", not keys.W and SIM.idleClicks >= 2, tostring(keys.W))
SIM.typing = nil
keys, T.Act.busy = {}, true
A.sign()
check("minijogo aberto: nao aperta W no meio", not keys.W)
T.Act.busy = false
C.Safety.AntiAfk = false
keys, SIM.idleClicks = {}, 0
runSim(150)
LocalPlayer.Idled:Fire(120)
runSim(1)
check("opcao desligada: nada", not keys.W and SIM.idleClicks == 0)
C.Safety.AntiAfk = true

-- aviso na tela
runSim(60)
until_(60, function() return os.clock() - A.at < 1 end)
runSim(12)
keys = {}
local warnText = ui("TextLabel", ui("Frame", hud), "You will be sent to AFK in 30s")
local ok, took = until_(15, function() return keys.W ~= nil end)
check("aviso de AFK na tela: responde em segundos", ok and took <= 7, took)
for i = 29, 1, -1 do warnText.Text = ("You will be sent to AFK in %ds"):format(i); runSim(1) end
local lines = 0
for _, l in ipairs(A.saved.log) do if string.find(l, "a tela mostrou", 1, true) then lines += 1 end end
check("aviso com contagem: anota uma vez", lines == 1, lines)
warnText.Text = "AFK " .. string.rep("ação ", 80)
runSim(7)
check("texto comprido com acento: guarda so ASCII", string.find(A.saved.log[#A.saved.log], "AFK acao acao", 1, true) ~= nil and not string.find(SIM.files[FILE], "[\128-\255]"), A.saved.log[#A.saved.log])
warnText.Text = "Trafkin's shop"
LocalPlayer:SetAttribute("IsAFK", true)
runSim(8)
check("atributo de AFK: anota", string.find(table.concat(A.saved.log, "\n"), "atributo IsAFK = true", 1, true) ~= nil and T.Logic.isAfk("Go AFK!") and not T.Logic.isAfk("Trafkin's shop"))
LocalPlayer:SetAttribute("IsAFK", nil)
warnText.Text = ""
check("nunca aperta o botao da camara", not T.Logic.isSafeButton("AFK Rewards") and T.Logic.pickButton({ "AFK PLAY" }, { "afk play" }) == nil)

---------------- levado para a camara de madrugada ----------------
fresh()
C.Farm.Mode = "Mobs"
C.Farm.Mobs = { Bandit = true }
T.Store.dirty = true
T.Farm.set(true)
runSim(200)
taken(CHAMBER)
check("na troca: entra na fila do executor uma vez so", #queue == 1, #queue)
check("e anota a saida uma vez so", select(2, string.gsub(table.concat(saved().log, "\n"), "saiu do place", "")) == 1)
check("e guarda que estava farmando", saved().at ~= nil and saved().place == tostring(HOME) and saved().manual == false)
check("anota como foi", string.find(table.concat(saved().log, "\n"), ("saiu do place %d para o %d | farm ligado"):format(HOME, CHAMBER), 1, true) ~= nil, table.concat(saved().log, "\n"))
travel(CHAMBER)
check("abre sozinho do outro lado, pelo link publico", H ~= nil and H.Version == 58 and SIM.lastUrl == A.URL and string.find(A.URL, "https://raw.githubusercontent.com/Pedroparis-game/grimoires-era-autofarm/main/", 1, true) == 1)
runSim(3)
check("sabe que esta na camara e diz o que vai fazer", A.here == true and not S.farming and string.find(S.hint or "", "Volto a farmar em 10 segundos", 1, true) ~= nil, S.hint)
ok, took = until_(20, function() return #SIM.teleports > 0 end)
check("volta para o jogo", ok and SIM.teleports[1] == HOME and took < 10, took)
taken(HOME)
check("entra na fila de novo", #queue == 1)
-- o jogo abre num menu com PLAY, sem personagem ate apertar
local menu = ui("Frame", hud)
local play, afkCard, arrow = ui("TextButton", menu, "PLAY"), ui("TextButton", menu, "AFK Rewards"), ui("TextButton", menu, ">")
place(menu, 0, 0, 1280, 660); place(play, 600, 500, 120, 40); place(afkCard, 800, 500, 120, 40); place(arrow, 1000, 500, 40, 40)
local afkTaps, plays = 0, 0
afkCard.Activated:Connect(function() afkTaps += 1 end)
local body = LocalPlayer.Character
LocalPlayer.Character = nil
play.Activated:Connect(function() plays += 1; menu.Visible = false; LocalPlayer.Character = body end)
travel(HOME)
ok = until_(30, function() return S and S.farming end)
check("passa pelo menu inicial e religa o farm", ok and plays == 1 and afkTaps == 0, tostring(S and S.status) .. " " .. plays)
check("no mesmo modo de antes", C.Farm.Mode == "Mobs" and C.Farm.Mobs.Bandit == true)
local before = S.kills
runSim(60)
check("e mata de verdade", S.kills > before, S.kills .. " " .. S.status)
check("a volta ja foi usada", saved().at == nil and saved().beat ~= nil)
check("relatorio conta a historia", (function()
    local r = H.Report()
    return string.find(r, "Trocas de place e avisos de AFK (", 1, true) and string.find(r, "chegou na camara: place 555000111, 'AFK Place'", 1, true) and string.find(r, "o executor tem |", 1, true) ~= nil
end)())
menu:Destroy()

-- outra ida, com o autoexec do executor abrindo o hub junto com a fila
runSim(60)
taken(CHAMBER)
travel(CHAMBER, { auto = true })
check("autoexec e fila juntos: um hub so", H ~= nil and A.here ~= false and fetches > 0)
local first = H
open() -- o autoexec atrasado
check("quem chega depois nao derruba o primeiro", genv.__GrimoiresHub == first and first.State.running)
ok = until_(25, function() return #SIM.teleports >= 2 end)
check("e volta", ok and SIM.teleports[2] == HOME, #SIM.teleports)
-- a volta falha: tenta de novo
Teleports.TeleportInitFailed:Fire(LocalPlayer, Enum.TeleportResult.Flooded, "cheio")
ok = until_(25, function() return #SIM.teleports >= 3 end)
check("volta recusada: tenta de novo", ok and string.find(table.concat(A.saved.log, "\n"), "a volta falhou: ", 1, true) ~= nil, #SIM.teleports)
runSim(300)
check("sem martelar o Roblox", #SIM.teleports <= 9, #SIM.teleports)
T.Farm.set(true)
check("INICIAR FARM de novo cancela a volta", A.going == false and S.hint == A.ASK)

---------------- quando nao e para voltar ----------------
fresh()
person.away = false
T.Farm.set(true)
runSim(30)
taken(CHAMBER) -- ele mesmo escolheu ir
check("foi o jogador que quis ir: marca", saved().manual == true)
person.away = true
travel(CHAMBER)
runSim(120)
check("e nao tira ele de la", A.here and #SIM.teleports == 0 and S.hint == A.ASK, S.hint)
T.Farm.set(true)
runSim(1)
check("INICIAR FARM na camara volta para o jogo", #SIM.teleports == 1 and SIM.teleports[1] == HOME and not S.farming)
taken(HOME)
travel(HOME)
check("e o farm liga na chegada", until_(20, function() return S.farming end))

fresh()
T.Farm.set(true)
runSim(100)
taken(CHAMBER)
travel(CHAMBER)
runSim(3)
UIS.InputBegan:Fire({ UserInputType = Enum.UserInputType.MouseButton1 }, false)
runSim(60)
check("mexeu durante a contagem: fica", #SIM.teleports == 0 and S.hint == A.ASK, S.hint)

fresh()
runSim(100)
taken(CHAMBER)
check("farm desligado: nada na fila", #queue == 0 and saved().at == nil)
travel(CHAMBER)
open()
runSim(60)
check("aberto a mao na camara: espera o INICIAR", A.here and #SIM.teleports == 0 and S.hint == A.ASK, S.hint)

fresh()
T.Farm.set(true)
runSim(100)
T.Farm.set(false)
check("desligou o farm: apaga o que estava guardado", saved().beat == nil and saved().at == nil)
T.Farm.set(true)
runSim(100)
taken(CHAMBER)
LocalPlayer.OnTeleport:Fire(State.Failed, CHAMBER, "")
check("troca que falhou: esquece", saved().at == nil and A.left == nil)
taken(CHAMBER)
check("e se vier outra, guarda, sem repetir a fila", saved().at ~= nil and #queue == 1, #queue)
C.Safety.AntiAfk = false
T.Store.dirty = true
T.Store.save()
travel(CHAMBER)
runSim(60)
check("opcao desligada: fica na camara", #SIM.teleports == 0)
C.Safety.AntiAfk = true
T.Store.dirty = true
T.Store.save()

---------------- outros lugares ----------------
fresh()
T.Farm.set(true)
runSim(100)
taken(777)
travel(777, { mobs = true })
check("outro mapa do jogo, com mobs: farma la", until_(30, function() return S.farming end) and A.here == nil and #SIM.teleports == 0, S.status)
runSim(70)
check("e passa a ser o lugar de voltar", saved().place == "777")
taken(CHAMBER)
travel(CHAMBER)
until_(25, function() return #SIM.teleports > 0 end)
check("volta para o mapa em que estava", SIM.teleports[1] == 777, SIM.teleports[1])

fresh()
T.Farm.set(true)
runSim(100)
taken(888)
travel(888)
ok, took = until_(100, function() return #SIM.teleports > 0 end)
check("lugar sem mobs e sem AFK no nome: volta depois de um minuto", ok and took > 55, took)

fresh()
T.Farm.set(true)
runSim(100)
taken(999)
travel(999, { game = 42 })
ok = until_(20, function() return #SIM.teleports > 0 end)
check("camara em outra experiencia: volta", ok and SIM.teleports[1] == HOME)

fresh()
T.Farm.set(true)
runSim(100)
queue = {}
travel(CHAMBER, { auto = true, gap = 20 }) -- sem aviso de troca, so com o autoexec
ok = until_(20, function() return #SIM.teleports > 0 end)
check("sem aviso e sem fila, com autoexec: volta", ok and SIM.teleports[1] == HOME, S.hint)

fresh()
T.Farm.set(true)
runSim(100)
queue = {}
travel(HOME, { auto = true, gap = 20 })
runSim(30)
check("reaberto a mao no jogo: nao liga sozinho", not S.farming, S.status)

fresh()
T.Farm.set(true)
runSim(100)
taken(HOME)
travel(HOME, { sameEnv = true })
check("servidor trocado, com o ambiente do executor intacto: religa sem mexer no hub morto", until_(20, function() return S and S.farming end) and not SIM.unloadedDead, S and S.status)

fresh()
T.Farm.set(true)
runSim(100)
A.saved.hops = {}
for i = 1, 6 do A.saved.hops[i] = os.time() - i * 60 end
taken(CHAMBER)
travel(CHAMBER)
runSim(300)
check("setima vez em uma hora: espera 10 minutos", #SIM.teleports == 0 and string.find(S.hint or "", "10 minutos", 1, true) ~= nil, S.hint)
check("e entao volta", until_(320, function() return #SIM.teleports > 0 end))

fresh()
T.Farm.set(true)
runSim(100)
taken(HOME)
LocalPlayer.Character, body = nil, LocalPlayer.Character
travel(HOME)
runSim(200)
check("sem personagem depois de 3 min: liga e anota os botoes", S.farming and string.find(table.concat(A.saved.log, "\n"), "sem personagem depois de 3 min", 1, true) ~= nil, S.status)
LocalPlayer.Character = body
runSim(20)
check("e farma quando ele aparece", S.status ~= "Esperando renascer", S.status)

---------------- executor sem fila ----------------
queue_on_teleport = nil
fresh()
T.Farm.set(true)
runSim(100)
taken(CHAMBER)
check("sem fila no executor: nao da erro, e o relatorio diz", saved().at ~= nil and string.find(H.Report(), "o executor NAO tem", 1, true) ~= nil)
local noted = false
for _, d in ipairs(S.gui:GetDescendants()) do if d:IsA("TextLabel") and string.find(d.Text, "autoexec", 1, true) then noted = true end end
check("e a tela avisa o que fazer", noted)

SIM.files[FILE] = '{"at":"ontem","log":7,"hops":[1'
travel(HOME)
open()
runSim(2)
check("arquivo quebrado: abre normal", S.running and not S.farming and #A.saved.log <= 1)

check("nenhum erro interno no relatorio", #S.faults == 0, S.faults[1] and S.faults[1].where .. " " .. S.faults[1].err)
S.unload()
runSim(1)
check("nenhum erro de script", #SIM.errors == 0 and #SIM.warns == 0, (SIM.errors[1] or SIM.warns[1]))

print(("%d de %d testes passaram"):format(passed, passed + failed))
if failed > 0 then error("testes falharam") end

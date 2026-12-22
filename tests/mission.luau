---------------- testes da missao rastreada ----------------
-- Tela montada como no print do jogo (interface em portugues, bussola "Mission 1452m", barra "Nível 60 · 3.7M / 4.1M").
-- O que acontece depois da conversa e inventado para exercitar o hub.
local passed, failed = 0, 0
local function check(name, ok, detail)
    if ok then passed += 1 else
        failed += 1
        print(("FALHOU: %s%s"):format(name, detail ~= nil and "  -> " .. tostring(detail) or ""))
    end
end
print = realPrint

LocalPlayer:SetAttribute("Level", 599) -- valor solto que enganou a v1
LocalPlayer:SetAttribute("PlayerLevel", nil) -- sem os valores do jogo, o nivel sai da barra de XP
W.setQuest("Bandit", "Bandits", 5)
W.quest = nil
tracker.Visible = false
ui("TextLabel", ui("Frame", hud), "Nível 60 · 3.7M / 4.1M")
ui("TextLabel", ui("Frame", hud), "1.6k / 1.6k")
W.track = ui("Frame", hud)
W.chapter = ui("TextLabel", W.track, "CAPÍTULO 1 · CINZAS NA")
W.line = ui("TextLabel", ui("Frame", W.track), "Fale com o <b>Guardião da Estrada</b>")
W.count = ui("TextLabel", W.track, "")
ui("TextLabel", ui("Frame", W.track), "¥ 800")
ui("TextLabel", ui("Frame", W.track), "XP 8,209,260")
W.compass = ui("TextLabel", ui("Frame", hud), "Mission 1452m")
W.trackOff, W.trackOn = ui("TextButton", hud, "RASTREAR OFF"), ui("TextButton", hud, "RASTREAR LIGA")
W.trackOff.Activated:Connect(function() W.touchedTrack = true end)
W.trackOn.Activated:Connect(function() W.touchedTrack = true end)
W.scale, W.target = 1, nil

-- a bussola so sabe a distancia; o alvo fica fora do mapa carregado ate chegar perto
service("RunService").Heartbeat:Connect(function()
    local me = root()
    if not me or not W.target then return end
    W.compass.Text = ("Mission %dm"):format(math.floor((W.target - me.Position).Magnitude * W.scale + 0.5))
    if W.stream and (W.target - me.Position).Magnitude < 100 then
        W.stream()
        W.stream = nil
    end
end)

-- dialogo em portugues: uma fala que so avanca, uma escolha da historia que o hub nao conhece e a despedida
local talkBox = ui("Frame", hud, "", false)
local go1, choice, bye = ui("TextButton", talkBox, "Próximo"), ui("TextButton", talkBox, "Conte-me sobre os bandidos"), ui("TextButton", talkBox, "Sair")
local buyBtn = ui("TextButton", talkBox, "Abrir loja")
buyBtn.Activated:Connect(function() W.openedShop = true end)
bye.Activated:Connect(function() talkBox.Visible = false; W.left = (W.left or 0) + 1 end)
go1.Activated:Connect(function() go1.Visible, choice.Visible, bye.Visible, buyBtn.Visible = false, true, true, true end)
choice.Activated:Connect(function() talkBox.Visible = false; W.talked = (W.talked or 0) + 1; W.onTalk() end)

local function addTalker(name, pos, works)
    local m = newBody(name, pos, workspace, 100)
    local p = Instance.new("ProximityPrompt")
    p.ActionText, p.ObjectText = "Falar", ""
    p.Parent = m.PrimaryPart
    W.talkers = W.talkers or {}
    W.talkers[p] = { part = m.PrimaryPart, works = works }
    return m
end
local oldPrompt = SIM.onPrompt
SIM.onPrompt = function(p)
    local n = W.talkers and W.talkers[p]
    if not n then return oldPrompt(p) end
    if (n.part.Position - root().Position).Magnitude > 10 then W.farPrompts = (W.farPrompts or 0) + 1; return end
    if not n.works then W.wrongTalks = (W.wrongTalks or 0) + 1; return end
    talkBox.Visible, go1.Visible, choice.Visible, bye.Visible, buyBtn.Visible = true, true, false, false, false
end

SCRIPT()
runSim(0.5)
local H = genv.__GrimoiresHub
local T, C, S = H._test, H.Config, H.State
C.Move.Mode = "Walk"
local L = T.Logic

-- leitura
check("acentos somem", L.fold("Guardião da ESTRADA <b>Ação</b>") == "guardiao da estrada acao", L.fold("Guardião da ESTRADA <b>Ação</b>"))
local function obj(t) local k, s = L.objective(t); return tostring(k) .. ":" .. tostring(s) end
check("objetivo: falar em portugues", obj("◆ Fale com o Guardião da Estrada") == "talk:guardiao da estrada", obj("◆ Fale com o Guardião da Estrada"))
check("objetivo: falar em ingles", obj("Talk to the Road Warden (0/1)") == "talk:road warden", obj("Talk to the Road Warden (0/1)"))
check("objetivo: matar", obj("Derrote Batedores Bandidos 0/3") == "kill:batedores bandidos" and obj("Defeat Bandit Scouts") == "kill:bandit scouts", obj("Derrote Batedores Bandidos 0/3"))
check("objetivo: outros", obj("Colete Minério de Ferro 0/4") == "other:minerio de ferro")
check("objetivo: texto comum nao e missao", obj("CAPÍTULO 1 · CINZAS NA") == "nil:nil" and obj("Bloquear") == "nil:nil")
check("bussola: formatos", L.markerDistance("Mission 1452m") == 1452 and L.markerDistance("Missão 1,452 m") == 1452 and L.markerDistance("Quest 1.4km") == 1400)
check("bussola: outros textos nao contam", L.markerDistance("Dash 10m") == nil and L.markerDistance("1452m") == nil and L.markerDistance("Mission 3") == nil)
local n1, bar1 = L.levelFromText("Nível 60 · 3.7M / 4.1M")
check("nivel da barra de XP", n1 == 60 and bar1 == true, n1)
check("nivel: requisito de item nao vale", L.levelFromText("Nível 60 necessário") == nil)
check("nivel do hub vem da barra e nao do valor solto", T.Quest.level() == 60, T.Quest.level())
check("botoes em portugues", L.pickButton({ "LOJA", "PRÓXIMO >" }, { "loja", "proximo" }) == 2)
check("escolha desconhecida: nunca loja, recusar ou sair", L.pickAnyChoice({ "Abrir loja", "Recusar", "Não, obrigado", "Sair", "x", "Conte mais" }) == 6)
local function samples(tx, tz, k, pts)
    local out = {}
    for _, p in ipairs(pts) do table.insert(out, { x = p[1], z = p[2], d = math.floor(k * math.sqrt((tx - p[1]) ^ 2 + (tz - p[2]) ^ 2) + 0.5) }) end
    return out
end
local worst = 0
for deg = 0, 350, 10 do
    for _, k in ipairs({ 1, 0.28 }) do
        local tx, tz = math.cos(math.rad(deg)) * 1500, math.sin(math.rad(deg)) * 1500
        local gx, gz, kk = L.gradient(samples(tx, tz, k, { { 0, 0 }, { 30, 0 }, { 30, 30 } }))
        local cos = gx and -(gx * tx + gz * tz) / (kk * 1500) or -1
        worst = math.max(worst, math.deg(math.acos(math.clamp(cos, -1, 1))))
    end
end
check("direcao pela distancia: erro maximo de 8 graus com o numero arredondado", worst < 8, worst)
check("direcao: amostras em linha nao servem", L.gradient(samples(500, 0, 1, { { 0, 0 }, { 15, 0 }, { 30, 0 } })) == nil)
local tracked = T.Quest.readTracked()
check("acha a missao rastreada do print", tracked and tracked.kind == "talk" and tracked.subject == "guardiao da estrada", tracked and tracked.text)

-- 1) andando: 1452 studs ate um NPC que so carrega de perto e tem nome em ingles; depois a missao vira de matar
C.Farm.Mode = "Current"
W.target = Vector3.new(-1100, 3, 948)
W.stream = function()
    addTalker("Old Miner", W.target + Vector3.new(0, 0, 2), false)
    addTalker("Road Warden", W.target + Vector3.new(-20, 0, 9), true)
end
local camp = W.target + Vector3.new(150, 0, -200)
W.onTalk = function()
    if W.need >= 3 then W.line.Text, W.done = "Descanse", true; return end
    W.line.Text, W.count.Text, W.target = "Derrote Batedores Bandidos", "0/3", camp
    for i = 1, 3 do
        W.spawnMob("Wild Boar", camp + Vector3.new(i * 6, 0, -14))
        W.spawnMob("Bandit Scout", camp + Vector3.new(i * 9, 0, 24))
    end
end
W.need = 0
local hitMob = W.damage
W.damage = function(m)
    local d = W.mobs[m]
    hitMob(m)
    if W.mobs[m] or d.kind ~= "Bandit Scout" or W.count.Text == "" then return end
    W.need += 1
    W.count.Text = W.need .. "/3"
    if W.need == 3 then W.line.Text, W.count.Text, W.target = "Volte para o Guardião da Estrada", "", Vector3.new(-1120, 3, 957) end
end
T.Farm.set(true)
runSim(3)
check("nao fica esperando", S.status == "Indo até a missão", S.status .. " | " .. tostring(S.hint))
local shown = {}
for _, d in ipairs(S.gui:GetDescendants()) do if d:IsA("TextLabel") then shown[d.Text] = true end end
local distance
for t in pairs(shown) do distance = distance or string.match(t, "^%d+ m$") end
check("a HUD mostra a missao e a distancia", shown["Fale com o Guardião da Estrada"], distance)
check("a HUD mostra a distancia", distance ~= nil)
runSim(170)
check("chega no NPC e conversa ate o fim", (W.talked or 0) >= 1, S.status .. " | " .. tostring(S.hint) .. " | " .. W.compass.Text)
check("NPC errado mais perto do marcador: tentou e passou para o certo", W.wrongTalks == 1, W.wrongTalks)
runSim(120)
check("mata os mobs com nome traduzido", W.need >= 3, W.need .. " | " .. S.status .. " | " .. tostring(S.hint))
local alias
for _, v in pairs(T.Store.place().alias) do alias = v end
check("aprende qual mob e", alias == "Bandit Scout", alias)
runSim(90)
check("volta para o NPC e entrega", W.done == true, S.status .. " | " .. tostring(S.hint))
runSim(4)
check("sem missao: explica o que fazer e farma enquanto isso", string.find(S.filling or S.hint or "", "Rastrear", 1, true) ~= nil, S.status .. " | " .. tostring(S.hint) .. " | " .. tostring(S.filling))
check("nao mexeu em rastrear, loja, compra nem saiu da conversa", not W.touchedTrack and not W.openedShop and not W.bought and not W.left)
check("so usou o botao de interagir de perto", not W.farPrompts, W.farPrompts)

-- 2) voando, com a bussola em outra escala (0,28 m por stud) e o NPC ainda desconhecido
T.Farm.set(false)
T.Store.place().givers = {}
W.talkers, W.talked = {}, 0
W.onTalk = function() W.line.Text, W.done2 = "Descanse", true end
W.line.Text, W.count.Text, W.scale, W.target = "Fale com a Bibliotecária", "", 0.28, Vector3.new(1400, 3, -2600)
W.stream = function() addTalker("Librarian", W.target + Vector3.new(3, 0, 3), true) end
root().CFrame, W.moveTarget = CFrame.new(Vector3.new(0, 3, 0)), nil
C.Move.Mode = "Fly"
runSim(1)
T.Farm.set(true)
local t0 = SIM.time
while not W.done2 and SIM.time - t0 < 240 do runSim(2) end
check("voando: chega com outra escala de metros", W.done2 == true, S.status .. " | " .. tostring(S.hint) .. " | " .. W.compass.Text .. " | " .. tostring(T.Nav.info))
T.Farm.set(false)

-- 3) sem o marcador na bussola: diz o que ligar
C.Move.Mode = "Walk"
W.line.Text, W.target, W.compass.Visible = "Fale com o Ferreiro", nil, false
runSim(1)
T.Farm.set(true)
runSim(3)
check("sem marcador: pede para ligar o Rastrear", S.hint ~= nil and string.find(S.hint, "Rastrear", 1, true) ~= nil, S.hint)
T.Farm.set(false)

-- 4) preso numa parede: passa por cima; com a opcao desligada avisa e nao fica rodando para sempre
W.compass.Visible, W.target, W.scale, W.frozen = true, Vector3.new(900, 3, 0), 1, true
W.done4, W.talkers = nil, {}
W.onTalk = function() W.line.Text, W.done4 = "Descanse", true end
W.stream = function() addTalker("Blacksmith", W.target + Vector3.new(3, 0, 3), true) end
runSim(1)
T.Farm.set(true)
for _ = 1, 150 do
    if W.done4 then break end
    runSim(2)
end
check("preso andando: voa por cima e chega", W.done4 == true, S.status .. " | " .. tostring(S.hint) .. " | " .. W.compass.Text)
T.Farm.set(false)
C.Move.FlyWhenStuck, T.Store.place().givers = false, {}
root().CFrame, W.moveTarget = CFrame.new(Vector3.new(0, 3, 0)), nil
W.line.Text = "Fale com o Ferreiro"
runSim(1)
T.Farm.set(true)
local stuckHint
for _ = 1, 150 do
    runSim(2)
    if string.find(S.filling or S.hint or "", "Voar", 1, true) then stuckHint = S.filling or S.hint; break end
end
check("preso: sugere Voar", stuckHint ~= nil, S.status .. " | " .. tostring(S.hint))
T.Farm.set(false)
W.frozen = false

-- 5) bussola em dois textos separados
W.target = nil
W.compass.Visible = false
local split = ui("Frame", hud)
ui("TextLabel", split, "Mission")
ui("TextLabel", split, "321m")
runSim(1)
check("bussola em dois textos", T.Nav.distance() == 321, T.Nav.distance())
split.Visible = false

-- 5b) o marcador some quando o personagem chega perto
split.Visible, W.compass.Visible = false, true
root().CFrame, W.moveTarget = CFrame.new(Vector3.new(500, 3, 400)), nil
W.target, W.scale = Vector3.new(700, 3, 400), 1
local hide = service("RunService").Heartbeat:Connect(function()
    local me = root()
    if me then W.compass.Visible = (W.target - me.Position).Magnitude > 30 end
end)
runSim(1)
local arrived
task.spawn(function() arrived = T.Nav.go(12, function() return true end) end)
runSim(40)
check("marcador que some de perto conta como chegada", arrived == true and (W.target - root().Position).Magnitude < 40, (W.target - root().Position).Magnitude)
hide:Disconnect()

-- 5c) custo da leitura da tela com 600 textos
W.target = nil
local many = ui("Frame", hud)
for i = 1, 60 do
    local f = ui("Frame", many)
    for k = 1, 10 do ui("TextLabel", f, "Item número " .. i * k .. " · Poção Média") end
end
local before = realOs.clock()
for _ = 1, 20 do T.Screen.scan(true); T.Quest.readTracked() end
local cost = (realOs.clock() - before) / 20 * 1000
check("ler a tela com 600 textos custa pouco", cost < 30, cost)
realPrint(("leitura da tela com 600 textos: %.1f ms por vez no simulador"):format(cost))
many.Visible = false

-- 6) por nivel, sem nenhum NPC da rota conhecido: segue a historia em vez de parar
check("por nivel sem NPC conhecido segue a historia", L.decide({ mode = "Auto", level = 60, now = 0, tracked = { kind = "talk" } }) == "TRACK")
check("por nivel com NPC conhecido pega a missao", L.decide({ mode = "Auto", level = 60, now = 0, tracked = { kind = "talk" }, entry = {} }) == "GET_QUEST")
check("objetivo ja completo espera o proximo", L.decide({ mode = "Current", now = 0, tracked = { kind = "kill", cur = 3, max = 3 } }) == "BLOCKED")

-- 7) o jogo guarda o ponto do NPC antes de ele carregar: vai direto, sem precisar ter passado por la
local anchor = Instance.new("CFrameValue")
anchor.Name, anchor.Value = "Farmer Rowan", CFrame.new(Vector3.new(-420, 3, 700))
anchor.Parent = service("ReplicatedStorage")
T.World.anchorAt = nil
runSim(2)
local g = T.World.giver("Farmer Rowan", true)
check("acha o NPC pelo ponto guardado no jogo", g and g.saved and g.pos.X == -420, g)
runSim(3)
check("ponto do jogo nao e gravado como NPC visto", T.Store.position("givers", "Farmer Rowan") == nil)
local data = Instance.new("ModuleScript")
data.Name, data.Parent = "QuestData", service("ReplicatedStorage")
moduleData[data] = { Chapter1 = { Giver = "Road Warden", Next = {} } }
moduleData[data].Chapter1.Next.Loop = moduleData[data].Chapter1

local text = H.Report()
check("relatorio traz os dados de missao do jogo", string.find(text, 'Giver="Road Warden"', 1, true) ~= nil and string.find(text, "farmer rowan em -420", 1, true) ~= nil)
check("relatorio mostra a missao, a bussola e os niveis", string.find(text, "Ferreiro", 1, true) and string.find(text, "Level=599", 1, true) and string.find(text, "Nível 60", 1, true))
S.unload()
runSim(1)
check("nenhum erro de script", #SIM.errors == 0 and #SIM.warns == 0, (SIM.errors[1] or SIM.warns[1]))

print(("%d de %d testes passaram"):format(passed, passed + failed))
if failed > 0 then error("testes falharam") end

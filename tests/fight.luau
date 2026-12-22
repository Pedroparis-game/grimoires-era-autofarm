---------------- testes da luta e das missoes com os nomes do relatorio da v3 ----------------
-- Pastas, placas, textos e distancias sao os medidos no jogo (PlaceVersion 2762). O alcance do golpe, o dano recebido e o
-- comportamento da tecla do slot sao inventados, um por caso, para exercitar o hub.
local passed, failed = 0, 0
local function check(name, ok, detail)
    if ok then passed += 1 else
        failed += 1
        print(("FALHOU: %s%s"):format(name, detail ~= nil and "  -> " .. tostring(detail) or ""))
    end
end
print = realPrint
tracker.Visible = false
LocalPlayer:SetAttribute("PlayerLevel", 63)
LocalPlayer:SetAttribute("Level", 623)
for m in pairs(W.mobs) do W.mobs[m] = nil; m:Destroy() end

-- PlayerGui.Main.Interface...
local function node(parent, name, visible)
    local f = ui("Frame", parent, "", visible)
    f.Name = name
    return f
end
local function text(parent, name, str, visible)
    local t = ui("TextLabel", parent, str, visible)
    t.Name = name
    return t
end
local main = Instance.new("ScreenGui")
main.Name, main.Parent = "Main", playerGui
local bottom = node(node(main, "Interface"), "Bottom")
local health = text(node(node(node(bottom, "Vitais"), "Health"), "Area"), "Value", "1.7k / 1.7k")
local decoy = text(node(bottom, "Skills"), "Mastery", "Mastery 50")
local mastery = text(node(node(bottom, "Mastery"), "Bar"), "Value", "1,000/1,279")
local quest = node(main, "Conteudo")
local title = text(node(quest, "Header"), "Title", "CHAPTER 1 · ASHES ON THE ROAD (3/4)")
local tasks = node(quest, "Tasks")
local ongoing = node(tasks, "Ongoing")
local line = text(ongoing, "Label", "Defeat the Rogue Mage")
text(node(ongoing, "Counter", false), "Value", "3/5") -- sobra da etapa anterior, escondida
local compass = text(main, "Texto", "Mission 0m")
local target
local function goal(str, where) -- nil: nada rastreado
    quest.Visible, line.Text, target = str ~= nil, str or "", where
end
local function flat(n) return (string.gsub(tostring(math.floor(n)), "^(%d+)(%d%d%d)$", "%1,%2")) end

-- luta: golpe do jogador, vida so na barra da tela e boss que se cura sozinho
local F = { hp = 1700, points = 1000, zone = nil, dps = 0, toggle = true, hidden = false, hits = 0, down = 0 }
local function setSlot(name)
    F.slot = F.toggle and F.slot == name and nil or name
    local char = LocalPlayer.Character
    local blade = char:FindFirstChild("Blade")
    if blade then blade:Destroy() end
    if F.slot and not F.hidden then newPart("Blade", Vector3.zero, char) end
end
SIM.onKey = function(down, name)
    if not down then return end
    W.keys[name] = (W.keys[name] or 0) + 1
    if name == "One" or name == "Two" then setSlot(name) end
    if name == "Space" and F.scene and F.scene.Visible then F.scene.Visible = false end
end
local function hurt(m, damage, mine)
    local d = W.mobs[m]
    if not d then return end
    d.hum.Health = math.max(0, d.hum.Health - damage)
    if mine then
        F.points += damage
        if F.points >= 1279 then F.points -= 1279 end
        mastery.Text = flat(F.points) .. "/1,279"
        d.at, d.mine = SIM.time, true
    end
    if d.hum.Health > 0 then return end
    W.mobs[m] = nil
    if F.onKill then F.onKill(m.Name, d.mine, m) end
    task.delay(4, function() m:Destroy(); if d.back ~= false then W.spawnMob(d.kind, d.home, d.hp) end end)
end
SIM.onMouseDown = function(x, y)
    for _, g in ipairs(guiAt(x, y - 58)) do
        if g:IsA("GuiButton") then g.Activated:Fire(); return end
    end
    if F.slot ~= "Two" or F.scene and F.scene.Visible or F.last and SIM.time - F.last < 0.3 then return end
    F.last = SIM.time
    local me = root()
    if not me then return end
    local best, bestD = nil, 9
    for m in pairs(W.mobs) do
        local d = (m.PrimaryPart.Position - me.Position).Magnitude
        if d < bestD then best, bestD = m, d end
    end
    if not best then return end
    local way = best.PrimaryPart.Position - me.Position
    local aimed = (me.CFrame.LookVector - way.Unit).Magnitude < 0.35
    local zone = way.Y < -4 and "Above" or way.Y < -2 and "Low" or "Side"
    local chance = F.zone == nil and 1 or F.zone[zone] or 0
    if aimed then F.luck = (F.luck or 0) + chance end -- erra na proporcao certa, sem sorteio
    if aimed and F.luck >= 1 then
        F.luck -= 1
        F.hits += 1
        if way.Y < -2 then F.down += 1 end
        hurt(best, 28, true)
    end
end
local lowest = 1700
service("RunService").Heartbeat:Connect(function(dt)
    local me = root()
    if not me then return end
    if target then compass.Text = ("Mission %dm"):format(math.floor((target() - me.Position).Magnitude + 0.5)) end
    compass.Visible = target ~= nil
    local near = false
    for m, d in pairs(W.mobs) do
        if (m.PrimaryPart.Position - me.Position).Magnitude < 25 then near = true end
        if d.at and SIM.time - d.at > 8 then d.hum.Health = math.min(d.hp, d.hum.Health + d.hp * 0.01 * dt) end
    end
    F.hp = math.clamp(F.hp + (near and -F.dps or 60) * dt, 0, 1700)
    lowest = math.min(lowest, F.hp)
    health.Text = F.hp >= 1000 and ("%.1fk / 1.7k"):format(F.hp / 1000) or ("%d / 1.7k"):format(F.hp)
end)

-- mapa: quem da missao, quem nao da, moradores e mobs longe
root().CFrame = CFrame.new(Vector3.new(0, 3, 0))
for p in pairs(W.npcs) do p.Parent.Parent:Destroy(); W.npcs[p] = nil end
W.addNpc("Capital Gatekeeper", Vector3.new(-900, 3, 910), "Bandit Elite", "Bandit Elites", 10, "Bandit Elite Quest Giver", "Quest 60~69\nBandit Elite x10")
W.addNpc("Frost Hermit", Vector3.new(2000, 3, 0), "Frost Wolf", "Frost Wolves", 5, "Frost Wolf Quest Giver", "Quest 270~300\nFrost Wolf x5")
W.addNpc("Bounty Hunter", Vector3.new(40, 3, 500), "Thief", "Thieves", 1, "SQ Bounty Hunter", "Bounty Hunter [Lv. 160]")
local crowd = Instance.new("Folder")
crowd.Name, crowd.Parent = "Multidao", workspace
newBody("F_08", Vector3.new(0, 3, 30), crowd, 100)
local boss = W.spawnMob("Rogue Mage", Vector3.new(700, 3, 560), 2924)
local function bossPos() return boss.PrimaryPart.Position end

local clip
-- globais do executor: o hub e montado antes deste arquivo, entao so enxerga globais de verdade
setclipboard = function(t) clip = t end
hookmetamethod = function(_, _, fn) W.namecall = fn; return function() end end
getnamecallmethod = function() return W.method end

SCRIPT()
runSim(0.5)
local H = genv.__GrimoiresHub
local T, C, S = H._test, H.Config, H.State
C.Farm.Mode, C.Move.Mode = "Current", "Fly"

-- leitura
check("nivel vem do PlayerLevel, nao do atributo Level", T.Quest.level() == 63, T.Quest.level())
local tr = T.Quest.readTracked()
check("rastreada sem o contador escondido nem o do capitulo", tr and tr.kind == "kill" and tr.cur == nil, tr and tostring(tr.cur) .. "/" .. tostring(tr.max))
check("titulo do capitulo nao vira contador de abates", #T.Quest.objectives() == 0)
check("placa nova entra na rota", T.ROUTE[#T.ROUTE].id == "Frost Wolf" and T.ROUTE[#T.ROUTE].level == 270 and T.ROUTE[#T.ROUTE].giver == "Frost Hermit", T.ROUTE[#T.ROUTE].giver)
check("missao unica (SQ) fica fora da rota", T.World.routeRead == 2)
health.Text = "20 / 1.7k"
check("vida: vale a barra da tela quando ela e menor", T.World.health(human()) < 0.02, T.World.health(human()))
check("barra Mastery certa, nao o cadeado da skill", T.Screen.value("Mastery", "Bar") == "1,000/1,279", T.Screen.value("Mastery", "Bar"))

-- 1) a cena do relatorio: boss a uns 900 studs, vida so na barra, dano que obriga a fugir
F.dps = 75
target = bossPos
F.onKill = function(name, mine)
    F.killed = name
    if mine then goal(nil) end
end
T.Farm.set(true)
runSim(4)
check("vai direto ate o boss da missao", S.status == "Indo até Rogue Mage", S.status .. " | " .. tostring(S.hint))
runSim(26)
check("chega e tira vida", F.hits > 0, S.status .. " | " .. table.concat(T.Combat.log, " ; "))
local fled, t0 = false, SIM.time
while not F.killed and SIM.time - t0 < 400 do
    runSim(1)
    fled = fled or string.find(S.status, "ecupera", 1, true) ~= nil
end
check("mata o boss", F.killed == "Rogue Mage", ("%s | %.0f s | %s"):format(S.status, SIM.time - t0, table.concat(T.Combat.log, " ; ")))
check("foge antes de morrer", fled and lowest > 150, lowest)
check("nao bate em morador", human() ~= nil and crowd:FindFirstChild("F_08"):FindFirstChildOfClass("Humanoid").Health == 100)
check("em cima do mob, olhando para baixo", C.Combat.Best == "2/Above" and F.down > F.hits * 0.75, C.Combat.Best .. " | " .. F.down .. "/" .. F.hits)
T.Farm.set(false)

-- 2) cada posicao que acerta de verdade
local function arena(name, o)
    T.Farm.set(false)
    for m in pairs(W.mobs) do W.mobs[m] = nil; m:Destroy() end
    F.zone, F.toggle, F.hidden, F.dps, F.hp, F.hits, F.down, F.slot = o.zone, o.toggle ~= false, o.hidden == true, 0, 1700, 0, 0, nil
    local blade = LocalPlayer.Character:FindFirstChild("Blade")
    if blade then blade:Destroy() end
    if o.armed then setSlot("Two") end
    boss = W.spawnMob("Rogue Mage", Vector3.new(700, 3, 560), 50000)
    root().CFrame = CFrame.new(Vector3.new(690, 3, 560))
    goal("Defeat the Rogue Mage", bossPos)
    T.Combat.recalibrate()
    T.Combat.log, T.Combat.foreign = {}, 0
    runSim(1)
    T.Farm.set(true)
    runSim(o.time or 40)
    local detail = C.Combat.Best .. " | " .. F.hits .. " acertos | " .. table.concat(T.Combat.log, " ; ")
    return detail
end
local d = arena("lado", { zone = { Side = 1 } })
check("so acerta de lado: descobre", C.Combat.Best == "2/Side" and F.hits > 30, d)
d = arena("fraco", { zone = { Above = 0.25, Side = 1, Low = 0.4 } })
check("em cima erra muito: fica com a posicao que mais acerta", C.Combat.Best == "2/Side", d)
d = arena("igual", { zone = { Above = 0.9, Side = 1, Low = 0.9 } })
check("quase igual: fica em cima, olhando para baixo", C.Combat.Best == "2/Above", d)
d = arena("armado", { armed = true, time = 12 })
check("arma ja na mao: a tecla guardou, o hub saca de novo", F.slot == "Two" and F.hits > 15, d)
d = arena("escondido", { armed = true, hidden = true, time = 14 })
check("arma guardada sem dar para ver: percebe pela falta de acerto", F.hits > 15, d)
d = arena("sem alternar", { toggle = false, time = 12 })
check("tecla que so saca", F.hits > 20, d)

-- 3) outro jogador batendo no mesmo mob nao engana a medida
local ally = service("RunService").Heartbeat:Connect(function() if W.mobs[boss] and SIM.time % 0.5 < 0.034 then hurt(boss, 40, false) end end)
d = arena("ajuda", { zone = { Side = 1 }, time = 60 })
check("dano de outro jogador nao conta como acerto", C.Combat.Best == "2/Side" and string.find(d, "2/Above: %d+%.%d s no alcance, 0 acertos") ~= nil, d)
ally:Disconnect()

-- 4) painel do jogo cobrindo a tela toda
local cover = place(ui("Frame", main), 0, -58, 1280, 720)
cover.Active = true
d = arena("painel", { time = 10 })
check("painel por cima da tela nao cala o ataque", F.hits > 10, d)
cover.Visible = false

-- 5) cena da historia no meio da luta
d = arena("cena", { time = 32 })
F.scene = place(ui("TextButton", main, "CUT  (SPACE)"), 900, 600, 120, 30)
F.scene.Activated:Connect(function() F.scenePresses = (F.scenePresses or 0) + 1; if F.scenePresses >= 3 then F.scene.Visible = false end end)
local best, before = C.Combat.Best, F.hits
runSim(12)
check("pula a cena e volta a bater", not F.scene.Visible and F.hits > before + 10, F.scenePresses)
check("a cena nao estraga a calibragem", C.Combat.Best == best and T.Combat.calibrated, C.Combat.Best)
F.scene = nil
T.Farm.set(false)

-- 6) nada acerta: nao trava, avisa e pede a gravacao
d = arena("nada", { zone = {}, time = 60 })
check("nada acerta: explica o que mandar", #T.Combat.log >= 6 and S.hint ~= nil and string.find(S.hint, "Gravar", 1, true) ~= nil, tostring(S.hint) .. " | " .. d)
T.Farm.set(false)

-- 7) paginas da historia, com lenha mais perto
local function object(folder, name, objText, action, pos, holder)
    local part = newPart(name, pos, folder)
    local p = Instance.new("ProximityPrompt")
    p.Name, p.ObjectText, p.ActionText = holder or "StoryPrompt", objText, action
    p.Parent = part
    return p
end
local stories, world = Instance.new("Folder"), Instance.new("Folder")
stories.Name, stories.Parent = "StoryObjects", workspace
world.Name, world.Parent = "OpenWorld", workspace
object(world, "Stump", "Firewood", "Chop", Vector3.new(700, 3, 540), "WoodCut")
local pages, wrong = {}, 0
for i, pos in ipairs({ Vector3.new(500, 3, 560), Vector3.new(300, 3, 700), Vector3.new(100, 3, 480) }) do
    pages[object(stories, "C1_Pages_" .. i, "Torn Grimoire Page", "Collect", pos)] = true
end
local taken = 0
SIM.onPrompt = function(p)
    if (p.Parent.Position - root().Position).Magnitude > 10 then F.far = (F.far or 0) + 1; return end
    if pages[p] then
        pages[p] = nil
        p.Enabled = false
        taken += 1
        goal(taken < 3 and ("Collect the torn grimoire pages %d/3"):format(taken) or nil)
    elseif F.onPrompt then
        F.onPrompt(p)
    else
        wrong += 1
    end
end
for m in pairs(W.mobs) do W.mobs[m] = nil; m:Destroy() end
goal("Collect the torn grimoire pages 0/3")
T.Farm.set(true)
t0 = SIM.time
while taken < 3 and SIM.time - t0 < 60 do runSim(1) end
check("junta as paginas da historia", taken == 3 and wrong == 0, ("%d | erradas %d | %s | %s"):format(taken, wrong, S.status, tostring(S.hint)))
T.Farm.set(false)

-- 8) dois "Farmer": a bussola diz qual
local function talker(name, plate, pos)
    local m = newBody(name, pos, npcFolder, 100)
    local bb = Instance.new("BillboardGui")
    bb.Parent = m
    text(bb, "Nome", plate)
    local p = Instance.new("ProximityPrompt")
    p.Name, p.ActionText, p.ObjectText = "Interact", "Quest", plate
    p.Parent = m.PrimaryPart
    return p
end
local nearFarmer, rightFarmer = talker("Farmer Quest Giver", "Farmer", Vector3.new(120, 3, 520)), talker("Boar Quest Giver", "Farmer [Lv. 70]", Vector3.new(900, 3, 480))
local driver = talker("C1_Driver_1", "", Vector3.new(-700, 3, 300))
F.onPrompt = function(p)
    F.talked = p
    if p == F.want then goal(nil) end
end
local function talkTo(str, prompt)
    F.want, F.talked = prompt, nil
    goal(str, function() return prompt.Parent.Position end)
    runSim(1)
    T.Farm.set(true)
    t0 = SIM.time
    while quest.Visible and SIM.time - t0 < 90 do runSim(0.5) end
    T.Farm.set(false)
    return F.talked == prompt, ("%.0f s | %s | %s"):format(SIM.time - t0, S.status, tostring(S.hint))
end
local ok, why = talkTo("Talk to the Farmer", rightFarmer)
check("dois NPCs com o mesmo nome: a bussola decide", ok, why)
ok, why = talkTo("Speak with the missing merchant", driver)
check("NPC com outro nome: acha pela distancia da bussola", ok, why)
check("e vai direto, sem ficar rodando", tonumber(string.match(why, "^%d+")) < 45, why)
check("so interagiu de perto", not F.far, F.far)

-- 9) por nivel: pega a missao de nivel 60 longe, mata os 10 e repete
C.Farm.Mode, F.zone, F.dps, F.toggle = "Auto", nil, 0, true
goal(nil)
for i = 1, 10 do W.spawnMob("Bandit Elite", Vector3.new(-1300 + i * 12, 3, 400), 480) end
W.spawnMob("Bandit Mage", Vector3.new(20, 3, 20), 404)
local kinds = {}
F.onKill = function(name)
    kinds[name] = (kinds[name] or 0) + 1
    local q = W.quest
    if not q or q.kind ~= name then return end
    q.cur += 1
    show()
    if q.cur >= q.max then
        W.done = (W.done or 0) + 1
        W.last, W.quest = q, nil
        task.delay(1, show)
        banner.Visible = true
        task.delay(5, function() banner.Visible = false end)
    end
end
F.onPrompt = function(p)
    if not W.npcs[p] then wrong += 1; return end
    W.offer = W.npcs[p]
    dialog.Visible, nextBtn.Visible, acceptBtn.Visible = true, true, false
end
T.Farm.set(true)
t0 = SIM.time
while (W.done or 0) < 2 and SIM.time - t0 < 400 do runSim(1) end
runSim(3)
check("por nivel: completa e repete a missao do nivel 60", W.done == 2 and S.missions >= 2, ("%s | %s | %s"):format(tostring(W.done), S.status, tostring(S.hint)))
check("por nivel: so matou Bandit Elite", kinds["Bandit Elite"] >= 20 and not kinds["Bandit Mage"], kinds["Bandit Mage"])
T.Farm.set(false)

-- 10) relatorio e gravacao do ataque manual
local remote = Instance.new("RemoteEvent")
remote.Name, remote.Parent = "CombatEvent", service("ReplicatedStorage")
for i = 1, 300 do
    local r = Instance.new("RemoteEvent")
    r.Name, r.Parent = "Evento de enchimento numero " .. i .. string.rep("x", 60), service("ReplicatedStorage")
end
task.spawn(function() T.UI.controls["Gravar meu ataque"].MouseButton1Click:Fire() end)
runSim(1)
for _ = 1, 5 do
    W.method = "FireServer"
    W.namecall(remote, "M1", 2, { Target = W.mobs and "Rogue Mage", Pos = Vector3.new(1, 2, 3) })
    W.method = "GetFullName"
    W.namecall(remote)
end
runSim(13)
check("grava o pedido do ataque manual", clip and string.find(clip, '5x ReplicatedStorage.CombatEvent:FireServer', 1, true) and string.find(clip, '("M1", 2,', 1, true), clip and string.sub(clip, 1, 900))
check("relatorio do chat cabe numa mensagem", clip and #clip < 12200 and string.find(clip, "relatorio.txt", 1, true) ~= nil, clip and #clip)
check("arquivo leva tudo", #SIM.files["GrimoiresHub/relatorio.txt"] > #clip and string.find(SIM.files["GrimoiresHub/relatorio.txt"], "Capital Gatekeeper", 1, true) ~= nil)
W.method = "FireServer"
W.namecall(remote, "depois")
check("para de gravar no fim", #T.Spy.raw == 0)
S.unload()
runSim(1)
check("nenhum erro de script", #SIM.errors == 0 and #SIM.warns == 0, (SIM.errors[1] or SIM.warns[1]))

print(("%d de %d testes passaram"):format(passed, passed + failed))
if failed > 0 then error("testes falharam") end

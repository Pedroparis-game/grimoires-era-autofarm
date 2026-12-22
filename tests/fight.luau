---------------- testes da luta e das missoes com os nomes do relatorio da v3 ----------------
-- Pastas, placas, textos, atributos, distancias, o pedido Attack e a tecla que saca e guarda sao os medidos no jogo (PlaceVersion
-- 2762). O alcance do golpe, o dano recebido e o que derruba a leitura da arma sao inventados, um por caso, para exercitar o hub.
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
local F = { hp = 1700, points = 1000, zone = nil, dps = 0, hits = 0, down = 0, casts = 0, slots = 0 }
LocalPlayer:SetAttribute("MagicMastery", 31)
LocalPlayer:SetAttribute("MagicMasteryXP", 1000)
LocalPlayer:SetAttribute("CombatMastery", 1)
LocalPlayer:SetAttribute("CombatMasteryXP", 0)
local function wield(name) -- a mesma tecla saca e guarda
    F.slot = name
    local char = LocalPlayer.Character
    local tool = char:FindFirstChildOfClass("Tool")
    if tool then tool:Destroy() end
    char:SetAttribute("GrimoireOut", name == "Two" and not F.hidden and "Blade" or nil)
    LocalPlayer:SetAttribute("GESkillbarAberta", name == "Two")
    if name and not F.hidden then
        tool = Instance.new("Tool")
        tool.Name, tool.Parent = name == "Two" and "Blade Grimoire" or "Broadsword", char
    end
end
local cast
SIM.onKey = function(down, name)
    if not down then return end
    W.keys[name] = (W.keys[name] or 0) + 1
    if name == "One" or name == "Two" then
        F.slots += 1
        if not F.locked then wield(F.slot ~= name and name or nil) end
    end
    if name == "Z" or name == "X" then cast(name) end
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
        LocalPlayer:SetAttribute("MagicMasteryXP", F.points)
        d.at, d.mine = SIM.time, true
    end
    if d.hum.Health > 0 then return end
    W.mobs[m] = nil
    if F.onKill then F.onKill(m.Name, d.mine, m) end
    task.delay(4, function() m:Destroy(); if d.back ~= false then W.spawnMob(d.kind, d.home, d.hp) end end)
end
local function aimedMob(reach)
    local me = root()
    local best, bestD = nil, reach
    for m in pairs(W.mobs) do
        local d = me and (m.PrimaryPart.Position - me.Position).Magnitude
        if d and d < bestD then best, bestD = m, d end
    end
    if not best then return nil end
    local way = best.PrimaryPart.Position - me.Position
    return best, way, (me.CFrame.LookVector - way.Unit).Magnitude < 0.35
end
local function swing() -- o servidor decide quem apanha pela posicao e pela frente do personagem
    if F.slot ~= "Two" or F.scene and F.scene.Visible or F.last and SIM.time - F.last < 0.3 then return end
    F.last = SIM.time
    local best, way, aimed = aimedMob(9)
    if not best then return end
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
local cooldown = { Z = 10, X = 15 } -- medidos no video
local ready = {}
function cast(name)
    if F.slot ~= "Two" or SIM.time < (ready[name] or 0) then return end
    local best = aimedMob(25)
    if not best or F.zone and next(F.zone) == nil then return end
    ready[name] = SIM.time + cooldown[name]
    F.casts += 1
    hurt(best, 150, true)
end
local core = Instance.new("Folder")
core.Name, core.Parent = "Rep_Core", service("ReplicatedStorage")
local attack
do
    local remotes, combat = Instance.new("Folder"), Instance.new("Folder")
    remotes.Name, remotes.Parent = "Remotes", core
    combat.Name, combat.Parent = "Combat", remotes
    attack = Instance.new("RemoteEvent")
    attack.Name, attack.Parent = "Attack", combat
    INST[attack].extra.FireServer = function(_, ...)
        F.fired = (F.fired or 0) + 1
        if F.onSwing then F.onSwing() end
        F.args = math.max(F.args or 0, select("#", ...))
        if not F.deaf then swing() end
    end
end
SIM.onMouseDown = function(x, y)
    for _, g in ipairs(guiAt(x, y - 58)) do
        if g:IsA("GuiButton") then g.Activated:Fire(); return end
    end
    F.mouse = (F.mouse or 0) + 1
    swing()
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
    if F.hp <= 0 and F.mortal and human().Health > 0 then -- morreu: renasce longe, com a arma guardada
        F.hp, F.slot, F.deaths = 1700, nil, (F.deaths or 0) + 1
        human().Health = 0
    end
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

-- 0) o pedido da v6, com a config de fabrica: colado, so M1 sem parar, sem fugir; morreu, volta
local glued, slow, lastFire, fires, swings = 0, 0, nil, 0, 0
F.dps, F.mortal = 140, true
target = bossPos
F.onKill = function(name, mine)
    F.killed = name
    if mine then goal(nil) end
end
F.onSwing = function()
    swings += 1
    if (bossPos() - root().Position).Magnitude <= 3.5 then glued += 1 end
    if lastFire and SIM.time - lastFire < 5 then slow, fires = slow + SIM.time - lastFire, fires + 1 end
    lastFire = SIM.time
end
local fled, t0 = false, SIM.time
T.Farm.set(true)
while not F.killed and SIM.time - t0 < 400 do
    runSim(0.5)
    local st = S.status
    fled = fled or string.find(st, "ecupera", 1, true) ~= nil or string.find(st, "Fugindo", 1, true) ~= nil
end
check("morre, volta e termina de matar o boss", F.killed == "Rogue Mage" and F.deaths >= 2 and S.farming, ("%s mortes | %s | %.0f s | %s"):format(tostring(F.deaths), S.status, SIM.time - t0, tostring(S.hint)))
check("nunca recua por vida baixa", not fled)
check("colado: golpeia a ate 3,5 studs do mob", glued / swings > 0.95, glued .. "/" .. swings)
check("spam de M1: varios golpes por segundo", fires > 50 and slow / fires < 0.25, slow / math.max(fires, 1))
check("so M1: nenhuma skill", not W.keys.Z and not W.keys.X)
check("saca a arma uma vez por vida", F.slots == F.deaths + 1, F.slots .. " | " .. F.deaths)
T.Farm.set(false)
F.onSwing, F.mortal, F.killed, F.slots, F.hits, F.down, F.hp, lowest = nil, false, nil, 0, 0, 0, 1700, 1700
for m in pairs(W.mobs) do W.mobs[m] = nil; m:Destroy() end
boss = W.spawnMob("Rogue Mage", Vector3.new(700, 3, 560), 2924)
wield(nil)
runSim(4)
root().CFrame, W.moveTarget = CFrame.new(Vector3.new(0, 3, 0)), nil
goal("Defeat the Rogue Mage", bossPos)
runSim(1)

-- 1) as opcoes antigas continuam valendo: em cima, com skills e fugindo com 30% de vida
C.Move.FlyPosition, C.Combat.Skills, C.Safety.RestBelow, C.Combat.Interval = "Above", true, 30, 0.35
T.Combat.recalibrate()
-- a cena do relatorio: boss a uns 900 studs, vida so na barra, dano que obriga a fugir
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
fled, t0 = false, SIM.time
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
    F.zone, F.hidden, F.locked, F.deaf, F.dps, F.hp, F.hits, F.down = o.zone, o.hidden, o.locked, o.deaf, 0, 1700, 0, 0
    wield(o.armed and "Two" or nil)
    F.slots, F.casts, F.mouse, ready = 0, 0, 0, {}
    boss = W.spawnMob("Rogue Mage", Vector3.new(700, 3, 560), 50000)
    root().CFrame = CFrame.new(Vector3.new(690, 3, 560))
    goal("Defeat the Rogue Mage", bossPos)
    T.Combat.recalibrate()
    T.Combat.log, T.Combat.foreign, T.Combat.held, T.Combat.blind, T.Combat.hitAt, T.Combat.nextSkill = {}, 0, {}, 0, -99, {}
    C.Combat.Way = "Remote"
    runSim(1)
    T.Farm.set(true)
    runSim(o.time or 40)
    local detail = C.Combat.Best .. " | " .. F.hits .. " acertos | " .. F.slots .. " sacadas | " .. F.casts .. " skills | " .. table.concat(T.Combat.log, " ; ")
    return detail
end
local d = arena("lado", { zone = { Side = 1 } })
check("so acerta de lado: descobre", C.Combat.Best == "2/Side" and F.hits > 30, d)
d = arena("fraco", { zone = { Above = 0.2, Side = 1, Low = 0.3 } })
check("em cima erra muito: fica com a posicao que mais acerta", C.Combat.Best == "2/Side", d)
d = arena("igual", { zone = { Above = 0.9, Side = 1, Low = 0.9 } })
check("primeira posicao boa: nem testa as outras", #T.Combat.log == 1, d)
check("quase igual: fica em cima, olhando para baixo", C.Combat.Best == "2/Above", d)
-- a tecla do slot: a v4 sacava e guardava sem parar
d = arena("guardada", { time = 40 })
check("arma guardada: saca uma vez so e bate", F.slots == 1 and F.slot == "Two" and F.hits > 60, d)
check("usa as skills assim que recarregam", F.casts >= 6, d)
check("pedido de ataque do jogo, sem argumentos e sem mexer no mouse", F.fired > 0 and F.args == 0 and F.mouse == 0, F.args)
d = arena("armado", { armed = true, time = 20 })
check("arma ja na mao: nunca aperta a tecla", F.slots == 0 and F.hits > 25, d)
d = arena("espada", { time = 1 })
T.Farm.set(false)
wield("One")
F.slots = 0
T.Farm.set(true)
runSim(12)
check("espada na mao: troca para o grimorio", F.slots == 1 and F.slot == "Two" and F.hits > 10, F.slots)
d = arena("ilegivel", { hidden = true, time = 40 })
check("leitura da arma quebrada: os acertos mostram que ela esta na mao", F.slots <= 2 and F.hits > 30, d)
d = arena("ilegivel e nada acerta", { hidden = true, zone = {}, time = 60 })
check("sem leitura e sem acerto: nao fica sacando e guardando", F.slots <= 5, d)
d = arena("travada", { locked = true, time = 10 })
F.locked = nil
local before = F.hits
runSim(30)
check("tecla ignorada no comeco: tenta de novo e bate", before == 0 and F.slot == "Two" and F.hits > 10, d)
d = arena("surdo", { deaf = true, time = 60 })
check("pedido do jogo sem efeito: passa para o clique", C.Combat.Way == "Click" and F.hits > 30, d)

-- 3) outro jogador batendo no mesmo mob nao engana a medida
local ally = service("RunService").Heartbeat:Connect(function() if W.mobs[boss] and SIM.time % 0.5 < 0.034 then hurt(boss, 40, false) end end)
d = arena("ajuda", { zone = { Side = 1 }, time = 60 })
check("dano de outro jogador nao conta como acerto", C.Combat.Best == "2/Side" and string.find(d, "2/Above: %d+%.%d s no alcance, 0 acertos") ~= nil, d)
ally:Disconnect()

-- 4) painel do jogo cobrindo a tela toda
local cover = place(ui("Frame", main), 0, -58, 1280, 720)
cover.Active = true
d = arena("painel", { time = 10, deaf = true })
C.Combat.Way = "Click"
T.Combat.recalibrate()
runSim(10)
check("painel por cima da tela nao cala o ataque", F.hits > 10, d)
cover.Visible = false

-- 5) cena da historia no meio da luta
d = arena("cena", { time = 32 })
F.scene = place(ui("TextButton", main, "CUT  (SPACE)"), 900, 600, 120, 30)
F.scene.Activated:Connect(function() F.scenePresses = (F.scenePresses or 0) + 1; if F.scenePresses >= 3 then F.scene.Visible = false end end)
local best
best, before = C.Combat.Best, F.hits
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

-- 8b) "Protect the knights' supply wagon": a cena do relatorio da v4. O jogo da a posicao no atributo QuestAlvo; os mobs so
-- aparecem depois de falar com o cavaleiro e batem no jogador e na carroca.
for m in pairs(W.mobs) do W.mobs[m] = nil; m:Destroy() end
local wagon = Vector3.new(-600, 3, -20)
local aldric = object(stories, "C1_KnightAldric", "Knight Aldric", "Talk", wagon + Vector3.new(8, 0, 0))
local ally = W.spawnMob("Knight", wagon + Vector3.new(-6, 0, 4), 900)
local wave, slain, started = 0, 0, 0
local wagonHp = 1000
local function nextWave()
    wave += 1
    for i = 1, 4 do W.mobs[W.spawnMob("Bandit Raider", wagon + Vector3.new(i * 7 - 18, 0, 26), 300)].back = false end
end
F.onKill = function(name)
    if name ~= "Bandit Raider" then return end
    slain += 1
    if slain == 12 then
        LocalPlayer:SetAttribute("QuestAlvo", nil)
        goal(nil)
    elseif slain % 4 == 0 then
        task.delay(6, nextWave)
    end
end
F.onPrompt = function(p)
    if p ~= aldric then wrong += 1; return end
    started += 1
    p.Enabled = false
    task.delay(2, nextWave)
end
local siege = service("RunService").Heartbeat:Connect(function(dt)
    for m in pairs(W.mobs) do
        if m.Name == "Bandit Raider" and (m.PrimaryPart.Position - wagon).Magnitude < 40 then
            wagonHp -= 4 * dt
            LocalPlayer:SetAttribute("InCombat", true)
        end
    end
end)
wrong, F.dps, F.zone = 0, 20, nil
wield(nil)
F.slots, F.hits, F.casts = 0, 0, 0
C.Combat.Way = "Remote"
T.Combat.recalibrate()
LocalPlayer:SetAttribute("QuestAlvo", wagon)
LocalPlayer:SetAttribute("QuestAlvoNome", "Protect the knights' supply wagon")
LocalPlayer:SetAttribute("EscortReady", '{"Look":[-1,0,0.1],"Radius":36,"Name":"Knight Aldric","Pos":[-592,3,-20]}')
goal("Protect the knights' supply wagon", function() return wagon end)
runSim(1)
tr = T.Quest.readTracked()
check("proteger e uma missao de defesa", tr and tr.kind == "defend", tr and tr.kind)
check("posicao vem do atributo do jogo", T.Quest.target(tr) == wagon)
local escort = T.Quest.escort()
check("le quem se protege", escort and escort.name == "Knight Aldric" and escort.radius == 36 and escort.pos.X == -592)
T.Farm.set(true)
t0 = SIM.time
while quest.Visible and SIM.time - t0 < 240 do runSim(1) end
check("defende a carroca ate o fim", slain == 12 and started == 1, ("%.0f s | %d abates | %d inicios | %s | %s"):format(SIM.time - t0, slain, started, S.status, tostring(S.hint)))
check("na defesa: arma sacada uma vez, bate e usa skill", F.slots == 1 and F.hits > 20 and F.casts > 0, ("%d sacadas | %d acertos | %d skills"):format(F.slots, F.hits, F.casts))
check("nao bate no cavaleiro protegido", W.mobs[ally] and W.mobs[ally].hum.Health == 900, W.mobs[ally] and W.mobs[ally].hum.Health)
check("a carroca aguenta", wagonHp > 300, wagonHp)
check("so falou com quem comeca a defesa", wrong == 0, wrong)
T.Farm.set(false)
siege:Disconnect()
for m in pairs(W.mobs) do W.mobs[m] = nil; m:Destroy() end
LocalPlayer:SetAttribute("InCombat", false)
LocalPlayer:SetAttribute("EscortReady", nil)

-- texto da etapa traduzido e atributo em ingles: vale se a bussola concordar; atributo velho nao vale
root().CFrame = CFrame.new(Vector3.new(0, 3, 0))
LocalPlayer:SetAttribute("QuestAlvo", "-600, 3, -20")
goal("Proteja a carroça dos cavaleiros", function() return wagon end)
runSim(1)
check("texto traduzido: a bussola confirma a posicao", T.Quest.target(T.Quest.readTracked()) ~= nil)
goal("Defeat the Rogue Mage", function() return Vector3.new(0, 3, 100) end)
runSim(1)
check("posicao de outra etapa nao engana", T.Quest.target(T.Quest.readTracked()) == nil)
goal(nil)
LocalPlayer:SetAttribute("QuestAlvo", nil)

-- 8c) sem missao na tela e apanhando: revida so de quem esta em cima
runSim(2)
root().CFrame, W.moveTarget = CFrame.new(Vector3.new(0, 3, 0)), nil
F.hits = 0
local close = W.spawnMob("Bandit Mage", Vector3.new(12, 3, 0), 200)
W.mobs[close].back = false
local far = W.spawnMob("Bandit Mage", Vector3.new(150, 3, 0), 200)
T.Farm.set(true)
runSim(5)
check("sem missao e sem briga: nao ataca ninguem", F.hits == 0 and S.status == "Esperando você", S.status)
LocalPlayer:SetAttribute("InCombat", true)
runSim(12)
check("sem missao e apanhando: revida", W.mobs[close] == nil and W.mobs[far] and W.mobs[far].hum.Health == 200, F.hits .. " | " .. S.status)
LocalPlayer:SetAttribute("InCombat", false)
T.Farm.set(false)
for m in pairs(W.mobs) do W.mobs[m] = nil; m:Destroy() end

-- 8d) teleporte: mob, NPC e ponto da missao, sem passar pelo caminho
local function restart(pos)
    T.Farm.set(false)
    for m in pairs(W.mobs) do W.mobs[m] = nil; m:Destroy() end
    W.pull, F.zone, F.dps, F.hits, F.killed = nil, nil, 0, 0, nil
    T.Move.jump, T.Move.misses, T.Move.noTpUntil, T.Move.slow, T.Move.jumps, T.Move.pulled = nil, 0, 0, 1, 0, 0
    C.Move.Mode, C.Move.FlyPosition, C.Combat.Skills, C.Safety.RestBelow, C.Combat.Interval, C.Combat.Way = "Teleport", "Glue", false, 0, 0.15, "Remote"
    T.Combat.recalibrate()
    root().CFrame, W.moveTarget = CFrame.new(pos), nil
end
local function hunt(hp)
    boss = W.spawnMob("Rogue Mage", Vector3.new(700, 3, 560), hp)
    W.mobs[boss].back = false
    F.onKill = function(name) F.killed = name; goal(nil) end
    goal("Defeat the Rogue Mage", bossPos)
    runSim(1)
    T.Farm.set(true)
end
restart(Vector3.new(0, 3, 0))
local halfway = 0
local watch = service("RunService").Heartbeat:Connect(function()
    local p = root() and root().Position
    if p and (p - Vector3.new(0, 3, 0)).Magnitude > 60 and (p - Vector3.new(700, 3, 560)).Magnitude > 60 then halfway += 1 end
end)
hunt(2924)
runSim(4)
check("teleporte: em 4 s ja esta batendo no boss a 900 studs", F.hits > 3 and halfway == 0, ("%d acertos | %d quadros no caminho | %s | %s"):format(F.hits, halfway, S.status, tostring(S.hint)))
check("teleporte: continua colado", (bossPos() - root().Position).Magnitude <= 3.5, (bossPos() - root().Position).Magnitude)
human().Health = 0
F.slot, F.hits = nil, 0
runSim(9)
check("teleporte: morreu, renasce e volta na hora", F.hits > 3 and (bossPos() - root().Position).Magnitude <= 3.5, F.hits .. " | " .. S.status)
watch:Disconnect()

restart(Vector3.new(0, 3, 0))
F.onPrompt = function(p)
    F.talked = p
    if p == F.want then goal(nil) end
end
ok, why = talkTo("Talk to the Farmer", rightFarmer)
check("teleporte: vai ate o NPC da missao", ok and tonumber(string.match(why, "^%d+")) < 12, why)
restart(Vector3.new(0, 3, 0))
LocalPlayer:SetAttribute("QuestAlvo", Vector3.new(-400, 3, 900))
LocalPlayer:SetAttribute("QuestAlvoNome", "Reach the old bridge")
goal("Reach the old bridge", function() return Vector3.new(-400, 3, 900) end)
runSim(1)
T.Farm.set(true)
runSim(3)
check("teleporte: vai ate o ponto da missao", (root().Position - Vector3.new(-400, 3, 900)).Magnitude < 14, (root().Position - Vector3.new(-400, 3, 900)).Magnitude .. " | " .. S.status)
LocalPlayer:SetAttribute("QuestAlvo", nil)
goal(nil)
runSim(2)

-- o servidor desfaz o salto na hora: segue voando e, depois de tres, fica em Voar
restart(Vector3.new(0, 3, 0))
local undo = service("RunService").Heartbeat:Connect(function()
    local p = root() and root().Position
    if p and F.was and (p - F.was).Magnitude > 60 then root().CFrame = CFrame.new(F.was); F.undone = (F.undone or 0) + 1 end
    F.was = root() and root().Position
end)
F.was = nil
hunt(600)
t0 = SIM.time
while not F.killed and SIM.time - t0 < 60 do runSim(1) end
check("salto desfeito: chega voando e mata", F.killed ~= nil and F.undone == 1 and T.Move.pulled == 1, ("%s | %s desfeitos | %d percebidos | %s"):format(tostring(F.killed), tostring(F.undone), T.Move.pulled, S.status))
for i = 1, 2 do
    F.was, F.killed = nil, nil
    T.Farm.set(false)
    root().CFrame, T.Move.noTpUntil = CFrame.new(Vector3.new(0, 3, 0)), 0
    hunt(300)
    t0 = SIM.time
    while not F.killed and SIM.time - t0 < 60 do runSim(1) end
end
check("tres saltos desfeitos: fica em Voar", C.Move.Mode == "Fly" and F.killed ~= nil, C.Move.Mode .. " | " .. T.Move.pulled)
undo:Disconnect()
F.was = nil

-- o servidor so desfaz um segundo e meio depois
restart(Vector3.new(0, 3, 0))
hunt(50000)
runSim(1.5)
root().CFrame = CFrame.new(Vector3.new(0, 3, 0))
runSim(1)
check("salto desfeito mais tarde tambem e percebido", T.Move.pulled == 1, T.Move.pulled .. " | " .. S.status)
runSim(20)
check("e volta a bater", (bossPos() - root().Position).Magnitude <= 3.5, S.status)
restart(Vector3.new(0, 3, 0))
goal(nil)

-- 9) por nivel, teleportando: pega a missao de nivel 60 longe, mata os 10 e repete
C.Farm.Mode, F.zone, F.dps = "Auto", nil, 0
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

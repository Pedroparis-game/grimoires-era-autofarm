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
    local best, bestD = nil, math.huge
    for m in pairs(W.mobs) do -- quem esta na frente apanha primeiro; sem ninguem na frente, o mais perto
        local to = me and m.PrimaryPart.Position - me.Position
        local d = to and to.Magnitude
        if d and d < reach then
            if (me.CFrame.LookVector - to.Unit).Magnitude >= 0.35 then d += reach end
            if d < bestD then best, bestD = m, d end
        end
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
    local zone = way.Y < -7 and F.zone and F.zone.High and "High" or way.Y < -4 and "Above" or way.Y < -2 and "Low" or way.Y > 4 and "Under" or "Side"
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
W.onAttack = function(...)
    F.fired = (F.fired or 0) + 1
    if F.onSwing then F.onSwing() end
    F.args = math.max(F.args or 0, select("#", ...))
    if not F.deaf then swing() end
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
        local to = m.PrimaryPart.Position - me.Position
        if to.Magnitude < 25 and not (F.safe and F.safe(to)) then near = true end
        if d.at and SIM.time - d.at > 8 then d.hum.Health = math.min(d.hp, d.hum.Health + d.hp * 0.01 * dt) end
    end
    F.hp = math.clamp(F.hp + (near and -F.dps or 60) * dt, 0, 1700)
    if F.hp <= 0 and F.mortal and human().Health > 0 then -- morreu: renasce longe, com a arma guardada
        F.hp, F.slot, F.deaths = 1700, nil, (F.deaths or 0) + 1
        human().Health = 0
    end
    lowest = math.min(lowest, F.hp)
    health.Text = F.hp >= 1000 and not F.fine and ("%.1fk / 1.7k"):format(F.hp / 1000) or ("%d / 1.7k"):format(F.hp)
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
C.Farm.Mode = "Current"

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
T.Combat.guardAt = 1e9 -- a busca da posicao onde apanha menos tem os proprios testes mais abaixo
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
S.bossKill, S.bossFight = nil, nil -- a proxima parte comeca longe daqui, sem esperar bau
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
T.Combat.guardAt = 1e9
-- a cena do relatorio: boss a uns 900 studs, vida so na barra, dano que obriga a fugir
F.dps = 75
target = bossPos
F.onKill = function(name, mine)
    F.killed = name
    if mine then goal(nil) end
end
T.Farm.set(true)
runSim(4)
check("vai direto ate o boss da missao", S.status == "Indo até Rogue Mage" or S.status == "Lutando com Rogue Mage", S.status .. " | " .. tostring(S.hint))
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
    C.Combat.Way, C.Farm.FreeMouse = "Remote", o.mouse ~= true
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
d = arena("surdo com o mouse livre", { deaf = true, time = 60 })
check("pedido do jogo sem efeito e mouse livre: nunca clica, so avisa", F.mouse == 0 and F.hits == 0 and S.hint ~= nil and string.find(S.hint, "Gravar", 1, true) ~= nil, tostring(S.hint))
d = arena("surdo", { deaf = true, mouse = true, time = 60 })
check("pedido do jogo sem efeito: passa para o clique", C.Combat.Way == "Click" and F.hits > 30, d)

-- 2b) apanhando demais: procura uma posicao que acerte levando menos dano, sem parar de bater. O alcance dos golpes aqui e inventado.
local function brawl(zone, safe, time)
    F.safe, F.fine = safe, true
    local C1, C2 = C.Combat.Skills, C.Safety.RestBelow
    C.Combat.Skills, C.Safety.RestBelow, C.Move.FlyPosition = false, 0, "Side"
    arena("briga", { zone = zone, time = 10 })
    F.dps, F.hits, F.hp = 45, 0, 1700
    local gap, quiet, was = 0, 0, 0
    for _ = 1, (time or 50) * 2 do
        runSim(0.5)
        quiet = F.hits == was and quiet + 0.5 or 0
        gap, was = math.max(gap, quiet), F.hits
    end
    C.Combat.Skills, C.Safety.RestBelow = C1, C2
    return gap, C.Combat.Best .. " | vida " .. F.hp .. " | " .. table.concat(T.Combat.log, " ; ")
end
local below = function(to) return to.Y > 4 end
local gap
gap, d = brawl({ Side = 1, Under = 1 }, below)
check("apanha demais: passa a bater por baixo do mob", C.Combat.Best == "2/Deep" and math.abs(bossPos().Y - root().Position.Y - 8) < 1.2 and F.hits > 60 and gap <= 3, gap .. " | " .. d)
check("por baixo: olha para cima e para de perder vida", root().CFrame.LookVector.Y > 0.9 and F.hp > 1500 and not string.find(S.status, "ecupera", 1, true), F.hp)
check("a tela e o relatorio dizem os acertos e o dano", string.find(H.Report(), "2/Side: %d+%.%d s no alcance, %d+ acertos, perdeu %d+%% da vida por minuto") ~= nil and string.find(H.Report(), "na posicao atual perde 0% da vida por minuto", 1, true) ~= nil)
local part = LocalPlayer.Character:FindFirstChildWhichIsA("BasePart")
T.Farm.set(false)
runSim(0.1)
check("parou dentro do chao: ainda sem colisao, subindo", root().Position.Y < 0 and T.Move.sunk ~= nil and not part.CanCollide, root().Position.Y)
runSim(2)
check("sobe ate a superficie e so la solta", root().Position.Y >= 2.9 and T.Move.sunk == nil and part.CanCollide, root().Position.Y)
T.Farm.set(true)
runSim(3)
local deep = root().Position.Y
T.Farm.set(false)
local startX, moved, slid = root().Position.X, nil, 0
task.spawn(function() moved = T.Move.to(Vector3.new(760, 3, 560), 3, function()
    if root().Position.Y < 0 then slid = math.max(slid, math.abs(root().Position.X - startX)) end
    return true
end) end)
runSim(4)
check("ir para outro lugar: sai do chao antes", deep < -3 and moved and slid < 3 and root().Position.Y >= 2.5, deep .. " " .. slid .. " " .. root().Position.Y)
T.Farm.set(true)
runSim(3)
W.mobs[boss] = nil
boss:Destroy() -- o mob some com ele embaixo
runSim(3)
check("o mob sumiu: volta para a superficie sem cair", root().Position.Y >= 2.5, root().Position.Y)
gap, d = brawl({ Side = 1, High = 1 }, function(to) return to.Y < -7 end)
check("por baixo nao acerta: tenta a proxima e fica no alto", C.Combat.Best == "2/High" and F.hp > 1500, d)
gap, d = brawl({ Side = 1, Under = 1, High = 1, Above = 1, Low = 1 }, nil, 75)
check("apanha igual em todas: continua batendo e nao recua", F.hits > 100 and T.Combat.calibrated and T.Combat.guard == nil and not string.find(S.status, "ecupera", 1, true), d)
T.Farm.set(false)
C.Move.FlyPosition = "Under"
T.Combat.recalibrate()
check("da para escolher Por baixo", T.Combat.setup() == "2/Deep")
C.Move.FlyPosition, F.safe, F.fine, F.dps = "Above", nil, nil, 0
runSim(2)
-- o mais isolado primeiro
for m in pairs(W.mobs) do W.mobs[m] = nil; m:Destroy() end
runSim(5)
for m in pairs(W.mobs) do W.mobs[m] = nil; m:Destroy() end
for i = 1, 4 do W.spawnMob("Ogre", root().Position + Vector3.new(30 + i * 3, 0, 0), 100) end
local alone = W.spawnMob("Ogre", root().Position + Vector3.new(0, 0, 55), 100)
runSim(0.5)
local list = T.World.mobs({ "Ogre" }, root().Position, math.huge)
check("comeca pelo mob isolado, nao pelo do meio do grupo", #list == 5 and list[1].model ~= alone and T.World.calm(list).model == alone, #list)
-- mortes no relatorio
F.dps, F.mortal, T.Combat.guardAt = 400, true, 1e9
S.bossKill, S.bossFight, C.Safety.RestBelow = nil, nil, 0
C.Farm.Mode, C.Farm.Mobs = "Mobs", { Ogre = true }
local fell = T.Combat.deaths
T.Farm.set(true)
for _ = 1, 40 do if T.Combat.deaths == fell then runSim(0.5) end end
check("relatorio da morte: quem estava perto, posicao e a vida antes", T.Combat.deaths == fell + 1 and string.find(H.Report(), "morreu: Lutando com Ogre | posicao 2/%a+ | a 30 studs: %d Ogre | vida a cada meio segundo: %d+%%") ~= nil, tostring(T.Combat.deathLog[#T.Combat.deathLog]))
T.Farm.set(false)
C.Farm.Mode, C.Farm.Mobs, F.dps, F.mortal, C.Safety.RestBelow = "Current", {}, 0, false, 30
runSim(4)

-- 3) outro jogador batendo no mesmo mob nao engana a medida
local ally = service("RunService").Heartbeat:Connect(function() if W.mobs[boss] and SIM.time % 0.5 < 0.034 then hurt(boss, 40, false) end end)
d = arena("ajuda", { zone = { Side = 1 }, time = 60 })
check("dano de outro jogador nao conta como acerto", C.Combat.Best == "2/Side" and string.find(d, "2/Above: %d+%.%d s no alcance, 0 acertos") ~= nil, d)
ally:Disconnect()

-- 4) painel do jogo cobrindo a tela toda
local cover = place(ui("Frame", main), 0, -58, 1280, 720)
cover.Active = true
d = arena("painel", { time = 10, deaf = true, mouse = true })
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

-- 8d) voo rapido ate o mob, o NPC e o ponto da missao, e o que o servidor faz com ele
local function restart(pos)
    T.Farm.set(false)
    for m in pairs(W.mobs) do W.mobs[m] = nil; m:Destroy() end
    F.zone, F.dps, F.hits, F.killed, F.mouse = nil, 0, 0, nil, 0
    T.Move.slow, T.Move.pulls, T.Move.pullCount, S.bossKill, S.bossFight = 1, {}, 0, nil, nil
    C.Move.FlySpeed, C.Move.FlyPosition, C.Combat.Skills, C.Safety.RestBelow, C.Combat.Interval = 300, "Glue", false, 0, 0.15
    C.Move.UseBroom = false -- daqui para baixo so o voo do script; a vassoura tem o proprio arquivo de testes
    C.Combat.Way, C.Farm.FreeMouse = "Remote", true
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
hunt(50000)
runSim(6)
check("voo rapido: em 6 s ja bate no boss a 900 studs, colado", F.hits > 3 and (bossPos() - root().Position).Magnitude <= 3.5, F.hits .. " | " .. S.status)
human().Health = 0
F.slot, F.hits = nil, 0
runSim(12)
check("voo rapido: morreu, renasce e volta", F.hits > 3 and (bossPos() - root().Position).Magnitude <= 3.5, F.hits .. " | " .. S.status)
check("nada disso mexe no mouse", F.mouse == 0)
-- o servidor so aceita ate 12 studs entre duas conferencias, dez por segundo: o hub desacelera ate caber, sem largar o voo
restart(Vector3.new(0, 3, 0))
local seen, seenAt
local judge = service("RunService").Heartbeat:Connect(function()
    local r = root()
    if not r then return end
    if not seenAt or SIM.time - seenAt >= 0.1 then
        if seen and (r.Position - seen).Magnitude > 14 then r.CFrame = CFrame.new(seen); F.backs = (F.backs or 0) + 1 end
        seen, seenAt = r.Position, SIM.time
    end
end)
hunt(3000)
t0 = SIM.time
while not F.killed and SIM.time - t0 < 120 do runSim(1) end
check("servidor segura a velocidade: desacelera e chega voando", F.killed ~= nil and T.Move.slow < 1, ("%.2f | %d puxoes | %s"):format(T.Move.slow, T.Move.pullCount, S.status))
judge:Disconnect()

restart(Vector3.new(0, 3, 0))
F.onPrompt = function(p)
    F.talked = p
    if p == F.want then goal(nil) end
end
ok, why = talkTo("Talk to the Farmer", rightFarmer)
check("voo rapido: vai ate o NPC da missao", ok and tonumber(string.match(why, "^%d+")) < 16, why)
restart(Vector3.new(0, 3, 0))
LocalPlayer:SetAttribute("QuestAlvo", Vector3.new(-400, 3, 900))
LocalPlayer:SetAttribute("QuestAlvoNome", "Reach the old bridge")
goal("Reach the old bridge", function() return Vector3.new(-400, 3, 900) end)
runSim(1)
T.Farm.set(true)
runSim(6)
check("voo rapido: vai ate o ponto da missao", (root().Position - Vector3.new(-400, 3, 900)).Magnitude < 16, (root().Position - Vector3.new(-400, 3, 900)).Magnitude .. " | " .. S.status)
LocalPlayer:SetAttribute("QuestAlvo", nil)
goal(nil)
runSim(2)

-- 8e) so o que e da missao: a guia do jogo diz o mob, e nada em volta e tocado
restart(Vector3.new(690, 3, 560))
local touched = {}
F.onPrompt = function(p) table.insert(touched, p.ObjectText) end
object(stories, "Lost_Lantern", "Lost Lantern", "Take", Vector3.new(706, 3, 560))
object(world, "Camp", "Campfire", "Cook", Vector3.new(703, 3, 556), "CraftStation")
local shopFolder = Instance.new("Folder")
shopFolder.Name, shopFolder.Parent = "Sellers", workspace
object(shopFolder, "Item Seller", "Item Seller", "Talk", Vector3.new(698, 3, 566))
local chest = object(workspace, "Chest", "Treasure Chest", "Open", Vector3.new(702, 3, 562))
local wizard, bystander = W.spawnMob("Water Wizard", Vector3.new(730, 3, 560), 200), W.spawnMob("Bandit Mage", Vector3.new(697, 3, 560), 404)
W.mobs[wizard].back = false
F.onKill = function(name) F.killed = name; goal("Investigate the ruined tower") end
LocalPlayer:SetAttribute("QuestGuide", "Mob:Water Wizard")
LocalPlayer:SetAttribute("QuestAlvoNome", "Recover the stolen water stones")
goal("Recover the stolen water stones", function() return Vector3.new(720, 3, 560) end)
runSim(1)
T.Farm.set(true)
t0 = SIM.time
while not F.killed and SIM.time - t0 < 30 do runSim(0.5) end
check("a guia do jogo diz qual mob matar", F.killed == "Water Wizard" and W.mobs[bystander] and W.mobs[bystander].hum.Health == 404, tostring(F.killed) .. " | " .. S.status)
LocalPlayer:SetAttribute("QuestGuide", nil)
T.Farm.set(false)
W.mobs[bystander] = nil
bystander:Destroy()
goal("Investigate the ruined tower", function() return Vector3.new(700, 3, 560) end)
runSim(1)
T.Farm.set(true)
runSim(15)
check("so interage com o objeto da missao: nem fogueira, nem vendedor", table.find(touched, "Lost Lantern") ~= nil and not table.find(touched, "Campfire") and not table.find(touched, "Item Seller"), table.concat(touched, ", "))
check("nao abre bau solto", not table.find(touched, "Treasure Chest"), table.concat(touched, ", "))
local fly, lift = place(ui("TextButton", main, "JUMP  (SPACE)"), 900, 600, 120, 30), place(ui("TextButton", main, "LIFT  (SPACE)"), 1040, 600, 120, 30)
local flew, lifted = 0, 0
fly.Activated:Connect(function() flew += 1 end)
lift.Activated:Connect(function() lifted += 1; if lifted >= 3 then lift.Visible = false end end)
runSim(20)
check("botao de espaco da etapa e apertado; o de movimento, nunca", lifted >= 3 and flew == 0, lifted .. " | " .. flew)
goal("Defeat the Rogue Mage", function() return Vector3.new(700, 3, 560) end)
runSim(2)
T.Quest.talkedAt, lift.Visible, lifted = nil, true, 0
runSim(6)
check("etapa de matar: nenhum botao de espaco", lifted == 0 and flew == 0, lifted .. " | " .. flew)
fly:Destroy()
lift:Destroy()
chest.Enabled = false

-- 8f) skill mira no mob sem mexer no mouse: o servidor pergunta a posicao por RemoteFunction
restart(Vector3.new(690, 3, 560))
local mouse = Vector3.new(-5, 0, 9)
local rf = Instance.new("RemoteFunction")
rf.Name, rf.Parent = "MousePosition", W.attack.Parent.Parent
local answer = function() return mouse, "extra" end
rf.OnClientInvoke = answer
getcallbackvalue = function(o, name) return o[name] end
hunt(50000)
local aimed, tail
cast = function()
    local pos, more = rf.OnClientInvoke()
    aimed, tail = pos, more
end
C.Combat.Skills = true
T.Combat.nextSkill = {}
runSim(4)
check("skill: a resposta do jogo aponta para o mob", aimed and (aimed - bossPos()).Magnitude < 1 and tail == "extra", aimed and (aimed - bossPos()).Magnitude)
T.Farm.set(false)
runSim(3)
check("fora da luta vale o mouse do jogador", rf.OnClientInvoke() == mouse)
T.Combat.unhookAim()
check("ao encerrar devolve a funcao do jogo", rf.OnClientInvoke == answer)
C.Combat.Skills = false
restart(Vector3.new(0, 3, 0))
goal(nil)

-- 9) por nivel: pega a missao de nivel 60 longe, mata os 10 e repete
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

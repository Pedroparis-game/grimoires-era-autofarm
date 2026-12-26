---------------- testes do revide: bater em quem bateu, player ou NPC ----------------
-- MEDIDO: o personagem do Pedro tem os atributos M1Combo e LastSkillName, e os mobs ficam em Workspace.Npcs. Inventados: que esses atributos mudem
-- tambem no personagem dos outros players, a marca com o nome de quem bateu, vida, dano, ritmo dos golpes e distancias.
local passed, failed = 0, 0
local function check(name, ok, detail)
    if ok then passed += 1 else
        failed += 1
        print(("FALHOU: %s%s"):format(name, detail ~= nil and "  -> " .. tostring(detail) or ""))
    end
end
print = realPrint
for m in pairs(W.mobs) do W.mobs[m] = nil; m:Destroy() end
otherBody:Destroy()
LocalPlayer:SetAttribute("PlayerLevel", 2141)

-- outro player, com o personagem fora da pasta de mobs
local R = { n = 0 }
local function rival(name, pos)
    R.n += 1
    local p = Instance.new("Player")
    p.Name, p.Parent = name, Players
    local body, hum = newBody(name, pos, workspace, 100)
    body:SetAttribute("M1Combo", 0)
    owners[body] = p
    return { player = p, model = body, hum = hum, root = body.PrimaryPart, kind = "player" }
end
-- quem bate no personagem: every segundos, ate reach studs; mark: o jogo escreve o nome dele no Humanoid
local hitters = {}
local function face(h) local a, b = h.root.Position, root().Position; h.root.CFrame = CFrame.lookAt(a, Vector3.new(b.X, a.Y, b.Z + 0.01)) end
service("RunService").Heartbeat:Connect(function()
    if not root() or human().Health <= 0 then return end
    for h in pairs(hitters) do
        if h.hum.Health > 0 and h.root.Parent and (h.left == nil or h.left > 0) and SIM.time >= (h.at or 0) and (h.root.Position - root().Position).Magnitude < (h.reach or 12) then
            h.at = SIM.time + (h.every or 0.8)
            h.left = h.left and h.left - 1
            face(h)
            if not h.quiet then h.model:SetAttribute("M1Combo", (h.model:GetAttribute("M1Combo") or 0) % 4 + 1) end
            human().Health -= h.dmg or 3
            if h.mark then
                local v = Instance.new("StringValue")
                v.Name, v.Value = "HitBy", h.model.Name
                v.Parent = human()
                task.delay(0.3, function() v:Destroy() end)
            end
        end
    end
end)
local D = { killed = {} }
W.damage = function(m)
    local d = W.mobs[m]
    d.hum.Health = math.max(0, d.hum.Health - 10)
    D.last = m.Name
    if d.hum.Health > 0 then return end
    W.mobs[m] = nil
    D.killed[d.kind] = (D.killed[d.kind] or 0) + 1
    if W.quest and W.quest.kind == d.kind then W.quest.cur = math.min(W.quest.max - 1, W.quest.cur + 1); show() end
    task.delay(2, function() m:Destroy() end)
end
local rivals = {}
W.onAttack = function()
    W.swing()
    local me = root()
    if not me or SIM.time - (D.pvpAt or 0) < 0.2 then return end
    local center = me.Position + me.CFrame.LookVector * 4
    for r in pairs(rivals) do
        if r.root.Parent and (r.root.Position - center).Magnitude < 6 then
            D.pvpAt, r.swings = SIM.time, (r.swings or 0) + 1
            if not r.safe then r.hum.Health = math.max(0, r.hum.Health - 10) end
        end
    end
end
local function until_(limit, fn)
    local t = SIM.time
    while not fn() and SIM.time - t < limit do runSim(0.25) end
    return fn(), SIM.time - t
end

SCRIPT()
runSim(1)
local H = genv.__GrimoiresHub
local T, C, S = H._test, H.Config, H.State
local Foe = T.Foe
C.Safety.AntiAfk, C.Prize.Auto, C.Codes.Auto, C.Farm.BossChests = false, false, false, false
C.Farm.Mode, C.Move.FlySpeed, C.Farm.Stuck = "Current", 40, "Stay"
W.broomSpeed = 40 -- devagar, para os golpes do caminho alcancarem
W.mobDps = 0
local camp = Vector3.new(500, 3, 0)
local function scene(at)
    T.Farm.set(false)
    if T.Move.goal then T.Move.stop() end
    runSim(2)
    for m in pairs(W.mobs) do W.mobs[m] = nil; m:Destroy() end
    for r in pairs(rivals) do rivals[r] = nil; r.model:Destroy() end
    table.clear(hitters)
    table.clear(Foe.skip)
    table.clear(Foe.log)
    D.killed, D.last, S.skipMob, S.quest, Foe.list, Foe.swings, Foe.at = {}, nil, {}, nil, {}, 0, -99
    human().Health = 100
    root().CFrame, W.moveTarget = CFrame.new(at), nil
    W.quest = nil
    show()
end
local function mob(kind, pos, hp, o)
    local m = W.spawnMob(kind, pos, hp or 60)
    if o then
        o.model, o.hum, o.root = m, m:FindFirstChildOfClass("Humanoid"), m.PrimaryPart
        hitters[o] = true
    end
    return m
end
local function log() return S.status .. " | " .. table.concat(Foe.log, " // ") .. " | vida " .. math.floor(human() and human().Health or 0) end

-- 1) apanhou de um mob fora da missao no meio da viagem: mata so ele e chega na missao
scene(Vector3.new(0, 3, 0))
for i = 1, 3 do mob("Gale Deserter", camp + Vector3.new(i * 12, 0, 0)) end
W.setQuest("Gale Deserter", "Gale Deserters", 50)
T.Farm.set(true)
until_(20, function() return root().Position.X > 150 end)
mob("Road Bandit", Vector3.new(root().Position.X + 25, 3, 0), 60, { reach = 60, dmg = 2 })
local calm = mob("Calm Boar", Vector3.new(root().Position.X + 34, 3, 12), 60) -- perto, mas nunca bate
calm.PrimaryPart.CFrame = CFrame.lookAt(calm.PrimaryPart.Position, calm.PrimaryPart.Position + Vector3.new(1, 0, 0))
local ok, took = until_(25, function() return D.killed["Road Bandit"] == 1 end)
check("viagem: revida no mob que bateu", ok and D.killed["Gale Deserter"] == nil, took .. " " .. log())
ok = until_(30, function() return (D.killed["Gale Deserter"] or 0) >= 1 end)
check("viagem: depois segue para a missao", ok, log())
check("quem so estava perto nao apanha", calm:FindFirstChildOfClass("Humanoid").Health == 60, log())
check("relatorio: quem bateu e como soube", string.find(H.Report(), "revidou: Road Bandit (mob)", 1, true) ~= nil and string.find(H.Report(), "golpe visto", 1, true) ~= nil, string.match(H.Report(), "Revide:[^\n]+\n[^\n]+"))

-- 2) player do lado enquanto um mob bate: nunca vira alvo, mesmo golpeando o ar
scene(camp)
mob("Gale Deserter", camp + Vector3.new(8, 0, 0), 400, { dmg = 2 })
W.setQuest("Gale Deserter", "Gale Deserters", 50)
local friend = rival("Friend", camp + Vector3.new(0, 0, 10))
rivals[friend] = true
face(friend)
T.Farm.set(true)
for i = 1, 20 do friend.model:SetAttribute("M1Combo", i % 4 + 1); runSim(0.5) end
check("player que nao bateu nele nao apanha", friend.hum.Health == 100 and not friend.swings and not Foe.list[friend.model], log())

-- 3) player bate duas vezes, sem mob por perto: revida, vence e volta para a missao
scene(Vector3.new(0, 3, 0))
mob("Gale Deserter", camp, 60)
W.setQuest("Gale Deserter", "Gale Deserters", 50)
local killer = rival("Killer", Vector3.new(200, 3, 10))
killer.reach, killer.left = 60, 1
hitters[killer], rivals[killer] = true, true
T.Farm.set(true)
until_(20, function() return killer.left == 0 end)
runSim(1.5)
check("um golpe so de player: ainda nao revida", killer.hum.Health == 100, log())
killer.left = nil
killer.root.CFrame = CFrame.new(root().Position + Vector3.new(20, 0, 0))
ok, took = until_(25, function() return killer.hum.Health <= 0 end)
check("player bateu de novo: revida", ok, took .. " " .. log())
ok = until_(30, function() return D.killed["Gale Deserter"] == 1 end)
check("e volta para a missao", ok and string.find(table.concat(Foe.log), "Killer (player)", 1, true) ~= nil and string.find(table.concat(Foe.log), "derrotado", 1, true) ~= nil, log())

-- 4) no meio da luta com mob, um player marcado pelo jogo: vem na hora e depois termina o mob
scene(camp)
local tough = mob("Gale Deserter", camp + Vector3.new(8, 0, 0), 900, { dmg = 1 })
W.setQuest("Gale Deserter", "Gale Deserters", 50)
T.Farm.set(true)
runSim(4)
local marked = rival("Marked", camp + Vector3.new(0, 0, 14))
marked.mark, marked.reach, marked.quiet = true, 40, true
hitters[marked], rivals[marked] = true, true
ok, took = until_(20, function() return marked.hum.Health <= 0 end)
check("marca do jogo com o nome dele: revida mesmo com mob em volta", ok and tough:FindFirstChildOfClass("Humanoid").Health > 0, took .. " " .. log())
local left = tough:FindFirstChildOfClass("Humanoid").Health
runSim(4)
check("e volta a bater no mob", tough:FindFirstChildOfClass("Humanoid").Health < left, log())
check("relatorio: o que mudou no personagem ao apanhar", string.find(H.Report(), "humanoid.HitBy=", 1, true) ~= nil, string.match(H.Report(), "ao apanhar mudou:[^\n]+"))

-- 5) player que nao toma dano (area segura ou PvP desligado): desiste e segue
scene(Vector3.new(0, 3, 0))
mob("Gale Deserter", camp, 60)
W.setQuest("Gale Deserter", "Gale Deserters", 50)
local safe = rival("Safe", Vector3.new(200, 3, 10))
safe.safe, safe.reach, safe.dmg = true, 60, 1
hitters[safe], rivals[safe] = true, true
T.Farm.set(true)
ok, took = until_(45, function() return D.killed["Gale Deserter"] == 1 end)
check("player que nao toma dano: desiste e segue", ok and (safe.swings or 0) > 0 and string.find(table.concat(Foe.log), "nao toma dano", 1, true) ~= nil, took .. " " .. log())

-- 6) player que bate e foge longe: nao persegue pelo mapa
scene(Vector3.new(0, 3, 0))
mob("Gale Deserter", camp, 60)
W.setQuest("Gale Deserter", "Gale Deserters", 50)
local runner = rival("Runner", Vector3.new(200, 3, 10))
runner.reach, runner.left = 60, 3
hitters[runner], rivals[runner] = true, true
local run = service("RunService").Heartbeat:Connect(function(dt)
    if runner.left == 0 and runner.root.Parent then runner.root.CFrame = CFrame.new(runner.root.Position + Vector3.new(0, 0, 140 * dt)) end
end)
T.Farm.set(true)
ok, took = until_(40, function() return D.killed["Gale Deserter"] == 1 end)
run:Disconnect()
check("player que fugiu: larga e segue para a missao", ok, took .. " " .. log())

-- 7) parado sem missao: revida e nao procura mais ninguem
T.Farm.set(false)
runSim(2)
scene(Vector3.new(0, 3, 0))
T.Farm.set(true)
runSim(2)
mob("Road Bandit", Vector3.new(10, 3, 0), 60, { reach = 200, dmg = 2 })
mob("Road Bandit", Vector3.new(60, 3, 40), 60)
ok, took = until_(20, function() return D.killed["Road Bandit"] == 1 end)
runSim(6)
check("esperando sem missao: revida so em quem bateu", ok and D.killed["Road Bandit"] == 1, took .. " " .. log())

-- 8) desligado no menu
scene(Vector3.new(0, 3, 0))
C.Combat.HitBack = false
mob("Gale Deserter", camp, 60)
W.setQuest("Gale Deserter", "Gale Deserters", 50)
local bandit = mob("Road Bandit", Vector3.new(250, 3, 0), 60, { reach = 60, dmg = 2 })
T.Farm.set(true)
ok = until_(30, function() return D.killed["Gale Deserter"] == 1 end)
check("opcao desligada: nao revida na viagem", ok and bandit:FindFirstChildOfClass("Humanoid").Health == 60, log())
C.Combat.HitBack = true

-- 8b) esperando o boss nascer na arena
scene(Vector3.new(0, 3, 0))
C.Farm.Mode, C.Farm.Boss = "Boss", "Magma Warlock"
T.Store.remember("mobs", "Magma Warlock", Vector3.new(40, 3, 0))
T.Farm.set(true)
runSim(6)
mob("Road Bandit", root().Position + Vector3.new(15, 0, 0), 60, { reach = 60, dmg = 2 })
mob("Calm Boar", root().Position + Vector3.new(0, 0, 40), 60)
ok, took = until_(20, function() return D.killed["Road Bandit"] == 1 end)
runSim(4)
check("espera do boss: revida e volta a esperar", ok and D.killed["Calm Boar"] == nil and string.find(S.status, "Magma Warlock", 1, true) ~= nil, took .. " " .. log())
C.Farm.Mode = "Current"

-- 9) conversando com um NPC: larga, revida e volta a conversa
scene(Vector3.new(0, 3, 0))
T.Farm.set(false)
C.Farm.Mode = "Auto"
LocalPlayer:SetAttribute("PlayerLevel", 5)
T.Quest.levelAt = nil
root().CFrame = CFrame.new(Vector3.new(0, 3, 0))
nextBtn.Activated:Connect(function() if D.long and D.long > 0 then D.long -= 1; nextBtn.Visible, acceptBtn.Visible = true, false end end)
nextBtn.Text, acceptBtn.Text, declineBtn.Text = "1 Next", "1 Accept", "2 Decline" -- MEDIDO: as opcoes tem numero
D.long = 6
for i = 1, 3 do mob("Bandit", Vector3.new(70 + i * 9, 3, 60), 30) end
T.Farm.set(true)
until_(20, function() return dialog.Visible end)
local thug = rival("Thug", Vector3.new(26, 3, 6))
thug.reach, thug.dmg = 40, 5
hitters[thug], rivals[thug] = true, true
ok, took = until_(40, function() return thug.hum.Health <= 0 end)
check("conversa: revida no player que bate", ok, took .. " " .. log())
ok = until_(40, function() return W.quest ~= nil end)
check("e volta a conversar e pega a missao", ok, log() .. " " .. tostring(S.hint))

T.Farm.set(false)
check("nenhum erro interno no relatorio", #S.faults == 0, S.faults[1] and S.faults[1].err)
S.unload()
runSim(1)
check("nenhum erro de script", #SIM.errors == 0 and #SIM.warns == 0, (SIM.errors[1] or SIM.warns[1]))

print(("%d de %d testes passaram"):format(passed, passed + failed))
if failed > 0 then error("testes falharam") end

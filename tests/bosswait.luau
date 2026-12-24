---------------- testes da espera do boss na missao dele ----------------
-- MEDIDO nos relatorios: a missao "Defeat the Magma Warlock (0/1)" volta a 0/1 com ele morto depois do REPEAT QUEST, ele renasce em 31 s, a
-- anterior era a dos Ember Acolytes, e o Hollow King aparece na missao como "Vaelith, the Hollow King". Distancias, vida e XP sao inventados.
local passed, failed = 0, 0
local function check(name, ok, detail)
    if ok then passed += 1 else
        failed += 1
        print(("FALHOU: %s%s"):format(name, detail ~= nil and "  -> " .. tostring(detail) or ""))
    end
end
print = realPrint
for m in pairs(W.mobs) do W.mobs[m] = nil; m:Destroy() end
LocalPlayer:SetAttribute("PlayerLevel", 1745)

local B = { killed = {}, back = 31, bornAt = -99, hitAt = {} }
local arena = Vector3.new(600, 3, 0)
local function spawn_(kind, pos, hp, o)
    o = o or {}
    local m = W.spawnMob(kind, pos, hp)
    m:SetAttribute("Boss", o.boss == true)
    m:SetAttribute("DisplayName", kind)
    m:SetAttribute("MobLevel", o.level or 1690)
    if o.boss then m:SetAttribute("EvadeHome", pos); B.bornAt = SIM.time end
    W.mobs[m].o = o
    return m
end
W.damage = function(m)
    local d = W.mobs[m]
    W.hits += 1
    B.hitAt[d.kind] = B.hitAt[d.kind] or SIM.time
    d.hum.Health = math.max(0, d.hum.Health - 10)
    if d.hum.Health > 0 then return end
    W.mobs[m] = nil
    B.killed[d.kind] = (B.killed[d.kind] or 0) + 1
    if d.o.boss then B.diedAt = SIM.time end
    local q = W.quest
    if q and q.kind == d.kind then
        q.cur += 1
        show()
        if q.cur >= q.max then
            W.last, W.quest = q, nil
            task.delay(1, function() show(); banner.Visible = true end)
        end
    end
    task.delay(2, function() m:Destroy() end)
    if d.o.back ~= false then task.delay(d.o.boss and B.back or 5, function() if not B.stop then spawn_(d.kind, d.home, d.hp, d.o) end end) end
end
local function clear()
    B.stop = true
    for m in pairs(W.mobs) do W.mobs[m] = nil; m:Destroy() end
    runSim(math.min(B.back, 40) + 1)
    B.stop, B.killed, B.hitAt, banner.Visible = false, {}, {}, false
end
local function until_(limit, fn)
    local t = SIM.time
    while not fn() and SIM.time - t < limit do runSim(0.25) end
    return fn(), SIM.time - t
end
local function k(kind) return B.killed[kind] or 0 end

SCRIPT()
runSim(1)
local H = genv.__GrimoiresHub
local T, C, S = H._test, H.Config, H.State
local Boss, L = T.Boss, T.Logic
C.Safety.AntiAfk, C.Prize.Auto, C.Codes.Auto, C.Farm.BossChests = false, false, false, false
C.Farm.Mode, C.Move.FlySpeed, C.Move.UseBroom = "Current", 110, false
W.mobDps = 0
Boss.noTake = 1e9 -- primeiro o caminho de reserva, para quando o NPC nao da a missao; pegar com ele fica no item 9
local function start(pos)
    T.Farm.set(false)
    if T.Move.goal then T.Move.stop() end
    root().CFrame, W.moveTarget = CFrame.new(pos), nil
    S.quest, S.skipMob = nil, {}
    T.Park.clear()
    Boss.filled = 0
    T.Farm.set(true)
end

-- decisao
check("missao de boss morto: espera por ele, sem procurar em volta", L.decide({ mode = "Current", now = 0, quest = { mob = "X" }, bossGone = true }) == "WAIT_BOSS")
check("boss vivo: luta", L.decide({ mode = "Current", now = 0, quest = { mob = "X" }, targetVisible = true }) == "FIGHT")
check("mob comum que sumiu: continua procurando", L.decide({ mode = "Current", now = 0, quest = { mob = "X" }, bossGone = false }) == "SEARCH")

-- 1) a missao comum fica guardada e, na do boss, ela ocupa a espera
for i = 1, 4 do spawn_("Ember Acolyte", arena + Vector3.new(120 + i * 8, 0, 60), 30) end
spawn_("Magma Warlock", arena, 200, { boss = true, level = 1700 })
W.setQuest("Ember Acolyte", "Ember Acolytes", 6)
start(arena + Vector3.new(100, 0, 0))
until_(60, function() return k("Ember Acolyte") >= 6 end)
check("faz a missao comum", k("Ember Acolyte") >= 6, S.status)
check("guarda qual foi", T.Store.place().lastMob == "Ember Acolyte", T.Store.place().lastMob)
banner.Visible = false
runSim(4)
W.setQuest("Magma Warlock", "the Magma Warlock", 1)
until_(40, function() return k("Magma Warlock") >= 1 end)
check("chega a missao de boss: mata o boss", k("Magma Warlock") == 1, S.status)
check("a missao de boss nao vira a anterior", T.Store.place().lastMob == "Ember Acolyte", T.Store.place().lastMob)
local n = k("Ember Acolyte")
local ok = until_(12, function() return k("Ember Acolyte") > n end)
check("boss morto: vai para os mobs da missao anterior", ok and W.quest and W.quest.kind == "Magma Warlock", S.status)
check("a tela diz o que esta esperando", string.find(S.status, "Ember Acolyte (esperando Magma Warlock)", 1, true) ~= nil, S.status)
B.hitAt["Magma Warlock"] = nil
until_(60, function() return B.bornAt > B.diedAt end)
local ok2 = until_(15, function() return B.hitAt["Magma Warlock"] ~= nil end)
check("nasceu: larga o mob e volta para o boss", ok2, S.status)
until_(30, function() return k("Magma Warlock") >= 2 end)
check("mede quanto ele leva para renascer", math.abs((Boss.respawn["magma warlock"] or 0) - 31) <= 1.6 and math.abs((T.Store.place().back["magma warlock"] or 0) - 31) <= 2, Boss.respawn["magma warlock"])
local late = {}
for _ = 1, 3 do
    local born = B.bornAt
    until_(60, function() return B.bornAt > born end)
    B.hitAt["Magma Warlock"] = nil
    until_(20, function() return B.hitAt["Magma Warlock"] ~= nil end)
    table.insert(late, (B.hitAt["Magma Warlock"] or 1e9) - B.bornAt)
    until_(20, function() return B.diedAt > B.bornAt end)
end
check("volta logo que ele nasce", math.max(table.unpack(late)) <= 8, table.concat(late, " "))
check("e segue matando os da missao anterior nas esperas", Boss.filled >= 8 and k("Ember Acolyte") >= n + 8, Boss.filled)
check("a missao do boss nunca foi trocada", W.accepts == 0 and W.quest == nil or W.quest.kind == "Magma Warlock")

-- 2) anterior longe: fica nela enquanto o boss nao estiver vivo, sem voltar por tempo nem por conta feita. Os mobs de perto ficam em paz
T.Farm.set(false)
clear()
T.Store.place().back, Boss.respawn = { ["magma warlock"] = 31 }, { ["magma warlock"] = 31 }
C.Move.FlySpeed, B.back = 20, 1e6 -- a velocidade salva no hub do Pedro
for i = 1, 3 do spawn_("Ember Acolyte", arena + Vector3.new(700 + i * 8, 0, 0), 30) end
for i = 1, 3 do spawn_("Lava Hound", arena + Vector3.new(60 + i * 6, 0, 0), 20, { level = 1740 }) end
spawn_("Magma Warlock", arena, 60, { boss = true, level = 1700 })
W.setQuest("Magma Warlock", "the Magma Warlock", 1)
runSim(1.5)
start(arena + Vector3.new(20, 0, 0))
until_(30, function() return k("Magma Warlock") >= 1 end)
ok = until_(80, function() return k("Ember Acolyte") >= 1 end)
check("anterior longe: vai nela do mesmo jeito", ok and k("Lava Hound") == 0, S.status)
check("e diz para onde vai e por que", string.find(tostring(S.status), "Ember Acolyte (esperando Magma Warlock)", 1, true) ~= nil, tostring(S.status))
ok = until_(200, function() return k("Ember Acolyte") >= 14 end)
check("fica nela enquanto o boss nao estiver vivo", ok and k("Lava Hound") == 0 and root().Position.X > arena.X + 600, k("Ember Acolyte") .. " " .. S.status)
spawn_("Magma Warlock", arena, 60, { boss = true, level = 1700, back = false })
ok = until_(90, function() return k("Magma Warlock") >= 2 end)
check("boss vivo: volta e mata", ok and k("Lava Hound") == 0, k("Ember Acolyte") .. " " .. S.status)
B.back = 31

-- 3) sem ninguem da anterior no mapa e sem saber onde eles ficam: espera na arena e explica
T.Farm.set(false)
clear()
for i = 1, 3 do spawn_("Lava Hound", arena + Vector3.new(60 + i * 6, 0, 0), 20, { level = 1740 }) end
T.Store.place().mobs[L.key("Ember Acolyte")] = nil
W.setQuest("Magma Warlock", "the Magma Warlock", 1)
start(arena + Vector3.new(20, 0, 0))
runSim(20)
local flat = Vector3.new(root().Position.X - arena.X, 0, root().Position.Z - arena.Z).Magnitude
check("anterior fora do mapa: espera na arena sem bater em outros", flat < 40 and k("Lava Hound") == 0, flat .. " " .. S.status)
check("e diz por que", string.find(tostring(S.hint), "Ember Acolyte, mas não vi nenhum", 1, true) ~= nil, tostring(S.hint))

-- 4) anterior desconhecida
local before = T.Store.place().lastMob
T.Store.place().lastMob = nil
check("sem ela salva: vale a ordem vista nos relatorios", Boss.previous("Vaelith, the Hollow King") == "Pyre Zealot" and Boss.previous("Magma Warlock") == "Ember Acolyte" and Boss.previous("Orc King") == nil)
Boss.BEFORE["Magma Warlock"] = nil
runSim(5)
check("sem saber qual foi: espera na arena e pede uma missao comum", k("Lava Hound") == 0 and string.find(tostring(S.hint), "última missão antes desta", 1, true) ~= nil, tostring(S.hint))
Boss.BEFORE["Magma Warlock"], T.Store.place().lastMob = "Ember Acolyte", before
runSim(200) -- parado aqui esse tempo todo por falta de alvo, a etapa nao pode contar como travada
check("esperar nao e travar", next(T.Park.list) == nil and k("Lava Hound") == 0, S.status)
C.Move.FlySpeed = 110
spawn_("Magma Warlock", arena, 60, { boss = true, level = 1700, back = false })
ok = until_(30, function() return k("Magma Warlock") >= 1 end)
check("apareceu depois de muito tempo: mata", ok, S.status)
C.Move.FlySpeed = 20

-- 4b) nada para farmar em lugar nenhum: espera em cima da arena, sem dar a etapa por travada
B.back = 1e6
B.stop = true
spawn_("Magma Warlock", arena, 60, { boss = true, level = 1700 })
local kills, parked = k("Magma Warlock"), 0
until_(90, function() return k("Magma Warlock") > kills end)
for m, d in pairs(W.mobs) do W.mobs[m] = nil; m:Destroy() end
parked = 0
for _ = 1, 170 do runSim(2); if next(T.Park.list) then parked += 1 end end
flat = Vector3.new(root().Position.X - arena.X, 0, root().Position.Z - arena.Z).Magnitude
check("sem ninguem para farmar: espera na arena", parked == 0 and flat < 40 and string.find(S.status, "Magma Warlock", 1, true) ~= nil, parked .. " " .. flat .. " " .. S.status)
B.back, B.stop = 31, false

-- 5) MEDIDO no relatorio da v26: Hollow King fora do mapa, Elf Leader vivo no mesmo ponto; o Pedro disse que um vira o outro. Se a troca e na
-- morte ou com a vida baixa nao foi medido, entao os dois jeitos sao testados.
local lair, KING, ELF = Vector3.new(-900, 3, 300), "Vaelith, the Hollow King", "Vaelith, the Elf Leader"
for _, way in ipairs({ "morte", "vida baixa" }) do
    T.Farm.set(false)
    clear()
    C.Move.FlySpeed = 20
    T.Store.place().bosses[KING] = 2000
    T.Store.remember("mobs", KING, lair)
    T.Quest.names = nil
    Boss.turns = {}
    W.setQuest("Hollow King", KING, 1)
    for i = 1, 3 do spawn_("Wind Elf", lair + Vector3.new(40 + i * 7, 0, 0), 20, { level = 1700 }) end
    local elf = spawn_("Elf Leader", lair, 60, { boss = true, level = 500, back = false })
    elf:SetAttribute("DisplayName", ELF)
    start(lair + Vector3.new(15, 0, 0))
    ok = until_(15, function() return B.hitAt["Elf Leader"] ~= nil end)
    check(way .. ": King fora do mapa e Elf Leader vivo: bate nele", ok and S.quest and S.quest.mob == KING, S.status .. " | " .. tostring(S.hint))
    check(way .. ": a tela diz que e a forma do King", string.find(S.status, "forma de " .. KING, 1, true) ~= nil, S.status)
    if way == "morte" then
        until_(30, function() return k("Elf Leader") >= 1 end)
        runSim(6)
        local d = (root().Position - lair).Magnitude
        check("morte: enquanto ele se transforma, fica na arena", d < 45 and k("Wind Elf") == 0 and string.find(S.status, "virar " .. KING, 1, true) ~= nil, d .. " " .. S.status)
        spawn_("Hollow King", lair, 60, { boss = true, level = 2000, back = false }):SetAttribute("DisplayName", KING)
    else
        until_(30, function() return W.mobs[elf] and W.mobs[elf].hum.Health <= 30 end)
        W.mobs[elf].kind = "Hollow King"
        W.mobs[elf].hum.Health = 60
        elf:SetAttribute("DisplayName", KING)
    end
    ok = until_(20, function() return k("Hollow King") >= 1 end)
    check(way .. ": segue no King e termina a missao", ok and until_(5, function() return W.quest == nil end) and k("Wind Elf") == 0, S.status)
    check(way .. ": relatorio conta como ele virou", string.find(H.Report(), "Transformacao: 1 vista(s) | a ultima: " .. ELF .. " virou " .. KING, 1, true) ~= nil
        and string.find(H.Report(), way == "morte" and "em outro modelo" or "no mesmo modelo", 1, true) ~= nil, string.match(H.Report(), "Transformacao[^\n]+"))
end

-- 6) MEDIDO: a missao anterior a do King e a dos Pyre Zealots, a uns 12.000 studs. Com o King morto vai neles, e o Elf Leader renascer no caminho nao faz voltar
T.Farm.set(false)
clear()
C.Move.FlySpeed = 110
T.Store.place().lastMob, T.Store.place().lastMax = nil, nil
for i = 1, 4 do spawn_("Pyre Zealot", lair + Vector3.new(4000 + i * 6, 0, 0), 20, { level = 1950 }) end
for i = 1, 3 do spawn_("Wind Elf", lair + Vector3.new(40 + i * 7, 0, 0), 20, { level = 1990 }) end
LocalPlayer:SetAttribute("ActiveQuests", '[{"Goal":1,"Id":"Hollow King","Progress":0},{"Goal":10,"Id":"Wind Elf","Progress":2}]')
W.setQuest("Hollow King", KING, 1)
start(lair + Vector3.new(15, 0, 0))
ok = until_(180, function() return k("Pyre Zealot") >= 14 end)
check("King morto: vai na missao anterior dele, longe, e fica nela", ok and k("Wind Elf") == 0, k("Pyre Zealot") .. " " .. S.status)
spawn_("Elf Leader", lair, 60, { boss = true, level = 500, back = false }):SetAttribute("DisplayName", ELF)
ok = until_(90, function() return k("Elf Leader") >= 1 end)
check("Elf Leader vivo tambem vale: volta para ele", ok, S.status)
check("relatorio: missao anterior e quantas ativas ao mesmo tempo", string.find(H.Report(), "missao anterior Pyre Zealot | %d+ mobs mortos na espera | missoes ativas ao mesmo tempo: no maximo 2") ~= nil, string.match(H.Report(), "Espera do boss[^\n]+"))
LocalPlayer:SetAttribute("ActiveQuests", nil)

T.Farm.set(false)
clear()
T.Store.place().lastMob = "Ember Acolyte"
spawn_("Ember Acolyte", arena + Vector3.new(40, 0, 0), 30)
W.setQuest("Magma Warlock", "the Magma Warlock", 1)
start(arena + Vector3.new(20, 0, 0))

-- 7) opcao desligada: so espera na arena
C.Quest.BossFill = false
runSim(3)
n = k("Ember Acolyte") + k("Pyre Zealot")
runSim(15)
check("desligada: espera na arena sem farmar", k("Ember Acolyte") + k("Pyre Zealot") == n and S.status == "Esperando Magma Warlock nascer" or string.find(S.status, "Magma Warlock renasce", 1, true) ~= nil, S.status)
C.Quest.BossFill = true

-- 8) tempo de viagem
local M, Br = T.Move, T.Broom
check("sem vassoura conta pelo voo do script", math.abs(M.eta(1100) - 10) < 0.01, M.eta(1100))
C.Move.UseBroom, Br.pace, Br.nextAt, C.Move.FlySpeed = true, 100, -99, 20
check("com a vassoura medida conta por ela, e perto pelo script", M.eta(5045) < 56 and M.eta(100) == 5, M.eta(5045) .. " " .. M.eta(100))
Br.nextAt = SIM.time + 60
check("vassoura de castigo: volta a contar pelo script", M.eta(5000) == 250, M.eta(5000))

-- 9) pedido do Pedro: PEGAR a ultima missao com o NPC, repetir ela e so voltar com o boss vivo. Se o jogo aceita duas ao mesmo tempo nao foi
-- medido, entao: uma so, que troca a do boss; duas; e o NPC que recusa.
T.Farm.set(false)
clear()
Br.nextAt, C.Move.UseBroom, C.Move.FlySpeed = -99, false, 300
local Q = { list = {}, max = 1 }
local NPC = { ["Magma Warlock"] = "Fire Warden Quest Giver", ["Ember Acolyte"] = "Ember Acolyte Quest Giver" }
local function sync()
    local out = {}
    for _, q in ipairs(Q.list) do table.insert(out, ('{"Goal":%d,"Id":"%s","Npc":"%s","Progress":%d}'):format(q.max, q.kind, NPC[q.kind], q.cur)) end
    LocalPlayer:SetAttribute("ActiveQuests", "[" .. table.concat(out, ",") .. "]")
    W.quest = Q.list[1]
    show()
end
W.setQuest = function(kind, plural, max)
    for _, q in ipairs(Q.list) do if q.kind == kind then return end end
    if #Q.list >= Q.max then
        if Q.refuse then return end
        table.clear(Q.list)
    end
    table.insert(Q.list, { kind = kind, plural = plural, cur = 0, max = max })
    Q.taken = (Q.taken or "") .. kind .. ";"
    sync()
end
local damage = W.damage
W.damage = function(m)
    local d = W.mobs[m]
    W.quest = nil -- a conta das missoes fica com Q.list
    damage(m)
    W.quest = Q.list[1]
    if d.hum.Health > 0 then return end
    for i, q in ipairs(Q.list) do
        if q.kind == d.kind then
            q.cur += 1
            sync()
            if q.cur >= q.max then
                W.last = q
                task.delay(0.5, function() table.remove(Q.list, table.find(Q.list, q) or 99); sync(); banner.Visible = true end)
            end
            break
        end
    end
end
local camp = arena + Vector3.new(2500, 0, 0)
W.addNpc("Fire Warden", arena + Vector3.new(60, 0, 20), "Magma Warlock", "the Magma Warlock", 1, "Fire Warden Quest Giver")
W.addNpc("Ash Keeper", camp + Vector3.new(-30, 0, 0), "Ember Acolyte", "Ember Acolytes", 6, "Ember Acolyte Quest Giver")
local function cycle(max, refuse)
    T.Farm.set(false)
    clear()
    Q.list, Q.max, Q.refuse, Q.taken = {}, max, refuse, ""
    Boss.noTake, Boss.takes, Boss.swaps, Boss.retakes, Boss.repeats, Boss.backs, W.repeats = -99, 0, 0, 0, 0, 0, 0
    T.Store.place().lastMob, T.Store.place().lastMax, T.Store.place().swap = "Ember Acolyte", 6, nil
    B.back = 1e6 -- so nasce quando o teste mandar
    for i = 1, 4 do spawn_("Ember Acolyte", camp + Vector3.new(i * 8, 0, 30), 20) end
    for i = 1, 3 do spawn_("Lava Hound", arena + Vector3.new(60 + i * 6, 0, 0), 20, { level = 1740 }) end
    spawn_("Magma Warlock", arena, 60, { boss = true, level = 1700 })
    W.setQuest("Magma Warlock", "the Magma Warlock", 1)
    runSim(1.5)
    start(arena + Vector3.new(20, 0, 0))
    until_(30, function() return k("Magma Warlock") >= 1 end)
end
cycle(1)
ok = until_(60, function() return Q.taken == "Magma Warlock;Magma Warlock;Ember Acolyte;" end)
check("boss morto: vai no NPC e pega a ultima missao", ok and T.Store.place().swap ~= nil and T.Store.place().swap.phase ~= "back", Q.taken .. " " .. S.status .. " " .. tostring(S.hint))
until_(40, function() return k("Ember Acolyte") >= 2 end)
T.Farm.set(false) -- desligou e ligou no meio: continua de onde estava, porque a troca fica salva
runSim(3)
T.Farm.set(true)
ok = until_(90, function() return k("Ember Acolyte") >= 14 end)
check("boss ainda morto: repete a missao pelo botao do jogo, sem voltar", ok and Boss.repeats >= 2 and Boss.backs == 0 and k("Lava Hound") == 0 and root().Position.X > arena.X + 2000,
    k("Ember Acolyte") .. " " .. Boss.repeats .. " " .. S.status)
check("so cabia uma: a do boss saiu", Q.list[1] == nil or Q.list[1].kind == "Ember Acolyte")
local function born() return spawn_("Magma Warlock", arena, 60, { boss = true, level = 1700, back = false }) end
born()
n = k("Ember Acolyte")
ok = until_(60, function() return Boss.retakes == 1 end)
check("boss vivo: volta e pega de novo a missao dele com o NPC dela", ok and Q.list[1].kind == "Magma Warlock" and k("Ember Acolyte") <= n + 1, tostring(Q.taken) .. " " .. S.status)
ok = until_(60, function() return k("Magma Warlock") >= 2 end)
check("e luta com o boss", ok, S.status)
check("relatorio: por onde soube, a que distancia e o que ActiveQuests mostrou", string.find(H.Report(), "Boss visto vivo de longe: voltou 1 vez%(es%), a ultima: Magma Warlock, pelo mapa, a 2%d%d%d studs") ~= nil
    and string.find(H.Report(), "depois de pegar Ember Acolyte, ActiveQuests: Ember Acolyte 0/6", 1, true) ~= nil, string.match(H.Report(), "Boss visto vivo[^\n]+") .. string.match(H.Report(), "Ultima missao na espera[^\n]+"))

-- o boss nasce quando ele ainda esta indo: da meia-volta; matam o boss antes de ele chegar: volta para a missao
cycle(1)
until_(20, function() return root().Position.X > arena.X + 700 end)
born()
ok = until_(30, function() return k("Magma Warlock") >= 2 end)
check("nasceu com ele a caminho: da meia-volta", ok and k("Ember Acolyte") == 0, S.status)
cycle(1)
until_(60, function() return k("Ember Acolyte") >= 2 end)
local taken = born()
until_(20, function() return root().Position.X < arena.X + 1800 end)
W.mobs[taken] = nil
taken:Destroy()
n = k("Ember Acolyte")
ok = until_(60, function() return k("Ember Acolyte") > n + 1 end)
check("mataram ele antes: volta para a missao", ok and root().Position.X > arena.X + 2000, S.status)

-- painel do jogo (textos MEDIDOS na v29): "is alive!" vale; se la nao tem ninguem, deixa de valer por um tempo; Timer escondido nao vale
local board = Instance.new("Folder")
board.Name, board.Parent = "BossIndicators", workspace
local sign = newPart("Magma Warlock", arena, board)
local gui = Instance.new("BillboardGui")
gui.Name, gui.Parent = "Boss", sign
local label, timer = Instance.new("TextLabel"), Instance.new("TextLabel")
label.Name, label.Text, label.Parent = "Title", "Magma Warlock spawns in...", gui
timer.Name, timer.Text, timer.Visible, timer.Parent = "Timer", "3s", false, gui
runSim(3)
check("painel com o Timer escondido: nao volta", root().Position.X > arena.X + 2000 and Boss.clock({ "Magma Warlock" }) == nil, S.status)
label.Text = "Magma Warlock is alive!"
ok = until_(40, function() return Boss.panelBad > SIM.time end)
check("painel diz vivo: vai ver; sem boss la, para de acreditar nele por um tempo", ok and Boss.backs >= 1 and string.find(tostring(Boss.backLog), "pelo painel", 1, true) ~= nil, tostring(Boss.backLog) .. " " .. S.status)
label.Text = "Magma Warlock spawns in..."
n = k("Ember Acolyte")
ok = until_(60, function() return k("Ember Acolyte") > n end)
check("e volta para a ultima missao", ok, S.status)

-- relogio do painel: sai a tempo de chegar junto com ele, e nao antes
local bornAt = SIM.time + 90
timer.Visible = true
local clock = task.spawn(function()
    while SIM.time < bornAt do timer.Text = ("%d:%02d"):format((bornAt - SIM.time) // 60, (bornAt - SIM.time) % 60); task.wait(0.25) end
    timer.Visible, label.Text = false, "Magma Warlock is alive!"
    born()
end)
until_(80, function() return T.Store.place().swap ~= nil and T.Store.place().swap.phase == "back" end)
local left = bornAt - SIM.time
check("relogio: fica na missao e sai so a tempo da viagem", left > 5 and left < 60 and string.find(tostring(Boss.backLog), "pelo relogio", 1, true) ~= nil, left .. " " .. tostring(Boss.backLog))
until_(80, function() return (root().Position - arena).Magnitude < 60 end)
local early = bornAt - SIM.time
ok = until_(60, function() return k("Magma Warlock") >= 2 end)
check("chega junto com o boss e luta", ok and math.abs(early) < 25 and SIM.time - bornAt < 25, early .. " " .. SIM.time - bornAt .. " " .. S.status)

-- morreu e o painel diz que volta logo: nao da tempo de ir e voltar, entao espera ali
local back = SIM.time + 14
label.Text, timer.Visible = "Magma Warlock spawns in...", true
task.spawn(function()
    while SIM.time < back do timer.Text = math.floor(back - SIM.time) .. "s"; task.wait(0.25) end
    timer.Visible, label.Text = false, "Magma Warlock is alive!"
    born()
end)
Q.list, T.Store.place().swap = {}, nil
W.setQuest("Magma Warlock", "the Magma Warlock", 1)
until_(12, function() return string.find(S.status, "nasce em", 1, true) ~= nil end)
check("nao da tempo de ir e voltar: espera na arena", (root().Position - arena).Magnitude < 100 and string.find(S.status, "nasce em", 1, true) ~= nil, (root().Position - arena).Magnitude .. " " .. S.status)
ok = until_(40, function() return k("Magma Warlock") >= 3 end)
check("e luta quando ele nasce", ok, S.status)
board:Destroy()

cycle(2)
ok = until_(120, function() return k("Ember Acolyte") >= 8 end)
check("cabem duas: repete a ultima missao com a do boss ainda ativa", ok and Q.list[1] ~= nil and Q.list[1].kind == "Magma Warlock", Q.taken .. " " .. k("Ember Acolyte") .. " " .. S.status)
born()
ok = until_(60, function() return k("Magma Warlock") >= 2 end)
check("volta sem passar no NPC do boss e luta", ok and Boss.retakes == 0, Q.taken .. " " .. S.status)

cycle(1, true)
ok = until_(240, function() return T.Store.place().swap == nil and Boss.takeLog ~= nil and string.find(Boss.takeLog, "nao pegou", 1, true) ~= nil end)
check("NPC recusou: guarda o motivo e a missao do boss continua", ok and Q.list[1].kind == "Magma Warlock", tostring(Boss.takeLog) .. " " .. S.status)
ok = until_(90, function() return k("Ember Acolyte") >= 1 end)
check("e mata os mobs dela assim mesmo", ok, S.status)

-- ele muda de missao no meio da espera
local hound = arena + Vector3.new(60, 0, 0)
NPC["Lava Hound"], NPC["Pyre Zealot"] = "Lava Hound Quest Giver", "Pyre Zealot Quest Giver"
cycle(3)
until_(60, function() return k("Ember Acolyte") >= 1 end)
W.setQuest("Lava Hound", "Lava Hounds", 5) -- so pegou no NPC: a rastreada continua sendo a do boss
ok = until_(60, function() return k("Lava Hound") >= 2 end)
check("pegou outra no meio da espera: ela vira a missao da espera", ok and T.Store.place().swap ~= nil and T.Store.place().swap.last == "Lava Hound", S.status)
cycle(3)
until_(60, function() return k("Ember Acolyte") >= 1 end)
Q.taken = ""
table.clear(Q.list)
W.setQuest("Lava Hound", "Lava Hounds", 5)
LocalPlayer:SetAttribute("CurrentQuest", "Lava Hound")
ok = until_(60, function() return k("Lava Hound") >= 2 end)
check("rastreou outra: larga a espera e segue a dele", ok and T.Store.place().swap == nil and not string.find(Q.taken, "Magma", 1, true), Q.taken .. " " .. S.status)
LocalPlayer:SetAttribute("CurrentQuest", nil)

-- o jogo marca a proxima missao (MEDIDO: com a do boss rastreada, QuestAlvoNome e o Id dela e QuestAlvo o lugar dele; o nome que vem com a proxima
-- ainda por pegar e inventado, de dois jeitos)
local function mark(name, pos, track)
    LocalPlayer:SetAttribute("QuestAlvoNome", name)
    LocalPlayer:SetAttribute("QuestAlvo", pos)
    if track ~= nil then LocalPlayer:SetAttribute("CurrentQuest", track or nil) end
end
local far = arena + Vector3.new(0, 0, 1800)
NPC["Frost Giant"] = "Frost Giant Quest Giver"
W.addNpc("Ice Herald", far, "Frost Giant", "Frost Giants", 3, "Frost Giant Quest Giver")
mark("Magma Warlock", arena, "Magma Warlock")
cycle(2)
ok = until_(90, function() return k("Ember Acolyte") >= 8 end)
check("marcador na do boss, com o hub repetindo a ultima: nao troca", ok and T.Store.place().swap ~= nil and not string.find(Q.taken, "Frost", 1, true), Q.taken)
mark("Ember Acolyte", camp) -- o marcador foi para a ultima porque o proprio hub a pegou
n = k("Ember Acolyte")
ok = until_(60, function() return k("Ember Acolyte") >= n + 4 end)
check("marcador na ultima missao: tambem nao troca", ok and T.Store.place().swap ~= nil and not string.find(Q.taken, "Frost", 1, true), Q.taken)
until_(30, function() return Q.list[2] ~= nil and Q.list[2].cur == 2 end)
for i = 1, 3 do spawn_("Frost Giant", far + Vector3.new(i * 8, 0, 60), 20) end
mark("Talk to the Ice Herald", far)
n = k("Ember Acolyte")
ok = until_(120, function() return T.Store.place().main ~= nil end)
check("o jogo marcou outra na espera do boss: termina a que faz, vai no NPC marcado e pega", ok and k("Ember Acolyte") == n + 4 and T.Store.place().main.id == "Frost Giant" and T.Store.place().swap == nil,
    k("Ember Acolyte") - n .. " " .. Q.taken .. " " .. S.status .. " " .. tostring(S.hint))
mark("Frost Giant", far, "Frost Giant")
ok = until_(90, function() return k("Frost Giant") >= 7 end)
check("faz e repete a marcada", ok and S.quest.mob == "Frost Giant" and T.Store.place().lastMob == "Frost Giant", k("Frost Giant") .. " " .. S.status)
check("relatorio: mostra o que o jogo marcou", string.find(H.Report(), "marcou: Talk to the Ice Herald em 600, 3, 1800", 1, true) ~= nil and string.find(H.Report(), "Marcador do jogo: Frost Giant | CurrentQuest Frost Giant", 1, true) ~= nil)

-- fora da espera: completou, e o jogo marca a proxima logo depois
T.Store.place().main = nil
mark("Lava Hound", hound, "Lava Hound")
cycle(1)
Q.list, T.Store.place().swap = {}, nil
W.setQuest("Lava Hound", "Lava Hounds", 2)
until_(60, function() return Q.list[1] and Q.list[1].cur == 2 end)
local pressed = W.repeats
runSim(1)
for i = 1, 3 do spawn_("Frost Giant", far + Vector3.new(i * 8, 0, 60), 20) end
mark("Frost Giant", far, "")
ok = until_(90, function() return k("Frost Giant") >= 1 end)
check("completou e o jogo marcou outra: nao repete a antiga", ok and W.repeats == pressed and T.Store.place().main ~= nil, W.repeats - pressed .. " " .. Q.taken .. " " .. S.status .. " " .. tostring(S.hint))

-- marcou um ponto onde nao ha quem de missao: desiste por um tempo e volta para a de antes
T.Store.place().main = nil
W.addNpc("Hound Keeper", hound + Vector3.new(30, 0, 30), "Lava Hound", "Lava Hounds", 2, "Lava Hound Quest Giver")
mark("Lava Hound", hound, "Lava Hound")
cycle(1)
Q.list, T.Store.place().swap, Q.taken = {}, nil, ""
W.setQuest("Lava Hound", "Lava Hounds", 2)
until_(60, function() return Q.list[1] and Q.list[1].cur == 2 end)
mark("Ancient Gate", arena + Vector3.new(-900, 0, 900), "")
n = k("Lava Hound")
ok = until_(150, function() return k("Lava Hound") >= n + 2 end)
check("ponto marcado sem NPC: avisa e retoma a missao de antes", ok and string.find(H.Report(), "nao pegou Ancient Gate: não apareceu ninguém", 1, true) ~= nil and Q.taken == "Lava Hound;Lava Hound;", Q.taken .. " " .. table.concat(T.Quest.markLog, " / ") .. " " .. S.status)

-- ele pega outra na espera e o jogo passa a rastrear essa um instante depois: segue a dele
mark("Magma Warlock", arena, "Magma Warlock")
cycle(3)
until_(60, function() return k("Ember Acolyte") >= 1 end)
W.setQuest("Lava Hound", "Lava Hounds", 5)
runSim(1)
mark("Lava Hound", hound, "Lava Hound")
table.insert(Q.list, 1, table.remove(Q.list)) -- a tela mostra a rastreada
sync()
n = k("Ember Acolyte")
runSim(2)
check("pegou outra e ela veio rastreada: larga a espera", T.Store.place().swap == nil, S.status)
ok = until_(60, function() return k("Lava Hound") >= 2 end)
check("no meio da viagem para a ultima, vira e vai na dele", ok and k("Ember Acolyte") <= n + 1, k("Ember Acolyte") - n .. " " .. S.status)
mark(nil, nil, false)

-- a missao do boss ficou para tras: vai para a proxima (nomes e niveis inventados, menos o formato da placa)
local up = arena + Vector3.new(-1500, 0, 0)
LocalPlayer:SetAttribute("PlayerLevel", 1905)
T.Quest.levelAt, T.Quest.rows, T.Quest.toldFor = nil, nil, nil
for m in pairs(W.mobs) do if W.mobs[m].kind == "Frost Giant" then W.mobs[m] = nil; m:Destroy() end end
T.Store.place().givers["Frost Giant Quest Giver"], T.Store.place().main = nil, nil
givers:FindFirstChild("Frost Giant Quest Giver"):Destroy()
moduleData[Instance.new("ModuleScript")] = {}
local mod = Instance.new("ModuleScript")
mod.Name = "QuestGiverList"
moduleData[mod] = { ["Frost Giant Quest Giver"] = { Level = 1900, MaxLevel = 1990 } }
W.addNpc("Kiln Master", arena + Vector3.new(-60, 0, 20), "Magma Warlock", "the Magma Warlock", 1, "Kiln Quest Giver", "Boss Lv 1700\nMagma Warlock")
cycle(2)
ok = until_(60, function() return k("Ember Acolyte") >= 7 end)
check("nao sabe qual e a proxima: continua, avisa e poe no relatorio", ok and string.find(H.Report(), "Frost Giant | Frost Giant Quest Giver | nivel 1900 a 1990 | x? | lugar desconhecido", 1, true) ~= nil
    and string.find(H.Report(), "Proxima missao: Depois de Magma Warlock vem Frost Giant (nível 1900), mas não sei onde fica", 1, true) ~= nil, S.status .. " " .. tostring(T.Quest.nextNote))
W.addNpc("Snow Sage", up, "Pyre Zealot", "Pyre Zealots", 3, "Pyre Zealot Quest Giver", "Quest 1800~1899\nPyre Zealot x3")
runSim(12)
check("a placa lida fica salva", T.Store.place().signs["Pyre Zealot Quest Giver"] ~= nil and T.Store.place().signs["Pyre Zealot Quest Giver"].level == 1800)
C.Quest.NextUp = false
cycle(2)
until_(60, function() return k("Ember Acolyte") >= 3 end)
check("opcao desligada: nao troca", T.Store.place().main == nil and not string.find(Q.taken, "Pyre", 1, true), Q.taken)
C.Quest.NextUp = true
for i = 1, 3 do spawn_("Pyre Zealot", up + Vector3.new(i * 8, 0, 40), 20) end
ok = until_(90, function() return T.Store.place().main ~= nil end)
local cut = Q.list
for _, q in ipairs(cut) do if q.kind == "Ember Acolyte" then ok = ok and q.cur == 0 end end
check("terminou a da espera: pega a proxima no NPC dela", ok and T.Store.place().main ~= nil and T.Store.place().swap == nil, Q.taken .. " " .. S.status)
born()
LocalPlayer:SetAttribute("CurrentQuest", "Magma Warlock")
T.Store.place().main.track = "Magma Warlock" -- MEDIDO: pegar uma missao nao muda a rastreada
n = k("Magma Warlock")
ok = until_(120, function() return k("Pyre Zealot") >= 7 end)
check("faz e repete a nova, mesmo com a do boss antigo rastreada e ele vivo", ok and k("Magma Warlock") == n and S.quest.mob == "Pyre Zealot" and T.Store.place().lastMob == "Pyre Zealot", k("Pyre Zealot") .. " " .. S.status .. " " .. tostring(S.hint))
LocalPlayer:SetAttribute("CurrentQuest", "Lava Hound")
Q.list = {}
W.setQuest("Lava Hound", "Lava Hounds", 5)
n = k("Lava Hound")
ok = until_(60, function() return k("Lava Hound") > n end)
check("e se ele rastrear outra, segue a dele", ok and T.Store.place().main == nil, S.status)
LocalPlayer:SetAttribute("CurrentQuest", nil)

T.Farm.set(false)
check("nenhum erro interno no relatorio", #S.faults == 0, S.faults[1] and S.faults[1].err)
S.unload()
runSim(1)
check("nenhum erro de script", #SIM.errors == 0 and #SIM.warns == 0, (SIM.errors[1] or SIM.warns[1]))

print(("%d de %d testes passaram"):format(passed, passed + failed))
if failed > 0 then error("testes falharam") end

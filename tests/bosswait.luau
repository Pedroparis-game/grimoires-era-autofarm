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
    Boss.lookAt, Boss.filled = -99, 0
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
for _ = 1, 3 do -- com o tempo medido, chega junto com ele
    local born = B.bornAt
    until_(60, function() return B.bornAt > born end)
    B.hitAt["Magma Warlock"] = nil
    until_(20, function() return B.hitAt["Magma Warlock"] ~= nil end)
    table.insert(late, (B.hitAt["Magma Warlock"] or 1e9) - B.bornAt)
    until_(20, function() return B.diedAt > B.bornAt end)
end
check("depois disso ja esta em cima quando ele nasce", math.max(table.unpack(late)) <= 2.5, table.concat(late, " "))
check("e segue matando os da missao anterior nas esperas", Boss.filled >= 8 and k("Ember Acolyte") >= n + 8, Boss.filled)
check("a missao do boss nunca foi trocada", W.accepts == 0 and W.quest == nil or W.quest.kind == "Magma Warlock")

-- 2) anterior longe: vai mesmo assim, faz a conta inteira com o boss ja nascido e so entao volta. Os mobs de perto ficam em paz (pedido do Pedro)
T.Farm.set(false)
clear()
T.Store.place().back, Boss.respawn = { ["magma warlock"] = 31 }, { ["magma warlock"] = 31 }
C.Move.FlySpeed = 20 -- a velocidade salva no hub do Pedro
for i = 1, 3 do spawn_("Ember Acolyte", arena + Vector3.new(700 + i * 8, 0, 0), 30) end
for i = 1, 3 do spawn_("Lava Hound", arena + Vector3.new(60 + i * 6, 0, 0), 20, { level = 1740 }) end
spawn_("Magma Warlock", arena, 60, { boss = true, level = 1700 })
W.setQuest("Magma Warlock", "the Magma Warlock", 1)
runSim(1.5)
start(arena + Vector3.new(20, 0, 0))
until_(30, function() return k("Magma Warlock") >= 1 end)
ok = until_(80, function() return k("Ember Acolyte") >= 1 end)
check("anterior longe: vai nela do mesmo jeito", ok and k("Lava Hound") == 0, S.status)
check("e diz para onde vai, por que e quanto falta", string.find(tostring(S.status), "Ember Acolyte (esperando Magma Warlock)", 1, true) ~= nil
    and T.Boss.trip ~= nil and T.Boss.trip.need == 6, tostring(S.status) .. " " .. tostring(S.hint))
B.hitAt["Magma Warlock"] = nil
ok = until_(120, function() return k("Ember Acolyte") >= 6 end)
check("faz a conta inteira antes de voltar, mesmo com o boss vivo", ok and B.bornAt > B.diedAt and B.hitAt["Magma Warlock"] == nil, k("Ember Acolyte") .. " " .. S.status)
ok = until_(90, function() return k("Magma Warlock") >= 2 end)
check("conta feita: volta e mata o boss", ok and k("Ember Acolyte") <= 7 and k("Lava Hound") == 0, k("Ember Acolyte") .. " " .. S.status)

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
runSim(20)
spawn_("Elf Leader", lair, 60, { boss = true, level = 500, back = false }):SetAttribute("DisplayName", ELF)
ok = until_(180, function() return k("Pyre Zealot") >= 10 end)
check("King morto: vai na missao anterior dele, longe, e faz as 10", ok and k("Elf Leader") == 0 and k("Wind Elf") == 0, k("Pyre Zealot") .. " " .. S.status)
ok = until_(90, function() return k("Elf Leader") >= 1 end)
check("e depois volta para o Elf Leader", ok and k("Pyre Zealot") <= 11, S.status)
check("relatorio: missao anterior e quantas ativas ao mesmo tempo", string.find(H.Report(), "missao anterior Pyre Zealot | %d+ mobs mortos na espera | missoes ativas ao mesmo tempo: no maximo 2") ~= nil, string.match(H.Report(), "Espera do boss[^\n]+"))
LocalPlayer:SetAttribute("ActiveQuests", nil)

-- 6b) ida que nao mata ninguem: desiste, espera na arena e diz
T.Farm.set(false)
clear()
Boss.respawn = {} -- sem medida conta 30 s, e a ida e a volta passam disso
for i = 1, 2 do spawn_("Pyre Zealot", lair + Vector3.new(1500 + i * 6, 0, 0), 1e9, { level = 1950 }) end
W.setQuest("Hollow King", KING, 1)
start(lair + Vector3.new(15, 0, 0))
ok = until_(400, function() return Boss.trip == nil and string.find(tostring(S.hint), "Não consegui farmar Pyre Zealot", 1, true) ~= nil end)
runSim(40)
check("ida sem nenhum abate: desiste e fica na arena", ok and (root().Position - lair).Magnitude < 45, (root().Position - lair).Magnitude .. " " .. S.status .. " " .. tostring(S.hint))
T.Farm.set(false)
clear()
Boss.lookAt = -99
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

-- 9) pedido do Pedro: PEGAR a ultima missao com o NPC, completar e voltar. Quantas o jogo aceita ao mesmo tempo nao foi medido (QuestMax=1 no
-- relatorio da v27), entao: uma so, que troca a do boss; duas; e o NPC que recusa.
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
    Boss.noTake, Boss.lookAt, Boss.trip, Boss.takes, Boss.swaps, Boss.retakes, W.repeats = -99, -99, nil, 0, 0, 0, 0
    T.Store.place().lastMob, T.Store.place().lastMax, T.Store.place().swap = "Ember Acolyte", 6, nil
    B.back = 14 -- inventado: menos que a ida e a volta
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
ok = until_(60, function() return #Q.list == 0 end)
check("completa a missao inteira, sem bater nos de perto", ok and k("Ember Acolyte") == 6 and k("Lava Hound") == 0, k("Ember Acolyte") .. " " .. S.status)
ok = until_(60, function() return Q.taken == "Magma Warlock;Magma Warlock;Ember Acolyte;Magma Warlock;" end)
check("so cabia uma: na volta pega de novo a do boss com o NPC dela", ok, Q.taken .. " " .. S.status)
ok = until_(60, function() return k("Magma Warlock") >= 2 end)
check("e luta com o boss", ok and k("Ember Acolyte") <= 7, S.status)
check("nao aperta Repetir na missao que era so da espera", W.last.kind == "Magma Warlock" or W.repeats == 1, W.repeats)
check("relatorio: diz o que ActiveQuests mostrou", string.find(H.Report(), "Ultima missao na espera: pegou 1, completou 1, pegou a do boss de novo 1 | depois de pegar Ember Acolyte, ActiveQuests: Ember Acolyte 0/6", 1, true) ~= nil, string.match(H.Report(), "Ultima missao na espera[^\n]+"))

cycle(2)
ok = until_(120, function() return Q.taken == "Magma Warlock;Magma Warlock;Ember Acolyte;" and k("Ember Acolyte") >= 6 end)
check("cabem duas: faz a ultima missao com a do boss ainda ativa", ok and Q.list[1] ~= nil and Q.list[1].kind == "Magma Warlock", Q.taken .. " " .. k("Ember Acolyte") .. " " .. S.status)
ok = until_(60, function() return k("Magma Warlock") >= 2 end)
check("volta sem passar no NPC do boss e luta", ok and Boss.retakes == 0 and Q.taken == "Magma Warlock;Magma Warlock;Ember Acolyte;", Q.taken .. " " .. S.status)

cycle(1, true)
ok = until_(240, function() return T.Store.place().swap == nil and Boss.takeLog ~= nil and string.find(Boss.takeLog, "nao pegou", 1, true) ~= nil end)
check("NPC recusou: guarda o motivo e a missao do boss continua", ok and Q.list[1].kind == "Magma Warlock", tostring(Boss.takeLog) .. " " .. S.status)
ok = until_(90, function() return k("Ember Acolyte") >= 1 end)
check("e mata os mobs dela assim mesmo", ok, S.status)

T.Farm.set(false)
check("nenhum erro interno no relatorio", #S.faults == 0, S.faults[1] and S.faults[1].err)
S.unload()
runSim(1)
check("nenhum erro de script", #SIM.errors == 0 and #SIM.warns == 0, (SIM.errors[1] or SIM.warns[1]))

print(("%d de %d testes passaram"):format(passed, passed + failed))
if failed > 0 then error("testes falharam") end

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

-- 2) anterior longe demais e nada por perto: espera na arena e explica
T.Farm.set(false)
clear()
T.Store.place().back, Boss.respawn = { ["magma warlock"] = 31 }, { ["magma warlock"] = 31 }
C.Move.FlySpeed = 20 -- a velocidade salva no hub do Pedro
for i = 1, 3 do spawn_("Ember Acolyte", arena + Vector3.new(700 + i * 8, 0, 0), 30) end
spawn_("Magma Warlock", arena, 60, { boss = true, level = 1700 })
W.setQuest("Magma Warlock", "the Magma Warlock", 1)
runSim(1.5)
start(arena + Vector3.new(20, 0, 0))
until_(30, function() return k("Magma Warlock") >= 1 end)
runSim(14)
local flat = Vector3.new(root().Position.X - arena.X, 0, root().Position.Z - arena.Z).Magnitude
check("longe demais para ir e voltar: fica na arena", flat < 40 and k("Ember Acolyte") == 0, flat .. " " .. S.status)
check("e diz por que", string.find(tostring(S.hint), "não dá tempo de ir e voltar", 1, true) ~= nil, tostring(S.hint))
ok = until_(60, function() return k("Magma Warlock") >= 3 end)
check("e continua matando o boss", ok, S.status)

-- 3) anterior longe, mas ha outros do nivel por perto
for i = 1, 3 do spawn_("Lava Hound", arena + Vector3.new(60 + i * 6, 0, 0), 20, { level = 1650 }) end
ok = until_(60, function() return k("Lava Hound") >= 3 end)
check("sem tempo para a anterior: farma os do nivel que estao perto", ok and k("Ember Acolyte") == 0, S.status)

-- 4) boss que nao volta: depois de um tempo vale ir longe, e a etapa nao conta como travada
B.back = 1e6
local kills = k("Magma Warlock")
until_(60, function() return k("Magma Warlock") > kills end)
for m, d in pairs(W.mobs) do if d.kind == "Lava Hound" then W.mobs[m] = nil; m:Destroy() end end
B.stop = true
ok = until_(260, function() return k("Ember Acolyte") >= 1 end)
check("boss que demora: acaba indo na anterior, mesmo longe", ok, S.status .. " " .. tostring(S.hint))
B.stop = false
local parked = 0
for _ = 1, 200 do runSim(2); if next(T.Park.list) then parked += 1 end end
check("esperar nao e travar", parked == 0 and k("Ember Acolyte") >= 5, parked .. " " .. k("Ember Acolyte"))
spawn_("Magma Warlock", arena, 60, { boss = true, level = 1700, back = false })
kills = k("Magma Warlock")
ok = until_(90, function() return k("Magma Warlock") > kills end)
check("apareceu depois de muito tempo: volta e mata", ok, S.status)
B.back = 31

-- 4b) nada para farmar em lugar nenhum: espera em cima da arena, sem dar a etapa por travada
B.back = 1e6
B.stop = true
spawn_("Magma Warlock", arena, 60, { boss = true, level = 1700 })
kills = k("Magma Warlock")
until_(90, function() return k("Magma Warlock") > kills end)
for m, d in pairs(W.mobs) do W.mobs[m] = nil; m:Destroy() end
parked = 0
for _ = 1, 170 do runSim(2); if next(T.Park.list) then parked += 1 end end
flat = Vector3.new(root().Position.X - arena.X, 0, root().Position.Z - arena.Z).Magnitude
check("sem ninguem para farmar: espera na arena", parked == 0 and flat < 40 and string.find(S.status, "Magma Warlock", 1, true) ~= nil, parked .. " " .. flat .. " " .. S.status)
B.back, B.stop = 31, false

-- 5) nome comprido, hub recem aberto e boss morto: antes ficava em "Indo até a missão" (relatorio da v25)
T.Farm.set(false)
clear()
local lair = Vector3.new(-900, 3, 300)
T.Store.place().bosses["Vaelith, the Hollow King"] = 2000
T.Store.remember("mobs", "Vaelith, the Hollow King", lair)
T.Quest.names = nil
W.setQuest("Hollow King", "Vaelith, the Hollow King", 1)
for i = 1, 3 do spawn_("Wind Elf", lair + Vector3.new(40 + i * 7, 0, 0), 20, { level = 1700 }) end
start(lair + Vector3.new(15, 0, 0))
ok = until_(15, function() return k("Wind Elf") >= 1 end)
check("reconhece a missao do Hollow King com ele morto e farma em volta", ok and S.quest and S.quest.mob == "Vaelith, the Hollow King", S.status .. " | " .. tostring(S.hint))
spawn_("Vaelith, the Hollow King", lair, 60, { boss = true, level = 2000, back = false })
ok = until_(20, function() return k("Vaelith, the Hollow King") >= 1 end)
check("e mata quando ele aparece", ok, S.status)

-- 6) outra missao que o jogo tambem esteja contando vem antes da anterior
T.Farm.set(false)
clear()
C.Move.FlySpeed = 110
spawn_("Ember Acolyte", arena + Vector3.new(40, 0, 0), 30)
for i = 1, 3 do spawn_("Pyre Zealot", arena + Vector3.new(-60 - i * 6, 0, 0), 30) end
LocalPlayer:SetAttribute("ActiveQuests", '[{"Goal":1,"Id":"Magma Warlock","Progress":0},{"Goal":10,"Id":"Pyre Zealot","Progress":2}]')
W.setQuest("Magma Warlock", "the Magma Warlock", 1)
start(arena + Vector3.new(20, 0, 0))
ok = until_(15, function() return k("Pyre Zealot") >= 1 end)
check("duas missoes ativas: faz a que tambem conta", ok and k("Ember Acolyte") == 0, S.status)
check("relatorio: missao anterior e quantas ativas ao mesmo tempo", string.find(H.Report(), "missao anterior Ember Acolyte | %d+ mobs mortos na espera | missoes ativas ao mesmo tempo: no maximo 2") ~= nil, string.match(H.Report(), "Espera do boss[^\n]+"))
LocalPlayer:SetAttribute("ActiveQuests", nil)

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

T.Farm.set(false)
check("nenhum erro interno no relatorio", #S.faults == 0, S.faults[1] and S.faults[1].err)
S.unload()
runSim(1)
check("nenhum erro de script", #SIM.errors == 0 and #SIM.warns == 0, (SIM.errors[1] or SIM.warns[1]))

print(("%d de %d testes passaram"):format(passed, passed + failed))
if failed > 0 then error("testes falharam") end

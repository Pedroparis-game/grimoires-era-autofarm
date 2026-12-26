
---------------- testes dos presentes de Natal ----------------
-- DITO pelo Pedro: o presente se pega com E e caem varios. MEDIDO no print: "Evento de Natal termina em:". Da wiki: o Papai Noel voa soltando presentes e elfos
-- guardam alguns. Inventado: nomes dos objetos e dos prompts, lugares, tempos, e por onde o pedido chega.
local passed, failed = 0, 0
local function check(name, ok, detail)
    if ok then passed += 1 else
        failed += 1
        print(("FALHOU: %s%s"):format(name, detail ~= nil and "  -> " .. tostring(detail) or ""))
    end
end
print = realPrint
local G = { got = 0, order = {}, touched = {} }
-- how: "fire" (pedido direto) | "E" (so a tecla, de perto)
local function gift(name, pos, o)
    o = o or {}
    local m, part, p = Instance.new("Model"), nil, Instance.new("ProximityPrompt")
    m.Name, m.Parent = name, o.parent or workspace
    part = newPart("Box", pos, m)
    p.ObjectText, p.ActionText, p.HoldDuration, p.MaxActivationDistance = o.text or "Christmas Present", o.action or "Open", o.hold or 0, 10
    p.Parent = part
    local g = { model = m, part = part, prompt = p, name = name }
    local function open()
        G.touched[name] = (G.touched[name] or 0) + 1
        if o.stuck or o.guard and o.guard() or g.done or (root().Position - part.Position).Magnitude > 10 then return end
        g.done, G.got = true, G.got + 1
        table.insert(G.order, name)
        m:Destroy()
    end
    if o.how == "E" then g.key = open else G.fire[p] = open end
    return g
end
G.fire = {}
SIM.onPrompt = function(p) if G.fire[p] then G.fire[p]() end end
local keyed = {}
SIM.onKey = function(down, key)
    if key == "E" and down then for _, g in ipairs(keyed) do if not g.done and (root().Position - g.part.Position).Magnitude < 10 then g.key() end end end
end
local function dist(pos) return (root().Position - pos).Magnitude end
local function until_(limit, fn)
    local t = SIM.time
    while not fn() and SIM.time - t < limit do runSim(0.1) end
    return fn(), SIM.time - t
end

SCRIPT()
runSim(1.5)
local H = genv.__GrimoiresHub
local T, C, S = H._test, H.Config, H.State
local Gift = T.Gift
C.Farm.Mode, C.Farm.Mobs, C.Move.FlySpeed = "Mobs", { Bandit = true }, 110
local far = Vector3.new(420, 3, 260)
local function say() return ("%s | %.0f s | pegos %d perdidos %d falhas %d seguido %.0f abates %d | %s | %s"):format(S.status, SIM.time, Gift.taken, Gift.lost, Gift.failed, Gift.followed or -1, S.kills, Gift.line(), table.concat(Gift.log, " // ")) end

-- 1) farm desligado nao vai; ligado, larga os mobs, pega e volta
local first = gift("ChristmasPresent", far)
runSim(3)
check("farm desligado: nao vai", G.got == 0 and dist(far) > 200)
T.Farm.set(true)
local ok, took = until_(40, function() return G.got == 1 end)
check("vai ate o presente e pega", ok and took < 20, say())
local kills = S.kills
ok = until_(30, function() return S.kills > kills end)
check("e volta para o farm", ok, say())
check("conta e mostra", Gift.taken == 1 and string.find(Gift.line(), "1 pego(s)", 1, true) ~= nil, say())

-- 2) varios de uma vez, o dourado primeiro; um so abre com a tecla E e segurando
G.order = {}
gift("Present", Vector3.new(200, 3, 200))
gift("Present", Vector3.new(240, 3, 230), { hold = 1 })
table.insert(keyed, gift("Present", Vector3.new(280, 3, 200), { how = "E" }))
gift("GoldenPresent", Vector3.new(500, 3, 300), { text = "Golden Present" })
ok, took = until_(90, function() return G.got == 5 end)
check("pega todos, o dourado primeiro", ok and G.order[1] == "GoldenPresent", table.concat(G.order, ",") .. " | " .. say())
check("o que so abre com a tecla tambem", keyed[1].done == true, say())

-- 3) o que nao e presente fica de fora
local santa, _ = newBody("Santa", Vector3.new(150, 3, 150), workspace, 100)
local talk = Instance.new("ProximityPrompt")
talk.ObjectText, talk.ActionText, talk.Parent = "Santa", "Talk", santa.PrimaryPart
G.fire[talk] = function() G.touched.santa = 1 end
gift("CandyShop", Vector3.new(160, 3, 170), { text = "Candy Shop", action = "Open Shop", stuck = true })
gift("GiftPortal", Vector3.new(170, 3, 170), { text = "Krampus", action = "Enter Portal", stuck = true })
gift("Mushroom", Vector3.new(170, 3, 190), { text = "Enoki Mushroom", action = "Gather", stuck = true })
gift("BossChest", Vector3.new(170, 3, 210), { text = "Chest", action = "Open", stuck = true })
newPart("Present", Vector3.new(100, 3, 100), workspace) -- enfeite, sem prompt
runSim(15)
check("loja, portal, conversa, bau, coleta e enfeite ficam de fora", not G.touched.santa and not G.touched.CandyShop and not G.touched.GiftPortal and not G.touched.Mushroom and not G.touched.BossChest and Gift.count == 0, say())

-- 4) guardado por um elfo; outro jogador pega antes; um que nao abre
local elf = W.spawnMob("Christmas Elf", Vector3.new(306, 3, 306), 40)
gift("Present", Vector3.new(300, 3, 300), { guard = function() return W.mobs[elf] ~= nil end })
ok = until_(60, function() return G.got == 6 end)
check("mata quem guarda e pega", ok and W.mobs[elf] == nil, say())
runSim(3)
local lost = gift("Present", Vector3.new(700, 3, 300))
until_(20, function() return string.find(S.status, "presente", 1, true) ~= nil end)
runSim(0.5)
lost.model:Destroy()
kills = S.kills
ok = until_(40, function() return S.kills > kills end)
check("outro pegou antes: volta ao farm", ok and Gift.lost == 1, say())
local stuck = gift("Present", Vector3.new(250, 3, 100), { stuck = true })
until_(30, function() return Gift.failed == 1 end)
kills = S.kills
ok = until_(30, function() return S.kills > kills end)
check("nao abre: desiste por um tempo e segue o farm", ok and Gift.failed == 1, say())
stuck.model:Destroy()

-- 5) aparece no meio de uma viagem: pega e a viagem termina
T.Farm.set(false)
S.farming = true -- so a viagem, sem o ciclo do farm
local arrived
local G1 = G.got
W.busy = true
task.spawn(function() arrived = T.Move.to(Vector3.new(-600, 3, 60), 6, function() return S.farming end) end)
S.farming = false
runSim(0.5)
W.busy = nil
check("a viagem de teste nao ficou presa", arrived ~= nil)
C.Farm.Mobs = {}
T.Farm.set(true)
C.Farm.Mode = "Mobs"
C.Farm.Mobs = { ["Bandit Scout"] = true, BanditScout = true }
until_(10, function() return root().Position.X < 100 end)
gift("Present", root().Position + Vector3.new(0, 0, 150))
ok = until_(40, function() return G.got == G1 + 1 end)
check("no caminho de outra coisa: pega", ok, say())
kills = S.kills
ok = until_(40, function() return S.kills > kills end)
check("e termina a viagem", ok, say())

-- 6) desligado, e dentro da dungeon
C.Farm.Gifts = false
local wait = gift("Present", root().Position + Vector3.new(60, 0, 0))
runSim(10)
check("botao desligado: nao vai", not wait.done, say())
C.Farm.Gifts = true
ok = until_(30, function() return wait.done end)
check("religado: vai", ok, say())
runSim(3)
local d = S.dungeon
S.dungeon = { fake = true }
gift("Present", root().Position + Vector3.new(60, 0, 0))
Gift.read()
check("dentro da dungeon nao larga nada", Gift.due() == nil and Gift.count == 1)
S.dungeon = d
check("fora dela larga", Gift.due() ~= nil)
until_(30, function() return Gift.count == 0 end)

-- 7) o evento: texto na tela, Papai Noel voando e presente com nome que o hub nao conhece
local title = ui("TextLabel", hud, "Evento de Natal termina em:", true)
runSim(3)
check("sabe que o evento comecou", Gift.active and string.find(Gift.line(), "Evento ativo", 1, true) ~= nil, say())
local noel = Instance.new("Model")
noel.Name, noel.Parent = "SantaSleigh", workspace
local sled = newPart("Sled", Vector3.new(0, 80, 500), noel)
local fly = service("RunService").Heartbeat:Connect(function(dt) sled.CFrame = CFrame.new(sled.Position + Vector3.new(20 * dt, 0, 0)) end)
ok = until_(40, function() return S.status == "Seguindo o Papai Noel" end)
check("sem presente a vista: segue o Papai Noel", ok, say())
ok = until_(40, function() return (Vector3.new(sled.Position.X, 0, sled.Position.Z) - Vector3.new(root().Position.X, 0, root().Position.Z)).Magnitude < 100 end)
check("e chega perto", ok, say())
gift("Present", sled.Position - Vector3.new(0, 77, 0))
local n = G.got
ok = until_(30, function() return G.got == n + 1 end)
check("pega o que ele solta", ok, say())
runSim(3)
Gift.lastAt, Gift.followed = -999, 178
ok = until_(60, function() return Gift.followed > 180 end)
kills = S.kills
ok = ok and until_(60, function() return S.kills > kills end)
check("3 minutos sem presente: volta ao farm", ok, say())
fly:Disconnect()
noel:Destroy()
title:Destroy()
runSim(3)
check("fim do evento", not Gift.active and string.find(Gift.line(), "Esperando o próximo evento", 1, true) ~= nil, say())
gift("Crate", Vector3.new(90, 3, 500), { text = "Crate", action = "Collect", stuck = true })
runSim(1)
Gift.calmFor = 700
title = ui("TextLabel", hud, "Christmas Event ends in:", true)
runSim(3)
local crate = gift("ChristmasCrate", root().Position + Vector3.new(0, 0, 60), { text = "Crate" })
check("caixa com Christmas no nome: pega", until_(30, function() return crate.done end), say())
for i = 1, 3 do gift("SnowBundle", Vector3.new(100 + i * 30, 3, 300), { text = "Bundle", action = "Collect" }) end
n = G.got
ok = until_(60, function() return G.got == n + 3 end)
check("nome desconhecido, mas so existe no evento e sao varios: pega", ok, say())
check("o que ja existia antes do evento fica de fora", not G.touched.Crate, say())

-- 8) no meio de um boss nao larga
Gift.hold = true
gift("Present", root().Position + Vector3.new(40, 0, 0))
runSim(0.6)
check("segurado: nao chama", Gift.due() == nil)
Gift.hold = false
local rep = H.Report()
check("relatorio: contagem, jeito e o que foi visto", string.find(rep, "Presentes de Natal: ligado | evento ativo ('Christmas Event ends in:')", 1, true) ~= nil and string.find(rep, "visto: prompt 'Golden Present' 'Open'", 1, true) ~= nil and string.find(rep, "pegou com pedido direto", 1, true) ~= nil, string.match(rep, "Presentes de Natal.-\nSeus"))
T.Farm.set(false)
runSim(3)
check("nenhum erro interno no relatorio", #S.faults == 0, S.faults[1] and S.faults[1].err)
S.unload()
runSim(1)
check("nenhum erro de script", #SIM.errors == 0 and #SIM.warns == 0, (SIM.errors[1] or SIM.warns[1]))

print(("%d de %d testes passaram"):format(passed, passed + failed))
if failed > 0 then error("testes falharam") end


---------------- testes dos presentes de Natal ----------------
-- MEDIDO no relatorio da v51: Workspace.ChristmasGifts.GiftN (atributos From, Ground, SpawnAt, LandAt, Kind, Guarded, Opened), prompt em Hit.ChristmasGift, 'Open',
-- segurar 0.6 s, alcance 10, e Workspace.SantaSleigh. Inventado: tempos de queda, velocidade do treno, quando os outros jogadores abrem e como o guarda protege.
local passed, failed = 0, 0
local function check(name, ok, detail)
    if ok then passed += 1 else
        failed += 1
        print(("FALHOU: %s%s"):format(name, detail ~= nil and "  -> " .. tostring(detail) or ""))
    end
end
print = realPrint
local BASE = workspace:GetServerTimeNow() - SIM.time
local G = { got = 0, order = {}, n = 0, fire = {}, list = {}, touched = {} }
local folder = Instance.new("Folder")
folder.Name, folder.Parent = "ChristmasGifts", workspace
local V = Vector3.new
-- o: gold, fall (segundos ate cair), how "E", guard (mob), stuck, rival (segundos fechado ate outro abrir), off (prompt desligado enquanto o guarda vive)
local function gift(pos, o)
    o = o or {}
    G.n += 1
    local m, p = Instance.new("Model"), Instance.new("ProximityPrompt")
    m.Name = "Gift" .. G.n
    m:SetAttribute("From", pos + V(0, 300, 0))
    m:SetAttribute("Ground", pos)
    m:SetAttribute("Kind", o.gold and "Golden" or "Common")
    m:SetAttribute("SpawnAt", BASE + SIM.time)
    m:SetAttribute("LandAt", BASE + SIM.time + (o.fall or -1))
    if o.guard then m:SetAttribute("Guarded", true) end
    m.Parent = folder
    local hit = newPart("Hit", o.fall and pos + V(0, 300, 0) or pos, m)
    p.Name, p.ObjectText, p.ActionText, p.HoldDuration, p.MaxActivationDistance, p.Parent = "ChristmasGift", o.gold and "Golden Christmas Gift" or "Christmas Gift", "Open", 0.6, 10, hit
    local g = { model = m, part = hit, prompt = p, name = m.Name, o = o, at = SIM.time }
    local function open(mine)
        if g.done then return end
        if mine then
            g.touched = (g.touched or 0) + 1
            if o.stuck or o.guard and W.mobs[o.guard] or SIM.time < g.at + (o.fall or 0) or (root().Position - hit.Position).Magnitude > 10 then return end
            g.mine, G.got = true, G.got + 1
            table.insert(G.order, g.name)
        end
        g.done = true
        m:SetAttribute("Opened", true)
        p.Enabled = false
        task.delay(2, function() m:Destroy() end)
    end
    g.open = open
    if o.how ~= "E" then G.fire[p] = function() open(true) end end
    table.insert(G.list, g)
    return g
end
local npcPrompt = SIM.onPrompt
SIM.onPrompt = function(p) if G.fire[p] then G.fire[p]() elseif not p:IsDescendantOf(folder) then npcPrompt(p) end end
local worldKey = SIM.onKey
SIM.onKey = function(down, key)
    worldKey(down, key)
    if key == "E" and down then for _, g in ipairs(G.list) do if g.o.how == "E" and not g.done and (root().Position - g.part.Position).Magnitude < 10 then g.open(true) end end end
end
service("RunService").Heartbeat:Connect(function()
    for _, g in ipairs(G.list) do
        if g.o.fall and not g.landed and SIM.time >= g.at + g.o.fall then g.landed, g.part.CFrame = true, CFrame.new(g.model:GetAttribute("Ground")) end
        if g.o.rival and SIM.time > g.at + (g.o.fall or 0) + g.o.rival then g.open(false) end
        if g.o.off and not g.done then g.prompt.Enabled = W.mobs[g.o.guard] == nil end
    end
end)
local function until_(limit, fn)
    local t = SIM.time
    while not fn() and SIM.time - t < limit do runSim(0.1) end
    return fn(), SIM.time - t
end
local function clear() for _, g in ipairs(G.list) do if g.model.Parent then g.model:Destroy() end end table.clear(G.list) end

SCRIPT()
runSim(1.5)
local H = genv.__GrimoiresHub
local T, C, S = H._test, H.Config, H.State
local Gift = T.Gift
C.Farm.Mode, C.Farm.Mobs, C.Move.FlySpeed = "Mobs", { Bandit = true }, 110
local function say() return ("%s | %.0f s | peguei %d perdi %d falhas %d abates %d | %s | %s"):format(S.status, SIM.time, Gift.taken, Gift.lost, Gift.failed, S.kills, Gift.line(), table.concat(Gift.notes, " // ")) end
local function free() Gift.sightAt = -999; return until_(20, function() return Gift.since == nil end) end -- fim do evento, sem esperar os 45 s
local function farms() local k = S.kills; return until_(40, function() return S.kills > k end) end

-- 1) desligado nao vai; ligado larga os mobs, pega e so volta depois
local first = gift(V(420, 3, 260))
runSim(3)
check("farm desligado: nao vai", not first.done)
T.Farm.set(true)
local ok, took = until_(40, function() return first.mine end)
check("vai ate o presente e abre", ok and took < 20, say())
local kills = S.kills
runSim(20)
check("no intervalo nao volta para os mobs", S.kills == kills and Gift.since ~= nil, say())
ok = until_(60, function() return S.kills > kills end)
check("sem presente novo, volta ao farm", ok, say())
check("conta e mostra", Gift.taken == 1 and string.find(Gift.line(), "1 pego(s)", 1, true) ~= nil, say())

-- 2) varios: nenhum mob no meio, um deles so abre com a tecla
G.order, kills = {}, S.kills
gift(V(200, 3, 200))
gift(V(240, 3, 230))
gift(V(280, 3, 200), { how = "E" })
gift(V(500, 3, 300), { gold = true })
runSim(1)
kills = S.kills
ok = until_(90, function() return #G.order == 4 end)
check("pega os quatro sem matar nada no meio", ok and S.kills == kills, table.concat(G.order, ",") .. " | " .. say())

-- 3) no meio de uma luta com boss: larga na hora, pega, e o boss so vem depois
free()
local boss = W.spawnMob("Naga", V(100, 3, 100), 100000)
boss:SetAttribute("Boss", true)
C.Farm.Mobs = { Naga = true }
until_(40, function() return string.find(S.status, "Lutando com Naga", 1, true) ~= nil end)
runSim(2)
check("esta lutando com o boss", string.find(S.status, "Lutando com Naga", 1, true) ~= nil, say())
local g = gift(V(330, 3, 300))
ok, took = until_(20, function() return g.mine end)
check("larga o boss e pega", ok and took < 9, took .. " | " .. say())
runSim(3)
local g2 = gift(V(420, 3, 330))
local seen = false
until_(20, function() seen = seen or string.find(S.status, "Naga", 1, true) ~= nil; return g2.mine end)
check("entre um presente e outro nao vai para o boss", g2.mine and not seen, say())
check("relatorio diz o que largou", string.find(H.Report(), "larguei: .-Lutando com Naga") ~= nil, table.concat(Gift.drops, ";"))
free()
ok = until_(30, function() return string.find(S.status, "Lutando com Naga", 1, true) ~= nil end)
check("depois volta para o boss", ok, say())
W.mobs[boss] = nil
boss:Destroy()
C.Farm.Mobs = { Bandit = true }

-- 4) quem bate nele nao tira ele do presente
g = gift(V(600, 3, 100))
until_(10, function() return string.find(S.status, "presente", 1, true) ~= nil end)
local hit = false
local link = service("RunService").Heartbeat:Connect(function() if not g.done and human().Health > 60 then human().Health -= 0.05 end end)
until_(30, function() hit = hit or string.find(S.status, "Revidando", 1, true) ~= nil; return g.mine end)
link:Disconnect()
check("apanhando no caminho: segue para o presente", g.mine and not hit, say())

-- 5) ainda caindo: espera embaixo e abre assim que cai
g = gift(V(500, 3, 200), { fall = 12, rival = 2 })
ok, took = until_(20, function() return g.done end)
check("espera embaixo do que esta caindo e abre antes do outro jogador", g.mine and took < 13.8, took .. " | " .. say())

-- 6) o perto primeiro, e o longe que ja vai estar aberto nao tira ele daqui
clear()
runSim(1)
G.order = {}
local far, near = gift(V(5000, 3, 200), { rival = 10 }), gift(root().Position + V(80, 0, 0))
ok = until_(15, function() return near.mine end)
check("o perto primeiro", ok, say())
until_(20, function() return far.done end)
runSim(3)
check("outro abriu antes: conta como perdido, sem erro", Gift.lost >= 1 and string.find(Gift.notes[#Gift.notes], "outro abriu antes", 1, true) ~= nil, say())

-- 7) com guarda; com guarda e prompt desligado; e um que nao abre
clear()
local elf = W.spawnMob("Christmas Elf", V(306, 3, 306), 40)
g = gift(V(300, 3, 300), { guard = elf })
ok = until_(90, function() return g.mine end)
check("mata quem guarda e abre", ok and W.mobs[elf] == nil, say())
elf = W.spawnMob("Christmas Elf", V(206, 3, 306), 40)
g = gift(V(200, 3, 300), { guard = elf, off = true })
ok = until_(60, function() return g.mine end)
check("prompt desligado enquanto o guarda vive: mata e abre", ok, say())
runSim(1.5)
g = gift(V(250, 3, 100), { stuck = true })
local f0 = Gift.failed
ok = until_(200, function() return Gift.failed >= f0 + 4 end)
free()
check("nao abre: tenta quatro vezes, desiste e volta ao farm", ok and farms(), say())
clear()

-- 8) dentro da dungeon, desligado, e o bau do boss que acabou de morrer
runSim(3)
C.Farm.Gifts = false
g = gift(root().Position + V(60, 0, 0))
runSim(8)
check("botao desligado: nao vai", not g.done, say())
C.Farm.Gifts = true
ok = until_(30, function() return g.mine end)
check("religado: vai", ok, say())
runSim(2)
local d = S.dungeon
S.dungeon = { fake = true }
check("dentro da dungeon nao larga nada", not Gift.focus())
S.dungeon = d

-- 9) o que nao e presente: loja, portal, conversa, bau, coleta
clear()
free()
local function prompt(name, text, action)
    local m, p = Instance.new("Model"), Instance.new("ProximityPrompt")
    m.Name, m.Parent = name, workspace
    p.ObjectText, p.ActionText, p.Parent = text, action, newPart("Box", V(160, 3, 170), m)
    G.fire[p] = function() G.touched[name] = true end
end
prompt("Christmas Merchant", "Christmas Merchant", "Talk")
prompt("CandyShop", "Candy Shop", "Open Shop")
prompt("GiftPortal", "Krampus", "Enter Portal")
prompt("Mushroom", "Enoki Mushroom", "Gather")
prompt("BossChest", "Chest", "Open")
ok = farms()
runSim(5)
check("loja, portal, conversa, bau e coleta ficam de fora", ok and next(G.touched) == nil and Gift.count == 0, (next(G.touched) or "") .. " | " .. say())

-- 10) o treno: anda com ele e fica embaixo do que ele solta, mesmo com um velho bem longe
local title = ui("TextLabel", hud, "Christmas Event ends in:", true)
local noel = Instance.new("Model")
noel.Name, noel.Parent = "SantaSleigh", workspace
local sled = newPart("Santa", V(0, 303, 500), noel)
local fly = service("RunService").Heartbeat:Connect(function(dt) sled.CFrame = CFrame.new(sled.Position + V(40 * dt, 0, 0)) end)
runSim(2)
g = gift(V(100, 3, 500))
until_(30, function() return g.mine end)
far = gift(V(-9000, 3, 500))
ok = until_(40, function() return S.status == "Seguindo o trenó do Papai Noel" end)
check("sem presente que compense: segue o treno", ok, say())
local top = 0
until_(60, function() top = math.max(top, root().Position.Y); return T.Move and (V(sled.Position.X, 0, 500) - V(root().Position.X, 0, root().Position.Z)).Magnitude < 90 end)
runSim(8)
check("e fica perto dele, sem subir a cada troca de destino", (V(sled.Position.X, 0, 500) - V(root().Position.X, 0, root().Position.Z)).Magnitude < 200 and top < 200, ("%d | altura %d | %s"):format((sled.Position - root().Position).Magnitude, top, say()))
local n = 0
for _ = 1, 4 do
    g = gift(V(sled.Position.X, 3, 500 + 60), { fall = 4, rival = 5 })
    until_(12, function() return g.done end)
    n += g.mine and 1 or 0
end
check("pega os que ele solta antes dos outros", n >= 3, n .. " de 4 | " .. say())
runSim(2)
fly:Disconnect()
noel:Destroy()
title:Destroy()
far.model:Destroy()
ok = until_(20, function() return Gift.since == nil end)
check("fim do evento: volta ao farm logo", ok and farms(), say())
check("e avisa que espera o proximo", string.find(Gift.line(), "Esperando o próximo evento", 1, true) ~= nil, say())
-- 11) no meio das missoes de NPC: viagem, conversa, aceite e luta. Nada fica marcado como falha
clear()
C.Farm.Mode, S.blocked = "Auto", {}
local done, t0 = #W.missions, Gift.taken
for i, late in ipairs({ 1.1, 2.3, 3.7, 0.6, 5.2, 7.9, 4.4, 9.1 }) do
    runSim(late)
    g = gift(root().Position + V(i % 2 == 0 and 90 or -70, 0, 60))
    ok = until_(25, function() return g.mine end)
    if not ok then break end
    free()
end
check("larga a missao em qualquer ponto dela", ok and Gift.taken == t0 + 8, say())
ok = until_(240, function() return #W.missions > done end)
check("e a missao continua depois, sem castigo", ok and next(S.blocked) == nil and #T.Park.list == 0, ("%d missoes | %s | %s"):format(#W.missions - done, tostring(next(S.blocked)), say()))
-- 12) de vassoura (a mesma de broom.luau, sem paredes): treno longe e rapido, presentes caindo no caminho
C.Farm.Mode, C.Farm.Mobs = "Mobs", { Bandit = true }
local cam, speed = workspace.CurrentCamera, 0
local function mounted() return LocalPlayer.Character:GetAttribute("Broom") == "Fly" end
W.onKey = function(name)
    if name == "R" then
        task.delay(0.3, function()
            local on = not mounted()
            LocalPlayer.Character:SetAttribute("Broom", on and "Fly" or nil)
            W.hover, speed = on, 0
        end)
    end
    return name == "R" or name == "W" or name == "Q" or name == "S"
end
local ride = service("RunService").Stepped:Connect(function(_, dt)
    if not mounted() then return end
    speed = SIM.keysDown.W and SIM.keysDown.Q and math.min(138, speed + 120 * dt) or math.max(0, speed - 300 * dt)
    local new = root().Position + cam.CFrame.LookVector * speed * dt
    root().CFrame = CFrame.new(new.X, math.max(new.Y, 3), new.Z)
end)
T.Broom.fails, T.Broom.nextAt, T.Broom.offAt = 0, -99, -99
local at = root().Position
noel = Instance.new("Model")
noel.Name, noel.Parent = "SantaSleigh", workspace
sled = newPart("Santa", V(at.X + 900, 303, at.Z), noel)
fly = service("RunService").Heartbeat:Connect(function(dt) sled.CFrame = CFrame.new(sled.Position + V(70 * dt, 0, 0)) end)
runSim(1)
g = gift(V(at.X + 500, 3, at.Z))
local fast = 0
until_(30, function() fast = math.max(fast, speed); return g.mine end)
check("de vassoura: vai e abre", g.mine and fast > 100, fast .. " | " .. say())
local n2, high, mounts = 0, 0, 0
for i = 1, 8 do
    g = gift(V(sled.Position.X, 3, at.Z + (i % 2 == 0 and 120 or -120)), { fall = 3, rival = 6 })
    until_(14, function() high = math.max(high, root().Position.Y); return g.done end)
    n2 += g.mine and 1 or 0
end
check("de vassoura: acompanha o treno e pega o que ele solta", n2 >= 6, n2 .. " de 8 | " .. say())
check("trocar de destino no ar nao vai subindo sem fim", high < 260, high)
fly:Disconnect()
noel:Destroy()
free()
ride:Disconnect()
if mounted() then LocalPlayer.Character:SetAttribute("Broom", nil); W.hover = nil end
local rep = H.Report()
check("relatorio: contagem, jeito, duracao, treno e os atributos crus", string.find(rep, "Presentes de Natal: ligado | evento parado ('Christmas Event ends in:')", 1, true) ~= nil and string.find(rep, "peguei, ", 1, true) == nil
    and string.find(rep, "pedido direto", 1, true) ~= nil and string.find(rep, "segundos fechado depois de cair: ", 1, true) ~= nil and string.find(rep, "comum com guarda: Gift", 1, true) ~= nil and string.find(rep, "relogio do servidor 100", 1, true) ~= nil,
    string.match(rep, "Presentes de Natal.-\nSeus"))
T.Farm.set(false)
runSim(3)
check("nenhum erro interno no relatorio", #S.faults == 0, S.faults[1] and S.faults[1].err)
S.unload()
runSim(1)
check("nenhum erro de script", #SIM.errors == 0 and #SIM.warns == 0, (SIM.errors[1] or SIM.warns[1]))

print(("%d de %d testes passaram"):format(passed, passed + failed))
if failed > 0 then error("testes falharam") end

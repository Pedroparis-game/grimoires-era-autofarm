---------------- testes da Mana Dungeon: matar os NPCs e pegar o pergaminho ----------------
-- MEDIDO no print do Pedro: prompt com "Gnome Scroll", "Take" e a tecla E. MEDIDO nos relatorios: Workspace.ManaDungeon so existe com ela aberta.
-- MEDIDO no relatorio da v36: os nomes ManaDungeonMap, Map.<NN_nome>, DungeonSpawns, DungeonExit, LeaveDungeon e Rotulo_Salas, e os atributos DungeonTimer e
-- DungeonEnemies. MEDIDO pelo Pedro: ela fica no ceu, e solto fora do piso ele cai no vazio e morre. INVENTADO aqui: tamanho e lugar das salas, quando os NPCs nascem, a vida deles, o formato da conta de salas, e a vassoura andar la dentro.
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
LocalPlayer:SetAttribute("PlayerLevel", 2370)

-- salas grandes e longe uma da outra, com pecas em varios andares: foi assim que a v36 juntou 1500 pontos de piso e nao saiu da primeira
local AT = Vector3.new(5000, 0, 5000)
local HALL = Vector3.new(1200, 0, 600) -- a sala dos baus, depois da do boss
local SIDE = Vector3.new(600, 40, -250) -- um corredor fora do caminho
local ROOMS = { Vector3.new(0, 0, 0), Vector3.new(300, 0, 0), Vector3.new(300, 0, 300), Vector3.new(600, 0, 300), Vector3.new(600, 0, 600), Vector3.new(900, 0, 600) }
local NAMES_ = { "01_Sala3", "02_Sala1", "03_Sala2", "04_Sala1", "05_Sala3", "06_Boss" }
local screen = Instance.new("ScreenGui")
screen.Name, screen.Parent = "Dungeon", playerGui
local board = ui("Frame", screen, "", false)
local title = place(ui("TextLabel", board, "ROOMS"), 560, 40, 120, 16)
title.Name = "Rotulo_Salas"
local count = place(ui("TextLabel", board, "0/6"), 560, 60, 60, 16)
local clock = place(ui("TextLabel", board, "TIME LEFT"), 660, 40, 120, 16)
local D
-- um bau: model com corpo, letreiro em cima e o prompt medido ('Chest' 'Open'). stay: continua la depois de aberto, e so o premio muda
local function box(at, parent, label, o)
    local m = Instance.new("Model")
    m.Name, m.Parent = "MapChest", parent
    local body = newPart("Body", at, m)
    if label then
        local bill = Instance.new("BillboardGui")
        bill.Parent = body
        ui("TextLabel", bill, label)
    end
    local prompt = Instance.new("ProximityPrompt")
    prompt.Name, prompt.ObjectText, prompt.ActionText, prompt.Parent = "MapChest", "Chest", "Open", body
    D.boxes[prompt] = { label = label or "sem nome", model = m, stay = o and o.stay, open = not (o and o.shut) }
    return prompt
end
local function piece(parent, name, pos, size)
    local p = newPart(name, pos, parent)
    p.Size, p.Anchored = size, true
    return p
end
local function holder(class, name, parent)
    local f = Instance.new(class)
    f.Name, f.Parent = name, parent
    return f
end
local mapChests = holder("Folder", "MapChests", workspace)
-- o: chests = nomes nos letreiros dos baus do fim, inMap (eles ficam em MapChests), stay, quiet (a tela nao diz que acabou), map (nome), plain (salas sem numero), noBroom, scroll = { room, name, at (salas limpas para ele nascer) }, mob = nome dos NPCs, all (os NPCs de cada sala nascem quando ele passa, sem esperar a anterior)
local function dungeon(o)
    for m in pairs(W.mobs) do W.mobs[m] = nil; m:Destroy() end
    if D and not D.over then D.folder:Destroy() end
    D = { o = o, cleared = 0, loaded = {}, woke = {}, mobs = {}, taken = {}, opened = 0, far = 0, kills = 0, rides = 0, seats = 0, exits = 0, voids = 0, low = 0 }
    for _, c in ipairs(mapChests:GetChildren()) do c:Destroy() end
    D.folder = holder("Model", o.map or "ManaDungeonMap", workspace)
    D.rooms, D.spawns = holder("Folder", "Map", D.folder), holder("Folder", "DungeonSpawns", D.folder)
    local door = piece(D.folder, "DungeonExit", AT + Vector3.new(-90, 3, 0), Vector3.new(4, 8, 4))
    D.exit = Instance.new("ProximityPrompt")
    D.exit.Name, D.exit.ObjectText, D.exit.ActionText, D.exit.Parent = "LeaveDungeon", "Mana Dungeon", "Leave Dungeon", door
    -- Tres lugares de bau no fim. INVENTADO: onde fica a sala, o objeto de cada bau e o texto da contagem do tesouro.
    D.spots = holder("Folder", "Chests", D.folder)
    for n = -1, 1 do piece(D.spots, "Spot", AT + HALL + Vector3.new(n * 20, 0, 0), Vector3.new(4, 1, 4)) end
    for i = 1, 3 do piece(D.spots, "Spot", AT + ROOMS[i] + Vector3.new(-50, 0, -50), Vector3.new(4, 1, 4)) end -- lugares de bau nas salas
    D.side = holder("Folder", "Tuneis", D.rooms)
    for x = 0, 600, 60 do piece(D.side, "Chao", AT + Vector3.new(x, 40, -250), Vector3.new(60, 2, 12)) end
    title.Name, count.Text, board.Visible = o.map and "Outro" or "Rotulo_Salas", "0/6", true
    clock.Text, count.Visible, D.boxes, D.got, D.pressed = "TIME LEFT", true, {}, {}, 0
    LocalPlayer:SetAttribute("DungeonTimer", 1786)
    root().CFrame, W.moveTarget, W.hover = CFrame.new(AT + Vector3.new(0, 3, 0)), nil, true
    root().AssemblyLinearVelocity = Vector3.zero
end
local function out()
    board.Visible = false
    LocalPlayer:SetAttribute("DungeonTimer", nil)
    D.folder:Destroy()
    D.over, W.hover = true, false
    root().CFrame = CFrame.new(Vector3.new(0, 3, 0))
end
local function scroll()
    local s = D.o.scroll
    local p = newPart("Support", AT + (s.side and SIDE or ROOMS[s.room] + Vector3.new(70, 1.5, -60)), D.folder)
    local prompt = Instance.new("ProximityPrompt")
    prompt.ObjectText, prompt.ActionText, prompt.HoldDuration = s.name or "Gnome Scroll", s.action or "Take", s.hold or 0
    prompt.Parent = p
    D.prompt = prompt
end
-- Fisica de la dentro: piso so nas salas (quatro andares, de 31 em 31 studs), nada entre elas, e sem colisao ele atravessa o piso.
local function floorUnder(at, reach) -- altura do piso mais alto entre at.Y e at.Y - reach
    for i, r in ipairs({ HALL, table.unpack(ROOMS) }) do
        if (i == 1 or D.loaded[i - 1]) and math.abs(at.X - AT.X - r.X) <= 100 and math.abs(at.Z - AT.Z - r.Z) <= 100 then
            for y = 93, 0, -31 do if y <= at.Y and y >= at.Y - reach then return y end end
        end
    end
    return nil
end
local plain = INST[workspace].extra.Raycast
INST[workspace].extra.Raycast = function(self, origin, ray, params)
    if not D or D.over or ray.X ~= 0 or ray.Z ~= 0 then return plain(self, origin, ray, params) end
    local y = floorUnder(origin, -ray.Y)
    return y and { Position = Vector3.new(origin.X, y, origin.Z), Normal = Vector3.new(0, 1, 0), Instance = W.ground } or nil
end
local function mounted() return LocalPlayer.Character ~= nil and LocalPlayer.Character:GetAttribute("Broom") == "Fly" end
W.ownBroom = true -- a vassoura deste arquivo e outra
W.onKey = function(name)
    if name ~= "R" then return false end
    if D and not D.over then
        D.seats += 1
        if D.o.noBroom then return true end
    end
    local on = not mounted()
    task.delay(0.3, function() if LocalPlayer.Character then LocalPlayer.Character:SetAttribute("Broom", on and "Fly" or nil); W.hover = on or not D.over end end)
    return true
end
service("RunService").Heartbeat:Connect(function(dt)
    local me = root()
    if not me then return end
    if mounted() and SIM.keysDown.W and SIM.keysDown.Q then -- MEDIDO: segue a camera, uns 100 studs por segundo em viagem curta
        local new = me.Position + workspace.CurrentCamera.CFrame.LookVector * 100 * dt
        me.CFrame = CFrame.lookAt(new, new + me.CFrame.LookVector)
        if D and not D.over then D.rides += dt end
    end
    if not D or D.over then return end
    for i, r in ipairs(ROOMS) do
        local d = (AT + r - me.Position).Magnitude
        if not D.loaded[i] and d < 700 then -- o jogo carrega aos poucos
            D.loaded[i] = true
            local room = holder("Model", D.o.plain and "Area" or NAMES_[i], D.rooms)
            for x = -80, 80, 40 do
                for z = -80, 80, 40 do
                    for y = 0, 3 do piece(room, "Tile", AT + r + Vector3.new(x, y * 31 - 1, z), Vector3.new(40, 2, 40)) end
                end
            end
            piece(room, "Wall", AT + r + Vector3.new(100, 45, 0), Vector3.new(2, 90, 200))
            for n = 1, 3 do piece(D.spawns, "Spawn", AT + r + Vector3.new(n * 9 - 18, 0, 15), Vector3.new(4, 1, 4)) end
        end
        if not D.woke[i] and d < 90 and (D.o.all or D.cleared >= i - 1) then
            D.woke[i] = 3
            for n = 1, 3 do
                local m = W.spawnMob(i == 6 and n == 3 and "Bandit Chief" or D.o.mob or "Bandit Mage", AT + r + Vector3.new(n * 9 - 18, 3, 15), D.o.weak and 10 or 40)
                if i == 6 and n == 3 then m:SetAttribute("Boss", true) end
                D.mobs[m] = i
            end
            LocalPlayer:SetAttribute("DungeonEnemies", 3)
        end
    end
    if not mounted() then
        local y = me.CanCollide and floorUnder(me.Position - Vector3.new(0, 2, 0), 1.5)
        local v = me.AssemblyLinearVelocity and me.AssemblyLinearVelocity.Y or 0
        if y and v <= 0 then
            local at = Vector3.new(me.Position.X, y + 3, me.Position.Z)
            me.CFrame = CFrame.lookAt(at, at + me.CFrame.LookVector)
            me.AssemblyLinearVelocity = Vector3.zero
        else -- o voo do script zera isso a cada quadro
            v -= 196 * dt
            local at = me.Position + Vector3.new(0, v * dt, 0)
            me.CFrame = CFrame.lookAt(at, at + me.CFrame.LookVector)
            me.AssemblyLinearVelocity = Vector3.new(0, v, 0)
        end
        D.low = math.min(D.low, me.Position.Y)
        if me.Position.Y < -120 and human().Health > 0 then D.voids += 1; human().Health = 0 end
    end
    if D.cleared == 6 and not D.ended then
        D.ended = SIM.time
        if not D.o.quiet then clock.Text = "TREASURE 1:58" end
        for n, label in ipairs(D.o.chests or {}) do box(AT + HALL + Vector3.new((n - 2) * 20, 2, 0), D.o.inMap and mapChests or D.spots, label, D.o) end
    end
    local s = D.o.scroll
    if s and s.side and not D.prompt and (AT + SIDE - me.Position).Magnitude < 160 then scroll() end -- so carrega de perto
    if s and not s.side and not D.prompt and D.loaded[s.room] and D.cleared >= (s.at or 0) then scroll() end
end)
W.damage = function(m)
    local d = W.mobs[m]
    d.hum.Health = math.max(0, d.hum.Health - 10)
    if d.hum.Health > 0 then return end
    W.mobs[m] = nil
    local i = D and D.mobs[m]
    D.kills += 1
    if i then
        D.woke[i] -= 1
        LocalPlayer:SetAttribute("DungeonEnemies", D.woke[i])
        if D.woke[i] == 0 then D.cleared += 1; count.Text = D.cleared .. "/6" end
    end
    task.delay(1, function() m:Destroy() end)
end
local asked, answer = place(ui("Frame", hud, "", false), 400, 400, 400, 200), nil
answer = place(ui("TextButton", asked, "Protect them 1"), 420, 420, 300, 30)
local pressed = 0
answer.Activated:Connect(function() pressed += 1 end)
SIM.onPrompt = function(p)
    if p.Parent and (p.Parent.Position - root().Position).Magnitude > p.MaxActivationDistance then D.far += 1; return end
    if p == D.exit then D.exits += 1; out(); return end
    local b = D.boxes[p]
    if b then
        D.pressed += 1
        if not b.open or b.label ~= "sem nome" and b.label ~= LocalPlayer.Name then return end
        b.open = false
        table.insert(D.got, { name = b.label, at = SIM.time })
        LocalPlayer:SetAttribute("Yens", (LocalPlayer:GetAttribute("Yens") or 0) + 1500)
        if not b.stay then b.model:Destroy() end
        return
    end
    if p ~= D.prompt then D.opened += 1; return end
    if D.o.scroll.deaf and D.far + #D.taken < 1 and not D.heard then D.heard = true; return end -- o primeiro pedido se perde
    table.insert(D.taken, p.ObjectText)
    if D.o.scroll.asks then asked.Visible = true end
    p.Parent:Destroy()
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
local Dg = T.Dungeon
C.Safety.AntiAfk, C.Prize.Auto, C.Codes.Auto = false, false, false
C.Farm.Mode, C.Move.FlySpeed, C.Farm.Stuck = "Current", 60, "Stay"
W.mobDps = 0
local function log() return (D.voids > 0 and "CAIU NO VAZIO | " or "") .. ("%s | salas %d | mortos %d | %s | %s | %s | montou %d vez(es), %.0f s andando"):format(S.status, D.cleared, D.kills, table.concat(Dg.takes, " // "),
    table.concat(Dg.log, " // "), table.concat(Dg.trail, " // "), D.seats, D.rides) end
local function start(o)
    T.Farm.set(false)
    T.Move.stop()
    S.dungeon, S.skipMob = nil, {}
    T.Move.goal, T.Move.landing, T.Move.ground = nil, nil, nil
    T.Move.release()
    T.Broom.nextAt, T.Broom.fails = -99, 0
    table.clear(Dg.takes)
    table.clear(Dg.log)
    pressed, asked.Visible = 0, false
    human().Health = 100
    if LocalPlayer.Character then LocalPlayer.Character:SetAttribute("Broom", nil) end
    dungeon(o)
    runSim(0.5)
end

check("vem ligado", C.Farm.Dungeon == true)

-- 1) a dungeon do relatorio: vai de sala em sala na ordem, de vassoura, pega o pergaminho no caminho e volta para a missao no fim
other.Name = "OutroPlayer"
start({ scroll = { room = 4 }, chests = { "OutroPlayer", "Tester", "OutroPlayer" } })
box(AT + ROOMS[3] + Vector3.new(60, 2, 60), mapChests)
T.Farm.set(true)
local ok, took = until_(240, function() return D.cleared == 6 end)
check("passa da primeira sala e limpa as seis", ok and D.kills == 18, ("%.0f s | "):format(took) .. log())
check("de vassoura entre as salas", D.rides > 5 and took < 150, ("%.0f s | "):format(took) .. log())
check("pega o pergaminho no caminho", D.taken[1] == "Gnome Scroll" and Dg.scrolls == 1, log())
check("abre o bau que estava numa sala, no caminho", #D.got == 1 and D.got[1].name == "sem nome" and Dg.chests == 1, log())
ok = until_(60, function() return #D.got == 2 end)
check("acabou: vai a sala dos baus e abre o que tem o nome dele", ok and D.got[2].name == "Tester" and D.got[2].at - D.ended < 40, ("%.0f s | "):format(SIM.time - D.ended) .. log())
runSim(20)
check("nao mexe no bau dos outros nem em mais nada", D.pressed == 2 and D.opened == 0 and D.exits == 0, D.pressed .. " " .. D.opened .. " " .. D.exits)
check("em nenhum momento despenca", D.voids == 0 and D.low > -30, D.low)
check("le a conta de salas e as salas pelo nome", S.dungeon ~= nil and until_(3, function() return S.dungeon.cur == 6 end) and S.dungeon.max == 6 and S.dungeon.roomCount == 6, log())
check("na ordem dos numeros", string.find(Dg.trail[1] or "", "01_Sala3", 1, true) == 1 and string.find(Dg.trail[2] or "", "02_Sala1", 1, true) == 1, table.concat(Dg.trail, " // "))
local text = H.Report()
check("relatorio: o que tinha la dentro", string.find(text, "pegou: Gnome Scroll | 'Take'", 1, true) ~= nil and string.find(text, "npc: Bandit Mage | nivel", 1, true) ~= nil
    and string.find(text, "prompt: 'Chest' 'Open'", 1, true) ~= nil and string.find(text, "tela: 'ROOMS'", 1, true) ~= nil and string.find(text, "objeto: Model 06_Boss", 1, true) ~= nil
    and string.find(text, "sala 01_Sala3: ", 1, true) ~= nil and string.find(text, "bau: Workspace.MapChests.MapChest.Body.MapChest | sem dono | antes do fim", 1, true) ~= nil, string.match(text, "Mana Dungeon: .-\nMortes"))
local boar = W.spawnMob("Gale Deserter", Vector3.new(60, 3, 0), 40)
out()
W.setQuest("Gale Deserter", "Gale Deserters", 50)
ok = until_(40, function() return W.mobs[boar] == nil end)
check("saiu da dungeon: volta para a missao sozinho", ok and S.dungeon == nil and #Dg.log == 1, log())
W.quest = nil
show()

-- 1b) o bau continua la depois de aberto, fica em MapChests e o letreiro nao diz de quem e; e a tela nao diz que a dungeon acabou
for _, o in ipairs({ { inMap = true, stay = true, chests = { "Bau", "sem nome" } }, { quiet = true, chests = { "Tester" } } }) do
    start(o)
    if o.quiet then count.Text, title.Name = "", "Outro"; count.Visible = false end
    T.Farm.set(true)
    ok = until_(400, function() if o.quiet then count.Text = "" end; return #D.got > 0 end)
    check(o.quiet and "a tela nao disse que acabou: passa pelas salas e vai aos baus" or "bau que continua la: vale o premio", ok and SIM.time - D.ended < 100, D.ended and SIM.time - D.ended .. " " .. log() or log())
    local n = D.pressed
    runSim(30)
    check("e nao fica apertando bau aberto", #D.got == 1 and D.pressed - n <= 12 and D.voids == 0, D.pressed .. " " .. n .. " " .. log())
end

-- 1c) o pergaminho num corredor que so carrega de perto; NPCs que morrem num golpe, sem posicao de combate escolhida ainda
C.Combat.Best, T.Combat.id = "", nil
table.clear(T.Combat.log)
C.Farm.ScrollFirst = false
start({ weak = true, chests = { "Tester" }, scroll = { side = true, name = "Salamander Scroll" } })
T.Farm.set(true)
ok, took = until_(400, function() return #D.taken > 0 end)
check("procura o pergaminho nos corredores depois das salas", ok and D.cleared == 6 and SIM.time - D.ended < 140, ("%.0f s | "):format(took) .. log())
check("e ja tinha aberto o bau dele", #D.got == 1 and D.got[1].name == "Tester", log())
check("golpe que mata conta para a posicao", string.find(table.concat(T.Combat.log, " ; "), " 0 acertos", 1, true) == nil, table.concat(T.Combat.log, " ; "))
check("o boss de la nao muda o lugar do boss do mapa", T.Store.position("mobs", "Bandit Chief") == nil, tostring(T.Store.position("mobs", "Bandit Chief")))

C.Farm.ScrollFirst = true

-- 1d) pedido do Pedro: antes de matar, ver se tem o pergaminho e ir direto nele
for _, o in ipairs({ { scroll = { room = 5 } }, { scroll = { side = true, name = "Salamander Scroll" }, all = true } }) do
    start(o)
    T.Farm.set(true)
    local where = o.all and "num corredor, com os NPCs das salas ja acordados" or "numa sala do fim"
    ok, took = until_(150, function() return #D.taken > 0 end)
    check("pega antes de matar qualquer um, " .. where, ok and D.kills == 0 and took < 60, ("%.0f s | "):format(took) .. log())
    ok, took = until_(300, function() return D.cleared == 6 end)
    check("depois volta e limpa tudo, " .. where, ok and D.kills == 18 and D.voids == 0 and #D.taken == 1, ("%.0f s | "):format(took) .. log())
    if not o.all then check("comecando pela primeira sala", string.find(Dg.trail[1] or "", "01_Sala3", 1, true) == 1, table.concat(Dg.trail, " // ")) end
end
start({ all = true })
T.Farm.set(true)
ok, took = until_(150, function() return D.kills > 0 end)
check("nao tem pergaminho: olha tudo e so entao luta, da primeira sala", ok and S.dungeon.sweep == nil and took < 100 and (AT + ROOMS[1] - root().Position).Magnitude < 150, ("%.0f s | "):format(took) .. log())
ok = until_(300, function() return D.cleared == 6 end)
check("e limpa as seis", ok and D.voids == 0, log())
text = H.Report()
check("relatorio: o que a procura achou", string.find(text, "procura: terminou | passada: StreamingEnabled nil, ", 1, true) ~= nil, string.match(text, "Mana Dungeon: .-\nMortes"))
-- 1e) relatorio da v41: farm desligado, ele aperta "Ja estou na dungeon"; e, aberto o bau dele, o jogo leva ele para fora
start({ scroll = { room = 5 }, chests = { "Tester" } })
Dg.toggle()
ok, took = until_(150, function() return #D.taken > 0 end)
check("comecou pelo botao: tambem procura antes de lutar", ok and D.kills == 0, ("%.0f s | "):format(took) .. log())
ok = until_(300, function() return #D.got > 0 end)
D.folder.Name = "Longe"
root().CFrame = CFrame.new(Vector3.new(0, 3, 0))
W.hover = false
D.over = true
runSim(1.5)
check("levado para fora: larga a dungeon na hora e nao voa de volta", ok and S.dungeon == nil and root().Position.Magnitude < 60 and string.find(Dg.log[1] or "", "depois do bau do fim", 1, true) ~= nil, tostring(root().Position) .. " " .. log())
D.folder:Destroy()
workspace.StreamingEnabled = false
start({ scroll = { room = 3, at = 2 } })
T.Farm.set(true)
ok, took = until_(150, function() return D.kills > 0 end)
check("o jogo manda tudo de uma vez: nao perde tempo passando", ok and took < 20, ("%.0f s | "):format(took) .. log())
ok = until_(200, function() return #D.taken > 0 end)
check("nasceu no meio da luta: larga os NPCs e pega", ok and D.cleared == 2 and string.find(S.dungeon.first or "", "ja lutando", 1, true) ~= nil, tostring(S.dungeon.first) .. " " .. log())
workspace.StreamingEnabled = nil

-- 2) a vassoura nao monta la dentro: a pe ele nao atravessa o vazio entre as salas, mas tambem nao cai. Depois ela volta, e ele termina
start({ noBroom = true, scroll = { room = 1, name = "Undine Scroll", at = 5, deaf = true } })
T.Farm.set(true)
runSim(90)
check("sem vassoura: fica no piso, nao voa e nao cai no vazio", D.voids == 0 and D.rides == 0 and D.low > -5 and floorUnder(root().Position, 5) ~= nil, ("menor altura %.0f | "):format(D.low) .. log())
D.o.noBroom = nil
ok, took = until_(600, function() return #D.taken > 0 end)
check("ela voltou: vai, volta e pega o que nasceu depois", ok and D.taken[1] == "Undine Scroll" and D.rides > 0 and D.voids == 0, ("%.0f s | "):format(took) .. log())

-- 3) fica mais de 3 minutos la dentro sem o painel na tela: continua valendo
start({ scroll = { room = 6, name = "Sylph Scroll", at = 99 } })
T.Farm.set(true)
until_(5, function() return S.dungeon ~= nil end)
board.Visible = false
runSim(240)
check("sem o painel, estar no mapa dela basta", S.dungeon ~= nil and #Dg.log == 0 and D.cleared == 6, log())

-- 4) texto em portugues, com o espirito perguntando
start({ scroll = { room = 2, name = "Pergaminho do Gnomo", action = "Pegar", asks = true } })
T.Farm.set(true)
ok, took = until_(200, function() return #D.taken > 0 end)
check("em portugues tambem", ok, ("%.0f s | "):format(took) .. log())
runSim(3)
local still = root().Position
runSim(10)
check("o espirito perguntou: fica parado e nao responde", pressed == 0 and (root().Position - still).Magnitude < 1 and string.find(S.status, "esperando voc", 1, true) ~= nil, pressed .. " " .. log())
asked.Visible = false
local before = D.kills
ok = until_(60, function() return D.kills > before end)
check("respondida: volta a matar", ok, log())

-- 5) salas sem numero no nome: segue pelo piso
start({ plain = true, scroll = { room = 2 } })
T.Farm.set(true)
ok, took = until_(900, function() return #D.taken > 0 end)
check("sem numero nas salas: segue pelo piso", ok, ("%.0f s | "):format(took) .. log())

-- 6) o jogo mudou o nome do mapa e do painel: nao comeca sozinho, o botao comeca, e termina quando ele sai dela
INST[workspace].extra.GetPartBoundsInRadius = function(_, at, r)
    local list = {}
    for _, p in ipairs(workspace:GetDescendants()) do if p:IsA("BasePart") and (p.Position - at).Magnitude < r then table.insert(list, p) end end
    return list
end
start({ map = "Instance7", mob = "Cave Thing", scroll = { room = 1, name = "Sylph Scroll" } })
T.Farm.set(true)
runSim(5)
check("sem reconhecer nao comeca sozinho", S.dungeon == nil and D.kills == 0, log())
T.Farm.set(false)
Dg.toggle()
ok, took = until_(200, function() return #D.taken > 0 and D.kills >= 3 end)
check("pelo botao: mata e pega", ok and S.dungeon.loose == true, ("%.0f s | "):format(took) .. log())
out()
boar = W.spawnMob("Gale Deserter", Vector3.new(600, 3, 0), 40)
W.setQuest("Gale Deserter", "Gale Deserters", 50)
ok, took = until_(40, function() return W.mobs[boar] == nil end)
check("saiu: larga a dungeon e volta a viajar de vassoura", ok and S.dungeon == nil and took < 25, ("%.0f s | "):format(took) .. log())
W.quest = nil
show()

-- 7) desligar o farm: ele tem que ficar de pe num piso, com colisao, e nunca cair. Foi assim que o Pedro perdeu a dungeon dele com a v36
local function gap() -- entre duas salas, sem nada embaixo
    return D.cleared >= 1 and floorUnder(root().Position, 1000) == nil
end
local function safe()
    local t = SIM.time
    local ok = until_(40, function() return T.Move.landing == nil and T.Move.goal == nil and not T.Move.sunk end)
    local took = SIM.time - t
    local at = root() and root().Position
    runSim(5)
    local y = at and floorUnder(root().Position, 4)
    return ok and D.voids == 0 and y ~= nil and at.Y - y - 3 <= 2 and math.abs(root().Position.Y - y - 3) < 0.1 and root().CanCollide and (root().Position - at).Magnitude < 2 and not mounted(),
        ("%.0f s ate soltar em %s, andar %s, menor altura %.0f | "):format(took, at and ("%.0f %.0f %.0f"):format(at.X - AT.X, at.Y, at.Z - AT.Z) or "nada", tostring(y), D.low) .. log()
end
for _, by in ipairs({ "vassoura" }) do
    start({})
    T.Farm.set(true)
    ok = until_(120, function() return gap() and mounted() and SIM.keysDown.W end)
    T.Farm.set(false)
    local well, d = safe()
    check("desligou no vazio entre duas salas, de " .. by .. ": para em pe num piso", ok and well, d)
    T.Farm.set(true)
    ok, took = until_(200, function() return D.cleared == 6 end)
    check("e ligando de novo segue de onde estava, de " .. by, ok and D.voids == 0 and #Dg.log == 0, ("%.0f s | "):format(took) .. log())
end
start({})
T.Farm.set(true)
ok = until_(60, function() return S.dungeon and S.dungeon.sweep and S.dungeon.sweep.places >= 2 and floorUnder(root().Position, 1000) == nil end)
T.Farm.set(false)
local fine, said = safe()
check("desligou no vazio durante a procura: para em pe num piso", ok and fine, tostring(ok) .. " " .. said)
start({})
C.Combat.Best, T.Combat.id = "2/Deep", nil
T.Farm.set(true)
ok = until_(60, function() return T.Move.sunk ~= nil and root().Position.Y < -2 end)
T.Farm.set(false)
local well, detail = safe()
check("desligou batendo por baixo do mob: sobe e fica em pe", ok and well, tostring(ok) .. " " .. detail)
T.Farm.set(true)
until_(5, function() return S.dungeon ~= nil end)
Dg.toggle()
runSim(5)
check("parada pelo botao: para o farm e nao voa para a missao", not S.farming and S.dungeon ~= nil and D.voids == 0, log())
Dg.toggle()
runSim(1)
check("e o botao liga de novo", S.farming and S.dungeon ~= nil, log())
T.Farm.set(false)
out()
runSim(1)
S.dungeon = nil
local giver = newBody("Bandit Quest Giver", Vector3.new(30, 3, 0), givers, 100)
Dg.toggle()
check("fora da dungeon o botao nao comeca", S.dungeon == nil and string.find(S.hint or "", "fora da dungeon", 1, true) ~= nil, tostring(S.hint))
giver:Destroy()

-- 8) desligada: o hub nao faz nada disso
start({ scroll = { room = 1 } })
C.Farm.Dungeon = false
T.Farm.set(true)
runSim(15)
check("desligada: nao pega nada", #D.taken == 0 and S.dungeon == nil, log())
C.Farm.Dungeon = true

-- 9) acabou e o jogo nao tirou ele de la: passados os 2 minutos do tesouro, sai pelo prompt da saida
start({ scroll = { room = 6, name = "Sylph Scroll" } })
T.Farm.set(true)
ok = until_(300, function() return D.cleared == 6 end)
local doneAt = SIM.time
ok = ok and until_(300, function() return D.exits > 0 end)
check("fim: pega o pergaminho e so depois do tesouro usa a saida", ok and SIM.time - doneAt > 120 and SIM.time - doneAt < 200 and #D.taken == 1, tostring(SIM.time - doneAt) .. " " .. log())

-- 10) fechar o hub no vazio: tambem leva ate um piso antes
start({})
T.Farm.set(true)
ok = until_(120, gap)
task.spawn(S.unload)
ok = ok and until_(40, function() return not S.running end)
runSim(5)
check("fechou no vazio: so termina com ele num piso", ok and D.voids == 0 and floorUnder(root().Position, 4) ~= nil and root().CanCollide, tostring(root().Position) .. " " .. log())
check("nenhum erro de script", #SIM.errors == 0 and #S.faults == 0, SIM.errors[1] or S.faults[1] and S.faults[1].err)
print(("%d de %d testes passaram"):format(passed, passed + failed))
if failed > 0 then error("testes falharam") end

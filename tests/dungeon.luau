---------------- testes da Mana Dungeon: matar os NPCs e pegar o pergaminho ----------------
-- MEDIDO no print do Pedro: prompt com "Gnome Scroll", "Take" e a tecla E. MEDIDO nos relatorios: Workspace.ManaDungeon so existe com ela aberta.
-- Da wiki: seis salas, "Rooms Cleared", inimigos Bandit. INVENTADO aqui: tamanho e lugar das salas, os nomes dentro da pasta, quando os NPCs nascem, a
-- vida deles e a tela. Passar aqui nao prova que ele acha o caminho no jogo.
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

local AT = Vector3.new(5000, 0, 5000)
local ROOMS = { Vector3.new(0, 0, 0), Vector3.new(140, 0, 0), Vector3.new(140, 0, 140), Vector3.new(280, 0, 140), Vector3.new(280, 0, 280), Vector3.new(420, 0, 280) }
local board = ui("Frame", hud, "", false)
local title = place(ui("TextLabel", board, "Rooms Cleared"), 560, 40, 120, 16)
local count = place(ui("TextLabel", board, "0/6"), 560, 60, 60, 16)
local D
local function piece(name, pos, size)
    local p = newPart(name, pos, D.folder)
    p.Size, p.Anchored = size, true
    return p
end
-- o: name (pasta), scroll = { room, name, at (salas limpas para ele nascer) }, mob = nome dos NPCs, title = texto do contador
local function dungeon(o)
    for m in pairs(W.mobs) do W.mobs[m] = nil; m:Destroy() end
    if D then D.folder:Destroy() end
    D = { o = o, cleared = 0, loaded = {}, woke = {}, mobs = {}, taken = {}, opened = 0, far = 0, kills = 0 }
    D.folder = Instance.new("Folder")
    D.folder.Name, D.folder.Parent = o.name or "ManaDungeon", workspace
    title.Text, count.Text, board.Visible = o.title or "Rooms Cleared", "0/6", true
    root().CFrame, W.moveTarget = CFrame.new(AT + Vector3.new(0, 3, 0)), nil
end
local function out()
    board.Visible = false
    D.folder:Destroy()
    D.over = true
    root().CFrame = CFrame.new(Vector3.new(0, 3, 0))
end
local function scroll()
    local s = D.o.scroll
    local spot = AT + ROOMS[s.room] + Vector3.new(28, 1.5, -25)
    local p = newPart("Support", spot, D.folder)
    local prompt = Instance.new("ProximityPrompt")
    prompt.ObjectText, prompt.ActionText, prompt.HoldDuration = s.name or "Gnome Scroll", s.action or "Take", s.hold or 0
    prompt.Parent = p
    D.prompt = prompt
end
service("RunService").Heartbeat:Connect(function()
    local me = root()
    if not D or D.over or not me then return end
    for i, r in ipairs(ROOMS) do
        local d = (AT + r - me.Position).Magnitude
        if not D.loaded[i] and d < 220 then -- o jogo so carrega o que esta perto
            D.loaded[i] = true
            piece("Floor", AT + r + Vector3.new(0, -1, 0), Vector3.new(80, 2, 80))
            piece("Ceiling", AT + r + Vector3.new(0, 31, 0), Vector3.new(80, 2, 80))
            piece("Wall", AT + r + Vector3.new(40, 15, 0), Vector3.new(2, 30, 80))
            if ROOMS[i + 1] then piece("Tunnel", AT + (r + ROOMS[i + 1]) / 2 + Vector3.new(0, -1, 0), Vector3.new(12, 2, 12)) end
        end
        if not D.woke[i] and d < 45 then
            D.woke[i] = 3
            for n = 1, 3 do
                local m = W.spawnMob(D.o.mob or "Bandit Mage", AT + r + Vector3.new(n * 9 - 18, 3, 15), 40)
                D.mobs[m] = i
            end
        end
    end
    local s = D.o.scroll
    if s and not D.prompt and D.loaded[s.room] and D.cleared >= (s.at or 0) then scroll() end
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
local function log() return ("%s | salas %d | mortos %d | %s | %s | %d/%d"):format(S.status, D.cleared, D.kills, table.concat(Dg.takes, " // "), table.concat(Dg.log, " // "),
    S.dungeon and S.dungeon.passed or -1, S.dungeon and S.dungeon.n or -1) end
local function start(o)
    T.Farm.set(false)
    T.Move.stop()
    S.dungeon, S.skipMob = nil, {}
    table.clear(Dg.takes)
    table.clear(Dg.log)
    pressed, asked.Visible = 0, false
    human().Health = 100
    dungeon(o)
    runSim(0.5)
end

check("vem ligado", C.Farm.Dungeon == true)

-- 1) pergaminho na sala 4: limpa as salas no caminho, pega e continua ate o fim, e volta para a missao
start({ scroll = { room = 4 } })
local chest = Instance.new("ProximityPrompt")
chest.ObjectText, chest.ActionText = "Tester's Chest", "Open"
chest.Parent = newPart("Chest", AT + Vector3.new(20, 2, 20), D.folder)
W.keys.R = 0
T.Farm.set(true)
local ok, took = until_(300, function() return #D.taken > 0 end)
check("acha e pega o pergaminho", ok and D.taken[1] == "Gnome Scroll" and Dg.scrolls == 1, ("%.0f s | "):format(took) .. log())
ok, took = until_(400, function() return D.cleared == 6 end)
check("mata todos os NPCs das seis salas", ok and D.kills == 18, ("%.0f s | "):format(took) .. log())
check("nao mexe em mais nada, nao monta na vassoura", D.opened == 0 and W.keys.R == 0, D.opened .. " " .. tostring(W.keys.R))
check("le a conta de salas e a pasta", S.dungeon ~= nil and until_(3, function() return S.dungeon.cur == 6 end) and not S.dungeon.loose, log())
local text = H.Report()
check("relatorio: o que tinha la dentro", string.find(text, "pergaminho: Gnome Scroll | 'Take'", 1, true) ~= nil and string.find(text, "npc: Bandit Mage | nivel", 1, true) ~= nil
    and string.find(text, "prompt: 'Tester's Chest' 'Open'", 1, true) ~= nil and string.find(text, "tela: 'Rooms Cleared'", 1, true) ~= nil and string.find(text, "objeto: Part", 1, true) ~= nil,
    string.match(text, "Mana Dungeon: .-\nMortes"))
local boar = W.spawnMob("Gale Deserter", Vector3.new(60, 3, 0), 40)
out()
W.setQuest("Gale Deserter", "Gale Deserters", 50)
ok = until_(40, function() return W.mobs[boar] == nil end)
check("saiu da dungeon: volta para a missao sozinho", ok and S.dungeon == nil and #Dg.log == 1, log())
W.quest = nil
show()

-- 2) pergaminho que nasce depois, numa sala que ele ja limpou, e de outro espirito; o primeiro pedido se perde
start({ scroll = { room = 1, name = "Undine Scroll", at = 5, deaf = true } })
T.Farm.set(true)
ok, took = until_(600, function() return #D.taken > 0 end)
check("nasceu depois numa sala ja vista: volta e pega", ok and D.taken[1] == "Undine Scroll" and D.far == 0, ("%.0f s | "):format(took) .. log())

-- 3) texto em portugues, segurando o prompt, com o espirito perguntando
start({ title = "Salas", scroll = { room = 2, name = "Pergaminho do Gnomo", action = "Pegar", asks = true } })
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

-- 4) a tela e a pasta nao sao reconhecidas: o botao comeca, e o chao em volta serve de caminho
INST[workspace].extra.GetPartBoundsInRadius = function(_, at, r)
    local list = {}
    for _, p in ipairs(workspace:GetDescendants()) do if p:IsA("BasePart") and (p.Position - at).Magnitude < r then table.insert(list, p) end end
    return list
end
start({ name = "Instance7", title = "???", mob = "Cave Thing", scroll = { room = 5, name = "Sylph Scroll" } })
T.Farm.set(true)
runSim(5)
check("sem reconhecer a tela nao comeca sozinho", S.dungeon == nil and D.kills == 0, log())
T.Farm.set(false)
Dg.force()
ok, took = until_(400, function() return #D.taken > 0 end)
check("pelo botao: mata e pega", ok and D.kills >= 3 and S.dungeon.loose == true, ("%.0f s | "):format(took) .. log())

-- 5) desligada: o hub nao faz nada disso
ok, took = until_(400, function() return D.cleared == 6 end)
check("e limpa o resto sem a pasta", ok, ("%.0f s | "):format(took) .. log())
start({ scroll = { room = 1 } })
C.Farm.Dungeon = false
T.Farm.set(true)
runSim(15)
check("desligada: nao pega nada", #D.taken == 0 and S.dungeon == nil, log())
C.Farm.Dungeon = true

-- 6) acabou e o jogo nao tirou ele de la: passados os 2 minutos do tesouro, sai pelo botao do jogo
start({ scroll = { room = 6, name = "Sylph Scroll" } })
local leave, left = place(ui("TextButton", board, "Leave Dungeon", false), 560, 100, 120, 24), nil
leave.Activated:Connect(function() left = SIM.time; out() end)
T.Farm.set(true)
ok = until_(400, function() return D.cleared == 6 end)
local doneAt = SIM.time
leave.Visible = true
ok = ok and until_(300, function() return left ~= nil end)
check("fim: pega o pergaminho e so depois do tesouro aperta Leave Dungeon", ok and left - doneAt > 120 and left - doneAt < 200 and #D.taken == 1, tostring(left and left - doneAt) .. " " .. log())

T.Farm.set(false)
runSim(2)
S.unload()
runSim(1)
check("nenhum erro de script", #SIM.errors == 0 and #S.faults == 0, SIM.errors[1] or S.faults[1] and S.faults[1].err)
print(("%d de %d testes passaram"):format(passed, passed + failed))
if failed > 0 then error("testes falharam") end

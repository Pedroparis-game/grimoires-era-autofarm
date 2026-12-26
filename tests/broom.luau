---------------- testes da viagem de vassoura ----------------
-- MEDIDO pelo Pedro: R monta e desmonta, e so anda com W e Q juntos. MEDIDO nos relatorios: atributo Broom = "Fly" no personagem montado.
-- MEDIDO na v25: segue a camera e chega a 134 studs por segundo. INVENTADO aqui: a demora para montar, a subida e o que a segura na parede. Passar aqui nao prova que ela obedece no jogo.
local passed, failed = 0, 0
local function check(name, ok, detail)
    if ok then passed += 1 else
        failed += 1
        print(("FALHOU: %s%s"):format(name, detail ~= nil and "  -> " .. tostring(detail) or ""))
    end
end
print = realPrint
for m in pairs(W.mobs) do W.mobs[m] = nil; m:Destroy() end

local B = { top = 140, v = 0, presses = 0, delay = 0.3, mode = "camera", works = true, walls = {}, typed = "" }
local cam = workspace.CurrentCamera
local function mounted() return LocalPlayer.Character ~= nil and LocalPlayer.Character:GetAttribute("Broom") == "Fly" end
local function seat(on)
    local char = LocalPlayer.Character
    if not char then return end
    char:SetAttribute("Broom", on and "Fly" or nil)
    W.hover, B.v = on, 0
    local model = char:FindFirstChild("BroomVisual")
    if on and not model then
        model = Instance.new("Model")
        model.Name, model.Parent = "BroomVisual", char
        B.part = newPart("Cabo", Vector3.new(0, 0, 0), model)
    elseif not on and model then
        model:Destroy()
    end
end
W.onKey = function(name)
    if SIM.typing then B.typed ..= name; return true end
    if name == "R" then
        B.presses += 1
        if B.works then
            local on = not mounted()
            task.delay(B.delay, function() seat(on) end)
        end
        return true
    end
    return name == "W" or name == "Q" or name == "S"
end
local function down(k) return SIM.keysDown[k] == true end
local function hands() return down("W") or down("Q") end
service("RunService").Stepped:Connect(function(_, dt)
    local me = root()
    if not me or not mounted() then return end
    local go = down("W") and down("Q")
    local top = B.top
    if B.mana then -- invencao com base na wiki: acelerar gasta mana, e quando ela acaba e preciso apertar o Q de novo
        if not down("Q") then B.spent = false end
        B.mana = math.clamp(B.mana + (go and not B.spent and -60 or 40) * dt, 0, 400)
        if B.mana == 0 then B.spent = true end
        if B.spent then top = 12 end
    end
    B.v = go and (B.v > top and top or math.min(top, B.v + 120 * dt)) or math.max(0, B.v - 300 * dt)
    local dir = B.mode == "camera" and cam.CFrame.LookVector or B.mode == "reto" and Vector3.new(cam.CFrame.LookVector.X, 0, cam.CFrame.LookVector.Z).Unit or Vector3.new(-1, 0, 0)
    local new = me.Position + dir * B.v * dt
    new = Vector3.new(new.X, math.max(new.Y, 3), new.Z)
    -- solid: o jogo segura mesmo com o personagem sem colisao, enquanto um raycast dele achar a parede (hipotese para o que o Pedro viu na v25 e
    -- na v27). terrain: nunca abre. stubborn: segura mesmo aberta.
    for _, w in ipairs(B.walls) do
        local inside = me.Position.X >= w.x and me.Position.X < w.x + w.wide
        local shut = w.part.CanCollide or w.part.CanQuery
        if (me.Position.X < w.x and new.X >= w.x or inside) and new.Y < w.top
            and (w.terrain or w.stubborn or shut and (w.solid or me.CanCollide or B.part and B.part.CanCollide)) then
            new = inside and me.Position or Vector3.new(w.x - 1, new.Y, new.Z)
            w.hits += 1
        end
    end
    me.CFrame = CFrame.lookAt(new, new + me.CFrame.LookVector)
end)

local terrain = Instance.new("Terrain")
terrain.Parent = workspace
local function front(from, ray, params, block)
    local best
    local only = params.FilterType == Enum.RaycastFilterType.Include
    for _, w in ipairs(B.walls) do
        local seen = not table.find(params.FilterDescendantsInstances, w.part) and (params.RespectCanCollide and w.part.CanCollide or not params.RespectCanCollide and w.part.CanQuery)
        if only then seen = w.terrain end
        if seen and ray.X > 0 and from.X < w.x and from.X + ray.X >= w.x and from.Y + ray.Y * (w.x - from.X) / ray.X < w.top and not (w.hidden and not block) and (not best or w.x < best.x) then best = w end
    end
    return best and { Position = Vector3.new(best.x, from.Y, from.Z), Normal = Vector3.new(-1, 0, 0), Instance = best.terrain and terrain or best.part }
end
W.ray = function(from, ray, params) return front(from, ray, params, false) end
W.cast = function(from, ray, params) return front(from, ray, params, true) end
local function wall(x, top, o)
    o = o or {}
    o.x, o.top, o.wide, o.hits = x, top, o.wide or 4, 0
    o.part = newPart("Muralha", Vector3.new(x, 3, 0), workspace)
    o.part.Anchored, o.part.CanCollide, o.part.CanQuery, o.part.Size = o.loose ~= true, true, true, Vector3.new(o.wide, 40, 40)
    table.insert(B.walls, o)
    return o
end

SCRIPT()
runSim(0.5)
local H = genv.__GrimoiresHub
local T, C, S = H._test, H.Config, H.State
local Broom, Move, L = T.Broom, T.Move, T.Logic
C.Safety.AntiAfk, C.Prize.Auto, C.Codes.Auto = false, false, false
C.Move.FlySpeed = 20 -- a velocidade salva no hub do Pedro
C.Move.BroomFight = false -- a parte de cima mede so a viagem; montado para tudo tem a sua, mais embaixo
local realStep = T.Farm.step
T.Farm.step = function() end
S.farming = true
local function always() return S.farming end

local function reset(pos)
    if mounted() then seat(false) end
    Move.stop()
    root().CFrame, root().AssemblyLinearVelocity, W.moveTarget = CFrame.new(pos), Vector3.zero, nil -- no Roblox ela nunca e nil
    Broom.fails, Broom.nextAt, Broom.offAt, Broom.ok = 0, -99, -99, nil
    B.presses, B.mode, B.works, B.walls, S.farming = 0, "camera", true, {}, true
    cam.CFrame = CFrame.lookAt(pos + Vector3.new(0, 10, 15), pos)
    runSim(0.2)
end
local function trip(goal, within, alive)
    local t = { at = SIM.time }
    task.spawn(function() t.ok = Move.to(goal, within, alive or always); t.took, t.done = SIM.time - t.at, true end)
    return t
end
local function finish(t, limit)
    local stop = SIM.time + limit
    while not t.done and SIM.time < stop do runSim(0.1) end
    return t.done
end

-- mira
local up = L.broomAim(Vector3.new(0, 0, 0), Vector3.new(5000, 0, 0), 40)
check("mira: longe sobe em diagonal e vai para a frente", up.X > 0.8 and up.Y > 0.3, up.X .. " " .. up.Y)
local level = L.broomAim(Vector3.new(1000, 40, 0), Vector3.new(5000, 0, 0), 40)
check("mira: na altura de cruzeiro segue reto", level.X > 0.99 and math.abs(level.Y) < 0.01, level.Y)
check("mira: perto do fim desce", L.broomAim(Vector3.new(4950, 40, 0), Vector3.new(5000, 0, 0), 40).Y < -0.3)
check("mira: nunca passa de 45 graus", L.broomAim(Vector3.new(0, 0, 0), Vector3.new(200, 5000, 0), 5040).Y <= 0.7072 and L.broomAim(Vector3.new(0, 5000, 0), Vector3.new(200, 0, 0), 5040).Y >= -0.7072)
check("mira: em cima do destino nao inventa direcao", L.broomAim(Vector3.new(5, 90, 5), Vector3.new(5, 0, 5), 90) == nil)

-- viagem longa, com a camera virada para o lado errado
reset(Vector3.new(0, 3, 0))
local kind = cam.CameraType
local goal = Vector3.new(7000, 30, 800)
local t = trip(goal, 7)
runSim(3)
check("viagem: montada, com W e Q apertados", mounted() and down("W") and down("Q"))
check("viagem: a camera olha para o destino e o tipo dela nao muda", cam.CFrame.LookVector.X > 0.9 and cam.CameraType == kind, cam.CFrame.LookVector.X)
check("viagem: a camera fica atras do personagem, sem colar nem fugir", (cam.CFrame.Position - root().Position).Magnitude > 8 and (cam.CFrame.Position - root().Position).Magnitude < 35)
check("viagem: o voo do script fica fora", Move.goal == nil and Move.follow == nil)
check("chega em 7000 studs mesmo com o voo do script em 20", finish(t, 90) and t.ok and (goal - root().Position).Magnitude <= 7, tostring(t.took) .. " " .. (goal - root().Position).Magnitude)
check("no tempo da vassoura, e nao no do script", t.took and t.took < 65, t.took)
check("chegou desmontado, com W e Q soltos", not mounted() and not hands() and not Broom.flying)
check("apertou R so para montar e para descer", B.presses == 2, B.presses)
check("a viagem nao conta como puxao", Move.pullCount == 0, Move.pullCount)
local before = cam.CFrame
runSim(1)
check("depois da viagem a camera e do jogador", cam.CFrame == before)

-- o que sobrou de antes prendia a vassoura (v24)
reset(Vector3.new(0, 3, 0))
Move.stay()
t = trip(Vector3.new(3000, 3, 0), 7)
check("um voo do script esquecido nao prende a vassoura", finish(t, 45) and t.ok, root().Position.X)

-- parede no caminho
reset(Vector3.new(0, 3, 0))
B.w = wall(900, 5000)
t = trip(Vector3.new(2500, 3, 0), 7)
check("parede sem fim que o noclip resolve: atravessa montado, sem parar", finish(t, 60) and t.ok and B.presses == 2 and B.w.hits == 0, root().Position.X)
check("e devolve a colisao no fim", root().CanCollide == true)

-- parede que segura mesmo com o personagem sem colisao: o hub abre a parede, passa reto e fecha
reset(Vector3.new(0, 3, 0))
B.w = wall(900, 5000, { solid = true })
wall(1500, 5000, { solid = true, wide = 40 })
wall(1520, 5000, { solid = true })
t = trip(Vector3.new(3000, 3, 0), 7)
local highest = 0
while not t.done and SIM.time - t.at < 60 do runSim(0.1); highest = math.max(highest, root().Position.Y) end
check("parede: atravessa reto, sem encostar nem subir por cima", t.ok and B.w.hits + B.walls[2].hits + B.walls[3].hits == 0 and B.presses == 2 and highest < 60, highest .. " " .. B.w.hits)
check("e fecha todas depois que passa", B.w.part.CanCollide and B.w.part.CanQuery and B.walls[2].part.CanCollide and B.walls[3].part.CanQuery and next(Move.open) == nil)
check("relatorio: quantas abriu", string.find(H.Report(), "Noclip: 4 paredes abertas no caminho, 0 abertas agora\n", 1, true) ~= nil, string.match(H.Report(), "Noclip:[^\n]+"))
reset(Vector3.new(0, 3, 0))
B.w = wall(900, 5000, { solid = true })
t = trip(Vector3.new(3000, 3, 0), 7)
while root().Position.X < 870 and SIM.time - t.at < 30 do runSim(0.05) end
check("na frente dela, a parede esta aberta", not B.w.part.CanCollide and not B.w.part.CanQuery)
S.farming = false
runSim(1)
check("parou no meio: fecha na hora", B.w.part.CanCollide and B.w.part.CanQuery and root().CanCollide)

-- voo do script
reset(Vector3.new(0, 3, 0))
B.w = wall(40, 5000, { solid = true })
t = trip(Vector3.new(75, 3, 0), 7)
while root().Position.X < 37 and SIM.time - t.at < 20 do runSim(0.05) end
check("voo do script: tambem abre a parede", not B.w.part.CanCollide and not B.w.part.CanQuery, root().Position.X)
check("e chega do outro lado com ela fechada", finish(t, 20) and t.ok and B.w.part.CanCollide, root().Position.X)

-- o chao e o que esta solto ficam como estao
local floor = newPart("Piso", Vector3.new(0, 0, 0), workspace)
floor.Anchored, floor.CanCollide, floor.CanQuery = true, true, true
local real = W.cast
W.cast = function(from, _, params)
    return not table.find(params.FilterDescendantsInstances, floor) and { Position = Vector3.new(from.X, 0, from.Z), Normal = Vector3.new(0, 1, 0), Instance = floor } or nil
end
reset(Vector3.new(0, 3, 0))
t = trip(Vector3.new(60, 3, 0), 7)
finish(t, 20)
check("o chao nunca abre", t.ok and floor.CanCollide and floor.CanQuery and next(Move.open) == nil)
W.cast = real
reset(Vector3.new(0, 3, 0))
B.w = wall(40, 5000, { loose = true })
t = trip(Vector3.new(75, 3, 0), 7)
while root().Position.X < 37 and SIM.time - t.at < 20 do runSim(0.05) end
check("peca solta (mob, carrinho) nao e parede", B.w.part.CanCollide, root().Position.X)
S.farming = false
runSim(0.5)

-- Terrain nao abre: sobe por cima
reset(Vector3.new(0, 3, 0))
B.w = wall(900, 160, { terrain = true })
wall(1800, 300, { terrain = true })
t = trip(Vector3.new(3000, 3, 0), 7)
check("morro de Terrain: passa por cima sem encostar", finish(t, 60) and t.ok and B.w.hits == 0 and B.walls[2].hits == 0 and B.presses == 2, B.w.hits .. " " .. B.walls[2].hits .. " " .. tostring(t.took))
-- saindo do alto, com o morro na linha da descida
reset(Vector3.new(0, 600, 0))
B.w = wall(1500, 420, { terrain = true, wide = 200 })
t = trip(Vector3.new(2400, 3, 0), 7)
check("morro de Terrain na descida: so desce depois dele", finish(t, 60) and t.ok and B.w.hits == 0, B.w.hits .. " " .. tostring(t.took))
reset(Vector3.new(0, 3, 0))
B.mode = "reto"
B.w = wall(900, 160, { stubborn = true })
wall(1800, 160, { stubborn = true, wide = 90 })
t = trip(Vector3.new(3000, 3, 0), 7)
check("segurou mesmo aberta, e ela nao sobe: o script atravessa montado e ela segue", finish(t, 90) and t.ok and B.w.hits > 0 and B.presses == 2, B.presses .. " " .. tostring(t.took) .. " " .. root().Position.X)
check("e percebe que ela nao sobe com a camera", Broom.flat == true)
check("relatorio: diz que ainda segurou", string.find(H.Report(), "Noclip: %d+ paredes abertas no caminho, 0 abertas agora | ainda assim parou %d+ vez%(es%), a ultima em: ") ~= nil, string.match(H.Report(), "Noclip:[^\n]+"))
check("a travessia nao conta como puxao", Move.pullCount == 0, Move.pullCount)
check("mira: parede perto faz subir mais em pe", L.broomAim(Vector3.new(0, 0, 0), Vector3.new(5000, 0, 0), 200, 100).Y > 0.9 and L.broomAim(Vector3.new(0, 0, 0), Vector3.new(5000, 0, 0), 200, 100).X > 0.2)

-- perto nao monta
reset(Vector3.new(0, 3, 0))
t = trip(Vector3.new(75, 3, 0), 7)
check("perto vai pelo script, sem apertar R", finish(t, 20) and t.ok and B.presses == 0, B.presses)

-- v56: trecho medio, que ate a v55 era todo do voo do script
reset(Vector3.new(0, 3, 0))
t = trip(Vector3.new(120, 3, 0), 7)
check("120 studs: vai de vassoura", finish(t, 20) and t.ok and B.presses == 2 and Broom.why == "chegou", B.presses .. " " .. tostring(Broom.why))

-- destino bem mais alto
reset(Vector3.new(0, 3, 0))
goal = Vector3.new(4000, 900, 0)
t = trip(goal, 12)
check("sobe 900 studs no caminho", finish(t, 60) and t.ok and (goal - root().Position).Magnitude <= 12, root().Position.Y)
reset(Vector3.new(0, 1500, 0))
Move.stay()
goal = Vector3.new(4000, 20, 0)
t = trip(goal, 12)
check("e desce 1500 studs", finish(t, 60) and t.ok and (goal - root().Position).Magnitude <= 12, root().Position.Y)

-- vassoura que so anda na horizontal
reset(Vector3.new(0, 3, 0))
B.mode = "reto"
goal = Vector3.new(3000, 120, 0)
t = trip(goal, 7)
check("se a camera nao fizer subir, o script completa a altura", finish(t, 60) and t.ok and (goal - root().Position).Magnitude <= 10, root().Position.Y)

-- vassoura que nao segue a camera
reset(Vector3.new(0, 3, 0))
B.mode = "teimosa"
t = trip(Vector3.new(400, 3, 0), 7)
runSim(9)
check("nao obedece a camera: larga em poucos segundos e solta as teclas", not mounted() and not hands() and Broom.why == "foi para o lado errado" and root().Position.X > -200, tostring(Broom.why) .. " " .. root().Position.X)
check("descansa antes de tentar de novo", Broom.nextAt > SIM.time and Broom.fails == 1)
check("e o script leva ate o fim", finish(t, 120) and t.ok, root().Position.X)

-- vassoura que nao sai do lugar
reset(Vector3.new(0, 3, 0))
B.top = 0
t = trip(Vector3.new(400, 3, 0), 7)
runSim(9)
check("montada e parada: larga em poucos segundos", not mounted() and not hands() and Broom.why == "não avançou", Broom.why)
B.top = 140
check("e chega assim mesmo", finish(t, 60) and t.ok, root().Position.X)

-- mana do Q acaba no meio
reset(Vector3.new(0, 3, 0))
B.mana = 400
t = trip(Vector3.new(4000, 3, 0), 7)
check("acabou a mana do Q: aperta de novo e segue na vassoura", finish(t, 90) and t.ok and B.presses == 2, B.presses .. " " .. tostring(t.took))
B.mana, B.spent = nil, nil

-- o R nao monta
reset(Vector3.new(0, 3, 0))
B.works = false
t = trip(Vector3.new(600, 3, 0), 7)
runSim(2)
check("R nao monta: segue pelo script na hora", Move.goal ~= nil and not hands())
B.works = true
check("volta a tentar no meio do caminho e chega montando", finish(t, 45) and t.ok and B.presses == 3, B.presses .. " " .. tostring(t.took))

-- ja montou antes e o R se perde: aperta de novo; falhando mais, espera parado em vez de viajar pelo script
reset(Vector3.new(0, 3, 0))
Broom.ok, B.works = true, false
t = trip(Vector3.new(4000, 3, 0), 7)
runSim(1)
B.works = true
check("R perdido: aperta de novo e vai montado", finish(t, 60) and t.ok and B.presses == 3 and Broom.fails == 0, B.presses)
reset(Vector3.new(0, 3, 0))
Broom.ok, B.works, C.Move.FlySpeed = true, false, 300
t = trip(Vector3.new(4000, 3, 0), 7)
runSim(8)
check("duas falhas seguidas: espera no lugar, sem voar pelo script", math.abs(root().Position.X) < 5 and Broom.fails >= 1, root().Position.X .. " " .. Broom.fails)
runSim(6)
check("na terceira o voo do script assume, para nao travar o farm", root().Position.X > 50 and Broom.fails >= 3, root().Position.X .. " " .. Broom.fails)
B.works = true
check("e ela volta logo que da", finish(t, 60) and t.ok and Broom.why == "chegou", Broom.why)
C.Move.FlySpeed = 20

-- chat aberto antes de sair
reset(Vector3.new(0, 3, 0))
C.Move.FlySpeed = 300
SIM.typing = { ReleaseFocus = function() SIM.typing = nil end }
T.Input.pressedAt = SIM.time
t = trip(Vector3.new(4000, 3, 0), 7)
runSim(5)
check("digitando na hora de sair: espera, sem voar pelo script", math.abs(root().Position.X) < 5 and B.presses == 0, root().Position.X)
SIM.typing = nil
check("fechou o chat: vai de vassoura", finish(t, 60) and t.ok and B.presses == 2, B.presses)
C.Move.FlySpeed = 20

-- derrubado no meio
reset(Vector3.new(0, 3, 0))
t = trip(Vector3.new(4000, 3, 0), 7)
runSim(8)
seat(false)
runSim(0.5)
check("derrubado: solta W e Q", not hands() and Broom.why == "caiu da vassoura", Broom.why)
check("monta de novo e chega", finish(t, 60) and t.ok and B.presses == 3, B.presses)

-- troca de destino
reset(Vector3.new(0, 3, 0))
local swap = false
t = trip(Vector3.new(4000, 3, 0), 7, function() return S.farming and not swap end)
runSim(5)
swap = true
runSim(0.3)
check("trocou de destino: solta as teclas e continua montado", t.done and t.ok == false and mounted() and not hands())
t = trip(Vector3.new(4000, 3, 2000), 7)
check("e a proxima viagem nao desmonta para montar", finish(t, 60) and t.ok and B.presses == 2, B.presses)

-- toda saida solta as teclas
reset(Vector3.new(0, 3, 0))
t = trip(Vector3.new(4000, 3, 0), 7)
runSim(4)
S.farming = true
T.Farm.set(false)
check("PARAR solta W e Q na hora", not hands())
runSim(2)
check("PARAR desce da vassoura", not mounted() and t.done and not hands())

reset(Vector3.new(0, 3, 0))
t = trip(Vector3.new(4000, 3, 0), 7)
runSim(4)
human().Health = 0
runSim(0.2)
check("morreu: solta W e Q", not hands() and not Broom.flying)
W.hover = false
runSim(4)
check("renasce sem tecla presa e com a camera livre", t.done and t.ok == false and not hands() and not Broom.flying)

reset(Vector3.new(0, 3, 0))
t = trip(Vector3.new(4000, 3, 0), 7)
runSim(4)
Move.pause(true)
check("minijogo: solta W e Q", not hands() and not Broom.flying)
local cf = cam.CFrame
runSim(12)
check("minijogo: nao mexe na camera nem desiste da viagem", not hands() and cam.CFrame == cf and not t.done)
Move.pause(false)
check("e continua depois", finish(t, 60) and t.ok and B.presses == 2, B.presses)

T.Farm.step = function()
    S.status = "erro de teste"
    Move.to(Vector3.new(4000, 3, 0), 7, function()
        if SIM.time > B.boom then error("quebrou no meio") end
        return S.farming
    end)
end
reset(Vector3.new(0, 3, 0))
B.boom = SIM.time + 5
runSim(4.5)
local flying = hands()
runSim(1.2)
check("erro no meio da viagem: solta W, Q e a camera", flying and not hands() and not Broom.flying, tostring(flying))
T.Farm.step = function() end
table.clear(S.faults)
runSim(1)
if mounted() then seat(false) end

-- conversa digitada
reset(Vector3.new(0, 3, 0))
t = trip(Vector3.new(4000, 3, 0), 7)
runSim(4)
SIM.typing = { ReleaseFocus = function() SIM.typing = nil; B.closed = true end }
T.Input.pressedAt = SIM.time
runSim(5)
check("digitando no chat: tira a mao das teclas e nao escreve nada", not hands() and B.typed == "" and SIM.typing ~= nil, B.typed)
runSim(28)
check("caixa esquecida aberta: fecha e segue viagem", B.closed and finish(t, 60) and t.ok and B.typed == "", B.typed)

-- outra coisa solta a tecla
reset(Vector3.new(0, 3, 0))
t = trip(Vector3.new(4000, 3, 0), 7)
runSim(4)
SIM.keysDown.W = nil
runSim(1.5)
check("tecla solta por fora: aperta de novo", down("W") and down("Q"))
T.Afk.sign()
check("o sinal de presenca nao solta o W no meio da viagem", down("W"))
check("e a viagem termina", finish(t, 60) and t.ok)

-- desligada
reset(Vector3.new(0, 3, 0))
t = trip(Vector3.new(4000, 3, 0), 7)
runSim(4)
C.Move.UseBroom = false
runSim(1.5)
check("desligou a opcao no meio: desce e vai pelo script", not mounted() and not hands() and Move.goal ~= nil)
S.farming = false
finish(t, 5)
reset(Vector3.new(0, 3, 0))
seat(true)
T.Combat.hold({ root = root() }, root())
check("opcao desligada: nao tira o jogador da vassoura dele", mounted() and B.presses == 0, B.presses)
C.Move.UseBroom = true
seat(false)

-- luta depois da viagem, com o farm de verdade
Move.follow = nil
reset(Vector3.new(0, 3, 0))
C.Farm.Mode, C.Farm.Mobs, C.Move.FlySpeed = "Mobs", { Ogre = true }, 60
for i = 1, 3 do W.spawnMob("Ogre", Vector3.new(1500 + i * 30, 3, 0), 30) end
T.Farm.step = realStep
local hits, rides = W.hits, Broom.trips
runSim(30)
rides = Broom.trips - rides
check("vai de vassoura e bate desmontado", W.hits - hits >= 9 and not mounted() and not hands() and S.kills >= 3, W.hits - hits .. " " .. S.status)
local near = 0
for i = Broom.trips - rides + 1, Broom.trips do
    local from = tonumber(string.match(Broom.log[#Broom.log - (Broom.trips - i)] or "", ": (%d+) studs"))
    if not from or from <= 80 then near += 1 end
end
check("entre mobs a 30 studs nao monta; so de 80 para cima", rides >= 1 and near == 0 and B.presses == rides * 2, rides .. " " .. B.presses)

-- v57: montado para tudo
S.farming = false
runSim(1)
T.Farm.step = function() end
for m in pairs(W.mobs) do W.mobs[m] = nil; m:Destroy() end
C.Move.BroomFight, C.Move.FlySpeed = true, 60
reset(Vector3.new(0, 3, 0))
t = trip(Vector3.new(50, 3, 0), 7)
check("trecho curto: vai montado e continua montado", finish(t, 20) and t.ok and mounted() and B.presses == 1 and not hands(), B.presses)
t = trip(Vector3.new(400, 3, 0), 7)
check("e o proximo trecho nao aperta R de novo", finish(t, 20) and t.ok and mounted() and B.presses == 1, B.presses)
task.spawn(T.Input.free)
runSim(1)
check("antes de um prompt, desce", not mounted() and B.presses == 2, B.presses)
Move.stop()
local attack = W.onAttack
local strict = false -- strict: o jogo ignora golpe montado
W.onAttack = function() if not (strict and mounted()) then W.swing() end end
C.Farm.Mode, C.Farm.Mobs = "Mobs", { Ogre = true }
for i = 1, 3 do W.spawnMob("Ogre", Vector3.new(1500 + i * 30, 3, 0), 30) end
reset(Vector3.new(0, 3, 0))
Broom.hits, Broom.misses, Broom.noFight = 0, 0, false
T.Farm.step = realStep
hits, rides = W.hits, S.kills
runSim(30)
check("golpe montado conta: luta de mob em mob sem descer", S.kills - rides >= 3 and mounted() and B.presses == 1 and Broom.hits >= 9 and not Broom.noFight, B.presses .. " " .. Broom.hits .. " " .. S.kills - rides)
check("relatorio: luta na vassoura funciona", string.find(H.Report(), "Luta na vassoura: funciona | %d+ acertos montado") ~= nil, string.match(H.Report(), "Luta na vassoura:[^\n]+"))
strict = true
Broom.hits = 0
rides = S.kills
runSim(40)
check("golpe montado nao conta: percebe, luta a pe e continua matando", Broom.noFight == true and not mounted() and S.kills - rides >= 3, tostring(Broom.noFight) .. " " .. S.kills - rides .. " " .. S.status)
check("relatorio: diz que nao contou", string.find(H.Report(), "Luta na vassoura: os golpes montado nao contaram", 1, true) ~= nil)
strict, Broom.noFight = false, false
runSim(15)
check("de volta: monta outra vez", mounted())
T.Farm.set(false)
runSim(3)
check("PARAR no meio da luta: desce", not mounted() and not hands())
S.farming, W.onAttack, C.Move.BroomFight = true, attack, false
for m in pairs(W.mobs) do W.mobs[m] = nil; m:Destroy() end

-- puxao e skill
T.Farm.step = function() end
runSim(2)
reset(Vector3.new(0, 3, 0))
Move.pullCount, Move.dashes = 0, 0
Move.stay()
runSim(0.3)
Move.castAt = SIM.time
root().CFrame = CFrame.new(Vector3.new(25, 3, 0))
runSim(0.2)
check("avanco da propria skill nao conta como puxao", Move.pullCount == 0 and Move.dashes == 1, Move.pullCount .. " " .. Move.dashes)
Move.castAt = -99
runSim(3)
root().CFrame = CFrame.new(Vector3.new(60, 3, 0))
runSim(0.2)
check("puxao de verdade conta", Move.pullCount == 1, Move.pullCount)
check("e o relatorio diz de quanto foi", string.find(H.Report(), "puxao: 3%d studs") ~= nil or string.find(H.Report(), "puxao: ", 1, true) ~= nil, table.concat(Move.log, " / "))
-- skill que anda com o personagem por meio segundo: o hub nao escreve por cima e so depois volta ao mob
local ogre = W.spawnMob("Ogre", Vector3.new(60, 3, 20), 1e6)
Move.follow, Move.pullCount, Move.dashes = ogre.PrimaryPart, 0, 0
runSim(2)
Move.castAt = SIM.time
Move.giveWay(root().Position, "skill")
local from, fought = root().Position, 0
for i = 1, 15 do
    local want = from + Vector3.new(i * 2, 0, 0)
    root().CFrame = CFrame.new(want)
    runSim(1 / 30)
    if (root().Position - want).Magnitude > 1 then fought += 1 end
end
check("skill andando com o personagem: o hub da a vez", fought == 0 and Move.pullCount == 0, fought .. " " .. Move.pullCount)
runSim(3)
check("e volta ao mob quando ela acaba", (root().Position - ogre.PrimaryPart.Position).Magnitude < 12 and Move.dashes == 1 and Move.pullCount == 0, (root().Position - ogre.PrimaryPart.Position).Magnitude .. " " .. Move.dashes)
-- fora da luta e a mesma coisa. walk: o jogo leva o personagem 2 studs por quadro; conta quantas vezes o hub escreveu por cima
local function walk(n)
    local at, over = root().Position, 0
    for i = 1, n do
        at += Vector3.new(2, 0, 0)
        root().CFrame = CFrame.new(at)
        runSim(1 / 30)
        if (root().Position - at).Magnitude > 0.5 then over += 1 end
    end
    return over
end
Move.offset, Move.combat = Vector3.new(0, -5, 0), true
runSim(3)
check("por baixo do mob, dentro do chao", Move.sunk ~= nil and root().Position.Y < 0, root().Position.Y)
Move.pullCount = 0
Move.cast("V", root().Position)
Move.combat = false
Move.stop() -- o mob morreu com a skill ainda andando
local over = walk(15)
check("mob morto por baixo, skill andando: nao escreve por cima", over == 0 and Move.sunk ~= nil and Move.pullCount == 0, over .. " " .. Move.pullCount)
runSim(2)
check("e sobe quando ela acaba", Move.sunk == nil and root().Position.Y >= 2.9, root().Position.Y)
Move.giveWay(root().Position, "vassoura")
Move.goal = root().Position + Vector3.new(0, 0, 200)
over = walk(15)
check("embalo da vassoura no comeco do voo do script: nao escreve por cima", over == 0 and Move.pullCount == 0, over .. " " .. Move.pullCount)
local z = root().Position.Z
runSim(1)
check("e segue viagem logo depois", root().Position.Z > z + 5, root().Position.Z - z)
Move.stop()

-- tecla que so anda com ele 1,4 s depois de apertada: conta como puxao ate o hub aprender, e depois espera por ela
Move.offset, Move.follow, Move.combat = Vector3.new(0, 5, 0), ogre.PrimaryPart, true
Move.pullCount, Move.tally, Move.skills = 0, {}, { C = { casts = 20, late = 0 } }
local function late(key)
    runSim(4)
    local n = Move.pullCount
    Move.cast(key, root().Position)
    runSim(1.4)
    root().CFrame = CFrame.new(root().Position + Vector3.new(12, 0, 0))
    runSim(1)
    return Move.pullCount - n
end
check("skill que anda atrasada: tres vezes e o hub aprende", late("V") + late("V") + late("V") == 3 and Move.skills.V.hold ~= nil and late("V") == 0, Move.lateText())
check("tecla que quase nunca faz isso nao ganha espera", late("C") + late("C") + late("C") == 3 and Move.skills.C.hold == nil, Move.lateText())
runSim(5)
root().CFrame = CFrame.new(root().Position + Vector3.new(0, 11, 0))
runSim(0.2)
local why = Move.reasons()
check("puxoes contados por motivo", Move.tally["skill V"].n == 3 and Move.tally["skill C"].n == 3 and Move.tally.batendo.n == 1 and string.find(H.Report(), "puxoes por motivo: skill", 1, true) ~= nil, why)
check("e o relatorio diz quanto foi para cima", string.find(Move.log[#Move.log], "1%d studs %(1%d para cima%), batendo") ~= nil, Move.log[#Move.log])
Move.combat = false
Move.stop()
ogre:Destroy()
W.mobs[ogre] = nil

-- relatorio
seat(true)
local text = H.Report()
check("relatorio: montada agora sim, lido do personagem", string.find(text, "montada agora sim", 1, true) ~= nil)
seat(false)
text = H.Report()
check("relatorio: montada agora nao", string.find(text, "montada agora nao", 1, true) ~= nil)
check("relatorio: diz se ela segue a camera, quanto sobe e como foram as viagens", string.find(text, "graus fora de onde a camera olha", 1, true) ~= nil
    and Broom.rise > 20 and Broom.sink < -20 and string.find(text, "chegou: ", 1, true) ~= nil, string.match(text, "Vassoura: [^\n]+"))

-- encerrar no meio
reset(Vector3.new(0, 3, 0))
t = trip(Vector3.new(4000, 3, 0), 7)
runSim(4)
S.unload()
check("End no meio da viagem: solta tudo", not hands() and next(SIM.render) == nil)
runSim(2)
check("e desce", not mounted() and not hands())
check("nenhum erro de script", #SIM.errors == 0 and #S.faults == 0, SIM.errors[1] or S.faults[1] and S.faults[1].err)

print(("%d de %d testes passaram"):format(passed, passed + failed))
if failed > 0 then error("testes falharam") end

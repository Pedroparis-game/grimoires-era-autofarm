---------------- testes de comecar a etapa e do minijogo de segurar e soltar ----------------
-- Copia do que foi MEDIDO no video da v10 (CAPITULO 5, "Light the holy braziers"): E na fogueira, o jogo leva o personagem para uns
-- 10 m, a barra enche da esquerda enquanto ESPACO esta apertado, a faixa verde (24% da barra) muda de lugar a cada erro, "TOO MUCH"
-- quando passa, uma cena de 3 s e so entao a contagem, e so se o personagem ficou perto. Nomes dos elementos sao inventados.
local passed, failed = 0, 0
local function check(name, ok, detail)
    if ok then passed += 1 else
        failed += 1
        print(("FALHOU: %s%s"):format(name, detail ~= nil and "  -> " .. tostring(detail) or ""))
    end
end
print = realPrint
for m in pairs(W.mobs) do W.mobs[m] = nil; m:Destroy() end
workspace.CurrentCamera.ViewportSize = Vector2.new(1756, 980)

local qd = ui("Frame", hud); qd.Name = "QuestDisplay"
local ongoing = ui("Frame", ui("Frame", qd)); ongoing.Name = "Ongoing"
local line = place(ui("TextLabel", ongoing, "Descanse"), 20, 220, 200, 12); line.Name = "Label"
local count = place(ui("TextLabel", ongoing, ""), 230, 220, 40, 12)
ui("TextLabel", ui("Frame", hud), "Nível 60 · 3.7M / 4.1M")
local compass = ui("TextLabel", ui("Frame", hud), "Mission 10m")
-- abas do chat e botao da montaria, que cobre o comeco da barra
local chat = 0
for i, text in ipairs({ "ALL 0", "SQUAD 0", "TRADE 3" }) do
    local tab = place(ui("TextButton", hud, text), 20 + i * 90, 900, 80, 24)
    tab.Activated:Connect(function() chat += 1 end)
end
place(ui("ImageButton", hud), 1290, 680, 90, 90)
local stories = Instance.new("Folder")
stories.Name, stories.Parent = "StoryObjects", workspace

local G = {}
local keys = { down = {}, n = {} }
local braziers = {}
local function guide()
    for _, b in ipairs(braziers) do
        if not b.lit then
            LocalPlayer:SetAttribute("QuestAlvo", b.pos)
            G.spot = b.pos
            return
        end
    end
    line.Text, count.Text = "Descanse", ""
    LocalPlayer:SetAttribute("QuestAlvoNome", "Descanse")
    G.done = true
end

local function openGame(b)
    local o = G.o
    local layer = Instance.new("ScreenGui")
    layer.Name, layer.Parent = "HoldGame", playerGui
    local function piece(cls, x, y, w, h, rgb, text, name)
        local g = place(ui(cls, G.host or layer, text), x, y, w, h)
        g.Name = name or cls
        if rgb then g.BackgroundColor3 = Color3.fromRGB(rgb[1], rgb[2], rgb[3]) else g.BackgroundTransparency = 1 end
        return g
    end
    place(ui("TextLabel", layer, o.title or "HOLD THE FLAME, LET GO INSIDE THE BAND"), 600, 120, 560, 30).BackgroundTransparency = 1
    local quit = place(ui("TextButton", layer, "X"), 1705, 170, 40, 40)
    quit.MouseButton1Click:Connect(function() G.quit = true end)
    local label = place(ui("TextLabel", layer, "HOLY BRAZIER"), 1440, 685, 120, 16)
    label.BackgroundTransparency = 1
    local X, Y, L, H = 1327, 704, 347, 16
    if o.vertical then X, Y, L, H = 1500, 330, 340, 18 end
    if o.clip then G.host = piece("Frame", X, Y, L, H, nil, nil, "Holder") end
    local vertical = o.vertical
    local function put(g, from, to) -- fracao da barra; a vertical enche de baixo para cima
        if vertical then place(g, X, Y + L * (1 - to), H, L * (to - from)) else place(g, X + L * from, Y, L * (to - from), H) end
    end
    local track = piece("Frame", X, Y, vertical and H or L, vertical and L or H, { 40, 30, 26 }, nil, "A")
    local fill = not o.late and piece("Frame", X, Y, 0, H, { 80, 160, 110 }, nil, "B") or nil
    local band = piece("Frame", X, Y, 10, H, not o.white and { 122, 253, 141 } or { 250, 250, 250 }, nil, o.white and "Band" or "C")
    if o.tint then -- branca com degrade verde
        band.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        local tint = Instance.new("UIGradient")
        tint.Color = { Keypoints = { { Value = Color3.fromRGB(140, 255, 150) }, { Value = Color3.fromRGB(110, 250, 130) } } }
        tint.Parent = band
    elseif o.plain then
        band.BackgroundColor3 = Color3.fromRGB(200, 200, 205)
    end
    local press = place(ui("TextButton", layer, o.button or "FLAME (SPACE)"), 1330, 740, 344, 73)
    G.host = nil
    local size, v, held, at, wins = o.size or 0.24, 0, false, 0, 0
    local function shuffle()
        at = 0.45 + math.random() * (0.98 - size - 0.45)
        put(band, at, at + size)
    end
    shuffle()
    local function draw() if fill and not o.painted then put(fill, 0, v) end end
    draw()
    local busy, over = 0, nil
    local function close()
        layer:Destroy()
        G.game, G.cut = nil, true
        qd.Visible, compass.Visible = false, false
        task.delay(3, function()
            G.cut = false
            qd.Visible, compass.Visible = true, true
            local me = root()
            if me and (me.Position - b.pos).Magnitude < 16 then
                b.lit, b.prompt.Enabled = true, false
                G.lit += 1
                count.Text = G.lit .. "/3"
            else
                G.missed += 1
                b.prompt.Enabled = true
            end
            task.delay(o.lag or 0.3, guide)
        end)
    end
    local function fail(text)
        G.bad += 1
        G.last = ("%s %.2f %.2f-%.2f"):format(text, v, at, at + size)
        label.Text, held, busy, over = text, false, 0.9, true
        shuffle()
    end
    local function hold(down)
        if G.game ~= b or busy > 0 then if down then G.early = (G.early or 0) + 1 end return end
        if o.swap then press.Text = down and "RELEASE (SPACE)" or "FLAME (SPACE)" end
        if down then
            held = true
            if o.late and not fill then fill = piece("Frame", X, Y, 0, H, { 80, 160, 110 }, nil, "B") end
        elseif held then
            held = false
            if v >= at and v <= at + size then
                wins += 1
                if wins >= (o.rounds or 1) then close() else label.Text = wins .. " / " .. o.rounds; v = 0; shuffle() end
            else
                fail(v > at and "TOO MUCH" or "TOO LITTLE")
            end
        end
    end
    G.step = function(dt)
        busy = math.max(0, busy - dt)
        if over and busy == 0 then label.Text, over = "HOLY BRAZIER", nil end
        if held then
            v = math.min(1, v + (o.speed or 1.1) * (o.curve and 0.5 + v or 1) * dt)
            if o.auto and v > at + size then fail("TOO MUCH") end
        else
            v = math.max(0, v - 3 * dt)
        end
        draw()
    end
    if o.how == "funcao" then
        press.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 then hold(true) end end)
        press.InputEnded:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 then hold(false) end end)
    else
        G.key = function(k, down)
            if k ~= "Space" then return end
            if o.delay then task.delay(o.delay, function() hold(down) end) else hold(down) end
        end
    end
end

local function trigger(b, how)
    if b.lit or not b.prompt.Enabled or G.cut or G.game or (root().Position - b.pos).Magnitude > 10 then return end
    if G.o.accept and G.o.accept ~= how then return end
    b.prompt.Enabled, G.game, G.starts = false, b, G.starts + 1
    task.delay(0.4, function()
        root().CFrame = CFrame.new(b.pos + Vector3.new(10, 0, 0)) -- o jogo leva o personagem para perto da fogueira
        if G.o.hide then qd.Visible = false end
        openGame(b)
    end)
end
SIM.onPrompt = function(p) for _, b in ipairs(braziers) do if b.prompt == p then G.fires += 1; trigger(b, "pedido") end end end
SIM.onHold = function(p, down) for _, b in ipairs(braziers) do if b.prompt == p and down then trigger(b, "segurar") end end end
SIM.onKey = function(down, name)
    keys.down[name] = down or nil
    if down then keys.n[name] = (keys.n[name] or 0) + 1 end
    if name == "E" and down then for _, b in ipairs(braziers) do trigger(b, "tecla") end end
    if G.key then G.key(name, down) end
    if down and (name == "One" or name == "Two") then W.wield(W.slot ~= name and name or nil) end
end
service("RunService").Heartbeat:Connect(function(dt)
    local me = root()
    if not me then return end
    if G.spot then compass.Text = ("Mission %dm"):format((G.spot - me.Position).Magnitude + 0.5) end
    if G.game and G.step then
        G.step(dt)
        if G.game and (me.Position - G.game.pos).Magnitude > 16 then G.left = true end -- saiu de perto no meio do minijogo
    end
end)

SCRIPT()
runSim(0.5)
local H = genv.__GrimoiresHub
local T, C, S = H._test, H.Config, H.State
C.Farm.Mode, C.Combat.Skills = "Current", false

local function setup(o)
    T.Farm.set(false)
    if G.game then G.game = nil end
    for _, l in ipairs(playerGui:GetChildren()) do if l.Name == "HoldGame" then l:Destroy() end end
    for _, b in ipairs(braziers) do b.prompt.Parent.Parent:Destroy() end
    table.clear(braziers)
    G = { o = o or {}, lit = 0, missed = 0, bad = 0, starts = 0, fires = 0 }
    keys.n, W.mouseClicks, W.mouseMoves, chat = {}, 0, 0, 0
    T.Track.prompts, T.Track.fails, T.Track.used, T.Track.tries, T.Track.starts = {}, {}, {}, {}, {}
    T.Act.at, T.Act.log, T.Act.rest, T.Act.lead, T.Act.busy = -99, {}, {}, T.Act.LEAD, false
    qd.Visible, compass.Visible = true, true
    for i, pos in ipairs({ Vector3.new(60, 3, 0), Vector3.new(190, 3, 40), Vector3.new(120, 3, -110) }) do
        local model = Instance.new("Model")
        model.Name, model.Parent = "C5_Beacons_" .. i, stories
        local p = Instance.new("ProximityPrompt")
        p.Name, p.ObjectText, p.ActionText, p.KeyboardKeyCode = "StoryPrompt", "Holy Brazier", "Light", Enum.KeyCode.E
        p.Parent = newPart("Chama", pos, model)
        table.insert(braziers, { pos = pos, prompt = p })
    end
    line.Text, count.Text = "Light the holy braziers", "0/3"
    LocalPlayer:SetAttribute("QuestAlvoNome", line.Text)
    LocalPlayer:SetAttribute("QuestGuide", "Tags:SO_C5_Beacons")
    guide()
    root().CFrame, W.moveTarget = CFrame.new(Vector3.new(30, 3, 0)), nil
    runSim(1)
end
local function run(name, o, limit, badMax)
    setup(o)
    T.Farm.set(true)
    local t = SIM.time
    while not G.done and SIM.time - t < limit do runSim(0.25) end
    check(name .. ": acende as tres", G.done == true, ("%d de 3 em %.0f s | %s | %s | erros %d (%s) | nao contou %d | %s | %s"):format(G.lit, SIM.time - t, S.status, tostring(S.hint), G.bad,
        tostring(G.last), G.missed, table.concat(T.Track.starts, " ; "), table.concat(T.Act.log, " ; ")))
    check(name .. ": solta dentro da faixa", G.bad <= (badMax or 0), G.bad .. " " .. tostring(G.last) .. " | " .. table.concat(T.Act.log, " ; "))
    check(name .. ": fica perto e nao sai pelo X", not G.left and not G.quit and G.missed == 0, tostring(G.left) .. " " .. G.missed)
    check(name .. ": nao mexe no chat nem no mouse", chat == 0 and W.mouseClicks == 0 and W.mouseMoves == 0, chat .. " " .. W.mouseClicks .. " " .. W.mouseMoves)
    runSim(1)
    check(name .. ": solta a tecla", not keys.down.Space and not keys.down.E)
    return SIM.time - t
end

run("video da v10", {}, 60)
check("o relatorio conta como comecou e onde soltou", string.find(H.Report(), "Holy Brazier: pedido direto -> a etapa andou", 1, true) ~= nil
    and string.find(H.Report(), "segurar e soltar: tecla Space, soltou a", 1, true) ~= nil, table.concat(T.Track.starts, " ; ") .. " | " .. table.concat(T.Act.log, " ; "))
run("so abre com a tecla E", { accept = "tecla" }, 70)
check("so abre com a tecla E: o relatorio mostra as tentativas", string.find(table.concat(T.Track.starts, " "), "pedido direto, tecla E -> a etapa andou", 1, true) ~= nil, table.concat(T.Track.starts, " ; "))
run("so abre segurando o objeto", { accept = "segurar" }, 80)
run("painel da missao some no minijogo", { hide = true }, 70)
run("barra lenta", { speed = 0.8 }, 70)
run("barra rapida", { speed = 1.5 }, 70)
run("barra muito rapida com faixa estreita", { speed = 2, size = 0.12 }, 120, 6)
run("barra que acelera", { curve = true, speed = 1.4 }, 80, 2)
run("passou da faixa ja e erro", { auto = true }, 70)
W.dt = 1 / 15
run("15 quadros por segundo", { speed = 1.5 }, 90, 3)
W.dt = 1 / 60
run("60 quadros por segundo", {}, 70)
W.dt = nil
run("botao que so aceita a propria funcao", { how = "funcao" }, 90)
run("faixa branca com nome de faixa", { white = true }, 70)
run("barra dentro de uma caixa", { clip = true }, 70)
run("barra em pe", { vertical = true }, 80)
run("barra que so nasce no aperto", { late = true }, 80)
run("faixa pintada com degrade", { tint = true, title = "HOLY BRAZIER" }, 80)
run("faixa sem cor de alvo: vale o que o titulo pede", { plain = true }, 90)
run("barra que enche so na pintura: solta pelo tempo", { painted = true, size = 0.3 }, 150, 12)
run("botao que muda de texto enquanto segura", { swap = true }, 80)
run("jogo demora 0,25 s para sentir que soltou: aprende no erro", { delay = 0.25, speed = 1.4 }, 90, 3)
run("tres acertos por fogueira", { rounds = 3 }, 120)
run("texto em portugues", { title = "SEGURE A CHAMA, SOLTE DENTRO DA FAIXA", button = "CHAMA (ESPAÇO)" }, 70)
run("guia do jogo demora para trocar de fogueira", { lag = 2.5 }, 80)

-- o jogador aperta E sozinho enquanto o hub esta longe, no meio de um voo para outro lugar
setup({})
line.Text = "Talk to the Village Elder"
LocalPlayer:SetAttribute("QuestAlvoNome", line.Text)
LocalPlayer:SetAttribute("QuestAlvo", Vector3.new(2000, 3, 0))
G.spot = Vector3.new(2000, 3, 0)
C.Move.FlySpeed = 40
T.Farm.set(true)
runSim(1)
root().CFrame = CFrame.new(braziers[1].pos)
trigger(braziers[1], "tecla")
runSim(1.2)
local stood = (root().Position - braziers[1].pos).Magnitude
runSim(2.5)
check("jogador abre no meio do voo: o hub para e joga", G.game == nil and G.cut and G.bad == 0 and not G.left and stood < 16, tostring(G.game) .. " " .. tostring(G.left) .. " " .. stood)
runSim(5)
check("e espera a cena antes de seguir", G.lit == 1 and G.missed == 0, G.lit)
runSim(6)
check("e depois segue o voo", (root().Position - braziers[1].pos).Magnitude > 60, (root().Position - braziers[1].pos).Magnitude)
T.Farm.set(false)
C.Move.FlySpeed = 300

-- desligar o farm no meio solta a tecla
setup({ speed = 0.2 })
T.Farm.set(true)
do
    local t = SIM.time
    while not keys.down.Space and SIM.time - t < 20 do runSim(0.05) end
    check("desligar no meio: estava segurando", keys.down.Space == true)
    T.Farm.set(false)
    runSim(0.5)
    check("desligar no meio: solta a tecla e devolve o personagem", not keys.down.Space and not T.Move.paused and not T.Act.busy)
end

-- modo Andar
C.Move.Mode = "Walk"
run("modo Andar", {}, 120)
C.Move.Mode = "Fly"

-- com o farm ligado quando o minijogo ja esta na tela
setup({})
root().CFrame = CFrame.new(braziers[1].pos)
trigger(braziers[1], "tecla")
runSim(1)
T.Farm.set(true)
do
    local t = SIM.time
    while not G.done and SIM.time - t < 60 do runSim(0.25) end
    check("minijogo ja aberto quando o farm liga", G.done == true and G.bad == 0, G.lit .. " " .. G.bad .. " " .. S.status)
end
T.Farm.set(false)

-- objeto que nao abre de jeito nenhum: desiste, avisa e tenta de novo, sem travar
setup({ accept = "nunca" })
T.Farm.set(true)
runSim(40)
check("objeto surdo: tenta de tres jeitos e avisa", G.fires >= 2 and (keys.n.E or 0) >= 2 and S.hint ~= nil and string.find(table.concat(T.Track.starts, " "), "nada aconteceu", 1, true) ~= nil,
    G.fires .. " " .. tostring(keys.n.E) .. " " .. tostring(S.hint))
G.o.accept = nil
do
    local t = SIM.time
    while not G.done and SIM.time - t < 80 do runSim(0.25) end
    check("objeto surdo que volta a funcionar: termina", G.done == true, G.lit .. " " .. S.status .. " " .. tostring(S.hint))
end
T.Farm.set(false)

-- lista de missoes nas tabelas do jogo (o formato real nao foi medido; aqui sao dois formatos possiveis)
do
    local datas = Instance.new("Folder")
    datas.Name, datas.Parent = "Datas", service("ReplicatedStorage")
    local function module(name, value)
        local m = Instance.new("ModuleScript")
        m.Name, m.Parent = name, datas
        moduleData[m] = value
    end
    local loop = { STORY_5_1 = { Title = "x", Npc = "Cursed Knight Quest Giver", Steps = {
        { Text = "Talk to the Mage", Goal = 1 }, { Text = "Light the holy braziers", Goal = 3, Guide = "Tags:SO_C5_Beacons", Type = "Interact" }, { Text = "Defeat Cursed Knights", Goal = 9 } } } }
    loop.STORY_5_1.Self = loop
    module("MainQuests", loop)
    module("BoardQuests", { { Id = "SQ_7", Objectives = { "Catch the runaway chicken", "Return to the Farmer" } } })
    module("QuestRewards", { Steps = { "Not a step at all" } })
    local all, other = T.Farm.questMap()
    check("le todas as etapas das tabelas do jogo", #all == 5, #all)
    check("separa o que nao e matar nem conversar", #other == 2 and string.find(table.concat(other, "|"), "STORY_5_1.2 | Goal=3 ; Guide=Tags:SO_C5_Beacons ; Text=Light the holy braziers ; Type=Interact", 1, true) ~= nil
        and string.find(table.concat(other, "|"), "SQ_7.1 | Catch the runaway chicken", 1, true) ~= nil, table.concat(other, "\n"))
    check("guarda a lista em arquivo e conta no relatorio", SIM.files["GrimoiresHub/missoes.txt"] ~= nil and string.find(H.Report(), "Etapas nas tabelas do jogo: 5, das quais 2", 1, true) ~= nil)
end

-- botao de espaco que nao e minijogo e nunca sai da tela: o hub testa, desiste e volta ao farm
setup({})
do
    local fixed = place(ui("TextButton", hud, "BROOM (SPACE)"), 60, 800, 160, 30)
    T.Farm.set(true)
    local t, busy = SIM.time, 0
    while SIM.time - t < 400 do runSim(1); if T.Act.busy then busy += 1 end end
    check("botao fixo que nao e minijogo: nao prende o farm", G.done == true and busy < 220, G.lit .. " " .. busy)
    T.Farm.set(false)
    fixed:Destroy()
    runSim(1)
    T.Act.strikes, T.Act.rest = {}, {}
end

check("nenhum erro interno no relatorio", #S.faults == 0 and string.find(H.Report(), "Erros internos do hub (0)", 1, true) ~= nil)
S.fault("teste", "erro de mentira")
S.fault("teste", "erro de mentira")
check("erro interno aparece no relatorio", string.find(H.Report(), "teste (2 vezes): erro de mentira", 1, true) ~= nil)
table.clear(SIM.warns)
S.unload()
runSim(1)
check("nenhum erro de script", #SIM.errors == 0 and #SIM.warns == 0, (SIM.errors[1] or SIM.warns[1]))

print(("%d de %d testes passaram"):format(passed, passed + failed))
if failed > 0 then error("testes falharam") end

---------------- testes das etapas que nao sao de matar ----------------
-- Minijogos inventados para exercitar o hub: as telas do jogo real nao foram medidas. Cada um aceita um so jeito de apertar.
local passed, failed = 0, 0
local function check(name, ok, detail)
    if ok then passed += 1 else
        failed += 1
        print(("FALHOU: %s%s"):format(name, detail ~= nil and "  -> " .. tostring(detail) or ""))
    end
end
print = realPrint
for m in pairs(W.mobs) do W.mobs[m] = nil; m:Destroy() end

-- painel da missao, com os nomes medidos
local qd = ui("Frame", hud); qd.Name = "QuestDisplay"
local ongoing = ui("Frame", ui("Frame", qd)); ongoing.Name = "Ongoing"
local line = place(ui("TextLabel", ongoing, "Descanse"), 20, 220, 200, 12); line.Name = "Label"
ui("TextLabel", ui("Frame", hud), "Nível 60 · 3.7M / 4.1M")
local compass = ui("TextLabel", ui("Frame", hud), "Mission 10m")
local spot = Vector3.new(60, 3, 0)
local function goal(str, pos)
    line.Text = str
    spot = pos or spot
    LocalPlayer:SetAttribute("QuestAlvo", spot)
    LocalPlayer:SetAttribute("QuestAlvoNome", str)
end
-- barra de XP que nunca para de mexer e um botao de loja: fazem parte da HUD normal
local xp = place(ui("Frame", hud), 300, 690, 600, 8)
local fill, mark = place(ui("Frame", xp), 300, 690, 10, 8), place(ui("Frame", xp), 500, 690, 40, 8)
fill.BackgroundColor3, mark.BackgroundColor3 = Color3.fromRGB(240, 200, 60), Color3.fromRGB(60, 220, 90)
local stories = Instance.new("Folder")
stories.Name, stories.Parent = "StoryObjects", workspace

local G = { frames = {} } -- minijogo atual
service("RunService").Heartbeat:Connect(function(dt)
    fill.AbsoluteSize = Vector2.new(300 + 250 * math.sin(SIM.time * 2), 8)
    local me = root()
    if me then compass.Text = ("Mission %dm"):format((spot - me.Position).Magnitude + 0.5) end
    if G.step and G.panel and G.panel.Visible then G.step(dt) end
end)
local keys = { down = {}, n = {} }
SIM.onKey = function(down, name)
    keys.down[name] = down or nil
    if down then keys.n[name] = (keys.n[name] or 0) + 1 end
    if G.panel and G.panel.Visible and G.key then G.key(name, down) end
    if down and (name == "One" or name == "Two") then W.wield(W.slot ~= name and name or nil) end
end
local function panel(name)
    if G.panel then G.panel:Destroy() end
    G = { panel = place(ui("Frame", hud, ""), 400, 300, 480, 160), t = 0, bad = 0 }
    G.panel.Name, G.panel.BackgroundColor3 = name, Color3.fromRGB(20, 20, 30)
    G.panel.Visible = false
    return G
end
local function box(cls, name, x, y, w, h, rgb, text)
    local g = place(ui(cls, G.panel, text), 400 + x, 300 + y, w, h)
    g.Name = name
    if rgb then g.BackgroundColor3 = Color3.fromRGB(rgb[1], rgb[2], rgb[3]) end
    return g
end
local function win() G.won = true; G.panel.Visible = false; line.Text = "Descanse" end
local GREEN, WHITE, GREY, RED = { 60, 220, 90 }, { 250, 250, 250 }, { 70, 70, 80 }, { 220, 50, 50 }

-- objeto da missao que abre o minijogo
local lever = Instance.new("ProximityPrompt")
lever.ObjectText, lever.ActionText, lever.Name = "Old Lever", "Use", "StoryPrompt"
lever.Parent = newPart("Lever", spot, stories)
local used = {}
SIM.onPrompt = function(p)
    table.insert(used, p.ObjectText)
    if p == lever and G.panel and not G.won then task.delay(0.6, function() G.panel.Visible = true end) end
    if G.onPrompt then G.onPrompt(p) end
end

SCRIPT()
runSim(0.5)
local H = genv.__GrimoiresHub
local T, C, S = H._test, H.Config, H.State
local L = T.Logic
C.Farm.Mode, C.Combat.Skills = "Current", false

-- 0) ler a dica de tecla
local function hint(t) local k, how, alone = L.keyHint(t); return k and k .. ":" .. how .. (alone and "!" or "") or "-" end
for text, want in pairs({ ["LIFT  (SPACE)"] = "Space:tap", ["Hold E"] = "E:hold", ["SEGURE (ESPAÇO)"] = "Space:hold", ["Segure E para abrir"] = "E:hold",
    ["[F] Soltar"] = "F:release", ["E"] = "E:tap!", ["Press the F key"] = "F:tap", ["Aperte a tecla Q"] = "Q:tap", ["Aperte A"] = "A:tap", ["←"] = "Left:tap!",
    ["Aperte a porta"] = "-", ["Segure a barra de ESPAÇO"] = "Space:hold", ["Fale com o Guia"] = "-", ["Click the circles"] = "Mouse:tap", ["RELEASE!"] = "Mouse:release",
    ["Colete a lenha"] = "-", ["Mash SPACE"] = "Space:mash" }) do
    check("dica de tecla: " .. text, hint(text) == want, hint(text))
end

local function run(name, limit, text)
    T.Farm.set(false)
    used, keys.n, W.mouseClicks, W.mouseMoves = {}, {}, 0, 0
    T.Act.at, T.Act.log = -99, {}
    T.Track.prompts, T.Track.fails = {}, {}
    goal(text or "Use the old lever", Vector3.new(60, 3, 0))
    root().CFrame, W.moveTarget = CFrame.new(Vector3.new(40, 3, 0)), nil
    runSim(1)
    T.Farm.set(true)
    local t = SIM.time
    while not G.won and SIM.time - t < limit do runSim(0.25) end
    local detail = ("%.0f s | %s | %s | %s | erros %d"):format(SIM.time - t, S.status, tostring(S.hint), table.concat(T.Act.log, " ; "), G.bad or 0)
    if name then check(name, G.won == true, detail) end
    check((name or "") .. ": sem mexer no mouse", W.mouseClicks == 0 and W.mouseMoves == 0, W.mouseClicks .. " | " .. W.mouseMoves)
    return detail
end

-- 1) apertar sem parar: a barra desce sozinha
local function lift(how)
    panel("Lift")
    local b = box("TextButton", "Go", 150, 60, 180, 40, GREY, "LIFT  (SPACE)")
    G.power = 0
    G.step = function(dt) G.power = math.max(0, G.power - 2.5 * dt); if G.power >= 12 then win() end end
    if how == "tecla" then G.key = function(k, down) if k == "Space" and down then G.power += 1 end end
    else b.Activated:Connect(function() G.power += 1 end) end
end
lift("tecla")
run("levantar apertando espaco sem parar", 30)
lift("funcao")
run("levantar pela funcao do botao", 30)

-- 2) barra com marcador andando e centro verde, tres acertos seguidos; errar zera
local function bar(how, speed, text)
    panel("Timing")
    box("Frame", "Track", 40, 80, 400, 20, GREY)
    local zone, mk = box("Frame", "Mid", 190, 80, 60, 20, GREEN), box("Frame", "Pin", 40, 74, 6, 32, WHITE)
    local b = box("TextButton", "Confirm", 160, 120, 160, 30, GREY, text)
    if not text then b:Destroy() end
    local x, dir, hits = 40, 1, 0
    G.step = function(dt)
        x += dir * speed * dt
        if x > 434 then x, dir = 434, -1 elseif x < 40 then x, dir = 40, 1 end
        mk.AbsolutePosition = Vector2.new(400 + x, 374)
    end
    local function press()
        if x + 3 >= 190 and x + 3 <= 250 then
            hits += 1
            x = 40 + (hits * 97) % 80
            dir = 1
            if hits >= 3 then win() end
        else hits = 0; G.bad += 1 end
    end
    if how == "tecla" then G.key = function(k, down) if k == "Space" and down then press() end end
    elseif how == "E" then G.key = function(k, down) if k == "E" and down then press() end end
    elseif how == "funcao" then b.MouseButton1Down:Connect(press) end
end
bar("tecla", 300, "TAKE OFF (SPACE)")
run("barra do tempo certo pela tecla", 40)
check("barra: sem errar", G.bad == 0, G.bad)
bar("funcao", 420, "Confirmar rota")
run("barra do tempo certo pelo botao", 60)
check("barra pelo botao: sem errar", G.bad == 0, G.bad)
bar("E", 300, "Press E")
run("barra do tempo certo com outra tecla", 40)
bar("tecla", 260, nil)
run("barra sem dica nenhuma: tenta espaco", 60)

-- 3) segurar e soltar: a barra so enche enquanto segura; soltar fora do verde recomeca
local function charge(how, text)
    panel("Charge")
    box("Frame", "Track", 40, 80, 400, 20, GREY)
    local zone, f = box("Frame", "Sweet", 300, 80, 50, 20, GREEN), box("Frame", "Fill", 40, 80, 2, 20, { 240, 200, 60 })
    local b = box("TextButton", "Hold", 160, 120, 160, 30, GREY, text)
    local w, held = 0, false
    local function press(down)
        if down then held, w = true, 0
        elseif held then
            held = false
            if 40 + w >= 300 and 40 + w <= 350 then win() else G.bad += 1 end
        end
    end
    G.step = function(dt)
        if held then w = math.min(400, w + 220 * dt) else w = 0 end
        f.AbsoluteSize = Vector2.new(math.max(2, w), 20)
    end
    if how == "tecla" then G.key = function(k, down) if k == "Space" then press(down) end end
    else
        b.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 then press(true) end end)
        b.InputEnded:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 then press(false) end end)
    end
end
charge("tecla", "HOLD (SPACE)")
run("segurar e soltar no verde pela tecla", 40)
check("segurar pela tecla: solta certo de primeira", G.bad == 0, G.bad)
charge("funcao", "Clique e solte")
run("clicar e soltar no verde pelo botao", 40)
charge("funcao", "Puxar")
run("clicar e soltar sem nenhuma dica no texto", 40)

-- 4) segurar ate encher
panel("Fill")
box("Frame", "Track", 40, 80, 400, 20, GREY)
local f4 = box("Frame", "Progress", 40, 80, 2, 20, { 240, 200, 60 })
box("TextLabel", "Tip", 160, 120, 160, 30, nil, "Segure E")
do
    local w, held = 0, false
    G.key = function(k, down) if k == "E" then held = down end end
    G.step = function(dt)
        w = math.clamp(w + (held and 100 or -300) * dt, 0, 400)
        f4.AbsoluteSize = Vector2.new(math.max(2, w), 20)
        if w >= 400 then win() end
    end
end
run("segurar ate encher", 40)
check("segurar ate encher: uma vez so", (keys.n.E or 0) == 1, keys.n.E)

-- 4b) enche e so vale quando solta com a barra cheia
panel("FillRelease")
box("Frame", "Track", 40, 80, 400, 20, GREY)
local f4b = box("Frame", "Progress", 40, 80, 2, 20, { 240, 200, 60 })
box("TextLabel", "Tip", 160, 120, 160, 30, nil, "Segure E")
do
    local w, held = 0, false
    G.key = function(k, down)
        if k ~= "E" then return end
        if held and not down then if w >= 400 then win() else G.bad += 1 end end
        held = down
    end
    G.step = function(dt)
        w = math.clamp(w + (held and 200 or -300) * dt, 0, 400)
        f4b.AbsoluteSize = Vector2.new(math.max(2, w), 20)
    end
end
keys.n = {}
run("segurar ate encher e soltar", 12)
check("solta logo que enche, de primeira", G.bad == 0 and keys.n.E == 1, tostring(G.bad) .. " " .. tostring(keys.n.E))

-- 5) equilibrar por seis segundos, com os lados certos e invertidos
local function balance(sign)
    panel("Balance")
    box("Frame", "Track", 40, 80, 400, 20, GREY)
    box("Frame", "Safe", 180, 80, 120, 20, GREEN)
    local mk = box("Frame", "Needle", 236, 74, 8, 32, WHITE)
    box("TextLabel", "Title", 140, 20, 200, 20, nil, "Balance (A / D)")
    box("TextLabel", "KeyA", 40, 120, 30, 30, nil, "A"); box("TextLabel", "KeyD", 410, 120, 30, 30, nil, "D")
    local x, v, ok = 240, 0, 0
    G.step = function(dt)
        local push = (keys.down.D and 1 or 0) - (keys.down.A and 1 or 0)
        v = v + (push * sign * 420 + math.sin(SIM.time * 1.7) * 120 + (x - 240) * 0.8) * dt
        v = v * 0.985
        x = math.clamp(x + v * dt, 40, 440)
        if x <= 40 or x >= 440 then v = 0 end
        mk.AbsolutePosition = Vector2.new(400 + x - 4, 374)
        ok = (x > 180 and x < 300) and ok + dt or 0
        if ok >= 6 then win() end
    end
end
balance(1)
run("equilibrar no centro por seis segundos", 60)
balance(-1)
run("equilibrar com os lados invertidos", 60)
check("equilibrio: solta as teclas no fim", not keys.down.A and not keys.down.D)

-- 6) quarenta circulos vermelhos que ficam verdes, antes do tempo acabar
panel("Sense")
G.panel.AbsoluteSize = Vector2.new(700, 380)
box("TextLabel", "Title", 140, 5, 200, 20, nil, "Clique nos círculos")
do
    local left, clock = 40, 0
    for i = 0, 39 do
        local c = box("ImageButton", "Circle", 20 + (i % 10) * 45, 40 + (i // 10) * 45, 36, 36, RED)
        local done = false
        c.MouseButton1Click:Connect(function() if done then return end; done = true; c.BackgroundColor3 = Color3.fromRGB(60, 220, 90); left -= 1; if left == 0 then win() end end)
    end
    G.step = function(dt) clock += dt; if clock > 15 then G.bad += 1 end end
end
run("quarenta circulos antes do tempo", 25)

-- 7) sequencia de letras
panel("Keys")
do
    local order, at, slots = { "W", "D", "A", "S", "E" }, 1, {}
    for i, k in ipairs(order) do slots[i] = box("TextLabel", "Slot" .. i, 60 + i * 50, 80, 40, 40, GREY, k) end
    G.key = function(k, down)
        if not down then return end
        if k == order[at] then slots[at].BackgroundColor3 = Color3.fromRGB(60, 220, 90); at += 1; if at > #order then win() end else G.bad += 1 end
    end
end
run("sequencia de letras", 30)
check("sequencia de letras: na ordem", G.bad == 0, G.bad)

-- 8) objeto que so aceita segurar de verdade
if G.panel then G.panel:Destroy(); G = {} end
local heldAt
SIM.onHold = function(p, down)
    if down then heldAt = SIM.time elseif heldAt and SIM.time - heldAt >= p.HoldDuration then p.Triggered:Fire(); if p == lever then G.won = true; line.Text = "Descanse" end end
end
lever.HoldDuration = 2
run("segurar o objeto pelo tempo que ele pede", 30)
lever.HoldDuration = 0
SIM.onHold = nil

-- 9) coletar com contador, cada um clicavel
lever.Enabled = false
G = {}
local got = 0
local herbs = {}
for i = 1, 3 do
    local cd = Instance.new("ClickDetector")
    cd.Parent = newPart("Herb", Vector3.new(60 + i * 5, 3, 4), stories)
    herbs[cd] = true
end
local stray = Instance.new("ClickDetector")
stray.Parent = newPart("Door", Vector3.new(140, 3, 0), workspace)
SIM.onClickDetector = function(c)
    if (c.Parent.Position - root().Position).Magnitude > 10 then G.far = true return end
    if not herbs[c] then G.stray = true return end
    herbs[c] = nil
    c.Parent:Destroy()
    got += 1
    line.Text = got >= 3 and "Descanse" or ("Collect the herbs %d/3"):format(got)
    LocalPlayer:SetAttribute("QuestAlvoNome", line.Text)
    G.won = got >= 3
end
run("coletar tres objetos clicaveis", 40, "Collect the herbs 0/3")
check("coletar: so os da missao e de perto", not G.stray and not G.far)

-- 10) basta encostar no ponto
G = {}
local touch = service("RunService").Heartbeat:Connect(function()
    local me = root()
    if me and line.Text == "Reach the old bridge" and (me.Position - spot).Magnitude < 2.5 then G.won = true; line.Text = "Descanse" end
end)
run("encostar no ponto exato", 30, "Reach the old bridge")
touch:Disconnect()

-- 11) o que nao e minijogo fica quieto: loja, bolsa, aviso e barra comum
lever.Enabled = true
local function quiet(name, build)
    panel(name)
    build()
    local seconds = SIM.time
    G.touched = 0
    for _, d in ipairs(G.panel:GetDescendants()) do
        if d:IsA("GuiButton") then for _, n in ipairs({ "Activated", "MouseButton1Down", "MouseButton1Click", "InputBegan" }) do d[n]:Connect(function() G.touched += 1 end) end end
    end
    run(nil, 25)
    check(name .. ": nao aperta nada", G.touched == 0, G.touched .. " | " .. table.concat(T.Act.log, " ; "))
end
quiet("Loja", function()
    box("TextLabel", "Title", 140, 5, 200, 20, nil, "Shop")
    for i = 0, 5 do box("ImageButton", "Slot", 20 + i * 50, 60, 40, 40, RED) end
    box("TextButton", "Buy", 160, 120, 160, 30, GREEN, "Buy 100 Robux")
end)
quiet("Bolsa", function()
    for i = 0, 11 do box("ImageButton", "Slot", 20 + (i % 6) * 50, 40 + (i // 6) * 50, 40, 40, GREY) end
end)
quiet("Aviso", function()
    box("TextLabel", "Title", 140, 5, 200, 20, nil, "New area discovered")
    box("TextLabel", "Text", 140, 45, 200, 20, nil, "Frontier")
    box("Frame", "Line", 140, 70, 200, 2, WHITE)
end)
check("a barra de XP da HUD nunca vira minijogo", (keys.n.Space or 0) == 0, keys.n.Space)

-- 12) painel desconhecido e minijogo surdo: o relatorio guarda a tela
check("painel desconhecido vai para o relatorio", string.find(H.Report(), "New area discovered", 1, true) ~= nil)
bar("ninguem", 300, "TAKE OFF (SPACE)")
run(nil, 130)
local text = H.Report()
check("minijogo que nao responde: avisa e guarda a tela", string.find(text, "minijogo sem efeito (tempo certo) em Timing", 1, true) ~= nil and SIM.files["GrimoiresHub/etapas.txt"] ~= nil, table.concat(T.Act.log, " ; "))
G.panel:Destroy()
G = { won = false }

-- 13) etapa de matar: o hub nao mexe em painel nenhum
panel("Timing")
bar("tecla", 300, "TAKE OFF (SPACE)")
T.Farm.set(false)
goal("Defeat the Rogue Mage", Vector3.new(60, 3, 0))
G.panel.Visible = true
runSim(1)
T.Quest.talkedAt = nil
keys.n = {}
T.Farm.set(true)
runSim(12)
check("etapa de matar: nenhum minijogo", not G.won and (keys.n.Space or 0) == 0, keys.n.Space)
T.Farm.set(false)
G.panel:Destroy()
G = {}

-- 13b) botao "HOLD (SPACE)" solto, igual ao "LIFT  (SPACE)" que o jogo mostra: segura em vez de repetir
do
    keys.n = {}
    local down, held, long = nil, 0, 0
    local b = place(ui("TextButton", hud, "HOLD  (SPACE)"), 560, 400, 160, 30)
    G = { step = nil, panel = b, key = function(k, d)
        if k ~= "Space" then return end
        if d then down = SIM.time elseif down then held = SIM.time - down; long = math.max(long, held); down = nil end
    end }
    goal("Talk to the Village Elder", Vector3.new(9000, 3, 0)) -- aparece no caminho, sem o hub ter mexido em nada
    T.Act.at = -99
    task.spawn(function() while b.Visible do task.wait(0.05); if down and SIM.time - down >= 1.5 then long = SIM.time - down; b.Visible = false end end end)
    T.Farm.set(true)
    local t = SIM.time
    while b.Visible and SIM.time - t < 15 do runSim(0.5) end
    check("botao HOLD (SPACE) solto: segura", not b.Visible and (keys.n.Space or 0) <= 2, tostring(b.Visible) .. " " .. tostring(keys.n.Space) .. " " .. long)
    runSim(1)
    check("depois de segurar, solta a tecla", not keys.down.Space)
    T.Farm.set(false)
    b:Destroy()
    G = {}
end

-- 14) bau de boss: aparece uns segundos depois, um pouco longe, e so abre segurando; os outros baus ficam fechados
C.Combat.FlyPosition = "Glue"
local opened, plain = 0, 0
local other = Instance.new("ProximityPrompt")
other.ObjectText, other.ActionText, other.Parent = "Chest", "Open", newPart("TreasureChest", Vector3.new(30, 3, 20), workspace)
local bossChest
local chestName, chestAt = "BossChest_Model", Vector3.new(85, 3, 30)
local base = W.damage
W.damage = function(m)
    base(m)
    if W.mobs[m] or m.Name ~= "Rogue Mage" then return end
    line.Text = "Talk to the Village Elder"
    task.delay(2.5, function()
        local model = Instance.new("Model")
        model.Name, model.Parent = chestName, workspace
        bossChest = Instance.new("ProximityPrompt")
        bossChest.ObjectText, bossChest.ActionText, bossChest.HoldDuration = "Chest", "Open", 1
        bossChest.Parent = newPart("Lid", chestAt, model)
    end)
end
SIM.onPrompt = function(p) if p == other then plain += 1 end end
SIM.onHold = function(p, down)
    if down then heldAt = SIM.time return end
    if p == bossChest and SIM.time - heldAt >= 1 and (p.Parent.Position - root().Position).Magnitude < 10 then opened += 1; p.Enabled = false end
end
local mage = W.spawnMob("Rogue Mage", Vector3.new(60, 3, 0), 60)
mage:SetAttribute("Boss", true)
root().CFrame = CFrame.new(Vector3.new(40, 3, 0))
goal("Defeat the Rogue Mage", Vector3.new(60, 3, 0))
runSim(1)
T.Farm.set(true)
local t0 = SIM.time
while opened == 0 and SIM.time - t0 < 60 do runSim(0.5) end
check("abre o bau do boss", opened == 1, S.status .. " | " .. tostring(S.hint) .. " | " .. table.concat(S.chestLog, " ; "))
runSim(3)
check("depois do bau volta para a missao", S.bossKill == nil and S.chests == 1 and not string.find(S.status, "baú", 1, true), S.status)
check("outros baus continuam fechados", plain == 0, plain)
-- mata o boss outra vez e conta quantos baus o hub abriu
local function again()
    opened, S.chests = 0, 0
    bossChest.Parent.Parent:Destroy()
    for m in pairs(W.mobs) do W.mobs[m] = nil; m:Destroy() end -- os que renasceram nao sao boss
    local boss = W.spawnMob("Rogue Mage", Vector3.new(60, 3, 0), 60)
    boss:SetAttribute("Boss", true)
    goal("Defeat the Rogue Mage", Vector3.new(60, 3, 0))
    local t = SIM.time
    while W.mobs[boss] and SIM.time - t < 40 do runSim(0.5) end
    runSim(15)
    return W.mobs[boss] == nil
end
chestAt = Vector3.new(330, 3, 0)
local died = again()
check("bau longe de onde o boss morreu nao conta", died and opened == 0 and S.chests == 0, tostring(died) .. " " .. opened)
chestAt = Vector3.new(85, 3, 30)
C.Farm.BossChests = false
died = again()
check("opcao desligada: nao liga para o bau", died and opened == 0 and S.chests == 0, tostring(died) .. " " .. opened)
C.Farm.BossChests, chestName = true, "Reward" -- sem "boss" no nome: vale porque nasceu depois da luta
died = again()
check("opcao ligada de novo: abre", died and opened == 1 and S.chests == 1, tostring(died) .. " " .. opened)
T.Farm.set(false)
S.unload()
runSim(1)
check("nenhum erro de script", #SIM.errors == 0 and #SIM.warns == 0, (SIM.errors[1] or SIM.warns[1]))

print(("%d de %d testes passaram"):format(passed, passed + failed))
if failed > 0 then error("testes falharam") end

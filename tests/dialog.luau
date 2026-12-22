---------------- testes do dialogo e da luta por cima ----------------
-- Dialogo como no print da v2: "2 CANCELAR" a esquerda, "1 ACEITAR" a direita, com a missao rastreada em portugues.
-- Nao se sabe por qual caminho o jogo aceita a escolha, entao cada caso aceita so um.
local passed, failed = 0, 0
local function check(name, ok, detail)
    if ok then passed += 1 else
        failed += 1
        print(("FALHOU: %s%s"):format(name, detail ~= nil and "  -> " .. tostring(detail) or ""))
    end
end
print = realPrint

tracker.Visible = false
ui("TextLabel", ui("Frame", hud), "Nível 60 · 3.7M / 4.1M")
local panel = ui("Frame", hud)
place(ui("TextLabel", panel, "CAPÍTULO 1 · CINZAS NA"), 20, 200, 120, 12)
local line = place(ui("TextLabel", panel, "Fale com o Guardião da Estrada"), 20, 220, 150, 12)
local count = place(ui("TextLabel", panel, ""), 20, 232, 40, 12)
place(ui("TextLabel", panel, "XP 8,209,260"), 80, 250, 80, 12)
local compass = ui("TextLabel", ui("Frame", hud), "Mission 10m")
local target
service("RunService").Heartbeat:Connect(function()
    local me = root()
    if me and target then compass.Text = ("Mission %dm"):format((target - me.Position).Magnitude + 0.5) end
end)

-- NPC com o nome do Model em ingles e a plaquinha em portugues
local warden = newBody("Road Warden 2", Vector3.new(14, 3, 0), workspace, 100)
local plate = Instance.new("BillboardGui")
plate.Parent = warden
ui("TextLabel", plate, "[Nv. 10] Guardião da Estrada")
local talk = Instance.new("ProximityPrompt")
talk.Parent = warden.PrimaryPart

local box = ui("Frame", hud, "")
place(ui("TextLabel", box, "Guardião da Estrada [Nv. 10]"), 330, 420, 200, 20)
place(ui("TextLabel", box, "Encontre a caravana, liberte o condutor e espante os batedores que o levaram."), 330, 450, 500, 40)
local cancel, accept = place(ui("ImageButton", box), 640, 500, 140, 30), place(ui("ImageButton", box), 800, 500, 140, 30)
local parts = {}
local function layout(loose)
    for _, l in ipairs(parts) do l:Destroy() end
    local function add(b, digit, word, x)
        local parent = loose and box or b
        table.insert(parts, place(ui("TextLabel", parent, digit), x + 5, 505, 16, 20))
        table.insert(parts, place(ui("TextLabel", parent, word), x + 40, 505, 90, 20))
        table.insert(parts, place(ui("TextLabel", parent, word), x + 41, 506, 90, 20)) -- sombra
    end
    add(cancel, "2", "CANCELAR", 640)
    add(accept, "1", "ACEITAR", 800)
end

local D = { opens = 0, accepts = 0, cancels = 0 }
local function show(on)
    D.open = on
    box.Visible = on or D.slide == true
    local y = (on or not D.slide) and 500 or 900
    for _, b in ipairs({ cancel, accept }) do b.AbsolutePosition = Vector2.new(b.AbsolutePosition.X, y) end
    for _, l in ipairs(parts) do l.AbsolutePosition = Vector2.new(l.AbsolutePosition.X, y + 5) end
end
local function yes()
    if not D.open then return end
    D.accepts += 1
    show(false)
    line.Text = D.nextLine or "Descanse"
    if D.onYes then D.onYes() end
end
local function no() D.cancels += 1; show(false) end
W.onClick, W.deaf = {}, {}
cancel.Activated:Connect(no)
accept.Activated:Connect(function() if D.how == "funcao" then yes() end end)
W.onClick[cancel] = no
W.onClick[accept] = function() if D.how == "clique" then yes() end end
W.onKey = function(name)
    if not D.open then return false end
    if name == "One" and D.how == "tecla" then yes() end
    if name == "Two" then no() end
    return name == "One" or name == "Two"
end
local cage
local basePrompt = SIM.onPrompt
SIM.onPrompt = function(p)
    if p == talk then D.opens += 1; show(true) elseif p == cage then D.freed = true; line.Text = "Espante os batedores" else basePrompt(p) end
end
layout(false)
show(false)

SCRIPT()
runSim(0.5)
local H = genv.__GrimoiresHub
local T, C, S = H._test, H.Config, H.State
C.Move.Mode = "Walk"
local L = T.Logic

-- leitura
local function word(t) local w, d = L.choice(t); return w .. ":" .. tostring(d) end
check("botao com atalho", word("1 ACEITAR") == "aceitar:1" and word("[2] Cancelar") == "cancelar:2" and word("ACEITAR 1") == "aceitar:1" and word("Aceitar") == "aceitar:nil", word("[2] Cancelar"))
check("nomes em portugues no plural", L.key("Batedores Bandidos") == L.key("[Nv. 10] Batedor Bandido") and L.key("Ladrões") == L.key("Ladrão"), L.key("[Nv. 10] Batedor Bandido"))
check("etapas da missao do print", L.objective("Espante os batedores") == "kill" and L.objective("Liberte o condutor") == "other" and L.objective("Encontre a caravana") == "other")

-- 1) cada jeito de aceitar, com o texto dentro do botao e solto por cima dele
C.Farm.Mode = "Current"
local function try(name, how, loose, slide, open)
    T.Farm.set(false)
    C.Farm.FreeMouse, W.mouseClicks, W.mouseMoves = how ~= "clique", 0, 0
    D.how, D.slide, D.opens, D.accepts, D.cancels, D.nextLine = how, slide, 0, 0, 0, nil
    T.Input.best = nil
    layout(loose)
    show(open == true)
    line.Text, target = "Fale com o Guardião da Estrada", Vector3.new(14, 3, 0)
    root().CFrame, W.moveTarget = CFrame.new(Vector3.new(0, 3, 0)), nil
    runSim(1)
    T.Farm.set(true)
    local t = SIM.time
    while D.accepts == 0 and SIM.time - t < 60 do runSim(0.5) end
    local detail = ("%.0f s | aberturas %d | %s | %s"):format(SIM.time - t, D.opens, S.status, table.concat(T.Input.log, " ; "))
    check(name, D.accepts == 1 and SIM.time - t < 15, detail)
    if how ~= "clique" then check(name .. ": sem encostar no mouse", W.mouseClicks == 0 and W.mouseMoves == 0, W.mouseClicks .. " | " .. W.mouseMoves) end
    check(name .. ": nunca cancela nem reabre a conversa", D.cancels == 0 and D.opens <= 1, detail)
    runSim(3)
end
try("aceita com clique de mouse", "clique", false)
check("lembra o jeito que funcionou", T.Input.best == "clique", T.Input.best)
try("aceita com a tecla do numero", "tecla", false)
try("aceita com a funcao do botao", "funcao", false)
try("texto solto em cima do botao, clique", "clique", true)
try("texto solto em cima do botao, tecla", "tecla", true)
try("texto solto em cima do botao, funcao", "funcao", true)
try("dialogo que fica fora da tela em vez de invisivel", "clique", false, true)
try("dialogo ja aberto quando o farm liga", "clique", false, false, true)
D.slide = nil

-- 2) a HUD do hub por cima do botao nao atrapalha
local U = T.UI
U.setMinimized(false)
U.window.AbsolutePosition, U.window.AbsoluteSize = Vector2.new(380, 200), Vector2.new(600, 400)
W.hubRect = { x = 380, y = 258, w = 600, h = 400 }
try("hub aberto em cima do botao", "clique", false)
check("a HUD volta depois do clique", S.gui.Enabled == true and W.clicksOnHub == 0, W.clicksOnHub)
W.hubRect = nil
U.window.AbsolutePosition, U.window.AbsoluteSize = Vector2.new(0, 0), Vector2.new(1, 1)

-- 3) a missao do print inteira: encontrar, libertar e espantar, voando por cima dos mobs
local camp = Vector3.new(420, 3, -260)
local scouts = {}
D.nextLine = "Encontre a caravana"
local function plateOf(m, text) for _, d in ipairs(m:GetDescendants()) do if d:IsA("TextLabel") then d.Text = text end end end
local function wave()
    for i = 1, 3 do
        plateOf(W.spawnMob("Wild Boar", camp + Vector3.new(-8 * i, 0, 30)), "[Nv. 70] Javali")
        plateOf(W.spawnMob("Mob_17", camp + Vector3.new(9 * i, 0, 45)), "[Nv. 10] Batedor Bandido")
    end
end
D.onYes = function()
    target = camp
    local crate = newPart("Cage", camp + Vector3.new(6, 0, 4), workspace)
    cage = Instance.new("ProximityPrompt")
    cage.ActionText = "Libertar"
    cage.Parent = crate
end
service("RunService").Heartbeat:Connect(function()
    local me = root()
    if me and line.Text == "Encontre a caravana" and (camp - me.Position).Magnitude < 25 then line.Text = "Liberte o condutor" end
    if line.Text == "Espante os batedores" and not D.wave then
        D.wave = true
        line.Text, count.Text = "Derrote Batedores Bandidos", "0/3"
        wave()
    end
end)
local base, boars, got = W.damage, 0, 0
local down, frames = 0, 0
W.damage = function(m)
    local d = W.mobs[m]
    local way = m.PrimaryPart.Position - root().Position
    base(m)
    if way.Y < -2 then frames += 1 end -- o primeiro golpe pode sair ainda subindo para cima do mob
    local miss = (root().CFrame.LookVector - way.Unit).Magnitude
    if way.Y < -2 and miss < 0.3 then down += 1 end
    if d.kind == "Wild Boar" then boars += 1 end
    if W.mobs[m] == nil and d.kind == "Mob_17" and count.Text ~= "" then
        got += 1
        count.Text = got .. "/3"
        if got == 3 then line.Text, count.Text = "Descanse", "" end
    end
end
T.Farm.set(false)
C.Move.Mode, C.Move.FlyPosition, C.Move.FlyHeight, D.how, D.accepts = "Fly", "Above", 6, "tecla", 0
layout(false)
show(false)
line.Text, target = "Fale com o Guardião da Estrada", Vector3.new(14, 3, 0)
root().CFrame = CFrame.new(Vector3.new(0, 3, 0))
runSim(1)
T.Farm.set(true)
local t0 = SIM.time
while got < 3 and SIM.time - t0 < 240 do runSim(1) end
check("missao inteira: aceita, acha, liberta e espanta", D.freed == true and got == 3, ("%s | %s | %d/3 | %s"):format(S.status, tostring(S.hint), got, line.Text))
check("bate so nos mobs da missao, pela plaquinha em portugues", boars == 0, boars)
check("golpeia por cima, com o corpo virado para o mob", frames > 5 and down == frames, down .. " de " .. frames)
runSim(4)
check("depois da luta fica em pe", math.abs(root().CFrame.LookVector.Y) < 0.1, root().CFrame.LookVector.Y)
T.Farm.set(false)

-- 4) altura demais para o golpe: troca de posicao sozinho e guarda a que acerta
C.Move.FlyHeight = 12
T.Combat.recalibrate()
line.Text, count.Text, target, got = "Derrote Batedores Bandidos", "0/3", camp, 0
root().CFrame = CFrame.new(camp)
runSim(1)
T.Farm.set(true)
t0 = SIM.time
while got < 3 and SIM.time - t0 < 90 do runSim(1) end
check("golpe nao alcanca: acha outra posicao", got == 3 and T.Combat.setup() ~= "2/Above", got .. " | " .. table.concat(T.Combat.log, " ; "))
T.Farm.set(false)

-- 4b) os dialogos do jogo, com o numero no texto: varias paginas no mesmo botao, menu de perguntas e a ultima so com FECHAR
box:Destroy()
C.Farm.FreeMouse, W.mouseClicks, W.mouseMoves, W.onKey = true, 0, 0, nil
local page = ui("Frame", hud, "", false)
local said = place(ui("TextLabel", page), 330, 450, 500, 40)
local opts = {}
for i = 1, 3 do opts[i] = place(ui("TextButton", page), 480 + 160 * i, 500, 140, 30) end
local track = place(ui("TextButton", hud, "RASTREAR LIGA"), 20, 300, 90, 20)
local menu = place(ui("TextButton", hud, "Button"), 20, 330, 90, 20)
local G = { pages = {} }
track.Activated:Connect(function() G.loose = (G.loose or 0) + 1 end)
menu.Activated:Connect(function() G.loose = (G.loose or 0) + 1 end)
local function turn(n) -- G.pages[n] = { fala, opcao, opcao... }; opcao = { texto, proxima pagina, "fim" ou "na terceira" conversa }
    G.at = n
    local p = G.pages[n]
    page.Visible = p ~= nil
    if not p then return end
    said.Text = p[1]
    for i, b in ipairs(opts) do
        local o = p[i + 1]
        b.Visible, b.Text = o ~= nil, o and o[1] or ""
    end
end
for i, b in ipairs(opts) do
    b.Activated:Connect(function()
        local o = page.Visible and G.pages[G.at][i + 1]
        if not o then return end
        table.insert(G.pressed, o[1])
        if o[2] == "fim" or type(o[2]) == "string" and G.opens >= 3 then turn(nil); line.Text = "Descanse" else turn(type(o[2]) == "number" and o[2] or nil) end
    end)
end
SIM.onPrompt = function(p)
    if p ~= talk then G.loose = (G.loose or 0) + 1; return end
    if page.Visible then return end
    G.opens += 1
    turn(1)
end
local function read(name, pages, opens, limit)
    T.Farm.set(false)
    turn(nil)
    G.pages, G.pressed, G.opens, G.loose = pages, {}, 0, 0
    line.Text, count.Text, target = "Fale com o Guardião da Estrada", "", Vector3.new(14, 3, 0)
    root().CFrame, W.moveTarget = CFrame.new(Vector3.new(0, 3, 0)), nil
    runSim(1)
    T.Farm.set(true)
    local t = SIM.time
    while line.Text ~= "Descanse" and SIM.time - t < 90 do runSim(0.5) end
    local detail = ("%.0f s | %d aberturas | %s | %s"):format(SIM.time - t, G.opens, S.status, table.concat(G.pressed, ", "))
    check(name, line.Text == "Descanse" and SIM.time - t < limit and G.opens <= opens, detail)
    check(name .. ": nada fora do dialogo", G.loose == 0, G.loose)
end
read("ultima pagina so com FECHAR", { { "Os mineiros disseram que as pedras foram mandadas para o norte.", { "1 FECHAR", "fim" } } }, 1, 12)
local long = {}
for i = 1, 14 do long[i] = { ("Fala de numero %d, com texto bastante para caber."):format(i), { "PRÓXIMO 1", i + 1 } } end
long[15] = { "Agora va para o norte e procure as casas nobres.", { "1 FECHAR", "fim" } }
read("quinze paginas no mesmo botao", long, 1, 40)
read("menu de perguntas e FECHAR", {
    { "O que voce quer saber sobre as pedras de mana?", { "1 Quem levou as pedras?", 2 }, { "2 Onde ficam as minas?", 3 }, { "3 FECHAR", "fim" } },
    { "Foram os magos da terra, na noite passada.", { "1 VOLTAR", 1 } },
    { "Do outro lado da montanha, perto do rio.", { "1 VOLTAR", 1 } },
}, 1, 40)
read("FECHAR sem avancar na primeira vez: fala de novo", { { "Volte quando estiver pronto para subir a montanha.", { "1 FECHAR", "na terceira" } } }, 3, 70)
check("nenhum dialogo encostou no mouse", W.mouseClicks == 0 and W.mouseMoves == 0, W.mouseClicks .. " | " .. W.mouseMoves)
T.Farm.set(false)
turn(nil)

-- 5) objetivo com verbo que o hub nao conhece: le pelo painel
line.Text, count.Text = "Apague as fogueiras do acampamento", ""
runSim(1)
local tr = T.Quest.readTracked()
check("verbo desconhecido: acha pelo painel da missao", tr and tr.kind == "other" and tr.text == "Apague as fogueiras do acampamento", tr and tr.text)

-- 6) relatorio
G.pages = { { "Encontre a caravana e liberte o condutor.", { "1 ACEITAR", "fim" } } }
turn(1)
runSim(0.5)
local text = H.Report()
check("relatorio traz as escolhas do dialogo", string.find(text, "'1 ACEITAR' tecla 1", 1, true) ~= nil and string.find(text, "funcionou", 1, true) ~= nil)
S.unload()
runSim(1)
check("nenhum erro de script", #SIM.errors == 0 and #SIM.warns == 0, (SIM.errors[1] or SIM.warns[1]))

print(("%d de %d testes passaram"):format(passed, passed + failed))
if failed > 0 then error("testes falharam") end

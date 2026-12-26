---------------- testes de deixar o farm sozinho: etapas que nao sao de matar e etapas que travam ----------------
-- Medidos no jogo: atributos MobLevel e Boss, ActiveQuests em JSON, QuestAlvo, QuestGuide "Tags:X", prompt 'Enoki Mushroom' / 'Gather' em
-- Workspace.OpenWorld. Inventados para exercitar o hub: a roda da coleta, a jazida, o item que cai, as distancias e os tempos.
local passed, failed = 0, 0
local function check(name, ok, detail)
    if ok then passed += 1 else
        failed += 1
        print(("FALHOU: %s%s"):format(name, detail ~= nil and "  -> " .. tostring(detail) or ""))
    end
end
print = realPrint
for m in pairs(W.mobs) do W.mobs[m] = nil; m:Destroy() end
LocalPlayer:SetAttribute("PlayerLevel", 907)

local qd = ui("Frame", hud); qd.Name = "QuestDisplay"
local ongoing = ui("Frame", ui("Frame", qd)); ongoing.Name = "Ongoing"
local line = place(ui("TextLabel", ongoing, ""), 20, 220, 200, 12); line.Name = "Label"
ui("TextLabel", ui("Frame", hud), "Nível 907 · 3.7M / 4.1M")
local function folder(name) local f = Instance.new("Folder"); f.Name, f.Parent = name, workspace; return f end
local stories, openWorld, lab = folder("StoryObjects"), folder("OpenWorld"), nil

local G = {}
local mine = { killed = {} }
-- etapa nova: texto, ponto (nil: o jogo nao da nenhum) e guia
local function goal(text, pos, guide)
    line.Text = text
    LocalPlayer:SetAttribute("QuestAlvoNome", text)
    LocalPlayer:SetAttribute("QuestAlvo", pos)
    LocalPlayer:SetAttribute("QuestGuide", guide)
end
local function win() G.won = true; goal("", nil, nil) end
local function mob(kind, pos, level, o)
    o = o or {}
    local m = W.spawnMob(kind, pos, o.hp or 30)
    m:SetAttribute("MobLevel", level)
    m:SetAttribute("Boss", o.boss == true)
    W.mobs[m].level, W.mobs[m].o = level, o
    return m
end
W.damage = function(m)
    local d = W.mobs[m]
    if d.o.immune then d.o.tries = (d.o.tries or 0) + 1; return end
    W.hits += 1
    d.hum.Health = math.max(0, d.hum.Health - 10)
    if d.hum.Health > 0 then return end
    W.mobs[m] = nil
    mine.killed[d.kind] = (mine.killed[d.kind] or 0) + 1
    if G.onKill then G.onKill(d.kind, m.PrimaryPart.Position) end
    local era = G
    task.delay(4, function() m:Destroy(); if d.o.back ~= false and era == G then mob(d.kind, d.home, d.level, d.o) end end)
end
local person = { UserInputType = Enum.UserInputType.MouseMovement } -- o jogador mexendo no mouse; G.away: saiu do computador
service("RunService").Heartbeat:Connect(function(dt)
    if not G.away then UIS.InputChanged:Fire(person) end
    if G.tick then G.tick(dt) end
    if G.dps then
        local me, h = root(), human()
        for m, d in pairs(W.mobs) do
            if me and h.Health > 0 and d.o.dps and (m.PrimaryPart.Position - me.Position).Magnitude < 8 then h.Health = math.max(0, h.Health - d.o.dps * dt) end
        end
    end
end)
local used = {}
SIM.onPrompt = function(p)
    if (p.Parent.Position - root().Position).Magnitude > 10 then G.far = true; return end
    table.insert(used, p.ObjectText)
    if W.npcs[p] then W.offer = W.npcs[p]; dialog.Visible, nextBtn.Visible, acceptBtn.Visible = true, true, false; return end
    if G.onPrompt then G.onPrompt(p) end
end
local keyLog = {}
SIM.onKey = function(down, name)
    if down then keyLog[name] = (keyLog[name] or 0) + 1 end
    if G.key then G.key(name, down) end
    if down and (name == "One" or name == "Two") then W.wield(W.slot ~= name and name or nil) end
end
local function object(name, action, pos, parent, holder)
    local p = Instance.new("ProximityPrompt")
    p.Name, p.ObjectText, p.ActionText = holder or "StoryPrompt", name, action
    p.Parent = newPart(string.gsub(name, " ", ""), pos, lab)
    p.Parent.Parent = parent or stories
    return p
end

SCRIPT()
runSim(0.5)
local H = genv.__GrimoiresHub
local T, C, S = H._test, H.Config, H.State
C.Move.UseBroom = false -- este mundo nao tem vassoura: sem isso cada viagem gastaria um R perdido
local L, Park = T.Logic, T.Park
C.Farm.Mode = "Current"

local function clear()
    T.Farm.set(false)
    for m in pairs(W.mobs) do W.mobs[m] = nil; m:Destroy() end
    for _, f in ipairs({ stories, openWorld }) do for _, c in ipairs(f:GetChildren()) do c:Destroy() end end
    if G.panel then G.panel:Destroy() end
    G, used, keyLog, mine.killed = {}, {}, {}, {}
    W.mouseClicks, W.mouseMoves, SIM.tags, W.accepts = 0, 0, {}, 0
    T.Track.prompts, T.Track.fails, T.Track.misses, T.Track.used, T.Act.log = {}, {}, {}, {}, {}
    S.quest, W.quest = nil, nil
    dialog.Visible = false
    show()
    LocalPlayer:SetAttribute("ActiveQuests", nil)
    C.Farm.Stuck = "Mobs"
    goal("", nil, nil)
    runSim(5)
    if not root() then runSim(4) end
    human().Health = 100
    root().CFrame, W.moveTarget = CFrame.new(Vector3.new(0, 3, 0)), nil
end
local function until_(limit, fn)
    local t = SIM.time
    while SIM.time - t < limit do
        runSim(0.25)
        if fn() then return true, SIM.time - t end
    end
    return false, limit
end
local function kills(kind) return mine.killed[kind] or 0 end
local function say() return ("%s | %s | %s | usados %s | %s"):format(S.status, tostring(S.hint), tostring(S.filling), table.concat(used, ","), table.concat(T.Act.log, " ; ")) end
local function quiet(name) check(name .. ": sem mexer no mouse", W.mouseClicks == 0 and W.mouseMoves == 0, W.mouseClicks .. " " .. W.mouseMoves) end

---------------- leitura das etapas ----------------
for text, want in pairs({ ["Follow the guard"] = "follow", ["Siga o mensageiro"] = "follow", ["Survive for 60 seconds"] = "wait", ["Aguarde o sinal"] = "wait",
    ["Mine Iron Ore 0/4"] = "mine", ["Minere ferro"] = "mine", ["Collect 4 iron ore"] = "mine", ["Colete minério de ferro"] = "mine", ["Buy a pickaxe"] = "buy",
    ["Light the holy braziers"] = "-", ["Collect the herbs"] = "-", ["Fale com o Guia"] = "-" }) do
    check("jeito da etapa: " .. text, (L.stepWay(text) or "-") == want, L.stepWay(text))
end
for text, want in pairs({ ["Press M to open the menu"] = "M:tap", ["Use a skill"] = "skill:tap", ["Use uma habilidade"] = "skill:tap", ["Equip your grimoire"] = "arma:tap",
    ["Hold F to block"] = "F:hold", ["Dash through the gate"] = "Q:tap", ["Decipher the runes"] = "-", ["Collect the herbs"] = "-" }) do
    local k, how = L.stepKey(text)
    check("tecla da etapa: " .. text, (k and k .. ":" .. how or "-") == want, k and k .. ":" .. how)
end
for text, want in pairs({ ["Reach level 950"] = 950, ["Alcance o nível 950"] = 950, ["Reach the old bridge"] = 0, ["Defeat level 50 bandits"] = 0 }) do
    check("nivel pedido: " .. text, (L.needLevel(text) or 0) == want, L.needLevel(text))
end
for _, x in ipairs({ { "Collect mushrooms", "Enoki Mushroom", 1, 2 }, { "Colete cogumelos", "Enoki Mushroom", 1, 2 }, { "Collect Wild Wheat 0/3", "Wild Wheat", 2, 2 },
    { "Recover the stolen supplies", "Stolen Supply Crate", 2, 3 }, { "Collect wood", "Tree Stump", 2, 2 }, { "Collect berries", "Red Berry", 1, 2 }, { "Collect the herbs", "Iron Ore", 0, 2 } }) do
    local hit, all = L.share(x[1], x[2])
    check(("palavras de '%s' em '%s'"):format(x[2], x[1]), hit == x[3] and all == x[4], hit .. "/" .. all)
end
check("verbo mais longo manda", L.objective("Take down the Orcs") == "kill" and L.objective("Take the letter") == "other" and L.objective("Report back to Mira") == "talk")

---------------- etapa que o hub nao sabe fazer ----------------
clear()
W.addNpc("Frontier Guard", Vector3.new(30, 3, -40), "Dark Wizard", "Dark Wizards", 5, "Dark Wizard Quest Giver", "Quest 850~950\nDark Wizard x5")
T.World.readRoute()
for i = 1, 3 do mob("Dark Wizard", Vector3.new(300 + i * 12, 3, 100), 900 + i) end
mob("Boar", Vector3.new(20, 3, 20), 70)
mob("Sky Titan", Vector3.new(-40, 3, 0), 2000)
mob("Orc King", Vector3.new(-20, 3, 60), 910, { boss = true })
goal("Decipher the ancient runes", Vector3.new(60, 3, 0))
T.Farm.set(true)
until_(400, function() return S.filling ~= nil end)
runSim(1)
local weak, king = kills("Boar"), kills("Orc King") -- os que estavam em cima do hub enquanto ele tentava a etapa
local ok, took = until_(60, function() return kills("Dark Wizard") >= 1 end)
took += 0
check("etapa travada: vai matar mob do nivel", ok, took .. " | " .. say())
check("etapa travada: tenta de verdade antes de largar", SIM.time > 110 and SIM.time < 400, SIM.time)
check("etapa travada: a tela explica", S.filling ~= nil and string.find(S.filling, "Decipher the ancient runes", 1, true) ~= nil and string.find(S.filling, "volto nela", 1, true) ~= nil, S.filling)
until_(120, function() return kills("Dark Wizard") >= 5 end)
check("continua no mesmo mob, sem boss, sem mob fraco e sem mob forte demais", kills("Dark Wizard") >= 5 and kills("Boar") + kills("Sky Titan") + kills("Orc King") == weak + king,
    kills("Dark Wizard") .. " " .. kills("Boar") .. " " .. kills("Sky Titan") .. " " .. kills("Orc King") .. " antes " .. weak .. " " .. king)
check("nao aceita outra missao com uma travada na tela", W.accepts == 0 and #used == 0, W.accepts .. " " .. table.concat(used, ","))
ok, took = until_(330, function() return S.filling == nil and string.find(S.status, "Dark Wizard", 1, true) == nil end)
check("volta na etapa depois de uns 5 minutos", ok and took > 60, took .. " | " .. say())
local before = kills("Dark Wizard")
ok = until_(200, function() return kills("Dark Wizard") > before end)
local p = Park.list[L.key("Decipher the ancient runes")]
check("travou de novo: farma e espera mais tempo", ok and p ~= nil and p.times == 2 and p.till - os.clock() > 400, (p and p.times or 0) .. " | " .. say())
check("o relatorio guarda a etapa e o que havia no lugar", string.find(H.Report(), "Decipher the ancient runes | ", 1, true) ~= nil)
goal("Use the old lever", Vector3.new(60, 3, 0))
object("Old Lever", "Use", Vector3.new(60, 3, 0))
G.onPrompt = function(pr) if pr.ObjectText == "Old Lever" then win() end end
ok, took = until_(40, function() return G.won end)
check("a etapa mudou: larga o mob e faz a nova na hora", ok, took .. " | " .. say())
quiet("etapa travada")

-- botao de tentar de novo e a opcao de insistir
clear()
mob("Dark Wizard", Vector3.new(100, 3, 100), 900)
goal("Decipher the ancient runes", Vector3.new(60, 3, 0))
T.Farm.set(true)
until_(300, function() return S.filling ~= nil end)
T.UI.controls["Tentar a etapa de novo agora"].MouseButton1Click:Fire()
runSim(3)
before = kills("Dark Wizard")
check("tentar de novo agora: volta para a etapa", S.filling == nil and Park.list[L.key("Decipher the ancient runes")] == nil, say())
C.Farm.Stuck = "Stay"
until_(400, function() return S.filling ~= nil end)
check("insistir nela: nunca larga a etapa", S.filling == nil and kills("Dark Wizard") == before, say())

-- cacar o boss enquanto espera
clear()
C.Farm.Stuck, C.Farm.Boss = "Boss", "Orc King"
mob("Orc King", Vector3.new(-80, 3, 60), 910, { boss = true, back = false, hp = 60 })
mob("Dark Wizard", Vector3.new(100, 3, 100), 900)
goal("Decipher the ancient runes", Vector3.new(60, 3, 0))
T.Farm.set(true)
ok = until_(260, function() return kills("Orc King") == 1 and kills("Dark Wizard") >= 2 end)
check("travou com a opcao boss: mata o boss e, sem ele, os mobs", ok, kills("Orc King") .. " " .. kills("Dark Wizard") .. " | " .. say())
C.Farm.Boss = ""

-- mob que mata duas vezes e mob que nao toma dano
clear()
mob("Dark Wizard", Vector3.new(60, 3, 30), 930, { dps = 200 })
mob("Stone Golem", Vector3.new(0, 3, 60), 920, { immune = true })
mob("Noble Knight", Vector3.new(-60, 3, 30), 880)
G.dps = true
T.Combat.guardAt = 1e9 -- sem procurar a posicao onde apanha menos, para ele morrer aqui
W.hits, T.Combat.hits = 1, math.max(T.Combat.hits, 1)
goal("Reach level 950", nil)
T.Farm.set(true)
ok, took = until_(200, function() return kills("Noble Knight") >= 2 end)
check("etapa de nivel: farma na hora e diz por que", ok and S.filling ~= nil and string.find(S.filling, "nível 950", 1, true) ~= nil, took .. " | " .. say())
check("troca o mob que matou duas vezes e o que nao toma dano", kills("Noble Knight") >= 2 and (Park.bad["Dark Wizard"] or 0) > os.clock() and (Park.bad["Stone Golem"] or 0) > os.clock(),
    tostring(Park.bad["Dark Wizard"]) .. " " .. tostring(Park.bad["Stone Golem"]))
LocalPlayer:SetAttribute("PlayerLevel", 950)
line.Text = "Reach level 950"
object("Old Lever", "Use", Vector3.new(60, 3, 0))
goal("Use the old lever", Vector3.new(60, 3, 0))
G.onPrompt = function(pr) if pr.ObjectText == "Old Lever" then win() end end
check("chegou no nivel: segue a missao", until_(40, function() return G.won end), say())
LocalPlayer:SetAttribute("PlayerLevel", 907)

-- mob que o hub nao consegue alcancar
clear()
for i = 1, 4 do mob("Cave Bat", Vector3.new(300 + i, 3, 300), 940) end
mob("Noble Knight", Vector3.new(-60, 3, 30), 880)
goal("Reach level 950", nil)
do
    local go = T.Move.to
    T.Move.to = function(pos, ...) if pos.Z > 250 then T.Farm.wait(1); return false end return go(pos, ...) end
    T.Farm.set(true)
    ok, took = until_(60, function() return kills("Noble Knight") >= 2 end)
    T.Move.to = go
end
check("mob que nao da para alcancar: tenta tres vezes e troca", ok and (Park.bad["Cave Bat"] or 0) > os.clock(), took .. " | " .. say())

-- boss de muita vida e missao sem contador: enquanto anda, nao larga
clear()
mob("Dark Wizard", Vector3.new(100, 3, 100), 900)
local king2 = mob("Orc King", Vector3.new(-80, 3, 60), 910, { boss = true, back = false, hp = 1e9 })
goal("Defeat the Orc King", nil, "Mob:Orc King")
T.Farm.set(true)
runSim(60)
Park.watch.total = 1190
runSim(30)
check("boss perdendo vida: nao larga a luta", S.filling == nil and Park.watch.total < 60, tostring(S.filling) .. " " .. tostring(Park.watch and Park.watch.total))
Park.watch.total, king2.PrimaryPart.Position = 1190, Vector3.new(-80, 3, 60)
W.mobs[king2].o.immune = true -- parou de perder vida: volta a contar
ok = until_(400, function() return S.filling ~= nil end)
check("boss que parou de perder vida: larga", ok, say())

-- matar um mob que nao existe agora
clear()
mob("Dark Wizard", Vector3.new(100, 3, 100), 900)
goal("Defeat the shadows 0/2", nil, "Mob:Night Stalker") -- so o guia do jogo diz o nome do mob
T.Farm.set(true)
ok, took = until_(400, function() return kills("Dark Wizard") >= 1 end)
check("mob da etapa nao existe: farma outro", ok and took < 260, took .. " | " .. say())
mob("Night Stalker", Vector3.new(-200, 3, 0), 300)
G.onKill = function(kind) if kind == "Night Stalker" then local n = kills(kind); if n >= 2 then win() else goal(("Defeat the shadows %d/2"):format(n), nil, "Mob:Night Stalker") end end end
ok, took = until_(60, function() return G.won end)
check("o mob nasceu: volta na hora para a etapa", ok, took .. " | " .. say())

-- sem missao na tela
clear()
mob("Dark Wizard", Vector3.new(100, 3, 100), 900)
T.Farm.set(true)
ok, took = until_(120, function() return kills("Dark Wizard") >= 2 end)
check("nenhuma missao na tela: farma em vez de ficar parado", ok and W.accepts == 0, took .. " " .. W.accepts .. " | " .. say())
T.Farm.set(false)
LocalPlayer:SetAttribute("ActiveQuests", "[]")
T.Farm.set(true)
ok, took = until_(120, function() return W.accepts >= 1 end)
check("o jogo diz que nao ha missao ativa: pega a do nivel", ok, took .. " | " .. say())
clear()
object("Old Lever", "Use", Vector3.new(60, 3, 0))
LocalPlayer:SetAttribute("ActiveQuests", '[{"Steps":[0],"Goal":1,"Step":"Use the old lever","Id":"STORY_9_1","Progress":0}]')
G.onPrompt = function(pr) if pr.ObjectText == "Old Lever" then G.won = true; LocalPlayer:SetAttribute("ActiveQuests", nil) end end
T.Farm.set(true)
ok, took = until_(80, function() return G.won end)
check("painel escondido: le a etapa que o jogo guarda", ok, took .. " | " .. say())
clear()
mob("Dark Wizard", Vector3.new(100, 3, 100), 900)
goal("Buy 3 Funzy Juice", Vector3.new(60, 3, 0))
object("Funzy Juice", "Buy", Vector3.new(60, 3, 0))
T.Farm.set(true)
ok, took = until_(60, function() return kills("Dark Wizard") >= 1 end)
check("etapa de comprar: avisa, nao compra e farma", ok and #used == 0 and string.find(S.filling or "", "compra", 1, true) ~= nil, took .. " | " .. say())

---------------- coletar ----------------
-- roda: um ponto gira e o E vale no trecho verde; how: "anda" (o ponto muda de lugar) ou "gira" (preso numa peca que gira)
local function wheel(how, key, done)
    if G.panel then G.panel:Destroy() end
    G.panel = place(ui("Frame", hud, ""), 500, 300, 200, 200)
    G.panel.Name, G.panel.BackgroundTransparency = "GatherRing", 1
    local function box(cls, x, y, w, h, rgb, parent)
        local g = place(ui(cls, parent or G.panel), 500 + x, 300 + y, w, h)
        if rgb then g.BackgroundColor3 = Color3.fromRGB(rgb[1], rgb[2], rgb[3]) else g.BackgroundTransparency = 1 end
        return g
    end
    box("Frame", 20, 20, 160, 160, { 40, 40, 50 }).Name = "Circle"
    local at = math.random(60, 300)
    local a = math.rad(at)
    box("Frame", 100 + 75 * math.sin(a) - 14, 100 - 75 * math.cos(a) - 14, 28, 28, { 70, 220, 90 }).Name = "Segment"
    local arm = how == "gira" and box("Frame", 20, 20, 160, 160)
    local dot = box("Frame", 95, 20, 10, 10, { 250, 250, 250 }, arm or nil)
    dot.Name = "Dot"
    local turn = 0
    G.wheelTick = function(dt)
        turn = (turn + 150 * dt) % 360
        if arm then arm.Rotation = turn else place(dot, 500 + 100 + 75 * math.sin(math.rad(turn)) - 5, 300 + 100 - 75 * math.cos(math.rad(turn)) - 5, 10, 10) end
    end
    G.key = function(name, down)
        if not down or not G.wheelTick or name == "One" or name == "Two" then return end
        local off = math.abs((turn - at + 180) % 360 - 180)
        if name == key and off < 12 then
            G.wheelTick, G.key = nil, nil
            G.panel.Visible = false
            done()
        elseif name == key then
            G.bad = (G.bad or 0) + 1
        end
    end
end
for _, how in ipairs({ "anda", "gira" }) do
    clear()
    local names = how == "anda" and { "Enoki Mushroom", "Colete cogumelos %d/3" } or { "Wild Wheat", "Collect Wild Wheat %d/3" }
    for i = 1, 4 do object(names[1], "Gather", Vector3.new(400 + i * 40, 3, i * 25), openWorld, "Harvest") end
    object("Iron Ore", "Mine", Vector3.new(30, 3, 0), openWorld, "Harvest")
    object(names[1], "Buy", Vector3.new(20, 3, 0), openWorld)
    local got = 0
    G.tick = function(dt) if G.wheelTick then G.wheelTick(dt) end end
    G.onPrompt = function(pr)
        if pr.ActionText ~= "Gather" then G.stray = pr.ObjectText .. "/" .. pr.ActionText; return end
        if G.wheelTick then return end
        pr.Enabled = false
        task.delay(0.4, function()
            wheel(how, "E", function() got += 1; if got >= 3 then win() else goal(string.format(names[2], got), nil) end end)
        end)
    end
    goal(string.format(names[2], 0), nil)
    T.Farm.set(true)
    ok, took = until_(140, function() return G.won end)
    check("coletar com a roda (" .. how .. "): junta os tres e nao toca no resto", ok and not G.stray and not G.far, ("%s de 3, %.0f s, erros %d, %s | %s"):format(got, took, G.bad or 0, tostring(G.stray), say()))
    check("coletar com a roda (" .. how .. "): poucos apertos errados", (G.bad or 0) <= 3, G.bad)
    quiet("coletar com a roda (" .. how .. ")")
end

-- objeto marcado por tag, com nome que o texto nao cita e sem ponto
clear()
local tagged = {}
for i = 1, 3 do
    local pr = object("Brazier " .. i, "Light", Vector3.new(i * 90, 3, -60))
    tagged[i] = pr.Parent
end
object("Campfire", "Light", Vector3.new(10, 3, 0))
SIM.tags.SO_C9_Fires = tagged
local lit = 0
local function step9() goal(("Bring back the flames %d/3"):format(lit), nil, "Tags:SO_C9_Fires") end
G.onPrompt = function(pr)
    if pr.ObjectText == "Campfire" then G.stray = true; return end
    pr.Enabled = false
    lit += 1
    if lit >= 3 then win() else step9() end
end
step9()
T.Farm.set(true)
ok, took = until_(90, function() return G.won end)
check("etapa marcada por tag: acha os objetos certos", ok and not G.stray, lit .. " | " .. say())

-- juntar algo que cai de um mob
clear()
for i = 1, 3 do mob("Boar", Vector3.new(150 + i * 15, 3, 40), 70) end
mob("Dark Wizard", Vector3.new(30, 3, 0), 900)
local meat = 0
G.onKill = function(kind, pos)
    if kind ~= "Boar" then return end
    task.delay(0.4, function() object("Raw Meat", "Pick Up", pos + Vector3.new(4, 0, 2), openWorld) end)
end
G.onPrompt = function(pr)
    if pr.ObjectText ~= "Raw Meat" then return end
    pr.Enabled = false
    meat += 1
    if meat >= 2 then win() else goal(("Collect Boar meat %d/2"):format(meat), nil) end
end
goal("Collect Boar meat 0/2", nil)
T.Farm.set(true)
ok, took = until_(90, function() return G.won end)
check("item que cai do mob: caca o mob citado e pega o que caiu", ok and kills("Dark Wizard") == 0, meat .. " " .. kills("Boar") .. " " .. kills("Dark Wizard") .. " | " .. say())

-- entregar para um NPC
clear()
W.addNpc("Old Tom", Vector3.new(220, 3, 0), "x", "x", 1)
for pr, n in pairs(W.npcs) do if pr.ObjectText == "Old Tom" then pr.ObjectText, pr.ActionText = "", "Talk"; W.npcs[pr] = nil; G.tom = pr end end
G.onPrompt = function(pr) if pr == G.tom then win() end end
goal("Deliver the letter to Old Tom", nil)
T.Farm.set(true)
ok, took = until_(40, function() return G.won end)
check("entregar: vai ate o NPC citado", ok, took .. " | " .. say())

---------------- minerar ----------------
clear()
goal("Mine Iron Ore 0/2", nil)
mob("Dark Wizard", Vector3.new(30, 3, 0), 900)
T.Farm.set(true)
ok = until_(40, function() return S.filling ~= nil end)
check("minerar sem picareta: diz o que falta e farma", ok and string.find(S.filling, "picareta", 1, true) ~= nil, say())
clear()
local pick = Instance.new("Tool")
pick.Name, pick.Parent = "Wood Pickaxe", backpack
local ores, swings, dug = {}, 0, 0
for i, name in ipairs({ "Coal Deposit", "Iron Deposit", "Iron Deposit" }) do ores[i] = newPart(name, Vector3.new(60 * i, 3, 60), openWorld) end
pick.Activate = function()
    if pick.Parent ~= LocalPlayer.Character then G.unheld = true; return end
    for i, o in ipairs(ores) do
        if o.Parent and (o.Position - root().Position).Magnitude < 8 then
            if i == 1 then G.stray = true; return end
            swings += 1
            if swings % 6 == 0 then o:Destroy(); dug += 1; if dug >= 2 then win() else goal(("Mine Iron Ore %d/2"):format(dug), nil) end end
        end
    end
end
goal("Mine Iron Ore 0/2", nil)
T.Farm.set(true)
ok, took = until_(60, function() return G.won end)
check("minerar: equipa a picareta e bate so na jazida certa", ok and not G.stray and not G.unheld, dug .. " " .. swings .. " " .. tostring(G.stray) .. " | " .. say())
quiet("minerar")
pick:Destroy()

---------------- seguir, esperar, passar por pontos, apertar ----------------
clear()
local guard = newBody("Sir Alden", Vector3.new(40, 3, 0), stories, 100)
local walked, farthest = 0, 0
G.tick = function(dt)
    local me = root()
    if not me or G.won then return end
    local d = (guard.PrimaryPart.Position - me.Position).Magnitude
    if d < 16 then
        walked += 12 * dt
        guard.PrimaryPart.Position = Vector3.new(40 + walked, 3, 0)
        LocalPlayer:SetAttribute("QuestAlvo", guard.PrimaryPart.Position)
    end
    if walked > 20 then farthest = math.max(farthest, d) end
    if walked > 240 then win() end
end
goal("Follow Sir Alden", Vector3.new(40, 3, 0))
T.Farm.set(true)
ok, took = until_(60, function() return G.won end)
check("seguir alguem ate o fim", ok and farthest < 25, ("%.0f andados, %.0f longe, %s"):format(walked, farthest, say()))

clear()
local camp, inside, waves = Vector3.new(80, 3, 0), 0, 0
G.tick = function(dt)
    local me = root()
    if not me or G.won then return end
    local d = (me.Position - camp).Magnitude
    if d < 40 then inside += dt end
    G.lost = G.lost or string.find(S.hint or "", "Não reconheci", 1, true) ~= nil
    if inside > 200 then win() end
end
goal("Survive the ambush", camp)
mob("Dark Wizard", Vector3.new(200, 3, 200), 900)
for i = 1, 2 do mob("Raider", camp + Vector3.new(i * 5, 0, 4), 900, { back = false }) end
LocalPlayer:SetAttribute("InCombat", true)
T.Farm.set(true)
ok, took = until_(230, function() return G.won end)
check("sobreviver: fica no lugar e revida quem ataca", ok and not G.lost and kills("Raider") >= 2 and kills("Dark Wizard") == 0, ("%.0f s dentro, %d %d | %s"):format(inside, kills("Raider"), kills("Dark Wizard"), say()))
LocalPlayer:SetAttribute("InCombat", nil)

clear()
local rings, passedRings = {}, 0
for i = 1, 5 do rings[i] = Vector3.new(60 * i, 3 + 10 * (i % 2), 30 * (i % 3)) end
G.tick = function()
    local me, r = root(), rings[passedRings + 1]
    if me and r and (me.Position - r).Magnitude < 3 then
        passedRings += 1
        if passedRings == 5 then win() else LocalPlayer:SetAttribute("QuestAlvo", rings[passedRings + 1]) end
    end
end
goal("Pass through the rings", rings[1])
T.Farm.set(true)
ok, took = until_(40, function() return G.won end)
check("argolas: passa por cada ponto que o jogo mostrar, sem esperar em cada um", ok and took < 12, passedRings .. " " .. took .. " | " .. say())

for text, want in pairs({ ["Press M to open the menu"] = "M", ["Use a skill"] = "X" }) do
    clear()
    G.key = function(name, down) if down and name == want then win() end end
    goal(text, nil)
    T.Farm.set(true)
    check("etapa de apertar: " .. text, until_(60, function() return G.won end), say())
end

---------------- minijogos novos ----------------
local function trigger(open)
    local pr = object("Heavy Stone", "Lift", Vector3.new(40, 3, 0))
    G.onPrompt = function(x) if x == pr and not G.panel and not G.won then pr.Enabled = false; task.delay(0.4, open) end end
end
-- manter no meio com uma tecla: segurar sobe, soltar cai
for _, flip in ipairs({ false, true }) do
    clear()
    trigger(function()
        G.panel = place(ui("Frame", hud, ""), 500, 200, 120, 340)
        place(ui("TextLabel", G.panel, "Keep it steady (SPACE)"), 500, 180, 160, 14)
        local bar = place(ui("Frame", G.panel), 540, 220, 40, 300)
        bar.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
        local zone = place(ui("Frame", bar), 540, 330, 40, 80)
        zone.BackgroundColor3 = Color3.fromRGB(70, 220, 90)
        local mark = place(ui("Frame", bar), 540, flip and 230 or 500, 40, 8)
        mark.BackgroundColor3 = Color3.fromRGB(250, 250, 250)
        local y, v, held, calm = flip and 230 or 500, 0, false, 0
        G.key = function(name, down) if name == "Space" then held = down end end
        G.tick = function(dt)
            if G.won then return end
            local push = held and -260 or 200
            v = math.clamp(v + (flip and -push or push) * dt, -160, 160)
            y += v * dt
            if y < 220 or y > 512 then y, v = math.clamp(y, 220, 512), 0 end
            place(mark, 540, y, 40, 8)
            calm = y > 330 and y < 410 and calm + dt or math.max(0, calm - dt)
            if calm > 4 then G.panel.Visible = false; win() end
        end
    end)
    goal("Lift the heavy stone", Vector3.new(40, 3, 0))
    T.Farm.set(true)
    ok, took = until_(70, function() return G.won end)
    check("manter no meio com uma tecla" .. (flip and ", ao contrario" or ""), ok, took .. " | " .. say())
    quiet("manter no meio" .. (flip and ", ao contrario" or ""))
end

-- cortar: so aceita o clique do mouse em cima da marca. Com o jogador no computador o hub nao toca no mouse
clear()
trigger(function()
    G.panel = place(ui("Frame", hud, ""), 500, 200, 300, 120)
    place(ui("TextLabel", G.panel, "Click the glowing line"), 500, 180, 160, 14)
    place(ui("Frame", G.panel), 520, 240, 260, 30).BackgroundColor3 = Color3.fromRGB(110, 70, 40)
    local axe, n = place(ui("TextButton", G.panel, ""), 600, 240, 12, 30), 0
    axe.Name, axe.BackgroundColor3 = "Mark", Color3.fromRGB(90, 240, 110)
    W.onClick = { [axe] = function()
        n += 1
        place(axe, 540 + n * 60, 240, 12, 30)
        if n >= 3 then G.panel.Visible = false; win() end
    end }
end)
W.uiClicks = 0
goal("Chop the fallen log", Vector3.new(40, 3, 0))
T.Farm.set(true)
ok = until_(60, function() return G.won end)
check("minijogo de clique, jogador mexendo: nao toca no mouse", not ok and W.uiClicks == 0 and W.mouseClicks == 0 and W.mouseMoves == 0, W.uiClicks .. " " .. W.mouseClicks .. " " .. W.mouseMoves)
G.away = true
ok, took = until_(140, function() return G.won end)
check("minijogo de clique, jogador saiu: usa o mouse e passa", ok and took > 85, took .. " | " .. say())
W.onClick = nil

T.Farm.set(false)
check("nenhum erro interno no relatorio", #S.faults == 0, S.faults[1] and S.faults[1].where .. " " .. S.faults[1].err)
S.unload()
runSim(1)
check("nenhum erro de script", #SIM.errors == 0 and #SIM.warns == 0, (SIM.errors[1] or SIM.warns[1]))

print(("%d de %d testes passaram"):format(passed, passed + failed))
if failed > 0 then error("testes falharam") end

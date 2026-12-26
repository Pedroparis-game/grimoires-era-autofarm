---------------- testes da conversa com menu por cima e mobs batendo ----------------
-- MEDIDO no relatorio da v32: terminada a missao, o jogo marca "Chainbound Inquisitor Quest Giver" com CurrentQuest e ActiveQuests vazios; o painel diz
-- "Talk to the Royal Sentry"; as abas AUDIO e GRAPHICS do menu de configuracoes estavam na tela na conversa; 3 Chainbound Inquisitor batiam em
-- volta do NPC. As opcoes da conversa tem numero. Inventados: a arvore da tela, o botao de fechar ao lado das abas, vida, dano e distancias.
local passed, failed = 0, 0
local function check(name, ok, detail)
    if ok then passed += 1 else
        failed += 1
        print(("FALHOU: %s%s"):format(name, detail ~= nil and "  -> " .. tostring(detail) or ""))
    end
end
print = realPrint
for m in pairs(W.mobs) do W.mobs[m] = nil; m:Destroy() end
LocalPlayer:SetAttribute("PlayerLevel", 2141)
tracker.Visible = false

-- tela do jogo: uma caixa do tamanho da tela com a conversa e as janelas dentro
local full = place(ui("Frame", hud), 0, 0, 1280, 720)
local goal = ui("Frame", full)
place(ui("TextLabel", goal, "NEW MISSION"), 20, 200, 120, 12)
local line = place(ui("TextLabel", goal, "Talk to the Royal Sentry"), 20, 220, 150, 12)
local windows = place(ui("Frame", full), 0, 0, 1280, 720)
windows.Name = "Janelas"
local M = { touched = {} }
M.frame = place(ui("Frame", windows, "", false), 340, 160, 600, 400)
M.tabs = place(ui("Frame", M.frame), 340, 160, 600, 40)
M.page = place(ui("Frame", M.frame), 340, 210, 600, 340)
M.text = place(ui("TextLabel", M.page, "Adjust the master volume of the game"), 360, 220, 400, 20)
for i, name in ipairs({ "AUDIO", "GRAPHICS", "CONTROLS", "CLOSE" }) do
    place(ui("TextButton", M.tabs, name), 220 + i * 130, 165, 120, 30).Activated:Connect(function()
        table.insert(M.touched, name)
        M.text.Text = "Page of " .. name .. " with some long description " .. #M.touched
    end)
end
for i, name in ipairs({ "LOW QUALITY", "1 SHADOWS" }) do
    place(ui("TextButton", M.page, name), 360, 230 + i * 40, 200, 30).Activated:Connect(function() table.insert(M.touched, name) end)
end
local talk = place(ui("Frame", full, "", false), 320, 420, 640, 160)
local said = place(ui("TextLabel", talk), 330, 430, 500, 40)
local yes, no = place(ui("TextButton", talk), 800, 520, 140, 30), place(ui("TextButton", talk, "2 DECLINE"), 640, 520, 140, 30)

local spot = Vector3.new(500, 3, 0)
local sentry = W.addNpc("Royal Sentry [Lv. 2140]", spot, "Chainbound Inquisitor", "Chainbound Inquisitors", 5, "Chainbound Inquisitor Quest Giver")
local D = { opens = 0, pages = 3, killed = 0, takenAt = nil }
local function setMission(q)
    D.q = q
    LocalPlayer:SetAttribute("ActiveQuests", q and ('[{"Id":"%s","Npc":"Chainbound Inquisitor Quest Giver","Progress":%d,"Goal":5}]'):format(q.id, q.cur) or "[]")
    LocalPlayer:SetAttribute("QuestAlvoNome", q and "Chainbound Inquisitor" or "Chainbound Inquisitor Quest Giver") -- MEDIDO: o nome da rastreada
    LocalPlayer:SetAttribute("CurrentQuest", q and q.id or "")
    line.Text = q and ("Defeat Chainbound Inquisitors (%d/5)"):format(q.cur) or "Talk to the Royal Sentry"
end
local function turn(n)
    D.page = n
    talk.Visible, no.Visible = n ~= nil, n == D.pages
    if n then said.Text, yes.Text = ("Fala numero %d do sentinela, longa o bastante."):format(n), n == D.pages and "1 ACCEPT" or "1 NEXT" end
end
yes.Activated:Connect(function()
    if D.page and D.page < D.pages then turn(D.page + 1) return end
    turn(nil)
    D.takenAt, D.life = SIM.time, human() and human().Health
    setMission({ id = "Chainbound Inquisitor", cur = 0 })
end)
SIM.onPrompt = function(p)
    if human().Health <= 0 then return end -- morto nao conversa
    if W.npcs[p] == nil or (spot - root().Position).Magnitude > 10 then return end
    D.opens += 1
    if D.blocked and M.frame.Visible then return end -- o jogo nao abre a conversa com o menu por cima
    if D.menuOpens then M.frame.Visible, D.menuOpens = true, false return end
    if not talk.Visible then turn(1) end
end
W.damage = function(m)
    local d = W.mobs[m]
    W.hits += 1
    d.hum.Health = math.max(0, d.hum.Health - 10)
    if d.hum.Health > 0 then return end
    W.mobs[m] = nil
    D.killed += 1
    if D.q then setMission({ id = D.q.id, cur = math.min(5, D.q.cur + 1) }) end
    task.delay(2, function() m:Destroy() end)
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
C.Safety.AntiAfk, C.Prize.Auto, C.Codes.Auto, C.Farm.BossChests = false, false, false, false
C.Farm.Mode, C.Move.FlySpeed = "Current", 110
setMission(nil)
LocalPlayer:SetAttribute("QuestAlvo", spot)
local function scene(mobs, dps, hp)
    T.Farm.set(false)
    if T.Move.goal then T.Move.stop() end
    runSim(3)
    for m in pairs(W.mobs) do W.mobs[m] = nil; m:Destroy() end
    turn(nil)
    setMission(nil)
    S.quest, S.skipMob, T.Store.place().main, T.Quest.sub = nil, {}, nil, nil
    T.Park.clear()
    table.clear(T.Quest.markBad)
    table.clear(T.Quest.misses)
    table.clear(M.touched)
    D.opens, D.killed, D.takenAt, D.blocked, D.menuOpens, D.pages, W.deaths, M.frame.Visible = 0, 0, nil, false, false, 3, 0, false
    for i = 1, mobs do W.spawnMob("Chainbound Inquisitor", spot + Vector3.new(i * 3 - 6, 0, 4), hp or 60) end
    W.mobDps = dps
    human().Health = 100
    root().CFrame, W.moveTarget = CFrame.new(spot - Vector3.new(120, 0, 0)), nil
end
local function detail() return ("%d aberturas | tocou no menu: %s | mortes %d | mortos %d | vida %s | %s | %s | %s"):format(D.opens, table.concat(M.touched, ","), W.deaths, D.killed,
    tostring(D.life), S.status, tostring(S.hint), table.concat(T.Quest.talks or {}, " // ")) end

-- 1) o menu de configuracoes ja estava aberto quando o hub chegou
scene(0, 0)
M.frame.Visible = true
T.Farm.set(true)
local ok, took = until_(40, function() return D.q ~= nil end)
runSim(2)
check("menu ja aberto: conversa e pega a missao", ok and took < 15, took .. " " .. detail())
check("menu ja aberto: nao toca nele", #M.touched == 0, detail())
check("relatorio: conta a conversa e o menu", string.find(H.Report(), "conversa: Royal Sentry [Lv. 2140]: done", 1, true) ~= nil and string.find(H.Report(), "ja aberto (GameUI.Frame.Janelas.Frame)", 1, true) ~= nil,
    string.match(H.Report(), "conversa:[^\n]+"))

-- 2) o menu aparece no lugar da conversa
scene(0, 0)
D.menuOpens, D.blocked = true, true
T.Farm.set(true)
until_(25, function() return string.find(S.hint or "", "menu de configurações", 1, true) ~= nil end)
check("menu abriu por cima: diz o que fazer e nao toca nele", string.find(S.hint or "", "Feche o menu", 1, true) ~= nil and #M.touched == 0, detail())
runSim(3)
M.frame.Visible = false
ok, took = until_(30, function() return D.q ~= nil end)
check("fechou o menu: pega a missao sem esperar 10 minutos", ok and took < 12, took .. " " .. detail())

-- 3) 3 mobs batendo em volta do NPC (52% da vida em 7 s)
scene(3, 7)
T.Farm.set(true)
ok, took = until_(60, function() return D.q ~= nil end)
check("mobs batendo perto do NPC: mata e pega a missao sem morrer", ok and W.deaths == 0 and D.killed == 3 and #M.touched == 0, took .. " " .. detail())

-- 4) eles chegam no meio de uma conversa longa
scene(0, 0)
D.pages = 14
T.Farm.set(true)
until_(20, function() return D.page and D.page >= 3 end)
for i = 1, 3 do W.spawnMob("Chainbound Inquisitor", spot + Vector3.new(i * 2 - 6, 0, 1), 60) end
W.mobDps = 12
ok, took = until_(60, function() return D.q ~= nil end)
check("apanhou no meio da conversa: larga, luta e volta a ela", ok and W.deaths == 0 and D.killed == 3 and string.find(table.concat(T.Quest.talks, " "), "hurt", 1, true) ~= nil, took .. " " .. detail())

-- 5) morreu conversando: volta logo que renasce
scene(0, 0)
D.pages = 14
T.Farm.set(true)
until_(20, function() return D.page and D.page >= 3 end)
human().Health = 0
turn(nil)
local at = SIM.time
ok, took = until_(60, function() return D.q ~= nil end)
check("morreu na conversa: volta logo e pega a missao", ok and W.deaths == 1 and took < 40 and string.find(table.concat(T.Quest.talks, " "), "dead", 1, true) ~= nil, took .. " " .. detail())

-- 6) morre toda vez que chega: depois de tres, descansa e nao fica indo e voltando
scene(0, 0)
local link = service("RunService").Heartbeat:Connect(function()
    if D.deadly and human() and human().Health > 0 and (root().Position - spot).Magnitude < 9 then human().Health = 0; turn(nil) end
end)
D.deadly = true
T.Farm.set(true)
until_(300, function() return W.deaths >= 3 end)
runSim(30)
check("morreu tres vezes seguidas: espera 10 minutos", W.deaths == 3 and string.find(table.concat(T.Quest.markLog, " "), "Morri antes de terminar a conversa", 1, true) ~= nil and (T.Quest.markBad[T.Quest.mark.key] or 0) > SIM.time + 300, detail())
D.deadly = false
link:Disconnect()

T.Farm.set(false)
check("nenhum erro interno no relatorio", #S.faults == 0, S.faults[1] and S.faults[1].err)
S.unload()
runSim(1)
check("nenhum erro de script", #SIM.errors == 0 and #SIM.warns == 0, (SIM.errors[1] or SIM.warns[1]))

print(("%d de %d testes passaram"):format(passed, passed + failed))
if failed > 0 then error("testes falharam") end

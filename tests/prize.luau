---------------- testes das recompensas gratis, dos codigos automaticos e dos bosses no caminho ----------------
-- Medidos no jogo: os atributos Codes, Missions, Battlepass, SeasonClaimable, AchievementsReady, DoubleExp, Points e AutoPassOn, e o formato
-- do texto deles. Inventados para exercitar o hub: as telas, os nomes dos botoes, a resposta do servidor e os campos dentro de cada missao.
local passed, failed = 0, 0
local function check(name, ok, detail)
    if ok then passed += 1 else
        failed += 1
        print(("FALHOU: %s%s"):format(name, detail ~= nil and "  -> " .. tostring(detail) or ""))
    end
end
print = realPrint

-- O mesmo formato que o jogo usa, conferido abaixo com os textos do relatorio.
local function pack(v)
    local function esc(s) return (string.gsub(s, "[\\:;|=]", "\\%0")) end
    if type(v) == "string" then return "S:" .. v end
    if type(v) == "number" then return "N:" .. v end
    if type(v) == "boolean" then return "B:" .. tostring(v) end
    local out = {}
    if v.list then
        for _, x in ipairs(v.list) do table.insert(out, esc(pack(x))) end
        return "A:" .. table.concat(out, "|")
    end
    local keys = {}
    for k in pairs(v) do table.insert(keys, k) end
    table.sort(keys)
    for _, k in ipairs(keys) do table.insert(out, esc(pack(k)) .. "=" .. esc(pack(v[k]))) end
    return "T:" .. table.concat(out, ";")
end
local function attr(name, v) LocalPlayer:SetAttribute(name, v) end
local function until_(limit, fn)
    local t = SIM.time
    while not fn() and SIM.time - t < limit do runSim(0.25) end
    return fn(), SIM.time - t
end

local G = { codes = { "RELEASE!!" }, sent = {}, valid = {}, season = 0, pressed = {} }
local function packCodes() attr("Codes", pack({ list = G.codes })) end
packCodes()
attr("DoubleExp", 0)
W.mobDps = 0

SCRIPT()
runSim(1)
local H = genv.__GrimoiresHub
local T, C, S = H._test, H.Config, H.State
local L, P, U, Boss = T.Logic, T.Prize, T.UI, T.Boss
local function press(b) b.MouseButton1Click:Fire(); runSim(0.4) end

-- 1) o texto dos atributos, copiado do relatorio da v4
local M = [[T:S\:Daily=T\:S\\\:Complete 5 Quests\=T\\\:S\\\\\\\:ClaimedR]]
check("o formato do teste e o do jogo", string.sub(pack({ Daily = { ["Complete 5 Quests"] = { ClaimedReward = false } } }), 1, #M) == M)
do
    local bp = L.unpack([[T:S\:ClaimedFree=A\:;S\:ClaimedPaid=A\:;S\:HasPass=B\:false]])
    check("le o passe", type(bp) == "table" and type(bp.ClaimedFree) == "table" and #bp.ClaimedFree == 0 and bp.HasPass == false)
    local codes = L.unpack([[A:S\:5.5MVISITS!!|S\:5MVISITS!!|S\:RELEASE!!]])
    check("le os codigos", #codes == 3 and codes[1] == "5.5MVISITS!!" and codes[3] == "RELEASE!!")
    local inv = L.unpack([[A:T\:S\\\:Amount\=N\\\:11\;S\\\:HotbarSlot\=N\\\:4]])
    check("le o inventario", #inv == 1 and inv[1].Amount == 11 and inv[1].HotbarSlot == 4)
    local odd = "a|b=c;d:e\\f"
    check("texto com os proprios separadores", L.unpack(pack({ list = { odd, { [odd] = { list = { odd } } } } }))[2][odd][1] == odd)
    check("texto cortado ou estranho nao da erro", L.unpack(M) ~= false and L.unpack("") == nil and L.unpack("oi") == nil and L.unpack("X:1") == nil and L.unpack(nil) == nil)
end
do
    local bad
    for _, t in ipairs({ "Claim", "CLAIM ALL", "Claim (3)", "Collect", "Claim Reward!", "Resgatar", "Resgatar tudo", "COLETAR", "Receber recompensa", "Claim Free Rewards" }) do
        if not L.isClaim(t) then bad = t end
    end
    check("reconhece o botao de pegar", bad == nil, bad)
    for _, t in ipairs({ "Claimed", "Unclaimed", "Claim 100 Robux", "Collect wood", "All", "Free", "", "Claim & Buy", "Reward", "Accept", "Claim gift", "3" }) do
        if L.isClaim(t) then bad = t end
    end
    check("e so ele", bad == nil, bad)
end

-- telas do jogo, todas fechadas
local menu = ui("Frame", hud, "", false)
menu.Name = "MenuFrame"
local function claim(parent, text, fn)
    local b = ui("TextButton", parent, text or "Claim")
    b.Name = "ClaimButton"
    if fn ~= false then b.MouseButton1Click:Connect(function() G.pressed[b] = (G.pressed[b] or 0) + 1; if fn then fn(b) end end) end
    return b
end
local function n(b) return G.pressed[b] or 0 end
local pass = ui("Frame", menu)
pass.Name = "SeasonPass"
local passBtn = claim(ui("Frame", pass), "CLAIM", function() if G.season > 0 then G.season -= 1; attr("SeasonClaimable", G.season) end end)
local daily = ui("ScrollingFrame", menu)
daily.Name = "Missions"
local MISSIONS = { { "NPC Hunter", "300/300" }, { "Quest Grinder", "3/5" }, { "Boss Slayer", "Completed" }, { "Login", "Claimed" }, { "Explorer", "Locked" } }
local rows, claimed = {}, {}
local function packMissions()
    local t = {}
    for _, m in ipairs(MISSIONS) do t[m[1]] = { ClaimedReward = claimed[m[1]] == true, Progress = 7 } end
    attr("Missions", pack({ Daily = t }))
end
packMissions()
for _, m in ipairs(MISSIONS) do
    local r = ui("Frame", daily)
    ui("TextLabel", r, m[1])
    local count = ui("TextLabel", ui("Frame", r), m[2])
    rows[m[1]] = claim(r, "Claim", function() task.delay(0.6, function() claimed[m[1]] = true; count.Text = "Claimed"; packMissions() end) end)
end
local traps = {}
for _, name in ipairs({ "GiftFrame", "RobuxShop", "PremiumTrack", "PaidLane", "AdRewards" }) do
    local f = ui("Frame", hud) -- abertas, na cara do jogador
    f.Name = name
    table.insert(traps, claim(f, "Claim"))
end
local function trapped() local t = 0; for _, b in ipairs(traps) do t += n(b) end return t end

-- 2) farm desligado ou opcao desligada: nao aperta nada
G.season = 2
attr("SeasonClaimable", 2)
runSim(20)
check("farm desligado: nao aperta nada", next(G.pressed) == nil)
C.Prize.Auto, C.Codes.Auto = false, false
T.Farm.set(true)
runSim(70)
check("opcao desligada: nao aperta nada", next(G.pressed) == nil)
check("a tela mostra o que esta pronto", P.line() == "Prontas para pegar: passe: 2.", P.line())
T.Farm.set(false)
press(U.controls["Pegar recompensas sozinho"])
check("botao da tela liga", C.Prize.Auto == true)

-- 3) farm ligado: pega as duas do passe e as missoes completas, com o menu fechado e sem mouse
W.mouseClicks, W.mouseMoves, W.uiClicks = 0, 0, 0
T.Farm.set(true)
local ok = until_(40, function() return G.season == 0 and claimed["NPC Hunter"] and claimed["Boss Slayer"] end)
check("pega as recompensas prontas", ok, ("%d %s %s"):format(G.season, tostring(claimed["NPC Hunter"]), tostring(claimed["Boss Slayer"])))
runSim(150)
check("cada uma uma vez so", n(passBtn) == 2 and n(rows["NPC Hunter"]) == 1 and n(rows["Boss Slayer"]) == 1, n(passBtn) .. " " .. n(rows["NPC Hunter"]) .. " " .. n(rows["Boss Slayer"]))
check("missao incompleta, ja paga ou trancada fica quieta", n(rows["Quest Grinder"]) == 0 and n(rows.Login) == 0 and n(rows.Explorer) == 0,
    n(rows["Quest Grinder"]) .. " " .. n(rows.Login) .. " " .. n(rows.Explorer))
check("loja, presente, passe pago e anuncio ficam de fora", trapped() == 0, trapped())
check("sem usar o mouse", W.mouseClicks == 0 and W.mouseMoves == 0 and W.uiClicks == 0)
check("conta o que pegou", P.got == 4 and P.line() == "Peguei 4 desde que o hub abriu.", tostring(P.got) .. " " .. tostring(P.line()))
check("o farm continua", S.farming and #W.missions > 0, #W.missions)

-- 4) recompensa nova: pega em segundos, sem esperar o minuto
G.season = 1
attr("SeasonClaimable", 1)
ok = until_(12, function() return G.season == 0 end)
check("recompensa nova entra logo", ok)

-- 5) botao aberto que nao da nada: descansa meia hora, depois uma hora
local popup = ui("Frame", hud)
popup.Name = "Playtime"
local dud = claim(popup, "Claim", function() end)
local mute = claim(popup, "Collect", false)
runSim(120)
check("botao que nao da nada: aperta uma vez e descansa", n(dud) == 1, n(dud))
runSim(1500)
check("ainda descansando", n(dud) == 1, n(dud))
runSim(400)
check("tenta de novo depois de meia hora", n(dud) == 2, n(dud))
runSim(3000)
check("e a pausa dobra", n(dud) == 2, n(dud))
check("botao sem funcao fica anotado", string.find(table.concat(P.log, "\n"), "botao sem funcao", 1, true) ~= nil, table.concat(P.log, "\n"))
popup.Visible = false

-- 6) no meio de um minijogo ou de uma cena nao mexe em nada
G.season = 1
T.Quest.sceneAt = os.clock()
check("cena aberta: espera", not P.free() and not T.Codes.ready())
T.Quest.sceneAt = nil
T.Act.busy = true
check("minijogo aberto: espera", not P.free() and not T.Codes.ready())
T.Act.busy = false
check("livre de novo", P.free())
G.season = 0

-- 7) codigos com o menu fechado
local info = ui("Frame", menu)
local box = ui("TextBox", info)
box.PlaceholderText = "ENTER A CODE"
local redeem = ui("TextButton", info, "REDEEM")
for _, c in ipairs({ "NEWEVENTSOON??", "XMASEXP", "5MVISITS!!", "SORRY4SHUTDOWN" }) do G.valid[c] = true end
redeem.Activated:Connect(function()
    local code = string.upper(box.Text)
    table.insert(G.sent, box.Text)
    if not G.valid[code] or table.find(G.codes, code) then return end
    task.delay(0.8, function()
        table.insert(G.codes, code)
        packCodes()
        if code == "XMASEXP" or code == "NEWEVENTSOON??" then attr("DoubleExp", 7200) end
    end)
end)
local function sent(code) local t = 0; for _, c in ipairs(G.sent) do if c == code then t += 1 end end return t end
runSim(70)
check("codigos: opcao desligada nao envia", #G.sent == 0, #G.sent)
C.Codes.Auto = true
ok = until_(200, function() return sent("UPDATE1") + sent("BladeM1FIX") >= 1 and not T.Codes.busy end)
check("codigos: envia sozinho com o menu fechado", ok and sent("5MVisits!!") == 1, table.concat(G.sent, ","))
check("codigos: o que a conta ja tem nao vai de novo", sent("RELEASE!!") == 0)
check("codigos: XP em dobro um por vez", sent("NewEventSoon??") == 1 and sent("XmasExp") == 0 and sent("UPDATE1") == 0, table.concat(G.sent, ","))
check("codigos: diz quantos o jogo aceitou e quais recusou", string.find(T.Codes.status, "O jogo aceitou 3 de ", 1, true) == 1 and string.find(T.Codes.status, "Recusados: ", 1, true) ~= nil
    and string.find(T.Codes.status, "PATCHFIX", 1, true) ~= nil and string.find(T.Codes.status, " 5MVisits!!", 1, true) == nil, T.Codes.status)
local total = #G.sent
runSim(300)
check("codigos: cada um uma vez so", #G.sent == total, #G.sent - total)
attr("DoubleExp", 0)
ok = until_(90, function() return sent("XmasExp") == 1 end)
runSim(10)
check("codigos: acabou o XP em dobro, usa o proximo", ok and sent("UPDATE1") == 0, table.concat(G.sent, ","))
total = #G.sent
task.spawn(T.Codes.redeem, { "PATCHFIX", "5MVisits!!" })
runSim(8)
check("codigos: o botao tenta de novo o recusado e pula o aceito", #G.sent == total + 1 and sent("PATCHFIX") == 2, #G.sent - total)
attr("Codes", nil)
total = #G.sent
C.Codes.Tried = {}
runSim(70)
check("codigos: sem a lista do jogo nao envia sozinho", #G.sent == total, #G.sent - total)
packCodes()
C.Codes.Auto = false
check("codigos: sem usar o mouse", W.mouseClicks == 0 and W.uiClicks == 0)

-- 8) pontos
attr("Points", 64)
attr("AutoPassOn", false)
check("avisa dos pontos parados", string.find(P.points() or "", "64 pontos de atributo parados", 1, true) == 1, P.points())
attr("AutoPassOn", true)
check("com a divisao automatica do jogo ligada nao avisa", P.points() == nil)

-- 9) bosses no caminho
T.Farm.set(false)
local K, chests = {}, 0
local rewards = Instance.new("Folder")
rewards.Name, rewards.Parent = "BossRewardChests", workspace
local hurt = W.damage
W.damage = function(m)
    local d = W.mobs[m]
    if not d.boss then return hurt(m) end
    d.hum.Health = math.max(0, d.hum.Health - 10)
    if d.hum.Health > 0 then return end
    W.mobs[m] = nil
    K[d.kind] = (K[d.kind] or 0) + 1
    task.delay(1, function()
        local model = Instance.new("Model")
        model.Name, model.Parent = "BossChest_" .. d.kind, rewards
        local p = Instance.new("ProximityPrompt")
        p.Name, p.ActionText, p.Parent = "BossChest", "Open", newPart("RootPart", d.home + Vector3.new(8, 0, 0), model)
        task.delay(60, function() model:Destroy() end)
    end)
    task.delay(3, function() m:Destroy() end)
    task.delay(20, function() d.again() end)
end
local prompt = SIM.onPrompt
SIM.onPrompt = function(p)
    if not p:IsDescendantOf(rewards) then return prompt(p) end
    if (p.Parent.Position - root().Position).Magnitude <= 10 then p.Enabled = false; chests += 1 end
end
local function boss(kind, level, pos, hp)
    local m = W.spawnMob(kind, pos, hp or 80)
    m:SetAttribute("Boss", true)
    m:SetAttribute("MobLevel", level)
    W.mobs[m].boss = true
    W.mobs[m].again = function() boss(kind, level, pos, hp) end
    return m
end
boss("Bandit Chief", 5, Vector3.new(400, 3, -200))
boss("Rogue Mage", 7, Vector3.new(-200, 3, -300))
boss("Orc King", 200, Vector3.new(120, 3, 40))
attr("PlayerLevel", 8)
C.Farm.Mode, C.Farm.BossHunt = "Auto", false
T.Farm.set(true)
runSim(60)
check("desligado: nao vai atras de boss", next(K) == nil)
local done = #W.missions
press(U.controls["Matar os bosses do meu nível"])
check("botao da tela liga", C.Farm.BossHunt == true)
ok = until_(120, function() return (K["Bandit Chief"] or 0) >= 1 and (K["Rogue Mage"] or 0) >= 1 end)
check("mata os bosses do nivel dele", ok, S.status)
ok = until_(20, function() return chests >= 2 end)
check("e abre os baus", ok and S.chests >= 2, chests)
runSim(150)
check("volta para a missao", #W.missions - done >= 2, #W.missions - done)
check("nao fica so no mesmo boss", K["Bandit Chief"] == 1 and K["Rogue Mage"] == 1, K["Bandit Chief"] .. " " .. K["Rogue Mage"])
check("boss acima do nivel dele fica em paz", K["Orc King"] == nil)
check("conta no total do boss", Boss.kills["bandit chief"] == 1)
ok = until_(500, function() return K["Bandit Chief"] >= 2 and K["Rogue Mage"] >= 2 end)
check("caca de novo depois dos 10 minutos", ok, tostring(S.status))

-- boss que mata: na segunda morte ele fica de lado
T.Farm.set(false)
until_(60, function()
    local up = {}
    for _, d in pairs(W.mobs) do up[d.kind] = true end
    return up["Rogue Mage"] and up["Bandit Chief"]
end)
for m, d in pairs(W.mobs) do if d.boss and d.kind ~= "Orc King" then d.hum.MaxHealth, d.hum.Health = 9000, 9000 end end
local killer = service("RunService").Heartbeat:Connect(function(dt)
    local me, h = root(), human()
    if not me or h.Health <= 0 then return end
    for m, d in pairs(W.mobs) do
        if d.boss and (m.PrimaryPart.Position - me.Position).Magnitude < 9 then h.Health = math.max(0, h.Health - 60 * dt) end
    end
end)
W.deaths, Boss.rest = 0, {}
T.Farm.set(true)
runSim(120)
check("boss forte demais: para na segunda morte de cada um", W.deaths == 4, W.deaths)
done = #W.missions
runSim(60)
check("e segue nas missoes", W.deaths == 4 and #W.missions > done, W.deaths .. " " .. #W.missions - done)
killer:Disconnect()

-- 10) defendendo alguem, modo Boss e modo Só mobs: nao sai atras de outro
T.Park.bad = {}
Boss.rest = {}
check("tem boss para cacar", T.Farm.prey(root(), 8) ~= nil)
C.Farm.Mode = "Mobs"
check("modo So mobs nao caca", T.Farm.prey(root(), 8) == nil)
C.Farm.Mode = "Auto"
attr("EscortReady", '{"Look":[-1,0,0.1],"Radius":36,"Name":"Knight Aldric","Pos":[10,3,10]}')
check("protegendo alguem nao sai do lugar", T.Quest.escort() ~= nil and T.Farm.prey(root(), 8) == nil)
attr("EscortReady", nil)
T.Farm.set(false)

-- 11) relatorio e gravacao
local folder = Instance.new("Folder")
folder.Name, folder.Parent = "DailyRewards", service("ReplicatedStorage")
local remote = Instance.new("RemoteEvent")
remote.Name, remote.Parent = "Claim", folder
newPart("ManaDungeonPortal", Vector3.new(50, 3, -70), workspace)
local rep = H.Report()
local function has(t) return string.find(rep, t, 1, true) ~= nil end
check("relatorio: recompensas", has("Recompensas: pegar sozinho true | passe 0") and has("divisao automatica do jogo true") and has("pegou | "))
check("relatorio: botoes de pegar", has("Claim | fechado | 3/5 | GameUI.MenuFrame.Missions."), string.match(rep, "== Botoes de pegar.-\n\n"))
check("relatorio: missoes diarias lidas", has("Missoes diarias e semanais: {") and has("Quest Grinder="), string.match(rep, "Missoes diarias[^\n]*"))
check("relatorio: pedidos e masmorra", has("DailyRewards.Claim") and has("ManaDungeonPortal em 50, 3, -70"))
check("botao de gravar um menu existe", U.controls["Gravar um menu"] ~= nil)
check("nenhum erro interno no relatorio", #S.faults == 0, S.faults[1] and S.faults[1].where .. ": " .. S.faults[1].err)
T.Farm.set(false)
runSim(2) -- sai de baixo do mob antes de encerrar
S.unload()
runSim(1)
check("nenhum erro de script", #SIM.errors == 0 and #SIM.warns == 0, (SIM.errors[1] or SIM.warns[1]))

print(("%d de %d testes passaram"):format(passed, passed + failed))
if failed > 0 then error("testes falharam") end

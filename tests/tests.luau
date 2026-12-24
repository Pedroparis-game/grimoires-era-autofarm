---------------- testes ----------------
local passed, failed = 0, 0
local function check(name, ok, detail)
    if ok then passed += 1 else
        failed += 1
        print(("FALHOU: %s%s"):format(name, detail ~= nil and "  -> " .. tostring(detail) or ""))
    end
end
print = realPrint
local HUB = "GrimoiresHub/config.json"

-- config salva quebrada ou com tipos errados nao pode derrubar o hub
SIM.files[HUB] = '{"Combat":{"Range":"dez","Interval":0.3},"Farm":{"Mode":"Auto","BossChests":false},"Safety":{"RestBelow":45,"ResumeAt":65},"Move":{"FlyPosition":"Side","Mode":"Walk","FlyWhenStuck":false,"SprintKey":"LeftShift"},"Lixo":1}'
SCRIPT()
runSim(0.5)
local H = genv.__GrimoiresHub
local T, C, S = H._test, H.Config, H.State
local L = T.Logic
check("config: tipo errado volta ao padrao", C.Combat.Range == 7, C.Combat.Range)
check("config: opcao desligada continua desligada", C.Farm.BossChests == false)
C.Farm.BossChests = true
check("config: valor valido e mantido", C.Farm.Mode == "Auto" and C.Safety.ResumeAt == 65, C.Safety.ResumeAt)
check("config antiga: passa a colar no mob, so com M1, sem recuar e sem parar", C.Combat.Interval == 0.15 and C.Combat.Slot == "2" and C.Move.FlyPosition == "Glue"
    and C.Combat.Skills == false and C.Safety.RestBelow == 0 and C.Safety.MaxDeaths == 0 and C.Rev == 40
    and C.Move.UseBroom == true and C.Move.BroomRange == nil)
check("config antiga: voa rapido, sem teleporte, mouse livre e sem abrir bau", C.Move.FlySpeed == 300 and C.Farm.FreeMouse == true and C.Farm.LootChests == false)
C.Safety.RestBelow, C.Safety.ResumeAt, C.Safety.MaxDeaths = 30, 80, 4 -- opcoes que continuam na tela
check("config: chave desconhecida some, e o modo Andar salvo tambem", C.Lixo == nil and C.Move.Mode == nil and C.Move.FlyWhenStuck == nil and C.Move.SprintKey == nil)

-- logica pura
check("nome: nivel, tags e GUID", L.key("<b>Bandit Scouts</b> [Lv. 10]") == "bandit scout" and L.key("BanditScout-1a2b3c4d-56e8-4bb8") == "bandit scout", L.key("<b>Bandit Scouts</b> [Lv. 10]"))
check("nome: plural em -men e palavra com ss", L.key("Corrupt Noblemen") == "corrupt nobleman" and L.key("Boar Boss") == "boar boss")
check("Bandit nao casa com Bandit Scout", not L.matchesAny("Bandit Scout", { "Bandit" }) and L.matchesAny("Bandits", { "Bandit" }))
check("texto: vence o nome mais longo", L.findName("Defeat Bandit Scouts 0/6", { "Bandit", "Bandit Scout" }) == "Bandit Scout")
check("texto: so palavra inteira", L.findName("Banditry 0/6", { "Bandit" }) == nil)
local a, b = L.parseCount("<font color='#fff'>3</font> / 5")
check("contador com tags", a == 3 and b == 5)
check("contador: vida 4200/4200 nao e missao", L.parseCount("4200/4200") == nil)
check("falar e coletar nao sao de matar", not L.isKillText("Collect Iron Ore 0/4") and L.isKillText("Defeat Bandits"))
check("nivel na tela", L.levelFromText("Lv. 12") == 12 and L.levelFromText("Level: 1,070") == 1070 and L.levelFromText("Lv. 1-10") == nil)
local none = { bosses = true, blocked = {}, now = 0 }
check("rota: nivel 14 = Scout", L.pickQuest(T.ROUTE, 14, none).id == "Bandit Scout")
check("rota: nivel 17 com boss = Chief", L.pickQuest(T.ROUTE, 17, none).id == "Bandit Chief")
check("rota: nivel 17 sem boss = Scout", L.pickQuest(T.ROUTE, 17, { bosses = false, blocked = {}, now = 0 }).id == "Bandit Scout")
check("rota: nivel 63 = Bandit Elite", L.pickQuest(T.ROUTE, 63, none).id == "Bandit Elite")
local sign = L.questSign("Quest 60~69\nBandit Elite x10")
check("placa de missao comum", sign.level == 60 and sign.top == 69 and sign.mob == "Bandit Elite" and sign.count == 10 and not sign.boss)
check("nomes da mesma missao", L.sameQuest("Vaelith, the Hollow King", "Hollow King") and L.sameQuest("Hollow King", "Hollow King Quest Giver") and L.sameQuest("Naga, the Ex Specs Master", "Naga")
    and L.sameQuest("Defeat Vaelith, the Hollow King", "Vaelith, the Hollow King") and not L.sameQuest("Orc", "Orc King") and not L.sameQuest("", "Orc") and not L.sameQuest(nil, "Orc"))
sign = L.questSign("Boss Lv 26\nRogue Mage")
check("placa de boss", sign.level == 26 and sign.mob == "Rogue Mage" and sign.count == 1 and sign.boss and L.questSign("Road Warden [Lv. 10]") == nil)
check("rota corrigida pela placa do NPC", T.ROUTE[1].count == 5 and T.ROUTE[2].count == 6 and T.World.routeRead == 2, T.World.routeRead)
local cur, max = L.vital("20 / 1.7k")
check("barra de vida", cur == 20 and max == 1700 and L.vital("1,256/1,279") == 1256 and L.vital("VIDA") == nil)
check("rota: bloqueada e pulada", L.pickQuest(T.ROUTE, 14, { bosses = true, blocked = { ["Bandit Scout"] = 9 }, now = 0 }).id == "Bandit")
check("botao: compra nunca", L.pickButton({ "Buy now", "Accept 50 Robux" }, { "accept", "buy now" }) == nil)
check("botao: prioridade das palavras", L.pickButton({ "Next", "Accept" }, { "accept", "next" }) == 2)
local far, seen = 0, {}
for i = 0, 200 do
    local x, z = L.ringPoint(i, 60, 300)
    if not x then break end
    far = math.max(far, math.sqrt(x * x + z * z))
    seen[("%d,%d"):format(x, z)] = true
end
local n = 0
for _ in pairs(seen) do n += 1 end
check("busca: 5 aneis ate 300 st, sem repetir ponto", math.abs(far - 300) < 0.01 and n == 91, far .. " / " .. n)
check("voo longo sobe, atravessa e desce", #L.flyLegs(Vector3.new(0, 0, 0), Vector3.new(500, 10, 0), 40) == 3)
local out = L.escape(Vector3.new(0, 0, 0), { Vector3.new(4, 0, 0), Vector3.new(14, 0, 0), Vector3.new(-9, 0, 0) }, 60)
check("fuga sai de lado de uma fila de mobs", math.abs(out.Z) > 50, out.Z)
check("tempo", L.formatTime(65) == "1m05" and L.formatTime(3720) == "1h02")

-- HUD
local U = T.UI
local press = function(b) b.MouseButton1Click:Fire(); runSim(0.4) end
local pos = function(k, x, y) return { UserInputType = Enum.UserInputType[k], Position = Vector3.new(x, y, 0), KeyCode = Enum.KeyCode.Unknown } end
-- AbsolutePosition nao conta a barra do topo (58 px); o clique conta
U.window.AbsolutePosition, U.window.AbsoluteSize = Vector2.new(380, 122), Vector2.new(520, 356)
W.hubRect = { x = 380, y = 180, w = 520, h = 356 }
check("hud: abre na aba Inicio", U.window.Visible and U.tabs["Início"].Visible and not U.tabs["Combate"].Visible)
press(U.tabButtons["Combate"])
check("hud: troca de aba", U.tabs["Combate"].Visible and not U.tabs["Início"].Visible)
press(U.minimize)
check("hud: minimiza para a bolinha", not U.window.Visible and U.bubble.Visible and U.bar.Visible)
U.bubble.AbsolutePosition, U.bubble.AbsoluteSize = Vector2.new(18, 162), Vector2.new(58, 58)
U.bubble.InputBegan:Fire(pos("MouseButton1", 40, 240))
UIS.InputChanged:Fire(pos("MouseMovement", 5000, 300))
UIS.InputEnded:Fire(pos("MouseButton1", 5000, 300))
check("hud: arrastar nao abre nem sai da tela", U.bubble.Visible and U.bubble.Position.X.Offset <= 1280, U.bubble.Position.X.Offset)
U.bubble.InputBegan:Fire(pos("MouseButton1", 40, 240))
UIS.InputEnded:Fire(pos("MouseButton1", 41, 240))
check("hud: tocar na bolinha reabre", U.window.Visible and not U.bubble.Visible)
press(U.controls["Usar skills"])
check("hud: interruptor muda a config", C.Combat.Skills == true)
local offColor = U.controls["Usar skills"].BackgroundColor3
press(U.controls["Usar skills"])
check("hud: interruptor muda de cor", U.controls["Usar skills"].BackgroundColor3 ~= offColor)
C.Combat.Skills = true
check("hud: so a opcao escolhida fica marcada", U.controls["Modo/Auto"].BackgroundTransparency == 0 and U.controls["Modo/Mobs"].BackgroundTransparency == 1)
U.controls["Alcance do golpe"].AbsolutePosition, U.controls["Alcance do golpe"].AbsoluteSize = Vector2.new(0, 0), Vector2.new(160, 6)
U.controls["Alcance do golpe"].InputBegan:Fire(pos("MouseButton1", 160, 2))
check("hud: slider vai ao maximo", C.Combat.Range == 20, C.Combat.Range)
UIS.InputEnded:Fire(pos("MouseButton1", 160, 2))
C.Combat.Range = 7

-- 1) por nivel: pega, mata, repete e troca de missao ao subir de nivel
W.onMission = function(k) if k == 2 then LocalPlayer:SetAttribute("PlayerLevel", 12) end end
press(U.controls.Start)
check("farm liga pelo botao", S.farming)
runSim(150)
check("completou missoes de Bandit", W.missions[1] == "Bandit" and W.missions[2] == "Bandit", table.concat(W.missions, ","))
check("usou o Repeat Quest", W.repeats >= 1, W.repeats)
check("subiu para o nivel 12 e trocou para Scout", table.find(W.missions, "BanditScout") ~= nil, table.concat(W.missions, ",") .. " | " .. S.status .. " | " .. tostring(S.hint))
check("contagem do hub bate com a do mundo", S.missions == #W.missions, S.missions .. " x " .. #W.missions)
check("nunca clicou em cima do hub", W.clicksOnHub == 0, W.clicksOnHub)
check("nunca comprou nem recusou", not W.bought and not W.declined)
check("nao bateu em jogador", W.playerHits == 0, W.playerHits)
check("posicao de ataque gravada", C.Combat.Best == "2/Low" and T.Combat.calibrated, C.Combat.Best)
check("apertou skills", (W.keys.Z or 0) > 0 and not W.keys.E and not W.keys.B)
check("NPCs gravados", T.Store.position("givers", "Bandit Scout Quest Giver") ~= nil)

-- 2) nivel 17: o NPC do boss nunca foi visto, entao segue na melhor conhecida e avisa
LocalPlayer:SetAttribute("PlayerLevel", 17)
S.quest, W.quest = nil, nil
W.onMission = nil
runSim(60)
check("boss sem NPC visto: segue no Scout", S.quest and S.quest.entry.id == "Bandit Scout", S.status)
check("avisa qual NPC falta", S.hint == nil or string.find(S.hint, "Bandit Chief Hunter", 1, true) ~= nil or W.quest ~= nil, S.hint)
press(U.controls.Start)
check("farm desliga", not S.farming and S.status == "Parado")

-- 2b) boss com o NPC conhecido: pega, espera nascer e mata
W.addNpc("Bandit Chief Hunter", Vector3.new(20, 3, -60), "Bandit Chief", "Bandit Chief", 1, "Bandit Boss Quest Giver", "Boss Lv 16\nBandit Chief")
LocalPlayer:SetAttribute("PlayerLevel", 17)
S.quest, W.quest, S.blocked = nil, nil, {}
tracker.Visible, banner.Visible, dialog.Visible = false, false, false
root().CFrame, W.moveTarget = CFrame.new(Vector3.new(20, 3, -30)), nil
runSim(2)
T.Farm.set(true)
runSim(12)
check("boss: pega a missao com o boss morto e procura", S.quest and S.quest.entry.id == "Bandit Chief" and #W.missions > 0, S.status)
W.spawnMob("Bandit Chief", Vector3.new(60, 3, -90), 120)
runSim(40)
check("boss: mata e completa", table.find(W.missions, "Bandit Chief") ~= nil, S.status)
runSim(25)
T.Farm.set(false)

-- 3) slot 1 escolhido na tela: saca uma vez por vida e nunca guarda
local function reset(level)
    T.Farm.set(false)
    LocalPlayer:SetAttribute("PlayerLevel", level)
    S.quest, S.blocked, S.hint, W.quest, W.offer = nil, {}, nil, nil, nil
    tracker.Visible, banner.Visible, dialog.Visible = false, false, false
    root().CFrame, W.moveTarget = CFrame.new(Vector3.new(20, 3, 6)), nil
    human().Health = 100
    T.Combat.held = {}
    runSim(2) -- o nivel e relido a cada 1,5 s
    S.quest = nil
end
reset(1)
W.needSlot, C.Combat.Slot = "One", "1"
W.wield(nil)
T.Combat.recalibrate()
local pressed = W.keys.One or 0
local before = #W.missions
T.Farm.set(true)
runSim(110) -- a medida pede 8 s dentro do alcance, e os mobs do teste morrem em menos de 1 s: fecha perto dos 90 s
check("slot 1: saca uma vez so", C.Combat.Best == "1/Low" and W.keys.One == pressed + 1, C.Combat.Best .. " | " .. tostring(W.keys.One - pressed) .. " | " .. table.concat(T.Combat.log, " ; "))
check("e completou missao com ele", #W.missions > before)
T.Combat.recalibrate()
W.needSlot, C.Combat.Slot = nil, "2"

-- 4) contador ilegivel: conta os abates sozinho
reset(1)
W.unreadable, W.banner, T.Quest.readable = true, false, nil
before = #W.missions
T.Farm.set(true)
runSim(100)
check("sem ler o contador, completa pela propria conta", #W.missions > before and S.missions > 0, #W.missions - before)
W.unreadable, W.banner = false, true

-- 5) NPC que nao da a missao: bloqueia por um tempo em vez de insistir
reset(1)
W.refuse, T.Quest.readable = true, true
dialog.Visible = false
local acc = W.accepts
T.Farm.set(true)
runSim(60)
check("recusa do NPC nao vira repeticao sem fim", W.accepts - acc == 1 and (S.blocked["Bandit"] or 0) > 0, W.accepts - acc)
W.refuse = false

-- 6) voando
reset(1)
before = #W.missions
T.Farm.set(true)
runSim(60)
check("voo completa missoes", #W.missions - before >= 2, #W.missions - before)
T.Farm.set(false)
local solid = true
for _, p in ipairs(LocalPlayer.Character:GetDescendants()) do if p:IsA("BasePart") and not p.CanCollide then solid = false end end
check("colisao volta ao parar", solid)
reset(12)
W.pull = Vector3.new(20, 3, 6)
T.Farm.set(true)
runSim(40)
check("servidor puxando de volta: desacelera ate o minimo e continua voando", math.abs(T.Move.slow * 300 - 27) < 0.1 and S.farming and (T.Move.goal or T.Move.follow) ~= nil,
    T.Move.slow * 300 .. " " .. S.status)
W.pull, T.Move.slow = nil, 1

-- 7) preso no lugar: desiste e avisa, sem travar
reset(12)
W.pull, W.leash = root().Position, 1
T.Farm.set(true)
runSim(60)
check("preso: bloqueia a missao em vez de insistir", (S.blocked["Bandit Scout"] or 0) > 0, S.status)
W.pull, W.leash, T.Move.slow = nil, nil, 1

-- 8) vida baixa e mortes
reset(1)
T.Combat.guardAt = 1e9 -- a busca da posicao onde apanha menos tem os proprios testes em fight.luau
W.mobDps = 30
T.Farm.set(true)
local rested = false
for _ = 1, 60 do runSim(1); rested = rested or string.find(S.status, "recuperar vida", 1, true) ~= nil end
check("descansa com vida baixa", rested and W.deaths == 0, W.deaths)
C.Safety.RestBelow, W.mobDps = 0, 400
runSim(150)
check("para depois de 4 mortes em 5 min", not S.farming and W.deaths == 4, W.deaths .. " " .. tostring(S.hint))
C.Safety.RestBelow, W.mobDps = 30, 0
runSim(5)

-- 9) missao atual com mob que nao esta na rota
reset(900)
C.Farm.Mode = "Current"
T.Farm.set(true)
runSim(3)
check("sem missao na tela: espera e explica", S.status == "Esperando você" and S.hint ~= nil)
W.spawnMob("Frost Archon", Vector3.new(60, 3, -40))
W.setQuest("Frost Archon", "Frost Archons", 2)
runSim(60)
check("segue a missao da tela", table.find(W.missions, "Frost Archon") ~= nil, S.status)

-- 10) so mobs
reset(1)
C.Farm.Mode = "Mobs"
T.Farm.set(true)
runSim(2)
check("so mobs sem escolha: pede para escolher", S.hint ~= nil and string.find(S.hint, "Escolha", 1, true) ~= nil, S.hint)
press(U.controls["chip/Bandit"])
local kills = S.kills
local chest = Instance.new("ProximityPrompt")
chest.ObjectText = "Boss Chest"
chest.Parent = newPart("Chest", Vector3.new(80, 3, 70), workspace)
C.Farm.LootChests = true
runSim(40)
check("so mobs: mata os marcados", S.kills > kills)
check("abre bau perto do abate", (W.chests or 0) >= 1)
T.Farm.set(false)

-- 11) codigos
T.Codes.redeem({ "A" })
check("codigos: sem campo na tela, explica", string.find(T.Codes.status, "Abra o menu", 1, true) ~= nil)
local info = ui("Frame", hud)
local box = ui("TextBox", info)
box.PlaceholderText = "Code here"
local go, sent = ui("TextButton", info, "GO"), {}
go.Activated:Connect(function() table.insert(sent, box.Text) end)
task.spawn(T.Codes.redeem, { "A", "B" })
runSim(8)
task.spawn(T.Codes.redeem, { "A", "B" })
runSim(3)
check("codigos: envia cada um uma vez", table.concat(sent, ",") == "A,B", table.concat(sent, ","))

-- 12) ESP e relatorio
C.Esp.Targets, C.Esp.Givers, C.Farm.Mode = true, true, "Mobs"
runSim(1)
check("esp marca mobs e NPCs", #S.espFolder:GetChildren() >= 4, #S.espFolder:GetChildren())
C.Esp.Targets, C.Esp.Givers = false, false
runSim(1)
check("esp desligado limpa tudo", #S.espFolder:GetChildren() == 0)
local text = H.Report()
check("relatorio tem mobs, prompts e botoes", string.find(text, "BanditScout", 1, true) and string.find(text, "Bandit Hunter", 1, true) and string.find(text, "Buy 100 Robux", 1, true))

-- 13) jogo errado e encerramento
game.PlaceId, game.GameId = 14115013144, 1
T.Farm.set(true)
check("no jogo antigo o farm nao liga", not S.farming and S.hint ~= nil)
game.PlaceId, game.GameId = 120299741604934, 10770749098
runSim(6)
check("config salva em disco", string.find(SIM.files[HUB], '"Best":"', 1, true) ~= nil)
S.unload()
runSim(1)
check("encerra e limpa", genv.__GrimoiresHub == nil and S.gui.Parent == nil)
local live = 0
for _, c in ipairs(S.connections) do if c.Connected then live += 1 end end
check("sem conexoes vivas", live == 0, live)
check("nenhum erro de script", #SIM.errors == 0 and #SIM.warns == 0, (SIM.errors[1] or SIM.warns[1]))

print(("%d de %d testes passaram"):format(passed, passed + failed))
if failed > 0 then error("testes falharam") end

---------------- testes de mobs com nome parecido ----------------
-- MEDIDO no relatorio da v58: etapa "Defeat Shriek Bats (0/6)", QuestAlvoNome "Shriek Bat", nenhuma bussola, e so "Bat" carregado por perto.
-- INVENTADO: as distancias, a vida e o valor de QuestAlvo (o relatorio nao mostrou se ele vem preenchido).
local passed, failed = 0, 0
local function check(name, ok, detail)
    if ok then passed += 1 else
        failed += 1
        print(("FALHOU: %s%s"):format(name, detail ~= nil and "  -> " .. tostring(detail) or ""))
    end
end
print = realPrint
for m in pairs(W.mobs) do W.mobs[m] = nil; m:Destroy() end
LocalPlayer:SetAttribute("PlayerLevel", 2557)

local display = ui("Frame", hud)
display.Name = "QuestDisplay"
local ongoing = ui("Frame", ui("Frame", ui("Frame", display), ""), "")
ongoing.Name = "Ongoing"
local label = ui("TextLabel", ongoing, "")
label.Name = "Label"
local camp = Vector3.new(1400, 3, 300)
local D = { cur = 0, kills = {} }
local function step(name, point)
    D.name, D.cur, D.kills = name, 0, {}
    label.Text = ("Defeat %ss (0/6)"):format(name)
    LocalPlayer:SetAttribute("QuestAlvoNome", name)
    LocalPlayer:SetAttribute("QuestAlvo", point)
end
W.damage = function(m)
    local d = W.mobs[m]
    d.hum.Health = math.max(0, d.hum.Health - 10)
    if d.hum.Health > 0 then return end
    W.mobs[m] = nil
    D.kills[d.kind] = (D.kills[d.kind] or 0) + 1
    if d.kind == D.name then
        D.cur = math.min(D.cur + 1, 6)
        label.Text = ("Defeat %ss (%d/6)"):format(D.name, D.cur)
    end
    task.delay(1, function() m:Destroy() end)
end
-- os Shriek Bats so carregam de perto
service("RunService").Heartbeat:Connect(function()
    if D.wild or not root() or (root().Position - camp).Magnitude > 250 then return end
    D.wild = true
    for i = 1, 6 do W.spawnMob("Shriek Bat", camp + Vector3.new(i * 12, 0, 0), 30) end
end)
for i = 1, 5 do W.spawnMob("Bat", Vector3.new(20 + i * 12, 3, 0), 30) end
step("Shriek Bat", camp)

SCRIPT()
runSim(0.5)
local H = genv.__GrimoiresHub
local T, C, S = H._test, H.Config, H.State
local L = T.Logic
C.Safety.AntiAfk, C.Prize.Auto, C.Codes.Auto, C.Farm.Mode = false, false, false, "Current"

check("nome: o do jogo vale mais que o pedaco", L.fullName("Defeat Shriek Bats (0/6)", "Bat", "Shriek Bat") == "Shriek Bat")
check("nome: lugar ou NPC citado depois nao vira mob", L.fullName("Defeat Bandits near Bandit Camp", "Bandit", "Bandit Camp") == "Bandit")
check("nome: o que nao esta no texto nao vale", L.fullName("Defeat Bats", "Bat", "Shriek Bat") == "Bat")
check("nome: o texto inteiro da etapa nao vira nome", L.fullName("Defeat Bats", "Bat", "Defeat Bats") == "Bat")
check("nome: sem nada do jogo fica o que achou", L.fullName("Defeat Bats", "Bat", nil) == "Bat")

T.Farm.set(true)
local t = SIM.time
while D.cur < 6 and SIM.time - t < 120 do runSim(0.5) end
check("vai ate os Shriek Bats e completa a etapa sem perder tempo com os Bats", D.cur == 6 and not D.kills.Bat, D.cur .. " | Bats " .. tostring(D.kills.Bat) .. " | " .. S.status .. " | " .. tostring(S.hint))
check("a missao tem o nome certo", S.quest ~= nil and S.quest.mob == "Shriek Bat", S.quest and S.quest.mob)
check("relatorio: mostra o ponto que o jogo deu", string.find(H.Report(), "Alvo dado pelo jogo: 1400, 3, 300", 1, true) ~= nil, string.match(H.Report(), "Alvo dado pelo jogo[^\n]+"))

-- sem o ponto do jogo: procura em volta, e ainda assim nao confunde
T.Farm.set(false)
runSim(3)
for m in pairs(W.mobs) do W.mobs[m] = nil; m:Destroy() end
for i = 1, 5 do W.spawnMob("Bat", root().Position + Vector3.new(20 + i * 12, 0, 0), 30) end
step("Gloom Bat", nil)
local near = root().Position + Vector3.new(0, 0, 150)
T.Farm.set(true)
runSim(10)
check("sem ponto e sem o mob carregado: nao ataca os Bats", not D.kills.Bat and S.quest ~= nil and S.quest.mob == "Gloom Bat", tostring(D.kills.Bat) .. " " .. S.status)
for i = 1, 6 do W.spawnMob("Gloom Bat", near + Vector3.new(i * 12, 0, 0), 30) end
t = SIM.time
while D.cur < 6 and SIM.time - t < 90 do runSim(0.5) end
check("apareceram: vai neles", D.cur == 6 and not D.kills.Bat, D.cur .. " " .. S.status)

-- a etapa do Bat comum continua sendo do Bat
T.Farm.set(false)
runSim(3)
for m in pairs(W.mobs) do W.mobs[m] = nil; m:Destroy() end
step("Bat", nil)
for i = 1, 6 do W.spawnMob("Bat", root().Position + Vector3.new(20 + i * 12, 0, 0), 30) end
W.spawnMob("Shriek Bat", root().Position + Vector3.new(15, 0, 10), 30)
T.Farm.set(true)
t = SIM.time
while D.cur < 6 and SIM.time - t < 90 do runSim(0.5) end
check("Defeat Bats: mata so o Bat", D.cur == 6 and not D.kills["Shriek Bat"], D.cur .. " " .. S.status)
check("nenhum erro de script", #SIM.errors == 0 and #S.faults == 0, SIM.errors[1] or S.faults[1] and S.faults[1].err)

print(("%d de %d testes passaram"):format(passed, passed + failed))
if failed > 0 then error("testes falharam") end

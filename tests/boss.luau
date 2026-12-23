---------------- testes do modo Boss: matar so o boss escolhido ----------------
-- Medidos no jogo: atributos Boss, MobLevel, DisplayName e EvadeHome nos mobs, e o bau em Workspace.BossRewardChests. O tempo para
-- renascer (8 s), a vida e o dano sao inventados.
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

local B = { killed = {}, back = 8, chests = 0, prompts = 0 }
local rewards = Instance.new("Folder")
rewards.Name, rewards.Parent = "BossRewardChests", workspace
local function spawnBoss(kind, pos, hp, o)
    o = o or {}
    local m = W.spawnMob(o.model or kind, pos, hp or 100)
    m:SetAttribute("Boss", o.boss ~= false)
    m:SetAttribute("DisplayName", kind)
    m:SetAttribute("MobLevel", o.level ~= false and (o.level or 900) or nil)
    if o.home then m:SetAttribute("EvadeHome", o.home) end
    W.mobs[m].o, W.mobs[m].kind = o, kind
    return m
end
W.damage = function(m)
    local d = W.mobs[m]
    W.hits += 1
    d.hits = (d.hits or 0) + 1
    if d.o and d.o.immune then return end
    d.hum.Health = math.max(0, d.hum.Health - 10)
    if d.hum.Health > 0 then return end
    W.mobs[m] = nil
    B.killed[d.kind] = (B.killed[d.kind] or 0) + 1
    B.last = m.PrimaryPart.Position
    if d.o and d.o.chest then
        task.delay(1.5, function()
            local model = Instance.new("Model")
            model.Name, model.Parent = "BossChest_" .. string.gsub(d.kind, " ", "_"), rewards
            local p = Instance.new("ProximityPrompt")
            p.Name, p.ActionText, p.Parent = "BossChest", "Open", newPart("RootPart", d.home + Vector3.new(12, 0, 0), model)
            task.delay(60, function() model:Destroy() end)
        end)
    end
    task.delay(3, function() m:Destroy() end)
    if d.o and d.o.back ~= false then
        task.delay(B.back, function()
            if d.o.form then spawnBoss(d.o.form, d.home, d.hp, { back = false }) else spawnBoss(d.kind, d.home, d.hp, d.o) end
        end)
    end
end
SIM.onPrompt = function(p)
    if p:IsDescendantOf(rewards) and (p.Parent.Position - root().Position).Magnitude <= 10 then p.Enabled = false; B.chests += 1 else B.prompts += 1 end
end
local function clear()
    for m in pairs(W.mobs) do W.mobs[m] = nil; m:Destroy() end
end
local function dist(pos) return (root().Position - pos).Magnitude end
local function until_(limit, fn)
    local t = SIM.time
    while not fn() and SIM.time - t < limit do runSim(0.25) end
    return fn(), SIM.time - t
end

SCRIPT()
runSim(1.5)
local H = genv.__GrimoiresHub
local T, C, S = H._test, H.Config, H.State
local U, Boss = T.UI, T.Boss
local function press(b) b.MouseButton1Click:Fire(); runSim(0.4) end
local function rowOf(name)
    for i, b in ipairs(Boss.list) do if b.name == name then return U.controls["boss/" .. i], i end end
    return nil
end
local function names()
    local out = {}
    for _, b in ipairs(Boss.list) do table.insert(out, b.name) end
    return table.concat(out, ", ")
end

-- 1) sem escolher nada
C.Farm.Mode = "Boss"
T.Farm.set(true)
runSim(2)
check("sem boss escolhido: pede para escolher", S.status == "Esperando você" and S.hint == "Escolha um boss na aba Boss", tostring(S.hint))
T.Farm.set(false)
C.Farm.Mode = "Auto"
press(U.controls["Caçar boss"])
check("botao sem boss escolhido nao liga nada", not S.farming and C.Farm.Mode == "Auto" and U.controls["Caçar boss"].Text == "ESCOLHA UM BOSS", U.controls["Caçar boss"].Text)

-- 2) lista e escolha
check("lista comeca com os bosses conhecidos, por nivel", string.find(names(), "Bandit Chief, Rogue Mage, Grimoire Thief, Bandit Warlord, Boar Boss, Orc King, ", 1, true) == 1, names())
check("linhas sobrando ficam escondidas", U.controls["boss/1"].Parent.Visible and not U.controls["boss/24"].Parent.Visible)
local lair = Vector3.new(900, 3, 200)
spawnBoss("Orc King", lair, 120, { level = 200, chest = true, home = lair })
local ORCS = {}
for i = 1, 3 do table.insert(ORCS, spawnBoss("Orc", lair + Vector3.new(i * 5, 0, 6), 30, { boss = false, level = 180 })) end
spawnBoss("Rogue Mage", Vector3.new(60, 3, 0), 60, { level = false })
runSim(1.5)
do local _, i = rowOf("Rogue Mage"); check("boss vivo sem nivel fica com o da lista", Boss.list[i].level == 26 and i == 2, names()) end
press((rowOf("Orc King")))
check("toque na lista escolhe e nao liga o farm", C.Farm.Boss == "Orc King" and not S.farming, C.Farm.Boss)
check("botao mostra quem vai cacar", U.controls["Caçar boss"].Text == "CAÇAR ORC KING", U.controls["Caçar boss"].Text)

-- 3) mata so ele, abre o bau, espera em cima e mata de novo
T.Store.place().lastMob = "Orc" -- na espera so vale a ultima missao comum
W.mouseClicks, W.mouseMoves = 0, 0
press(U.controls["Caçar boss"])
check("botao liga no modo Boss", S.farming and C.Farm.Mode == "Boss" and U.controls["Caçar boss"].Text == "PARAR")
local ok, took = until_(60, function() return (B.killed["Orc King"] or 0) >= 1 end)
check("vai ate o boss e mata", ok, S.status .. " | " .. tostring(S.hint))
ok = until_(10, function() return B.chests >= 1 end)
check("abre o bau dele", ok and S.chests == 1, S.status .. " " .. B.chests)
ok = until_(8, function() return string.find(S.status, "Orc King", 1, true) == 1 or S.status == "Esperando Orc King nascer" or string.find(S.status, "Lutando", 1, true) end)
check("depois espera ele nascer", ok, S.status)
until_(80, function() B.noChest = B.noChest or S.status == "Esperando o baú de Orc"; return (B.killed["Orc King"] or 0) >= 4 end)
check("nao espera bau de mob comum", not B.noChest)
check("mata de novo toda vez que nasce", (B.killed["Orc King"] or 0) >= 4, tostring(B.killed["Orc King"]) .. " " .. S.status)
check("nao encosta no outro boss, que estava mais perto", (B.killed["Rogue Mage"] or 0) == 0, tostring(B.killed["Rogue Mage"]))
local hurtOrcs = 0
for _, m in ipairs(ORCS) do if not W.mobs[m] then hurtOrcs += 1 end end
check("farma mobs enquanto espera o boss", hurtOrcs >= 1 and (B.killed["Orc"] or 0) >= 1, hurtOrcs .. " " .. tostring(B.killed["Orc"]))
check("mouse parado", W.mouseClicks == 0 and W.mouseMoves == 0, W.mouseClicks .. " " .. W.mouseMoves)
check("nao pega missao nem mexe em outro objeto", B.prompts == 0 and W.accepts == 0 and W.repeats == 0, B.prompts .. " " .. W.accepts)
check("mede quanto demora para renascer", math.abs((Boss.respawn["orc king"] or 0) - B.back) <= 1.6, tostring(Boss.respawn["orc king"]))
runSim(1) -- o ultimo abate leva um instante para ser contado
check("conta os abates do boss", Boss.kills["orc king"] == B.killed["Orc King"], tostring(Boss.kills["orc king"]))

-- 4) boss que demora: farma mobs enquanto espera e volta ao boss quando ele nasce
B.back = 40
local n = B.killed["Orc King"]
until_(60, function() return B.killed["Orc King"] > n end)
until_(25, function() return string.find(S.status, "Orc King", 1, true) ~= nil or string.find(S.status, "Lutando", 1, true) ~= nil
    or string.find(S.status, "farmando", 1, true) ~= nil end)
local farmStatus = string.find(S.status, "Orc King", 1, true) ~= nil or string.find(S.status, "Lutando", 1, true) ~= nil
    or string.find(S.status, "farmando", 1, true) ~= nil or string.find(S.status, "baú", 1, true) ~= nil
check("status enquanto farma mobs ou espera", farmStatus, S.status)
W.mobDps, W.deaths = 0, 0
until_(60, function() return B.killed["Orc King"] > n + 1 end)
check("nasceu: volta e mata", B.killed["Orc King"] > n + 1, S.status)
B.back = 8

-- 5) troca de boss no meio da luta
local function alive(kind) for m, d in pairs(W.mobs) do if d.kind == kind then return m, d end end return nil end
until_(60, function() return alive("Orc King") ~= nil end)
B.king = alive("Orc King")
W.mobs[B.king].hum.MaxHealth, W.mobs[B.king].hum.Health = 5000, 5000
until_(20, function() return (W.mobs[B.king].hits or 0) > 3 end)
press((rowOf("Rogue Mage")))
local before = W.mobs[B.king].hits
ok = until_(40, function() return (B.killed["Rogue Mage"] or 0) >= 1 end)
check("troca no meio: larga um e mata o outro", ok and W.mobs[B.king].hits <= before + 2, S.status .. " " .. before .. " " .. W.mobs[B.king].hits)
press(U.controls["Caçar boss"])
check("PARAR desliga", not S.farming and not T.Move.goal)

-- 6) boss novo entra sozinho na lista e fica salvo
clear()
runSim(1.5)
spawnBoss("Marsh Tyrant", Vector3.new(-400, 3, 90), 80, { level = 1450, back = false })
runSim(1.5)
local mark, at = rowOf("Marsh Tyrant")
check("boss visto entra na lista com o nivel", mark ~= nil and Boss.list[at].level == 1450, names())
check("e fica salvo com o lugar", T.Store.place().bosses["Marsh Tyrant"] == 1450 and T.Store.position("mobs", "Marsh Tyrant") ~= nil)
check("mob comum nao entra", rowOf("Orc") == nil and rowOf("Bandit") == nil, names())
runSim(0.5)
check("bolinha verde em quem esta vivo", mark.BackgroundColor3 ~= nil and Boss.find("Marsh Tyrant") ~= nil and Boss.find("Orc King") == nil)

-- 7) nome digitado
local box = U.controls["Outro boss"]
local function type_(t) box.Text = t; box.FocusLost:Fire(true); runSim(0.5) end
type_("orc k")
check("parte do nome acha o da lista", C.Farm.Boss == "Orc King", C.Farm.Boss)
type_("ROGUE MAGE")
check("maiuscula tanto faz", C.Farm.Boss == "Rogue Mage", C.Farm.Boss)
type_("  ")
check("vazio nao apaga a escolha", C.Farm.Boss == "Rogue Mage", C.Farm.Boss)
type_("Frost Archon")
check("nome que nao esta na lista entra nela", C.Farm.Boss == "Frost Archon" and rowOf("Frost Archon") ~= nil, names())

-- 8) boss nunca visto: explica, fica parado e vai assim que ele aparece, mesmo sem a marca de boss
root().CFrame, W.moveTarget = CFrame.new(Vector3.new(0, 3, 0)), nil
press(U.controls["Caçar boss"])
runSim(8)
check("lugar desconhecido: explica e nao sai voando", dist(Vector3.new(0, 3, 0)) < 40 and string.find(tostring(S.hint), "Ainda não sei onde Frost Archon nasce", 1, true) ~= nil, dist(Vector3.new(0, 3, 0)) .. " " .. tostring(S.hint))
spawnBoss("Frost Archon", Vector3.new(500, 3, -300), 80, { boss = false, back = false, chest = true })
B.chests = 0
ok = until_(40, function() return (B.killed["Frost Archon"] or 0) >= 1 end)
check("apareceu: vai e mata", ok, S.status)
ok = until_(12, function() return B.chests >= 1 end)
check("abre o bau mesmo sem a marca de boss", ok, S.status)
T.Farm.set(false)

-- 9) dois com o mesmo nome: bate no que tem a marca de boss
clear()
root().CFrame, W.moveTarget = CFrame.new(Vector3.new(0, 3, 0)), nil
local real = spawnBoss("Witch Matron", Vector3.new(150, 3, 0), 60, { back = false })
local fake = spawnBoss("Witch Matron", Vector3.new(60, 3, 0), 60, { boss = false, back = false })
type_("Witch Matron")
press(U.controls["Caçar boss"])
until_(30, function() return W.mobs[real] == nil end)
check("copia do boss fica para depois", W.mobs[real] == nil and W.mobs[fake] ~= nil and (W.mobs[fake].hits or 0) == 0)
T.Farm.set(false)

-- 10) outra forma do mesmo boss
clear()
C.Quest.BossFill = false
spawnBoss("Elf Leader", Vector3.new(200, 3, 200), 60, { form = "Corrupted Elf Leader" })
B.back = 2
type_("elf leader")
press(U.controls["Caçar boss"])
ok = until_(60, function() return (B.killed["Corrupted Elf Leader"] or 0) >= 1 end)
check("segunda forma do Elf Leader tambem conta", ok and B.killed["Elf Leader"] == 1, S.status)
runSim(12)
check("boss de tempo marcado: diz de quanto em quanto", string.find(tostring(S.hint), "20 minutos", 1, true) ~= nil, tostring(S.hint))
T.Farm.set(false)
B.back = 8
C.Quest.BossFill = true

-- 11) fase protegida: nao desiste dele
clear()
local shield = spawnBoss("Orc King", lair, 60, { immune = true, home = lair, chest = true })
type_("Orc King")
local fight = T.Combat.fight
local tries = 0
T.Combat.fight = function(...) tries += 1; if W.mobs[shield] and W.mobs[shield].o.immune then runSim(0); task.wait(1); return "tempo" end return fight(...) end
press(U.controls["Caçar boss"])
until_(40, function() return tries >= 1 end)
runSim(2)
check("protegido: explica e fica por perto", S.status == "Orc King não perde vida agora" and dist(lair) < 45, S.status .. " " .. dist(lair))
runSim(12)
check("protegido: tenta de novo", tries >= 2, tries)
W.mobs[shield].o.immune = nil
n = B.killed["Orc King"]
until_(40, function() return B.killed["Orc King"] > n end)
check("acabou a protecao: mata", B.killed["Orc King"] > n, S.status)
T.Combat.fight = fight

-- 12) morreu: volta para o mesmo boss
until_(60, function() return alive("Orc King") ~= nil end)
do local _, d = alive("Orc King"); d.hum.MaxHealth, d.hum.Health = 600, 600 end
n, W.deaths, W.mobDps = B.killed["Orc King"], 0, 60
until_(15, function() return W.deaths >= 1 end)
W.mobDps = 0
ok = until_(60, function() return B.killed["Orc King"] > n end)
check("morreu: renasce, volta e mata", ok and W.deaths >= 1 and S.farming, W.deaths .. " " .. S.status)

-- 13) aviso de repetir missao na tela: no modo Boss ninguem aperta
W.setQuest("Bandit", "Bandits", 5)
runSim(2)
W.last = { kind = "Bandit", plural = "Bandits", max = 5 }
banner.Visible = true
runSim(6)
check("nao aperta Repeat Quest", S.quest ~= nil and W.repeats == 0 and banner.Visible, tostring(S.quest) .. " " .. W.repeats)
check("missao na tela nao tira do boss", C.Farm.Boss == "Orc King" and string.find(S.status, "Orc King", 1, true) ~= nil, S.status)
banner.Visible, W.quest = false, nil
show()

-- 14) relatorio e tela
local rep = H.Report()
check("relatorio mostra o boss, o lugar e o tempo", string.find(rep, "Boss escolhido: Orc King", 1, true) ~= nil and string.find(rep, "Orc King | nivel 900 | ", 1, true) ~= nil
    and string.find(rep, "nasce em 900, 3, 200", 1, true) ~= nil, string.match(rep, "== Bosses vistos.-\n\n"))
T.Farm.set(false)
clear()
local near = Vector3.new(120, 3, 0)
root().CFrame = CFrame.new(Vector3.new(0, 3, 0))
spawnBoss("Boar Boss", near, 60, { level = 80, home = near })
type_("boar")
press(U.controls["Caçar boss"])
ok = until_(90, function() return (B.killed["Boar Boss"] or 0) >= 2 end)
check("mata e espera em cima de onde ele nasce", ok and until_(20, function() return root().Position.Y > 25 end), tostring(B.killed["Boar Boss"]) .. " " .. S.status)
check("combat flag limpo depois da luta", T.Move.combat == false, tostring(T.Move.combat))
T.Farm.set(false)

check("nenhum erro interno no relatorio", #S.faults == 0, S.faults[1] and S.faults[1].err)
S.unload()
runSim(1)
check("nenhum erro de script", #SIM.errors == 0 and #SIM.warns == 0, (SIM.errors[1] or SIM.warns[1]))

print(("%d de %d testes passaram"):format(passed, passed + failed))
if failed > 0 then error("testes falharam") end

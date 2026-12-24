
---------------- testes do modo World boss ----------------
-- MEDIDO nos relatorios: Workspace.BossIndicators.<boss>.Boss.Frame, com "<nome> is alive!" ou "<nome> spawns in..." e Timer visivel; o do Elf Leader tem
-- Drops com um Frame por item, e o texto dele e "1% Rose"; as tabelas dao Stats.Damage, Stats.Magic, Stats.SkillDamage, Damage, Strength, Type e NonEquippable; o
-- Elf Leader vira o Hollow King. Vidas, distancias, tempos e quem dropa o que daqui sao inventados.
local passed, failed = 0, 0
local function check(name, ok, detail)
    if ok then passed += 1 else
        failed += 1
        print(("FALHOU: %s%s"):format(name, detail ~= nil and "  -> " .. tostring(detail) or ""))
    end
end
print = realPrint
for m in pairs(W.mobs) do W.mobs[m] = nil; m:Destroy() end
LocalPlayer:SetAttribute("PlayerLevel", 2370)

local B = { killed = {}, chests = 0, order = {} }
local rewards, board = Instance.new("Folder"), Instance.new("Folder")
rewards.Name, rewards.Parent = "BossRewardChests", workspace
board.Name, board.Parent = "BossIndicators", workspace
local panels = {}
local function panel(name, title, drops, back)
    local part = newPart(name, Vector3.new(0, 500, 0), board)
    local gui, fr = Instance.new("BillboardGui"), Instance.new("Frame")
    gui.Name, gui.Parent = "Boss", part
    fr.Name, fr.Parent = "Frame", gui
    local text, timer, folder = Instance.new("TextLabel"), Instance.new("TextLabel"), Instance.new("Frame")
    text.Name, text.Text, text.Parent = "Title", title .. " spawns in...", fr
    timer.Name, timer.Text, timer.Visible, timer.Parent = "Timer", "20:00", true, fr
    folder.Name, folder.Parent = "Drops", fr
    for _, d in ipairs(drops or {}) do
        local f, l = Instance.new("Frame"), Instance.new("TextLabel")
        f.Name, f.Parent = d[1], folder
        l.Name, l.Text, l.Parent = "Chance", d[2] or "", f
    end
    local p = { part = part }
    function p.alive() text.Text, timer.Visible, p.born = title .. " is alive!", false, nil end
    function p.dead(seconds) text.Text, timer.Visible, p.born = title .. " spawns in...", true, SIM.time + seconds end
    p.dead(back or 1200)
    task.spawn(function()
        while part.Parent do
            if p.born then
                local left = math.max(0, math.ceil(p.born - SIM.time))
                timer.Text = left >= 60 and ("%d:%02d"):format(left // 60, left % 60) or left .. "s"
            end
            task.wait(0.5)
        end
    end)
    panels[name] = p
    return p
end
local function spawnBoss(kind, pos, hp, o)
    local m = W.spawnMob(kind, pos, hp)
    m:SetAttribute("Boss", o == nil or o.boss ~= false)
    m:SetAttribute("DisplayName", kind)
    m:SetAttribute("MobLevel", 2300)
    m:SetAttribute("EvadeHome", pos)
    W.mobs[m].o = o or {}
    return m
end
W.damage = function(m)
    local d = W.mobs[m]
    W.hits += 1
    if d.o.immune then return end
    d.hum.Health = math.max(0, d.hum.Health - 10)
    if d.hum.Health > 0 then return end
    W.mobs[m] = nil
    B.killed[d.kind] = (B.killed[d.kind] or 0) + 1
    table.insert(B.order, d.kind)
    local q = W.quest
    if q and q.kind == d.kind then
        q.cur += 1
        show()
        if q.cur >= q.max then W.last, W.quest = q, nil; task.delay(1, function() show(); banner.Visible = true end) end
    end
    if d.o.panel then panels[d.o.panel].dead(1200) end
    if d.o.form then
        task.delay(1.5, function() spawnBoss(d.o.form, d.home, 60, { panel = d.o.panel2, chest = true }) end)
    elseif d.o.chest then
        task.delay(1, function()
            local model = Instance.new("Model")
            model.Name, model.Parent = "BossChest_" .. string.gsub(d.kind, " ", "_"), rewards
            local p = Instance.new("ProximityPrompt")
            p.Name, p.ActionText, p.Parent = "BossChest", "Open", newPart("RootPart", d.home + Vector3.new(12, 0, 0), model)
        end)
    end
    task.delay(2, function() m:Destroy() end)
    if d.o.back then task.delay(d.o.back, function() spawnBoss(d.kind, d.home, d.hp, d.o) end) end
end
SIM.onPrompt = function(p)
    if p:IsDescendantOf(rewards) and (p.Parent.Position - root().Position).Magnitude <= 10 then
        p.Enabled = false
        B.chests += 1
        table.insert(B.order, "bau")
    end
end
local function dist(pos) return (root().Position - pos).Magnitude end
local function until_(limit, fn)
    local t = SIM.time
    while not fn() and SIM.time - t < limit do runSim(0.25) end
    return fn(), SIM.time - t
end
local function k(kind) return B.killed[kind] or 0 end

panel("Elf Leader", "Elf Leader", { { "Unknown Relic", "1% Unknown Relic" }, { "GrimoireTorn_Blade", "3% Torn Grimoire (Blade)" }, { "Dungeon Key", "50% Dungeon Key" } })
panel("Shadow Lord", "Shadow Lord", { { "Felis", "1.5% Felis" }, { "Torn Black Cloak", "1.5% Torn Black Cloak" } })
panel("Galebound Archon", "Galebound Archon", { { "Rose", "1% Rose" }, { "Drifter Ice Pants", "1.5% Drifter Ice Pants" } })
panel("Valil", "Valil, The Beast", { { "Ossian Relic", "1% Ossian Relic" }, { "Furtrim Crimson Vest", "1.5% Furtrim Crimson Vest" }, { "GrimoireTorn_Fire", "6% Torn Grimoire (Fire)" } })
panel("Demon Bone Boss", "Demon Bone Boss")
panel("Boar Boss", "Boar Boss", { { "Boar Hood", "2%" } }, 40)
local items, clothes, recipes = Instance.new("ModuleScript"), Instance.new("ModuleScript"), Instance.new("ModuleScript")
items.Name, clothes.Name, recipes.Name = "Items", "ArmorData", "ItemRecipes"
moduleData[items] = { ["Torn Black Cloak"] = { AccessoryType = "Back", Rarity = "Mythic", Stats = { Damage = 7 } }, Rose = { AccessoryType = "Hat", Stats = { Magic = 90 } },
    ["Ossian Relic"] = { Type = "Material", NonEquippable = true, Rarity = "Mythic", Damage = 50 }, ["Unknown Relic"] = { Type = "Material", NonEquippable = true } }
moduleData[clothes] = { Felis = { HealthRegen = 48, Mana = 190 }, ["Drifter Ice Pants"] = { Damage = 1, Health = 260 }, ["Furtrim Crimson Vest"] = { Damage = 3, Health = 160, Strength = 35 } }
moduleData[recipes] = { GrimoireTorn_Fire = { Key = "Fire", MagicIcon = "rbxassetid://96676941555314" }, GrimoireTorn_Blade = { Key = "Blade", MagicIcon = "rbxassetid://94744051253919" }, Rose = { Chance = 1 } }

-- a mochila: Amount e HotbarSlot MEDIDOS; Name, o atributo de equipado e o de raca sao inventados
moduleData[items]["Thief Mask"] = { AccessoryType = "Hat", Rarity = "Mythic", SellValue = 150, Stats = { Damage = 6 } }
moduleData[items]["Iron Ore"] = { Type = "Material", Rarity = "Common" }
local function pack(v)
    local function esc(x) return (string.gsub(x, "[\\:|;=]", "\\%0")) end
    if type(v) ~= "table" then return (type(v) == "number" and "N:" or type(v) == "boolean" and "B:" or "S:") .. tostring(v) end
    local out = {}
    if #v > 0 then
        for _, x in ipairs(v) do table.insert(out, esc(pack(x))) end
        return "A:" .. table.concat(out, "|")
    end
    for k, x in pairs(v) do table.insert(out, esc(pack(k)) .. "=" .. esc(pack(x))) end
    return "T:" .. table.concat(out, ";")
end
LocalPlayer:SetAttribute("Inventory", pack({ { Name = "Iron Ore", Amount = 825, HotbarSlot = 4 }, { Name = "Rose", Amount = 1 }, { Name = "Torn Black Cloak", Amount = 1, Level = 3 },
    { Name = "Furtrim Crimson Vest", Amount = 2 }, { Name = "Mystery Thing", Amount = 1 } }))
LocalPlayer:SetAttribute("EquippedAccessories", pack({ Hat = "Thief Mask" }))
LocalPlayer:SetAttribute("Race", "Elf")
LocalPlayer:SetAttribute("RaceSpins", 12)

SCRIPT()
runSim(4)
local H = genv.__GrimoiresHub
local T, C, S = H._test, H.Config, H.State
local U, Hunt = T.UI, T.Hunt
local function press(b) b.MouseButton1Click:Fire(); runSim(0.4) end
local function rowOf(name) for i, r in ipairs(Hunt.list) do if r.name == name then return U.controls["world/" .. i] end end end
local function on() local out = {}; for _, r in ipairs(Hunt.list) do if r.on then table.insert(out, r.name) end end; return table.concat(out, ", ") end
local function texts(b) local out = {}; for _, d in ipairs(b:GetDescendants()) do if d:IsA("TextLabel") then table.insert(out, d.Text) end end; return table.concat(out, " / ") end

-- 1) lista, drops e marcados
check("ja vem marcado so quem dropa algo util", on() == "Elf Leader, Galebound Archon, Shadow Lord", on())
check("pelo dano ou pela magia nas tabelas do jogo", Hunt.rows["Shadow Lord"].why[1] == "Torn Black Cloak: +7 de dano" and Hunt.rows["Galebound Archon"].why[1] == "Rose: +90 de magia", table.concat(Hunt.rows["Shadow Lord"].why, ", "))
check("icone, material e roupa fraca nao contam", #Hunt.rows["Valil"].why == 0 and #Hunt.rows["Galebound Archon"].why == 1 and #Hunt.rows["Elf Leader"].why == 1,
    table.concat(Hunt.rows["Valil"].why, ", ") .. " | " .. table.concat(Hunt.rows["Elf Leader"].why, ", "))
check("boss comum fica fora da lista", Hunt.rows["Boar Boss"] == nil)
check("os drops aparecem ao lado de cada boss", string.find(texts(rowOf("Elf Leader")), "50% Dungeon Key (abre a Mana Dungeon)  ·  1% Unknown Relic", 1, true) ~= nil and string.find(texts(rowOf("Demon Bone Boss")), "drops ainda não lidos", 1, true) ~= nil,
    texts(rowOf("Elf Leader")) .. " | " .. texts(rowOf("Demon Bone Boss")))
check("e o tempo que falta", string.find(texts(rowOf("Valil")), "19m", 1, true) ~= nil, texts(rowOf("Valil")))
check("de onde veio: jogo ou wiki", Hunt.rows["Elf Leader"].from == "jogo" and #Hunt.rows["Demon Bone Boss"].items == 0, Hunt.rows["Elf Leader"].from)

-- 2) nenhum vivo: faz a missao atual
local BANDITS = Vector3.new(80, 3, 20)
for i = 1, 5 do spawnBoss("Bandit", BANDITS + Vector3.new(i * 6, 0, 0), 20, { boss = false, back = 5 }) end
W.setQuest("Bandit", "Bandits", 500)
runSim(1)
press(U.controls["Caçar world boss"])
check("botao liga o modo e o farm", S.farming and C.Farm.Mode == "World" and U.controls["Caçar world boss"].Text == "PARAR", C.Farm.Mode)
local ok = until_(40, function() return k("Bandit") >= 3 end)
check("nenhum vivo: faz a missao", ok, S.status .. " " .. tostring(S.hint))

-- 3) um nasce longe: larga a missao, mata, abre o bau
local gale = Vector3.new(2600, 3, 300)
panels["Galebound Archon"].alive()
spawnBoss("Galebound Archon", gale, 150, { chest = true, panel = "Galebound Archon" })
ok = until_(90, function() return k("Galebound Archon") >= 1 end)
check("nasceu: vai nele e mata", ok, S.status .. " " .. tostring(S.hint))
ok = until_(15, function() return B.chests >= 1 end)
check("abre o bau dele", ok, S.status)
local n = k("Bandit")
ok = until_(90, function() return k("Bandit") > n + 1 end)
check("e volta para a missao", ok, S.status .. " " .. tostring(S.hint))

-- 4) dois vivos: o mais perto primeiro, depois o outro; o Elf Leader vira o Hollow King
B.order = {}
local elf, shadow = Vector3.new(900, 3, -200), Vector3.new(2000, 3, -900)
panels["Elf Leader"].alive()
panels["Shadow Lord"].alive()
spawnBoss("Elf Leader", elf, 80, { form = "Hollow King", panel = "Elf Leader" })
spawnBoss("Shadow Lord", shadow, 80, { chest = true, panel = "Shadow Lord" })
ok = until_(200, function() return k("Shadow Lord") >= 1 and B.chests >= 3 end)
local order = {}
for _, x in ipairs(B.order) do if x ~= "Bandit" then table.insert(order, x) end end
check("Elf Leader, Hollow King, bau, e o proximo", ok and table.concat(order, ", ") == "Elf Leader, Hollow King, bau, Shadow Lord, bau", table.concat(order, ", ") .. " | " .. S.status)

-- 5) nao marcado nao interessa; marcar na tela muda
n = k("Bandit")
until_(90, function() return k("Bandit") > n end)
panels["Valil"].alive()
spawnBoss("Valil, The Beast", Vector3.new(700, 3, 500), 60, { chest = true, panel = "Valil" })
runSim(12)
check("desmarcado: continua na missao", k("Valil, The Beast") == 0, S.status)
press(rowOf("Valil"))
check("a marca fica salva", C.Farm.World["Valil"] == true and Hunt.rows["Valil"].on)
ok = until_(60, function() return k("Valil, The Beast") >= 1 end)
check("marcado: vai nele", ok, S.status)
until_(15, function() return S.bossKill == nil and S.bossFight == nil end)
press(rowOf("Valil"))
check("e desmarca", C.Farm.World["Valil"] == false and not Hunt.rows["Valil"].on)

-- 6) o tempo do painel: sai da missao a tempo de chegar junto
n = k("Bandit")
until_(90, function() return k("Bandit") > n end)
local bornAt = SIM.time + 100
panels["Galebound Archon"].dead(100)
task.delay(100, function() panels["Galebound Archon"].alive(); spawnBoss("Galebound Archon", gale, 60, { chest = true, panel = "Galebound Archon" }) end)
runSim(20)
check("falta muito: fica na missao", dist(BANDITS) < 200, S.status)
until_(100, function() return dist(gale) < 80 end)
local early = bornAt - SIM.time
check("chega pouco antes de ele nascer", early > 0 and early < 40, early)
ok = until_(60, function() return k("Galebound Archon") >= 2 end)
check("e luta assim que ele nasce", ok and SIM.time - bornAt < 25, SIM.time - bornAt)
until_(15, function() return S.bossKill == nil and S.bossFight == nil end)

-- 7) painel diz vivo, mas la nao tem ninguem: desiste dele por um tempo
panels["Galebound Archon"].alive()
ok = until_(60, function() return (Hunt.bad["Galebound Archon"] or -99) > SIM.time end)
n = k("Bandit")
check("painel errado: volta para a missao", ok and until_(90, function() return k("Bandit") > n end), S.status)
panels["Galebound Archon"].dead(1200)

panels["Galebound Archon"].dead(3)
until_(40, function() return dist(gale) < 60 end)
n = k("Bandit")
ok = until_(130, function() return k("Bandit") > n end)
check("o tempo zera e ele nao nasce: volta para a missao", ok, S.status)
panels["Galebound Archon"].dead(1200)

-- 8) morre duas vezes para o mesmo: deixa ele por 15 minutos
Hunt.bad = {}
T.Park.bad["Shadow Lord"] = SIM.time + 900
panels["Shadow Lord"].alive()
local strong = spawnBoss("Shadow Lord", shadow, 1e6, { panel = "Shadow Lord" })
n = k("Bandit")
ok = until_(40, function() return k("Bandit") > n + 1 end)
check("boss que matou duas vezes espera", ok and dist(shadow) > 1000 and (Hunt.rest["Shadow Lord"] or 0) > SIM.time + 600, S.status)
W.mobs[strong] = nil
strong:Destroy()
panels["Shadow Lord"].dead(1200)

-- 9) sem a missao na espera: vai para o lugar do proximo
C.Farm.WorldFill = false
Hunt.rest = {}
panels["Elf Leader"].dead(300)
ok = until_(60, function() return dist(elf) < 60 end)
check("sem missao: espera no lugar do proximo", ok and string.find(S.status, "Elf Leader nasce em", 1, true) ~= nil, S.status)
n = k("Bandit")
runSim(10)
check("e nao mata mais nada", k("Bandit") == n and dist(elf) < 60, S.status)
for _, r in ipairs(Hunt.list) do if r.on then Hunt.toggle(r.name) end end
runSim(2)
check("nenhum marcado: avisa", string.find(tostring(S.hint), "Nenhum world boss marcado", 1, true) ~= nil, tostring(S.hint))

-- 10) relatorio, parar e trocar de modo
local rep = H.Report()
check("relatorio lista os drops", string.find(rep, "Shadow Lord", 1, true) ~= nil and string.find(rep, "1.5% Torn Black Cloak {AccessoryType=Back Damage=7 Rarity=Mythic}", 1, true) ~= nil and string.find(rep, "drops (jogo)", 1, true) ~= nil, string.sub(rep, 1, 200))
local bag = string.match(rep, "Seus itens:.-\nVoo") or ""
local function has(t) return string.find(bag, t, 1, true) ~= nil end
check("relatorio: os itens, quantos e o que cada um da", has("5 item(ns)") and has("Furtrim Crimson Vest x2 {Damage=3 Health=160 Strength=35}") and has("Torn Black Cloak {AccessoryType=Back Damage=7 Rarity=Mythic} Level=3")
    and has("Iron Ore x825") and has("Mystery Thing"), bag)
check("o equipado e o melhor de cada espaco, sem juntar atributos", has("Hat | equipado: Thief Mask {AccessoryType=Hat Damage=6 Rarity=Mythic} | mais Damage: Thief Mask (6) ja equipado ; mais Magic: Rose (90)")
    and has("Camisa | equipado: nao identificado | mais Damage: Furtrim Crimson Vest (3)"), bag)
check("raca aparece e giro nao", has("Race=Elf") and not has("RaceSpins"), bag)
LocalPlayer:SetAttribute("Inventory", "X:estranho")
check("mochila em outro formato: mostra o texto cru", string.find(H.Report(), "nao li a mochila: X:estranho", 1, true) ~= nil)
press(U.controls["Caçar world boss"])
check("botao para o farm", not S.farming and U.controls["Caçar world boss"].Text == "CAÇAR WORLD BOSS")
C.Farm.Mode = "Current"
n = k("Bandit")
T.Farm.set(true)
ok = until_(60, function() return k("Bandit") > n end)
check("no modo da missao nada muda", ok and S.world == nil, S.status)
T.Farm.set(false)

check("nenhum erro interno no relatorio", #S.faults == 0, S.faults[1] and S.faults[1].err)
S.unload()
runSim(1)
check("nenhum erro de script", #SIM.errors == 0 and #SIM.warns == 0, (SIM.errors[1] or SIM.warns[1]))

print(("%d de %d testes passaram"):format(passed, passed + failed))
if failed > 0 then error("testes falharam") end

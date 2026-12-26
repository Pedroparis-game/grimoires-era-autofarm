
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
panel("Galebound Archon", "Galebound Archon", { { "Gale Magic Stone", "1% Gale Magic Stone" }, { "Drifter Ice Pants", "1.5% Drifter Ice Pants" } })
panel("Valil", "Valil, The Beast", { { "Ossian Relic", "1% Ossian Relic" }, { "Furtrim Crimson Pants", "1.5% Furtrim Crimson Pants" }, { "Dark Boss Cape", "1.5% Dark Boss Cape" }, { "GrimoireTorn_Fire", "6% Torn Grimoire (Fire)" } })
panel("Demon Bone Boss", "Demon Bone Boss")
panel("Boar Boss", "Boar Boss", { { "Boar Hood", "2%" } }, 40)
local items, clothes, recipes = Instance.new("ModuleScript"), Instance.new("ModuleScript"), Instance.new("ModuleScript")
items.Name, clothes.Name, recipes.Name = "Items", "ArmorData", "ItemRecipes"
-- pecas e numeros do relatorio da v43
moduleData[items] = { ["Torn Black Cloak"] = { AccessoryType = "Back", Rarity = "Mythic", Stats = { Damage = 7, DamageMultiplier = 1.5, PvpDamage = 3.5, Strength = 150 } },
    ["Dark Boss Cape"] = { AccessoryType = "Back", Stats = { DamageMultiplier = 2, Magic = 95, SkillDamage = 7 } }, Cape = { AccessoryType = "Back", Rarity = "Epic", Stats = { Damage = 3.5, DamageMultiplier = 1.5 } },
    ["Leather Cape"] = { AccessoryType = "Back", Stats = { Damage = 4.5, Strength = 90 } }, ["Heraldic Lily Pendant"] = { AccessoryType = "Necklace", Stats = { Magic = 120 } },
    ["Drifter Ice Pants"] = { AccessoryType = "Pants", Stats = { Damage = 9, FlatDamage = 41, Magic = 230 } }, ["Furtrim Purple Pants"] = { AccessoryType = "Pants", Stats = { Damage = 9, FlatDamage = 69, Magic = 35, Strength = 185 } },
    ["Furtrim Crimson Pants"] = { AccessoryType = "Pants", Stats = { Damage = 9, FlatDamage = 55, Strength = 230 } }, Felis = { AccessoryType = "Necklace", Stats = { Mana = 190, HealthRegen = 48 } },
    ["Ossian Relic"] = { Type = "Material", NonEquippable = true, Rarity = "Mythic", Damage = 50 }, ["Unknown Relic"] = { Type = "Material", NonEquippable = true }, ["Iron Ore"] = { Type = "Material", Rarity = "Common" } }
moduleData[clothes] = { ["Drifter Ice Pants"] = { Damage = 1, Health = 260 }, ["Furtrim Crimson Pants"] = { Damage = 3, Health = 160, Strength = 30 }, ["Old Coat"] = { Damage = 2, Health = 90 } }
moduleData[recipes] = { GrimoireTorn_Fire = { Key = "Fire", MagicIcon = "rbxassetid://96676941555314" }, GrimoireTorn_Blade = { Key = "Blade", MagicIcon = "rbxassetid://94744051253919" } }

-- a mochila: Item, Amount e HotbarSlot MEDIDOS na v43; Equipped (vestido) e VanityEquipped (so aparencia), na v45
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
local function wear(extra)
    local list = { { Item = "Iron Ore", Amount = 825, HotbarSlot = 4 }, { Item = "Cape", Amount = 2, Equipped = true }, { Item = "Heraldic Lily Pendant", Amount = 1, Equipped = true },
        { Item = "Furtrim Purple Pants", Amount = 1, Equipped = true }, { Item = "Leather Cape", Amount = 2, Level = 3 }, { Item = "Old Coat", Amount = 1, VanityEquipped = true }, { Item = "Mystery Thing", Amount = 1 } }
    if extra then table.insert(list, extra) end
    LocalPlayer:SetAttribute("Inventory", pack(list))
end
wear()
LocalPlayer:SetAttribute("WeaponStat", "Strength")
LocalPlayer:SetAttribute("CurrentGrimoire", "EvolvedMagna")
LocalPlayer:SetAttribute("EquippedTitle", "Spirit Listener")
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
check("melhor do que ele usa, no mesmo espaco", Hunt.rows["Shadow Lord"].why[1] == "Torn Black Cloak: dano de 3.5 para 7" and Hunt.rows["Galebound Archon"].why[1] == "Drifter Ice Pants: magia de 35 para 230",
    table.concat(Hunt.rows["Shadow Lord"].why, ", ") .. " | " .. table.concat(Hunt.rows["Galebound Archon"].why, ", "))
check("icone, material, forca e troca nao marcam", #Hunt.rows["Valil"].why == 0 and #Hunt.rows["Elf Leader"].why == 1, table.concat(Hunt.rows["Valil"].why, ", ") .. " | " .. table.concat(Hunt.rows["Elf Leader"].why, ", "))
check("mas a troca aparece explicada", string.find(texts(rowOf("Valil")), "1.5% Dark Boss Cape (troca: magia de 0 para 95, mas dano de 3.5 para 0)", 1, true) ~= nil, texts(rowOf("Valil")))
wear({ Item = "Torn Black Cloak", Amount = 1 })
runSim(2.5)
check("ja tem a peca guardada: o boss dela desmarca", on() == "Elf Leader, Galebound Archon", on())
wear()
C.Combat.Slot = "1"
Hunt.worn = nil
runSim(2.5)
check("atacando com a arma, vale a forca", string.find(on(), "Valil", 1, true) ~= nil and Hunt.rows["Valil"].why[1] == "Furtrim Crimson Pants: força de 185 para 230", on() .. " | " .. table.concat(Hunt.rows["Valil"].why, ", "))
C.Combat.Slot = "2"
runSim(2.5)
check("e volta", on() == "Elf Leader, Galebound Archon, Shadow Lord", on())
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

-- 8b) boss que demora: fica nele enquanto a vida cai, seja de quem for o golpe. No relatorio da v45 o hub largou o Demon Bone Boss vivo depois de 300 s
Hunt.bad, Hunt.rest = {}, {}
local bone = Vector3.new(-1800, 3, 900)
if not Hunt.rows["Demon Bone Boss"].on then Hunt.toggle("Demon Bone Boss") end
panels["Demon Bone Boss"].alive()
local tank = spawnBoss("Demon Bone Boss", bone, 5000, { immune = true, panel = "Demon Bone Boss" })
until_(60, function() return dist(bone) < 20 end)
n = k("Bandit")
local bleed, rep = true, nil
task.spawn(function() while bleed and tank.Parent do task.wait(5); if bleed then W.mobs[tank].hum.Health -= 10 end end end)
runSim(330)
check("a vida dele cai devagar: nao larga nem depois de 300 s", dist(bone) < 60 and k("Bandit") == n, S.status .. " | " .. dist(bone))
bleed = false
local took
ok, took = until_(200, function() return Hunt.cur == nil end)
check("nao cai mais nada: larga em dois minutos e meio", ok and took > 100 and took < 170, tostring(took))
check("e diz por que", string.find(Hunt.line(), "Demon Bone Boss está vivo, mas não perdeu vida em 2m30. Volto nele em", 1, true) ~= nil and Hunt.line() == Hunt.waiting(), Hunt.line())
ok = until_(80, function() return k("Bandit") > n end)
check("faz a missao nesse tempo", ok and Hunt.cur == nil, S.status)
W.mobs[tank].hum.Health -= 10
ok, took = until_(20, function() return Hunt.cur == "Demon Bone Boss" end)
check("alguem tirou vida dele: volta na hora", ok and took < 5, tostring(took))
W.mobs[tank].o.immune = nil
W.mobs[tank].hum.Health = 600
ok = until_(120, function() return k("Demon Bone Boss") == 1 end)
check("e mata", ok, S.status)
local fight = string.match(H.Report(), "luta: (Demon Bone Boss: [^\n]+)") or ""
check("relatorio: a ficha da luta que demorou", string.find(fight, "baixou %d+ vez%(es%)") ~= nil and string.find(fight, "no alcance %d+ s, fora") ~= nil and string.find(fight, "posicoes ") ~= nil, fight)

-- dois com o mesmo nome, e o mais perto nao apanha: tenta o outro
panels["Demon Bone Boss"].alive()
local fake = spawnBoss("Demon Bone Boss", bone, 5000, { immune = true })
spawnBoss("Demon Bone Boss", bone + Vector3.new(-90, 0, 0), 100, { panel = "Demon Bone Boss" })
n = k("Bandit")
ok, took = until_(130, function() return k("Demon Bone Boss") == 2 end)
check("o primeiro nao apanha: vai no outro do mesmo nome", ok and k("Bandit") <= n + 2, tostring(took) .. " | " .. S.status)
W.mobs[fake] = nil
fake:Destroy()

-- 8c) o Demon Bone Boss: as maos caem no chao, cada uma com um aviso, e desde a v55 o hub nunca vai nelas, a pedido do Pedro; so nos cristais com a placa "CRISTAL"
-- do print dele, e depois no corpo. Inventado: medidas, tempos, o texto do aviso da mao e que sem os cristais a bolha cai
local Shell = T.Shell
check("nomes: o que e cristal", Shell.kind("CRISTAL") == 1 and Shell.kind("Soul Crystals") == 1 and Shell.named({ Name = "SoulCrystal_2" }) == 1 and Shell.named({ Name = "Thing" }) == nil and Shell.kind("HIT THE HAND!") == nil and Shell.kind("Bata na mão!") == nil
    and Shell.kind("1% Crystalized Blood") == nil and Shell.kind("Beast Tamer") == nil)
local limb = T.World.limb
check("nomes: o que e mao ou braco", limb("LeftHand") and limb("BoneHand_L") and limb("bonehand") and limb("Mão") and limb("Right Arm") and limb("LeftUpperArm") and limb("Arm_R") and limb("Fist1")
    and not limb("Handle") and not limb("Armor") and not limb("Demon Bone Boss") and not limb("Head") and not limb("Charm") and not limb("Crystal"))
local gems, G = {}, { broken = 0, gem = 0, hand = 0, order = {}, wasted = 0, falls = 0 }
local function gem(pos)
    local part = newPart("Part", pos, workspace)
    local gui, l, bar = Instance.new("BillboardGui"), Instance.new("TextLabel"), Instance.new("Frame")
    l.Text, l.Parent, bar.Size, bar.Parent, gui.Parent = "CRISTAL", gui, UDim2.new(1, 0, 0, 6), gui, part
    table.insert(gems, { part = part, bar = bar, hp = 60 })
end
local function ring() for _, o in ipairs({ { 45, 45 }, { -45, 45 }, { 45, -45 }, { -45, -45 } }) do gem(bone + Vector3.new(o[1], 8, o[2])) end end
local giant, hands
local swing = W.damage
W.damage = function(m)
    if m == giant and (G.open == false or G.open == nil and #gems > 0) then G.wasted += 1; return end
    if m == giant then G.hit = G.hit or SIM.time end
    swing(m)
end
local function strike(center)
    for i, g in ipairs(gems) do
        if (g.part.Position - center).Magnitude < 5 then
            G.gem += 1
            if G.hard then return true end
            g.hp -= 10
            g.bar.Size = UDim2.new(math.max(g.hp, 0) / 60, 0, 0, 6)
            G.first = G.first or SIM.time
            if g.hp <= 0 then g.part:Destroy(); table.remove(gems, i); G.broken += 1 end
            if G.lift and #gems == 0 then G.open, G.opened, G.hit = true, SIM.time, nil end
            return true
        end
    end
    for _, h in ipairs(hands or {}) do
        if h.down and (h.part.Position - center).Magnitude < 6 then G.hand += 1; return true end
    end
end
W.onAttack = function()
    if W.lastHit and SIM.time - W.lastHit < 0.2 then return end
    local me = root()
    if strike(me.Position + me.CFrame.LookVector * 4) then W.lastHit = SIM.time else W.swing() end
end
-- o gigante: corpo no alto, cabeca e duas maos; both: as duas caem juntas e sem aviso
local function colossus(hp, both)
    giant = spawnBoss("Demon Bone Boss", bone + Vector3.new(0, 14, 0), hp, { panel = "Demon Bone Boss" })
    if not G.bald then newPart("Head", bone + Vector3.new(0, 30, 0), giant) end
    newPart("Feet", bone, giant)
    G.open, hands = false, {}
    for i, name in ipairs({ "LeftHand", "RightHand" }) do
        local x = i == 1 and 24 or -24
        local h = { name = name, part = newPart(name, bone + Vector3.new(x, 26, 10), giant) }
        function h.fall()
            h.down = true
            h.part.CFrame = CFrame.new(bone + Vector3.new(x, 1, 10))
            if not both then
                local gui, l = Instance.new("BillboardGui"), Instance.new("TextLabel")
                l.Text, l.Parent, gui.Parent, h.gui = "HIT THE HAND!", gui, h.part, gui
            end
        end
        hands[i] = h
    end
    local me, mine = giant, hands
    task.delay(4, function() mine[1].fall(); if both then mine[2].fall() end end)
    task.spawn(function() -- o hub nunca pode seguir uma mao
        while giant == me and me.Parent do
            local on = T.Move.follow
            if on and limb(on.Name) then G.chased = on.Name end
            for _, h in ipairs(mine) do if h.down then G.near = math.min(G.near or 1e9, (root().Position - h.part.Position).Magnitude) end end
            task.wait()
        end
    end)
end
local function finish()
    local n = k("Demon Bone Boss") + 1
    local ok, took = until_(240, function() return k("Demon Bone Boss") == n end)
    return ok, took, ("%s | golpes na bolha %d, nas maos %d, em cristal %d | seguiu %s, mao mais perto %.0f | %s"):format(tostring(took), G.wasted, G.hand, G.gem, tostring(G.chased), G.near or -1, S.status)
end
panels["Demon Bone Boss"].alive()
G.lift = true -- sem os cristais a bolha cai
ring()
colossus(700)
n = k("Bandit")
local say
ok, took, say = finish()
local function clean() return G.hand == 0 and G.chased == nil and (G.near or 99) > 8 end -- passa perto a caminho dos cristais
check("quebra os cristais e mata, sem ir em mao nenhuma", ok and G.broken == 4 and G.hit - G.opened < 6 and clean(), say)
check("sem ir para a missao", k("Bandit") == n, say)
rep = H.Report()
check("relatorio: os cristais que quebrou, e nada de mao", string.find(rep, "protecao: [^\n]*'CRISTAL' quebrou") ~= nil and string.find(rep, "'HIT THE HAND!' ", 1, true) == nil, string.match(rep, "protecao[^\n]+"))
-- sem cristal de pe e com as duas maos no chao: fica no corpo. bald: sem peca "Head", a mais alta do modelo e uma mao, que depois cai
G.wasted, G.bald = 0, true
panels["Demon Bone Boss"].alive()
colossus(300, true)
until_(60, function() return dist(bone) < 60 end)
runSim(45)
check("so as maos no chao: continua batendo no corpo", G.wasted > 40 and clean() and Hunt.cur == "Demon Bone Boss", ("golpes na bolha %d, nas maos %d, seguiu %s, mao mais perto %.0f | %s"):format(G.wasted, G.hand, tostring(G.chased), G.near or -1, S.status))
G.open = true
ok, took, say = finish()
check("e mata assim que ele perde vida", ok and took < 60 and clean(), say)
G.bald = nil
-- os cristais de pe nao quebram agora: vai no corpo, e volta neles mais tarde
G.wasted, G.gem, G.broken, G.hard = 0, 0, 0, true
panels["Demon Bone Boss"].alive()
ring()
colossus(300, true)
ok, took = until_(60, function() return G.wasted > 5 and G.gem > 0 end)
check("cristal que nao perde a barra: larga e bate no corpo", ok and clean(), took .. " | cristal " .. G.gem .. " | corpo " .. G.wasted)
G.hard = nil
ok, took, say = finish()
check("tenta os cristais de novo, quebra e mata", ok and G.broken == 4 and clean(), say)
-- a mao como peca principal, e a mao como um mob a parte
local torso, fake = newPart("Rib", bone, workspace), Instance.new("Model")
torso.Parent = nil
newPart("LeftHand", bone, fake)
torso.Size, torso.Parent = Vector3.new(9, 9, 9), fake
check("peca principal: nunca a mao", T.World.rootOf(fake) == torso, tostring(T.World.rootOf(fake)))
fake:Destroy()
local paw = spawnBoss("Demon Bone Hand", bone, 100, {})
local seen = false
for _, m in ipairs(T.World.hostiles(bone, 100)) do seen = seen or m.model == paw end
for _, m in ipairs(T.Foe.around(bone, 100)) do seen = seen or m.model == paw end
check("mao feita como mob: nao e alvo nem revida nela", not seen and #T.World.mobs({ "Demon Bone Hand" }, bone, 100) == 0)
W.mobs[paw] = nil
paw:Destroy()
G.lift = nil

-- 8d) relatado em 26/12/2026: as vezes o jogo pede na tela para quebrar os cristais, e ai a bolha so cai sem eles. Inventado: o texto e quanto tempo ele fica
check("o aviso do print dele", Shell.ask("Quebre os cristais da alma • 0/4", true) == 1 and Shell.ask("Break the Soul Crystals • 3/4", true) == 1 and Shell.ask("Quebre os cristais da alma • 4/4", true) == nil)
check("pedido na tela: cristal ou nada", Shell.ask("Break the Soul Crystals", true) == 1 and Shell.ask("DESTRUA OS CRISTAIS PARA QUEBRAR O ESCUDO!", true) == 1 and Shell.ask("Crystals: 1/4", true) == 1
    and Shell.ask("The hands are up! Break the crystals", true) == 1 and Shell.ask("The crystals are gone, hit the hand!", true) == nil and Shell.ask("Bata na mão!", true) == nil
    and Shell.ask("CRISTAL") == nil and Shell.ask("Fire Crystal", true) == nil and Shell.ask("1% Crystalized Blood", true) == nil and Shell.ask("Defeat Demon Bone Boss 0/1", true) == nil)
local function notice(text, seconds)
    local l = ui("TextLabel", hud, text, true)
    if seconds then task.delay(seconds, function() l:Destroy() end) end
    return l
end
local function plead(hp, text, seconds, wait, locked) -- locked: antes do pedido os cristais nao quebram
    for _, g in ipairs(gems) do g.part:Destroy() end
    gems = {}
    G.hand, G.gem, G.broken, G.wasted, G.first, G.asked, G.near = 0, 0, 0, 0, nil, nil, nil
    panels["Demon Bone Boss"].alive()
    ring()
    colossus(hp, true)
    local me = giant
    G.open, G.hard = false, locked
    G.lift = true -- so os cristais derrubam a bolha
    task.spawn(function()
        repeat task.wait() until dist(bone) < 60 or giant ~= me
        task.wait(wait)
        G.asked, G.label, G.before, G.hard = SIM.time, notice(text, seconds), G.wasted, nil
    end)
end
plead(300, "Quebre os cristais da alma • 0/4", nil, 1)
ok, took = until_(60, function() return G.first ~= nil end)
check("pediu os cristais: vai neles na hora", ok and G.first - G.asked < 5, ("%s s depois | %s"):format(tostring(G.first and G.first - G.asked), S.status))
ok, took, say = finish()
G.label:Destroy()
check("quebra os quatro, bate no corpo e mata", ok and G.broken == 4 and G.opened ~= nil and G.hit - G.opened < 6, say .. " | " .. tostring(G.hit and G.hit - G.opened))
check("sem ir em mao nenhuma", clean(), say)
plead(300, "<b>Destrua os <font color=\"#ff0000\">cristais</font></b> para quebrar o escudo", 2, 24, true)
ok, took, say = finish()
check("ja batia no corpo e o aviso so ficou 2 s: larga e quebra os quatro", ok and G.before > 0 and G.first - G.asked < 5 and G.broken == 4 and clean(), say .. " | " .. tostring(G.first and G.first - G.asked))
rep = H.Report()
check("relatorio: o aviso e o pedido", string.find(rep, "aviso na tela: 'Destrua os cristais para quebrar o escudo' em GameUI.", 1, true) ~= nil and string.find(rep, "pedido: cristal", 1, true) ~= nil
    and string.find(rep, "textos novos na tela nessas lutas: [^\n]*Quebre os cristais da alma • 0/4[^\n]*Destrua os cristais") ~= nil, string.match(rep, "protecao.-\nMortes"))
-- pede cristal e, no meio, pede a mao: ignora
plead(300, "Break the crystals", 3, 1)
until_(60, function() return G.gem > 0 end)
notice("HIT THE HAND!", 3)
ok, took, say = finish()
check("aviso para bater na mao no meio: ignora e quebra os quatro", ok and G.broken == 4 and clean(), say)
-- print dele: "indo ate Demon Bone Boss" com o personagem ja encostado no corpo. Inventado: a bolha segura quem chega perto do centro, e o aviso ja esta la
root().CFrame = CFrame.new(Vector3.new(0, 3, 0))
methods.GetExtentsSize = function(self) return self == giant and Vector3.new(60, 40, 50) or nil end
plead(300, "Quebre os cristais da alma • 0/4", nil, 0)
task.spawn(function()
    local me = giant
    while giant == me and me.Parent and not G.open do
        local center, at = bone + Vector3.new(0, 14, 0), root().Position
        if (at - center).Magnitude < 24 then root().CFrame = CFrame.new(center + (at - center).Unit * 24) end
        task.wait()
    end
end)
n = k("Bandit")
ok, took, say = finish()
G.label:Destroy()
methods.GetExtentsSize = nil
check("encostou no corpo do gigante: comeca a luta e obedece ao aviso", ok and G.broken == 4 and G.first - G.asked < 6 and k("Bandit") <= n + 1, say .. " | " .. tostring(G.first and G.first - G.asked) .. " | bandidos " .. k("Bandit") - n)
G.lift = nil
for _, g in ipairs(gems) do g.part:Destroy() end
gems = {}
for _, o in ipairs({ { 45, 45 }, { -45, 45 }, { 45, -45 }, { -45, -45 } }) do gem(bone + Vector3.new(o[1], 8, o[2])) end
G.broken = 0

-- bater nas maos nao adianta e a tela nao pede nada
panels["Demon Bone Boss"].alive()
hands, G.open = nil, nil
giant = spawnBoss("Demon Bone Boss", bone, 200, { panel = "Demon Bone Boss" })
newPart("LeftHand", bone + Vector3.new(10, 0, 0), giant)
ok, took, say = finish()
check("so os cristais protegem, e sem aviso nenhum: vai neles primeiro", ok and G.broken == 4 and took < 60, say)

-- objeto sem nome que ajude, mas com vida
methods.GetPartBoundsInRadius = function(self, pos, r)
    local out = {}
    for _, d in ipairs(self:GetDescendants()) do if d:IsA("BasePart") and (d.Position - pos).Magnitude <= r then table.insert(out, d) end end
    return out
end
panels["Demon Bone Boss"].alive()
local seal = Instance.new("Model")
seal.Name, seal.Parent = "SoulCrystal2", workspace
local odd = Instance.new("Model") -- objeto com vida que nao diz que e cristal: pode ser a mao
odd.Name, odd.Parent = "Thing", workspace
odd:SetAttribute("Health", 50)
local lump = newPart("Lump", bone + Vector3.new(0, 4, 20), odd)
G.lump = nil
task.spawn(function() while lump.Parent do if T.Move.follow == lump then G.lump = true end task.wait() end end)
seal:SetAttribute("Health", 50)
gems = { { part = newPart("Core", bone + Vector3.new(0, 4, 50), seal), bar = {}, hp = 50 } }
giant = spawnBoss("Demon Bone Boss", bone, 200, { panel = "Demon Bone Boss" })
ok, took, say = finish()
check("cristal sem placa: acha pelo nome do objeto, e nao vai no que nao diz o que e", ok and #gems == 0 and G.lump == nil, say)
odd:Destroy()

-- nada adianta: larga e diz por que
G.hard = true
for _, p in pairs(panels) do p.dead(1200) end
panels["Demon Bone Boss"].alive()
ring()
giant = spawnBoss("Demon Bone Boss", bone, 200, { panel = "Demon Bone Boss" })
newPart("LeftHand", bone + Vector3.new(10, 0, 0), giant)
until_(60, function() return Hunt.cur == "Demon Bone Boss" and dist(bone) < 60 end)
ok, took = until_(260, function() return Hunt.cur == nil end)
check("nada adianta: larga e diz por que", ok and string.find(Hunt.line(), "mas bati nos cristais e ele não perdeu vida. Volto nele em", 1, true) ~= nil, tostring(took) .. " | " .. Hunt.line())
for _, g in ipairs(gems) do g.part:Destroy() end
gems = {}
W.mobs[giant] = nil
giant:Destroy()
W.onAttack, W.damage = nil, swing
Hunt.toggle("Demon Bone Boss")
Hunt.bad = {}
for _, p in pairs(panels) do p.dead(1200) end

-- 9) sem a missao na espera: vai para o lugar do proximo
C.Farm.WorldFill = false
Hunt.rest = {}
panels["Elf Leader"].dead(300)
ok = until_(60, function() return dist(elf) < 60 and string.find(S.status, "Elf Leader nasce em", 1, true) ~= nil end) -- pode passar por ali a caminho da missao
check("sem missao: espera no lugar do proximo", ok and string.find(S.status, "Elf Leader nasce em", 1, true) ~= nil, S.status)
n = k("Bandit")
runSim(10)
check("e nao mata mais nada", k("Bandit") == n and dist(elf) < 60, S.status)
for _, r in ipairs(Hunt.list) do if r.on then Hunt.toggle(r.name) end end
runSim(2)
check("nenhum marcado: avisa", string.find(tostring(S.hint), "Nenhum world boss marcado", 1, true) ~= nil, tostring(S.hint))

-- 10) relatorio, parar e trocar de modo
Hunt.toggle("Shadow Lord")
rep = H.Report()
check("relatorio lista os drops", string.find(rep, "Shadow Lord", 1, true) ~= nil and string.find(rep, "1.5% Torn Black Cloak {Back Damage=7 DamageMultiplier=1.5 Strength=150} [melhor: dano de 3.5 para 7]", 1, true) ~= nil and string.find(rep, "drops (jogo)", 1, true) ~= nil, string.sub(rep, 1, 200))
local bag = string.match(rep, "Seus itens:.-\nVoo") or ""
local function has(t) return string.find(bag, t, 1, true) ~= nil end
check("relatorio: os itens, quantos e o que cada um da", has("7 item(ns)") and has("[Equipped=true] Cape x2 {Back Damage=3.5 DamageMultiplier=1.5}") and has("Leather Cape x2 {Back Damage=4.5 Strength=90} Level=3")
    and has("Old Coat {Shirt Damage=2 Health=90}") and has("Iron Ore x825") and has("Mystery Thing"), bag)
check("o equipado e o melhor de cada espaco, sem juntar atributos", has("Back | equipado: Cape | Damage: Leather Cape (4.5) ; DamageMultiplier: o equipado (1.5)") and has("Shirt | equipado: nada | Damage: Old Coat (2)"), bag)
check("numeros so da tabela com Stats, e a outra a parte", T.Hunt.stats[T.Logic.key("Furtrim Crimson Pants")].text == "Pants Damage=9 FlatDamage=55 Strength=230" and T.Hunt.stats[T.Logic.key("Furtrim Crimson Pants")].other == "Damage=3 Health=160 Strength=30",
    tostring(T.Hunt.stats[T.Logic.key("Furtrim Crimson Pants")].other))
check("raca e grimorio aparecem; giro e titulo nao", has("Race=Elf") and has("CurrentGrimoire=EvolvedMagna") and not has("RaceSpins") and not has("Title"), bag)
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

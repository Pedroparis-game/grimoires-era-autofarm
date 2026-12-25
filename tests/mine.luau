---------------- testes do modo Minerar ----------------
-- MEDIDO: os nomes dos minerios na mochila (Coal, Copper Ore, Ruby Ore, Esmerald Ore...), Item/Amount/HotbarSlot e os atributos MiningOresMined e MiningExp do
-- jogador; e, no relatorio da v45, a jazida: Workspace.OpenWorld.Ores.OreSpot com MiningOre=Silver, MiningActive=true, MiningHealth, MiningMaxHealth e Health=170.
-- Da wiki: "Iron Deposit" e a picareta. O resto e inventado: o que muda quando a jazida quebra, como a picareta vai para a mao, por onde o golpe chega, tempos e
-- distancias.
local passed, failed = 0, 0
local function check(name, ok, detail)
    if ok then passed += 1 else
        failed += 1
        print(("FALHOU: %s%s"):format(name, detail ~= nil and "  -> " .. tostring(detail) or ""))
    end
end
print = realPrint
for m in pairs(W.mobs) do W.mobs[m] = nil; m:Destroy() end
LocalPlayer:SetAttribute("PlayerLevel", 3038)
LocalPlayer:SetAttribute("MiningOresMined", 0)
LocalPlayer:SetAttribute("MiningExp", 0)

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
local bag = { { Item = "Health Potion", Amount = 999, HotbarSlot = 4 }, { Item = "Gold Ore", Amount = 3 }, { Item = "Silver Ore", Amount = 17 }, { Item = "Mana Potion", Amount = 9 } }
local function save() LocalPlayer:SetAttribute("Inventory", pack(bag)) end
save()
local items = Instance.new("ModuleScript")
items.Name = "Items"
moduleData[items] = { ["Gold Ore"] = { Type = "Material", Rarity = "Rare" }, ["Silver Ore"] = { Type = "Material", Rarity = "Uncommon" } }

local G = { dug = {}, order = {}, wrong = 0, air = 0, need = "ataque", potion = 0 }
local function dug(k) return G.dug[k] or 0 end
local field = Instance.new("Folder")
field.Name = "Ores"
local openWorld = Instance.new("Folder")
openWorld.Name, openWorld.Parent, field.Parent = "OpenWorld", workspace, openWorld
-- jazida: Model com o nome, uma pedra dentro e vida num atributo; back: segundos ate voltar; far: so existe com o jogador perto (mapa aos pedacos)
local veins = {}
local function vein(name, kind, pos, o)
    o = o or {}
    local v = { name = name, kind = kind, pos = pos, o = o, hp = o.hp or 40 }
    local function set(m, hp, active) for k, x in pairs({ Health = hp, MiningHealth = hp, MiningMaxHealth = v.hp, MiningActive = active, MiningOre = kind }) do m:SetAttribute(k, x) end end
    function v.show()
        if v.body then set(v.body, v.hp, true); v.model, v.left = v.body, v.hp; return end
        local m = Instance.new("Model")
        m.Name = name
        newPart("Rock", pos, m).Anchored = true
        if name == "OreSpot" then set(m, v.hp, true); v.body = m elseif not o.plain then m:SetAttribute("Health", v.hp) end
        m.Parent = o.parent or field
        v.model, v.left = m, v.hp
    end
    function v.hide() if v.body then set(v.body, 0, false); v.model = nil elseif v.model then v.model:Destroy(); v.model = nil end end
    if not o.far then v.show() end
    table.insert(veins, v)
    return v
end
service("RunService").Heartbeat:Connect(function()
    if not root() then return end
    for _, v in ipairs(veins) do
        local ready = not v.gone and (not v.at or SIM.time >= v.at)
        if not v.o.far then if ready and not v.model then v.show() end
        else
            local near = (v.pos - root().Position).Magnitude < 300
            if near and ready and not v.model then v.show() elseif not near and v.model then v.hide() end
        end
    end
end)
local function holding() local c = LocalPlayer.Character; for _, x in ipairs(c and c:GetChildren() or {}) do if string.find(x.Name, " Pickaxe", 1, true) then return x end end end
local function strike(way)
    if way ~= G.need then return end
    if not holding() then G.air += 1; return end
    for _, v in ipairs(veins) do
        if v.model and (v.pos - root().Position).Magnitude < 8 then
            if v.o.hard then return end
            v.left -= 10
            if v.body then v.body:SetAttribute("MiningHealth", v.left) elseif not v.o.plain then v.model:SetAttribute("Health", v.left) end
            if v.left <= 0 then
                v.hide()
                v.at = SIM.time + (v.o.back or 1e9)
                G.dug[v.kind] = dug(v.kind) + 1
                table.insert(G.order, v.kind)
                LocalPlayer:SetAttribute("MiningOresMined", LocalPlayer:GetAttribute("MiningOresMined") + 1)
                LocalPlayer:SetAttribute("MiningExp", LocalPlayer:GetAttribute("MiningExp") + 5)
            end
            return
        end
    end
end
W.onAttack = function() if holding() then strike("ataque") else W.swing() end end
-- a picareta fica na barra, na tecla 3: a mesma tecla saca e guarda
local slotKey = "Three"
W.onKey = function(name)
    if name == "Four" then G.potion += 1 end
    local h = holding()
    if name == slotKey and G.has then
        W.wield(nil)
        if h then h:Destroy() else
            local p = Instance.new("Model")
            p.Name, p.Parent = "Wood Pickaxe", LocalPlayer.Character
        end
        return true
    end
    if (name == "One" or name == "Two") and h then if h:IsA("Tool") then h.Parent = backpack else h:Destroy() end end
end
local function until_(limit, fn)
    local t = SIM.time
    while not fn() and SIM.time - t < limit do runSim(0.25) end
    return fn(), SIM.time - t
end

vein("OreSpot", "Coal", Vector3.new(60, 3, 0))
vein("OreSpot", "Silver", Vector3.new(300, 3, 60))
vein("Iron Deposit", "Iron", Vector3.new(80, 3, 0))
vein("OreSpot", "Ruby", Vector3.new(400, 3, 0), { back = 30 })
vein("EsmeraldOre", "Esmerald", Vector3.new(500, 3, 40))
vein("Gold Deposit", "Gold", Vector3.new(560, 3, -40))
-- o que tem o nome e nao e jazida
local stall = Instance.new("Model")
stall.Name, stall.Parent = "Ruby Ore", workspace
local buy = Instance.new("ProximityPrompt")
buy.ActionText, buy.ObjectText, buy.Parent = "Buy", "Ruby Ore", newPart("Crate", Vector3.new(20, 3, 20), stall)
local golem = Instance.new("Model") -- a v45 tomou um golem e a palavra "Spot" por minerios
golem.Name, golem.Parent = "Ore Golem", field
golem:SetAttribute("Health", 500)
newPart("Body", Vector3.new(40, 3, 40), golem)
newPart("Diamond Floor", Vector3.new(30, 3, 30), workspace)
newPart("Forest Core", Vector3.new(35, 3, 30), workspace)

SCRIPT()
runSim(4)
local H = genv.__GrimoiresHub
local T, C, S = H._test, H.Config, H.State
local U, Mine = T.UI, T.Mine
local function press(b) b.MouseButton1Click:Fire(); runSim(0.4) end
local function rowOf(kind) for i, r in ipairs(Mine.rows) do if r.kind == kind then return U.controls["ore/" .. i] end end end
local function texts(b) local out = {}; for _, d in ipairs(b:GetDescendants()) do if d:IsA("TextLabel") then table.insert(out, d.Text) end end; return table.concat(out, " / ") end
local function on() local out = {}; for _, r in ipairs(Mine.rows) do if Mine.on(r.kind) then table.insert(out, r.kind) end end; return table.concat(out, ", ") end
local function say() return S.status .. " | " .. tostring(S.hint) .. " | " .. Mine.line() end

-- 1) o que vem marcado e o que conta como jazida
check("so os raros vem marcados", on() == "Diamond, Ruby, Esmerald, Mana, Gold", on())
T.Hunt.stats[T.Logic.key("Gold Ore")].rarity = "Uncommon"
check("se o jogo diz que nao e raro, desmarca", on() == "Diamond, Ruby, Esmerald, Mana", on())
T.Hunt.stats[T.Logic.key("Gold Ore")].rarity = "Rare"
local seen = {}
for _, n in ipairs(Mine.nodes) do seen[n.kind] = (seen[n.kind] or 0) + 1 end
check("reconhece as jazidas, sem a banca nem o piso", #Mine.nodes == 6 and seen.Silver == 1 and seen.Spot == nil and seen.Golem == nil and seen.Ruby == 1 and seen.Diamond == nil and seen.Esmerald == 1, T.Logic.dump(seen, 2, 200))
check("a lista mostra o que esta a vista", string.find(texts(rowOf("Ruby")), "Rubi / 1 à vista", 1, true) ~= nil and string.find(texts(rowOf("Diamond")), "ainda não vi", 1, true) ~= nil, texts(rowOf("Ruby")))
local k1, n1 = Mine.kindOf("Esmerald Ore")
check("nomes: Emerald e Esmerald sao o mesmo; Core nao e Ore", k1 == "Esmerald" and n1 and Mine.kindOf("EmeraldDeposit_2") == "Esmerald" and Mine.kindOf("Forest Core") == nil and Mine.kindOf("Mythril Ore") == nil)
local odd = Instance.new("Model")
odd.Name, odd.Parent = "OreSpot", field
odd:SetAttribute("MiningOre", "Mythril")
odd:SetAttribute("MiningActive", false)
newPart("Rock", Vector3.new(900, 3, 900), odd)
local places = T.Store.place().ores
table.insert(places, { "Spot", 1, 2, 3 })
Mine.clean, Mine.foundAt = nil, -99
Mine.read()
local mythril
for _, x in ipairs(Mine.nodes) do if x.inst == odd then mythril = x end end
check("minerio novo vale quando o jogo da o nome no MiningOre", mythril ~= nil and mythril.kind == "Mythril" and not mythril.up)
local left = 0
for _, p in ipairs(places) do if p[1] == "Spot" then left += 1 end end
check("apaga o lugar guardado com o nome errado", left == 0)
odd:Destroy()
Mine.foundAt = -99
Mine.read()

-- 2) sem picareta: avisa e faz a missao
for i = 1, 5 do W.spawnMob("Bandit", Vector3.new(-80 - i * 6, 3, 20), 20) end
W.damage = function(m)
    local d = W.mobs[m]
    d.hum.Health = math.max(0, d.hum.Health - 10)
    if d.hum.Health > 0 then return end
    W.mobs[m] = nil
    G.dug["mob " .. d.kind] = dug("mob " .. d.kind) + 1
    task.delay(1, function() m:Destroy() end)
    if d.kind == "Bandit" then task.delay(5, function() W.spawnMob("Bandit", d.home, 20) end) end
end
W.setQuest("Bandit", "Bandits", 500)
runSim(1)
press(U.controls["Minerar"])
check("botao liga o modo e o farm", S.farming and C.Farm.Mode == "Mine" and U.controls["Minerar"].Text == "PARAR", C.Farm.Mode)
local ok, took = until_(120, function() return string.find(Mine.line(), "picareta", 1, true) ~= nil end)
check("sem picareta: tenta uma vez e diz o que falta", ok, say())
ok = until_(60, function() return dug("mob Bandit") >= 2 end)
check("e faz a missao enquanto isso", ok and S.mining == nil, say())
check("nenhuma tecla de pocao", G.potion == 0)

-- 3) com a picareta na barra
G.has = true
table.insert(bag, { Item = "Wood Pickaxe", Amount = 1, HotbarSlot = 3 })
save()
runSim(1)
check("achou a picareta: o aviso some na hora", string.find(Mine.line(), "picareta", 1, true) == nil, Mine.line())
Mine.kindRest, Mine.kindFails = {}, {}
table.clear(Mine.rest)
ok, took = until_(120, function() return dug("Ruby") >= 1 and dug("Esmerald") >= 1 and dug("Gold") >= 1 end)
check("minera os raros, um atras do outro", ok, table.concat(G.order, ", ") .. " | " .. say())
runSim(1)
check("sem tocar em carvao nem ferro", dug("Coal") == 0 and dug("Iron") == 0)
check("achou o jeito de bater e guardou", Mine.way == "ataque" and Mine.total >= 3, tostring(Mine.way) .. " " .. Mine.total)
check("a tela conta o que quebrou", string.find(texts(rowOf("Gold")), "quebrou 1", 1, true) ~= nil, texts(rowOf("Gold")))
local kills = dug("mob Bandit")
ok = until_(120, function() return dug("mob Bandit") > kills and dug("Ruby") >= 2 end)
check("espera fazendo a missao, e volta quando o rubi renasce", ok and dug("Ruby") >= 2, dug("Ruby") .. " " .. dug("mob Bandit") .. " | " .. say())
check("na missao, a arma volta para a mao", G.potion == 0 and dug("mob Bandit") > kills)

local charm = Instance.new("Model")
charm.Name, charm.Parent = "Pickaxe", LocalPlayer.Character
T.Farm.set(false); C.Farm.Mode = "Current"; T.Farm.set(true)
kills = dug("mob Bandit")
local presses = T.Combat.presses
ok = until_(60, function() return dug("mob Bandit") >= kills + 3 end)
check("enfeite de picareta no corpo nao faz guardar a arma", ok and T.Combat.presses - presses <= 2, T.Combat.presses - presses)
charm:Destroy()
T.Farm.set(false); C.Farm.Mode = "Mine"; T.Farm.set(true)

-- 4) marcar na tela
press(rowOf("Iron"))
check("toque marca o ferro", C.Farm.Ores.Iron == true and Mine.on("Iron"))
ok = until_(60, function() return dug("Iron") >= 1 end)
check("e ele passa a minerar ferro", ok and dug("Coal") == 0, say())
press(rowOf("Iron"))
check("toque desmarca", C.Farm.Ores.Iron == false)

-- 5) mob bate no meio: revida e termina o minerio
local slow = vein("Diamond Deposit", "Diamond", Vector3.new(700, 3, 0), { hp = 300 })
ok = until_(60, function() return slow.left and slow.left < 280 end)
local wolf = W.spawnMob("Wolf", Vector3.new(704, 3, 3), 60)
W.mobDps = 4
for _ = 1, 4 do human().Health -= 5; runSim(0.5) end
ok = until_(40, function() return dug("mob Wolf") >= 1 end)
check("apanhou: revida", ok, say())
W.mobDps = 0
ok = until_(60, function() return dug("Diamond") >= 1 end)
check("e volta para o mesmo minerio", ok, say() .. " " .. tostring(slow.left))

-- 6) a picareta e uma Tool e o golpe sai por ela
G.has, G.need = false, "ferramenta"
table.remove(bag)
save()
local held = holding()
if held then held:Destroy() end
local tool = Instance.new("Tool")
tool.Name, tool.Parent = "Steel Pickaxe", backpack
tool.Activate = function() if tool.Parent == LocalPlayer.Character then strike("ferramenta") end end
local ruby = dug("Ruby")
ok = until_(90, function() return dug("Ruby") > ruby end)
check("um jeito parou de pegar: troca sozinho", ok and Mine.way == "ferramenta", tostring(Mine.way) .. " | " .. say())

-- 7) jazida que nao quebra: larga, e a missao continua
vein("Mana Ore", "Mana", Vector3.new(300, 3, 300), { hard = true })
kills = dug("mob Bandit")
ok = until_(120, function() return string.find(table.concat(Mine.log, "\n"), "Mana em 300, 3, 300: nao quebrou", 1, true) ~= nil end)
check("nao quebra: tenta todos os jeitos e larga", ok, table.concat(Mine.log, "\n"))
ok = until_(60, function() return dug("mob Bandit") > kills end)
check("e segue com a missao", ok, say())

-- 8) mapa aos pedacos: lembra o lugar e vai olhar de novo
for _, v in ipairs(veins) do v.hide(); v.gone = true; if v.body then v.body:Destroy() end end
table.clear(C.Places[tostring(game.PlaceId)].ores)
workspace.StreamingEnabled = true
local far = vein("Ruby Vein", "Ruby", Vector3.new(1500, 3, -900), { far = true, back = 60 })
Mine.roundAt = -math.huge
T.Store.place().mobs["orc"] = { 1400, 3, -850 }
ruby = dug("Ruby")
ok, took = until_(200, function() return dug("Ruby") > ruby end)
check("nada conhecido: da uma volta pelo mapa e acha", ok, say())
ruby = dug("Ruby")
ok, took = until_(600, function() return dug("Ruby") > ruby end)
check("volta sozinho ao lugar conhecido depois", ok, ("%d s | %s"):format(took, say()))
workspace.StreamingEnabled = nil

-- 9) mochila cheia
local toast = ui("TextLabel", hud, "Your bag is full! Sell or use items to make room.", true)
local more = vein("Ruby Deposit", "Ruby", root().Position + Vector3.new(30, 0, 0), { hp = 2000 })
ok = until_(60, function() return string.find(Mine.line(), "Mochila cheia", 1, true) ~= nil end)
check("mochila cheia: avisa", ok, say())
kills = dug("mob Bandit")
ok = until_(90, function() return dug("mob Bandit") > kills end)
check("e faz a missao", ok, say())
toast:Destroy()

-- 10) sem missao na espera: fica parado no lugar
C.Farm.MineFill = false
runSim(3)
check("com a espera desligada, nao vai para a missao", S.status == "Sem poder minerar" and S.mining == nil, say())
C.Farm.MineFill = true

-- 11) relatorio e parar
LocalPlayer:SetAttribute("MiningLevel", 7)
local rep = H.Report()
local part = string.match(rep, "Mineracao: .-\nSeus itens") or ""
local function has(t) return string.find(part, t, 1, true) ~= nil end
check("relatorio: a mineracao vem antes dos itens", has("Mineracao: ligada") and has("jeito que pegou: ferramenta") and has("MiningLevel=7") and has("picareta: Tool Steel Pickaxe"), string.sub(part, 1, 600))
check("relatorio: cada jazida, com caminho e vida", has("[x] Ruby | Model Workspace.OpenWorld.Ores.Ruby Deposit") and string.find(part, "vida %d%d%d%d") ~= nil and has("jazida: Ruby em ") == false and has("jazida: Rubi em "), part)
check("relatorio: o que ficou em duvida", has("duvida: Ruby | Model Workspace.Ruby Ore") and has("duvida: Diamond | Part Workspace.Diamond Floor"), part)
check("relatorio: o aviso da tela", has("Your bag is full!"), part)
press(U.controls["Minerar"])
check("botao para o farm", not S.farming and U.controls["Minerar"].Text == "MINERAR")
C.Farm.Mode = "Current"
Mine.fullAt = -math.huge
kills, ruby = dug("mob Bandit"), dug("Ruby")
T.Farm.set(true)
ok = until_(60, function() return dug("mob Bandit") > kills end)
check("no modo da missao nada muda", ok and dug("Ruby") == ruby and S.mining == nil, say())
T.Farm.set(false)
runSim(5)

check("nenhum erro interno no relatorio", #S.faults == 0, S.faults[1] and S.faults[1].err)
S.unload()
runSim(1)
check("nenhum erro de script", #SIM.errors == 0 and #SIM.warns == 0, (SIM.errors[1] or SIM.warns[1]))

print(("%d de %d testes passaram"):format(passed, passed + failed))
if failed > 0 then error("testes falharam") end

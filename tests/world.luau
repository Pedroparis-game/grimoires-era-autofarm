---------------- mundo simulado ----------------
-- Comportamento inventado para exercitar o hub (dialogo, contador, aviso de repetir). Nao e o jogo real.
local LocalPlayer = Instance.new("Player")
LocalPlayer.Name = "Tester"
LocalPlayer.Parent = Players
Players.LocalPlayer = LocalPlayer
local playerGui = Instance.new("PlayerGui")
playerGui.Parent = LocalPlayer
for _, cls in ipairs({ "Folder", "LocalScript" }) do Instance.new(cls).Parent = playerGui end -- nem tudo em PlayerGui e tela
local backpack = Instance.new("Backpack")
backpack.Parent = LocalPlayer
LocalPlayer:SetAttribute("PlayerLevel", 1)
service("CoreGui")
UIS.MouseEnabled, UIS.TouchEnabled = true, false

-- modulos do jogo, como o executor enxerga
local moduleData = {}
local function require(m) return moduleData[m] end
local function getloadedmodules()
    local list = {}
    for m in pairs(moduleData) do table.insert(list, m) end
    return list
end

local W = { mobs = {}, npcs = {}, missions = {}, playerHits = 0, clicksOnHub = 0, hits = 0, slot = nil, needSlot = nil, repeats = 0, accepts = 0,
    deaths = 0, mobDps = 0, walls = {}, banner = true, unreadable = false, keys = {} }

local function newPart(name, pos, parent)
    local p = Instance.new("Part")
    p.Name = name
    p.Size, p.Anchored = Vector3.new(4, 1.2, 2), false -- o tamanho de uma Part nova no Roblox
    p.Position = pos
    p.Parent = parent
    return p
end
local function newBody(name, pos, parent, hp)
    local m = Instance.new("Model")
    m.Name = name
    m.PrimaryPart = newPart("HumanoidRootPart", pos, m)
    local h = Instance.new("Humanoid")
    h.MaxHealth, h.Health = hp, hp
    h.Parent = m
    m.Parent = parent
    return m, h
end

local owners = {}
INST[Players].extra.GetPlayerFromCharacter = function(_, m) return owners[m] end
INST[Players].extra.GetPlayers = function() return Players:GetChildren() end
local function root() return LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") end
local function human() return LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid") end

function W.spawnPlayer(pos)
    local old = LocalPlayer.Character
    local m, h = newBody("Tester", pos, workspace, 100)
    owners[m] = LocalPlayer
    LocalPlayer.Character = m
    W.slot, W.moveTarget = nil, nil
    m.PrimaryPart.AssemblyLinearVelocity = Vector3.zero
    if W.seated then W.seated, W.hover = false, nil end
    h.MoveTo = function(_, p) W.moveTarget = p end
    h.Died:Connect(function()
        W.deaths += 1
        task.delay(3, function() W.spawnPlayer(Vector3.new(0, 3, 0)) end)
    end)
    if old then old:Destroy() end
    LocalPlayer.CharacterAdded:Fire(m)
end
LocalPlayer.CharacterAdded = Signal()
W.spawnPlayer(Vector3.new(0, 3, 0))

-- outro jogador com nome de mob, parado no meio dos bandidos: nunca pode apanhar
local other = Instance.new("Player")
other.Name = "Bandit"
other.Parent = Players
local otherBody = newBody("Bandit", Vector3.new(84, 3, 60), workspace, 100)
owners[otherBody] = other

local enemies = Instance.new("Folder")
enemies.Name = "Npcs" -- pastas com os nomes medidos no jogo
enemies.Parent = workspace
function W.spawnMob(kind, pos, hp)
    local m, h = newBody(kind, pos, enemies, hp or 30)
    local bb = Instance.new("BillboardGui")
    bb.Parent = m
    local t = Instance.new("TextLabel")
    t.Text = kind .. " [Lv. 1]"
    t.Parent = bb
    W.mobs[m] = { kind = kind, home = pos, hum = h, hp = hp or 30 }
    return m
end
for i = 1, 4 do W.spawnMob("Bandit", Vector3.new(70 + i * 9, 3, 60)) end
for i = 1, 4 do W.spawnMob("BanditScout", Vector3.new(-300 - i * 9, 3, 90)) end

-- Interface do jogo: dialogo, contador e aviso de missao completa
local hud = Instance.new("ScreenGui")
hud.Name = "GameUI"
hud.Parent = playerGui
local uiCount = 0
local function place(g, x, y, w, h)
    g.AbsolutePosition, g.AbsoluteSize = Vector2.new(x, y), Vector2.new(w, h)
    return g
end
local function ui(cls, parent, text, visible)
    local g = Instance.new(cls)
    if cls ~= "Frame" and cls ~= "ImageButton" and cls ~= "ImageLabel" then g.Text = text or "" end
    g.Visible = visible ~= false
    place(g, 10 + uiCount % 10 * 125, 60 + uiCount // 10 % 50 * 12, 100, 10)
    uiCount += 1
    g.Parent = parent
    return g
end
-- O que esta visivel naquele ponto (sem contar a barra do topo), do mais novo para o mais velho.
local function guiAt(x, y)
    local out = {}
    for _, d in ipairs(playerGui:GetDescendants()) do
        local p, z = Vector2.zero, Vector2.zero
        if d:IsA("GuiObject") then p, z = d.AbsolutePosition, d.AbsoluteSize end
        if d:IsA("GuiObject") and x >= p.X and x <= p.X + z.X and y >= p.Y and y <= p.Y + z.Y then
            local cur, shown = d, true
            while cur and cur ~= playerGui do
                shown = shown and (not cur:IsA("GuiObject") or cur.Visible) and (not cur:IsA("LayerCollector") or cur.Enabled)
                cur = cur.Parent
            end
            if shown then table.insert(out, 1, d) end
        end
    end
    return out
end
INST[playerGui].extra.GetGuiObjectsAtPosition = function(_, x, y) return guiAt(x, y) end
W.shopBtn = ui("TextButton", hud, "Buy 100 Robux")
W.shopBtn.Activated:Connect(function() W.bought = true end)
local dialog = ui("Frame", hud, "", false)
local nextBtn, acceptBtn, declineBtn = ui("TextButton", dialog, "Next"), ui("TextButton", dialog, "Accept", false), ui("TextButton", dialog, "Decline")
local tracker = ui("Frame", hud, "", false)
local trackName, trackCount = ui("TextLabel", tracker), ui("TextLabel", tracker)
local banner = ui("Frame", hud, "", false)
ui("TextLabel", banner, "Mission Completed")
local repeatBtn = ui("TextButton", banner, "Repeat Quest")

local function show()
    local q = W.quest
    tracker.Visible = q ~= nil and not W.unreadable
    if q then
        trackName.Text = "Defeat " .. q.plural
        trackCount.Text = ("%d/%d"):format(q.cur, q.max)
    end
end
function W.setQuest(kind, plural, max)
    W.quest = { kind = kind, plural = plural, cur = 0, max = max }
    show()
end

local npcFolder, givers = Instance.new("Folder"), Instance.new("Folder")
npcFolder.Name, givers.Name = "NPCS", "QuestGivers"
npcFolder.Parent, givers.Parent = workspace, npcFolder
-- Quem da missao como no jogo: Model "<mob> Quest Giver", prompt "Interact" e a placa "Quest 1~9\nBandit x5".
function W.addNpc(name, pos, kind, plural, max, model, sign)
    local m = newBody(model or name, pos, model and givers or workspace, 100)
    if sign then
        local bb = Instance.new("BillboardGui")
        bb.Parent = m
        for _, text in ipairs({ name .. " [Lv. 1]", sign }) do
            local t = Instance.new("TextLabel")
            t.Text = text
            t.Parent = bb
        end
    end
    local p = Instance.new("ProximityPrompt")
    p.Name, p.ActionText, p.ObjectText = "Interact", "Quest", name
    p.Parent = m.PrimaryPart
    W.npcs[p] = { kind = kind, plural = plural, max = max, part = m.PrimaryPart }
    return m
end
W.addNpc("Bandit Hunter", Vector3.new(20, 3, 0), "Bandit", "Bandits", 5, "Bandit Quest Giver", "Quest 1~9\nBandit x5")
W.addNpc("Road Warden", Vector3.new(-250, 3, 50), "BanditScout", "Bandit Scouts", 6, "Bandit Scout Quest Giver", "Quest 10~19\nBandit Scout x6")

SIM.onPrompt = function(p)
    local n = W.npcs[p]
    if n and (n.part.Position - root().Position).Magnitude <= 10 then
        W.offer = n
        dialog.Visible, nextBtn.Visible, acceptBtn.Visible = true, true, false
    elseif not n then
        W.chests = (W.chests or 0) + 1
        p.Enabled = false
    else
        W.farPrompts = (W.farPrompts or 0) + 1
    end
end
nextBtn.Activated:Connect(function() nextBtn.Visible, acceptBtn.Visible = false, true end)
declineBtn.Activated:Connect(function() W.declined = true end)
acceptBtn.Activated:Connect(function()
    dialog.Visible = false
    W.accepts += 1
    if W.refuse then return end
    W.setQuest(W.offer.kind, W.offer.plural, W.offer.max)
end)
repeatBtn.Activated:Connect(function()
    if not banner.Visible then return end
    banner.Visible = false
    W.repeats += 1
    W.setQuest(W.last.kind, W.last.plural, W.last.max)
end)

function W.damage(m)
    local d = W.mobs[m]
    W.hits += 1
    d.hum.Health = math.max(0, d.hum.Health - 10)
    if d.hum.Health > 0 then return end
    W.mobs[m] = nil
    local q = W.quest
    if q and q.kind == d.kind then
        q.cur += 1
        show()
        if q.cur >= q.max then
            table.insert(W.missions, q.kind)
            W.last, W.quest = q, nil
            if W.onMission then W.onMission(#W.missions) end
            task.delay(1, show)
            if W.banner then
                banner.Visible = true
                task.delay(5, function() banner.Visible = false end)
            end
        end
    end
    task.delay(6, function()
        m:Destroy()
        W.spawnMob(d.kind, d.home, d.hp)
    end)
end

-- Arma na mao como no relatorio da v4: Tool no personagem e, no grimorio, o atributo GrimoireOut.
function W.wield(slot)
    W.slot = slot
    local char = LocalPlayer.Character
    if not char then return end
    local old = char:FindFirstChildOfClass("Tool")
    if old then old:Destroy() end
    char:SetAttribute("GrimoireOut", slot == "Two" and "Blade" or nil)
    if not slot then return end
    local tool = Instance.new("Tool")
    tool.Name, tool.Parent = slot == "Two" and "Blade Grimoire" or "Broadsword", char
end

-- M1: caixa curta na frente do personagem, com recarga do servidor
SIM.onMouseMove = function() W.mouseMoves = (W.mouseMoves or 0) + 1 end
SIM.onMouseDown = function(x, y)
    local r = W.hubRect
    local hubGui = genv.__GrimoiresHub and genv.__GrimoiresHub.State.gui
    if r and (not hubGui or hubGui.Enabled) and x >= r.x and x <= r.x + r.w and y >= r.y and y <= r.y + r.h then W.clicksOnHub += 1; return end
    for _, g in ipairs(guiAt(x, y - 58)) do
        if g:IsA("GuiButton") then
            W.uiClicks = (W.uiClicks or 0) + 1
            if W.onClick and W.onClick[g] then W.onClick[g]() elseif not (W.deaf and W.deaf[g]) then g.Activated:Fire() end
            return
        end
    end
    W.mouseClicks = (W.mouseClicks or 0) + 1
    W.swing()
end
function W.swing()
    if W.needSlot and W.slot ~= W.needSlot or W.broken then return end
    if W.lastHit and SIM.time - W.lastHit < 0.2 then return end
    W.lastHit = SIM.time
    local me = root()
    if not me then return end
    local center, best, bestD = me.Position + me.CFrame.LookVector * 4, nil, 6
    for m in pairs(W.mobs) do
        local d = (m.PrimaryPart.Position - center).Magnitude
        if d < bestD then best, bestD = m, d end
    end
    if best then W.damage(best) end
    if (otherBody.PrimaryPart.Position - center).Magnitude < 2 and not best then W.playerHits += 1 end
end
do -- ReplicatedStorage.Rep_Core.Remotes.Combat.Attack
    local at = service("ReplicatedStorage")
    for i, name in ipairs({ "Rep_Core", "Remotes", "Combat", "Attack" }) do
        local o = Instance.new(i < 4 and "Folder" or "RemoteEvent")
        o.Name, o.Parent = name, at
        at = o
    end
    INST[at].extra.FireServer = function(_, ...) if W.onAttack then W.onAttack(...) else W.swing() end end
    W.attack = at
end
SIM.onKey = function(down, name)
    if not down then return end
    W.keys[name] = (W.keys[name] or 0) + 1
    if W.onKey and W.onKey(name) then return end
    if name == "One" or name == "Two" then W.wield(W.slot ~= name and name or nil) end
end

INST[workspace.CurrentCamera].extra.WorldToViewportPoint = function(_, p)
    local me = root()
    local d = me and p - me.Position or p
    return Vector3.new(640 + d.X * 10, 360 + d.Z * 10, 10), math.abs(d.X) < 60 and math.abs(d.Z) < 30
end
W.ground = newPart("Chao", Vector3.new(0, -5000, 0), workspace)
W.ground.Anchored = true
INST[workspace].extra.Blockcast = function(_, from, _, ray, params) return W.cast and W.cast(from.Position, ray, params) or nil end
INST[workspace].extra.Raycast = function(_, origin, ray, params)
    if ray and (ray.X ~= 0 or ray.Z ~= 0) then return W.ray and W.ray(origin, ray, params) or nil end -- para a frente, reto ou inclinado: so as paredes do teste
    return { Position = Vector3.new(origin.X, 0, origin.Z), Normal = Vector3.new(0, 1, 0), Instance = W.ground }
end

local function step(dt)
    local me, h = root(), human()
    if not me or h.Health <= 0 then return end
    if W.moveTarget then
        local d = Vector3.new(W.moveTarget.X - me.Position.X, 0, W.moveTarget.Z - me.Position.Z)
        local new = d.Magnitude <= 16 * dt and me.Position + d or me.Position + d.Unit * 16 * dt
        if d.Magnitude > 0.01 then me.CFrame = CFrame.lookAt(new, new + d) end
        if d.Magnitude <= 1 or W.hover then W.moveTarget = nil end -- MoveTo acaba quando chega
    end
    if not W.ownBroom then -- a vassoura: R monta, W e Q andam para onde a camera olha (MEDIDO), sem embalo; a demora para montar e inventada
        local r = SIM.keysDown.R == true
        if r and not W.rDown then
            local char = LocalPlayer.Character
            task.delay(0.3, function()
                if LocalPlayer.Character ~= char or W.noBroom then return end
                W.seated = not W.seated
                char:SetAttribute("Broom", W.seated and "Fly" or nil)
                W.hover = W.seated
            end)
        end
        W.rDown = r
        if W.seated and SIM.keysDown.W and SIM.keysDown.Q then
            local new = me.Position + workspace.CurrentCamera.CFrame.LookVector * (W.broomSpeed or 110) * dt
            new = Vector3.new(new.X, math.max(new.Y, 3), new.Z)
            me.CFrame = CFrame.lookAt(new, new + me.CFrame.LookVector)
        end
    end
    if me.Position.Y > 3 and not W.hover then -- gravidade
        local fall = (me.AssemblyLinearVelocity and me.AssemblyLinearVelocity.Y or 0) - 196 * dt -- o voo zera isso a cada quadro
        local lower = me.Position + Vector3.new(0, math.max(3 - me.Position.Y, fall * dt), 0)
        me.CFrame = CFrame.lookAt(lower, lower + me.CFrame.LookVector)
        me.AssemblyLinearVelocity = Vector3.new(0, lower.Y > 3 and fall or 0, 0)
    end
    if me.Position.Y < 0 and not W.hover then -- dentro do chao, sem colisao: nada segura
        local fall = (me.AssemblyLinearVelocity and me.AssemblyLinearVelocity.Y or 0) - 196 * dt
        local lower = me.Position + Vector3.new(0, fall * dt, 0)
        me.CFrame = CFrame.lookAt(lower, lower + me.CFrame.LookVector)
        me.AssemblyLinearVelocity = Vector3.new(0, fall, 0)
    end
    local hurt = false
    for m in pairs(W.mobs) do
        if (m.PrimaryPart.Position - me.Position).Magnitude < 7 then hurt = true end
    end
    if hurt then h.Health = math.max(0, h.Health - W.mobDps * dt) else h.Health = math.min(100, h.Health + 5 * dt) end
    if W.pull and (me.Position - W.pull).Magnitude > (W.leash or 12) then me.CFrame = CFrame.new(W.pull) end
end

local function runSim(seconds)
    local dt, stop = W.dt or 1 / 30, SIM.time + seconds
    local rs = service("RunService")
    while SIM.time < stop do
        SIM.time += dt
        for _, fn in pairs(SIM.render) do fn(dt) end
        rs.Stepped:Fire(SIM.time, dt)
        step(dt)
        rs.Heartbeat:Fire(dt)
        local ready, rest = {}, {}
        for _, th in ipairs(SIM.threads) do table.insert(th.wake <= SIM.time and ready or rest, th) end
        SIM.threads = rest
        for _, th in ipairs(ready) do
            if coroutine.status(th.co) == "suspended" then
                local ok, err = coroutine.resume(th.co)
                if not ok then report(tostring(err) .. "\n" .. debug.traceback(th.co)) end
            end
        end
    end
end

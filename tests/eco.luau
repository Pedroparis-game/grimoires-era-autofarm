
---------------- testes da economia: tela preta, limite de FPS e graficos leves ----------------
-- LIDO: Stats.SceneDrawcallCount, setfpscap/getfpscap do executor e Set3dRenderingEnabled. Inventado: quanto cada coisa desenha e o que o motor responde.
local passed, failed = 0, 0
local function check(name, ok, detail)
    if ok then passed += 1 else
        failed += 1
        print(("FALHOU: %s%s"):format(name, detail ~= nil and "  -> " .. tostring(detail) or ""))
    end
end
print = realPrint
local cam, lighting, stats = workspace.CurrentCamera, service("Lighting"), service("Stats")
cam.FieldOfView, lighting.GlobalShadows = 70, true
local R = { caps = {}, cap = 144, draw3d = true, works = false } -- works: Set3dRenderingEnabled faz efeito
setfpscap = function(n) table.insert(R.caps, n); R.cap = n end
getfpscap = function() return R.cap end
local render = { QualityLevel = Enum.QualityLevel.Automatic }
settings = function() return { Rendering = render } end
INST[service("RunService")].extra.Set3dRenderingEnabled = function(_, on) R.draw3d = on end
service("RunService").Heartbeat:Connect(function() stats.SceneDrawcallCount = R.works and not R.draw3d and 5 or cam.FieldOfView < 2 and 40 or 2000 end)
local function effect(cls, on, parent)
    local e = Instance.new(cls)
    e.Enabled, e.Parent = on, parent
    return e
end
local spark, off, blur = effect("ParticleEmitter", true, workspace), effect("Trail", false, workspace), effect("BlurEffect", true, lighting)

SCRIPT()
runSim(1.5)
local H = genv.__GrimoiresHub
local T, C, S = H._test, H.Config, H.State
local U, Eco = T.UI, T.Eco
local function press(b) b.MouseButton1Click:Fire(); runSim(0.5) end
local function until_(limit, fn)
    local t = SIM.time
    while not fn() and SIM.time - t < limit do runSim(0.1) end
    return fn(), SIM.time - t
end
local function key(name) UIS.InputBegan:Fire({ UserInputType = Enum.UserInputType.Keyboard, KeyCode = Enum.KeyCode[name] }, false); runSim(0.5) end
local function find(name) for _, d in ipairs(S.gui:GetDescendants()) do if d.Name == name then return d end end end
local dark, night, wake = find("Dark"), find("Night"), U.controls.Wake

-- 1) nada ligado: o hub nao encosta em nada
check("desligado: nao muda nada", #R.caps == 0 and R.draw3d and spark.Enabled and blur.Enabled and lighting.GlobalShadows and cam.FieldOfView == 70 and not dark.Visible and not wake.Visible)
check("mede o FPS", Eco.fps ~= nil and math.abs(Eco.fps - 30) < 3, tostring(Eco.fps))

-- 2) tela preta com o farm rodando
C.Farm.Mode, C.Farm.Mobs = "Mobs", { Bandit = true }
T.Farm.set(true)
runSim(3)
U.setMinimized(false)
press(U.controls["Tela preta"])
check("tela preta: cobre o jogo e deixa a bolinha e o botao", dark.Visible and night.Visible and wake.Visible and U.bubble.Visible and not U.window.Visible and not U.bar.Visible)
check("cobre a janela inteira ate com o hub na escala menor, na frente de qualquer tela", dark.Size.X.Scale * 0.6 >= 2 and dark.Size.Y.Scale * 0.6 >= 2 and dark.AnchorPoint.X == 0.5 and dark.Position.X.Scale == 0.5
    and dark.BackgroundColor3.R + dark.BackgroundColor3.G + dark.BackgroundColor3.B == 0 and (dark.BackgroundTransparency or 0) == 0 and S.gui.DisplayOrder == 2147483647, S.gui.DisplayOrder)
check("nenhuma marca do hub por cima", #S.espFolder:GetChildren() == 0, #S.espFolder:GetChildren())
local kills = S.kills
runSim(15)
check("o farm continua", S.kills > kills, S.kills - kills)
-- a tela se atualiza de tempos em tempos, e entre dois mobs o status troca antes dela: basta estar certa em algum momento
local all
local right = until_(5, function()
    local texts = {}
    for _, d in ipairs(night:GetDescendants()) do if d:IsA("TextLabel") then table.insert(texts, d.Text) end end
    all = table.concat(texts, " / ")
    return string.find(all, S.status, 1, true) ~= nil and string.find(all, S.kills .. " abates", 1, true) ~= nil
end)
check("mostra o status, os abates e o tempo", right, all)
check("o 3D nao desligou: fecha a camera", R.draw3d == false and Eco.narrow and until_(10, function() return cam.FieldOfView == 1 end), cam.FieldOfView)
T.Act.busy = true
runSim(0.2)
check("num minijogo a camera volta ao normal", cam.FieldOfView == 70, cam.FieldOfView)
T.Act.busy = false
runSim(0.2)
until_(10, function() return cam.FieldOfView == 1 end)
cam.FieldOfView = 85 -- o jogo mudou o angulo no meio
runSim(0.2)
local fight = T.Move.combat
T.Move.combat = false
check("fora da luta e da viagem, como ao abrir um bau: camera normal", not Eco.calm())
T.Move.combat = true
check("na luta: camera fechada", Eco.calm())
T.Move.combat = fight
check("relatorio diz o que aconteceu", string.find(H.Report(), "Economia: tela preta ligada | preto: 100x10 numa janela de 1280x720, em CoreGui | limite nenhum | graficos leves desligados | FPS agora 30 | desligar o 3D: aceitou, desenhos por quadro 2000 para 2000, com a camera fechada 40 | setfpscap existe", 1, true) ~= nil, Eco.text())
local shop = ui("TextButton", hud, "Sair")
shop.AbsolutePosition, shop.AbsoluteSize = wake.AbsolutePosition, wake.AbsoluteSize
U.bubble.AbsolutePosition, U.bar.AbsolutePosition, U.window.AbsolutePosition = Vector2.new(900, 500), Vector2.new(900, 540), Vector2.new(900, 580)
local blink, hid = false, false
task.spawn(function() T.Input.clickGui(shop, true) end)
for _ = 1, 10 do blink, hid = blink or not S.gui.Enabled, hid or not wake.Visible; runSim(1 / 30) end
check("clique do hub num botao do jogo atras do preto: o preto nao pisca", not blink and hid and wake.Visible and dark.Visible, tostring(blink) .. " " .. tostring(hid))
shop:Destroy()
press(wake)
check("o botao volta o jogo como estava", S.gui.DisplayOrder == 50 and R.draw3d and cam.FieldOfView == 85 and not dark.Visible and not wake.Visible and U.window.Visible and not C.Eco.Black, cam.FieldOfView)
R.works, cam.FieldOfView = true, 70
key("F7")
runSim(4)
check("F7 liga; o 3D desligou de verdade: nao mexe na camera", dark.Visible and not Eco.narrow and cam.FieldOfView == 70, Eco.text())
key("F7")
check("F7 desliga", not dark.Visible and R.draw3d)
INST[service("RunService")].extra.Set3dRenderingEnabled = function() error("The current thread cannot call 'Set3dRenderingEnabled'") end
key("F7")
runSim(4)
check("sem permissao: a tela preta vale do mesmo jeito", dark.Visible and Eco.narrow and string.find(Eco.text(), "cannot call", 1, true) ~= nil, Eco.text())
key("F7")

-- 3) limite de FPS
press(U.controls["FPS/30"])
check("limita em 30", R.cap == 30 and #R.caps == 1, table.concat(R.caps, ","))
T.Act.busy = true
runSim(0.5)
check("sobe para 60 no minijogo", R.cap == 60, table.concat(R.caps, ","))
T.Act.busy = false
runSim(0.5)
check("e volta", R.cap == 30, table.concat(R.caps, ","))
press(U.controls["FPS/0"])
check("livre: devolve o limite que havia", R.cap == 144, table.concat(R.caps, ","))
getfpscap = nil
press(U.controls["FPS/45"])
press(U.controls["FPS/0"])
check("executor que nao diz o limite: volta para 60", R.cap == 60, table.concat(R.caps, ","))
local cap = setfpscap
setfpscap = nil
press(U.controls["FPS/30"])
check("executor sem a funcao: avisa e segue", #S.faults == 0 and string.find(Eco.text(), "setfpscap NAO existe", 1, true) ~= nil and (function()
    for _, d in ipairs(S.gui:GetDescendants()) do if d:IsA("TextLabel") and string.find(d.Text, "não tem a função que limita o FPS", 1, true) then return true end end
end)() == true, Eco.text())
setfpscap = cap
runSim(0.5)
check("com a funcao de volta, limita", R.cap == 30)

-- 4) graficos leves
press(U.controls["Gráficos leves"])
local late = effect("ParticleEmitter", true, workspace)
runSim(0.5)
check("desliga efeitos, sombras e baixa a qualidade", not spark.Enabled and not blur.Enabled and not late.Enabled and not lighting.GlobalShadows and render.QualityLevel == Enum.QualityLevel.Level01, Eco.text())
kills = S.kills
runSim(10)
check("o farm continua", S.kills > kills, S.kills - kills)
press(U.controls["Gráficos leves"])
check("ao desligar volta tudo, menos o que ja estava desligado", spark.Enabled and blur.Enabled and late.Enabled and not off.Enabled and lighting.GlobalShadows and render.QualityLevel == Enum.QualityLevel.Automatic)

-- 5) encerrar com tudo ligado devolve o jogo
C.Eco.Black, C.Eco.Light = true, true
INST[service("RunService")].extra.Set3dRenderingEnabled = function(_, on) R.draw3d = on end
R.works = false
runSim(4)
check("tudo ligado", R.cap == 30 and not spark.Enabled and until_(10, function() return cam.FieldOfView == 1 end) and not R.draw3d, Eco.text())
check("nenhum erro interno no relatorio", #S.faults == 0, S.faults[1] and S.faults[1].err)
S.unload()
runSim(1)
check("encerrar devolve tudo", R.cap == 60 and spark.Enabled and lighting.GlobalShadows and cam.FieldOfView == 70 and R.draw3d and SIM.render.GrimoiresHubEco == nil, ("%s %s %s"):format(R.cap, tostring(spark.Enabled), cam.FieldOfView))
check("nenhum erro de script", #SIM.errors == 0 and #SIM.warns == 0, (SIM.errors[1] or SIM.warns[1]))

print(("%d de %d testes passaram"):format(passed, passed + failed))
if failed > 0 then error("testes falharam") end

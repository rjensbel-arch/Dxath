local WindUI = loadstring(game:HttpGet("https://github.com/Footagesus/WindUI/releases/latest/download/main.lua"))()

local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local UIS = game:GetService("UserInputService")
local VU = game:GetService("VirtualUser")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local player = Players.LocalPlayer

-- Estado
local S = {
    farm = false, modo = "Chill", pesa = "Weight", autoEquip = true,
    reb = false, rebModo = "Rebirh normal", rebEquip = false,
    punch = false, punchModo = "Normal",
    infJump = false, noclip = false, esp = false, antiAfk = false,
    speed = 16, jump = 50, objetivo = nil,
}

WindUI.TransparencyValue = 0.45

-- Temas de color
local function tema(nombre, acento, fondo, texto)
    WindUI:AddTheme({
        Name = nombre,
        Accent = Color3.fromHex(acento),
        Dialog = Color3.fromHex(fondo),
        Outline = Color3.fromHex(acento),
        Text = Color3.fromHex(texto),
        Placeholder = Color3.fromHex("#9aa0a6"),
        Background = Color3.fromHex(fondo),
        Button = Color3.fromHex(acento),
        Icon = Color3.fromHex(texto),
    })
end

tema("Azul",     "#1e6bff", "#0a1a3a", "#ffffff")
tema("Rojo",     "#e02424", "#2a0a0a", "#ffffff")
tema("Blanco",   "#e8e8e8", "#f4f4f4", "#111111")
tema("Verde",    "#22c55e", "#0a2a14", "#ffffff")
tema("Amarillo", "#facc15", "#2a2405", "#ffffff")

local Window = WindUI:CreateWindow({
    Title = "Jens priv",
    Author = "Muscle Legends",
    Folder = "Jenspriv",
    Transparent = true,
    Theme = "Azul",
})

WindUI:SetTheme("Azul")

-- Utilidades
local function char() return player.Character end
local function hum() local c = char(); return c and c:FindFirstChildOfClass("Humanoid") end
local function hrp() local c = char(); return c and c:FindFirstChild("HumanoidRootPart") end

local function equipar(nombre)
    local c = char()
    if not c then return end
    if c:FindFirstChild(nombre) then return end
    local t = player.Backpack:FindFirstChild(nombre)
    if t and hum() then hum():EquipTool(t) end
end

local function rep()
    local ev = player:FindFirstChild("muscleEvent")
    if ev then ev:FireServer("rep") end
    return ev ~= nil
end

local function rebirth()
    local r = RS:FindFirstChild("rEvents") and RS.rEvents:FindFirstChild("rebirthRemote")
    if r then pcall(function() r:InvokeServer("rebirthRequest") end) end
end

-- ============ PESTAÑA 1: FARM ============
local Tab = Window:Tab({ Title = "pestaña", Icon = "dumbbell" })

Tab:Dropdown({
    Title = "Modo de farmeo",
    Values = { "Chill", "Medio", "Fast", "Ultra" },
    Value = "Chill",
    Callback = function(o) S.modo = o end,
})

Tab:Dropdown({
    Title = "Ejercicio / herramienta",
    Values = { "Weight", "Pushups", "Situps", "Handstands" },
    Value = "Weight",
    Callback = function(o) S.pesa = o end,
})

Tab:Toggle({
    Title = "Auto equipar herramienta",
    Value = true,
    Callback = function(e) S.autoEquip = e end,
})

Tab:Toggle({
    Title = "Auto Farm",
    Value = false,
    Callback = function(e)
        S.farm = e
        if not e then return end
        task.spawn(function()
            while S.farm do
                if S.autoEquip then equipar(S.pesa) end
                if not rep() then
                    task.wait(1)
                elseif S.modo == "Chill" then
                    task.wait(0.5)
                elseif S.modo == "Medio" then
                    task.wait(0.01)
                elseif S.modo == "Fast" then
                    for _ = 1, 25 do rep() end
                    task.wait()
                else
                    for _ = 1, 60 do rep() end
                    task.wait()
                end
            end
        end)
    end,
})

Tab:Button({
    Title = "Equipar herramienta ahora",
    Callback = function() equipar(S.pesa) end,
})

Tab:Button({
    Title = "Quitar herramienta",
    Callback = function() if hum() then hum():UnequipTools() end end,
})

-- ============ PESTAÑA 2: REBIRH ============
local RebTab = Window:Tab({ Title = "rebirh", Icon = "refresh-cw" })

RebTab:Dropdown({
    Title = "Modo de rebirh",
    Values = { "Rebirh normal", "Rebirh fast", "Rebirh ultra" },
    Value = "Rebirh normal",
    Callback = function(o) S.rebModo = o end,
})

RebTab:Toggle({
    Title = "Auto Rebirh",
    Value = false,
    Callback = function(e)
        S.reb = e
        if not e then return end
        task.spawn(function()
            while S.reb do
                rebirth()
                if S.rebModo == "Rebirh normal" then
                    task.wait(1)
                elseif S.rebModo == "Rebirh fast" then
                    task.wait(0.1)
                else
                    task.wait()
                end
            end
        end)
    end,
})

RebTab:Toggle({
    Title = "Farm + Rebirh juntos (fuerza y renacer)",
    Value = false,
    Callback = function(e)
        S.rebEquip = e
        if not e then return end
        task.spawn(function()
            while S.rebEquip do
                equipar(S.pesa)
                for _ = 1, 30 do rep() end
                rebirth()
                task.wait()
            end
        end)
    end,
})

RebTab:Button({
    Title = "Rebirh una vez",
    Callback = rebirth,
})

-- ============ PESTAÑA 3: COMBATE / PUNCH ============
local CombTab = Window:Tab({ Title = "punch", Icon = "swords" })

CombTab:Dropdown({
    Title = "Velocidad de golpes",
    Values = { "Normal", "Rápido" },
    Value = "Normal",
    Callback = function(o) S.punchModo = o end,
})

CombTab:Toggle({
    Title = "Auto Punch",
    Value = false,
    Callback = function(e)
        S.punch = e
        if not e then return end
        task.spawn(function()
            while S.punch do
                equipar("Punch")
                local c = char()
                local tool = c and c:FindFirstChild("Punch")
                if tool then pcall(function() tool:Activate() end) end
                local ev = player:FindFirstChild("muscleEvent")
                if ev then ev:FireServer("punch", "rightHand") end
                task.wait(S.punchModo == "Normal" and 0.2 or 0.02)
            end
        end)
    end,
})

CombTab:Button({
    Title = "Equipar Punch",
    Callback = function() equipar("Punch") end,
})

-- ============ PESTAÑA 4: JUGADOR ============
local PlayerTab = Window:Tab({ Title = "jugador", Icon = "user" })

PlayerTab:Slider({
    Title = "Velocidad",
    Value = { Min = 16, Max = 250, Default = 16 },
    Callback = function(v)
        S.speed = v
        if hum() then hum().WalkSpeed = v end
    end,
})

PlayerTab:Slider({
    Title = "Salto",
    Value = { Min = 50, Max = 300, Default = 50 },
    Callback = function(v)
        S.jump = v
        if hum() then hum().UseJumpPower = true; hum().JumpPower = v end
    end,
})

PlayerTab:Toggle({
    Title = "Salto infinito",
    Value = false,
    Callback = function(e) S.infJump = e end,
})

PlayerTab:Toggle({
    Title = "Noclip",
    Value = false,
    Callback = function(e) S.noclip = e end,
})

PlayerTab:Button({
    Title = "Resetear personaje",
    Callback = function() if hum() then hum().Health = 0 end end,
})

UIS.JumpRequest:Connect(function()
    if S.infJump and hum() then hum():ChangeState(Enum.HumanoidStateType.Jumping) end
end)

RunService.Stepped:Connect(function()
    if S.noclip and char() then
        for _, p in ipairs(char():GetDescendants()) do
            if p:IsA("BasePart") then p.CanCollide = false end
        end
    end
end)

player.CharacterAdded:Connect(function(c)
    local h = c:WaitForChild("Humanoid")
    h.WalkSpeed = S.speed
    h.UseJumpPower = true
    h.JumpPower = S.jump
end)

-- ============ PESTAÑA 5: TELEPORT ============
local TpTab = Window:Tab({ Title = "teleport", Icon = "map-pin" })

local function nombres()
    local t = {}
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= player then table.insert(t, p.Name) end
    end
    return t
end

local dd = TpTab:Dropdown({
    Title = "Elegir jugador",
    Values = nombres(),
    Callback = function(o) S.objetivo = o end,
})

TpTab:Button({
    Title = "Teletransportarme al jugador",
    Callback = function()
        local p = S.objetivo and Players:FindFirstChild(S.objetivo)
        if p and p.Character and hrp() then hrp().CFrame = p.Character:GetPivot() end
    end,
})

TpTab:Button({
    Title = "Actualizar lista de jugadores",
    Callback = function()
        if dd and dd.Refresh then dd:Refresh(nombres()) end
    end,
})

local guardada
TpTab:Button({
    Title = "Guardar mi posición",
    Callback = function() if hrp() then guardada = hrp().CFrame end end,
})

TpTab:Button({
    Title = "Ir a posición guardada",
    Callback = function() if guardada and hrp() then hrp().CFrame = guardada end end,
})

-- ============ PESTAÑA 6: VISUAL ============
local VisTab = Window:Tab({ Title = "visual", Icon = "eye" })

local function aplicarEsp(p)
    if p == player or not p.Character then return end
    local h = p.Character:FindFirstChild("JensESP")
    if S.esp and not h then
        h = Instance.new("Highlight")
        h.Name = "JensESP"
        h.FillTransparency = 0.5
        h.Parent = p.Character
    elseif not S.esp and h then
        h:Destroy()
    end
end

VisTab:Toggle({
    Title = "ESP jugadores",
    Value = false,
    Callback = function(e)
        S.esp = e
        for _, p in ipairs(Players:GetPlayers()) do aplicarEsp(p) end
    end,
})

Players.PlayerAdded:Connect(function(p)
    p.CharacterAdded:Connect(function()
        task.wait(1)
        aplicarEsp(p)
    end)
end)

VisTab:Toggle({
    Title = "Fullbright",
    Value = false,
    Callback = function(e)
        if e then
            Lighting.Brightness = 3
            Lighting.ClockTime = 14
            Lighting.GlobalShadows = false
        else
            Lighting.Brightness = 1
            Lighting.GlobalShadows = true
        end
    end,
})

VisTab:Slider({
    Title = "Campo de visión (FOV)",
    Value = { Min = 40, Max = 120, Default = 70 },
    Callback = function(v) workspace.CurrentCamera.FieldOfView = v end,
})

-- ============ PESTAÑA 7: MISC ============
local MiscTab = Window:Tab({ Title = "misc", Icon = "settings" })

MiscTab:Dropdown({
    Title = "Color del menú",
    Values = { "Azul", "Rojo", "Blanco", "Verde", "Amarillo" },
    Value = "Azul",
    Callback = function(c) WindUI:SetTheme(c) end,
})

MiscTab:Toggle({
    Title = "Anti AFK",
    Value = false,
    Callback = function(e)
        S.antiAfk = e
    end,
})

player.Idled:Connect(function()
    if S.antiAfk then
        VU:CaptureController()
        VU:ClickButton2(Vector2.new())
    end
end)

MiscTab:Button({
    Title = "Reconectar (rejoin)",
    Callback = function() game:GetService("TeleportService"):Teleport(game.PlaceId, player) end,
})

MiscTab:Button({
    Title = "Copiar ID del juego",
    Callback = function()
        if setclipboard then setclipboard(tostring(game.PlaceId)) end
    end,
})

MiscTab:Button({
    Title = "Apagar todo",
    Callback = function()
        S.farm, S.reb, S.rebEquip, S.punch = false, false, false, false
    end,
})

-- ============ PESTAÑA 8: INFO ============
local InfoTab = Window:Tab({ Title = "info", Icon = "info" })

InfoTab:Button({
    Title = "Jens priv - Muscle Legends",
    Callback = function() end,
})

InfoTab:Button({
    Title = "Mostrar mis datos en consola (F9)",
    Callback = function()
        print("Usuario:", player.Name, "| Jugadores:", #Players:GetPlayers())
    end,
})
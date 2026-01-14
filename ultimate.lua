local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer
local Mouse = LocalPlayer:GetMouse()

-- Variables de estado
local flying = false
local noclipping = false
local walkspeed = 16
local killAuraEnabled = false
local killAuraRange = 15
local killAuraDelay = 0.15

-- Configuración de Fly
local flySpeed = 50
local bodyVelocity = nil
local bodyGyro = nil

-- Simple GUI (puedes mejorarla muchísimo después)
local ScreenGui = Instance.new("ScreenGui")
local Frame = Instance.new("Frame")
local Title = Instance.new("TextLabel")
local Buttons = {}

ScreenGui.Parent = game.CoreGui
ScreenGui.ResetOnSpawn = false

Frame.Size = UDim2.new(0, 220, 0, 320)
Frame.Position = UDim2.new(0.5, -110, 0.5, -160)
Frame.BackgroundColor3 = Color3.fromRGB(30, 30, 35)
Frame.BorderSizePixel = 0
Frame.Active = true
Frame.Draggable = true
Frame.Parent = ScreenGui

Title.Size = UDim2.new(1, 0, 0, 40)
Title.BackgroundTransparency = 1
Title.Text = "Basic Menu - Aprendiendo"
Title.TextColor3 = Color3.fromRGB(200, 200, 255)
Title.TextSize = 22
Title.Font = Enum.Font.SourceSansBold
Title.Parent = Frame

local function CreateButton(text, yPos, callback)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0.9, 0, 0, 45)
    btn.Position = UDim2.new(0.05, 0, 0, yPos)
    btn.BackgroundColor3 = Color3.fromRGB(50, 50, 60)
    btn.TextColor3 = Color3.fromRGB(220, 220, 220)
    btn.Text = text
    btn.TextSize = 18
    btn.Font = Enum.Font.SourceSans
    btn.Parent = Frame
    
    btn.MouseButton1Click:Connect(function()
        callback()
        -- Pequeño feedback visual
        btn.BackgroundColor3 = Color3.fromRGB(70, 70, 90)
        task.wait(0.1)
        btn.BackgroundColor3 = Color3.fromRGB(50, 50, 60)
    end)
    
    return btn
end

-- Funciones principales --------------------------------------

local function toggleFly()
    flying = not flying
    
    if flying then
        local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        if not root then return end
        
        bodyGyro = Instance.new("BodyGyro")
        bodyGyro.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
        bodyGyro.P = 9e4
        bodyGyro.Parent = root
        
        bodyVelocity = Instance.new("BodyVelocity")
        bodyVelocity.MaxForce = Vector3.new(9e9, 9e9, 9e9)
        bodyVelocity.Velocity = Vector3.new(0,0,0)
        bodyVelocity.Parent = root
        
        RunService:BindToRenderStep("Fly", Enum.RenderPriority.Character.Value + 1, function()
            local cam = workspace.CurrentCamera
            local moveDirection = Vector3.new(0,0,0)
            
            if UserInputService:IsKeyDown(Enum.KeyCode.W) then
                moveDirection = moveDirection + cam.CFrame.LookVector
            end
            if UserInputService:IsKeyDown(Enum.KeyCode.S) then
                moveDirection = moveDirection - cam.CFrame.LookVector
            end
            if UserInputService:IsKeyDown(Enum.KeyCode.A) then
                moveDirection = moveDirection - cam.CFrame.RightVector
            end
            if UserInputService:IsKeyDown(Enum.KeyCode.D) then
                moveDirection = moveDirection + cam.CFrame.RightVector
            end
            if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
                moveDirection = moveDirection + Vector3.new(0,1,0)
            end
            if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then
                moveDirection = moveDirection - Vector3.new(0,1,0)
            end
            
            if moveDirection.Magnitude > 0 then
                moveDirection = moveDirection.Unit
            end
            
            bodyVelocity.Velocity = moveDirection * flySpeed
            bodyGyro.CFrame = cam.CFrame
        end)
    else
        if bodyVelocity then bodyVelocity:Destroy() end
        if bodyGyro then bodyGyro:Destroy() end
        RunService:UnbindFromRenderStep("Fly")
    end
end

local function toggleNoclip()
    noclipping = not noclipping
    
    if noclipping then
        RunService:BindToRenderStep("Noclip", Enum.RenderPriority.Character.Value, function()
            if LocalPlayer.Character then
                for _, part in pairs(LocalPlayer.Character:GetDescendants()) do
                    if part:IsA("BasePart") then
                        part.CanCollide = false
                    end
                end
            end
        end)
    else
        RunService:UnbindFromRenderStep("Noclip")
        -- Restaurar colisiones (opcional - algunos prefieren dejarlas desactivadas)
        if LocalPlayer.Character then
            for _, part in pairs(LocalPlayer.Character:GetDescendants()) do
                if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
                    part.CanCollide = true
                end
            end
        end
    end
end

local function toggleKillAura()
    killAuraEnabled = not killAuraEnabled
    
    if killAuraEnabled then
        spawn(function()
            while killAuraEnabled and task.wait(killAuraDelay) do
                if not LocalPlayer.Character or not LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then continue end
                
                local root = LocalPlayer.Character.HumanoidRootPart
                
                for _, player in pairs(Players:GetPlayers()) do
                    if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild("Humanoid") and player.Character.Humanoid.Health > 0 then
                        local targetRoot = player.Character:FindFirstChild("HumanoidRootPart") or player.Character:FindFirstChild("Torso") or player.Character:FindFirstChild("UpperTorso")
                        if targetRoot then
                            local distance = (root.Position - targetRoot.Position).Magnitude
                            if distance <= killAuraRange then
                                -- Método más compatible 2025-2026
                                pcall(function()
                                    player.Character.Humanoid:TakeDamage(1000)
                                end)
                            end
                        end
                    end
                end
            end
        end)
    end
end

-- Botones del menú
local y = 50

CreateButton("Velocidad 50", y, function()
    if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then
        LocalPlayer.Character.Humanoid.WalkSpeed = 50
        walkspeed = 50
    end
end); y = y + 55

CreateButton("Velocidad 100", y, function()
    if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then
        LocalPlayer.Character.Humanoid.WalkSpeed = 100
        walkspeed = 100
    end
end); y = y + 55

CreateButton("Fly: "..(flying and "ON" or "OFF"), y, function()
    toggleFly()
    -- Actualizar texto del botón (muy básico)
end); y = y + 55

CreateButton("Noclip: "..(noclipping and "ON" or "OFF"), y, function()
    toggleNoclip()
end); y = y + 55

CreateButton("Kill Aura: "..(killAuraEnabled and "ON" or "OFF"), y, function()
    toggleKillAura()
end); y = y + 55

CreateButton("Cerrar menú", y, function()
    ScreenGui:Destroy()
end)

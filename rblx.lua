local player = game.Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local root = character:WaitForChild("HumanoidRootPart")
local rs = game:GetService("ReplicatedStorage")

local actions = {"Punch1", "Punch2", "Punch3", "Punch4", "PunchDash"}
local remote = rs:FindFirstChild("CombatEvent", true) or rs:FindFirstChild("Hit", true)

_G.Aura = true

task.spawn(function()
    while G.Aura do
        for , enemy in pairs(game.Players:GetPlayers()) do
            if enemy ~= player and enemy.Character and enemy.Character:FindFirstChild("Humanoid") then
                local eRoot = enemy.Character:FindFirstChild("HumanoidRootPart")
                if eRoot and enemy.Character.Humanoid.Health > 0 then
                    local dist = (root.Position - eRoot.Position).Magnitude
                    if dist < 25 then
                        local oldCF = root.CFrame
                        root.CFrame = eRoot.CFrame * CFrame.new(0, 0, 1.5)

                        for _, anim in pairs(actions) do
                            if remote then
                                pcall(function()
                                    remote:FireServer(anim, enemy.Character)
                                end)
                            end
                        end

                        task.wait(0.05)
                        root.CFrame = oldCF
                    end
                end
            end
        end
        task.wait(0.1)
    end
end)

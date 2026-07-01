local Rayfield = loadstring(game:HttpGet('https://sirius.menu'))()

-- Create Window
local Window = Rayfield:CreateWindow({
   Name = "Elite Admin Panel",
   LoadingTitle = "Initializing Systems...",
   LoadingSubtitle = "by AI Assistant",
   ConfigurationSaving = { Enabled = false },
   KeySystem = false
})

-- Tabs
local SelfTab = Window:CreateTab("Self Mods", 4483362458)
local TargetTab = Window:CreateTab("Target Players", 4483362458)

-- --- GLOBAL STATES ---
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local localPlayer = Players.LocalPlayer

local infJumpEnabled = false
local localNoclipEnabled = false
local selectedPlayerName = ""

-- --- HELPER FUNCTIONS ---
local function getPlayerList()
    local tbl = {}
    for _, p in ipairs(Players:GetPlayers()) do
        table.insert(tbl, p.Name)
    end
    return tbl
end

-- ==========================================
-- TAB 1: SELF MODIFICATIONS
-- ==========================================

-- WalkSpeed Slider
SelfTab:CreateSlider({
   Name = "Walk Speed",
   Min = 16,
   Max = 250,
   CurrentValue = 16,
   Flag = "SpeedSlider",
   Callback = function(Value)
        if localPlayer.Character and localPlayer.Character:FindFirstChild("Humanoid") then
            localPlayer.Character.Humanoid.WalkSpeed = Value
        end
   end,
})

-- JumpPower Slider
SelfTab:CreateSlider({
   Name = "Jump Power",
   Min = 50,
   Max = 500,
   CurrentValue = 50,
   Flag = "JumpSlider",
   Callback = function(Value)
        if localPlayer.Character and localPlayer.Character:FindFirstChild("Humanoid") then
            localPlayer.Character.Humanoid.UseJumpPower = true
            localPlayer.Character.Humanoid.JumpPower = Value
        end
   end,
})

-- Infinite Jump Toggle
SelfTab:CreateToggle({
   Name = "Infinite Jump",
   CurrentValue = false,
   Flag = "InfJumpToggle",
   Callback = function(Value)
        infJumpEnabled = Value
   end,
})

game:GetService("UserInputService").JumpRequest:Connect(function()
    if infJumpEnabled and localPlayer.Character and localPlayer.Character:FindFirstChildOfClass("Humanoid") then
        localPlayer.Character:FindFirstChildOfClass("Humanoid"):ChangeState("Jumping")
    end
end)

-- Local Noclip Toggle
SelfTab:CreateToggle({
   Name = "Personal Noclip",
   CurrentValue = false,
   Flag = "NoclipToggle",
   Callback = function(Value)
        localNoclipEnabled = Value
   end,
})

RunService.Stepped:Connect(function()
    if localNoclipEnabled and localPlayer.Character then
        for _, part in ipairs(localPlayer.Character:GetDescendants()) do
            if part:IsA("BasePart") then
                part.CanCollide = false
            end
        end
    end
end)

-- God Mode Button
SelfTab:CreateButton({
   Name = "God Mode",
   Callback = function()
        local char = localPlayer.Character
        if char and char:FindFirstChild("Humanoid") then
            local maxHealth = char.Humanoid.MaxHealth
            -- Simple local health lock wrapper
            char.Humanoid.Health = maxHealth
            char.Humanoid.MaxHealth = math.huge
            char.Humanoid.Health = math.huge
            
            -- Re-lock on respawn
            localPlayer.CharacterAdded:Connect(function(newChar)
                local hum = newChar:WaitForChild("Humanoid")
                hum.MaxHealth = math.huge
                hum.Health = math.huge
            end)
            
            Rayfield:Notify({
               Name = "Success",
               Content = "God Mode Activated locally!",
               Duration = 3,
               Image = 4483362458,
            })
        end
   end,
})

-- ==========================================
-- TAB 2: TARGET PLAYER MODULES
-- ==========================================

-- Player Selector Dropdown
local PlayerDropdown = TargetTab:CreateDropdown({
   Name = "Select Target Player",
   Options = getPlayerList(),
   CurrentOption = {""},
   MultipleOptions = false,
   Flag = "TargetDropdown",
   Callback = function(Options)
        selectedPlayerName = Options[1]
   end,
})

-- Auto-refresh target list when users join/leave
Players.PlayerAdded:Connect(function()
    PlayerDropdown:Refresh(getPlayerList(), true)
end)
Players.PlayerRemoving:Connect(function()
    PlayerDropdown:Refresh(getPlayerList(), true)
end)

-- Kill Target Button
TargetTab:CreateButton({
   Name = "Kill Selected Player",
   Callback = function()
        local target = Players:FindFirstChild(selectedPlayerName)
        if target and target.Character and target.Character:FindFirstChild("Humanoid") then
            -- Note: Requires execution permissions or server-ownership to kill others in a live public server
            target.Character.Humanoid.Health = 0
        else
            Rayfield:Notify({ Name = "Error", Content = "Target not found or dead.", Duration = 2 })
        end
   end,
})

-- Teleport to Target Button
TargetTab:CreateButton({
   Name = "Teleport to Player",
   Callback = function()
        local target = Players:FindFirstChild(selectedPlayerName)
        if target and target.Character and target.Character:FindFirstChild("HumanoidRootPart") and localPlayer.Character and localPlayer.Character:FindFirstChild("HumanoidRootPart") then
            localPlayer.Character.HumanoidRootPart.CFrame = target.Character.HumanoidRootPart.CFrame * CFrame.new(0, 0, -3)
        else
            Rayfield:Notify({ Name = "Error", Content = "Cannot resolve target position.", Duration = 2 })
        end
   end,
})

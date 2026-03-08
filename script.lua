local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera

local aiming = false
local espEnabled = false

local Window = Rayfield:CreateWindow({
   Name = "Camera Lock + ESP",
   LoadingTitle = "Rayfield Interface",
   LoadingSubtitle = "by Charz",
   ConfigurationSaving = {
      Enabled = false
   }
})

local Tab = Window:CreateTab("Main", 4483362458)

-- FIND NEAREST HEAD
local function getNearestHead()
    local nearest = nil
    local shortest = math.huge

    for _, plr in pairs(Players:GetPlayers()) do
        if plr ~= player and plr.Character and plr.Character:FindFirstChild("Head") then
            local head = plr.Character.Head
            local distance = (head.Position - camera.CFrame.Position).Magnitude

            if distance < shortest then
                shortest = distance
                nearest = head
            end
        end
    end

    return nearest
end

-- HEAD LOCK TOGGLE
Tab:CreateToggle({
   Name = "Lock Camera To Nearest Head",
   CurrentValue = false,
   Flag = "HeadLockToggle",
   Callback = function(Value)
        aiming = Value

        if aiming then
            RunService:BindToRenderStep("HeadLock", Enum.RenderPriority.Camera.Value + 1, function()
                local head = getNearestHead()
                if head then
                    camera.CFrame = CFrame.new(camera.CFrame.Position, head.Position)
                end
            end)
        else
            RunService:UnbindFromRenderStep("HeadLock")
        end
   end,
})

-- ESP FUNCTION
local function createESP(plr)
    if plr ~= player and plr.Character and not plr.Character:FindFirstChild("ESPHighlight") then
        local highlight = Instance.new("Highlight")
        highlight.Name = "ESPHighlight"
        highlight.FillColor = Color3.fromRGB(255, 255, 0)
        highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
        highlight.FillTransparency = 0.5
        highlight.Parent = plr.Character
    end
end

local function removeESP(plr)
    if plr.Character and plr.Character:FindFirstChild("ESPHighlight") then
        plr.Character.ESPHighlight:Destroy()
    end
end

-- ESP TOGGLE
Tab:CreateToggle({
   Name = "Player ESP",
   CurrentValue = false,
   Flag = "ESPToggle",
   Callback = function(Value)
        espEnabled = Value

        if espEnabled then
            for _, plr in pairs(Players:GetPlayers()) do
                createESP(plr)
            end
        else
            for _, plr in pairs(Players:GetPlayers()) do
                removeESP(plr)
            end
        end
   end,
})

-- PLAYER JOIN SUPPORT
Players.PlayerAdded:Connect(function(plr)
    plr.CharacterAdded:Connect(function()
        if espEnabled then
            task.wait(1)
            createESP(plr)
        end
    end)
end)

local originalTransparency = {}
local xray = false

Tab:CreateButton({
   Name = "Toggle X-Ray",
   Callback = function()

        xray = not xray

        for _, obj in pairs(workspace:GetDescendants()) do
            if obj:IsA("BasePart") and not obj:IsDescendantOf(game.Players.LocalPlayer.Character) then
                
                if xray then
                    if originalTransparency[obj] == nil then
                        originalTransparency[obj] = obj.Transparency
                    end
                    obj.Transparency = 0.5
                else
                    if originalTransparency[obj] then
                        obj.Transparency = originalTransparency[obj]
                    end
                end

            end
        end

   end,
})

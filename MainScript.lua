‎--// Services
‎local Players = game:GetService("Players")
‎local RunService = game:GetService("RunService")
‎local Camera = workspace.CurrentCamera
‎local LocalPlayer = Players.LocalPlayer
‎
‎--// Rayfield Setup (official tutorial style)
‎local Rayfield = loadstring(game:HttpGet("https://sirius.menu/rayfield"))()
‎
‎local Window = Rayfield:CreateWindow({
‎    Name = "Aim Assist",
‎    LoadingTitle = "Rayfield Interface Suite",
‎    LoadingSubtitle = "Mobile Aim Assist Settings"
‎})
‎
‎local Tab = Window:CreateTab("Aim Assist")
‎
‎-- UI Elements (following Rayfield docs)
‎local AimAssistEnabled = Tab:CreateToggle({
‎    Name = "Aim Assist Enabled",
‎    CurrentValue = false,
‎    Callback = function(Value)
‎        print("Aim Assist:", Value)
‎    end
‎})
‎
‎local TeamCheck = Tab:CreateToggle({
‎    Name = "Team Check",
‎    CurrentValue = false,
‎    Callback = function(Value)
‎        print("Team Check:", Value)
‎    end
‎})
‎
‎local LineOfSight = Tab:CreateToggle({
‎    Name = "Line of Sight",
‎    CurrentValue = false,
‎    Callback = function(Value)
‎        print("Line of Sight:", Value)
‎    end
‎})
‎
‎local ShowFOV = Tab:CreateToggle({
‎    Name = "Show FOV",
‎    CurrentValue = true,
‎    Callback = function(Value)
‎        fovFrame.Visible = Value
‎    end
‎})
‎
‎local FOVSlider = Tab:CreateSlider({
‎    Name = "FOV",
‎    Range = {10,500},
‎    CurrentValue = 150,
‎    Callback = function(Value)
‎        fovFrame.Size = UDim2.new(0, Value*2, 0, Value*2)
‎    end
‎})
‎
‎local SmoothnessSlider = Tab:CreateSlider({
‎    Name = "Smoothness",
‎    Range = {0,100},
‎    CurrentValue = 50,
‎    Callback = function(Value)
‎        print("Smoothness:", Value)
‎    end
‎})
‎
‎local TargetDropdown = Tab:CreateDropdown({
‎    Name = "Target Part",
‎    Options = {"Head","HumanoidRootPart","Torso"},
‎    CurrentOption = "Head",
‎    Callback = function(Option)
‎        print("Target Part:", Option)
‎    end
‎})
‎
‎local Keybind = Tab:CreateKeybind({
‎    Name = "Toggle Aim Assist",
‎    CurrentKeybind = "ButtonX", -- Example: map to a mobile button
‎    OnKeyPressed = function()
‎        AimAssistEnabled:Set(not AimAssistEnabled.CurrentValue)
‎    end
‎})
‎
‎--// FOV Circle (ScreenGui for mobile)
‎local screenGui = Instance.new("ScreenGui", LocalPlayer:WaitForChild("PlayerGui"))
‎local fovFrame = Instance.new("Frame", screenGui)
‎fovFrame.AnchorPoint = Vector2.new(0.5,0.5)
‎fovFrame.Position = UDim2.new(0.5,0,0.5,0)
‎fovFrame.Size = UDim2.new(0, FOVSlider.CurrentValue*2, 0, FOVSlider.CurrentValue*2)
‎fovFrame.BackgroundTransparency = 1
‎local uiCorner = Instance.new("UICorner", fovFrame)
‎uiCorner.CornerRadius = UDim.new(1,0)
‎local uiStroke = Instance.new("UIStroke", fovFrame)
‎uiStroke.Thickness = 2
‎uiStroke.Color = Color3.fromRGB(0,255,0)
‎
‎--// Aim Assist Logic
‎local function getClosestTarget()
‎    local closest, closestAngle = nil, math.huge
‎    local camLook = Camera.CFrame.LookVector
‎
‎    for _, player in ipairs(Players:GetPlayers()) do
‎        if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
‎            if TeamCheck.CurrentValue and player.Team == LocalPlayer.Team then
‎                continue
‎            end
‎
‎            local part = player.Character:FindFirstChild(TargetDropdown.CurrentOption)
‎            if part then
‎                local dir = (part.Position - Camera.CFrame.Position).Unit
‎                local angle = math.deg(math.acos(camLook:Dot(dir)))
‎
‎                if angle <= FOVSlider.CurrentValue and angle < closestAngle then
‎                    if LineOfSight.CurrentValue then
‎                        local ray = workspace:Raycast(Camera.CFrame.Position, dir * 1000)
‎                        if ray and ray.Instance:IsDescendantOf(player.Character) then
‎                            closest, closestAngle = part, angle
‎                        end
‎                    else
‎                        closest, closestAngle = part, angle
‎                    end
‎                end
‎            end
‎        end
‎    end
‎    return closest
‎end
‎
‎-- Smooth camera adjustment
‎RunService.RenderStepped:Connect(function()
‎    if AimAssistEnabled.CurrentValue then
‎        local target = getClosestTarget()
‎        if target then
‎            local smoothFactor = SmoothnessSlider.CurrentValue / 100
‎            Camera.CFrame = Camera.CFrame:Lerp(CFrame.new(Camera.CFrame.Position, target.Position), smoothFactor)
‎        end
‎    end
‎end)
‎

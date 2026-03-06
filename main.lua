local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local VirtualInputManager = game:GetService("VirtualInputManager")
local LocalPlayer = Players.LocalPlayer
local Mouse = LocalPlayer:GetMouse()

local AwaitingMobileTP = false
local MobileTPBtn = nil 

local titdz = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

local Window = titdz:CreateWindow({
    Name = "Titdz PVP",
    LoadingTitle = "Đang tải Titdz Hub...",
    LoadingSubtitle = "Sinh Tồn & PVP",
    ConfigurationSaving = {
        Enabled = true,
        FolderName = "TitdzConfig",
        FileName = "TitdzPVP"
    },
    KeySystem = false,
    Keybind = Enum.KeyCode.RightControl
})

task.spawn(function()
    task.wait(3)
    pcall(function()
        local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
        local found = false
        for _, desc in pairs(PlayerGui:GetDescendants()) do
            if desc:IsA("TextLabel") and (string.find(desc.Text, "Camera Shake") or string.find(desc.Text, "CameraShake")) then
                local container = desc.Parent
                if container then
                    for _, btn in pairs(container:GetDescendants()) do
                        if (btn:IsA("TextButton") or btn:IsA("ImageButton")) and (btn.Name == "Off" or (btn:FindFirstChild("TextLabel") and btn.TextLabel.Text == "Off") or (btn:IsA("TextButton") and btn.Text == "Off")) then
                            for _, connection in pairs(getconnections(btn.MouseButton1Click)) do connection:Fire() end
                            if btn.AbsolutePosition.X > 0 then
                                VirtualInputManager:SendMouseButtonEvent(btn.AbsolutePosition.X + 5, btn.AbsolutePosition.Y + 5, 0, true, game, 1)
                                task.wait(0.05)
                                VirtualInputManager:SendMouseButtonEvent(btn.AbsolutePosition.X + 5, btn.AbsolutePosition.Y + 5, 0, false, game, 1)
                            end
                            titdz:Notify({Title = "Titdz Hub", Content = "Đã tắt rung màn hình", Duration = 5})
                            found = true
                            break
                        end
                    end
                end
            end
            if found then break end
        end
    end)
end)

local TabEscape = Window:CreateTab("Sinh Tồn", 4483362458)

local EscapeConfig = {
    Enabled = false,
    TriggerPercent = 15,
    SkyHeight = 4000,
    MaxHoldTime = 100,
    IsEscaping = false
}

function CreatePlatform(position)
    local p = Instance.new("Part")
    p.Name = "SafeHaven"
    p.Size = Vector3.new(50, 1, 50)
    p.Position = position - Vector3.new(0, 3, 0)
    p.Anchored = true
    p.Transparency = 0.5
    p.Color = Color3.fromRGB(0, 255, 0)
    p.Material = Enum.Material.Neon
    p.Parent = workspace
    return p
end

TabEscape:CreateToggle({
    Name = "Auto Bay Lên Trời Khi Máu Yếu (Auto Escape)",
    CurrentValue = false,
    Flag = "AutoEscape",
    Callback = function(Value) EscapeConfig.Enabled = Value end,
})

TabEscape:CreateSlider({
    Name = "Mức máu báo động (%)",
    Range = {1, 99},
    Increment = 1,
    CurrentValue = 15,
    Flag = "EscapeHP",
    Callback = function(Value) EscapeConfig.TriggerPercent = Value end,
})

TabEscape:CreateSlider({
    Name = "Độ cao tùy chỉnh",
    Range = {500, 10000},
    Increment = 100,
    CurrentValue = 4000,
    Flag = "EscapeHeight",
    Callback = function(Value) EscapeConfig.SkyHeight = Value end,
})

RunService.Heartbeat:Connect(function()
    if not EscapeConfig.Enabled or EscapeConfig.IsEscaping then return end
    local Char = LocalPlayer.Character
    if not Char then return end
    local Hum = Char:FindFirstChild("Humanoid")
    local Root = Char:FindFirstChild("HumanoidRootPart")
    
    if Hum and Root and Hum.Health > 0 then
        local HpPercent = (Hum.Health / Hum.MaxHealth) * 100
        if HpPercent <= EscapeConfig.TriggerPercent then
            EscapeConfig.IsEscaping = true
            local OriginalPos = Root.Position
            local SafePos = Vector3.new(OriginalPos.X, OriginalPos.Y + EscapeConfig.SkyHeight, OriginalPos.Z)
            
            Root.CFrame = CFrame.new(SafePos)
            titdz:Notify({Title = "Cảnh Báo", Content = "Máu yếu! Đang bỏ chạy...", Duration = 3})
            
            local Platform = CreatePlatform(SafePos)
            local StartTime = tick()
            
            task.spawn(function()
                while (tick() - StartTime) < EscapeConfig.MaxHoldTime do
                    task.wait()
                    if not LocalPlayer.Character or not LocalPlayer.Character:FindFirstChild("Humanoid") then break end
                    local CurrentHum = LocalPlayer.Character.Humanoid
                    local CurrentRoot = LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                    local CurrentHpPercent = (CurrentHum.Health / CurrentHum.MaxHealth) * 100
                    
                    if CurrentHpPercent > EscapeConfig.TriggerPercent then
                        titdz:Notify({Title = "An Toàn", Content = "Đã hồi đủ lượng máu!", Duration = 3})
                        break
                    end
                    
                    if CurrentRoot and (CurrentRoot.Position.Y < (SafePos.Y - 20)) then
                        CurrentRoot.CFrame = CFrame.new(SafePos)
                        CurrentRoot.Velocity = Vector3.new(0,0,0)
                    end
                end
                if Platform then Platform:Destroy() end
                EscapeConfig.IsEscaping = false
            end)
        end
    end
end)

local TabMovement = Window:CreateTab("Di Chuyển", 4483345998)

local MoveConfig = {
    SpeedEnabled = false,
    SpeedValue = 50,
    JumpEnabled = false,
    NoclipEnabled = false
}

TabMovement:CreateToggle({
    Name = "Hack Tốc Độ (Speed)",
    CurrentValue = false,
    Flag = "SpeedToggle",
    Callback = function(Value) MoveConfig.SpeedEnabled = Value end,
})

TabMovement:CreateSlider({
    Name = "Mức Tốc Độ",
    Range = {16, 300},
    Increment = 1,
    CurrentValue = 50,
    Flag = "SpeedVal",
    Callback = function(Value) MoveConfig.SpeedValue = Value end,
})

TabMovement:CreateToggle({
    Name = "Nhảy Vô Hạn",
    CurrentValue = false,
    Flag = "InfJump",
    Callback = function(Value) MoveConfig.JumpEnabled = Value end,
})

TabMovement:CreateToggle({
    Name = "Đi Xuyên Tường (Noclip)",
    CurrentValue = false,
    Flag = "Noclip",
    Callback = function(Value) MoveConfig.NoclipEnabled = Value end,
})

RunService.Heartbeat:Connect(function(deltaTime)
    if MoveConfig.SpeedEnabled then
        local char = LocalPlayer.Character
        if char and char:FindFirstChild("Humanoid") and char:FindFirstChild("HumanoidRootPart") then
            local moveDir = char.Humanoid.MoveDirection
            if moveDir.Magnitude > 0 then
                local extraSpeed = math.max(0, MoveConfig.SpeedValue - 16)
                char.HumanoidRootPart.CFrame = char.HumanoidRootPart.CFrame + (moveDir * (extraSpeed * deltaTime))
            end
        end
    end
end)

UserInputService.JumpRequest:Connect(function()
    if MoveConfig.JumpEnabled then
        local char = LocalPlayer.Character
        if char and char:FindFirstChild("Humanoid") then
            char.Humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
        end
    end
end)

RunService.Stepped:Connect(function()
    local char = LocalPlayer.Character
    if MoveConfig.NoclipEnabled and char then
        for _, part in pairs(char:GetDescendants()) do
            if part:IsA("BasePart") and part.CanCollide then
                part.CanCollide = false
            end
        end
    end
end)

local TabVisuals = Window:CreateTab("Định Vị Người Chơi (ESP)", 4483362458)

local ESPEnabled = false

TabVisuals:CreateToggle({
    Name = "Hiển thị Tên & Cấp Độ",
    CurrentValue = false,
    Flag = "ESP",
    Callback = function(Value)
        ESPEnabled = Value
        if not Value then
            for _, v in pairs(workspace:GetDescendants()) do
                if v.Name == "BolatitESP" or v.Name == "BolatitName" then
                    v:Destroy()
                end
            end
        end
    end,
})

RunService.RenderStepped:Connect(function()
    if not ESPEnabled then return end
    
    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild("HumanoidRootPart") and player.Character:FindFirstChild("Humanoid") and player.Character.Humanoid.Health > 0 then
            local char = player.Character
            local rootPart = char:FindFirstChild("HumanoidRootPart")
            
            if not char:FindFirstChild("BolatitESP") then
                local hl = Instance.new("Highlight")
                hl.Name = "BolatitESP"
                hl.Adornee = char
                hl.FillColor = Color3.fromRGB(255, 0, 0)
                hl.OutlineColor = Color3.fromRGB(255, 255, 255)
                hl.FillTransparency = 0.5
                hl.OutlineTransparency = 0
                hl.Parent = char
                
                local bg = Instance.new("BillboardGui")
                bg.Name = "BolatitName"
                bg.Adornee = rootPart 
                bg.Size = UDim2.new(0, 100, 0, 50)
                bg.StudsOffset = Vector3.new(0, 0, 0) 
                bg.AlwaysOnTop = true
                bg.Parent = rootPart
                
                local txt = Instance.new("TextLabel")
                txt.Size = UDim2.new(1, 0, 1, 0)
                txt.BackgroundTransparency = 1
                txt.Font = Enum.Font.GothamBold
                txt.TextSize = 10 
                txt.TextColor3 = Color3.fromRGB(255, 255, 255)
                txt.TextStrokeTransparency = 0 
                txt.Parent = bg
            end
            
            local bg = rootPart and rootPart:FindFirstChild("BolatitName")
            if bg and bg:FindFirstChild("TextLabel") and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
                local dist = math.floor((LocalPlayer.Character.HumanoidRootPart.Position - rootPart.Position).Magnitude)
                local level = "???"
                if player:FindFirstChild("leaderstats") and player.leaderstats:FindFirstChild("Level") then
                    level = player.leaderstats.Level.Value
                elseif player:FindFirstChild("Data") and player.Data:FindFirstChild("Level") then
                    level = player.Data.Level.Value
                end
                
                bg.TextLabel.Text = string.format("%s [Lv.%s]\n[%sm]", player.Name, tostring(level), tostring(dist))
                
                if dist < 100 then
                    bg.TextLabel.TextColor3 = Color3.fromRGB(255, 100, 100)
                else
                    bg.TextLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
                end
            end
        end
    end
end)

local TabBF = Window:CreateTab("Blox Fruits", 4483362458)

local ClickTPEnabled = false
local WalkOnWaterEnabled = false

TabBF:CreateToggle({
    Name = "Teleport vô hạn (Click TP)",
    CurrentValue = false,
    Flag = "Teleport",
    Callback = function(Value)
        ClickTPEnabled = Value
        if Value then
            titdz:Notify({Title = "Hướng Dẫn", Content = "PC: Bấm R | MB: Bấm nút TP", Duration = 5})
        else
            AwaitingMobileTP = false
            if MobileTPBtn then
                MobileTPBtn.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
                MobileTPBtn.Text = "🎯 TP"
            end
        end
    end,
})

TabBF:CreateToggle({
    Name = "Đi Trên Mặt Nước",
    CurrentValue = false,
    Flag = "WaterWalk",
    Callback = function(Value)
        WalkOnWaterEnabled = Value
        for _, v in pairs(workspace:GetDescendants()) do
            if v.Name == "Water" and v:IsA("BasePart") then
                v.CanCollide = Value
            end
        end
    end,
})

workspace.DescendantAdded:Connect(function(v)
    if WalkOnWaterEnabled and v.Name == "Water" and v:IsA("BasePart") then
        task.wait(0.1)
        v.CanCollide = true
    end
end)

TabBF:CreateButton({
    Name = "Xóa Dung Nham (Remove Lava)",
    Callback = function()
        for _, v in pairs(workspace:GetDescendants()) do
            if (v.Name == "Lava" or v.Name == "lava" or v.Name == "LavaHitbox") and v:IsA("BasePart") then
                v:Destroy()
            end
        end
        titdz:Notify({Title = "Thành Công", Content = "Đã xóa toàn bộ dung nham!", Duration = 3})
    end,
})

UserInputService.InputBegan:Connect(function(input, gp)
    if not ClickTPEnabled then return end
    
    if input.KeyCode == Enum.KeyCode.R then
        local char = LocalPlayer.Character
        if char and char:FindFirstChild("HumanoidRootPart") and Mouse.Hit then
            char.HumanoidRootPart.CFrame = CFrame.new(Mouse.Hit.Position + Vector3.new(0, 5, 0))
        end
    end
    
    if AwaitingMobileTP and (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1) then
        if gp then return end 
        local char = LocalPlayer.Character
        if char and char:FindFirstChild("HumanoidRootPart") and Mouse.Hit then
            char.HumanoidRootPart.CFrame = CFrame.new(Mouse.Hit.Position + Vector3.new(0, 5, 0))
            AwaitingMobileTP = false
            if MobileTPBtn then
                MobileTPBtn.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
                MobileTPBtn.Text = "🎯 TP"
            end
        end
    end
end)

if UserInputService.TouchEnabled then
    local ScreenGui = Instance.new("ScreenGui")
    ScreenGui.Name = "MobileToggleMenu"
    ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    
    if pcall(function() ScreenGui.Parent = game:GetService("CoreGui") end) then
    else
        ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
    end

    local ToggleBtn = Instance.new("TextButton")
    ToggleBtn.Name = "ToggleBtn"
    ToggleBtn.Parent = ScreenGui
    ToggleBtn.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
    ToggleBtn.Position = UDim2.new(0.1, 0, 0.1, 0)
    ToggleBtn.Size = UDim2.new(0, 45, 0, 45)
    ToggleBtn.Font = Enum.Font.GothamBold
    ToggleBtn.Text = "titdz"
    ToggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    ToggleBtn.TextSize = 12
    ToggleBtn.AutoButtonColor = false
    
    local UICorner = Instance.new("UICorner")
    UICorner.CornerRadius = UDim.new(1, 0)
    UICorner.Parent = ToggleBtn
    local UIStroke = Instance.new("UIStroke")
    UIStroke.Thickness = 2.5
    UIStroke.Parent = ToggleBtn
    
    task.spawn(function()
        while task.wait() do
            UIStroke.Color = Color3.fromHSV(tick() % 3 / 3, 1, 1)
        end
    end)

    local dragging = false
    local dragInput, dragStart, startPos
    local function update(input)
        local delta = input.Position - dragStart
        ToggleBtn.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
    ToggleBtn.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = ToggleBtn.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    ToggleBtn.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then dragInput = input end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if input == dragInput and dragging then update(input) end
    end)
    
    local clickTime = 0
    ToggleBtn.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then clickTime = tick() end
    end)
    ToggleBtn.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            if tick() - clickTime < 0.25 then
                VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.RightControl, false, game)
                task.wait()
                VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.RightControl, false, game)
            end
        end
    end)
    
    MobileTPBtn = Instance.new("TextButton")
    MobileTPBtn.Name = "TeleportBtn"
    MobileTPBtn.Parent = ScreenGui
    MobileTPBtn.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
    MobileTPBtn.Position = UDim2.new(0.1, 0, 0.1, 55) 
    MobileTPBtn.Size = UDim2.new(0, 45, 0, 45)
    MobileTPBtn.Font = Enum.Font.GothamBold
    MobileTPBtn.Text = "🎯 TP"
    MobileTPBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    MobileTPBtn.TextSize = 12
    MobileTPBtn.AutoButtonColor = false
    
    local UICornerTP = Instance.new("UICorner")
    UICornerTP.CornerRadius = UDim.new(1, 0)
    UICornerTP.Parent = MobileTPBtn
    local UIStrokeTP = Instance.new("UIStroke")
    UIStrokeTP.Thickness = 2.5
    UIStrokeTP.Parent = MobileTPBtn
    
    task.spawn(function()
        while task.wait() do
            UIStrokeTP.Color = Color3.fromHSV(tick() % 3 / 3, 1, 1)
        end
    end)

    local draggingTP = false
    local dragInputTP, dragStartTP, startPosTP
    local function updateTP(input)
        local delta = input.Position - dragStartTP
        MobileTPBtn.Position = UDim2.new(startPosTP.X.Scale, startPosTP.X.Offset + delta.X, startPosTP.Y.Scale, startPosTP.Y.Offset + delta.Y)
    end
    MobileTPBtn.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            draggingTP = true
            dragStartTP = input.Position
            startPosTP = MobileTPBtn.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then draggingTP = false end
            end)
        end
    end)
    MobileTPBtn.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then dragInputTP = input end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if input == dragInputTP and draggingTP then updateTP(input) end
    end)

    local clickTimeTP = 0
    MobileTPBtn.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then clickTimeTP = tick() end
    end)
    MobileTPBtn.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            if tick() - clickTimeTP < 0.25 then
                if not ClickTPEnabled then
                    titdz:Notify({Title = "Lỗi", Content = "Hãy bật Dịch Chuyển Vô Hạn!", Duration = 3})
                    return
                end
                AwaitingMobileTP = not AwaitingMobileTP
                if AwaitingMobileTP then
                    MobileTPBtn.BackgroundColor3 = Color3.fromRGB(0, 150, 0) 
                    MobileTPBtn.Text = "BẤM!"
                else
                    MobileTPBtn.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
                    MobileTPBtn.Text = "🎯 TP"
                end
            end
        end
    end)
end

titdz:LoadConfiguration()

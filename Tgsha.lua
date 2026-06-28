-- Legend of Speed | By Fantom (Optimized for Delta)
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer

local Settings = {
    AutoFarm = false,
    AutoRebirth = false,
}

local function startAutoFarm()
    task.spawn(function()
        -- ОПТИМИЗАЦИЯ 1: Кэшируем RemoteEvents один раз, чтобы не лагало
        local farmRemotes = {}
        for _, remote in ipairs(game:GetDescendants()) do
            if remote:IsA("RemoteEvent") then
                local n = remote.Name:lower()
                if n:find("collect") or n:find("ring") or n:find("step") or n:find("touch") then
                    table.insert(farmRemotes, remote)
                end
            end
        end

        while Settings.AutoFarm do
            pcall(function()
                -- Вызываем закэшированные события
                for _, remote in ipairs(farmRemotes) do
                    if not Settings.AutoFarm then break end
                    pcall(function() remote:FireServer() end)
                end

                local char = LocalPlayer.Character
                local hrp = char and char:FindFirstChild("HumanoidRootPart")
                if hrp then
                    -- ОПТИМИЗАЦИЯ 2: Безопасный перебор карты с микро-задержками (чтобы Delta не крашилась)
                    local descendants = workspace:GetDescendants()
                    for i, obj in ipairs(descendants) do
                        if not Settings.AutoFarm then break end
                        
                        -- Даем экзекьютору "вздохнуть" каждые 200 объектов
                        if i % 200 == 0 then task.wait() end 

                        if obj:IsA("BasePart") then
                            local n = obj.Name:lower()
                            -- Добавил "orb", так как в Legend of Speed собирают сферы
                            if n:find("ring") or n:find("step") or n:find("hoop") or n:find("collect") or n:find("orb") then
                                pcall(function()
                                    hrp.CFrame = CFrame.new(obj.Position + Vector3.new(0, 3, 0))
                                end)
                                task.wait(0.05)
                            end
                        end
                    end
                end
            end)
            task.wait(0.1) -- Увеличенная задержка цикла для стабильности мобильных устройств
        end
    end)
end

local function stopAutoFarm()
    Settings.AutoFarm = false
end

-- ScreenGui
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "FantomMenu"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

-- ОПТИМИЗАЦИЯ 3: Безопасное размещение GUI для обхода античитов
local success, coreGui = pcall(function() return game:GetService("CoreGui") end)
ScreenGui.Parent = (gethui and gethui()) or (success and coreGui) or LocalPlayer:WaitForChild("PlayerGui")

-- Главный фрейм 40% экрана
local Main = Instance.new("Frame")
Main.Size = UDim2.new(0.40, 0, 0.72, 0)
Main.Position = UDim2.new(0.30, 0, 0.14, 0)
Main.BackgroundColor3 = Color3.fromRGB(10, 6, 1)
Main.BackgroundTransparency = 0.08
Main.BorderSizePixel = 0
Main.Active = true
Main.Draggable = true
Main.ZIndex = 10
Main.ClipsDescendants = true
Main.Visible = true
Main.Parent = ScreenGui
Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 18)

local mainStroke = Instance.new("UIStroke")
mainStroke.Color = Color3.fromRGB(255, 185, 0)
mainStroke.Thickness = 2
mainStroke.Transparency = 0.1
mainStroke.Parent = Main

local mainGrad = Instance.new("UIGradient")
mainGrad.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0,   Color3.fromRGB(85, 42, 0)),
    ColorSequenceKeypoint.new(0.35, Color3.fromRGB(10, 6, 1)),
    ColorSequenceKeypoint.new(0.65, Color3.fromRGB(10, 6, 1)),
    ColorSequenceKeypoint.new(1,   Color3.fromRGB(55, 27, 0)),
})
mainGrad.Rotation = 135
mainGrad.Parent = Main

-- Шапка
local Header = Instance.new("Frame")
Header.Size = UDim2.new(1, 0, 0.16, 0)
Header.Position = UDim2.new(0, 0, 0, 0)
Header.BackgroundColor3 = Color3.fromRGB(130, 65, 0)
Header.BackgroundTransparency = 0.08
Header.BorderSizePixel = 0
Header.ZIndex = 11
Header.Parent = Main
Instance.new("UICorner", Header).CornerRadius = UDim.new(0, 18)

local headerGrad = Instance.new("UIGradient")
headerGrad.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 155, 0)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(100, 45, 0)),
})
headerGrad.Rotation = 90
headerGrad.Parent = Header

local HeaderIcon = Instance.new("TextLabel")
HeaderIcon.Size = UDim2.new(0.12, 0, 0.9, 0)
HeaderIcon.Position = UDim2.new(0.02, 0, 0.05, 0)
HeaderIcon.BackgroundTransparency = 1
HeaderIcon.Text = "⚡"
HeaderIcon.TextScaled = true
HeaderIcon.Font = Enum.Font.GothamBold
HeaderIcon.ZIndex = 12
HeaderIcon.Parent = Header

local TitleLbl = Instance.new("TextLabel")
TitleLbl.Size = UDim2.new(0.70, 0, 0.50, 0)
TitleLbl.Position = UDim2.new(0.15, 0, 0.04, 0)
TitleLbl.BackgroundTransparency = 1
TitleLbl.Text = "LEGEND OF SPEED"
TitleLbl.TextColor3 = Color3.fromRGB(255, 245, 200)
TitleLbl.TextScaled = true
TitleLbl.Font = Enum.Font.GothamBold
TitleLbl.TextXAlignment = Enum.TextXAlignment.Left
TitleLbl.ZIndex = 12
TitleLbl.Parent = Header

local ByLbl = Instance.new("TextLabel")
ByLbl.Size = UDim2.new(0.70, 0, 0.36, 0)
ByLbl.Position = UDim2.new(0.15, 0, 0.56, 0)
ByLbl.BackgroundTransparency = 1
ByLbl.Text = "✦ by Fantom ✦"
ByLbl.TextColor3 = Color3.fromRGB(255, 195, 70)
ByLbl.TextScaled = true
ByLbl.Font = Enum.Font.GothamBoldItalic
ByLbl.TextXAlignment = Enum.TextXAlignment.Left
ByLbl.ZIndex = 12
ByLbl.Parent = Header

-- Разделитель
local Div = Instance.new("Frame")
Div.Size = UDim2.new(0.88, 0, 0, 1)
Div.Position = UDim2.new(0.06, 0, 0.17, 0)
Div.BackgroundColor3 = Color3.fromRGB(255, 160, 0)
Div.BackgroundTransparency = 0.4
Div.BorderSizePixel = 0
Div.ZIndex = 11
Div.Parent = Main

-- Скролл
local ScrollFrame = Instance.new("ScrollingFrame")
ScrollFrame.Size = UDim2.new(0.90, 0, 0.62, 0)
ScrollFrame.Position = UDim2.new(0.05, 0, 0.19, 0)
ScrollFrame.BackgroundTransparency = 1
ScrollFrame.BorderSizePixel = 0
ScrollFrame.ScrollBarThickness = 3
ScrollFrame.ScrollBarImageColor3 = Color3.fromRGB(255, 155, 0)
ScrollFrame.ZIndex = 11
ScrollFrame.Parent = Main

local List = Instance.new("UIListLayout")
List.Padding = UDim.new(0, 10)
List.Parent = ScrollFrame

List:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
    ScrollFrame.CanvasSize = UDim2.new(0, 0, 0, List.AbsoluteContentSize.Y + 12)
end)

local StatusLbl

local function MakeToggle(emoji, label, desc, key, onToggle)
    local card = Instance.new("Frame")
    card.Size = UDim2.new(1, 0, 0, 80)
    card.BackgroundColor3 = Color3.fromRGB(20, 12, 2)
    card.BackgroundTransparency = 0.12
    card.BorderSizePixel = 0
    card.ZIndex = 12
    card.Parent = ScrollFrame
    Instance.new("UICorner", card).CornerRadius = UDim.new(0, 13)

    local cardStroke = Instance.new("UIStroke")
    cardStroke.Color = Color3.fromRGB(150, 75, 0)
    cardStroke.Thickness = 1.5
    cardStroke.Transparency = 0.45
    cardStroke.Parent = card

    local emojiLbl = Instance.new("TextLabel")
    emojiLbl.Size = UDim2.new(0.14, 0, 0.75, 0)
    emojiLbl.Position = UDim2.new(0.02, 0, 0.12, 0)
    emojiLbl.BackgroundTransparency = 1
    emojiLbl.Text = emoji
    emojiLbl.TextScaled = true
    emojiLbl.ZIndex = 13
    emojiLbl.Parent = card

    local nameLbl = Instance.new("TextLabel")
    nameLbl.Size = UDim2.new(0.62, 0, 0.44, 0)
    nameLbl.Position = UDim2.new(0.17, 0, 0.06, 0)
    nameLbl.BackgroundTransparency = 1
    nameLbl.Text = label
    nameLbl.TextColor3 = Color3.fromRGB(255, 220, 130)
    nameLbl.TextScaled = true
    nameLbl.Font = Enum.Font.GothamBold
    nameLbl.TextXAlignment = Enum.TextXAlignment.Left
    nameLbl.ZIndex = 13
    nameLbl.Parent = card

    local descLbl = Instance.new("TextLabel")
    descLbl.Size = UDim2.new(0.62, 0, 0.36, 0)
    descLbl.Position = UDim2.new(0.17, 0, 0.54, 0)
    descLbl.BackgroundTransparency = 1
    descLbl.Text = desc
    descLbl.TextColor3 = Color3.fromRGB(170, 130, 70)
    descLbl.TextScaled = true
    descLbl.Font = Enum.Font.Gotham
    descLbl.TextXAlignment = Enum.TextXAlignment.Left
    descLbl.ZIndex = 13
    descLbl.Parent = card

    local track = Instance.new("Frame")
    track.Size = UDim2.new(0.13, 0, 0.38, 0)
    track.Position = UDim2.new(0.85, 0, 0.31, 0)
    track.BackgroundColor3 = Color3.fromRGB(50, 25, 3)
    track.BorderSizePixel = 0
    track.ZIndex = 13
    track.Parent = card
    Instance.new("UICorner", track).CornerRadius = UDim.new(1, 0)

    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0.46, 0, 0.90, 0)
    knob.Position = UDim2.new(0.05, 0, 0.05, 0)
    knob.BackgroundColor3 = Color3.fromRGB(160, 75, 0)
    knob.BorderSizePixel = 0
    knob.ZIndex = 14
    knob.Parent = track
    Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 1, 0)
    btn.BackgroundTransparency = 1
    btn.Text = ""
    btn.ZIndex = 15
    btn.Parent = card

    local function refresh()
        local on = Settings[key]
        card.BackgroundColor3 = on and Color3.fromRGB(32, 18, 2) or Color3.fromRGB(20, 12, 2)
        cardStroke.Color = on and Color3.fromRGB(255, 170, 0) or Color3.fromRGB(150, 75, 0)
        cardStroke.Transparency = on and 0.1 or 0.45
        track.BackgroundColor3 = on and Color3.fromRGB(160, 80, 0) or Color3.fromRGB(50, 25, 3)
        knob.BackgroundColor3 = on and Color3.fromRGB(255, 205, 0) or Color3.fromRGB(160, 75, 0)
        knob.Position = on and UDim2.new(0.49, 0, 0.05, 0) or UDim2.new(0.05, 0, 0.05, 0)
    end

    refresh()
    btn.MouseButton1Click:Connect(function()
        Settings[key] = not Settings[key]
        refresh()
        if onToggle then onToggle(Settings[key]) end
    end)
end

MakeToggle("💰", "Авто Фарм", "Собирает кольца автоматически", "AutoFarm", function(on)
    if on then startAutoFarm() else stopAutoFarm() end
    if StatusLbl then
        StatusLbl.Text = on and "● Фарм активен" or "● Ожидание"
        StatusLbl.TextColor3 = on and Color3.fromRGB(255, 195, 0) or Color3.fromRGB(155, 115, 55)
    end
end)

MakeToggle("🔁", "Авто Rebirth", "Автоматический ребёрс", "AutoRebirth", function(on)
    if StatusLbl then
        StatusLbl.Text = on and "● Rebirth активен" or "● Ожидание"
        StatusLbl.TextColor3 = on and Color3.fromRGB(255, 195, 0) or Color3.fromRGB(155, 115, 55)
    end
    if on then
        task.spawn(function()
            while Settings.AutoRebirth do
                pcall(function()
                    for _, gui in ipairs(LocalPlayer.PlayerGui:GetDescendants()) do
                        if gui:IsA("TextButton") then
                            local t = gui.Text:lower()
                            if t:find("rebirth") or t:find("reborn") then
                                gui.MouseButton1Click:Fire()
                            end
                        end
                    end
                end)
                task.wait(0.8)
            end
        end)
    end
end)

-- Нижняя панель
local BottomBar = Instance.new("Frame")
BottomBar.Size = UDim2.new(1, 0, 0.11, 0)
BottomBar.Position = UDim2.new(0, 0, 0.89, 0)
BottomBar.BackgroundColor3 = Color3.fromRGB(14, 8, 1)
BottomBar.BackgroundTransparency = 0.05
BottomBar.BorderSizePixel = 0
BottomBar.ZIndex = 11
BottomBar.Parent = Main
Instance.new("UICorner", BottomBar).CornerRadius = UDim.new(0, 18)

local botDiv = Instance.new("Frame")
botDiv.Size = UDim2.new(0.88, 0, 0, 1)
botDiv.Position = UDim2.new(0.06, 0, 0, 0)
botDiv.BackgroundColor3 = Color3.fromRGB(255, 150, 0)
botDiv.BackgroundTransparency = 0.5
botDiv.BorderSizePixel = 0
botDiv.ZIndex = 12
botDiv.Parent = BottomBar

StatusLbl = Instance.new("TextLabel")
StatusLbl.Size = UDim2.new(0.88, 0, 0.75, 0)
StatusLbl.Position = UDim2.new(0.06, 0, 0.15, 0)
StatusLbl.BackgroundTransparency = 1
StatusLbl.Text = "● Ожидание"
StatusLbl.TextColor3 = Color3.fromRGB(155, 115, 55)
StatusLbl.TextScaled = true
StatusLbl.Font = Enum.Font.Gotham
StatusLbl.TextXAlignment = Enum.TextXAlignment.Left
StatusLbl.ZIndex = 12
StatusLbl.Parent = BottomBar

-- Кнопка скрыть/открыть (перетаскиваемая)
local Toggle = Instance.new("Frame")
Toggle.Size = UDim2.new(0, 155, 0, 44)
Toggle.Position = UDim2.new(0, 10, 0, 10)
Toggle.BackgroundColor3 = Color3.fromRGB(14, 8, 1)
Toggle.BackgroundTransparency = 0.05
Toggle.BorderSizePixel = 0
Toggle.Active = true
Toggle.ZIndex = 998
Toggle.Parent = ScreenGui
Instance.new("UICorner", Toggle).CornerRadius = UDim.new(0, 13)

local toggleStroke = Instance.new("UIStroke")
toggleStroke.Color = Color3.fromRGB(255, 175, 0)
toggleStroke.Thickness = 1.8
toggleStroke.Transparency = 0.15
toggleStroke.Parent = Toggle

local toggleGrad = Instance.new("UIGradient")
toggleGrad.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(100, 50, 0)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(14, 8, 1)),
})
toggleGrad.Rotation = 135
toggleGrad.Parent = Toggle

local tIcon = Instance.new("TextLabel")
tIcon.Size = UDim2.new(0.20, 0, 1, 0)
tIcon.Position = UDim2.new(0.03, 0, 0, 0)
tIcon.BackgroundTransparency = 1
tIcon.Text = "⚡"
tIcon.TextScaled = true
tIcon.Font = Enum.Font.GothamBold
tIcon.ZIndex = 999
tIcon.Parent = Toggle

local tLabel = Instance.new("TextLabel")
tLabel.Size = UDim2.new(0.70, 0, 0.55, 0)
tLabel.Position = UDim2.new(0.24, 0, 0.05, 0)
tLabel.BackgroundTransparency = 1
tLabel.Text = "by Fantom"
tLabel.TextColor3 = Color3.fromRGB(255, 210, 70)
tLabel.TextScaled = true
tLabel.Font = Enum.Font.GothamBoldItalic
tLabel.TextXAlignment = Enum.TextXAlignment.Left
tLabel.ZIndex = 999
tLabel.Parent = Toggle

local tSub = Instance.new("TextLabel")
tSub.Size = UDim2.new(0.70, 0, 0.36, 0)
tSub.Position = UDim2.new(0.24, 0, 0.60, 0)
tSub.BackgroundTransparency = 1
tSub.Text = "▼ скрыть меню"
tSub.TextColor3 = Color3.fromRGB(180, 130, 50)
tSub.TextScaled = true
tSub.Font = Enum.Font.Gotham
tSub.TextXAlignment = Enum.TextXAlignment.Left
tSub.ZIndex = 999
tSub.Parent = Toggle

-- Перетаскивание кнопки
local dragging = false
local dragStart, posStart
local moved = false

Toggle.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        moved = false
        dragStart = input.Position
        posStart = Toggle.Position
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        if delta.Magnitude > 4 then moved = true end
        Toggle.Position = UDim2.new(
            posStart.X.Scale,
            posStart.X.Offset + delta.X,
            posStart.Y.Scale,
            posStart.Y.Offset + delta.Y
        )
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) and dragging then
        dragging = false
        if not moved then
            local menuVisible = Main.Visible
            Main.Visible = not menuVisible
            tSub.Text = Main.Visible and "▼ скрыть меню" or "▶ открыть меню"
        end
    end
end)

LocalPlayer.CharacterAdded:Connect(function()
    task.wait(0.5)
    if Settings.AutoFarm then startAutoFarm() end
end)

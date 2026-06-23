-- ==========================================================
-- 💎 NAGI-HUB: COMPACT PRO (DRAG BY TITLE ONLY) 💎
-- ==========================================================
local UIS = game:GetService("UserInputService")
local VIM = game:GetService("VirtualInputManager")
local PlayerGui = game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")

local screen = Instance.new("ScreenGui", PlayerGui)
screen.ResetOnSpawn = false

-- Компактная панель
local main = Instance.new("Frame", screen)
main.Size = UDim2.new(0, 200, 0, 180) -- Уменьшил размер
main.Position = UDim2.new(0.5, -100, 0.5, -90)
main.BackgroundColor3 = Color3.fromRGB(15, 15, 20)
main.Active = true
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 10)

-- Заголовок, за который можно тянуть
local title = Instance.new("TextLabel", main)
title.Size = UDim2.new(1, 0, 0, 30)
title.Text = "NAGI-HUB"
title.TextColor3 = Color3.new(1, 1, 1)
title.Font = Enum.Font.GothamBold
title.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
Instance.new("UICorner", title).CornerRadius = UDim.new(0, 10)

-- Логика перетаскивания ТОЛЬКО за заголовок
local dragging, dragInput, dragStart, startPos
title.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragStart = input.Position
        startPos = main.Position
    end
end)

UIS.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1) then
        local delta = input.Position - dragStart
        main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)

UIS.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = false
    end
end)

-- Создание компактных кнопок
local function createButton(name, pos, callback)
    local btn = Instance.new("TextButton", main)
    btn.Size = UDim2.new(0.9, 0, 0, 35)
    btn.Position = pos
    btn.Text = name
    btn.BackgroundColor3 = Color3.fromRGB(50, 50, 60)
    btn.TextColor3 = Color3.new(1, 1, 1)
    btn.Font = Enum.Font.GothamBold
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 5)
    btn.MouseButton1Click:Connect(callback)
    return btn
end

getgenv().Actions = {}; getgenv().Rec = false; getgenv().Play = false

local recBtn = createButton("⏺ REC", UDim2.new(0.05, 0, 0.25, 0), function()
    getgenv().Rec = not getgenv().Rec
    getgenv().Actions = {}
    recBtn.Text = getgenv().Rec and "RECORDING..." or "⏺ REC"
    recBtn.BackgroundColor3 = getgenv().Rec and Color3.fromRGB(200, 50, 50) or Color3.fromRGB(50, 50, 60)
end)

local playBtn = createButton("▶ PLAY", UDim2.new(0.05, 0, 0.6, 0), function()
    getgenv().Play = not getgenv().Play
    playBtn.Text = getgenv().Play and "⏸ STOP" or "▶ PLAY"
    playBtn.BackgroundColor3 = getgenv().Play and Color3.fromRGB(50, 200, 50) or Color3.fromRGB(50, 50, 60)
end)

-- Запись и Воспроизведение (остались прежними)
UIS.InputBegan:Connect(function(input)
    if getgenv().Rec and input.UserInputType == Enum.UserInputType.Touch then
        table.insert(getgenv().Actions, input.Position)
    end
end)

task.spawn(function()
    while task.wait(0.5) do
        if getgenv().Play then
            for _, pos in pairs(getgenv().Actions) do
                if not getgenv().Play then break end
                VIM:SendTouchEvent(1, 1, pos.X, pos.Y, game)
                task.wait(0.1)
                VIM:SendTouchEvent(1, 0, pos.X, pos.Y, game)
                task.wait(0.7)
            end
        end
    end
end)

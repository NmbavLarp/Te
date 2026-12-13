
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local targetName = ""
local looping = false

local gui = Instance.new("ScreenGui")
gui.Name = "LoopTP_GUI"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local frame = Instance.new("Frame")
frame.Size = UDim2.fromOffset(270, 210)
frame.Position = UDim2.new(0.5, -135, 0.5, -105)
frame.BackgroundColor3 = Color3.fromRGB(22, 18, 35)
frame.Parent = gui

Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 12)

-- Draggable GUI
local dragging = false
local dragStart, startPos

frame.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = frame.Position
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and (
        input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch
    ) then
        local delta = input.Position - dragStart
        frame.Position = UDim2.new(
            startPos.X.Scale,
            startPos.X.Offset + delta.X,
            startPos.Y.Scale,
            startPos.Y.Offset + delta.Y
        )
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 40)
title.BackgroundTransparency = 1
title.Text = "LOOP TP"
title.TextColor3 = Color3.fromRGB(190, 130, 255)
title.TextSize = 22
title.Font = Enum.Font.GothamBold
title.Parent = frame

local input = Instance.new("TextBox")
input.Size = UDim2.new(1, -30, 0, 35)
input.Position = UDim2.fromOffset(15, 50)
input.PlaceholderText = "Enter 5+ username letters..."
input.Text = ""
input.TextSize = 14
input.Font = Enum.Font.Gotham
input.BackgroundColor3 = Color3.fromRGB(42, 35, 55)
input.TextColor3 = Color3.new(1, 1, 1)
input.Parent = frame

Instance.new("UICorner", input).CornerRadius = UDim.new(0, 7)

local start = Instance.new("TextButton")
start.Size = UDim2.new(1, -30, 0, 35)
start.Position = UDim2.fromOffset(15, 95)
start.Text = "START LOOP TP"
start.BackgroundColor3 = Color3.fromRGB(115, 65, 190)
start.TextColor3 = Color3.new(1, 1, 1)
start.Font = Enum.Font.GothamBold
start.Parent = frame

Instance.new("UICorner", start).CornerRadius = UDim.new(0, 7)

local stop = Instance.new("TextButton")
stop.Size = UDim2.new(1, -30, 0, 35)
stop.Position = UDim2.fromOffset(15, 137)
stop.Text = "STOP"
stop.BackgroundColor3 = Color3.fromRGB(160, 55, 75)
stop.TextColor3 = Color3.new(1, 1, 1)
stop.Font = Enum.Font.GothamBold
stop.Parent = frame

Instance.new("UICorner", stop).CornerRadius = UDim.new(0, 7)

local status = Instance.new("TextLabel")
status.Size = UDim2.new(1, 0, 0, 18)
status.Position = UDim2.fromOffset(0, 180)
status.BackgroundTransparency = 1
status.Text = "Status: Idle"
status.TextColor3 = Color3.new(1, 1, 1)
status.TextSize = 11
status.Parent = frame

local function findTarget(partial)
    local matches = {}

    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= player and
        p.Name:lower():sub(1, #partial) == partial then
            table.insert(matches, p)
        end
    end

    if #matches == 1 then
        return matches[1]
    elseif #matches > 1 then
        return nil, "Multiple matches!"
    end

    return nil, "Player not found!"
end

start.MouseButton1Click:Connect(function()
    local search = input.Text:lower():gsub("%s+", "")

    if #search < 5 then
        status.Text = "Enter at least 5 letters!"
        return
    end

    local target, err = findTarget(search)

    if not target then
        status.Text = err
        return
    end

    targetName = target.Name
    looping = true
    status.Text = "Target: " .. targetName
end)

stop.MouseButton1Click:Connect(function()
    looping = false
    status.Text = "Status: Stopped"
end)

RunService.Heartbeat:Connect(function()
    if not looping then return end

    local target = Players:FindFirstChild(targetName)
    local character = player.Character
    local targetCharacter = target and target.Character

    if character and targetCharacter then
        local root = character:FindFirstChild("HumanoidRootPart")
        local targetRoot = targetCharacter:FindFirstChild("HumanoidRootPart")

        if root and targetRoot then
            root.CFrame = targetRoot.CFrame * CFrame.new(0, 0, 4)
        end
    end
end)

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local player = Players.LocalPlayer

local reachEnabled = false
local cachedBall = nil
local lastSearch = 0

local function findClosestBall()
    local char = player.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then return nil end

    local myPos = hrp.Position
    local closest, minDist = nil, 300

    for _, obj in workspace:GetDescendants() do
        if obj:IsA("BasePart") then
            local n = obj.Name:lower()
            if n == "footballmain" or n == "pigskin" or n:find("football") then
                local dist = (obj.Position - myPos).Magnitude
                if dist < minDist then
                    minDist = dist
                    closest = obj
                end
            end
        end
    end
    return closest
end

local function getBall()
    if cachedBall and cachedBall.Parent and cachedBall:IsA("BasePart") then
        return cachedBall
    end
    local now = tick()
    if now - lastSearch < 0.1 then return cachedBall end
    lastSearch = now
    cachedBall = findClosestBall()
    return cachedBall
end

local function getRightHand()
    local char = player.Character
    if char then
        return char:FindFirstChild("RightHand") or char:FindFirstChild("Right Arm")
    end
end

local function getHRP()
    local char = player.Character
    return char and char:FindFirstChild("HumanoidRootPart")
end

local function grabBall()
    if not reachEnabled then return end
    local ball = getBall()
    local hand = getRightHand()
    local hrp = getHRP()
    if not ball or not hand or not hrp then return end

    local char = player.Character
    if ball:IsDescendantOf(char) then return end -- already caught/held

    local dist = (hrp.Position - ball.Position).Magnitude
    if dist > 300 then return end

    -- 1. Force network ownership
    pcall(function()
        ball:SetNetworkOwner(player)
    end)

    -- 2. Pull ball to a safe offset in front of your torso (prevents fling and makes it visible)
    local targetCFrame = hrp.CFrame * CFrame.new(0, 0.5, -2) -- 2 studs in front of chest

    pcall(function()
        if ball.Anchored then ball.Anchored = false end
        ball.CFrame = targetCFrame
        ball.AssemblyLinearVelocity = Vector3.zero
        ball.AssemblyAngularVelocity = Vector3.zero
    end)

    -- 3. Fire touch only when ball is actually near your body (< 15 studs)
    if (hrp.Position - ball.Position).Magnitude < 15 then
        pcall(function()
            firetouchinterest(hrp, ball, 0)
            firetouchinterest(hrp, ball, 1)
            firetouchinterest(hand, ball, 0)
            firetouchinterest(hand, ball, 1)
        end)
    end
end

-- Halloween GUI
local Gui = Instance.new("ScreenGui", player.PlayerGui)
Gui.Name = "HalloweenReachGui"
Gui.ResetOnSpawn = false
local Frame = Instance.new("Frame", Gui)
Frame.Size = UDim2.new(0, 260, 0, 160)
Frame.Position = UDim2.new(0.5, -130, 0.35, -80)
Frame.BackgroundColor3 = Color3.fromRGB(18, 10, 25)
Frame.Active = true
Frame.Draggable = true
Instance.new("UICorner", Frame).CornerRadius = UDim.new(0, 12)
local Stroke = Instance.new("UIStroke", Frame)
Stroke.Color = Color3.fromRGB(255, 120, 0)
Stroke.Thickness = 2

local Title = Instance.new("TextLabel", Frame)
Title.Size = UDim2.new(1, 0, 0, 44)
Title.BackgroundTransparency = 1
Title.Text = "🎃 zern BALL TP 🎃"
Title.TextColor3 = Color3.fromRGB(255, 140, 0)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 18

local ToggleBtn = Instance.new("TextButton", Frame)
ToggleBtn.Size = UDim2.new(0.88, 0, 0, 38)
ToggleBtn.Position = UDim2.new(0.06, 0, 0.26, 0)
ToggleBtn.BackgroundColor3 = Color3.fromRGB(80, 20, 20)
ToggleBtn.Text = "TP: OFF"
ToggleBtn.TextColor3 = Color3.new(1, 1, 1)
ToggleBtn.Font = Enum.Font.GothamBold
ToggleBtn.TextSize = 14
Instance.new("UICorner", ToggleBtn).CornerRadius = UDim.new(0, 8)

local Footer = Instance.new("TextLabel", Frame)
Footer.Size = UDim2.new(1, 0, 0, 20)
Footer.Position = UDim2.new(0, 0, 0.80, 0)
Footer.BackgroundTransparency = 1
Footer.Text = "Happy Halloween 👻"
Footer.TextColor3 = Color3.fromRGB(180, 120, 220)
Footer.Font = Enum.Font.Gotham
Footer.TextSize = 11

ToggleBtn.MouseButton1Click:Connect(function()
    reachEnabled = not reachEnabled
    ToggleBtn.Text = reachEnabled and "TP: ON" or "TP: OFF"
    ToggleBtn.BackgroundColor3 = reachEnabled and Color3.fromRGB(40, 160, 40) or Color3.fromRGB(80, 20, 20)
end)

UIS.InputBegan:Connect(function(input, gpe)
    if not gpe and (input.KeyCode == Enum.KeyCode.LeftShift or input.KeyCode == Enum.KeyCode.ButtonL1) then
        Frame.Visible = not Frame.Visible
    end
end)

RunService.RenderStepped:Connect(function()
    if not reachEnabled then return end
    grabBall()
end)

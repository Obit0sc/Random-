local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "RandomScriptGUI"
ScreenGui.Parent = game:GetService("CoreGui")
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

-- Main Frame
local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 240, 0, 230)  -- Back to original height
MainFrame.Position = UDim2.new(0.05, 0, 0.3, 0)
MainFrame.BackgroundColor3 = Color3.new(0, 0, 0)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Parent = ScreenGui
MainFrame.Visible = true

-- Label
local TopLabel = Instance.new("TextLabel", MainFrame)
TopLabel.Size = UDim2.new(1, 0, 0, 30)
TopLabel.Position = UDim2.new(0, 0, 0, 0)
TopLabel.BackgroundColor3 = Color3.new(0.08, 0.08, 0.08)
TopLabel.Text = "MADE BY RANDOM SCRIPT"
TopLabel.TextColor3 = Color3.new(1, 1, 1)
TopLabel.Font = Enum.Font.SourceSansBold
TopLabel.TextSize = 14

-- Rainbow effect for label
task.spawn(function()
    local h = 0
    while true do
        TopLabel.TextColor3 = Color3.fromHSV(h, 1, 1)
        h = (h + 0.01) % 1
        task.wait(0.03)
    end
end)

-- Buttons creator helper
local function createButton(name, positionY, text)
    local btn = Instance.new("TextButton")
    btn.Name = name
    btn.Parent = MainFrame
    btn.Position = UDim2.new(0, 10, 0, positionY)
    btn.Size = UDim2.new(0, 220, 0, 30)
    btn.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Text = text
    btn.Font = Enum.Font.SourceSansBold
    btn.TextSize = 16
    return btn
end

-- Create buttons
local NoclipBtn = createButton("NoclipBtn", 40, "Toggle Noclip")
local SavePosBtn = createButton("SavePosBtn", 80, "Save Position")
local TPBtn = createButton("TPBtn", 120, "Teleport to Saved")
local InteractBtn = createButton("InteractBtn", 160, "Instant Interact")
local HideBtn = createButton("HideBtn", 200, "Hide GUI")

-- Show GUI Button (outside main frame)
local ShowBtn = Instance.new("TextButton", ScreenGui)
ShowBtn.Name = "ShowBtn"
ShowBtn.Size = UDim2.new(0, 100, 0, 30)
ShowBtn.Position = UDim2.new(0, 10, 0, 10)
ShowBtn.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
ShowBtn.Text = "Show GUI"
ShowBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
ShowBtn.TextSize = 14
ShowBtn.Font = Enum.Font.SourceSansBold
ShowBtn.Visible = false
ShowBtn.Active = true
ShowBtn.Draggable = true

-- Noclip toggle logic
local noclipEnabled = false
local noclipConnection

NoclipBtn.MouseButton1Click:Connect(function()
    noclipEnabled = not noclipEnabled
    local plr = game.Players.LocalPlayer
    local char = plr.Character
    if noclipEnabled then
        NoclipBtn.Text = "Noclip ON"
        noclipConnection = game:GetService("RunService").Stepped:Connect(function()
            if noclipEnabled and char then
                for _, v in pairs(char:GetDescendants()) do
                    if v:IsA("BasePart") then
                        v.CanCollide = false
                    end
                end
            end
        end)
    else
        NoclipBtn.Text = "Noclip OFF"
        if noclipConnection then
            noclipConnection:Disconnect()
            noclipConnection = nil
        end
    end
end)

-- Save Position logic
local savedPos = nil
SavePosBtn.MouseButton1Click:Connect(function()
    local plr = game.Players.LocalPlayer
    if plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
        savedPos = plr.Character.HumanoidRootPart.Position
        print("Position saved!")
    end
end)

-- Teleport to saved position logic
TPBtn.MouseButton1Click:Connect(function()
    local plr = game.Players.LocalPlayer
    if savedPos and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
        plr.Character.HumanoidRootPart.CFrame = CFrame.new(savedPos)
    end
end)

-- Instant interact button logic (with hold simulation)
InteractBtn.MouseButton1Click:Connect(function()
    local ProximityPromptService = game:GetService("ProximityPromptService")
    local plrUserId = game.Players.LocalPlayer.UserId
    for _, prompt in pairs(workspace:GetDescendants()) do
        if prompt:IsA("ProximityPrompt") and prompt.Enabled then
            -- Simulate hold begin
            ProximityPromptService:Fire("PromptButtonHoldBegan", prompt, plrUserId)
            wait(0.1)
            -- Simulate hold end
            ProximityPromptService:Fire("PromptButtonHoldEnded", prompt, plrUserId)
        end
    end
end)

-- Hide GUI button logic
HideBtn.MouseButton1Click:Connect(function()
    MainFrame.Visible = false
    ShowBtn.Visible = true
end)

-- Show GUI button logic
ShowBtn.MouseButton1Click:Connect(function()
    MainFrame.Visible = true
    ShowBtn.Visible = false
end)

-- Auto fire proximity prompts on hold began (optional but useful)
game:GetService("ProximityPromptService").PromptButtonHoldBegan:Connect(function(prompt)
    if prompt and prompt.Enabled then
        pcall(function()
            fireproximityprompt(prompt)
        end)
    end
end)

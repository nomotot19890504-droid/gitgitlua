--[[
    WINGS LAUNCHER: Fling Things And People
    Created for luagithub.lua
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")
local player = Players.LocalPlayer

-- 既存のGUIを削除（リロード用）
for _, v in pairs(CoreGui:GetChildren()) do
    if v.Name == "WingsLauncher" then v:Destroy() end
end

-- GUIデザイン（Launcherスタイル）
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "WingsLauncher"
ScreenGui.Parent = CoreGui
ScreenGui.ResetOnSpawn = false

local Main = Instance.new("Frame")
Main.Size = UDim2.new(0, 350, 0, 220)
Main.Position = UDim2.new(0.5, -175, 0.4, 0)
Main.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
Main.BorderSizePixel = 0
Main.Active = true
Main.Draggable = true
Main.Parent = ScreenGui

local UICorner = Instance.new("UICorner", Main)
UICorner.CornerRadius = UDim.new(0, 8)

-- 上部のタイトルバー
local Header = Instance.new("Frame")
Header.Size = UDim2.new(1, 0, 0, 45)
Header.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
Header.BorderSizePixel = 0
Header.Parent = Main
local HeaderCorner = Instance.new("UICorner", Header)

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -20, 1, 0)
Title.Position = UDim2.new(0, 15, 0, 0)
Title.Text = "WINGS LAUNCHER V1"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 18
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.BackgroundTransparency = 1
Title.Parent = Header

-- ボタン配置用のコンテナ
local Content = Instance.new("Frame")
Content.Size = UDim2.new(1, 0, 1, -45)
Content.Position = UDim2.new(0, 0, 0, 45)
Content.BackgroundTransparency = 1
Content.Parent = Main

local ToggleBtn = Instance.new("TextButton")
ToggleBtn.Size = UDim2.new(0, 310, 0, 50)
ToggleBtn.Position = UDim2.new(0, 20, 0, 20)
ToggleBtn.BackgroundColor3 = Color3.fromRGB(163, 124, 86)
ToggleBtn.Text = "Enable Pallet Wings"
ToggleBtn.TextColor3 = Color3.new(1, 1, 1)
ToggleBtn.Font = Enum.Font.GothamSemibold
ToggleBtn.TextSize = 16
ToggleBtn.Parent = Content
Instance.new("UICorner", ToggleBtn).CornerRadius = UDim.new(0, 6)

local StatusTxt = Instance.new("TextLabel")
StatusTxt.Size = UDim2.new(0, 310, 0, 40)
StatusTxt.Position = UDim2.new(0, 20, 0, 80)
StatusTxt.Text = "Status: Ready to Launch"
StatusTxt.TextColor3 = Color3.fromRGB(150, 150, 150)
StatusTxt.BackgroundTransparency = 1
StatusTxt.Font = Enum.Font.Gotham
StatusTxt.TextSize = 13
StatusTxt.Parent = Content

-- --- 羽のロジック ---
local active = false
local motors = {}
local wingModel = nil
local connection = nil

local function toggle()
    active = not active
    if active then
        ToggleBtn.Text = "Disable Pallet Wings"
        ToggleBtn.BackgroundColor3 = Color3.fromRGB(120, 60, 60)
        StatusTxt.Text = "Status: Wings Active"
        
        local char = player.Character or player.CharacterAdded:Wait()
        local root = char:WaitForChild("HumanoidRootPart")
        wingModel = Instance.new("Model", char)
        wingModel.Name = "CustomPalletWings"

        local function create(side, idx, last)
            local sm = (side == "Left" and -1 or 1)
            local b = Instance.new("Part", wingModel)
            b.Size = Vector3.new(0.1, 0.1, 0.1); b.Transparency = 1; b.CanCollide = false; b.Massless = true
            for i = -1, 1 do
                local p = Instance.new("Part", b)
                p.Size = Vector3.new(2.8, 0.15, 0.4); p.Color = Color3.fromRGB(163, 124, 86); p.Material = Enum.Material.Wood
                p.CanCollide = false; p.Massless = true
                local w = Instance.new("Weld", p); w.Part0 = b; w.Part1 = p; w.C0 = CFrame.new(0, 0, i * 0.75)
            end
            local m = Instance.new("Motor6D", last)
            m.Part0 = last; m.Part1 = b
            m.C0 = (idx == 1) and (CFrame.new(0.6 * sm, 1, 0.4) * CFrame.Angles(0, math.rad(90 * sm), 0)) or CFrame.new(0, 0, 2.3)
            table.insert(motors, {m = m, i = idx, s = sm})
            return b
        end

        local l, r = root, root
        for i = 1, 3 do l = create("Left", i, l); r = create("Right", i, r) end
        connection = RunService.RenderStepped:Connect(function()
            if not wingModel or not wingModel.Parent then return end
            local t = tick() * 3.5
            for _, d in ipairs(motors) do d.m.C1 = CFrame.Angles(0, math.sin(t - (d.i * 0.4)) * math.rad(35) * d.s, 0) end
        end)
    else
        ToggleBtn.Text = "Enable Pallet Wings"
        ToggleBtn.BackgroundColor3 = Color3.fromRGB(163, 124, 86)
        StatusTxt.Text = "Status: Wings Disabled"
        if wingModel then wingModel:Destroy() end
        if connection then connection:Disconnect() end
        motors = {}
    end
end

ToggleBtn.MouseButton1Click:Connect(toggle)
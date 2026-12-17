
local Players = game:GetService("Players")
local player = Players.LocalPlayer

local TARGET = "Beach Case"
local found = {}

local gui = Instance.new("ScreenGui")
gui.Name = "ItemScanner"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local frame = Instance.new("Frame")
frame.Size = UDim2.fromOffset(300, 180)
frame.Position = UDim2.new(0.5, -150, 0.15, 0)
frame.BackgroundColor3 = Color3.fromRGB(25, 27, 35)
frame.Parent = gui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 10)
corner.Parent = frame

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 35)
title.BackgroundTransparency = 1
title.Text = "BEACH CASE SCANNER"
title.TextColor3 = Color3.new(1, 1, 1)
title.Font = Enum.Font.GothamBold
title.TextSize = 15
title.Parent = frame

local results = Instance.new("TextLabel")
results.Position = UDim2.fromOffset(10, 40)
results.Size = UDim2.new(1, -20, 1, -50)
results.BackgroundTransparency = 1
results.TextColor3 = Color3.fromRGB(120, 230, 160)
results.TextSize = 13
results.Font = Enum.Font.Code
results.TextWrapped = true
results.TextYAlignment = Enum.TextYAlignment.Top
results.TextXAlignment = Enum.TextXAlignment.Left
results.Parent = frame

local function scan(root)
    for _, obj in ipairs(root:GetDescendants()) do
        if obj.Name:lower() == TARGET:lower() then
            table.insert(found, obj)
        end
    end
end

scan(player:WaitForChild("PlayerGui"))
scan(game:GetService("ReplicatedStorage"))
scan(workspace)

local output = "Search completed.\n\n"

for i, obj in ipairs(found) do
    local id = obj:GetAttribute("Id")
        or obj:GetAttribute("ID")
        or obj:GetAttribute("ItemId")

    output = output
        .. "Item: " .. obj.Name .. "\n"
        .. "Class: " .. obj.ClassName .. "\n"
        .. "ID: " .. tostring(id or "Not exposed") .. "\n\n"

    -- علامة داخل المشهد إذا كان العنصر ثلاثي الأبعاد
    if obj:IsA("Model") or obj:IsA("BasePart") then
        local adornee = obj:IsA("Model")
            and obj.PrimaryPart
            or obj

        if adornee then
            local highlight = Instance.new("Highlight")
            highlight.Adornee = obj
            highlight.FillColor = Color3.fromRGB(0, 255, 120)
            highlight.Parent = obj

            local billboard = Instance.new("BillboardGui")
            billboard.Size = UDim2.fromOffset(200, 55)
            billboard.StudsOffset = Vector3.new(0, 3, 0)
            billboard.AlwaysOnTop = true
            billboard.Adornee = adornee
            billboard.Parent = player.PlayerGui

            local label = Instance.new("TextLabel")
            label.Size = UDim2.fromScale(1, 1)
            label.BackgroundColor3 = Color3.fromRGB(20, 25, 30)
            label.BackgroundTransparency = 0.15
            label.TextColor3 = Color3.new(1, 1, 1)
            label.TextScaled = true
            label.Text = obj.Name .. "\nID: " .. tostring(id or "Unknown")
            label.Parent = billboard
        end
    end
end

results.Text = #found > 0
    and output
    or "Beach Case not found in accessible objects."

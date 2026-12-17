
-- ADVANCED ITEM INSPECTOR V1
-- Read-only local diagnostic tool

local Players = game:GetService("Players")
local player = Players.LocalPlayer

local TARGETS = {
    "beach case",
    "beachcase",
}

local KEYWORDS = {
    "id",
    "itemid",
    "caseid",
    "item",
    "case",
    "beach",
    "inventory",
    "quantity",
    "count",
}

-- Remove previous interface
local old = player.PlayerGui:FindFirstChild("AdvancedInspector")
if old then old:Destroy() end

-- Main GUI
local gui = Instance.new("ScreenGui")
gui.Name = "AdvancedInspector"
gui.ResetOnSpawn = false
gui.DisplayOrder = 999
gui.Parent = player.PlayerGui

local main = Instance.new("Frame")
main.Size = UDim2.new(0.9, 0, 0.75, 0)
main.Position = UDim2.new(0.05, 0, 0.12, 0)
main.BackgroundColor3 = Color3.fromRGB(20, 23, 30)
main.BorderSizePixel = 0
main.Parent = gui

Instance.new("UICorner", main).CornerRadius =
    UDim.new(0, 12)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -60, 0, 45)
title.Position = UDim2.fromOffset(12, 0)
title.BackgroundTransparency = 1
title.Text = "ADVANCED ITEM INSPECTOR"
title.TextColor3 = Color3.new(1, 1, 1)
title.Font = Enum.Font.GothamBold
title.TextSize = 17
title.Parent = main

local close = Instance.new("TextButton")
close.Size = UDim2.fromOffset(40, 35)
close.Position = UDim2.new(1, -45, 0, 5)
close.Text = "X"
close.TextSize = 18
close.Parent = main

close.MouseButton1Click:Connect(function()
    gui:Destroy()
end)

local scanButton = Instance.new("TextButton")
scanButton.Size = UDim2.new(1, -20, 0, 40)
scanButton.Position = UDim2.fromOffset(10, 48)
scanButton.BackgroundColor3 = Color3.fromRGB(35, 115, 210)
scanButton.Text = "START FULL SCAN"
scanButton.TextColor3 = Color3.new(1, 1, 1)
scanButton.Font = Enum.Font.GothamBold
scanButton.TextSize = 15
scanButton.Parent = main

Instance.new("UICorner", scanButton).CornerRadius =
    UDim.new(0, 8)

local status = Instance.new("TextLabel")
status.Size = UDim2.new(1, -20, 0, 28)
status.Position = UDim2.fromOffset(10, 91)
status.BackgroundTransparency = 1
status.Text = "Status: Waiting"
status.TextColor3 = Color3.fromRGB(100, 220, 150)
status.TextXAlignment = Enum.TextXAlignment.Left
status.TextSize = 13
status.Parent = main

local scroll = Instance.new("ScrollingFrame")
scroll.Size = UDim2.new(1, -20, 1, -130)
scroll.Position = UDim2.fromOffset(10, 123)
scroll.BackgroundColor3 = Color3.fromRGB(13, 16, 21)
scroll.BorderSizePixel = 0
scroll.ScrollBarThickness = 7
scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
scroll.CanvasSize = UDim2.new()
scroll.Parent = main

local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 6)
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Parent = scroll

local padding = Instance.new("UIPadding")
padding.PaddingTop = UDim.new(0, 8)
padding.PaddingLeft = UDim.new(0, 8)
padding.PaddingRight = UDim.new(0, 8)
padding.Parent = scroll

local function addResult(text, color)
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -5, 0, 0)
    label.AutomaticSize = Enum.AutomaticSize.Y
    label.BackgroundColor3 = Color3.fromRGB(28, 33, 42)
    label.TextColor3 = color or Color3.fromRGB(190, 220, 200)
    label.TextSize = 13
    label.Font = Enum.Font.Code
    label.TextWrapped = true
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.TextYAlignment = Enum.TextYAlignment.Top
    label.Text = text
    label.Parent = scroll

    local p = Instance.new("UIPadding")
    p.PaddingTop = UDim.new(0, 8)
    p.PaddingBottom = UDim.new(0, 8)
    p.PaddingLeft = UDim.new(0, 8)
    p.PaddingRight = UDim.new(0, 8)
    p.Parent = label
end

local function matches(text, keyword)
    return string.find(
        string.lower(tostring(text)),
        keyword,
        1,
        true
    ) ~= nil
end

local function isRelevant(obj)
    local name = string.lower(obj.Name)

    for _, keyword in ipairs(KEYWORDS) do
        if matches(name, keyword) then
            return true
        end
    end

    if obj:IsA("TextLabel")
        or obj:IsA("TextButton")
        or obj:IsA("TextBox") then

        for _, target in ipairs(TARGETS) do
            if matches(obj.Text, target) then
                return true
            end
        end
    end

    return false
end

local function inspectObject(obj)
    local lines = {}

    table.insert(lines, "OBJECT: " .. obj.Name)
    table.insert(lines, "CLASS: " .. obj.ClassName)

    -- Attributes exposed locally
    local attributes = obj:GetAttributes()

    for name, value in pairs(attributes) do
        table.insert(
            lines,
            "ATTRIBUTE " .. name .. " = " .. tostring(value)
        )
    end

    -- Value objects
    if obj:IsA("ValueBase") then
        table.insert(
            lines,
            "VALUE = " .. tostring(obj.Value)
        )
    end

    -- Visible text
    if obj:IsA("TextLabel")
        or obj:IsA("TextButton")
        or obj:IsA("TextBox") then

        table.insert(lines, "TEXT = " .. obj.Text)
    end

    table.insert(lines, "PATH = " .. obj:GetFullName())

    return table.concat(lines, "\n")
end

local function scan()
    for _, child in ipairs(scroll:GetChildren()) do
        if child ~= layout and child ~= padding then
            child:Destroy()
        end
    end

    status.Text = "Scanning accessible local objects..."

    local count = 0
    local examined = 0

    -- Only inspect accessible player interface
    local roots = {
        player:FindFirstChild("PlayerGui"),
        player:FindFirstChild("Backpack"),
    }

    for _, root in ipairs(roots) do
        if root then
            for _, obj in ipairs(root:GetDescendants()) do
                examined += 1

                if isRelevant(obj) then
                    count += 1

                    addResult(
                        inspectObject(obj),
                        Color3.fromRGB(130, 225, 170)
                    )
                end
            end
        end
    end

    addResult(
        "SCAN SUMMARY\n" ..
        "Examined objects: " .. examined ..
        "\nMatching objects: " .. count ..
        "\n\nA missing ID means no matching ID field " ..
        "was exposed in the inspected objects.",
        Color3.fromRGB(100, 190, 255)
    )

    status.Text = "Finished | Matches: " .. count
end

scanButton.MouseButton1Click:Connect(scan)

addResult(
    "Ready.\nOpen your inventory and select Beach Case, " ..
    "then press START FULL SCAN.",
    Color3.fromRGB(120, 190, 255)
)

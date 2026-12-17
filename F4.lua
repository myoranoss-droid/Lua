
-- ADVANCED ITEM INSPECTOR V2
-- Local read-only diagnostic tool

local Players = game:GetService("Players")
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local TARGETS = {
    "beach case",
    "beachcase",
}

local KEYWORDS = {
    "beach", "case", "item",
    "inventory", "itemid", "caseid",
    "quantity", "count", "id"
}

-- Remove previous GUI
local old = playerGui:FindFirstChild("AdvancedInspector")
if old then old:Destroy() end

local allResults = {}

local function addToResults(text)
    table.insert(allResults, text)
end

-- GUI
local gui = Instance.new("ScreenGui")
gui.Name = "AdvancedInspector"
gui.ResetOnSpawn = false
gui.DisplayOrder = 999
gui.Parent = playerGui

local main = Instance.new("Frame")
main.Name = "Main"
main.Size = UDim2.new(0.9, 0, 0.78, 0)
main.Position = UDim2.new(0.05, 0, 0.1, 0)
main.BackgroundColor3 = Color3.fromRGB(20, 23, 30)
main.BorderSizePixel = 0
main.Parent = gui

Instance.new("UICorner", main).CornerRadius =
    UDim.new(0, 12)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -60, 0, 45)
title.Position = UDim2.fromOffset(12, 0)
title.BackgroundTransparency = 1
title.Text = "ADVANCED ITEM INSPECTOR V2"
title.TextColor3 = Color3.new(1, 1, 1)
title.Font = Enum.Font.GothamBold
title.TextSize = 16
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

-- Scan button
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

-- Copy button
local copyButton = Instance.new("TextButton")
copyButton.Size = UDim2.new(1, -20, 0, 36)
copyButton.Position = UDim2.fromOffset(10, 93)
copyButton.BackgroundColor3 = Color3.fromRGB(40, 155, 95)
copyButton.Text = "COPY ALL RESULTS"
copyButton.TextColor3 = Color3.new(1, 1, 1)
copyButton.Font = Enum.Font.GothamBold
copyButton.TextSize = 14
copyButton.Parent = main

Instance.new("UICorner", copyButton).CornerRadius =
    UDim.new(0, 8)

-- Status
local status = Instance.new("TextLabel")
status.Size = UDim2.new(1, -20, 0, 27)
status.Position = UDim2.fromOffset(10, 134)
status.BackgroundTransparency = 1
status.Text = "Status: Waiting"
status.TextColor3 = Color3.fromRGB(100, 220, 150)
status.TextXAlignment = Enum.TextXAlignment.Left
status.TextSize = 13
status.Parent = main

-- Results scrolling area
local scroll = Instance.new("ScrollingFrame")
scroll.Size = UDim2.new(1, -20, 1, -175)
scroll.Position = UDim2.fromOffset(10, 165)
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
padding.PaddingBottom = UDim.new(0, 8)
padding.Parent = scroll

-- Copy results window
local copyFrame = Instance.new("Frame")
copyFrame.Size = UDim2.new(1, -20, 0.65, 0)
copyFrame.Position = UDim2.new(0, 10, 0.2, 0)
copyFrame.BackgroundColor3 = Color3.fromRGB(25, 28, 35)
copyFrame.Visible = false
copyFrame.ZIndex = 5
copyFrame.Parent = main

local copyTitle = Instance.new("TextLabel")
copyTitle.Size = UDim2.new(1, -45, 0, 35)
copyTitle.BackgroundTransparency = 1
copyTitle.Text = "ALL SCAN RESULTS"
copyTitle.TextColor3 = Color3.new(1, 1, 1)
copyTitle.Font = Enum.Font.GothamBold
copyTitle.TextSize = 14
copyTitle.ZIndex = 6
copyTitle.Parent = copyFrame

local copyClose = Instance.new("TextButton")
copyClose.Size = UDim2.fromOffset(35, 30)
copyClose.Position = UDim2.new(1, -38, 0, 2)
copyClose.Text = "X"
copyClose.ZIndex = 7
copyClose.Parent = copyFrame

local copyBox = Instance.new("TextBox")
copyBox.Size = UDim2.new(1, -16, 1, -48)
copyBox.Position = UDim2.fromOffset(8, 40)
copyBox.BackgroundColor3 = Color3.fromRGB(10, 12, 17)
copyBox.TextColor3 = Color3.fromRGB(150, 230, 180)
copyBox.TextSize = 12
copyBox.Font = Enum.Font.Code
copyBox.TextWrapped = true
copyBox.TextXAlignment = Enum.TextXAlignment.Left
copyBox.TextYAlignment = Enum.TextYAlignment.Top
copyBox.ClearTextOnFocus = false
copyBox.MultiLine = true
copyBox.TextEditable = true
copyBox.ZIndex = 6
copyBox.Parent = copyFrame

copyClose.MouseButton1Click:Connect(function()
    copyFrame.Visible = false
end)

-- Result item
local function addResult(text, color)
    addToResults(text)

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

local function contains(text, keyword)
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
        if contains(name, keyword) then
            return true
        end
    end

    if obj:IsA("TextLabel")
        or obj:IsA("TextButton")
        or obj:IsA("TextBox") then

        for _, target in ipairs(TARGETS) do
            if contains(obj.Text, target) then
                return true
            end
        end
    end

    return false
end

-- Inspect attributes and values
local function inspectObject(obj)
    local lines = {}

    table.insert(lines, "OBJECT: " .. obj.Name)
    table.insert(lines, "CLASS: " .. obj.ClassName)

    local attributes = obj:GetAttributes()
    local attributeCount = 0

    for name, value in pairs(attributes) do
        attributeCount += 1
        table.insert(
            lines,
            "ATTRIBUTE " .. name .. " = " .. tostring(value)
        )
    end

    if attributeCount == 0 then
        table.insert(lines, "ATTRIBUTES: None")
    end

    if obj:IsA("ValueBase") then
        table.insert(
            lines,
            "VALUE = " .. tostring(obj.Value)
        )
    end

    if obj:IsA("TextLabel")
        or obj:IsA("TextButton")
        or obj:IsA("TextBox") then

        table.insert(lines, "TEXT = " .. obj.Text)
    end

    table.insert(lines, "PATH = " .. obj:GetFullName())

    return table.concat(lines, "\n")
end

-- Main scan
local scanning = false

local function scan()
    if scanning then return end
    scanning = true

    table.clear(allResults)

    for _, child in ipairs(scroll:GetChildren()) do
        if child ~= layout and child ~= padding then
            child:Destroy()
        end
    end

    status.Text = "Scanning..."

    local count = 0
    local examined = 0

    local roots = {
        playerGui,
        player:FindFirstChild("Backpack")
    }

    for _, root in ipairs(roots) do
        if root then
            for _, obj in ipairs(root:GetDescendants()) do
                examined += 1

                if isRelevant(obj) then
                    count += 1
                    addResult(inspectObject(obj))
                end

                if examined % 300 == 0 then
                    task.wait()
                end
            end
        end
    end

    addResult(
        "========== SCAN SUMMARY ==========\n" ..
        "Examined: " .. examined ..
        "\nMatches: " .. count ..
        "\nBeach Case ID: Not confirmed unless exposed.\n" ..
        "==================================",
        Color3.fromRGB(100, 190, 255)
    )

    status.Text = "Finished | Examined: "
        .. examined .. " | Matches: " .. count

    scanning = false
end

-- Copy all
copyButton.MouseButton1Click:Connect(function()
    if #allResults == 0 then
        status.Text = "No results to copy."
        return
    end

    copyBox.Text = table.concat(allResults, "\n\n")
    copyFrame.Visible = true
    copyBox:CaptureFocus()
    copyBox.CursorPosition = #copyBox.Text + 1
end)

scanButton.MouseButton1Click:Connect(scan)

addResult(
    "READY\n\n" ..
    "Open inventory and select Beach Case.\n" ..
    "Press START FULL SCAN.\n\n" ..
    "COPY ALL RESULTS displays all findings " ..
    "in one selectable text field.",
    Color3.fromRGB(120, 190, 255)
)


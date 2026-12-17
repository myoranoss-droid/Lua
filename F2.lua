
local Players = game:GetService("Players")
local player = Players.LocalPlayer

local gui = Instance.new("ScreenGui")
gui.Name = "ItemInspector"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local frame = Instance.new("Frame")
frame.Size = UDim2.fromOffset(330, 300)
frame.Position = UDim2.new(0.5, -165, 0.3, 0)
frame.BackgroundColor3 = Color3.fromRGB(24, 27, 34)
frame.Parent = gui

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 40)
title.BackgroundTransparency = 1
title.Text = "ITEM INSPECTOR"
title.TextColor3 = Color3.new(1,1,1)
title.TextSize = 18
title.Font = Enum.Font.GothamBold
title.Parent = frame

local output = Instance.new("TextLabel")
output.Position = UDim2.fromOffset(12, 48)
output.Size = UDim2.new(1, -24, 1, -60)
output.BackgroundColor3 = Color3.fromRGB(15, 17, 22)
output.TextColor3 = Color3.fromRGB(110, 230, 160)
output.TextSize = 13
output.Font = Enum.Font.Code
output.TextWrapped = true
output.TextXAlignment = Enum.TextXAlignment.Left
output.TextYAlignment = Enum.TextYAlignment.Top
output.Text = "Waiting for scan..."
output.Parent = frame

local function inspect()
    local lines = {}
    local count = 0

    local roots = {
        player.PlayerGui,
        game:GetService("ReplicatedStorage"),
        workspace
    }

    for _, root in ipairs(roots) do
        for _, obj in ipairs(root:GetDescendants()) do

            if string.find(
                string.lower(obj.Name),
                "beach"
            ) or string.find(
                string.lower(obj.Name),
                "case"
            ) then

                count += 1

                local id = obj:GetAttribute("ItemId")
                    or obj:GetAttribute("ID")
                    or obj:GetAttribute("Id")

                table.insert(lines,
                    "NAME: " .. obj.Name ..
                    "\nTYPE: " .. obj.ClassName ..
                    "\nID: " .. tostring(id or "Not exposed") ..
                    "\nPATH: " .. obj:GetFullName() ..
                    "\n----------------"
                )
            end
        end
    end

    if count == 0 then
        output.Text = "No accessible matching objects found."
    else
        output.Text = table.concat(lines, "\n")
    end
end

local scanButton = Instance.new("TextButton")
scanButton.Size = UDim2.new(1, -24, 0, 35)
scanButton.Position = UDim2.new(0, 12, 1, -43)
scanButton.Text = "SCAN AGAIN"
scanButton.TextColor3 = Color3.new(1,1,1)
scanButton.BackgroundColor3 = Color3.fromRGB(45, 115, 210)
scanButton.Parent = frame

scanButton.MouseButton1Click:Connect(inspect)

inspect()

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- إزالة أي واجهة سابقة
local oldGui = playerGui:FindFirstChild("WeaponsPanelGui")
if oldGui then
	oldGui:Destroy()
end

-- إنشاء الواجهة الأساسية أولاً لضمان ظهورها
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "WeaponsPanelGui"
screenGui.ResetOnSpawn = false
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.Parent = playerGui

local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainFrame"
mainFrame.Size = UDim2.new(0, 195, 0, 128)
mainFrame.Position = UDim2.new(0.15, 0, 0.3, 0)
mainFrame.BackgroundColor3 = Color3.fromRGB(24, 26, 32)
mainFrame.BorderSizePixel = 0
mainFrame.Active = true
mainFrame.Parent = screenGui

local frameCorner = Instance.new("UICorner")
frameCorner.CornerRadius = UDim2.new(0, 12)
frameCorner.Parent = mainFrame

-- شريط علوي للسحب والتحريك
local dragBar = Instance.new("TextLabel")
dragBar.Name = "DragBar"
dragBar.Size = UDim2.new(1, 0, 0, 28)
dragBar.Position = UDim2.new(0, 0, 0, 0)
dragBar.BackgroundColor3 = Color3.fromRGB(36, 40, 49)
dragBar.BorderSizePixel = 0
dragBar.Active = true
dragBar.Text = "  WEAPONS MENU"
dragBar.TextColor3 = Color3.fromRGB(255, 255, 255)
dragBar.Font = Enum.Font.SourceSansBold
dragBar.TextSize = 14
dragBar.TextXAlignment = Enum.TextXAlignment.Left
dragBar.Parent = mainFrame

local dragCorner = Instance.new("UICorner")
dragCorner.CornerRadius = UDim2.new(0, 12)
dragCorner.Parent = dragBar

local dragging = false
local dragStart = nil
local startPos = nil

dragBar.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
		dragging = true
		dragStart = input.Position
		startPos = mainFrame.Position

		input.Changed:Connect(function()
			if input.UserInputState == Enum.UserInputState.End then
				dragging = false
			end
		end)
	end
end)

UserInputService.InputChanged:Connect(function(input)
	if dragging and (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseMovement) then
		local delta = input.Position - dragStart
		mainFrame.Position = UDim2.new(
			startPos.X.Scale,
			startPos.X.Offset + delta.X,
			startPos.Y.Scale,
			startPos.Y.Offset + delta.Y
		)
	end
end)

-- دالة البحث عن الأداة
local function findTargetItem(targetId)
	local searchRoots = {ReplicatedStorage, Lighting, workspace}
	for _, root in ipairs(searchRoots) do
		local ok, desc = pcall(function()
			return root:GetDescendants()
		end)
		if ok and desc then
			for _, obj in ipairs(desc) do
				if obj:IsA("Tool") then
					local idAttr = obj:GetAttribute("Id") or obj:GetAttribute("ID") or obj:GetAttribute("ItemId")
					if tostring(obj.Name) == targetId or tostring(idAttr) == targetId then
						return obj
					end
				end
			end
		end
	end
	return nil
end

-- دالة إعطاء الأداة
local function giveItemById(targetId)
	local backpack = player:FindFirstChildOfClass("Backpack")
	if not backpack then
		return false
	end

	local character = player.Character
	if (backpack:FindFirstChild(targetId)) or (character and character:FindFirstChild(targetId)) then
		return true
	end

	local template = findTargetItem(targetId)
	if template then
		local ok = pcall(function()
			local clone = template:Clone()
			clone.Parent = backpack
		end)
		return ok
	end

	return false
end

-- إنشاء زر
local function createWeaponButton(weaponId, yPos, bgColor)
	local btn = Instance.new("TextButton")
	btn.Name = "Btn_" .. weaponId
	btn.Size = UDim2.new(1, -16, 0, 38)
	btn.Position = UDim2.new(0, 8, 0, yPos)
	btn.BackgroundColor3 = bgColor
	btn.BorderSizePixel = 0
	btn.Text = "Add " .. weaponId
	btn.TextColor3 = Color3.fromRGB(255, 255, 255)
	btn.Font = Enum.Font.SourceSansBold
	btn.TextSize = 16
	btn.Parent = mainFrame

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim2.new(0, 8)
	corner.Parent = btn

	btn.MouseButton1Click:Connect(function()
		local ok = giveItemById(weaponId)
		if ok then
			btn.BackgroundColor3 = Color3.fromRGB(40, 167, 69)
			btn.Text = weaponId .. " Added"
		else
			btn.BackgroundColor3 = Color3.fromRGB(190, 60, 60)
			btn.Text = weaponId .. " Not Found"
		end
		task.delay(1.5, function()
			if btn and btn.Parent then
				btn.BackgroundColor3 = bgColor
				btn.Text = "Add " .. weaponId
			end
		end)
	end)
end

createWeaponButton("G21", 36, Color3.fromRGB(48, 115, 232))
createWeaponButton("G22", 80, Color3.fromRGB(110, 75, 215))

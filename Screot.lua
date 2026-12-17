local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- دالة البحث عن أداة/عنصر مطابق للمعرف أو الاسم في الأماكن المتاحة للعميل
local function findTargetItem(targetId)
	local searchRoots = {
		ReplicatedStorage,
		Lighting,
		workspace
	}

	for _, root in ipairs(searchRoots) do
		for _, obj in ipairs(root:GetDescendants()) do
			if obj:IsA("Tool") then
				local idAttr = obj:GetAttribute("Id") or obj:GetAttribute("ID") or obj:GetAttribute("ItemId")
				if tostring(obj.Name) == targetId or tostring(idAttr) == targetId then
					return obj
				end
			end
		end
	end

	return nil
end

-- دالة جلب العنصر إلى حقيبة اللاعب (Backpack)
local function giveItemById(targetId)
	local backpack = player:FindFirstChildOfClass("Backpack")
	if not backpack then
		warn("لم يتم العثور على Backpack الخاص باللاعب.")
		return false
	end

	local character = player.Character
	local existingInBackpack = backpack:FindFirstChild(targetId)
	local existingInChar = character and character:FindFirstChild(targetId)
	if existingInBackpack or existingInChar then
		print("العنصر " .. targetId .. " موجود بالفعل لديك.")
		return true
	end

	local template = findTargetItem(targetId)
	if template then
		local success, err = pcall(function()
			local clone = template:Clone()
			clone.Parent = backpack
		end)

		if success then
			print("تم جلب العنصر (" .. targetId .. ") إلى حقيبتك بنجاح.")
			return true
		else
			warn("تعذر نسخ العنصر إلى الحقيبة: " .. tostring(err))
			return false
		end
	else
		warn("لم يتم العثور على عنصر بالمعرف/الاسم (" .. targetId .. ") في المصادر المتاحة للعميل.")
		return false
	end
end

-- إزالة واجهة سابقة إن وُجدت عند إعادة التشغيل
local existingGui = playerGui:FindFirstChild("WeaponsPanelGui")
if existingGui then
	existingGui:Destroy()
end

-- إنشاء الواجهة الرئيسية
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "WeaponsPanelGui"
screenGui.ResetOnSpawn = false
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.Parent = playerGui

-- قائمة صغيرة قابلة للتحريك
local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainFrame"
mainFrame.Size = UDim2.new(0, 190, 0, 122)
mainFrame.Position = UDim2.new(0.05, 0, 0.35, 0)
mainFrame.BackgroundColor3 = Color3.fromRGB(24, 26, 32)
mainFrame.BorderSizePixel = 0
mainFrame.Active = true
mainFrame.Parent = screenGui

local frameCorner = Instance.new("UICorner")
frameCorner.CornerRadius = UDim2.new(0, 12)
frameCorner.Parent = mainFrame

local frameStroke = Instance.new("UIStroke")
frameStroke.Color = Color3.fromRGB(70, 76, 92)
frameStroke.Thickness = 1.2
frameStroke.Parent = mainFrame

-- شريط علوي لتحريك القائمة
local dragBar = Instance.new("Frame")
dragBar.Name = "DragBar"
dragBar.Size = UDim2.new(1, 0, 0, 28)
dragBar.BackgroundColor3 = Color3.fromRGB(36, 40, 49)
dragBar.BorderSizePixel = 0
dragBar.Active = true
dragBar.Parent = mainFrame

local dragCorner = Instance.new("UICorner")
dragCorner.CornerRadius = UDim2.new(0, 12)
dragCorner.Parent = dragBar

local titleLabel = Instance.new("TextLabel")
titleLabel.Size = UDim2.new(1, -12, 1, 0)
titleLabel.Position = UDim2.new(0, 8, 0, 0)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = "WEAPONS MENU"
titleLabel.TextColor3 = Color3.fromRGB(225, 230, 240)
titleLabel.Font = Enum.Font.GothamBold
titleLabel.TextSize = 11
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.Parent = dragBar

-- منطق السحب والتحريك (يدعم اللمس والماوس)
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

-- دالة مساعدة لإنشاء أزرار الإضافة
local function createWeaponButton(weaponId, yPos, accentColor)
	local button = Instance.new("TextButton")
	button.Name = "Add_" .. weaponId
	button.Size = UDim2.new(1, -16, 0, 36)
	button.Position = UDim2.new(0, 8, 0, yPos)
	button.BackgroundColor3 = accentColor
	button.BorderSizePixel = 0
	button.Text = "إضافة " .. weaponId
	button.TextColor3 = Color3.fromRGB(255, 255, 255)
	button.Font = Enum.Font.GothamBold
	button.TextSize = 13
	button.Parent = mainFrame

	local btnCorner = Instance.new("UICorner")
	btnCorner.CornerRadius = UDim2.new(0, 8)
	btnCorner.Parent = button

	button.MouseButton1Click:Connect(function()
		local ok = giveItemById(weaponId)
		if ok then
			button.BackgroundColor3 = Color3.fromRGB(40, 167, 69)
			button.Text = weaponId .. " (تمت الإضافة)"
			task.delay(1.5, function()
				if button and button.Parent then
					button.BackgroundColor3 = accentColor
					button.Text = "إضافة " .. weaponId
				end
			end)
		else
			button.BackgroundColor3 = Color3.fromRGB(190, 60, 60)
			button.Text = "غير موجود / محظور"
			task.delay(1.5, function()
				if button and button.Parent then
					button.BackgroundColor3 = accentColor
					button.Text = "إضافة " .. weaponId
				end
			end)
		end
	end)
end

-- زر إضافة G21 وزر إضافة G22
createWeaponButton("G21", 35, Color3.fromRGB(48, 115, 232))
createWeaponButton("G22", 77, Color3.fromRGB(110, 75, 215))

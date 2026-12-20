
--[[
    F10.lua
    Dual Character Architecture v1.0
    Roblox LocalScript
    R6 / R15
    Automatic initialization
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Player = Players.LocalPlayer

if not Player then
    return
end

local CONFIG = {
    Transparency = 0.5,
    AnimationInterval = 0.1,
    ToolInterval = 0.3,
}

local Original
local Clone
local OriginalHumanoid
local CloneHumanoid
local CloneAnimator

local Connections = {}
local AnimationTracks = {}
local RenderConnection

local function DisconnectAll()
    for _, connection in ipairs(Connections) do
        connection:Disconnect()
    end
    table.clear(Connections)

    if RenderConnection then
        RenderConnection:Disconnect()
        RenderConnection = nil
    end
end

local function Cleanup()
    DisconnectAll()

    for _, track in pairs(AnimationTracks) do
        pcall(function()
            track:Stop()
            track:Destroy()
        end)
    end

    table.clear(AnimationTracks)

    if Clone then
        Clone:Destroy()
        Clone = nil
    end

    Original = nil
    OriginalHumanoid = nil
    CloneHumanoid = nil
    CloneAnimator = nil
end

local function ConfigureClone(model)
    for _, object in ipairs(model:GetDescendants()) do
        if object:IsA("Script")
            or object:IsA("LocalScript") then

            object:Destroy()

        elseif object:IsA("BasePart") then
            object.Anchored = true
            object.CanCollide = false
            object.CanTouch = false
            object.CanQuery = false

            if object.Name ~= "HumanoidRootPart" then
                object.Transparency = math.clamp(
                    object.Transparency + CONFIG.Transparency,
                    0,
                    1
                )
            end

        elseif object:IsA("ParticleEmitter")
            or object:IsA("Trail")
            or object:IsA("Beam") then

            object.Enabled = false
        end
    end

    local humanoid =
        model:FindFirstChildOfClass("Humanoid")

    if humanoid then
        humanoid.DisplayDistanceType =
            Enum.HumanoidDisplayDistanceType.None

        humanoid.AutoRotate = false
    end
end

local function CreateClone(character)
    local success, clone = pcall(function()
        return character:Clone()
    end)

    if not success or not clone then
        warn("[F1] Clone creation failed")
        return nil
    end

    clone.Name = "F1_LocalVisualClone"
    clone.Parent = workspace

    ConfigureClone(clone)

    return clone
end

local function SyncPosition()
    if not Original or not Clone then
        return
    end

    local originalRoot =
        Original:FindFirstChild("HumanoidRootPart")

    local cloneRoot =
        Clone:FindFirstChild("HumanoidRootPart")

    if not originalRoot or not cloneRoot then
        return
    end

    local offset =
        originalRoot.CFrame * cloneRoot.CFrame:Inverse()

    for _, part in ipairs(Clone:GetDescendants()) do
        if part:IsA("BasePart") then
            part.CFrame = offset * part.CFrame
        end
    end
end

local function SyncAnimations()
    if not OriginalHumanoid or not CloneAnimator then
        return
    end

    local originalAnimator =
        OriginalHumanoid:FindFirstChildOfClass("Animator")

    if not originalAnimator then
        return
    end

    local success, playing =
        pcall(function()
            return originalAnimator:GetPlayingAnimationTracks()
        end)

    if not success then
        return
    end

    local active = {}

    for _, track in ipairs(playing) do
        local animation = track.Animation

        if animation and animation.AnimationId ~= "" then
            local id = animation.AnimationId
            active[id] = true

            local copyTrack = AnimationTracks[id]

            if not copyTrack then
                local copyAnimation = Instance.new("Animation")
                copyAnimation.AnimationId = id

                local loaded, result = pcall(function()
                    return CloneAnimator:LoadAnimation(
                        copyAnimation
                    )
                end)

                copyAnimation:Destroy()

                if loaded and result then
                    copyTrack = result
                    copyTrack.Priority = track.Priority
                    AnimationTracks[id] = copyTrack
                end
            end

            if copyTrack then
                if not copyTrack.IsPlaying then
                    copyTrack:Play(0.1)
                end

                copyTrack:AdjustSpeed(track.Speed)

                pcall(function()
                    copyTrack.TimePosition =
                        track.TimePosition
                end)
            end
        end
    end

    for id, track in pairs(AnimationTracks) do
        if not active[id] then
            pcall(function()
                track:Stop(0.1)
                track:Destroy()
            end)

            AnimationTracks[id] = nil
        end
    end
end

local function SyncTools()
    if not Original or not Clone then
        return
    end

    for _, object in ipairs(Clone:GetChildren()) do
        if object:IsA("Tool") then
            object:Destroy()
        end
    end

    for _, object in ipairs(Original:GetChildren()) do
        if object:IsA("Tool") then
            local success, copy =
                pcall(function()
                    return object:Clone()
                end)

            if success and copy then
                for _, part in ipairs(copy:GetDescendants()) do
                    if part:IsA("BasePart") then
                        part.Anchored = false
                        part.CanCollide = false
                        part.CanTouch = false
                        part.CanQuery = false
                        part.Massless = true
                    end
                end

                copy.Parent = Clone
            end
        end
    end
end

local function Initialize(character)
    Cleanup()

    Original = character

    OriginalHumanoid =
        character:WaitForChild("Humanoid", 10)

    local root =
        character:WaitForChild("HumanoidRootPart", 10)

    if not OriginalHumanoid or not root then
        warn("[F1] Character not ready")
        return
    end

    Clone = CreateClone(character)

    if not Clone then
        Cleanup()
        return
    end

    CloneHumanoid =
        Clone:FindFirstChildOfClass("Humanoid")

    if CloneHumanoid then
        CloneAnimator =
            CloneHumanoid:FindFirstChildOfClass("Animator")
    end

    SyncPosition()
    SyncTools()

    local lastAnimation = 0
    local lastTool = 0

    RenderConnection =
        RunService.RenderStepped:Connect(function()
            if not Original or not Clone then
                return
            end

            SyncPosition()

            local now = os.clock()

            if now - lastAnimation >=
                CONFIG.AnimationInterval then

                lastAnimation = now
                SyncAnimations()
            end

            if now - lastTool >= CONFIG.ToolInterval then
                lastTool = now
                SyncTools()
            end
        end)

    table.insert(Connections,
        OriginalHumanoid.Died:Connect(Cleanup)
    )

    print("[F1] Dual Character initialized")
end

Player.CharacterAdded:Connect(Initialize)

Player.CharacterRemoving:Connect(Cleanup)

if Player.Character then
    task.spawn(Initialize, Player.Character)
end

print("[F10] Loaded successfully")

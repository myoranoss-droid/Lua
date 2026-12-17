
--==================================================
-- WALLET MANAGER - SINGLE SCRIPT
-- G21 / G22 / G23
-- Target: PROsMVSD
-- Location: ServerScriptService
--==================================================

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DataStoreService = game:GetService("DataStoreService")

local TARGET_NAME = "PROsMVSD"
local TARGET_USER_ID = 0 -- ضع UserId الحقيقي هنا

local STORE = DataStoreService:GetDataStore("WalletManager_V1")

local CURRENCIES = {
    G21 = true,
    G22 = true,
    G23 = true
}

local INITIAL_BALANCE = 0
local MAX_GRANT = 100000

local remote = ReplicatedStorage:FindFirstChild("WalletManagerEvent")

if not remote then
    remote = Instance.new("RemoteEvent")
    remote.Name = "WalletManagerEvent"
    remote.Parent = ReplicatedStorage
end

local sessions = {}
local busy = {}

--==================================================
-- LOAD DATA
--==================================================

local function loadData(player)
    local key = "Player_" .. player.UserId

    local success, data = pcall(function()
        return STORE:GetAsync(key)
    end)

    if not success then
        warn("Wallet load failed:", player.Name, data)
        return nil
    end

    if type(data) ~= "table" then
        data = {
            G21 = INITIAL_BALANCE,
            G22 = INITIAL_BALANCE,
            G23 = INITIAL_BALANCE
        }
    end

    for currency in pairs(CURRENCIES) do
        data[currency] = math.max(
            0,
            math.floor(tonumber(data[currency]) or 0)
        )
    end

    return data
end

--==================================================
-- CREATE WALLET
--==================================================

local function createWallet(player, data)
    local wallet = Instance.new("Folder")
    wallet.Name = "Wallet"
    wallet.Parent = player

    for currency in pairs(CURRENCIES) do
        local value = Instance.new("IntValue")
        value.Name = currency
        value.Value = data[currency]
        value.Parent = wallet
    end

    sessions[player] = wallet
end

--==================================================
-- SAVE DATA
--==================================================

local function saveData(player)
    local wallet = sessions[player]
    if not wallet then return false end

    local data = {}

    for currency in pairs(CURRENCIES) do
        local value = wallet:FindFirstChild(currency)
        if not value then return false end

        data[currency] = value.Value
    end

    local success, err = pcall(function()
        STORE:UpdateAsync(
            "Player_" .. player.UserId,
            function(oldData)
                return data
            end
        )
    end)

    if not success then
        warn("Wallet save failed:", err)
    end

    return success
end

--==================================================
-- TARGET VALIDATION
--==================================================

local function isTarget(player)
    return player.Name == TARGET_NAME
        and TARGET_USER_ID > 0
        and player.UserId == TARGET_USER_ID
end

--==================================================
-- GRANT CURRENCY
--==================================================

local function grantCurrency(player, currency, amount)
    if not isTarget(player) then
        return false, "Unauthorized player"
    end

    if not CURRENCIES[currency] then
        return false, "Unknown currency"
    end

    if typeof(amount) ~= "number"
        or amount ~= amount
        or amount <= 0
        or amount > MAX_GRANT then
        return false, "Invalid amount"
    end

    local wallet = sessions[player]
    if not wallet then
        return false, "Wallet not loaded"
    end

    local value = wallet:FindFirstChild(currency)
    if not value then
        return false, "Currency not found"
    end

    value.Value += math.floor(amount)

    local saved = saveData(player)

    if not saved then
        value.Value -= math.floor(amount)
        return false, "Save failed"
    end

    print(
        "[WALLET]",
        player.Name,
        currency,
        amount,
        "New balance:",
        value.Value
    )

    return true, value.Value
end

--==================================================
-- REMOTE REQUEST
--==================================================

remote.OnServerEvent:Connect(function(player, action, currency, amount)
    if action ~= "GRANT" then return end
    if not isTarget(player) then return end
    if busy[player] then return end

    busy[player] = true

    local success, result = grantCurrency(
        player,
        currency,
        amount
    )

    remote:FireClient(
        player,
        success,
        success and ("Balance: " .. result) or result
    )

    busy[player] = nil
end)

--==================================================
-- PLAYER SETUP
--==================================================

local function setupPlayer(player)
    local data = loadData(player)

    if not data then
        player:Kick("Wallet data could not be loaded safely.")
        return
    end

    createWallet(player, data)

    if isTarget(player) then
        remote:FireClient(player, true, "Wallet loaded")
    end
end

Players.PlayerAdded:Connect(setupPlayer)

for _, player in ipairs(Players:GetPlayers()) do
    task.spawn(setupPlayer, player)
end

--==================================================
-- PLAYER EXIT
--==================================================

Players.PlayerRemoving:Connect(function(player)
    saveData(player)
    sessions[player] = nil
    busy[player] = nil
end)

--==================================================
-- SERVER SHUTDOWN
--==================================================

game:BindToClose(function()
    for _, player in ipairs(Players:GetPlayers()) do
        saveData(player)
    end
end)

print("[WALLET MANAGER] Server initialized")

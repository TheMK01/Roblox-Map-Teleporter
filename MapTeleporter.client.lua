--====================================================
-- ROBLOX MAP TELEPORTER V2 + DRAG OPEN BUTTON
-- Android / Delta | Client-side Luau
-- Finds map spawn points and offers local character teleport.
-- Does not bypass server checks or teleport between PlaceIds.
--====================================================

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local UserInputService = game:GetService("UserInputService")

local Player = Players.LocalPlayer
if not Player then
    warn("[Map Teleporter] LocalPlayer unavailable")
    return
end

local PlayerGui = Player:WaitForChild("PlayerGui")
local GUI_NAME = "MapTeleporterV1"

local old = PlayerGui:FindFirstChild(GUI_NAME)
if old then old:Destroy() end

local connections = {}
local buttonConnections = {}
local running = true
local entries = {}
local mode = "MAPS"

local function connect(signal, callback)
    local c = signal:Connect(callback)
    table.insert(connections, c)
    return c
end

local function lower(value)
    return string.lower(tostring(value or ""))
end

local function isSpawnName(name)
    name = lower(name)
    return name == "spawn"
        or name == "spawnlocation"
        or name:find("spawn", 1, true) ~= nil
        or name:find("teleport", 1, true) ~= nil
        or name:find("startpoint", 1, true) ~= nil
        or name:find("playerstart", 1, true) ~= nil
end

local GENERIC_AREA_NAMES = {
    spawn = true, spawns = true, spawnlocation = true, spawnlocations = true,
    teleport = true, teleports = true, points = true, locations = true,
    folder = true, model = true, workspace = true, map = true,
    effects = true, assets = true, objects = true
}

local function getMapLabel(part)
    -- Prefer the closest meaningful named container over technical folders.
    local node = part.Parent
    local closestArea
    local mapAncestor

    while node and node ~= Workspace do
        local name = tostring(node.Name)
        local n = lower(name)
        if not GENERIC_AREA_NAMES[n] and not n:match("^spawn[_%s%-]?%d*$") then
            if not closestArea then closestArea = name end
            if n:find("map", 1, true) or n:find("world", 1, true)
                or n:find("arena", 1, true) or n:find("zone", 1, true)
                or n:find("stage", 1, true) or n:find("level", 1, true) then
                mapAncestor = name
            end
        end
        node = node.Parent
    end

    local area = closestArea or part.Name
    if mapAncestor and mapAncestor ~= area then
        return area .. "  •  " .. mapAncestor
    end
    return area
end

local function scanMaps()
    table.clear(entries)
    local seen = {}

    for _, obj in ipairs(Workspace:GetDescendants()) do
        if obj:IsA("SpawnLocation") or (obj:IsA("BasePart") and isSpawnName(obj.Name)) then
            if obj:IsDescendantOf(Workspace) then
                local key = obj:GetFullName()
                if not seen[key] then
                    seen[key] = true
                    table.insert(entries, {
                        name = getMapLabel(obj),
                        target = obj
                    })
                end
            end
        end
    end

    table.sort(entries, function(a, b)
        return lower(a.name) < lower(b.name)
    end)
    return #entries
end


--====================================================
-- ADD-ON: KEEP DISCOVERED TELEPORT POINTS AFTER STREAM-OUT
-- Original V2 scan/teleport/UI code above remains intact.
--====================================================
local originalScanMaps = scanMaps
local persistentMapPoints = {}
local cachedPointsFolder = Workspace:FindFirstChild("MapTeleporter_CachedPoints_V2")

if not cachedPointsFolder then
    cachedPointsFolder = Instance.new("Folder")
    cachedPointsFolder.Name = "MapTeleporter_CachedPoints_V2"
    cachedPointsFolder.Parent = Workspace
end

local function scanMaps()
    -- Run the original V2 scan without changing its implementation.
    originalScanMaps()

    -- Save each discovered point's last known position.
    for _, entry in ipairs(entries) do
        local source = entry.target
        if source and source.Parent then
            local key = source:GetFullName()
            local saved = persistentMapPoints[key]

            if not saved then
                local proxy = Instance.new("Part")
                proxy.Name = "__MapTeleporter_CachedPoint"
                proxy.Size = Vector3.new(1, 1, 1)
                proxy.Anchored = true
                proxy.Transparency = 1
                proxy.CanCollide = false
                proxy.CanTouch = false
                proxy.CanQuery = false
                proxy.CFrame = source.CFrame
                proxy.Parent = cachedPointsFolder

                saved = {
                    name = entry.name,
                    target = proxy
                }
                persistentMapPoints[key] = saved
            else
                saved.name = entry.name
                saved.target.CFrame = source.CFrame
            end
        end
    end

    -- Rebuild the visible list from every point ever discovered this session.
    table.clear(entries)
    for _, saved in pairs(persistentMapPoints) do
        if saved.target and saved.target.Parent then
            table.insert(entries, {
                name = saved.name,
                target = saved.target
            })
        end
    end

    table.sort(entries, function(a, b)
        return lower(a.name) < lower(b.name)
    end)

    return #entries
end

local GUI = Instance.new("ScreenGui")
GUI.Name = GUI_NAME
GUI.ResetOnSpawn = false
GUI.DisplayOrder = 1000
GUI.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
GUI.Parent = PlayerGui

local Main = Instance.new("Frame")
Main.Name = "Main"
Main.Size = UDim2.fromOffset(285, 350)
Main.Position = UDim2.new(0, 12, 0.25, 0)
Main.BackgroundColor3 = Color3.fromRGB(22, 25, 34)
Main.BorderSizePixel = 0
Main.Active = true
Main.Parent = GUI
Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 10)

local Header = Instance.new("TextLabel")
Header.Size = UDim2.new(1, -44, 0, 34)
Header.Position = UDim2.fromOffset(10, 4)
Header.BackgroundTransparency = 1
Header.Text = "MAP TELEPORTER V1"
Header.TextColor3 = Color3.new(1, 1, 1)
Header.TextSize = 14
Header.Font = Enum.Font.GothamBold
Header.TextXAlignment = Enum.TextXAlignment.Left
Header.Parent = Main

local Hide = Instance.new("TextButton")
Hide.Size = UDim2.fromOffset(28, 26)
Hide.Position = UDim2.new(1, -34, 0, 7)
Hide.Text = "—"
Hide.TextColor3 = Color3.new(1, 1, 1)
Hide.BackgroundColor3 = Color3.fromRGB(65, 70, 85)
Hide.Font = Enum.Font.GothamBold
Hide.TextSize = 15
Hide.Parent = Main
Instance.new("UICorner", Hide).CornerRadius = UDim.new(0, 6)

local Status = Instance.new("TextLabel")
Status.Size = UDim2.new(1, -20, 0, 24)
Status.Position = UDim2.fromOffset(10, 70)
Status.BackgroundTransparency = 1
Status.Text = "Scanning map spawn points..."
Status.TextColor3 = Color3.fromRGB(190, 200, 215)
Status.TextSize = 11
Status.Font = Enum.Font.Gotham
Status.TextXAlignment = Enum.TextXAlignment.Left
Status.Parent = Main

local MapTab = Instance.new("TextButton")
MapTab.Size = UDim2.new(0.5, -12, 0, 26)
MapTab.Position = UDim2.fromOffset(10, 40)
MapTab.Text = "MAPS"
MapTab.TextColor3 = Color3.new(1, 1, 1)
MapTab.BackgroundColor3 = Color3.fromRGB(45, 105, 165)
MapTab.Font = Enum.Font.GothamBold
MapTab.TextSize = 11
MapTab.Parent = Main
Instance.new("UICorner", MapTab).CornerRadius = UDim.new(0, 6)

local PlayerTab = Instance.new("TextButton")
PlayerTab.Size = UDim2.new(0.5, -12, 0, 26)
PlayerTab.Position = UDim2.new(0.5, 2, 0, 40)
PlayerTab.Text = "PLAYERS"
PlayerTab.TextColor3 = Color3.new(1, 1, 1)
PlayerTab.BackgroundColor3 = Color3.fromRGB(43, 49, 64)
PlayerTab.Font = Enum.Font.GothamBold
PlayerTab.TextSize = 11
PlayerTab.Parent = Main
Instance.new("UICorner", PlayerTab).CornerRadius = UDim.new(0, 6)

local Refresh = Instance.new("TextButton")
Refresh.Size = UDim2.new(1, -20, 0, 30)
Refresh.Position = UDim2.fromOffset(10, 94)
Refresh.Text = "RESCAN MAPS"
Refresh.TextColor3 = Color3.new(1, 1, 1)
Refresh.BackgroundColor3 = Color3.fromRGB(45, 105, 165)
Refresh.Font = Enum.Font.GothamBold
Refresh.TextSize = 12
Refresh.Parent = Main
Instance.new("UICorner", Refresh).CornerRadius = UDim.new(0, 7)

local List = Instance.new("ScrollingFrame")
List.Name = "MapList"
List.Size = UDim2.new(1, -20, 1, -140)
List.Position = UDim2.fromOffset(10, 134)
List.BackgroundColor3 = Color3.fromRGB(15, 18, 25)
List.BorderSizePixel = 0
List.ScrollBarThickness = 5
List.CanvasSize = UDim2.new()
List.AutomaticCanvasSize = Enum.AutomaticSize.Y
List.Parent = Main
Instance.new("UICorner", List).CornerRadius = UDim.new(0, 7)

local Layout = Instance.new("UIListLayout")
Layout.Padding = UDim.new(0, 5)
Layout.SortOrder = Enum.SortOrder.LayoutOrder
Layout.Parent = List

local Padding = Instance.new("UIPadding")
Padding.PaddingTop = UDim.new(0, 6)
Padding.PaddingBottom = UDim.new(0, 6)
Padding.PaddingLeft = UDim.new(0, 6)
Padding.PaddingRight = UDim.new(0, 6)
Padding.Parent = List

local function clearButtons()
    for _, c in ipairs(buttonConnections) do
        pcall(function() c:Disconnect() end)
    end
    table.clear(buttonConnections)
    for _, child in ipairs(List:GetChildren()) do
        if child:IsA("TextButton") then child:Destroy() end
    end
end

local function teleportTo(target)
    if not target or not target.Parent then
        Status.Text = "Spawn point no longer exists. Rescan."
        return
    end

    local character = Player.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")

    if not root or not humanoid or humanoid.Health <= 0 then
        Status.Text = "Character unavailable or dead."
        return
    end

    local ok = pcall(function()
        pcall(function()
            Player:RequestStreamAroundAsync(target.Position)
        end)
        root.CFrame = target.CFrame + Vector3.new(0, 4, 0)
    end)

    Status.Text = ok and "Teleport requested (client-side)." or "Teleport failed."
end

local function addListButton(name, label, callback, index)
    local button = Instance.new("TextButton")
    button.Name = name
    button.Size = UDim2.new(1, -4, 0, 36)
    button.BackgroundColor3 = Color3.fromRGB(43, 49, 64)
    button.TextColor3 = Color3.new(1, 1, 1)
    button.Font = Enum.Font.Gotham
    button.TextSize = 11
    button.TextWrapped = true
    button.Text = label
    button.LayoutOrder = index
    button.Parent = List
    Instance.new("UICorner", button).CornerRadius = UDim.new(0, 6)
    table.insert(buttonConnections, button.Activated:Connect(callback))
end

local function refreshList()
    clearButtons()

    if mode == "MAPS" then
        local count = scanMaps()
        for index, entry in ipairs(entries) do
            addListButton("Map_" .. index, entry.name, function()
                teleportTo(entry.target)
            end, index)
        end
        Status.Text = count > 0
            and (tostring(count) .. " khu vực/điểm dịch chuyển. Chạm để đến.")
            or "Không tìm thấy điểm spawn có thể nhận diện."
        Refresh.Text = "RESCAN MAPS"
        MapTab.BackgroundColor3 = Color3.fromRGB(45, 105, 165)
        PlayerTab.BackgroundColor3 = Color3.fromRGB(43, 49, 64)
    else
        local playerList = {}
        for _, targetPlayer in ipairs(Players:GetPlayers()) do
            if targetPlayer ~= Player then table.insert(playerList, targetPlayer) end
        end
        table.sort(playerList, function(a, b)
            return lower(a.DisplayName) < lower(b.DisplayName)
        end)

        for index, targetPlayer in ipairs(playerList) do
            local label = targetPlayer.DisplayName .. "  (@" .. targetPlayer.Name .. ")"
            addListButton("Player_" .. targetPlayer.UserId, label, function()
                local character = targetPlayer.Character
                local targetRoot = character and character:FindFirstChild("HumanoidRootPart")
                if not targetRoot then
                    Status.Text = "Người chơi chưa tải nhân vật hoặc đã rời game."
                    return
                end
                local ok = pcall(function()
                    pcall(function()
                        Player:RequestStreamAroundAsync(targetRoot.Position)
                    end)
                    local myCharacter = Player.Character
                    local myRoot = myCharacter and myCharacter:FindFirstChild("HumanoidRootPart")
                    local myHumanoid = myCharacter and myCharacter:FindFirstChildOfClass("Humanoid")
                    if not myRoot or not myHumanoid or myHumanoid.Health <= 0 then
                        error("Local character unavailable")
                    end
                    myRoot.CFrame = targetRoot.CFrame * CFrame.new(0, 2, 4)
                end)
                Status.Text = ok
                    and ("Đã gửi yêu cầu dịch chuyển đến " .. targetPlayer.DisplayName .. " (client-side).")
                    or "Không thể dịch chuyển đến người chơi này."
            end, index)
        end

        Status.Text = #playerList > 0
            and (tostring(#playerList) .. " người chơi. Chạm tên để đến gần họ.")
            or "Không có người chơi nào khác trong server."
        Refresh.Text = "REFRESH PLAYERS"
        MapTab.BackgroundColor3 = Color3.fromRGB(43, 49, 64)
        PlayerTab.BackgroundColor3 = Color3.fromRGB(45, 105, 165)
    end
end

connect(Refresh.Activated, refreshList)
connect(MapTab.Activated, function()
    mode = "MAPS"
    refreshList()
end)
connect(PlayerTab.Activated, function()
    mode = "PLAYERS"
    refreshList()
end)
connect(Players.PlayerAdded, function()
    if mode == "PLAYERS" then refreshList() end
end)
connect(Players.PlayerRemoving, function()
    if mode == "PLAYERS" then refreshList() end
end)

local Open = Instance.new("TextButton")
Open.Name = "MAP_OPEN"
Open.Size = UDim2.fromOffset(54, 42)
Open.Position = UDim2.new(0, 12, 0.25, 0)
Open.BackgroundColor3 = Color3.fromRGB(35, 125, 95)
Open.TextColor3 = Color3.new(1, 1, 1)
Open.Text = "MAP\nOPEN"
Open.TextSize = 11
Open.Font = Enum.Font.GothamBold
Open.Visible = false
Open.Active = true
Open.Parent = GUI
Instance.new("UICorner", Open).CornerRadius = UDim.new(0, 8)

connect(Hide.Activated, function()
    Main.Visible = false
    Open.Visible = true
end)

local openDragging = false
local openDragInput, openDragStart, openStartPosition
local suppressOpenTap = false

connect(Open.Activated, function()
    if suppressOpenTap then
        suppressOpenTap = false
        return
    end
    Main.Visible = true
    Open.Visible = false
end)

-- Drag the floating MAP OPEN button with touch or mouse.
connect(Open.InputBegan, function(input)
    if input.UserInputType == Enum.UserInputType.Touch
        or input.UserInputType == Enum.UserInputType.MouseButton1 then
        openDragging = true
        openDragInput = input
        openDragStart = input.Position
        openStartPosition = Open.Position
        suppressOpenTap = false
    end
end)

-- Drag the panel by its title area (touch or mouse).
local dragging = false
local dragInput, dragStart, startPosition

connect(Header.InputBegan, function(input)
    if input.UserInputType == Enum.UserInputType.Touch
        or input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragInput = input
        dragStart = input.Position
        startPosition = Main.Position
    end
end)

connect(UserInputService.InputChanged, function(input)
    if dragging and (input == dragInput
        or input.UserInputType == Enum.UserInputType.MouseMovement) then
        local delta = input.Position - dragStart
        Main.Position = UDim2.new(
            startPosition.X.Scale, startPosition.X.Offset + delta.X,
            startPosition.Y.Scale, startPosition.Y.Offset + delta.Y
        )
    end

    if openDragging and (input == openDragInput
        or input.UserInputType == Enum.UserInputType.MouseMovement) then
        local delta = input.Position - openDragStart
        if math.abs(delta.X) > 5 or math.abs(delta.Y) > 5 then
            suppressOpenTap = true
        end
        Open.Position = UDim2.new(
            openStartPosition.X.Scale, openStartPosition.X.Offset + delta.X,
            openStartPosition.Y.Scale, openStartPosition.Y.Offset + delta.Y
        )
    end
end)

connect(UserInputService.InputEnded, function(input)
    if input == dragInput
        or input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = false
        dragInput = nil
    end
    if input == openDragInput
        or input.UserInputType == Enum.UserInputType.MouseButton1 then
        openDragging = false
        openDragInput = nil
    end
end)

local function cleanup()
    if not running then return end
    running = false
    for _, c in ipairs(connections) do
        pcall(function() c:Disconnect() end)
    end
    for _, c in ipairs(buttonConnections) do
        pcall(function() c:Disconnect() end)
    end
    table.clear(connections)
    table.clear(buttonConnections)
    if GUI and GUI.Parent then GUI:Destroy() end
    if _G.MAP_TELEPORTER_V1_CLEANUP == cleanup then
        _G.MAP_TELEPORTER_V1_CLEANUP = nil
    end
end

if _G.MAP_TELEPORTER_V1_CLEANUP then
    pcall(_G.MAP_TELEPORTER_V1_CLEANUP)
end
_G.MAP_TELEPORTER_V1_CLEANUP = cleanup
connect(GUI.Destroying, cleanup)

refreshList()
print("[Map Teleporter V2] Loaded. Floating open button is draggable.")

--====================================================
-- ROBLOX MAP TELEPORTER V4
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

local GUI = Instance.new("ScreenGui")
GUI.Name = GUI_NAME
GUI.ResetOnSpawn = false
GUI.DisplayOrder = 1000
GUI.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
GUI.Parent = PlayerGui

local Main = Instance.new("Frame")
Main.Name = "Main"
Main.Size = UDim2.fromOffset(300, 390)
Main.Position = UDim2.new(0, 14, 0.2, 0)
Main.BackgroundColor3 = Color3.fromRGB(17, 21, 31)
Main.BorderSizePixel = 0
Main.Active = true
Main.Parent = GUI
Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 14)

local MainStroke = Instance.new("UIStroke")
MainStroke.Color = Color3.fromRGB(65, 91, 125)
MainStroke.Transparency = 0.25
MainStroke.Thickness = 1.2
MainStroke.Parent = Main

local MainGradient = Instance.new("UIGradient")
MainGradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(28, 38, 55)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(14, 18, 27))
})
MainGradient.Rotation = 90
MainGradient.Parent = Main

local Header = Instance.new("TextLabel")
Header.Size = UDim2.new(1, -58, 0, 38)
Header.Position = UDim2.fromOffset(14, 5)
Header.BackgroundTransparency = 1
Header.Text = "MAP TELEPORTER  •  V4"
Header.TextColor3 = Color3.fromRGB(240, 246, 255)
Header.TextSize = 13
Header.Font = Enum.Font.GothamBold
Header.TextXAlignment = Enum.TextXAlignment.Left
Header.Parent = Main

local Hide = Instance.new("TextButton")
Hide.Size = UDim2.fromOffset(30, 28)
Hide.Position = UDim2.new(1, -40, 0, 9)
Hide.Text = "×"
Hide.TextColor3 = Color3.fromRGB(235, 242, 255)
Hide.BackgroundColor3 = Color3.fromRGB(49, 62, 82)
Hide.Font = Enum.Font.GothamBold
Hide.TextSize = 15
Hide.Parent = Main
Instance.new("UICorner", Hide).CornerRadius = UDim.new(0, 6)

local Status = Instance.new("TextLabel")
Status.Size = UDim2.new(1, -24, 0, 34)
Status.Position = UDim2.fromOffset(12, 75)
Status.BackgroundColor3 = Color3.fromRGB(25, 34, 48)
Status.BackgroundTransparency = 0
Status.Text = "Scanning map spawn points..."
Status.TextColor3 = Color3.fromRGB(192, 211, 233)
Status.TextSize = 10
Status.Font = Enum.Font.Gotham
Status.TextXAlignment = Enum.TextXAlignment.Left
Status.Parent = Main
Status.TextWrapped = true
Status.TextXAlignment = Enum.TextXAlignment.Left
local StatusPadding = Instance.new("UIPadding")
StatusPadding.PaddingLeft = UDim.new(0, 9)
StatusPadding.PaddingRight = UDim.new(0, 7)
StatusPadding.Parent = Status
Instance.new("UICorner", Status).CornerRadius = UDim.new(0, 8)

local Accent = Instance.new("Frame")
Accent.Size = UDim2.new(1, -28, 0, 2)
Accent.Position = UDim2.fromOffset(14, 43)
Accent.BackgroundColor3 = Color3.fromRGB(75, 166, 255)
Accent.BorderSizePixel = 0
Accent.Parent = Main
Instance.new("UICorner", Accent).CornerRadius = UDim.new(1, 0)

local MapTab = Instance.new("TextButton")
MapTab.Size = UDim2.new(0.5, -14, 0, 30)
MapTab.Position = UDim2.fromOffset(12, 48)
MapTab.Text = "MAPS"
MapTab.TextColor3 = Color3.new(1, 1, 1)
MapTab.BackgroundColor3 = Color3.fromRGB(45, 105, 165)
MapTab.Font = Enum.Font.GothamBold
MapTab.TextSize = 11
MapTab.Parent = Main
Instance.new("UICorner", MapTab).CornerRadius = UDim.new(0, 6)

local PlayerTab = Instance.new("TextButton")
PlayerTab.Size = UDim2.new(0.5, -14, 0, 30)
PlayerTab.Position = UDim2.new(0.5, 2, 0, 48)
PlayerTab.Text = "PLAYERS"
PlayerTab.TextColor3 = Color3.new(1, 1, 1)
PlayerTab.BackgroundColor3 = Color3.fromRGB(43, 49, 64)
PlayerTab.Font = Enum.Font.GothamBold
PlayerTab.TextSize = 11
PlayerTab.Parent = Main
Instance.new("UICorner", PlayerTab).CornerRadius = UDim.new(0, 6)

local Refresh = Instance.new("TextButton")
Refresh.Size = UDim2.new(1, -24, 0, 32)
Refresh.Position = UDim2.fromOffset(12, 121)
Refresh.Text = "RESCAN MAPS"
Refresh.TextColor3 = Color3.new(1, 1, 1)
Refresh.BackgroundColor3 = Color3.fromRGB(35, 112, 185)
Refresh.Font = Enum.Font.GothamBold
Refresh.TextSize = 12
Refresh.Parent = Main
Instance.new("UICorner", Refresh).CornerRadius = UDim.new(0, 7)

local List = Instance.new("ScrollingFrame")
List.Name = "MapList"
List.Size = UDim2.new(1, -24, 1, -169)
List.Position = UDim2.fromOffset(12, 161)
List.BackgroundColor3 = Color3.fromRGB(12, 17, 26)
List.BorderSizePixel = 0
List.ScrollBarThickness = 5
List.CanvasSize = UDim2.new()
List.AutomaticCanvasSize = Enum.AutomaticSize.Y
List.Parent = Main
Instance.new("UICorner", List).CornerRadius = UDim.new(0, 10)
local ListStroke = Instance.new("UIStroke")
ListStroke.Color = Color3.fromRGB(46, 62, 83)
ListStroke.Transparency = 0.35
ListStroke.Parent = List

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
    if not target or not target:IsA("BasePart") or not target:IsDescendantOf(Workspace) then
        Status.Text = "Điểm đến không còn khả dụng. Hãy quét lại map."
        return
    end

    local character = Player.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    if not character or not humanoid or humanoid.Health <= 0 then
        Status.Text = "Nhân vật chưa sẵn sàng hoặc đã bị hạ."
        return
    end

    -- Cache destination before streaming; far destinations may take time to load.
    local destination = target.CFrame
    local distance = 0
    local root = character:FindFirstChild("HumanoidRootPart")
    if root then
        distance = math.floor((root.Position - destination.Position).Magnitude)
    end

    Status.Text = "Đang yêu cầu tải khu vực đích (" .. tostring(distance) .. " studs)..."

    local streamed, streamError = pcall(function()
        -- RequestStreamAroundAsync yields while Roblox streams the target region.
        -- A timeout prevents the UI action from waiting forever.
        Player:RequestStreamAroundAsync(destination.Position, 10)
    end)

    if not running or not GUI.Parent then return end

    character = Player.Character
    humanoid = character and character:FindFirstChildOfClass("Humanoid")
    root = character and character:FindFirstChild("HumanoidRootPart")
    if not character or not root or not humanoid or humanoid.Health <= 0 then
        Status.Text = "Nhân vật không còn sẵn sàng. Hãy thử lại."
        return
    end

    local moved, moveError = pcall(function()
        -- Pivot the whole character instead of moving only its root part.
        character:PivotTo(destination + Vector3.new(0, 5, 0))
        root.AssemblyLinearVelocity = Vector3.zero
        root.AssemblyAngularVelocity = Vector3.zero
    end)

    if moved then
        Status.Text = streamed
            and "Đã gửi lệnh dịch chuyển đến khu vực xa (client-side)."
            or "Đã thử dịch chuyển; Roblox chưa xác nhận tải xong khu vực."
    else
        Status.Text = "Dịch chuyển thất bại: " .. tostring(moveError or streamError)
    end
end

local function addListButton(name, label, callback, index)
    local button = Instance.new("TextButton")
    button.Name = name
    button.Size = UDim2.new(1, -4, 0, 42)
    button.BackgroundColor3 = Color3.fromRGB(30, 43, 61)
    button.TextColor3 = Color3.new(1, 1, 1)
    button.Font = Enum.Font.Gotham
    button.TextSize = 12
    button.TextWrapped = true
    button.TextXAlignment = Enum.TextXAlignment.Left
    button.Text = label
    button.LayoutOrder = index
    button.Parent = List
    Instance.new("UICorner", button).CornerRadius = UDim.new(0, 8)
    local buttonPadding = Instance.new("UIPadding")
    buttonPadding.PaddingLeft = UDim.new(0, 10)
    buttonPadding.PaddingRight = UDim.new(0, 8)
    buttonPadding.Parent = button
    local buttonStroke = Instance.new("UIStroke")
    buttonStroke.Color = Color3.fromRGB(62, 83, 109)
    buttonStroke.Transparency = 0.55
    buttonStroke.Parent = button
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
Open.Size = UDim2.fromOffset(62, 48)
Open.Position = UDim2.new(0, 14, 0.25, 0)
Open.BackgroundColor3 = Color3.fromRGB(25, 125, 105)
Open.TextColor3 = Color3.new(1, 1, 1)
Open.Text = "MAP\nOPEN"
Open.TextSize = 11
Open.Font = Enum.Font.GothamBold
Open.Visible = false
Open.Active = true
Open.Parent = GUI
Instance.new("UICorner", Open).CornerRadius = UDim.new(0, 12)
local OpenStroke = Instance.new("UIStroke")
OpenStroke.Color = Color3.fromRGB(120, 230, 195)
OpenStroke.Thickness = 1.2
OpenStroke.Transparency = 0.15
OpenStroke.Parent = Open

connect(Hide.Activated, function()
    Main.Visible = false
    Open.Visible = true
end)

connect(Open.Activated, function()
    if suppressOpenTap then
        suppressOpenTap = false
        return
    end
    Main.Visible = true
    Open.Visible = false
end)

-- Drag the main panel by its title and the floating reopen button itself.
local dragging = false
local dragInput, dragStart, startPosition
local openDragging = false
local openDragInput, openDragStart, openStartPosition
local suppressOpenTap = false
local function isPointerInput(input)
    return input.UserInputType == Enum.UserInputType.Touch
        or input.UserInputType == Enum.UserInputType.MouseButton1
end

connect(Header.InputBegan, function(input)
    if isPointerInput(input) then
        dragging = true
        dragInput = input
        dragStart = input.Position
        startPosition = Main.Position
    end
end)

connect(Open.InputBegan, function(input)
    if isPointerInput(input) then
        openDragging = true
        openDragInput = input
        openDragStart = input.Position
        openStartPosition = Open.Position
        suppressOpenTap = false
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
print("[Map Teleporter V4] Loaded. Draggable reopen button and refreshed touch UI.")

-- language: Lua, file: MM2_Meteor_V14.lua
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local TeleportService = game:GetService("TeleportService")

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera
local playerGui = player:WaitForChild("PlayerGui")

-- ==========================================
-- 1. VARIABLES & CONFIG
-- ==========================================
local Config = {
    Godmode = true,
    Flying = false,
    Speed = 50,
    WalkSpeed = 16,
    Hitbox = false,
    RoleSniper = false,
    RoleEsp = false,
    Noclip = false
}

local flying = false
local speed = Config.Speed
local walkSpeed = Config.WalkSpeed
local hitboxEnabled = Config.Hitbox
local roleSniperEnabled = Config.RoleSniper
local roleEspEnabled = Config.RoleEsp
local noclipEnabled = Config.Noclip
local godmodeEnabled = Config.Godmode
local isMinimized = false
local bv, bg, flyConn
local accentColor = Color3.fromHex("#FF2A55")

-- ==========================================
-- 2. PREMIUM UI CREATION
-- ==========================================
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "MeteorElite"
screenGui.ResetOnSpawn = false
screenGui.Parent = playerGui

local mainFrame = Instance.new("Frame", screenGui)
mainFrame.Size = UDim2.new(0, 600, 0, 420)
mainFrame.Position = UDim2.new(0.5, -300, 0.5, -210)
mainFrame.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
mainFrame.BackgroundTransparency = 0.15
mainFrame.BorderSizePixel = 0
mainFrame.Active = true
mainFrame.Draggable = true
mainFrame.ClipsDescendants = true

local bgGradient = Instance.new("UIGradient", mainFrame)
bgGradient.Color = ColorSequence.new{
    ColorSequenceKeypoint.new(0, Color3.fromHex("#0A0405")), 
    ColorSequenceKeypoint.new(0.5, Color3.fromHex("#2C0711")), 
    ColorSequenceKeypoint.new(1, Color3.fromHex("#5A0E21")) 
}
bgGradient.Rotation = 45

local uiCorner = Instance.new("UICorner", mainFrame)
uiCorner.CornerRadius = UDim.new(0, 12)

local uiStroke = Instance.new("UIStroke", mainFrame)
uiStroke.Color = Color3.fromHex("#FF2A55")
uiStroke.Thickness = 1.5
uiStroke.Transparency = 0.3

-- Top Bar
local topBar = Instance.new("Frame", mainFrame)
topBar.Size = UDim2.new(1, 0, 0, 45)
topBar.BackgroundColor3 = Color3.fromHex("#0A0405")
topBar.BackgroundTransparency = 0.4
topBar.BorderSizePixel = 0
local topCorner = Instance.new("UICorner", topBar)
topCorner.CornerRadius = UDim.new(0, 12)

local title = Instance.new("TextLabel", topBar)
title.Size = UDim2.new(0, 200, 1, 0)
title.Position = UDim2.new(0, 15, 0, 0)
title.BackgroundTransparency = 1
title.Text = "METEOR MM2"
title.TextColor3 = Color3.fromHex("#FFFFFF")
title.TextXAlignment = Enum.TextXAlignment.Left
title.Font = Enum.Font.GothamBlack
title.TextSize = 15

local minBtn = Instance.new("TextButton", topBar)
minBtn.Size = UDim2.new(0, 30, 0, 30)
minBtn.Position = UDim2.new(1, -35, 0.5, -15)
minBtn.BackgroundTransparency = 1
minBtn.Text = "—"
minBtn.TextColor3 = Color3.fromHex("#FF5555")
minBtn.Font = Enum.Font.GothamBold
minBtn.TextSize = 18

minBtn.MouseButton1Click:Connect(function()
    isMinimized = not isMinimized
    if isMinimized then
        minBtn.Text = "+"
        TweenService:Create(mainFrame, TweenInfo.new(0.3, Enum.EasingStyle.Quart), {Size = UDim2.new(0, 300, 0, 45)}):Play()
        sidebar.Visible = false
        contentArea.Visible = false
    else
        minBtn.Text = "—"
        TweenService:Create(mainFrame, TweenInfo.new(0.3, Enum.EasingStyle.Quart), {Size = UDim2.new(0, 600, 0, 420)}):Play()
        sidebar.Visible = true
        contentArea.Visible = true
    end
end)

-- Notification
local function showNotification(text)
    local notif = Instance.new("Frame", mainFrame)
    notif.Size = UDim2.new(1, -30, 0, 40)
    notif.Position = UDim2.new(0, 15, 1, 10)
    notif.BackgroundColor3 = Color3.fromHex("#0A0405")
    notif.ZIndex = 50
    local nCorner = Instance.new("UICorner", notif)
    nCorner.CornerRadius = UDim.new(0, 8)
    local nStroke = Instance.new("UIStroke", notif)
    nStroke.Color = accentColor
    
    local nText = Instance.new("TextLabel", notif)
    nText.Size = UDim2.new(1, -20, 1, 0)
    nText.Position = UDim2.new(0, 10, 0, 0)
    nText.BackgroundTransparency = 1
    nText.Text = text
    nText.TextColor3 = Color3.fromHex("#FFFFFF")
    nText.Font = Enum.Font.GothamBold
    nText.TextSize = 12
    nText.TextXAlignment = Enum.TextXAlignment.Left
    nText.ZIndex = 51

    TweenService:Create(notif, TweenInfo.new(0.3, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {Position = UDim2.new(0, 15, 1, -50)}):Play()
    task.delay(3, function()
        TweenService:Create(notif, TweenInfo.new(0.3, Enum.EasingStyle.Quart, Enum.EasingDirection.In), {Position = UDim2.new(0, 15, 1, 10)}):Play()
        task.wait(0.4)
        notif:Destroy()
    end)
end

-- ==========================================
-- 3. SIDEBAR & TABS
-- ==========================================
local sidebar = Instance.new("Frame", mainFrame)
sidebar.Size = UDim2.new(0, 150, 1, -45)
sidebar.Position = UDim2.new(0, 0, 0, 45)
sidebar.BackgroundColor3 = Color3.fromHex("#050203")
sidebar.BackgroundTransparency = 0.5
sidebar.BorderSizePixel = 0

local sidebarLayout = Instance.new("UIListLayout", sidebar)
sidebarLayout.SortOrder = Enum.SortOrder.LayoutOrder
sidebarLayout.Padding = UDim.new(0, 2)

local contentArea = Instance.new("Frame", mainFrame)
contentArea.Size = UDim2.new(1, -150, 1, -45)
contentArea.Position = UDim2.new(0, 150, 0, 45)
contentArea.BackgroundTransparency = 1

local function createTab(name)
    local scroll = Instance.new("ScrollingFrame", contentArea)
    scroll.Name = name .. "Tab"
    scroll.Size = UDim2.new(1, 0, 1, 0)
    scroll.BackgroundTransparency = 1
    scroll.BorderSizePixel = 0
    scroll.ScrollBarThickness = 3
    scroll.ScrollBarImageColor3 = accentColor
    scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
    scroll.Visible = false
    
    local layout = Instance.new("UIListLayout", scroll)
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Padding = UDim.new(0, 8)
    layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
    
    layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        scroll.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y + 20)
    end)
    return scroll
end

local mainTab = createTab("Main")
local combatTab = createTab("Combat")
local visualTab = createTab("Visuals")
local emotesTab = createTab("Emotes")
local settingsTab = createTab("Settings")

local activeBtn = nil
local function switchTab(tab, btn)
    for _, child in ipairs(contentArea:GetChildren()) do
        if child:IsA("ScrollingFrame") then child.Visible = false end
    end
    tab.Visible = true
    
    if activeBtn then 
        activeBtn.TextColor3 = Color3.fromHex("#A3A3A3")
        activeBtn.BackgroundTransparency = 1
    end
    btn.TextColor3 = accentColor
    btn.BackgroundTransparency = 0.8
    btn.BackgroundColor3 = accentColor
    activeBtn = btn
end

local function createSidebarBtn(text, icon, order, tab)
    local btn = Instance.new("TextButton", sidebar)
    btn.Size = UDim2.new(1, 0, 0, 40)
    btn.BackgroundColor3 = accentColor
    btn.BackgroundTransparency = 1
    btn.Text = "  " .. icon .. "  " .. text
    btn.TextColor3 = Color3.fromHex("#A3A3A3")
    btn.TextXAlignment = Enum.TextXAlignment.Left
    btn.Font = Enum.Font.GothamMedium
    btn.TextSize = 13
    btn.LayoutOrder = order
    
    local corner = Instance.new("UICorner", btn)
    corner.CornerRadius = UDim.new(0, 6)
    
    btn.MouseButton1Click:Connect(function() switchTab(tab, btn) end)
    return btn
end

local mainBtn = createSidebarBtn("Main", "🏠", 1, mainTab)
createSidebarBtn("Combat", "⚔️", 2, combatTab)
createSidebarBtn("Visuals", "👁️", 3, visualTab)
createSidebarBtn("Emotes", "😀", 4, emotesTab)
createSidebarBtn("Settings", "⚙️", 5, settingsTab)

-- ==========================================
-- 4. COMPONENT BUILDERS
-- ==========================================
local function addHeader(tab, text)
    local header = Instance.new("TextLabel", tab)
    header.Size = UDim2.new(1, -20, 0, 35)
    header.BackgroundTransparency = 1
    header.Text = text
    header.TextColor3 = Color3.fromHex("#FFFFFF")
    header.TextXAlignment = Enum.TextXAlignment.Left
    header.Font = Enum.Font.GothamBlack
    header.TextSize = 16
    header.LayoutOrder = 1
end

local function createCard(tab, title, desc, order, controlType, callback, defaultValue)
    local card = Instance.new("Frame", tab)
    card.Size = UDim2.new(1, -30, 0, 55)
    card.BackgroundColor3 = Color3.fromHex("#110A0C")
    card.BackgroundTransparency = 0.3
    card.BorderSizePixel = 0
    card.LayoutOrder = order
    
    local cardCorner = Instance.new("UICorner", card)
    cardCorner.CornerRadius = UDim.new(0, 8)
    local stroke = Instance.new("UIStroke", card)
    stroke.Color = Color3.fromHex("#2A1218")
    stroke.Thickness = 1

    local hoverBtn = Instance.new("TextButton", card)
    hoverBtn.Size = UDim2.new(1, 0, 1, 0)
    hoverBtn.BackgroundTransparency = 1
    hoverBtn.Text = ""
    
    hoverBtn.MouseEnter:Connect(function()
        TweenService:Create(card, TweenInfo.new(0.2), {BackgroundTransparency = 0.1}):Play()
        TweenService:Create(stroke, TweenInfo.new(0.2), {Color = accentColor}):Play()
    end)
    hoverBtn.MouseLeave:Connect(function()
        TweenService:Create(card, TweenInfo.new(0.2), {BackgroundTransparency = 0.3}):Play()
        TweenService:Create(stroke, TweenInfo.new(0.2), {Color = Color3.fromHex("#2A1218")}):Play()
    end)

    local rTitle = Instance.new("TextLabel", card)
    rTitle.Size = UDim2.new(1, -80, 0, 20)
    rTitle.Position = UDim2.new(0, 15, 0, 10)
    rTitle.BackgroundTransparency = 1
    rTitle.Text = title
    rTitle.TextColor3 = Color3.fromHex("#FFFFFF")
    rTitle.TextXAlignment = Enum.TextXAlignment.Left
    rTitle.Font = Enum.Font.GothamBold
    rTitle.TextSize = 14
    rTitle.ZIndex = 2

    local rDesc = Instance.new("TextLabel", card)
    rDesc.Size = UDim2.new(1, -80, 0, 15)
    rDesc.Position = UDim2.new(0, 15, 0, 30)
    rDesc.BackgroundTransparency = 1
    rDesc.Text = desc
    rDesc.TextColor3 = Color3.fromHex("#888888")
    rDesc.TextXAlignment = Enum.TextXAlignment.Left
    rDesc.Font = Enum.Font.Gotham
    rDesc.TextSize = 12
    rDesc.ZIndex = 2

    if controlType == "Toggle" then
        local toggleBg = Instance.new("Frame", card)
        toggleBg.Size = UDim2.new(0, 36, 0, 20)
        toggleBg.Position = UDim2.new(1, -50, 0.5, -10)
        toggleBg.BackgroundColor3 = defaultValue and accentColor or Color3.fromHex("#2A1218")
        toggleBg.ZIndex = 2
        local tc = Instance.new("UICorner", toggleBg)
        tc.CornerRadius = UDim.new(1, 0)
        
        local knob = Instance.new("Frame", toggleBg)
        knob.Size = UDim2.new(0, 16, 0, 16)
        knob.Position = defaultValue and UDim2.new(1, -18, 0.5, -8) or UDim2.new(0, 2, 0.5, -8)
        knob.BackgroundColor3 = defaultValue and Color3.fromHex("#FFFFFF") or Color3.fromHex("#888888")
        knob.ZIndex = 3
        local kc = Instance.new("UICorner", knob)
        kc.CornerRadius = UDim.new(1, 0)

        local state = defaultValue or false
        hoverBtn.MouseButton1Click:Connect(function()
            state = not state
            local targetPos = state and UDim2.new(1, -18, 0.5, -8) or UDim2.new(0, 2, 0.5, -8)
            local targetColor = state and accentColor or Color3.fromHex("#2A1218")
            local knobColor = state and Color3.fromHex("#FFFFFF") or Color3.fromHex("#888888")
            
            TweenService:Create(knob, TweenInfo.new(0.15), {Position = targetPos, BackgroundColor3 = knobColor}):Play()
            TweenService:Create(toggleBg, TweenInfo.new(0.15), {BackgroundColor3 = targetColor}):Play()
            if callback then callback(state) end
        end)
        
    elseif controlType == "Button" then
        local actionIcon = Instance.new("TextLabel", card)
        actionIcon.Size = UDim2.new(0, 30, 0, 30)
        actionIcon.Position = UDim2.new(1, -40, 0.5, -15)
        actionIcon.BackgroundTransparency = 1
        actionIcon.Text = "▶"
        actionIcon.TextColor3 = accentColor
        actionIcon.Font = Enum.Font.GothamBold
        actionIcon.TextSize = 18
        actionIcon.ZIndex = 2
        
        hoverBtn.MouseButton1Click:Connect(function()
            if callback then callback() end
        end)
    elseif controlType == "Input" then
        local inputBox = Instance.new("TextBox", card)
        inputBox.Size = UDim2.new(0, 50, 0, 24)
        inputBox.Position = UDim2.new(1, -65, 0.5, -12)
        inputBox.BackgroundColor3 = Color3.fromHex("#0A0405")
        inputBox.Text = tostring(defaultValue or "")
        inputBox.TextColor3 = accentColor
        inputBox.Font = Enum.Font.GothamBold
        inputBox.TextSize = 12
        inputBox.ZIndex = 3
        inputBox.PlaceholderText = "..."
        local ibc = Instance.new("UICorner", inputBox)
        ibc.CornerRadius = UDim.new(0, 4)
        
        inputBox.FocusLost:Connect(function()
            if callback then callback(inputBox.Text) end
        end)
    end
end

-- ==========================================
-- 5. POPULATE TABS
-- ==========================================
addHeader(mainTab, "Main Features")
createCard(mainTab, "Godmode", "Blocks all incoming damage", 2, "Toggle", function(s) godmodeEnabled = s; Config.Godmode = s end, godmodeEnabled)
createCard(mainTab, "Fly", "Enables free flight", 3, "Toggle", function(s) if s then startFly() else stopFly() end end, false)
createCard(mainTab, "WalkSpeed", "Max 30 to avoid kick.", 4, "Input", function(v) local n = tonumber(v) if n and n <= 30 then walkSpeed = n; Config.WalkSpeed = n end end, walkSpeed)
createCard(mainTab, "Role Sniper", "Auto-rejoins if not Murderer", 5, "Toggle", function(s) roleSniperEnabled = s; Config.RoleSniper = s end, roleSniperEnabled)

addHeader(combatTab, "Combat & Targeting")
createCard(combatTab, "Hitbox Expander", "Makes players easier to hit", 2, "Toggle", function(s) hitboxEnabled = s; Config.Hitbox = s end, hitboxEnabled)
createCard(combatTab, "TP to Murderer", "Teleports to the Murderer", 3, "Button", function() teleportTo("Murderer") end)
createCard(combatTab, "TP to Sheriff", "Teleports to the Sheriff", 4, "Button", function() teleportTo("Sheriff") end)
createCard(combatTab, "TP to Hero", "Teleports to the Hero", 5, "Button", function() teleportTo("Hero") end)

addHeader(visualTab, "Visuals")
createCard(visualTab, "Role ESP", "Shows names and roles", 2, "Toggle", function(s) roleEspEnabled = s; Config.RoleEsp = s end, roleEspEnabled)
createCard(visualTab, "NoClip", "Walk through walls (Safe)", 3, "Toggle", function(s) noclipEnabled = s; Config.Noclip = s end, noclipEnabled)

-- Emotes
addHeader(emotesTab, "Emotes")
local function playAnim(id)
    local char = player.Character
    if char and char:FindFirstChildOfClass("Humanoid") then
        local hum = char:FindFirstChildOfClass("Humanoid")
        local animator = hum:FindFirstChildOfClass("Animator")
        if animator then
            local anim = Instance.new("Animation")
            anim.AnimationId = "rbxassetid://" .. id
            local track = animator:LoadAnimation(anim)
            track:Play()
        end
    end
end

local function stopAnims()
    local char = player.Character
    if char and char:FindFirstChildOfClass("Humanoid") then
        for _, track in ipairs(char.Humanoid:GetPlayingAnimationTracks()) do
            track:Stop()
        end
    end
end

createCard(emotesTab, "Take the L", "Plays the emote", 2, "Button", function() playAnim("3369252303") end)
createCard(emotesTab, "Floss", "Plays the emote", 3, "Button", function() playAnim("3493889097") end)
createCard(emotesTab, "Dab", "Plays the emote", 4, "Button", function() playAnim("3489173414") end)
createCard(emotesTab, "Stop All Emotes", "Cancels current animation", 5, "Button", function() stopAnims() end)

-- Settings
addHeader(settingsTab, "Config & Auto Load")
createCard(settingsTab, "Save Config", "Saves your current settings", 2, "Button", function()
    if writefile then
        writefile("MeteorMM2_Config.json", game:GetService("HttpService"):JSONEncode(Config))
        showNotification("Config Saved!")
    else
        showNotification("Executor does not support saving.")
    end
end)
createCard(settingsTab, "Load Config", "Loads your saved settings", 3, "Button", function()
    if isfile and isfile("MeteorMM2_Config.json") then
        local data = readfile("MeteorMM2_Config.json")
        local success, loadedConfig = pcall(function() return game:GetService("HttpService"):JSONDecode(data) end)
        if success then
            godmodeEnabled = loadedConfig.Godmode
            walkSpeed = loadedConfig.WalkSpeed
            hitboxEnabled = loadedConfig.Hitbox
            roleSniperEnabled = loadedConfig.RoleSniper
            roleEspEnabled = loadedConfig.RoleEsp
            noclipEnabled = loadedConfig.Noclip
            showNotification("Config Loaded! Rejoin for full effect.")
        end
    else
        showNotification("No saved config found.")
    end
end)
createCard(settingsTab, "UI Background Hex", "Type hex (e.g. #000000)", 4, "Input", function(val)
    local success, newColor = pcall(Color3.fromHex, val)
    if success then
        local darkColor = newColor:Lerp(Color3.new(0,0,0), 0.8)
        bgGradient.Color = ColorSequence.new{ColorSequenceKeypoint.new(0, darkColor), ColorSequenceKeypoint.new(1, newColor)}
    end
end)
createCard(settingsTab, "Copy Discord Link", "Copies invite to clipboard", 5, "Button", function()
    setclipboard("https://discord.gg/QwHWKVtcM")
    showNotification("Discord link copied! Thanks for joining.")
end)

switchTab(mainTab, mainBtn)

-- ==========================================
-- 6. EXPLOIT LOGIC & VISUALS
-- ==========================================
function getRole(p)
    local char = p.Character
    local backpack = p:FindFirstChild("Backpack")
    if not char then return "Innocent" end
    local function check(c)
        if not c then return nil end
        for _, v in ipairs(c:GetChildren()) do
            if v:IsA("Tool") then
                if v.Name:lower():find("knife") then return "Murderer" end
                if v.Name:lower():find("gun") then return "Sheriff" end
                if v.Name:lower():find("hero") then return "Hero" end
            end
        end
    end
    return check(char) or check(backpack) or "Innocent"
end

function teleportTo(targetRole)
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= player and getRole(p) == targetRole then
            local char = player.Character
            local targetChar = p.Character
            if char and targetChar and char:FindFirstChild("HumanoidRootPart") and targetChar:FindFirstChild("HumanoidRootPart") then
                char.HumanoidRootPart.CFrame = targetChar.HumanoidRootPart.CFrame * CFrame.new(0, 3, 0)
                break
            end
        end
    end
end

RunService.Stepped:Connect(function()
    if player.Character and player.Character:FindFirstChildOfClass("Humanoid") then
        player.Character.Humanoid.WalkSpeed = walkSpeed
    end
    
    -- Noclip Logic
    if noclipEnabled then
        local char = player.Character
        if char and char:FindFirstChild("HumanoidRootPart") then
            for _, v in ipairs(char:GetDescendants()) do
                if v:IsA("BasePart") and v.CanCollide then
                    v.CanCollide = false
                end
            end
            -- Void Saver
            if char.HumanoidRootPart.Position.Y < -50 then
                char.HumanoidRootPart.CFrame = CFrame.new(0, 50, 0)
            end
        end
    end
    
    -- Hitbox Logic
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= player and p.Character then
            local hrp = p.Character:FindFirstChild("HumanoidRootPart")
            if hrp then
                if hitboxEnabled then
                    hrp.Size = Vector3.new(6, 6, 6)
                    hrp.Transparency = 0.5
                else
                    hrp.Size = Vector3.new(2, 2, 1)
                    hrp.Transparency = 1
                end
            end
        end
    end
end)

RunService.RenderStepped:Connect(function()
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= player and p.Character and p.Character:FindFirstChild("Head") then
            local head = p.Character.Head
            if roleEspEnabled then
                if not head:FindFirstChild("RoleESP") then
                    local bb = Instance.new("BillboardGui", head)
                    bb.Name = "RoleESP"
                    bb.Size = UDim2.new(0, 100, 0, 50)
                    bb.StudsOffset = Vector3.new(0, 2.5, 0)
                    bb.AlwaysOnTop = true
                    local text = Instance.new("TextLabel", bb)
                    text.Size = UDim2.new(1, 0, 1, 0)
                    text.BackgroundTransparency = 1
                    text.Font = Enum.Font.GothamBold
                    text.TextSize = 14
                    text.TextStrokeTransparency = 0
                    text.Name = "Text"
                end
                local role = getRole(p)
                local text = head.RoleESP.Text
                text.Text = role
                if role == "Murderer" then text.TextColor3 = Color3.fromRGB(255, 50, 50)
                elseif role == "Sheriff" then text.TextColor3 = Color3.fromRGB(50, 150, 255)
                elseif role == "Hero" then text.TextColor3 = Color3.fromRGB(255, 215, 0)
                else text.TextColor3 = Color3.fromRGB(255, 255, 255) end
            else
                local esp = head:FindFirstChild("RoleESP")
                if esp then esp:Destroy() end
            end
        end
    end
end)

task.spawn(function()
    while task.wait(2) do
        if roleSniperEnabled then
            local char = player.Character
            if char then
                local hasKnife = false
                for _, v in ipairs(char:GetChildren()) do
                    if v:IsA("Tool") and v.Name:lower():find("knife") then hasKnife = true end
                end
                local backpack = player:FindFirstChild("Backpack")
                if backpack then
                    for _, v in ipairs(backpack:GetChildren()) do
                        if v:IsA("Tool") and v.Name:lower():find("knife") then hasKnife = true end
                    end
                end
                if not hasKnife then TeleportService:Teleport(game.PlaceId, player) end
            end
        end
    end
end)

pcall(function()
    local oldNamecall
    oldNamecall = hookmetamethod(game, "__namecall", function(self, ...)
        local method = getnamecallmethod()
        if godmodeEnabled then
            if method == "TakeDamage" and (self.Parent == player.Character or self == player.Character) then return end
        end
        return oldNamecall(self, ...)
    end)
end)

task.spawn(function()
    while task.wait(0.1) do
        if godmodeEnabled then
            local char = player.Character
            if char then
                local hum = char:FindFirstChildOfClass("Humanoid")
                if hum and hum.Health < hum.MaxHealth then hum.Health = hum.MaxHealth end
            end
        end
    end
end)

-- Persistence: Re-apply features on respawn
player.CharacterAdded:Connect(function(char)
    task.wait(1)
    if hitboxEnabled then
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= player and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
                p.Character.HumanoidRootPart.Size = Vector3.new(6, 6, 6)
            end
        end
    end
    if roleEspEnabled then
        -- ESP will naturally re-attach via the RenderStepped loop
    end
    if godmodeEnabled then
        -- Godmode naturally applies via the hook and health loop
    end
end)

function startFly()
    local char = player.Character
    if not char then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hrp or not hum then return end

    flying = true
    hum.PlatformStand = true
    bv = Instance.new("BodyVelocity", hrp)
    bv.MaxForce = Vector3.new(1e5, 1e5, 1e5)
    bg = Instance.new("BodyGyro", hrp)
    bg.MaxTorque = Vector3.new(1e5, 1e5, 1e5)
    bg.P = 10000
    bg.D = 500

    flyConn = RunService.RenderStepped:Connect(function()
        if not flying or not bv or not bg then return end
        local dir = Vector3.zero
        if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir += camera.CFrame.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir -= camera.CFrame.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then dir -= camera.CFrame.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then dir += camera.CFrame.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then dir += Vector3.yAxis end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then dir -= Vector3.yAxis end
        bv.Velocity = dir.Magnitude > 0 and dir.Unit * speed or Vector3.zero
        bg.CFrame = camera.CFrame
    end)
end

function stopFly()
    flying = false
    if fly-- language: Lua, file: MM2_Meteor_V14.lua
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local TeleportService = game:GetService("TeleportService")

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera
local playerGui = player:WaitForChild("PlayerGui")

-- ==========================================
-- 1. VARIABLES & CONFIG
-- ==========================================
local Config = {
    Godmode = true,
    Flying = false,
    Speed = 50,
    WalkSpeed = 16,
    Hitbox = false,
    RoleSniper = false,
    RoleEsp = false,
    Noclip = false
}

local flying = false
local speed = Config.Speed
local walkSpeed = Config.WalkSpeed
local hitboxEnabled = Config.Hitbox
local roleSniperEnabled = Config.RoleSniper
local roleEspEnabled = Config.RoleEsp
local noclipEnabled = Config.Noclip
local godmodeEnabled = Config.Godmode
local isMinimized = false
local bv, bg, flyConn
local accentColor = Color3.fromHex("#FF2A55")

-- ==========================================
-- 2. PREMIUM UI CREATION
-- ==========================================
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "MeteorElite"
screenGui.ResetOnSpawn = false
screenGui.Parent = playerGui

local mainFrame = Instance.new("Frame", screenGui)
mainFrame.Size = UDim2.new(0, 600, 0, 420)
mainFrame.Position = UDim2.new(0.5, -300, 0.5, -210)
mainFrame.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
mainFrame.BackgroundTransparency = 0.15
mainFrame.BorderSizePixel = 0
mainFrame.Active = true
mainFrame.Draggable = true
mainFrame.ClipsDescendants = true

local bgGradient = Instance.new("UIGradient", mainFrame)
bgGradient.Color = ColorSequence.new{
    ColorSequenceKeypoint.new(0, Color3.fromHex("#0A0405")), 
    ColorSequenceKeypoint.new(0.5, Color3.fromHex("#2C0711")), 
    ColorSequenceKeypoint.new(1, Color3.fromHex("#5A0E21")) 
}
bgGradient.Rotation = 45

local uiCorner = Instance.new("UICorner", mainFrame)
uiCorner.CornerRadius = UDim.new(0, 12)

local uiStroke = Instance.new("UIStroke", mainFrame)
uiStroke.Color = Color3.fromHex("#FF2A55")
uiStroke.Thickness = 1.5
uiStroke.Transparency = 0.3

-- Top Bar
local topBar = Instance.new("Frame", mainFrame)
topBar.Size = UDim2.new(1, 0, 0, 45)
topBar.BackgroundColor3 = Color3.fromHex("#0A0405")
topBar.BackgroundTransparency = 0.4
topBar.BorderSizePixel = 0
local topCorner = Instance.new("UICorner", topBar)
topCorner.CornerRadius = UDim.new(0, 12)

local title = Instance.new("TextLabel", topBar)
title.Size = UDim2.new(0, 200, 1, 0)
title.Position = UDim2.new(0, 15, 0, 0)
title.BackgroundTransparency = 1
title.Text = "METEOR MM2"
title.TextColor3 = Color3.fromHex("#FFFFFF")
title.TextXAlignment = Enum.TextXAlignment.Left
title.Font = Enum.Font.GothamBlack
title.TextSize = 15

local minBtn = Instance.new("TextButton", topBar)
minBtn.Size = UDim2.new(0, 30, 0, 30)
minBtn.Position = UDim2.new(1, -35, 0.5, -15)
minBtn.BackgroundTransparency = 1
minBtn.Text = "—"
minBtn.TextColor3 = Color3.fromHex("#FF5555")
minBtn.Font = Enum.Font.GothamBold
minBtn.TextSize = 18

minBtn.MouseButton1Click:Connect(function()
    isMinimized = not isMinimized
    if isMinimized then
        minBtn.Text = "+"
        TweenService:Create(mainFrame, TweenInfo.new(0.3, Enum.EasingStyle.Quart), {Size = UDim2.new(0, 300, 0, 45)}):Play()
        sidebar.Visible = false
        contentArea.Visible = false
    else
        minBtn.Text = "—"
        TweenService:Create(mainFrame, TweenInfo.new(0.3, Enum.EasingStyle.Quart), {Size = UDim2.new(0, 600, 0, 420)}):Play()
        sidebar.Visible = true
        contentArea.Visible = true
    end
end)

-- Notification
local function showNotification(text)
    local notif = Instance.new("Frame", mainFrame)
    notif.Size = UDim2.new(1, -30, 0, 40)
    notif.Position = UDim2.new(0, 15, 1, 10)
    notif.BackgroundColor3 = Color3.fromHex("#0A0405")
    notif.ZIndex = 50
    local nCorner = Instance.new("UICorner", notif)
    nCorner.CornerRadius = UDim.new(0, 8)
    local nStroke = Instance.new("UIStroke", notif)
    nStroke.Color = accentColor
    
    local nText = Instance.new("TextLabel", notif)
    nText.Size = UDim2.new(1, -20, 1, 0)
    nText.Position = UDim2.new(0, 10, 0, 0)
    nText.BackgroundTransparency = 1
    nText.Text = text
    nText.TextColor3 = Color3.fromHex("#FFFFFF")
    nText.Font = Enum.Font.GothamBold
    nText.TextSize = 12
    nText.TextXAlignment = Enum.TextXAlignment.Left
    nText.ZIndex = 51

    TweenService:Create(notif, TweenInfo.new(0.3, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {Position = UDim2.new(0, 15, 1, -50)}):Play()
    task.delay(3, function()
        TweenService:Create(notif, TweenInfo.new(0.3, Enum.EasingStyle.Quart, Enum.EasingDirection.In), {Position = UDim2.new(0, 15, 1, 10)}):Play()
        task.wait(0.4)
        notif:Destroy()
    end)
end

-- ==========================================
-- 3. SIDEBAR & TABS
-- ==========================================
local sidebar = Instance.new("Frame", mainFrame)
sidebar.Size = UDim2.new(0, 150, 1, -45)
sidebar.Position = UDim2.new(0, 0, 0, 45)
sidebar.BackgroundColor3 = Color3.fromHex("#050203")
sidebar.BackgroundTransparency = 0.5
sidebar.BorderSizePixel = 0

local sidebarLayout = Instance.new("UIListLayout", sidebar)
sidebarLayout.SortOrder = Enum.SortOrder.LayoutOrder
sidebarLayout.Padding = UDim.new(0, 2)

local contentArea = Instance.new("Frame", mainFrame)
contentArea.Size = UDim2.new(1, -150, 1, -45)
contentArea.Position = UDim2.new(0, 150, 0, 45)
contentArea.BackgroundTransparency = 1

local function createTab(name)
    local scroll = Instance.new("ScrollingFrame", contentArea)
    scroll.Name = name .. "Tab"
    scroll.Size = UDim2.new(1, 0, 1, 0)
    scroll.BackgroundTransparency = 1
    scroll.BorderSizePixel = 0
    scroll.ScrollBarThickness = 3
    scroll.ScrollBarImageColor3 = accentColor
    scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
    scroll.Visible = false
    
    local layout = Instance.new("UIListLayout", scroll)
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Padding = UDim.new(0, 8)
    layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
    
    layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        scroll.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y + 20)
    end)
    return scroll
end

local mainTab = createTab("Main")
local combatTab = createTab("Combat")
local visualTab = createTab("Visuals")
local emotesTab = createTab("Emotes")
local settingsTab = createTab("Settings")

local activeBtn = nil
local function switchTab(tab, btn)
    for _, child in ipairs(contentArea:GetChildren()) do
        if child:IsA("ScrollingFrame") then child.Visible = false end
    end
    tab.Visible = true
    
    if activeBtn then 
        activeBtn.TextColor3 = Color3.fromHex("#A3A3A3")
        activeBtn.BackgroundTransparency = 1
    end
    btn.TextColor3 = accentColor
    btn.BackgroundTransparency = 0.8
    btn.BackgroundColor3 = accentColor
    activeBtn = btn
end

local function createSidebarBtn(text, icon, order, tab)
    local btn = Instance.new("TextButton", sidebar)
    btn.Size = UDim2.new(1, 0, 0, 40)
    btn.BackgroundColor3 = accentColor
    btn.BackgroundTransparency = 1
    btn.Text = "  " .. icon .. "  " .. text
    btn.TextColor3 = Color3.fromHex("#A3A3A3")
    btn.TextXAlignment = Enum.TextXAlignment.Left
    btn.Font = Enum.Font.GothamMedium
    btn.TextSize = 13
    btn.LayoutOrder = order
    
    local corner = Instance.new("UICorner", btn)
    corner.CornerRadius = UDim.new(0, 6)
    
    btn.MouseButton1Click:Connect(function() switchTab(tab, btn) end)
    return btn
end

local mainBtn = createSidebarBtn("Main", "🏠", 1, mainTab)
createSidebarBtn("Combat", "⚔️", 2, combatTab)
createSidebarBtn("Visuals", "👁️", 3, visualTab)
createSidebarBtn("Emotes", "😀", 4, emotesTab)
createSidebarBtn("Settings", "⚙️", 5, settingsTab)

-- ==========================================
-- 4. COMPONENT BUILDERS
-- ==========================================
local function addHeader(tab, text)
    local header = Instance.new("TextLabel", tab)
    header.Size = UDim2.new(1, -20, 0, 35)
    header.BackgroundTransparency = 1
    header.Text = text
    header.TextColor3 = Color3.fromHex("#FFFFFF")
    header.TextXAlignment = Enum.TextXAlignment.Left
    header.Font = Enum.Font.GothamBlack
    header.TextSize = 16
    header.LayoutOrder = 1
end

local function createCard(tab, title, desc, order, controlType, callback, defaultValue)
    local card = Instance.new("Frame", tab)
    card.Size = UDim2.new(1, -30, 0, 55)
    card.BackgroundColor3 = Color3.fromHex("#110A0C")
    card.BackgroundTransparency = 0.3
    card.BorderSizePixel = 0
    card.LayoutOrder = order
    
    local cardCorner = Instance.new("UICorner", card)
    cardCorner.CornerRadius = UDim.new(0, 8)
    local stroke = Instance.new("UIStroke", card)
    stroke.Color = Color3.fromHex("#2A1218")
    stroke.Thickness = 1

    local hoverBtn = Instance.new("TextButton", card)
    hoverBtn.Size = UDim2.new(1, 0, 1, 0)
    hoverBtn.BackgroundTransparency = 1
    hoverBtn.Text = ""
    
    hoverBtn.MouseEnter:Connect(function()
        TweenService:Create(card, TweenInfo.new(0.2), {BackgroundTransparency = 0.1}):Play()
        TweenService:Create(stroke, TweenInfo.new(0.2), {Color = accentColor}):Play()
    end)
    hoverBtn.MouseLeave:Connect(function()
        TweenService:Create(card, TweenInfo.new(0.2), {BackgroundTransparency = 0.3}):Play()
        TweenService:Create(stroke, TweenInfo.new(0.2), {Color = Color3.fromHex("#2A1218")}):Play()
    end)

    local rTitle = Instance.new("TextLabel", card)
    rTitle.Size = UDim2.new(1, -80, 0, 20)
    rTitle.Position = UDim2.new(0, 15, 0, 10)
    rTitle.BackgroundTransparency = 1
    rTitle.Text = title
    rTitle.TextColor3 = Color3.fromHex("#FFFFFF")
    rTitle.TextXAlignment = Enum.TextXAlignment.Left
    rTitle.Font = Enum.Font.GothamBold
    rTitle.TextSize = 14
    rTitle.ZIndex = 2

    local rDesc = Instance.new("TextLabel", card)
    rDesc.Size = UDim2.new(1, -80, 0, 15)
    rDesc.Position = UDim2.new(0, 15, 0, 30)
    rDesc.BackgroundTransparency = 1
    rDesc.Text = desc
    rDesc.TextColor3 = Color3.fromHex("#888888")
    rDesc.TextXAlignment = Enum.TextXAlignment.Left
    rDesc.Font = Enum.Font.Gotham
    rDesc.TextSize = 12
    rDesc.ZIndex = 2

    if controlType == "Toggle" then
        local toggleBg = Instance.new("Frame", card)
        toggleBg.Size = UDim2.new(0, 36, 0, 20)
        toggleBg.Position = UDim2.new(1, -50, 0.5, -10)
        toggleBg.BackgroundColor3 = defaultValue and accentColor or Color3.fromHex("#2A1218")
        toggleBg.ZIndex = 2
        local tc = Instance.new("UICorner", toggleBg)
        tc.CornerRadius = UDim.new(1, 0)
        
        local knob = Instance.new("Frame", toggleBg)
        knob.Size = UDim2.new(0, 16, 0, 16)
        knob.Position = defaultValue and UDim2.new(1, -18, 0.5, -8) or UDim2.new(0, 2, 0.5, -8)
        knob.BackgroundColor3 = defaultValue and Color3.fromHex("#FFFFFF") or Color3.fromHex("#888888")
        knob.ZIndex = 3
        local kc = Instance.new("UICorner", knob)
        kc.CornerRadius = UDim.new(1, 0)

        local state = defaultValue or false
        hoverBtn.MouseButton1Click:Connect(function()
            state = not state
            local targetPos = state and UDim2.new(1, -18, 0.5, -8) or UDim2.new(0, 2, 0.5, -8)
            local targetColor = state and accentColor or Color3.fromHex("#2A1218")
            local knobColor = state and Color3.fromHex("#FFFFFF") or Color3.fromHex("#888888")
            
            TweenService:Create(knob, TweenInfo.new(0.15), {Position = targetPos, BackgroundColor3 = knobColor}):Play()
            TweenService:Create(toggleBg, TweenInfo.new(0.15), {BackgroundColor3 = targetColor}):Play()
            if callback then callback(state) end
        end)
        
    elseif controlType == "Button" then
        local actionIcon = Instance.new("TextLabel", card)
        actionIcon.Size = UDim2.new(0, 30, 0, 30)
        actionIcon.Position = UDim2.new(1, -40, 0.5, -15)
        actionIcon.BackgroundTransparency = 1
        actionIcon.Text = "▶"
        actionIcon.TextColor3 = accentColor
        actionIcon.Font = Enum.Font.GothamBold
        actionIcon.TextSize = 18
        actionIcon.ZIndex = 2
        
        hoverBtn.MouseButton1Click:Connect(function()
            if callback then callback() end
        end)
    elseif controlType == "Input" then
        local inputBox = Instance.new("TextBox", card)
        inputBox.Size = UDim2.new(0, 50, 0, 24)
        inputBox.Position = UDim2.new(1, -65, 0.5, -12)
        inputBox.BackgroundColor3 = Color3.fromHex("#0A0405")
        inputBox.Text = tostring(defaultValue or "")
        inputBox.TextColor3 = accentColor
        inputBox.Font = Enum.Font.GothamBold
        inputBox.TextSize = 12
        inputBox.ZIndex = 3
        inputBox.PlaceholderText = "..."
        local ibc = Instance.new("UICorner", inputBox)
        ibc.CornerRadius = UDim.new(0, 4)
        
        inputBox.FocusLost:Connect(function()
            if callback then callback(inputBox.Text) end
        end)
    end
end

-- ==========================================
-- 5. POPULATE TABS
-- ==========================================
addHeader(mainTab, "Main Features")
createCard(mainTab, "Godmode", "Blocks all incoming damage", 2, "Toggle", function(s) godmodeEnabled = s; Config.Godmode = s end, godmodeEnabled)
createCard(mainTab, "Fly", "Enables free flight", 3, "Toggle", function(s) if s then startFly() else stopFly() end end, false)
createCard(mainTab, "WalkSpeed", "Max 30 to avoid kick.", 4, "Input", function(v) local n = tonumber(v) if n and n <= 30 then walkSpeed = n; Config.WalkSpeed = n end end, walkSpeed)
createCard(mainTab, "Role Sniper", "Auto-rejoins if not Murderer", 5, "Toggle", function(s) roleSniperEnabled = s; Config.RoleSniper = s end, roleSniperEnabled)

addHeader(combatTab, "Combat & Targeting")
createCard(combatTab, "Hitbox Expander", "Makes players easier to hit", 2, "Toggle", function(s) hitboxEnabled = s; Config.Hitbox = s end, hitboxEnabled)
createCard(combatTab, "TP to Murderer", "Teleports to the Murderer", 3, "Button", function() teleportTo("Murderer") end)
createCard(combatTab, "TP to Sheriff", "Teleports to the Sheriff", 4, "Button", function() teleportTo("Sheriff") end)
createCard(combatTab, "TP to Hero", "Teleports to the Hero", 5, "Button", function() teleportTo("Hero") end)

addHeader(visualTab, "Visuals")
createCard(visualTab, "Role ESP", "Shows names and roles", 2, "Toggle", function(s) roleEspEnabled = s; Config.RoleEsp = s end, roleEspEnabled)
createCard(visualTab, "NoClip", "Walk through walls (Safe)", 3, "Toggle", function(s) noclipEnabled = s; Config.Noclip = s end, noclipEnabled)

-- Emotes
addHeader(emotesTab, "Emotes")
local function playAnim(id)
    local char = player.Character
    if char and char:FindFirstChildOfClass("Humanoid") then
        local hum = char:FindFirstChildOfClass("Humanoid")
        local animator = hum:FindFirstChildOfClass("Animator")
        if animator then
            local anim = Instance.new("Animation")
            anim.AnimationId = "rbxassetid://" .. id
            local track = animator:LoadAnimation(anim)
            track:Play()
        end
    end
end

local function stopAnims()
    local char = player.Character
    if char and char:FindFirstChildOfClass("Humanoid") then
        for _, track in ipairs(char.Humanoid:GetPlayingAnimationTracks()) do
            track:Stop()
        end
    end
end

createCard(emotesTab, "Take the L", "Plays the emote", 2, "Button", function() playAnim("3369252303") end)
createCard(emotesTab, "Floss", "Plays the emote", 3, "Button", function() playAnim("3493889097") end)
createCard(emotesTab, "Dab", "Plays the emote", 4, "Button", function() playAnim("3489173414") end)
createCard(emotesTab, "Stop All Emotes", "Cancels current animation", 5, "Button", function() stopAnims() end)

-- Settings
addHeader(settingsTab, "Config & Auto Load")
createCard(settingsTab, "Save Config", "Saves your current settings", 2, "Button", function()
    if writefile then
        writefile("MeteorMM2_Config.json", game:GetService("HttpService"):JSONEncode(Config))
        showNotification("Config Saved!")
    else
        showNotification("Executor does not support saving.")
    end
end)
createCard(settingsTab, "Load Config", "Loads your saved settings", 3, "Button", function()
    if isfile and isfile("MeteorMM2_Config.json") then
        local data = readfile("MeteorMM2_Config.json")
        local success, loadedConfig = pcall(function() return game:GetService("HttpService"):JSONDecode(data) end)
        if success then
            godmodeEnabled = loadedConfig.Godmode
            walkSpeed = loadedConfig.WalkSpeed
            hitboxEnabled = loadedConfig.Hitbox
            roleSniperEnabled = loadedConfig.RoleSniper
            roleEspEnabled = loadedConfig.RoleEsp
            noclipEnabled = loadedConfig.Noclip
            showNotification("Config Loaded! Rejoin for full effect.")
        end
    else
        showNotification("No saved config found.")
    end
end)
createCard(settingsTab, "UI Background Hex", "Type hex (e.g. #000000)", 4, "Input", function(val)
    local success, newColor = pcall(Color3.fromHex, val)
    if success then
        local darkColor = newColor:Lerp(Color3.new(0,0,0), 0.8)
        bgGradient.Color = ColorSequence.new{ColorSequenceKeypoint.new(0, darkColor), ColorSequenceKeypoint.new(1, newColor)}
    end
end)
createCard(settingsTab, "Copy Discord Link", "Copies invite to clipboard", 5, "Button", function()
    setclipboard("https://discord.gg/QwHWKVtcM")
    showNotification("Discord link copied! Thanks for joining.")
end)

switchTab(mainTab, mainBtn)

-- ==========================================
-- 6. EXPLOIT LOGIC & VISUALS
-- ==========================================
function getRole(p)
    local char = p.Character
    local backpack = p:FindFirstChild("Backpack")
    if not char then return "Innocent" end
    local function check(c)
        if not c then return nil end
        for _, v in ipairs(c:GetChildren()) do
            if v:IsA("Tool") then
                if v.Name:lower():find("knife") then return "Murderer" end
                if v.Name:lower():find("gun") then return "Sheriff" end
                if v.Name:lower():find("hero") then return "Hero" end
            end
        end
    end
    return check(char) or check(backpack) or "Innocent"
end

function teleportTo(targetRole)
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= player and getRole(p) == targetRole then
            local char = player.Character
            local targetChar = p.Character
            if char and targetChar and char:FindFirstChild("HumanoidRootPart") and targetChar:FindFirstChild("HumanoidRootPart") then
                char.HumanoidRootPart.CFrame = targetChar.HumanoidRootPart.CFrame * CFrame.new(0, 3, 0)
                break
            end
        end
    end
end

RunService.Stepped:Connect(function()
    if player.Character and player.Character:FindFirstChildOfClass("Humanoid") then
        player.Character.Humanoid.WalkSpeed = walkSpeed
    end
    
    -- Noclip Logic
    if noclipEnabled then
        local char = player.Character
        if char and char:FindFirstChild("HumanoidRootPart") then
            for _, v in ipairs(char:GetDescendants()) do
                if v:IsA("BasePart") and v.CanCollide then
                    v.CanCollide = false
                end
            end
            -- Void Saver
            if char.HumanoidRootPart.Position.Y < -50 then
                char.HumanoidRootPart.CFrame = CFrame.new(0, 50, 0)
            end
        end
    end
    
    -- Hitbox Logic
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= player and p.Character then
            local hrp = p.Character:FindFirstChild("HumanoidRootPart")
            if hrp then
                if hitboxEnabled then
                    hrp.Size = Vector3.new(6, 6, 6)
                    hrp.Transparency = 0.5
                else
                    hrp.Size = Vector3.new(2, 2, 1)
                    hrp.Transparency = 1
                end
            end
        end
    end
end)

RunService.RenderStepped:Connect(function()
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= player and p.Character and p.Character:FindFirstChild("Head") then
            local head = p.Character.Head
            if roleEspEnabled then
                if not head:FindFirstChild("RoleESP") then
                    local bb = Instance.new("BillboardGui", head)
                    bb.Name = "RoleESP"
                    bb.Size = UDim2.new(0, 100, 0, 50)
                    bb.StudsOffset = Vector3.new(0, 2.5, 0)
                    bb.AlwaysOnTop = true
                    local text = Instance.new("TextLabel", bb)
                    text.Size = UDim2.new(1, 0, 1, 0)
                    text.BackgroundTransparency = 1
                    text.Font = Enum.Font.GothamBold
                    text.TextSize = 14
                    text.TextStrokeTransparency = 0
                    text.Name = "Text"
                end
                local role = getRole(p)
                local text = head.RoleESP.Text
                text.Text = role
                if role == "Murderer" then text.TextColor3 = Color3.fromRGB(255, 50, 50)
                elseif role == "Sheriff" then text.TextColor3 = Color3.fromRGB(50, 150, 255)
                elseif role == "Hero" then text.TextColor3 = Color3.fromRGB(255, 215, 0)
                else text.TextColor3 = Color3.fromRGB(255, 255, 255) end
            else
                local esp = head:FindFirstChild("RoleESP")
                if esp then esp:Destroy() end
            end
        end
    end
end)

task.spawn(function()
    while task.wait(2) do
        if roleSniperEnabled then
            local char = player.Character
            if char then
                local hasKnife = false
                for _, v in ipairs(char:GetChildren()) do
                    if v:IsA("Tool") and v.Name:lower():find("knife") then hasKnife = true end
                end
                local backpack = player:FindFirstChild("Backpack")
                if backpack then
                    for _, v in ipairs(backpack:GetChildren()) do
                        if v:IsA("Tool") and v.Name:lower():find("knife") then hasKnife = true end
                    end
                end
                if not hasKnife then TeleportService:Teleport(game.PlaceId, player) end
            end
        end
    end
end)

pcall(function()
    local oldNamecall
    oldNamecall = hookmetamethod(game, "__namecall", function(self, ...)
        local method = getnamecallmethod()
        if godmodeEnabled then
            if method == "TakeDamage" and (self.Parent == player.Character or self == player.Character) then return end
        end
        return oldNamecall(self, ...)
    end)
end)

task.spawn(function()
    while task.wait(0.1) do
        if godmodeEnabled then
            local char = player.Character
            if char then
                local hum = char:FindFirstChildOfClass("Humanoid")
                if hum and hum.Health < hum.MaxHealth then hum.Health = hum.MaxHealth end
            end
        end
    end
end)

-- Persistence: Re-apply features on respawn
player.CharacterAdded:Connect(function(char)
    task.wait(1)
    if hitboxEnabled then
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= player and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
                p.Character.HumanoidRootPart.Size = Vector3.new(6, 6, 6)
            end
        end
    end
    if roleEspEnabled then
        -- ESP will naturally re-attach via the RenderStepped loop
    end
    if godmodeEnabled then
        -- Godmode naturally applies via the hook and health loop
    end
end)

function startFly()
    local char = player.Character
    if not char then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hrp or not hum then return end

    flying = true
    hum.PlatformStand = true
    bv = Instance.new("BodyVelocity", hrp)
    bv.MaxForce = Vector3.new(1e5, 1e5, 1e5)
    bg = Instance.new("BodyGyro", hrp)
    bg.MaxTorque = Vector3.new(1e5, 1e5, 1e5)
    bg.P = 10000
    bg.D = 500

    flyConn = RunService.RenderStepped:Connect(function()
        if not flying or not bv or not bg then return end
        local dir = Vector3.zero
        if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir += camera.CFrame.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir -= camera.CFrame.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then dir -= camera.CFrame.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then dir += camera.CFrame.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then dir += Vector3.yAxis end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then dir -= Vector3.yAxis end
        bv.Velocity = dir.Magnitude > 0 and dir.Unit * speed or Vector3.zero
        bg.CFrame = camera.CFrame
    end)
end

function stopFly()
    flying = false
    if flyConn then flyConn:Disconnect() flyConn = nil end
    if bv then bv:Destroy() bv = nil end
    if bg then bg:Destroy() bg = nil end
    local char = player.Character
    if char then
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then hum.PlatformStand = false end
    end
endConn then flyConn:Disconnect() flyConn = nil end
    if bv then bv:Destroy() bv = nil end
    if bg then bg:Destroy() bg = nil end
    local char = player.Character
    if char then
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then hum.PlatformStand = false end
    end
end

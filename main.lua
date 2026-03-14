local Players          = game:GetService("Players")
local RunService       = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace        = game:GetService("Workspace")
local GuiService       = game:GetService("GuiService")
local TweenService     = game:GetService("TweenService")

local player    = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local character = player.Character or player.CharacterAdded:Wait()
local humanoid  = character:WaitForChild("Humanoid")
local hrp       = character:WaitForChild("HumanoidRootPart")
local localTracerAttachment = nil

player.CharacterAdded:Connect(function(char)
    character = char
    humanoid  = char:WaitForChild("Humanoid")
    hrp       = char:WaitForChild("HumanoidRootPart")
    if localTracerAttachment then
        pcall(function() localTracerAttachment:Destroy() end)
        localTracerAttachment = nil
    end
end)

local state = {
    running       = false,
    murdererESP   = false,
    sheriffESP    = false,
    playerESP     = false,
    tracerESP     = false,
    espMode       = "Box",
    murdererColor = Color3.fromRGB(255, 60, 60),
    sheriffColor  = Color3.fromRGB(60, 180, 255),
    innocentColor = Color3.fromRGB(100, 255, 100),
    coinESP       = false,
    autoCoins     = false,
    murdererReveal= false,
    gunGrab       = false,
    noclip        = false,
    speedHack     = false,
    infJump       = false,
    killAura      = false,
    killAuraRadius= 12,
    speedValue    = 40,
}
local accessKey = "VJKGFHJTNB"
local discordInvite = "https://discord.gg/5jAsbpEfkD"

local localization = {
    language = "en",
    bindings = {},
    tabs = {},
    toggles = {},
    sliders = {},
    dropdowns = {},
    homeNameLabel = nil,
    discordButton = nil,
}

local dictionary = {
    ru = {
        title = "NB Hub  —  Murder Mystery 2",
        tab_home = "Home",
        tab_esp = "ESP",
        tab_main = "Main",
        tab_move = "Move",
        tab_kill = "Kill",
        tab_teleport = "Teleport",
        home_player_prefix = "Игрок",
        home_desc = "Скрипт сделан командой NB Hub приятного пользование",
        home_discord_button = "Discord",
        lang_label = "Язык",
        lang_ru = "Русский",
        lang_en = "English",
        divider_player_esp = "— Player ESP —",
        toggle_murderer_esp = "Murderer ESP",
        toggle_sheriff_esp = "Sheriff ESP",
        toggle_all_players_esp = "All Players ESP",
        toggle_tracer = "Tracer",
        esp_mode = "ESP Mode",
        mode_box = "Бокс",
        mode_skeleton = "Скелет",
        murderer_color = "Murderer Color",
        sheriff_color = "Sheriff Color",
        innocent_color = "Innocent Color",
        divider_object_esp = "— Object ESP —",
        toggle_coin_esp = "Coin ESP",
        divider_helpers = "— Game Helpers —",
        toggle_murderer_reveal = "Murderer Reveal",
        toggle_gun_grab = "Sheriff Gun Grab",
        divider_movement = "— Movement —",
        toggle_noclip = "Noclip",
        toggle_speed_hack = "Speed Hack",
        slider_speed = "Speed",
        toggle_inf_jump = "Inf Jump",
        divider_combat = "— Combat (Murderer Only) —",
        toggle_kill_aura = "Kill Aura",
        slider_kill_aura_radius = "Kill Aura Radius",
        status_default = "NB Hub загружен  •  RightAlt = показать GUI",
        status_active = "Активно",
    },
    en = {
        title = "NB Hub  —  Murder Mystery 2",
        tab_home = "Home",
        tab_esp = "ESP",
        tab_main = "Main",
        tab_move = "Move",
        tab_kill = "Kill",
        tab_teleport = "Teleport",
        home_player_prefix = "Player",
        home_desc = "Script made by NB Hub team, enjoy using it",
        home_discord_button = "Discord",
        lang_label = "Language",
        lang_ru = "Русский",
        lang_en = "English",
        divider_player_esp = "— Player ESP —",
        toggle_murderer_esp = "Murderer ESP",
        toggle_sheriff_esp = "Sheriff ESP",
        toggle_all_players_esp = "All Players ESP",
        toggle_tracer = "Tracer",
        esp_mode = "ESP Mode",
        mode_box = "Box",
        mode_skeleton = "Skeleton",
        murderer_color = "Murderer Color",
        sheriff_color = "Sheriff Color",
        innocent_color = "Innocent Color",
        divider_object_esp = "— Object ESP —",
        toggle_coin_esp = "Coin ESP",
        divider_helpers = "— Game Helpers —",
        toggle_murderer_reveal = "Murderer Reveal",
        toggle_gun_grab = "Sheriff Gun Grab",
        divider_movement = "— Movement —",
        toggle_noclip = "Noclip",
        toggle_speed_hack = "Speed Hack",
        slider_speed = "Speed",
        toggle_inf_jump = "Inf Jump",
        divider_combat = "— Combat (Murderer Only) —",
        toggle_kill_aura = "Kill Aura",
        slider_kill_aura_radius = "Kill Aura Radius",
        status_default = "NB Hub loaded  •  RightAlt = toggle GUI",
        status_active = "Active",
    }
}

local function tr(key)
    local lang = dictionary[localization.language] or dictionary.ru
    return lang[key] or key
end

local function switchText(on)
    if localization.language == "ru" then
        return on and "ВКЛ" or "ВЫКЛ"
    end
    return on and "ON" or "OFF"
end

local function modeText(value)
    if value == "Box" then return tr("mode_box") end
    if value == "Skeleton" then return tr("mode_skeleton") end
    return value
end

local function statusDefaultText()
    return tr("status_default")
end

local function refreshLanguage()
    for _, bind in ipairs(localization.bindings) do
        if bind.instance and bind.instance.Parent then
            bind.instance.Text = tr(bind.key)
        end
    end
    for _, tab in pairs(localization.tabs) do
        if tab.button and tab.button.Parent then
            tab.button.Text = tab.icon .. "  " .. tr(tab.key)
        end
    end
    for _, toggle in ipairs(localization.toggles) do
        if toggle.label and toggle.label.Parent then
            toggle.label.Text = tr(toggle.key)
        end
        if toggle.button and toggle.button.Parent then
            toggle.button.Text = switchText(state[toggle.stateKey])
        end
    end
    for _, slider in ipairs(localization.sliders) do
        if slider.label and slider.label.Parent then
            slider.label.Text = tr(slider.key) .. ": " .. tostring(state[slider.stateKey])
        end
    end
    for _, drop in ipairs(localization.dropdowns) do
        if drop.label and drop.label.Parent then
            drop.label.Text = tr(drop.labelKey)
        end
        if drop.button and drop.button.Parent then
            drop.button.Text = modeText(state[drop.stateKey])
        end
        for _, option in ipairs(drop.options) do
            if option.button and option.button.Parent then
                option.button.Text = tr(option.key)
            end
        end
    end
    if localization.homeNameLabel and localization.homeNameLabel.Parent then
        localization.homeNameLabel.Text = tr("home_player_prefix") .. ": " .. player.Name
    end
    if localization.discordButton and localization.discordButton.Parent then
        localization.discordButton.Text = tr("home_discord_button") .. ": " .. discordInvite
    end
end

local highlights  = {}
local connections = {}
local tracerBeams = {}
local tracerAttachments = {}
local trackedCoins = {}

local timers = {
    playerEsp = 0,
    worldScan = 0,
    reveal = 0,
    noclip = 0,
    speed = 0,
    kill = 0,
    playerList = 0,
    status = 0,
}
local intervals = {
    playerEsp = 0.2,
    worldScan = 0.2,
    reveal = 0.3,
    noclip = 0.12,
    speed = 0.12,
    kill = 0.12,
    playerList = 1,
    status = 0.2,
}

local function conn(signal, fn)
    local c = signal:Connect(fn)
    table.insert(connections, c)
    return c
end

local function tween(instance, duration, properties)
    local info = TweenInfo.new(duration, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
    local anim = TweenService:Create(instance, info, properties)
    anim:Play()
    return anim
end

local function cleanup()
    state.running = false
    for _, c in pairs(connections) do pcall(function() c:Disconnect() end) end
    for _, h in pairs(highlights) do pcall(function() h:Destroy() end) end
    for _, b in pairs(tracerBeams) do pcall(function() b:Destroy() end) end
    for _, a in pairs(tracerAttachments) do pcall(function() a:Destroy() end) end
    if localTracerAttachment then pcall(function() localTracerAttachment:Destroy() end) end
    local g = playerGui:FindFirstChild("NBHub_MM2")
    if g then g:Destroy() end
end

do
    local old = playerGui:FindFirstChild("NBHub_MM2")
    if old then old:Destroy() end
end

local gui = Instance.new("ScreenGui")
gui.Name            = "NBHub_MM2"
gui.IgnoreGuiInset  = true
gui.ResetOnSpawn    = false
gui.ZIndexBehavior  = Enum.ZIndexBehavior.Sibling
gui.Parent          = playerGui

local root = Instance.new("Frame")
root.Name                  = "Root"
root.AnchorPoint           = Vector2.new(0.5, 0.5)
root.Position              = UDim2.fromScale(0.5, 0.5)
root.Size                  = UDim2.fromOffset(620, 430)
root.BackgroundColor3      = Color3.fromRGB(14, 12, 18)
root.BackgroundTransparency= 0
root.ClipsDescendants      = true
root.Visible               = false
root.Parent                = gui

Instance.new("UICorner", root).CornerRadius = UDim.new(0, 14)
local rootShadow = Instance.new("ImageLabel")
rootShadow.Name = "Shadow"
rootShadow.Size = UDim2.new(1, 40, 1, 40)
rootShadow.Position = UDim2.new(0.5, 0, 0.5, 8)
rootShadow.AnchorPoint = Vector2.new(0.5, 0.5)
rootShadow.BackgroundTransparency = 1
rootShadow.Image = "rbxassetid://5554236805"
rootShadow.ImageColor3 = Color3.fromRGB(0, 0, 0)
rootShadow.ImageTransparency = 0.45
rootShadow.ScaleType = Enum.ScaleType.Slice
rootShadow.SliceCenter = Rect.new(23, 23, 277, 277)
rootShadow.ZIndex = 0
rootShadow.Parent = root

do
    local gate = Instance.new("Frame")
    gate.Name = "AccessGate"
    gate.AnchorPoint = Vector2.new(0.5, 0.5)
    gate.Position = UDim2.fromScale(0.5, 0.5)
    gate.Size = UDim2.fromOffset(420, 260)
    gate.BackgroundColor3 = Color3.fromRGB(16, 10, 14)
    gate.Parent = gui
    Instance.new("UICorner", gate).CornerRadius = UDim.new(0, 12)
    local gateStroke = Instance.new("UIStroke", gate)
    gateStroke.Color = Color3.fromRGB(170, 60, 70)
    gateStroke.Thickness = 1.2
    gateStroke.Transparency = 0.25

    local gateTitle = Instance.new("TextLabel")
    gateTitle.Size = UDim2.new(1, -24, 0, 34)
    gateTitle.Position = UDim2.new(0, 12, 0, 10)
    gateTitle.BackgroundTransparency = 1
    gateTitle.Text = "NB Hub Access"
    gateTitle.TextColor3 = Color3.fromRGB(255, 180, 190)
    gateTitle.Font = Enum.Font.GothamBold
    gateTitle.TextSize = 20
    gateTitle.TextXAlignment = Enum.TextXAlignment.Left
    gateTitle.Parent = gate

    local gateInfo = Instance.new("TextLabel")
    gateInfo.Size = UDim2.new(1, -24, 0, 66)
    gateInfo.Position = UDim2.new(0, 12, 0, 50)
    gateInfo.BackgroundTransparency = 1
    gateInfo.TextWrapped = true
    gateInfo.Text = "1) Join the Discord server\n2) Enter the key to unlock the script"
    gateInfo.TextColor3 = Color3.fromRGB(220, 195, 200)
    gateInfo.Font = Enum.Font.Gotham
    gateInfo.TextSize = 13
    gateInfo.TextXAlignment = Enum.TextXAlignment.Left
    gateInfo.TextYAlignment = Enum.TextYAlignment.Top
    gateInfo.Parent = gate

    local keyBox = Instance.new("TextBox")
    keyBox.Size = UDim2.new(1, -24, 0, 36)
    keyBox.Position = UDim2.new(0, 12, 0, 122)
    keyBox.BackgroundColor3 = Color3.fromRGB(30, 18, 24)
    keyBox.Text = ""
    keyBox.PlaceholderText = "Enter access key"
    keyBox.TextColor3 = Color3.fromRGB(245, 230, 230)
    keyBox.PlaceholderColor3 = Color3.fromRGB(160, 130, 140)
    keyBox.Font = Enum.Font.GothamMedium
    keyBox.TextSize = 14
    keyBox.ClearTextOnFocus = false
    keyBox.Parent = gate
    Instance.new("UICorner", keyBox).CornerRadius = UDim.new(0, 8)

    local discordBtn = Instance.new("TextButton")
    discordBtn.Size = UDim2.new(0.48, 0, 0, 34)
    discordBtn.Position = UDim2.new(0.02, 0, 1, -46)
    discordBtn.BackgroundColor3 = Color3.fromRGB(88, 56, 132)
    discordBtn.Text = "Discord"
    discordBtn.TextColor3 = Color3.fromRGB(255, 245, 255)
    discordBtn.Font = Enum.Font.GothamBold
    discordBtn.TextSize = 13
    discordBtn.Parent = gate
    Instance.new("UICorner", discordBtn).CornerRadius = UDim.new(0, 8)

    local unlockBtn = Instance.new("TextButton")
    unlockBtn.Size = UDim2.new(0.48, 0, 0, 34)
    unlockBtn.Position = UDim2.new(0.5, 0, 1, -46)
    unlockBtn.BackgroundColor3 = Color3.fromRGB(170, 60, 70)
    unlockBtn.Text = "Unlock"
    unlockBtn.TextColor3 = Color3.fromRGB(255, 245, 245)
    unlockBtn.Font = Enum.Font.GothamBold
    unlockBtn.TextSize = 13
    unlockBtn.Parent = gate
    Instance.new("UICorner", unlockBtn).CornerRadius = UDim.new(0, 8)

    local status = Instance.new("TextLabel")
    status.Size = UDim2.new(1, -24, 0, 18)
    status.Position = UDim2.new(0, 12, 0, 164)
    status.BackgroundTransparency = 1
    status.Text = ""
    status.TextColor3 = Color3.fromRGB(255, 160, 160)
    status.Font = Enum.Font.Gotham
    status.TextSize = 12
    status.TextXAlignment = Enum.TextXAlignment.Left
    status.Parent = gate

    discordBtn.MouseButton1Click:Connect(function()
        pcall(function()
            GuiService:OpenBrowserWindow(discordInvite)
        end)
        if setclipboard then
            pcall(function() setclipboard(discordInvite) end)
        elseif toclipboard then
            pcall(function() toclipboard(discordInvite) end)
        end
        status.TextColor3 = Color3.fromRGB(185, 210, 255)
        status.Text = "Link opened and copied"
    end)

    local function tryUnlock()
        if string.upper((keyBox.Text or "")):gsub("%s+", "") == accessKey then
            state.running = true
            root.Visible = true
            gate:Destroy()
        else
            status.TextColor3 = Color3.fromRGB(255, 150, 150)
            status.Text = "Invalid key"
        end
    end

    unlockBtn.MouseButton1Click:Connect(tryUnlock)
    keyBox.FocusLost:Connect(function(enterPressed)
        if enterPressed then
            tryUnlock()
        end
    end)
end

local uistroke = Instance.new("UIStroke", root)
uistroke.Color     = Color3.fromRGB(200, 80, 90)
uistroke.Thickness = 1.2

local rootGradient = Instance.new("UIGradient", root)
rootGradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(16, 14, 22)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(10, 8, 14))
})
rootGradient.Rotation = 90

local topBar = Instance.new("Frame")
topBar.Name             = "TopBar"
topBar.Size             = UDim2.new(1, 0, 0, 42)
topBar.BackgroundColor3 = Color3.fromRGB(40, 18, 24)
topBar.Parent           = root
Instance.new("UICorner", topBar).CornerRadius = UDim.new(0, 14)

local topStroke = Instance.new("UIStroke", topBar)
topStroke.Color = Color3.fromRGB(120, 50, 60)
topStroke.Thickness = 1
topStroke.Transparency = 0.4

local topGradient = Instance.new("UIGradient", topBar)
topGradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(48, 22, 30)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(30, 12, 18))
})
topGradient.Rotation = 90

local titleLabel = Instance.new("TextLabel")
titleLabel.Size                = UDim2.new(1, -56, 1, 0)
titleLabel.Position            = UDim2.new(0, 14, 0, 0)
titleLabel.BackgroundTransparency = 1
titleLabel.Text                = tr("title")
titleLabel.TextColor3          = Color3.fromRGB(255, 140, 150)
titleLabel.Font                = Enum.Font.GothamBold
titleLabel.TextSize            = 16
titleLabel.TextXAlignment      = Enum.TextXAlignment.Left
titleLabel.Parent              = topBar

local closeBtn = Instance.new("TextButton")
closeBtn.Size             = UDim2.fromOffset(28, 24)
closeBtn.Position         = UDim2.new(1, -34, 0, 9)
closeBtn.BackgroundColor3 = Color3.fromRGB(140, 35, 45)
closeBtn.Text             = "X"
closeBtn.TextColor3       = Color3.fromRGB(255, 255, 255)
closeBtn.Font             = Enum.Font.GothamBold
closeBtn.TextSize         = 14
closeBtn.TextScaled       = false
closeBtn.TextTransparency = 0.1
closeBtn.Parent           = topBar
Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 6)
local closeGradient = Instance.new("UIGradient", closeBtn)
closeGradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(182, 56, 68)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(128, 34, 44))
})
closeBtn.MouseButton1Click:Connect(cleanup)
closeBtn.MouseEnter:Connect(function()
    tween(closeBtn, 0.12, {BackgroundColor3 = Color3.fromRGB(178, 56, 68)})
end)
closeBtn.MouseLeave:Connect(function()
    tween(closeBtn, 0.12, {BackgroundColor3 = Color3.fromRGB(140, 35, 45)})
end)

local sidebar = Instance.new("Frame")
sidebar.Name             = "Sidebar"
sidebar.Position         = UDim2.new(0, 0, 0, 42)
sidebar.Size             = UDim2.new(0, 132, 1, -42)
sidebar.BackgroundColor3 = Color3.fromRGB(20, 12, 16)
sidebar.BackgroundTransparency = 0
sidebar.Parent           = root
Instance.new("UICorner", sidebar).CornerRadius = UDim.new(0, 14)
local sidebarGradient = Instance.new("UIGradient", sidebar)
sidebarGradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(30, 16, 22)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(18, 10, 14))
})
sidebarGradient.Rotation = 90

local sideStroke = Instance.new("UIStroke", sidebar)
sideStroke.Color = Color3.fromRGB(90, 40, 50)
sideStroke.Thickness = 1
sideStroke.Transparency = 0.5

local sideLayout = Instance.new("UIListLayout", sidebar)
sideLayout.Padding             = UDim.new(0, 8)
sideLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
sideLayout.SortOrder           = Enum.SortOrder.LayoutOrder
Instance.new("UIPadding", sidebar).PaddingTop = UDim.new(0, 10)

do
    local profileCard = Instance.new("Frame")
    profileCard.Size = UDim2.new(0.9, 0, 0, 56)
    profileCard.BackgroundColor3 = Color3.fromRGB(30, 18, 24)
    profileCard.ClipsDescendants = true
    profileCard.LayoutOrder = 1000
    profileCard.Parent = sidebar
    Instance.new("UICorner", profileCard).CornerRadius = UDim.new(0, 8)
    local profileStroke = Instance.new("UIStroke", profileCard)
    profileStroke.Color = Color3.fromRGB(80, 40, 50)
    profileStroke.Thickness = 1
    profileStroke.Transparency = 0.45

    local profileAvatar = Instance.new("ImageLabel")
    profileAvatar.Size = UDim2.fromOffset(34, 34)
    profileAvatar.Position = UDim2.new(0, 8, 0.5, -17)
    profileAvatar.BackgroundColor3 = Color3.fromRGB(20, 12, 16)
    profileAvatar.ScaleType = Enum.ScaleType.Crop
    profileAvatar.Parent = profileCard
    Instance.new("UICorner", profileAvatar).CornerRadius = UDim.new(1, 0)

    local okThumb, thumb = pcall(function()
        return Players:GetUserThumbnailAsync(player.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size150x150)
    end)
    if okThumb and thumb then
        profileAvatar.Image = thumb
    end

    local profileName = Instance.new("TextLabel")
    profileName.Size = UDim2.new(1, -56, 1, 0)
    profileName.Position = UDim2.new(0, 46, 0, 0)
    profileName.BackgroundTransparency = 1
    profileName.Text = player.Name
    profileName.TextColor3 = Color3.fromRGB(230, 210, 210)
    profileName.Font = Enum.Font.GothamBold
    profileName.TextSize = 12
    profileName.TextTruncate = Enum.TextTruncate.AtEnd
    profileName.TextXAlignment = Enum.TextXAlignment.Left
    profileName.Parent = profileCard
end

local content = Instance.new("Frame")
content.Name                  = "Content"
content.Position              = UDim2.new(0, 142, 0, 52)
content.Size                  = UDim2.new(1, -152, 1, -64)
content.BackgroundColor3      = Color3.fromRGB(18, 12, 18)
content.BackgroundTransparency= 0.2
content.Parent                = root
Instance.new("UICorner", content).CornerRadius = UDim.new(0, 12)
local contentStroke = Instance.new("UIStroke", content)
contentStroke.Color = Color3.fromRGB(70, 32, 40)
contentStroke.Thickness = 1
contentStroke.Transparency = 0.7
local contentGradient = Instance.new("UIGradient", content)
contentGradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(22, 14, 22)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(14, 9, 14))
})
contentGradient.Rotation = 90

local panels = {}
local tabBtns = {}

local function makeTab(name, icon, order, textKey)
    local btn = Instance.new("TextButton")
    btn.Name             = name .. "Tab"
    btn.Size             = UDim2.new(0.9, 0, 0, 38)
    btn.BackgroundColor3 = Color3.fromRGB(44, 22, 30)
    btn.Text = icon .. "  " .. tr(textKey)
    btn.TextColor3       = Color3.fromRGB(225, 205, 205)
    btn.Font             = Enum.Font.GothamMedium
    btn.TextSize         = 14
    btn.RichText         = true
    btn.LayoutOrder      = order or 0
    btn.Parent           = sidebar
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)
    local btnStroke = Instance.new("UIStroke", btn)
    btnStroke.Color = Color3.fromRGB(80, 40, 50)
    btnStroke.Thickness = 1
    btnStroke.Transparency = 0.6

    local panel = Instance.new("ScrollingFrame")
    panel.Name                = name .. "Panel"
    panel.Size                = UDim2.fromScale(1, 1)
    panel.BackgroundTransparency = 1
    panel.Visible             = false
    panel.ScrollBarThickness  = 3
    panel.CanvasSize          = UDim2.new(0, 0, 3, 0)
    panel.ScrollBarImageColor3 = Color3.fromRGB(196, 94, 108)
    panel.Parent              = content

    local layout = Instance.new("UIListLayout", panel)
    layout.Padding             = UDim.new(0, 8)
    layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
    local pad = Instance.new("UIPadding", panel)
    pad.PaddingTop = UDim.new(0, 6)

    panels[name]  = panel
    tabBtns[name] = btn
    localization.tabs[name] = {button = btn, icon = icon, key = textKey}

    btn.MouseButton1Click:Connect(function()
        for n, p in pairs(panels)  do p.Visible = (n == name) end
        for n, t in pairs(tabBtns) do
            local active = (n == name)
            tween(t, 0.18, {
                BackgroundColor3 = active and Color3.fromRGB(178, 68, 80) or Color3.fromRGB(44, 22, 30),
                TextColor3 = active and Color3.fromRGB(255, 220, 220) or Color3.fromRGB(238, 220, 220)
            })
        end
    end)
    btn.MouseEnter:Connect(function()
        if tabBtns[name] ~= btn then return end
        if panels[name].Visible then return end
        tween(btn, 0.12, {BackgroundColor3 = Color3.fromRGB(66, 36, 46)})
    end)
    btn.MouseLeave:Connect(function()
        if panels[name].Visible then return end
        tween(btn, 0.12, {BackgroundColor3 = Color3.fromRGB(44, 22, 30)})
    end)

    return panel
end

local iconFont = "rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json"
local homeIcon = "<font family=\"" .. iconFont .. "\">home</font>"
local espIcon  = "<font family=\"" .. iconFont .. "\">verified-mono</font>"
local mainIcon = "<font family=\"" .. iconFont .. "\">studio</font>"
local movIcon  = "<font family=\"" .. iconFont .. "\">backpack</font>"
local killIcon = "<font family=\"" .. iconFont .. "\">mouse-button-left</font>"
local tpIcon   = "<font family=\"" .. iconFont .. "\">map-marker</font>"
local homePanel   = makeTab("Home",    homeIcon, 10, "tab_home")
local espPanel    = makeTab("ESP",     espIcon, 20, "tab_esp")
local mainPanel   = makeTab("Main",    mainIcon, 30, "tab_main")
local movPanel    = makeTab("Move",    movIcon, 40, "tab_move")
local killPanel   = makeTab("Kill",    killIcon, 50, "tab_kill")
local tpPanel     = makeTab("Teleport", tpIcon, 60, "tab_teleport")

panels["Home"].Visible           = true
tabBtns["Home"].BackgroundColor3 = Color3.fromRGB(178, 68, 80)
tabBtns["Home"].TextColor3       = Color3.fromRGB(255, 220, 220)

do
    local card = Instance.new("Frame")
    card.Size = UDim2.new(0.97, 0, 0, 290)
    card.BackgroundColor3 = Color3.fromRGB(30, 18, 24)
    card.Parent = homePanel
    Instance.new("UICorner", card).CornerRadius = UDim.new(0, 10)
    local cardStroke = Instance.new("UIStroke", card)
    cardStroke.Color = Color3.fromRGB(70, 32, 40)
    cardStroke.Thickness = 1
    cardStroke.Transparency = 0.35
    local cardGradient = Instance.new("UIGradient", card)
    cardGradient.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(36, 20, 28)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(20, 12, 18))
    })
    cardGradient.Rotation = 90

    local avatar = Instance.new("ImageLabel")
    avatar.Size = UDim2.fromOffset(120, 120)
    avatar.Position = UDim2.new(0.5, -60, 0, 14)
    avatar.BackgroundColor3 = Color3.fromRGB(20, 12, 16)
    avatar.ScaleType = Enum.ScaleType.Crop
    avatar.Parent = card
    Instance.new("UICorner", avatar).CornerRadius = UDim.new(1, 0)
    local avatarStroke = Instance.new("UIStroke", avatar)
    avatarStroke.Color = Color3.fromRGB(110, 48, 60)
    avatarStroke.Thickness = 1.2
    avatarStroke.Transparency = 0.1

    local okThumb, thumb = pcall(function()
        return Players:GetUserThumbnailAsync(player.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size150x150)
    end)
    if okThumb and thumb then
        avatar.Image = thumb
    end

    local nameLabel = Instance.new("TextLabel")
    nameLabel.Size = UDim2.new(1, -20, 0, 26)
    nameLabel.Position = UDim2.new(0, 10, 0, 144)
    nameLabel.BackgroundTransparency = 1
    nameLabel.Text = tr("home_player_prefix") .. ": " .. player.Name
    nameLabel.TextColor3 = Color3.fromRGB(235, 215, 215)
    nameLabel.Font = Enum.Font.GothamBold
    nameLabel.TextSize = 16
    nameLabel.TextXAlignment = Enum.TextXAlignment.Center
    nameLabel.Parent = card
    localization.homeNameLabel = nameLabel

    local infoLabel = Instance.new("TextLabel")
    infoLabel.Size = UDim2.new(1, -24, 0, 52)
    infoLabel.Position = UDim2.new(0, 12, 0, 174)
    infoLabel.BackgroundTransparency = 1
    infoLabel.TextWrapped = true
    infoLabel.Text = tr("home_desc")
    infoLabel.TextColor3 = Color3.fromRGB(220, 190, 190)
    infoLabel.Font = Enum.Font.Gotham
    infoLabel.TextSize = 13
    infoLabel.TextXAlignment = Enum.TextXAlignment.Center
    infoLabel.TextYAlignment = Enum.TextYAlignment.Top
    infoLabel.Parent = card
    table.insert(localization.bindings, {instance = infoLabel, key = "home_desc"})

    local discordUrl = discordInvite
    local discordBtn = Instance.new("TextButton")
    discordBtn.Size = UDim2.new(1, -24, 0, 36)
    discordBtn.Position = UDim2.new(0, 12, 0, 236)
    discordBtn.BackgroundColor3 = Color3.fromRGB(170, 60, 70)
    discordBtn.Text = tr("home_discord_button") .. ": " .. discordUrl
    discordBtn.TextColor3 = Color3.fromRGB(255, 230, 230)
    discordBtn.Font = Enum.Font.GothamMedium
    discordBtn.TextSize = 12
    discordBtn.TextWrapped = true
    discordBtn.Parent = card
    localization.discordButton = discordBtn
    Instance.new("UICorner", discordBtn).CornerRadius = UDim.new(0, 8)
    local discordStroke = Instance.new("UIStroke", discordBtn)
    discordStroke.Color = Color3.fromRGB(80, 40, 50)
    discordStroke.Thickness = 1
    discordStroke.Transparency = 0.35

    local langFrame = Instance.new("Frame")
    langFrame.Size = UDim2.new(1, -24, 0, 34)
    langFrame.Position = UDim2.new(0, 12, 0, 200)
    langFrame.BackgroundTransparency = 1
    langFrame.Parent = card

    local langLabel = Instance.new("TextLabel")
    langLabel.Size = UDim2.new(0.38, 0, 1, 0)
    langLabel.BackgroundTransparency = 1
    langLabel.Text = tr("lang_label")
    langLabel.TextColor3 = Color3.fromRGB(220, 190, 190)
    langLabel.Font = Enum.Font.GothamMedium
    langLabel.TextSize = 12
    langLabel.TextXAlignment = Enum.TextXAlignment.Left
    langLabel.Parent = langFrame
    table.insert(localization.bindings, {instance = langLabel, key = "lang_label"})

    local ruBtn = Instance.new("TextButton")
    ruBtn.Size = UDim2.new(0.28, 0, 1, 0)
    ruBtn.Position = UDim2.new(0.42, 0, 0, 0)
    ruBtn.BackgroundColor3 = Color3.fromRGB(60, 30, 40)
    ruBtn.Text = tr("lang_ru")
    ruBtn.TextColor3 = Color3.fromRGB(240, 220, 220)
    ruBtn.Font = Enum.Font.GothamMedium
    ruBtn.TextSize = 12
    ruBtn.Parent = langFrame
    Instance.new("UICorner", ruBtn).CornerRadius = UDim.new(0, 7)
    table.insert(localization.bindings, {instance = ruBtn, key = "lang_ru"})

    local enBtn = Instance.new("TextButton")
    enBtn.Size = UDim2.new(0.28, 0, 1, 0)
    enBtn.Position = UDim2.new(0.72, 0, 0, 0)
    enBtn.BackgroundColor3 = Color3.fromRGB(60, 30, 40)
    enBtn.Text = tr("lang_en")
    enBtn.TextColor3 = Color3.fromRGB(240, 220, 220)
    enBtn.Font = Enum.Font.GothamMedium
    enBtn.TextSize = 12
    enBtn.Parent = langFrame
    Instance.new("UICorner", enBtn).CornerRadius = UDim.new(0, 7)
    table.insert(localization.bindings, {instance = enBtn, key = "lang_en"})

    local function updateLangButtons()
        ruBtn.BackgroundColor3 = (localization.language == "ru") and Color3.fromRGB(170, 60, 70) or Color3.fromRGB(60, 30, 40)
        enBtn.BackgroundColor3 = (localization.language == "en") and Color3.fromRGB(170, 60, 70) or Color3.fromRGB(60, 30, 40)
    end

    ruBtn.MouseButton1Click:Connect(function()
        localization.language = "ru"
        titleLabel.Text = tr("title")
        refreshLanguage()
        updateLangButtons()
    end)
    enBtn.MouseButton1Click:Connect(function()
        localization.language = "en"
        titleLabel.Text = tr("title")
        refreshLanguage()
        updateLangButtons()
    end)
    updateLangButtons()

    discordBtn.MouseButton1Click:Connect(function()
        tween(discordBtn, 0.08, {BackgroundColor3 = Color3.fromRGB(190, 78, 92)})
        task.delay(0.12, function()
            if discordBtn and discordBtn.Parent then
                tween(discordBtn, 0.15, {BackgroundColor3 = Color3.fromRGB(170, 60, 70)})
            end
        end)
        pcall(function()
            GuiService:OpenBrowserWindow(discordUrl)
        end)
        if setclipboard then
            pcall(function() setclipboard(discordUrl) end)
        elseif toclipboard then
            pcall(function() toclipboard(discordUrl) end)
        end
    end)
end

local function makeToggle(parent, labelKey, stateKey, onToggle)
    local frame = Instance.new("Frame")
    frame.Size             = UDim2.new(0.97, 0, 0, 46)
    frame.BackgroundColor3 = Color3.fromRGB(30, 18, 24)
    frame.Parent           = parent
    Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 10)

    frame.ClipsDescendants = true
    local frameStroke = Instance.new("UIStroke", frame)
    frameStroke.Color = Color3.fromRGB(70, 32, 40)
    frameStroke.Thickness = 1
    frameStroke.Transparency = 0.6
    local frameGradient = Instance.new("UIGradient", frame)
    frameGradient.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(38, 20, 28)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(24, 14, 20))
    })
    frameGradient.Rotation = 90

    local lbl = Instance.new("TextLabel", frame)
    lbl.Size                  = UDim2.new(0.65, 0, 1, 0)
    lbl.Position              = UDim2.new(0, 12, 0, 0)
    lbl.BackgroundTransparency= 1
    lbl.Text                  = tr(labelKey)
    lbl.TextColor3            = Color3.fromRGB(235, 215, 215)
    lbl.Font                  = Enum.Font.GothamMedium
    lbl.TextSize              = 13
    lbl.TextXAlignment        = Enum.TextXAlignment.Left

    local btn = Instance.new("TextButton", frame)
    btn.Size             = UDim2.fromOffset(72, 30)
    btn.Position         = UDim2.new(1, -82, 0.5, -15)
    btn.BackgroundColor3 = Color3.fromRGB(150, 45, 55)
    btn.Text             = switchText(state[stateKey])
    btn.TextColor3       = Color3.fromRGB(255, 255, 255)
    btn.Font             = Enum.Font.GothamBold
    btn.TextSize         = 13
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 7)
    local toggleStroke = Instance.new("UIStroke", btn)
    toggleStroke.Color = Color3.fromRGB(80, 40, 50)
    toggleStroke.Thickness = 1
    toggleStroke.Transparency = 0.4

    table.insert(localization.toggles, {label = lbl, button = btn, key = labelKey, stateKey = stateKey})

    btn.MouseButton1Click:Connect(function()
        state[stateKey] = not state[stateKey]
        local on = state[stateKey]
        btn.Text             = switchText(on)
        tween(btn, 0.15, {BackgroundColor3 = on and Color3.fromRGB(48, 178, 92) or Color3.fromRGB(170, 48, 56)})
        if onToggle then onToggle(on) end
    end)
    btn.MouseEnter:Connect(function()
        if state[stateKey] then
            tween(btn, 0.12, {BackgroundColor3 = Color3.fromRGB(58, 194, 106)})
        else
            tween(btn, 0.12, {BackgroundColor3 = Color3.fromRGB(186, 58, 66)})
        end
    end)
    btn.MouseLeave:Connect(function()
        if state[stateKey] then
            tween(btn, 0.12, {BackgroundColor3 = Color3.fromRGB(48, 178, 92)})
        else
            tween(btn, 0.12, {BackgroundColor3 = Color3.fromRGB(170, 48, 56)})
        end
    end)

    return frame
end

local function makeSlider(parent, labelKey, minVal, maxVal, defaultVal, stateKey)
    local frame = Instance.new("Frame")
    frame.Size             = UDim2.new(0.97, 0, 0, 64)
    frame.BackgroundColor3 = Color3.fromRGB(30, 18, 24)
    frame.Parent           = parent
    Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 10)
    local sliderStroke = Instance.new("UIStroke", frame)
    sliderStroke.Color = Color3.fromRGB(70, 32, 40)
    sliderStroke.Thickness = 1
    sliderStroke.Transparency = 0.6
    local sliderGradient = Instance.new("UIGradient", frame)
    sliderGradient.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(38, 20, 28)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(24, 14, 20))
    })
    sliderGradient.Rotation = 90

    local lbl = Instance.new("TextLabel", frame)
    lbl.Size                  = UDim2.new(1, -10, 0, 22)
    lbl.Position              = UDim2.new(0, 10, 0, 4)
    lbl.BackgroundTransparency= 1
    lbl.Text                  = tr(labelKey) .. ": " .. tostring(defaultVal)
    lbl.TextColor3            = Color3.fromRGB(235, 215, 215)
    lbl.Font                  = Enum.Font.GothamMedium
    lbl.TextSize              = 12
    lbl.TextXAlignment        = Enum.TextXAlignment.Left

    local track = Instance.new("Frame", frame)
    track.Size             = UDim2.new(1, -20, 0, 10)
    track.Position         = UDim2.new(0, 10, 0, 40)
    track.BackgroundColor3 = Color3.fromRGB(52, 28, 36)
    Instance.new("UICorner", track).CornerRadius = UDim.new(0, 4)

    local fill = Instance.new("Frame", track)
    fill.Size             = UDim2.new((defaultVal - minVal) / (maxVal - minVal), 0, 1, 0)
    fill.BackgroundColor3 = Color3.fromRGB(210, 70, 85)
    Instance.new("UICorner", fill).CornerRadius = UDim.new(0, 4)
    local fillGradient = Instance.new("UIGradient", fill)
    fillGradient.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(240, 98, 112)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(180, 58, 72))
    })

    local dragging = false
    table.insert(localization.sliders, {label = lbl, key = labelKey, stateKey = stateKey})
    track.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 then dragging = true end
    end)
    UserInputService.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
    end)
    UserInputService.InputChanged:Connect(function(i)
        if dragging and i.UserInputType == Enum.UserInputType.MouseMovement then
            local rel = math.clamp((i.Position.X - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
            local val = math.floor(minVal + rel * (maxVal - minVal))
            state[stateKey] = val
            fill.Size        = UDim2.new(rel, 0, 1, 0)
            lbl.Text         = tr(labelKey) .. ": " .. tostring(val)
        end
    end)
end

local function makeDivider(parent, textKey)
    local f = Instance.new("Frame", parent)
    f.Size             = UDim2.new(0.97, 0, 0, 26)
    f.BackgroundColor3 = Color3.fromRGB(70, 30, 40)
    Instance.new("UICorner", f).CornerRadius = UDim.new(0, 6)
    local dividerStroke = Instance.new("UIStroke", f)
    dividerStroke.Color = Color3.fromRGB(60, 28, 34)
    dividerStroke.Thickness = 1
    dividerStroke.Transparency = 0.6
    local dividerGradient = Instance.new("UIGradient", f)
    dividerGradient.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(86, 40, 52)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(56, 24, 34))
    })
    local lbl = Instance.new("TextLabel", f)
    lbl.Size                  = UDim2.fromScale(1, 1)
    lbl.BackgroundTransparency= 1
    lbl.Text                  = tr(textKey)
    lbl.TextColor3            = Color3.fromRGB(255, 210, 210)
    lbl.Font                  = Enum.Font.GothamBold
    lbl.TextSize              = 13
    table.insert(localization.bindings, {instance = lbl, key = textKey})
end

local function makeDropdown(parent, labelKey, options, stateKey)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0.97, 0, 0, 44)
    frame.BackgroundColor3 = Color3.fromRGB(30, 18, 24)
    frame.ClipsDescendants = true
    frame.Parent = parent
    Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 10)
    local dropdownFrameStroke = Instance.new("UIStroke", frame)
    dropdownFrameStroke.Color = Color3.fromRGB(70, 32, 40)
    dropdownFrameStroke.Thickness = 1
    dropdownFrameStroke.Transparency = 0.6
    local dropdownGradient = Instance.new("UIGradient", frame)
    dropdownGradient.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(38, 20, 28)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(24, 14, 20))
    })
    dropdownGradient.Rotation = 90

    local lbl = Instance.new("TextLabel", frame)
    lbl.Size = UDim2.new(0.4, 0, 1, 0)
    lbl.Position = UDim2.new(0, 12, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = tr(labelKey)
    lbl.TextColor3 = Color3.fromRGB(235, 215, 215)
    lbl.Font = Enum.Font.GothamMedium
    lbl.TextSize = 13
    lbl.TextXAlignment = Enum.TextXAlignment.Left

    local dropdown = Instance.new("TextButton", frame)
    dropdown.Size = UDim2.new(0.5, 0, 0.8, 0)
    dropdown.Position = UDim2.new(0.45, 0, 0.1, 0)
    dropdown.BackgroundColor3 = Color3.fromRGB(44, 22, 30)
    dropdown.Text = modeText(state[stateKey])
    dropdown.TextColor3 = Color3.fromRGB(225, 205, 205)
    dropdown.Font = Enum.Font.GothamMedium
    dropdown.TextSize = 13
    Instance.new("UICorner", dropdown).CornerRadius = UDim.new(0, 8)

    local optionsFrame = Instance.new("ScrollingFrame", frame)
    optionsFrame.Size = UDim2.new(0.5, 0, 1, -44)
    optionsFrame.Position = UDim2.new(0.45, 0, 0, 44)
    optionsFrame.BackgroundColor3 = Color3.fromRGB(30, 18, 24)
    optionsFrame.BorderSizePixel = 0
    optionsFrame.ScrollBarThickness = 3
    optionsFrame.ScrollBarImageColor3 = Color3.fromRGB(180, 80, 90)
    optionsFrame.Parent = frame

    local layout = Instance.new("UIListLayout", optionsFrame)
    layout.Padding = UDim.new(0, 4)

    local isOpen = false
    local originalSize = frame.Size
    local optionsHeight = (#options * 34) - 4
    local expandedSize = UDim2.new(originalSize.X.Scale, originalSize.X.Offset, 0, 44 + optionsHeight)

    local optionEntries = {}
    for _, option in ipairs(options) do
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(1, 0, 0, 30)
        btn.BackgroundColor3 = Color3.fromRGB(44, 22, 30)
        btn.Text = tr(option.key)
        btn.TextColor3 = Color3.fromRGB(225, 205, 205)
        btn.Font = Enum.Font.GothamMedium
        btn.TextSize = 13
        Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)
        btn.Parent = optionsFrame
        table.insert(optionEntries, {button = btn, key = option.key, value = option.value})

        btn.MouseButton1Click:Connect(function()
            if not isOpen then return end
            state[stateKey] = option.value
            dropdown.Text = modeText(option.value)
            isOpen = false
            tween(frame, 0.2, {Size = originalSize})
        end)
    end

    dropdown.MouseButton1Click:Connect(function()
        isOpen = not isOpen
        local targetSize = isOpen and expandedSize or originalSize
        tween(frame, 0.2, {Size = targetSize})
    end)

    table.insert(localization.dropdowns, {
        label = lbl,
        button = dropdown,
        labelKey = labelKey,
        stateKey = stateKey,
        options = optionEntries
    })

    return frame
end



makeDivider(espPanel, "divider_player_esp")
makeToggle(espPanel, "toggle_murderer_esp",    "murdererESP",  nil)
makeToggle(espPanel, "toggle_sheriff_esp",     "sheriffESP",   nil)
makeToggle(espPanel, "toggle_all_players_esp", "playerESP",    nil)
makeToggle(espPanel, "toggle_tracer",          "tracerESP",    nil)
local function makeColorSliders(parent, labelKey, stateKey)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0.97, 0, 0, 114)
    frame.BackgroundColor3 = Color3.fromRGB(30, 18, 24)
    frame.Parent = parent
    Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 10)
    local colorFrameStroke = Instance.new("UIStroke", frame)
    colorFrameStroke.Color = Color3.fromRGB(70, 32, 40)
    colorFrameStroke.Thickness = 1
    colorFrameStroke.Transparency = 0.6

    local lbl = Instance.new("TextLabel", frame)
    lbl.Size = UDim2.new(1, -10, 0, 22)
    lbl.Position = UDim2.new(0, 10, 0, 4)
    lbl.BackgroundTransparency = 1
    lbl.Text = tr(labelKey)
    lbl.TextColor3 = Color3.fromRGB(235, 215, 215)
    lbl.Font = Enum.Font.GothamMedium
    lbl.TextSize = 12
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    table.insert(localization.bindings, {instance = lbl, key = labelKey})

    local preview = Instance.new("Frame", frame)
    preview.Size = UDim2.new(0, 32, 0, 14)
    preview.Position = UDim2.new(1, -42, 0, 8)
    preview.BackgroundColor3 = state[stateKey]
    Instance.new("UICorner", preview).CornerRadius = UDim.new(0, 4)
    local previewStroke = Instance.new("UIStroke", preview)
    previewStroke.Color = Color3.fromRGB(90, 48, 58)
    previewStroke.Thickness = 1
    previewStroke.Transparency = 0.3

    local r = math.floor(state[stateKey].R * 255)
    local g = math.floor(state[stateKey].G * 255)
    local b = math.floor(state[stateKey].B * 255)

    local function updateColor()
        state[stateKey] = Color3.fromRGB(r, g, b)
        preview.BackgroundColor3 = state[stateKey]
    end

    local function addChannelRow(yOffset, key, current, color)
        local channel = Instance.new("TextLabel", frame)
        channel.Size = UDim2.new(0, 18, 0, 16)
        channel.Position = UDim2.new(0, 10, 0, yOffset - 2)
        channel.BackgroundTransparency = 1
        channel.Text = key
        channel.TextColor3 = color
        channel.Font = Enum.Font.GothamBold
        channel.TextSize = 12

        local bar = Instance.new("Frame", frame)
        bar.Size = UDim2.new(1, -36, 0, 8)
        bar.Position = UDim2.new(0, 28, 0, yOffset + 2)
        bar.BackgroundColor3 = Color3.fromRGB(52, 28, 36)
        Instance.new("UICorner", bar).CornerRadius = UDim.new(0, 4)

        local fill = Instance.new("Frame", bar)
        fill.Size = UDim2.new(current / 255, 0, 1, 0)
        fill.BackgroundColor3 = color
        Instance.new("UICorner", fill).CornerRadius = UDim.new(0, 4)

        local dragging = false
        bar.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 then
                dragging = true
            end
        end)
        UserInputService.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 then
                dragging = false
            end
        end)
        UserInputService.InputChanged:Connect(function(input)
            if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
                local rel = math.clamp((input.Position.X - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
                local value = math.floor(rel * 255)
                fill.Size = UDim2.new(rel, 0, 1, 0)
                if key == "R" then
                    r = value
                elseif key == "G" then
                    g = value
                else
                    b = value
                end
                updateColor()
            end
        end)
    end

    addChannelRow(34, "R", r, Color3.fromRGB(235, 88, 96))
    addChannelRow(58, "G", g, Color3.fromRGB(88, 210, 130))
    addChannelRow(82, "B", b, Color3.fromRGB(98, 170, 255))

    return frame
end

makeDropdown(espPanel, "esp_mode", {
    {value = "Box", key = "mode_box"},
    {value = "Skeleton", key = "mode_skeleton"}
}, "espMode")
makeColorSliders(espPanel, "murderer_color", "murdererColor")
makeColorSliders(espPanel, "sheriff_color", "sheriffColor")
makeColorSliders(espPanel, "innocent_color", "innocentColor")
makeDivider(espPanel, "divider_object_esp")
makeToggle(espPanel, "toggle_coin_esp",        "coinESP",      nil)

makeDivider(mainPanel, "divider_helpers")
makeToggle(mainPanel, "toggle_murderer_reveal",     "murdererReveal", nil)
makeToggle(mainPanel, "toggle_gun_grab",    "gunGrab",        nil)

makeDivider(movPanel, "divider_movement")
makeToggle(movPanel, "toggle_noclip",      "noclip",   function(on)
    if not character then return end
    for _, v in pairs(character:GetDescendants()) do
        if v:IsA("BasePart") then v.CanCollide = not on end
    end
end)
makeToggle(movPanel, "toggle_speed_hack",  "speedHack", nil)
makeSlider(movPanel, "slider_speed",       16, 200, 40, "speedValue")
makeToggle(movPanel, "toggle_inf_jump",    "infJump",  nil)

makeDivider(killPanel, "divider_combat")
makeToggle(killPanel, "toggle_kill_aura",  "killAura", nil)
makeSlider(killPanel, "slider_kill_aura_radius", 5, 50, 12, "killAuraRadius")

refreshLanguage()

do
    local dragging, dragStart, startPos
    topBar.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging  = true
            dragStart = i.Position
            startPos  = root.Position
        end
    end)
    UserInputService.InputChanged:Connect(function(i)
        if dragging and i.UserInputType == Enum.UserInputType.MouseMovement then
            local d = i.Position - dragStart
            root.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X,
                                      startPos.Y.Scale, startPos.Y.Offset + d.Y)
        end
    end)
    UserInputService.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
    end)
end

UserInputService.InputBegan:Connect(function(i, gp)
    if not gp and i.KeyCode == Enum.KeyCode.RightAlt then
        if not state.running then return end
        root.Visible = not root.Visible
    end
end)

local function getRoleColor(p)
    local function hasToolKeyword(container, keywords)
        if not container then return false end
        for _, t in pairs(container:GetChildren()) do
            if t:IsA("Tool") then
                local nameLower = string.lower(t.Name)
                for _, keyword in ipairs(keywords) do
                    if nameLower:find(keyword) then
                        return true
                    end
                end
            end
        end
        return false
    end

    local char = p.Character
    local backpack = p:FindFirstChildOfClass("Backpack") or p:FindFirstChild("Backpack")
    if hasToolKeyword(char, {"knife", "murder"}) or hasToolKeyword(backpack, {"knife", "murder"}) then
        return state.murdererColor
    end
    if hasToolKeyword(char, {"gun", "sheriff", "revolver"}) or hasToolKeyword(backpack, {"gun", "sheriff", "revolver"}) then
        return state.sheriffColor
    end
    return state.innocentColor
end

local function findKnife(container)
    if not container then return nil end
    for _, t in pairs(container:GetChildren()) do
        if t:IsA("Tool") and string.lower(t.Name):find("knife") then
            return t
        end
    end
    return nil
end

local function isMurderer(p)
    local char = p.Character
    if char and findKnife(char) then return true end
    local backpack = p:FindFirstChildOfClass("Backpack") or p:FindFirstChild("Backpack")
    if findKnife(backpack) then return true end
    if char then
        for _, t in pairs(char:GetChildren()) do
            if t:IsA("Tool") and string.lower(t.Name):find("murder") then
                return true
            end
        end
    end
    return false
end

local function isSheriff(p)
    local function hasSheriffTool(container)
        if not container then return false end
        for _, t in pairs(container:GetChildren()) do
            if t:IsA("Tool") then
                local nameLower = string.lower(t.Name)
                if nameLower:find("gun") or nameLower:find("sheriff") or nameLower:find("revolver") then
                    return true
                end
            end
        end
        return false
    end

    local char = p.Character
    local backpack = p:FindFirstChildOfClass("Backpack") or p:FindFirstChild("Backpack")
    return hasSheriffTool(char) or hasSheriffTool(backpack)
end

local skeletonConnections = {}
local removeSkeleton

local function drawSkeleton(character, color)
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    if not humanoid then return end
    local existing = skeletonConnections[character]
    if existing and existing.beams then
        for _, beam in ipairs(existing.beams) do
            beam.Color = ColorSequence.new(color)
        end
        return
    end

    local function getPart(names)
        for _, name in ipairs(names) do
            local part = character:FindFirstChild(name)
            if part and part:IsA("BasePart") then
                return part
            end
        end
        return nil
    end

    local upperTorso = getPart({"UpperTorso", "Torso"})
    local lowerTorso = getPart({"LowerTorso", "Torso", "HumanoidRootPart"})
    local leftUpperArm = getPart({"LeftUpperArm", "Left Arm"})
    local leftLowerArm = getPart({"LeftLowerArm", "Left Arm"})
    local leftHand = getPart({"LeftHand", "Left Arm"})
    local rightUpperArm = getPart({"RightUpperArm", "Right Arm"})
    local rightLowerArm = getPart({"RightLowerArm", "Right Arm"})
    local rightHand = getPart({"RightHand", "Right Arm"})
    local leftUpperLeg = getPart({"LeftUpperLeg", "Left Leg"})
    local leftLowerLeg = getPart({"LeftLowerLeg", "Left Leg"})
    local leftFoot = getPart({"LeftFoot", "Left Leg"})
    local rightUpperLeg = getPart({"RightUpperLeg", "Right Leg"})
    local rightLowerLeg = getPart({"RightLowerLeg", "Right Leg"})
    local rightFoot = getPart({"RightFoot", "Right Leg"})
    local head = getPart({"Head"})

    local segments = {
        {head, upperTorso},
        {upperTorso, lowerTorso},
        {upperTorso, leftUpperArm},
        {leftUpperArm, leftLowerArm},
        {leftLowerArm, leftHand},
        {upperTorso, rightUpperArm},
        {rightUpperArm, rightLowerArm},
        {rightLowerArm, rightHand},
        {lowerTorso, leftUpperLeg},
        {leftUpperLeg, leftLowerLeg},
        {leftLowerLeg, leftFoot},
        {lowerTorso, rightUpperLeg},
        {rightUpperLeg, rightLowerLeg},
        {rightLowerLeg, rightFoot},
    }

    local beams = {}
    local attachments = {}
    for _, segment in ipairs(segments) do
        local p0, p1 = segment[1], segment[2]
        if p0 and p1 and p0 ~= p1 then
            local a0 = Instance.new("Attachment")
            a0.Name = "NBSkeletonA0"
            a0.Parent = p0

            local a1 = Instance.new("Attachment")
            a1.Name = "NBSkeletonA1"
            a1.Parent = p1

            local beam = Instance.new("Beam")
            beam.Name = "NBSkeletonBeam"
            beam.Attachment0 = a0
            beam.Attachment1 = a1
            beam.FaceCamera = true
            beam.Width0 = 0.12
            beam.Width1 = 0.12
            beam.LightInfluence = 0
            beam.LightEmission = 1
            beam.Brightness = 5
            beam.Transparency = NumberSequence.new(0.05)
            beam.Color = ColorSequence.new(color)
            beam.Parent = p0

            table.insert(beams, beam)
            table.insert(attachments, a0)
            table.insert(attachments, a1)
        end
    end

    if #beams > 0 then
        skeletonConnections[character] = {
            beams = beams,
            attachments = attachments
        }
    end
end

removeSkeleton = function(character)
    local data = skeletonConnections[character]
    if data then
        if data.beams then
            for _, beam in ipairs(data.beams) do
                if beam and beam.Parent then
                    beam:Destroy()
                end
            end
        end
        if data.attachments then
            for _, att in ipairs(data.attachments) do
                if att and att.Parent then
                    att:Destroy()
                end
            end
        end
        skeletonConnections[character] = nil
    end
end

local function setHighlight(instance, fillColor, outlineColor)
    if highlights[instance] then
        highlights[instance].FillColor    = fillColor
        highlights[instance].OutlineColor = outlineColor
        return
    end
    local h = Instance.new("Highlight")
    h.FillColor         = fillColor
    h.OutlineColor      = outlineColor
    h.FillTransparency  = 0.45
    h.OutlineTransparency = 0
    h.DepthMode         = Enum.HighlightDepthMode.AlwaysOnTop
    h.Parent            = instance
    highlights[instance] = h
end

local function removeHighlight(instance)
    if highlights[instance] then
        highlights[instance]:Destroy()
        highlights[instance] = nil
    end
end

local function ensureLocalTracerAttachment()
    if not hrp then return end
    if localTracerAttachment and localTracerAttachment.Parent == hrp then return end
    if localTracerAttachment then
        pcall(function() localTracerAttachment:Destroy() end)
    end
    localTracerAttachment = Instance.new("Attachment")
    localTracerAttachment.Name = "NBTracer0"
    localTracerAttachment.Parent = hrp
end

local function removeTracer(char)
    local beam = tracerBeams[char]
    if beam then
        beam:Destroy()
        tracerBeams[char] = nil
    end
    local att = tracerAttachments[char]
    if att then
        att:Destroy()
        tracerAttachments[char] = nil
    end
end

local function clearAllTracers()
    for char in pairs(tracerBeams) do
        removeTracer(char)
    end
end

local function sweepTracers()
    for char in pairs(tracerBeams) do
        if not char or not char.Parent or not char:FindFirstChild("HumanoidRootPart") then
            removeTracer(char)
        end
    end
end

local function setTracer(char, color)
    if not hrp then return end
    local targetHrp = char:FindFirstChild("HumanoidRootPart")
    if not targetHrp then
        removeTracer(char)
        return
    end
    ensureLocalTracerAttachment()
    if not localTracerAttachment then return end
    local att1 = tracerAttachments[char]
    if not att1 or att1.Parent ~= targetHrp then
        if att1 then att1:Destroy() end
        att1 = Instance.new("Attachment")
        att1.Name = "NBTracer1"
        att1.Parent = targetHrp
        tracerAttachments[char] = att1
    end
    local beam = tracerBeams[char]
    if not beam then
        beam = Instance.new("Beam")
        beam.Name = "NBTracerBeam"
        beam.FaceCamera = true
        beam.Width0 = 0.08
        beam.Width1 = 0.08
        beam.Transparency = NumberSequence.new(0.2)
        beam.Parent = localTracerAttachment
        tracerBeams[char] = beam
    end
    beam.Attachment0 = localTracerAttachment
    beam.Attachment1 = att1
    beam.Color = ColorSequence.new(color)
end

local function trackDescendant(obj)
    if obj:IsA("BasePart") and string.lower(obj.Name):find("coin") then
        trackedCoins[obj] = true
        return
    end

end

for _, obj in pairs(Workspace:GetDescendants()) do
    trackDescendant(obj)
end

conn(Workspace.DescendantAdded, function(obj)
    trackDescendant(obj)
end)

conn(Workspace.DescendantRemoving, function(obj)
    if trackedCoins[obj] then
        trackedCoins[obj] = nil
        removeHighlight(obj)
    end

end)

local function updatePlayerEsp()
    local anyEsp = state.murdererESP or state.sheriffESP or state.playerESP
    if not anyEsp then
        for _, p in pairs(Players:GetPlayers()) do
            if p == player then continue end
            local char = p.Character
            if char then
                removeHighlight(char)
                removeSkeleton(char)
            end
        end
        clearAllTracers()
        return
    end
    sweepTracers()
    for _, p in pairs(Players:GetPlayers()) do
        if p == player then continue end
        local char = p.Character
        if not char then continue end

        local showMurd   = state.murdererESP and isMurderer(p)
        local showSher   = state.sheriffESP  and isSheriff(p)
        local showAll    = state.playerESP or state.murdererESP or state.sheriffESP

        if showMurd then
            local color = state.murdererColor
            if state.espMode == "Box" then
                removeSkeleton(char)
                setHighlight(char, color, Color3.fromRGB(255, 200, 200))
            elseif state.espMode == "Skeleton" then
                removeHighlight(char)
                drawSkeleton(char, color)
            end
            if state.tracerESP then setTracer(char, color) else removeTracer(char) end
        elseif showSher then
            local color = state.sheriffColor
            if state.espMode == "Box" then
                removeSkeleton(char)
                setHighlight(char, color, Color3.fromRGB(200, 230, 255))
            elseif state.espMode == "Skeleton" then
                removeHighlight(char)
                drawSkeleton(char, color)
            end
            if state.tracerESP then setTracer(char, color) else removeTracer(char) end
        elseif showAll then
            local color = getRoleColor(p)
            if state.espMode == "Box" then
                removeSkeleton(char)
                setHighlight(char, color, Color3.fromRGB(255, 255, 255))
            elseif state.espMode == "Skeleton" then
                removeHighlight(char)
                drawSkeleton(char, color)
            end
            if state.tracerESP then setTracer(char, color) else removeTracer(char) end
        else
            removeHighlight(char)
            removeSkeleton(char)
            removeTracer(char)
        end
    end
end

local TweenService = game:GetService("TweenService")

-- local function smoothMove(targetPosition)
--     if not hrp then return end
-- 
--     local distance = (hrp.Position - targetPosition).Magnitude
--     local duration = distance / 100 -- Adjust speed here
-- 
--     local tweenInfo = TweenInfo.new(duration, Enum.EasingStyle.Linear)
--     local tween = TweenService:Create(hrp, tweenInfo, {CFrame = CFrame.new(targetPosition + Vector3.new(0, 2, 0))})
--     tween:Play()
-- end

local function updateWorld()
    if not hrp then return end
    for obj in pairs(trackedCoins) do
        if not obj.Parent then
            trackedCoins[obj] = nil
        else
            if state.coinESP then
                setHighlight(obj, Color3.fromRGB(255, 230, 0), Color3.fromRGB(255, 255, 150))
            else
                removeHighlight(obj)
            end
        end
    end

    if state.gunGrab and hrp then
        local gunDrop = Workspace:FindFirstChild("GunDrop")
        if gunDrop then
            local handle = gunDrop:FindFirstChild("Handle")
            if handle and handle:IsA("BasePart") then
                hrp.CFrame = handle.CFrame
            end
        end
    end

    -- if state.autoCoins and hrp then
    --     for obj in pairs(trackedCoins) do
    --         if obj.Parent then
    --             local pos = obj.Position
    --             if (hrp.Position - pos).Magnitude < 120 then
    --                 smoothMove(pos)
    --                 break
    --             end
    --         end
    --     end
    -- end
end

local function updateReveal()
    if state.murdererReveal then
        for _, p in pairs(Players:GetPlayers()) do
            if p ~= player and isMurderer(p) and p.Character then
                local head = p.Character:FindFirstChild("Head")
                if head and not head:FindFirstChild("NBMurdTag") then
                    local bb = Instance.new("BillboardGui")
                    bb.Name         = "NBMurdTag"
                    bb.Size         = UDim2.fromOffset(120, 30)
                    bb.StudsOffset  = Vector3.new(0, 3, 0)
                    bb.Parent       = head
                    local lbl = Instance.new("TextLabel", bb)
                    lbl.Size                  = UDim2.fromScale(1, 1)
                    lbl.BackgroundTransparency= 1
                    lbl.Text                  = "🔪 MURDERER"
                    lbl.TextColor3            = Color3.fromRGB(255, 80, 80)
                    lbl.Font                  = Enum.Font.GothamBold
                    lbl.TextSize              = 14
                    lbl.TextStrokeTransparency= 0
                end
            end
        end
        return
    end
    for _, p in pairs(Players:GetPlayers()) do
        local char = p.Character
        if char then
            local head = char:FindFirstChild("Head")
            if head then
                local tag = head:FindFirstChild("NBMurdTag")
                if tag then tag:Destroy() end
            end
        end
    end
end



local function updateSpeed()
    if not humanoid then return end
    if state.speedHack and humanoid then
        humanoid.WalkSpeed = state.speedValue
    elseif not state.speedHack and humanoid and humanoid.WalkSpeed ~= 16 then
        humanoid.WalkSpeed = 16
    end
end

local function updateNoclip()
    if not character then return end
    for _, part in pairs(character:GetDescendants()) do
        if part:IsA("BasePart") then
            part.CanCollide = not state.noclip
        end
    end
end

local function updateKillAura()
    if not character or not hrp then return end
    if not (state.killAura and isMurderer(player) and character and hrp) then return end
    local knife = findKnife(character)
    if not knife then
        local bp = player:FindFirstChild("Backpack")
        knife = findKnife(bp)
        if knife and humanoid then
            pcall(function() humanoid:EquipTool(knife) end)
        end
    end
    for _, p in pairs(Players:GetPlayers()) do
        if p ~= player and p.Character then
            local vic = p.Character:FindFirstChild("HumanoidRootPart")
            if vic and (hrp.Position - vic.Position).Magnitude < state.killAuraRadius then
                if knife then
                    local remote = knife:FindFirstChild("DealDamage") or knife:FindFirstChildWhichIsA("RemoteEvent", true)
                    if remote and remote:IsA("RemoteEvent") then
                        remote:FireServer(p.Character)
                    else
                        pcall(function() knife:Activate() end)
                    end
                end
            end
        end
    end
end

local function makePlayerButton(parent, player)
    local btn = Instance.new("TextButton")
    btn.Name = player.Name
    btn.Size = UDim2.new(0.9, 0, 0, 36)
    btn.BackgroundColor3 = Color3.fromRGB(50, 20, 20)
    btn.Text = player.Name
    btn.TextColor3 = Color3.fromRGB(210, 180, 180)
    btn.Font = Enum.Font.GothamMedium
    btn.TextSize = 13
    btn.Parent = parent
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)

    btn.MouseButton1Click:Connect(function()
        if player.Character and player.Character:FindFirstChild("HumanoidRootPart") and hrp then
            hrp.CFrame = player.Character.HumanoidRootPart.CFrame
        end
    end)

    return btn
end

local function updatePlayerList()
    if not panels["Teleport"] then return end
    local panel = panels["Teleport"]
    
    local existingPlayers = {}
    for _, child in ipairs(panel:GetChildren()) do
        if child:IsA("TextButton") then
            existingPlayers[child.Name] = child
        end
    end

    local currentPlayers = {}
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= player then
            currentPlayers[p.Name] = true
            if not existingPlayers[p.Name] then
                makePlayerButton(panel, p)
            end
        end
    end

    for name, btn in pairs(existingPlayers) do
        if not currentPlayers[name] then
            btn:Destroy()
        end
    end
end

conn(RunService.Heartbeat, function(dt)
    if not state.running then return end
    timers.playerEsp = timers.playerEsp + dt
    timers.worldScan = timers.worldScan + dt
    timers.reveal = timers.reveal + dt
    timers.noclip = timers.noclip + dt
    timers.speed = timers.speed + dt
    timers.kill = timers.kill + dt
    timers.playerList = timers.playerList + dt

    if timers.playerEsp >= intervals.playerEsp then
        timers.playerEsp = 0
        updatePlayerEsp()
    end
    if timers.worldScan >= intervals.worldScan then
        timers.worldScan = 0
        updateWorld()
    end
    if timers.reveal >= intervals.reveal then
        timers.reveal = 0
        updateReveal()
    end

    if timers.speed >= intervals.speed then
        timers.speed = 0
        updateSpeed()
    end
    if timers.noclip >= intervals.noclip then
        timers.noclip = 0
        updateNoclip()
    end
    if timers.kill >= intervals.kill then
        timers.kill = 0
        updateKillAura()
    end

    if timers.playerList >= intervals.playerList then
        timers.playerList = 0
        updatePlayerList()
    end
end)

conn(UserInputService.JumpRequest, function()
    if state.infJump and humanoid then
        humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
    end
end)

local statusBar = Instance.new("Frame")
statusBar.Name             = "StatusBar"
statusBar.Size             = UDim2.new(1, 0, 0, 20)
statusBar.Position         = UDim2.new(0, 0, 1, -20)
statusBar.BackgroundColor3 = Color3.fromRGB(24, 12, 16)
statusBar.Parent           = root
local statusGradient = Instance.new("UIGradient", statusBar)
statusGradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(34, 16, 22)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(20, 10, 14))
})
statusGradient.Rotation = 90
local statusStroke = Instance.new("UIStroke", statusBar)
statusStroke.Color = Color3.fromRGB(60, 28, 34)
statusStroke.Thickness = 1
statusStroke.Transparency = 0.6

local statusLbl = Instance.new("TextLabel", statusBar)
statusLbl.Size                  = UDim2.fromScale(1, 1)
statusLbl.BackgroundTransparency= 1
statusLbl.Text                  = statusDefaultText()
statusLbl.TextColor3            = Color3.fromRGB(200, 150, 150)
statusLbl.Font                  = Enum.Font.Gotham
statusLbl.TextSize              = 11

conn(RunService.Heartbeat, function(dt)
    if not state.running then return end
    timers.status = timers.status + dt
    if timers.status < intervals.status then return end
    timers.status = 0
    local active = {}
    if state.murdererESP   then table.insert(active, "MurdESP") end
    if state.sheriffESP    then table.insert(active, "SherESP") end
    if state.playerESP     then table.insert(active, "AllESP")  end
    if state.tracerESP     then table.insert(active, "Tracer") end
    if state.coinESP       then table.insert(active, "CoinESP") end
    -- if state.autoCoins     then table.insert(active, "AutoCoins") end
    if state.noclip        then table.insert(active, "Noclip")  end
    if state.speedHack     then table.insert(active, "Speed:"..state.speedValue) end
    if state.killAura      then table.insert(active, "KillAura") end

    if #active > 0 then
        statusLbl.Text = tr("status_active") .. ": " .. table.concat(active, "  •  ")
    else
        statusLbl.Text = statusDefaultText()
    end
end)

print("[NB Hub] Murder Mystery 2 script loaded! Use RightAlt to toggle the GUI.")

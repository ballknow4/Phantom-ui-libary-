--========================================================
-- PHANTHOM HUB v2.1.0
-- Original Luau UI library | PC + Mobile
-- Standalone visual UI demonstration
--========================================================

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Stats = game:GetService("Stats")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

local old = PlayerGui:FindFirstChild("PhanthomHub")
if old then old:Destroy() end

--========================================================
-- THEMES
--========================================================

local Themes = {
    ["Purple"] = {
        Background = Color3.fromRGB(14, 14, 20),
        Sidebar = Color3.fromRGB(19, 19, 26),
        Card = Color3.fromRGB(24, 24, 32),
        Element = Color3.fromRGB(31, 30, 40),
        Hover = Color3.fromRGB(44, 39, 55),
        Accent = Color3.fromRGB(160, 100, 255),
        AccentDark = Color3.fromRGB(105, 60, 175),
        Text = Color3.fromRGB(244, 242, 249),
        Muted = Color3.fromRGB(150, 146, 164),
        Border = Color3.fromRGB(49, 46, 60),
        Alpha = {Background = 0, Sidebar = 0, Card = 0, Element = 0, Hover = 0},
        Stroke = 0.15
    },
    ["Liquid Glass"] = {
        Background = Color3.fromRGB(37, 32, 52),
        Sidebar = Color3.fromRGB(30, 28, 45),
        Card = Color3.fromRGB(67, 58, 87),
        Element = Color3.fromRGB(85, 73, 105),
        Hover = Color3.fromRGB(110, 93, 135),
        Accent = Color3.fromRGB(190, 145, 255),
        AccentDark = Color3.fromRGB(125, 85, 190),
        Text = Color3.fromRGB(250, 247, 255),
        Muted = Color3.fromRGB(195, 181, 216),
        Border = Color3.fromRGB(203, 181, 230),
        -- Roblox GUI transparency lets the 3D world show through.
        -- Roblox does not provide true backdrop blur for ScreenGui frames.
        Alpha = {Background = 0.30, Sidebar = 0.27, Card = 0.36, Element = 0.27, Hover = 0.18},
        Stroke = 0.35
    },
    ["Midnight Blue"] = {
        Background = Color3.fromRGB(12, 17, 27),
        Sidebar = Color3.fromRGB(16, 23, 36),
        Card = Color3.fromRGB(20, 29, 44),
        Element = Color3.fromRGB(29, 41, 60),
        Hover = Color3.fromRGB(38, 54, 76),
        Accent = Color3.fromRGB(85, 164, 255),
        AccentDark = Color3.fromRGB(48, 103, 178),
        Text = Color3.fromRGB(240, 246, 255),
        Muted = Color3.fromRGB(144, 163, 188),
        Border = Color3.fromRGB(49, 68, 92),
        Alpha = {Background = 0, Sidebar = 0, Card = 0, Element = 0, Hover = 0},
        Stroke = 0.15
    },
    ["Simple"] = {
        Background = Color3.fromRGB(25, 26, 31),
        Sidebar = Color3.fromRGB(29, 30, 36),
        Card = Color3.fromRGB(35, 36, 43),
        Element = Color3.fromRGB(43, 44, 52),
        Hover = Color3.fromRGB(53, 54, 64),
        Accent = Color3.fromRGB(176, 164, 205),
        AccentDark = Color3.fromRGB(112, 101, 143),
        Text = Color3.fromRGB(240, 240, 244),
        Muted = Color3.fromRGB(164, 164, 176),
        Border = Color3.fromRGB(65, 66, 76),
        Alpha = {Background = 0, Sidebar = 0, Card = 0, Element = 0, Hover = 0},
        Stroke = 0.18
    },
    ["Dark"] = {
        Background = Color3.fromRGB(8, 8, 11),
        Sidebar = Color3.fromRGB(12, 12, 16),
        Card = Color3.fromRGB(17, 17, 23),
        Element = Color3.fromRGB(24, 24, 31),
        Hover = Color3.fromRGB(34, 32, 43),
        Accent = Color3.fromRGB(164, 112, 255),
        AccentDark = Color3.fromRGB(102, 61, 174),
        Text = Color3.fromRGB(245, 244, 249),
        Muted = Color3.fromRGB(139, 137, 151),
        Border = Color3.fromRGB(40, 39, 48),
        Alpha = {Background = 0, Sidebar = 0, Card = 0, Element = 0, Hover = 0},
        Stroke = 0.22
    },
    ["Light"] = {
        Background = Color3.fromRGB(239, 240, 245),
        Sidebar = Color3.fromRGB(229, 231, 238),
        Card = Color3.fromRGB(249, 249, 252),
        Element = Color3.fromRGB(232, 234, 241),
        Hover = Color3.fromRGB(218, 220, 231),
        Accent = Color3.fromRGB(119, 79, 202),
        AccentDark = Color3.fromRGB(83, 53, 151),
        Text = Color3.fromRGB(35, 35, 45),
        Muted = Color3.fromRGB(105, 106, 121),
        Border = Color3.fromRGB(207, 210, 221),
        Alpha = {Background = 0, Sidebar = 0, Card = 0, Element = 0, Hover = 0},
        Stroke = 0.12
    },
    ["Coffee"] = {
        Background = Color3.fromRGB(32, 24, 21),
        Sidebar = Color3.fromRGB(40, 30, 25),
        Card = Color3.fromRGB(52, 39, 32),
        Element = Color3.fromRGB(66, 49, 40),
        Hover = Color3.fromRGB(83, 61, 49),
        Accent = Color3.fromRGB(205, 151, 105),
        AccentDark = Color3.fromRGB(133, 88, 55),
        Text = Color3.fromRGB(249, 237, 222),
        Muted = Color3.fromRGB(184, 158, 137),
        Border = Color3.fromRGB(91, 68, 54),
        Alpha = {Background = 0, Sidebar = 0, Card = 0, Element = 0, Hover = 0},
        Stroke = 0.17
    }
}

local Theme = table.clone(Themes.Purple)
local FONT = Enum.Font.GothamBold
local BODY = Enum.Font.GothamMedium

--========================================================
-- HELPERS
--========================================================

local function Create(className, properties, parent)
    local object = Instance.new(className)
    for key, value in pairs(properties or {}) do
        local ok, err = pcall(function()
            object[key] = value
        end)
        if not ok then
            warn("[Phanthom Hub] Could not set " .. className .. "." .. tostring(key) .. ": " .. tostring(err))
        end
    end
    object.Parent = parent
    return object
end

local function Round(object, radius)
    Create("UICorner", {CornerRadius = UDim.new(0, radius or 8)}, object)
end

local function Animate(object, properties, duration, style)
    local tween = TweenService:Create(
        object,
        TweenInfo.new(duration or 0.2, style or Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
        properties
    )
    tween:Play()
    return tween
end

local function Bounce(object)
    if not object or not object.Parent then return end
    local scale = object:FindFirstChild("BounceScale")
    if not scale then
        scale = Create("UIScale", {Name = "BounceScale", Scale = 1}, object)
    end
    Animate(scale, {Scale = 0.985}, 0.06)
    task.delay(0.06, function()
        if not scale.Parent then return end
        Animate(scale, {Scale = 1.025}, 0.12, Enum.EasingStyle.Back)
        task.delay(0.12, function()
            if scale.Parent then Animate(scale, {Scale = 1}, 0.1) end
        end)
    end)
end

local function SafeCallback(callback, ...)
    if type(callback) ~= "function" then return end
    local ok, err = pcall(callback, ...)
    if not ok then warn("[Phanthom Hub callback]", err) end
end

local function HexToColor(hex)
    hex = tostring(hex or ""):gsub("#", ""):gsub("%s", "")
    if #hex ~= 6 or not hex:match("^%x%x%x%x%x%x$") then
        return nil
    end
    local number = tonumber(hex, 16)
    if not number then return nil end
    return Color3.fromRGB(
        bit32.rshift(number, 16),
        bit32.band(bit32.rshift(number, 8), 255),
        bit32.band(number, 255)
    )
end

--========================================================
-- LIBRARY
--========================================================

local Hub = {}

function Hub:CreateWindow(config)
    config = config or {}

    if type(config.Theme) == "string" and Themes[config.Theme] then
        Theme = table.clone(Themes[config.Theme])
    end

    local Window = {Flags = {}, CurrentTheme = Themes[config.Theme] and config.Theme or "Purple"}
    Window.Version = "2.1.0"
    local Connections = {}
    local ColorBindings = {}
    local BackgroundBindings = {}
    local StrokeBindings = {}
    local ThemeCallbacks = {}
    local Keybinds = {}
    local Configurations = {}
    local ToggleKey = config.ToggleKey or Enum.KeyCode.RightShift
    local Destroyed = false

    local function Connect(signal, callback)
        local connection = signal:Connect(function(...)
            if Destroyed then return end
            local ok, err = pcall(callback, ...)
            if not ok then warn("[Phanthom Hub]", err) end
        end)
        table.insert(Connections, connection)
        return connection
    end

    local function BindColor(object, property, role)
        table.insert(ColorBindings, {Object = object, Property = property, Role = role})
        object[property] = Theme[role]
    end

    local function BindBackground(object, role)
        table.insert(BackgroundBindings, {Object = object, Role = role})
        object.BackgroundColor3 = Theme[role]
        object.BackgroundTransparency = Theme.Alpha[role] or 0
    end

    local function BindStroke(stroke)
        table.insert(StrokeBindings, stroke)
        stroke.Color = Theme.Border
        stroke.Transparency = Theme.Stroke
    end

    local function OnTheme(callback)
        table.insert(ThemeCallbacks, callback)
    end

    local function RefreshTheme()
        for _, item in ipairs(ColorBindings) do
            if item.Object.Parent then
                item.Object[item.Property] = Theme[item.Role]
            end
        end
        for _, item in ipairs(BackgroundBindings) do
            if item.Object.Parent then
                item.Object.BackgroundColor3 = Theme[item.Role]
                item.Object.BackgroundTransparency = Theme.Alpha[item.Role] or 0
            end
        end
        for _, stroke in ipairs(StrokeBindings) do
            if stroke.Parent then
                stroke.Color = Theme.Border
                stroke.Transparency = Theme.Stroke
            end
        end
        for _, callback in ipairs(ThemeCallbacks) do
            SafeCallback(callback)
        end
    end

    function Window:SetTheme(name)
        if not Themes[name] then
            warn("Phanthom Hub: unknown theme", name)
            return false
        end
        Theme = table.clone(Themes[name])
        Window.CurrentTheme = name
        RefreshTheme()
        return true
    end

    function Window:SetAccent(color)
        if typeof(color) ~= "Color3" then return false end
        Theme = table.clone(Theme)
        Theme.Accent = color
        Theme.AccentDark = color:Lerp(Color3.new(0, 0, 0), 0.4)
        RefreshTheme()
        return true
    end

    function Window:SetToggleKey(keyCode)
        if typeof(keyCode) ~= "EnumItem" or keyCode.EnumType ~= Enum.KeyCode then
            return false
        end
        ToggleKey = keyCode
        return true
    end

    function Window:GetToggleKey()
        return ToggleKey
    end

    function Window:SetMenuKey(keyCode)
        return Window:SetToggleKey(keyCode)
    end

    function Window:GetMenuKey()
        return Window:GetToggleKey()
    end

    --====================================================
    -- CUSTOM ACTION REGISTRY
    -- Callbacks are ordinary Luau functions defined by the library
    -- author. No loadstring or text-to-code execution is used.
    --====================================================

    local Actions = {}

    function Window:RegisterAction(name, callback)
        if type(name) ~= "string" or name == "" then
            return false, "Action name must be a non-empty string"
        end
        if type(callback) ~= "function" then
            return false, "Action callback must be a function"
        end
        Actions[name] = callback
        return true
    end

    function Window:UnregisterAction(name)
        if Actions[name] == nil then return false end
        Actions[name] = nil
        return true
    end

    -- Friendly aliases for adding/removing named custom Luau functions.
    function Window:AddAction(name, callback)
        return self:RegisterAction(name, callback)
    end

    function Window:BindAction(name, callback)
        return self:RegisterAction(name, callback)
    end

    function Window:CreateAction(name, callback)
        local ok, err = self:RegisterAction(name, callback)
        if not ok then return nil, err end
        return function(...)
            return self:RunAction(name, ...)
        end
    end

    function Window:HasAction(name)
        return type(Actions[name]) == "function"
    end

    function Window:RunAction(name, ...)
        local callback = Actions[name]
        if not callback then
            warn("[Phanthom Hub] Unknown action:", name)
            return false, "Unknown action"
        end
        local ok, result = pcall(callback, ...)
        if not ok then
            warn("[Phanthom Hub action]", result)
            return false, result
        end
        return true, result
    end

    function Window:GetActions()
        local names = {}
        for name in pairs(Actions) do
            table.insert(names, name)
        end
        table.sort(names)
        return names
    end

    local function Dispatch(options, ...)
        options = options or {}

        -- Attach a normal Luau function with Callback or Script.
        -- Script must be a function, never a string of source code.
        local callback = options.Callback or options.Script
        if callback ~= nil and type(callback) ~= "function" then
            warn("[Phanthom Hub] Callback/Script must be a Luau function; text execution is disabled.")
        else
            SafeCallback(callback, ...)
        end

        -- Or bind a named function registered with Window:RegisterAction.
        if options.Action then
            Window:RunAction(options.Action, ...)
        end
    end

    --====================================================
    -- SCREEN / MAIN WINDOW
    --====================================================

    local Screen = Create("ScreenGui", {
        Name = "PhanthomHub",
        ResetOnSpawn = false,
        IgnoreGuiInset = true,
        DisplayOrder = 999,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    }, PlayerGui)

    local Main = Create("Frame", {
        Name = "Main",
        Size = UDim2.fromOffset(720, 475),
        Position = UDim2.fromScale(0.5, 0.5),
        AnchorPoint = Vector2.new(0.5, 0.5),
        BorderSizePixel = 0,
        ClipsDescendants = true
    }, Screen)
    BindBackground(Main, "Background")
    Round(Main, 16)
    local mainStroke = Create("UIStroke", {Thickness = 1}, Main)
    BindStroke(mainStroke)

    local MainScale = Create("UIScale", {Scale = 1}, Main)
    local cameraConnection

    local function UpdateScale()
        local camera = workspace.CurrentCamera
        if not camera then return end
        local size = camera.ViewportSize
        MainScale.Scale = math.clamp(math.min((size.X - 22) / 720, (size.Y - 22) / 475), 0.42, 1)
    end

    local function WatchCamera()
        if cameraConnection then cameraConnection:Disconnect() end
        local camera = workspace.CurrentCamera
        if camera then
            cameraConnection = camera:GetPropertyChangedSignal("ViewportSize"):Connect(UpdateScale)
        end
        UpdateScale()
    end

    WatchCamera()
    Connect(workspace:GetPropertyChangedSignal("CurrentCamera"), WatchCamera)

    --====================================================
    -- TOP BAR / WATERMARK / PERFORMANCE
    --====================================================

    local Topbar = Create("Frame", {
        Size = UDim2.new(1, 0, 0, 46),
        BorderSizePixel = 0
    }, Main)
    BindBackground(Topbar, "Background")
    Round(Topbar, 16) -- Rounded header blends into the rounded outer shell.

    -- Brand mark: use the generated image after uploading it as a Roblox
    -- image asset. Until then, the built-in P monogram is shown.
    local LogoImage = Create("ImageLabel", {
        Name = "BrandLogo",
        Position = UDim2.fromOffset(12, 7),
        Size = UDim2.fromOffset(32, 32),
        BackgroundTransparency = 1,
        Image = config.LogoImage or "",
        ScaleType = Enum.ScaleType.Fit,
        Visible = type(config.LogoImage) == "string" and config.LogoImage ~= ""
    }, Topbar)

    local LogoFallback = Create("Frame", {
        Name = "BrandLogoFallback",
        Position = UDim2.fromOffset(12, 7),
        Size = UDim2.fromOffset(32, 32),
        BackgroundColor3 = Theme.AccentDark,
        BorderSizePixel = 0,
        Visible = not LogoImage.Visible
    }, Topbar)
    Round(LogoFallback, 9)
    local logoGradient = Create("UIGradient", {
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Theme.Accent),
            ColorSequenceKeypoint.new(1, Theme.AccentDark)
        }),
        Rotation = 35
    }, LogoFallback)
    local logoStroke = Create("UIStroke", {
        Color = Theme.Border,
        Transparency = 0.15,
        Thickness = 1
    }, LogoFallback)
    BindStroke(logoStroke)

    local LogoLetter = Create("TextLabel", {
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Text = "P",
        TextColor3 = Color3.new(1, 1, 1),
        TextSize = 22,
        Font = Enum.Font.GothamBlack
    }, LogoFallback)

    OnTheme(function()
        logoGradient.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Theme.Accent),
            ColorSequenceKeypoint.new(1, Theme.AccentDark)
        })
    end)

    function Window:SetLogo(assetId)
        if type(assetId) ~= "string" then return false end
        LogoImage.Image = assetId
        local useImage = assetId ~= ""
        LogoImage.Visible = useImage
        LogoFallback.Visible = not useImage
        return true
    end

    local Title = Create("TextLabel", {
        Position = UDim2.fromOffset(53, 0),
        Size = UDim2.fromOffset(158, 46),
        BackgroundTransparency = 1,
        Text = config.Name or "Phanthom Hub",
        TextColor3 = Theme.Text,
        TextSize = 16,
        Font = FONT,
        TextXAlignment = Enum.TextXAlignment.Left
    }, Topbar)
    BindColor(Title, "TextColor3", "Text")

    local Version = Create("TextLabel", {
        Position = UDim2.fromOffset(211, 0),
        Size = UDim2.fromOffset(48, 46),
        BackgroundTransparency = 1,
        Text = "V2.1",
        TextColor3 = Theme.Accent,
        TextSize = 10,
        Font = FONT
    }, Topbar)
    BindColor(Version, "TextColor3", "Accent")

    local Watermark = Create("TextLabel", {
        Position = UDim2.new(1, -280, 0, 0),
        Size = UDim2.fromOffset(205, 46),
        BackgroundTransparency = 1,
        Text = "PHANTHOM  |  FPS --  |  PING --",
        TextColor3 = Theme.Muted,
        TextSize = 9,
        Font = FONT,
        TextXAlignment = Enum.TextXAlignment.Right
    }, Topbar)
    BindColor(Watermark, "TextColor3", "Muted")

    local frames = 0
    local lastUpdate = os.clock()

    Connect(RunService.RenderStepped, function()
        frames += 1
        local now = os.clock()
        if now - lastUpdate >= 0.5 then
            local fps = math.floor(frames / (now - lastUpdate) + 0.5)
            frames = 0
            lastUpdate = now

            local pingText = "--"
            pcall(function()
                local dataPing = Stats:FindFirstChild("Data Ping", true)
                if dataPing then
                    local raw = dataPing:GetValueString()
                    local number = tonumber(tostring(raw):match("[%d%.]+"))
                    if number then pingText = tostring(math.floor(number + 0.5)) .. "ms" end
                end
            end)

            Watermark.Text = string.format("PHANTHOM  |  FPS %d  |  PING %s", fps, pingText)
        end
    end)

    --====================================================
    -- SIDEBAR / NAVIGATION
    --====================================================

    local Sidebar = Create("Frame", {
        Position = UDim2.fromOffset(0, 46),
        Size = UDim2.new(0, 155, 1, -46),
        BorderSizePixel = 0,
        ClipsDescendants = true
    }, Main)
    BindBackground(Sidebar, "Background")
    Round(Sidebar, 16) -- Same shell colour prevents visible seams.

    local NavTitle = Create("TextLabel", {
        Position = UDim2.fromOffset(14, 10),
        Size = UDim2.new(1, -20, 0, 23),
        BackgroundTransparency = 1,
        Text = "NAVIGATION",
        TextColor3 = Theme.Muted,
        TextSize = 10,
        Font = FONT,
        TextXAlignment = Enum.TextXAlignment.Left
    }, Sidebar)
    BindColor(NavTitle, "TextColor3", "Muted")

    local TabHolder = Create("ScrollingFrame", {
        Position = UDim2.fromOffset(8, 40),
        Size = UDim2.new(1, -16, 1, -48),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 2,
        ScrollBarImageColor3 = Theme.Accent,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y
    }, Sidebar)

    Create("UIListLayout", {
        Padding = UDim.new(0, 5),
        SortOrder = Enum.SortOrder.LayoutOrder
    }, TabHolder)

    --====================================================
    -- CONTENT / SEARCH
    --====================================================

    local Content = Create("Frame", {
        Position = UDim2.fromOffset(166, 55),
        Size = UDim2.new(1, -178, 1, -66),
        BackgroundTransparency = 1
    }, Main)

    local Search = Create("TextBox", {
        Size = UDim2.new(1, 0, 0, 32),
        BackgroundColor3 = Theme.Element,
        TextColor3 = Theme.Text,
        PlaceholderColor3 = Theme.Muted,
        PlaceholderText = "Search all tabs...",
        Text = "",
        TextSize = 11,
        Font = BODY,
        ClearTextOnFocus = false,
        TextXAlignment = Enum.TextXAlignment.Left
    }, Content)
    BindBackground(Search, "Element")
    BindColor(Search, "TextColor3", "Text")
    BindColor(Search, "PlaceholderColor3", "Muted")
    Round(Search, 10)
    Create("UIPadding", {
        PaddingLeft = UDim.new(0, 11),
        PaddingRight = UDim.new(0, 8)
    }, Search)

    local PageHolder = Create("Frame", {
        Position = UDim2.fromOffset(0, 41),
        Size = UDim2.new(1, 0, 1, -41),
        BackgroundTransparency = 1
    }, Content)

    local Pages = {}
    local CurrentPage

    local function ApplySearch(query)
        query = string.lower(tostring(query or ""))

        -- Search every registered tab, not just the currently visible one.
        for _, pageData in ipairs(Pages) do
            local pageMatch = query ~= "" and string.find(
                string.lower(pageData.Name), query, 1, true
            ) ~= nil

            local pageMatches = 0

            for _, section in ipairs(pageData.Sections) do
                local sectionMatch = query == "" or pageMatch or string.find(
                    string.lower(section.Name), query, 1, true
                ) ~= nil

                local matches = 0
                for _, item in ipairs(section.Items) do
                    local itemMatch = query == "" or pageMatch or sectionMatch or string.find(
                        string.lower(item.Name), query, 1, true
                    ) ~= nil

                    item.Object.Visible = itemMatch
                    if itemMatch then
                        matches += 1
                        pageMatches += 1
                    end
                end

                section.Card.Visible = query == "" or pageMatch or sectionMatch or matches > 0

                if query ~= "" and section.Card.Visible then
                    section.Body.Visible = true
                    section.Collapsed = false
                    section.Arrow.Rotation = 180
                elseif query == "" then
                    section.Body.Visible = not section.Collapsed
                    section.Arrow.Rotation = section.Collapsed and 0 or 180
                end
            end

            if pageData.MatchBadge then
                pageData.MatchBadge.Text = tostring(pageMatches)
                pageData.MatchBadge.Visible = query ~= "" and pageMatches > 0
            end
        end
    end

    Connect(Search:GetPropertyChangedSignal("Text"), function()
        ApplySearch(Search.Text)
    end)

    --====================================================
    -- NOTIFICATIONS
    --====================================================

    local Notifications = Create("Frame", {
        Position = UDim2.new(1, -290, 1, -15),
        AnchorPoint = Vector2.new(0, 1),
        Size = UDim2.fromOffset(270, 310),
        BackgroundTransparency = 1
    }, Screen)

    Create("UIListLayout", {
        Padding = UDim.new(0, 8),
        HorizontalAlignment = Enum.HorizontalAlignment.Right,
        VerticalAlignment = Enum.VerticalAlignment.Bottom,
        SortOrder = Enum.SortOrder.LayoutOrder
    }, Notifications)

    local notificationIndex = 0

    function Window:Notify(options)
        options = options or {}
        notificationIndex += 1
        local duration = math.max(0.5, options.Duration or 4)

        local Toast = Create("Frame", {
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundColor3 = Theme.Card,
            LayoutOrder = -notificationIndex
        }, Notifications)
        BindBackground(Toast, "Card")
        Round(Toast, 12)
        local stroke = Create("UIStroke", {Thickness = 1}, Toast)
        BindStroke(stroke)

        Create("UIPadding", {
            PaddingTop = UDim.new(0, 9),
            PaddingBottom = UDim.new(0, 9),
            PaddingLeft = UDim.new(0, 11),
            PaddingRight = UDim.new(0, 11)
        }, Toast)
        Create("UIListLayout", {Padding = UDim.new(0, 4)}, Toast)

        local Heading = Create("TextLabel", {
            Size = UDim2.new(1, 0, 0, 20),
            BackgroundTransparency = 1,
            Text = options.Title or "Phanthom Hub",
            TextColor3 = Theme.Accent,
            TextSize = 13,
            Font = FONT,
            TextXAlignment = Enum.TextXAlignment.Left
        }, Toast)
        BindColor(Heading, "TextColor3", "Accent")

        local Description = Create("TextLabel", {
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            Text = options.Content or "Notification",
            TextColor3 = Theme.Text,
            TextSize = 11,
            Font = BODY,
            TextWrapped = true,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextYAlignment = Enum.TextYAlignment.Top
        }, Toast)
        BindColor(Description, "TextColor3", "Text")

        local Track = Create("Frame", {
            Size = UDim2.new(1, 0, 0, 3),
            BorderSizePixel = 0
        }, Toast)
        BindBackground(Track, "Element")
        Round(Track, 6)
        local Fill = Create("Frame", {
            Size = UDim2.fromScale(1, 1),
            BorderSizePixel = 0
        }, Track)
        BindBackground(Fill, "Accent")
        Round(Fill, 6)

        Bounce(Toast)
        Animate(Fill, {Size = UDim2.new(0, 0, 1, 0)}, duration, Enum.EasingStyle.Linear)

        task.delay(duration, function()
            if Toast.Parent then
                Animate(Toast, {BackgroundTransparency = 1}, 0.2)
                Animate(stroke, {Transparency = 1}, 0.2)
                Animate(Heading, {TextTransparency = 1}, 0.2)
                Animate(Description, {TextTransparency = 1}, 0.2)
                task.wait(0.25)
                if Toast.Parent then Toast:Destroy() end
            end
        end)
        return Toast
    end

    --====================================================
    -- BUILT-IN VECTOR ICONS / CHEVRONS
    -- These use ordinary Roblox Frames instead of Unicode glyphs,
    -- avoiding missing-font square symbols on different devices.
    --====================================================

    local function CreateTabIcon(parent, tabName)
        local canvas = Create("Frame", {
            Position = UDim2.fromOffset(13, 8),
            Size = UDim2.fromOffset(20, 20),
            BackgroundTransparency = 1
        }, parent)

        local parts = {}

        local function Part(width, height, x, y, rotation, radius)
            local part = Create("Frame", {
                Size = UDim2.fromOffset(width, height),
                Position = UDim2.fromOffset(x, y),
                Rotation = rotation or 0,
                BackgroundColor3 = Theme.Muted,
                BorderSizePixel = 0
            }, canvas)
            Round(part, radius or 2)
            BindColor(part, "BackgroundColor3", "Muted")
            table.insert(parts, part)
            return part
        end

        local key = string.lower(tabName)

        if key == "home" then
            -- Roof, walls and door.
            Part(2, 9, 5, 3, -45)
            Part(2, 9, 13, 3, 45)
            Part(2, 9, 5, 10, 0)
            Part(2, 9, 13, 10, 0)
            Part(10, 2, 10, 18, 0)
            Part(4, 7, 10, 13, 0, 1)
        elseif key == "components" then
            Part(7, 7, 2, 2, 0, 2)
            Part(7, 7, 11, 2, 0, 2)
            Part(7, 7, 2, 11, 0, 2)
            Part(7, 7, 11, 11, 0, 2)
        elseif key == "inputs" then
            Part(2, 14, 3, 3, 0)
            Part(2, 14, 16, 3, 0)
            Part(13, 2, 3, 3, 0)
            Part(13, 2, 3, 17, 0)
            Part(7, 2, 7, 8, 0)
            Part(7, 2, 7, 13, 0)
        elseif key == "appearance" then
            Part(14, 14, 3, 3, 0, 7)
            Part(8, 8, 6, 6, 0, 4)
            Part(3, 3, 15, 1, 0, 2)
        elseif key == "settings" then
            Part(3, 7, 9, 0, 0, 2)
            Part(3, 7, 9, 13, 0, 2)
            Part(7, 3, 0, 9, 0, 2)
            Part(7, 3, 13, 9, 0, 2)
            Part(7, 7, 7, 7, 0, 4)
        else
            Part(5, 5, 3, 3, 0, 2)
            Part(5, 5, 11, 3, 0, 2)
            Part(5, 5, 3, 11, 0, 2)
            Part(5, 5, 11, 11, 0, 2)
        end

        return canvas, parts
    end

    local function CreateChevron(parent, position, role)
        local root = Create("Frame", {
            Position = position,
            Size = UDim2.fromOffset(16, 16),
            BackgroundTransparency = 1
        }, parent)

        local left = Create("Frame", {
            Size = UDim2.fromOffset(7, 2),
            Position = UDim2.fromOffset(2, 7),
            Rotation = 45,
            BackgroundColor3 = Theme[role or "Muted"],
            BorderSizePixel = 0
        }, root)
        Round(left, 2)
        BindColor(left, "BackgroundColor3", role or "Muted")

        local right = Create("Frame", {
            Size = UDim2.fromOffset(7, 2),
            Position = UDim2.fromOffset(7, 7),
            Rotation = -45,
            BackgroundColor3 = Theme[role or "Muted"],
            BorderSizePixel = 0
        }, root)
        Round(right, 2)
        BindColor(right, "BackgroundColor3", role or "Muted")

        return root
    end

    --====================================================
    -- TAB / SECTION / CONTROLS
    --====================================================

    function Window:CreateTab(name, icon)
        if type(name) == "table" then
            icon = name.Icon or icon
            name = name.Name
        end
        assert(type(name) == "string" and name ~= "", "CreateTab needs a tab name")
        local Tab = {}
        local PageButton = Create("TextButton", {
            Size = UDim2.new(1, 0, 0, 36),
            BackgroundTransparency = 1,
            Text = "",
            AutoButtonColor = false
        }, TabHolder)
        PageButton.BackgroundColor3 = Theme.Hover
        PageButton.BackgroundTransparency = 1
        Round(PageButton, 9)

        local Indicator = Create("Frame", {
            Size = UDim2.fromOffset(3, 19),
            Position = UDim2.new(0, 5, 0.5, -9),
            BorderSizePixel = 0,
            Visible = false
        }, PageButton)
        BindBackground(Indicator, "Accent")
        Round(Indicator, 5)

        local Icon, IconParts = CreateTabIcon(PageButton, icon or name)

        local TabText = Create("TextLabel", {
            Position = UDim2.fromOffset(40, 0),
            Size = UDim2.new(1, -68, 1, 0),
            BackgroundTransparency = 1,
            Text = name,
            TextColor3 = Theme.Muted,
            TextSize = 12,
            Font = FONT,
            TextXAlignment = Enum.TextXAlignment.Left
        }, PageButton)
        BindColor(TabText, "TextColor3", "Muted")

        local MatchBadge = Create("TextLabel", {
            Position = UDim2.new(1, -27, 0.5, -8),
            Size = UDim2.fromOffset(20, 16),
            BackgroundTransparency = 1,
            Text = "",
            TextColor3 = Theme.Accent,
            TextSize = 9,
            Font = FONT,
            TextXAlignment = Enum.TextXAlignment.Right,
            Visible = false
        }, PageButton)
        BindColor(MatchBadge, "TextColor3", "Accent")

        local Page = Create("ScrollingFrame", {
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ScrollBarThickness = 3,
            ScrollBarImageColor3 = Theme.Accent,
            CanvasSize = UDim2.new(0, 0, 0, 0),
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            Visible = false
        }, PageHolder)

        Create("UIPadding", {
            PaddingTop = UDim.new(0, 5),
            PaddingLeft = UDim.new(0, 5),
            PaddingRight = UDim.new(0, 8),
            PaddingBottom = UDim.new(0, 10)
        }, Page)

        Create("UIListLayout", {
            Padding = UDim.new(0, 10),
            SortOrder = Enum.SortOrder.LayoutOrder
        }, Page)

        local pageData = {
            Name = name,
            Page = Page,
            Button = PageButton,
            Indicator = Indicator,
            Text = TabText,
            MatchBadge = MatchBadge,
            Icon = Icon,
            IconParts = IconParts,
            Sections = {}
        }
        table.insert(Pages, pageData)

        local function Select()
            for _, data in ipairs(Pages) do
                data.Page.Visible = false
                data.Indicator.Visible = false
                data.Button.BackgroundTransparency = 1
                data.Text.TextColor3 = Theme.Muted
                for _, part in ipairs(data.IconParts) do
                    part.BackgroundColor3 = Theme.Muted
                end
            end
            Page.Visible = true
            CurrentPage = Page
            Page.CanvasPosition = Vector2.new(0, 0)
            -- Keep the search query when changing tabs; ApplySearch filters every tab.
            Indicator.Visible = true
            TabText.TextColor3 = Theme.Text
            for _, part in ipairs(IconParts) do
                part.BackgroundColor3 = Theme.Accent
            end
            PageButton.BackgroundColor3 = Theme.Hover
            PageButton.BackgroundTransparency = Theme.Alpha.Hover or 0
        end

        OnTheme(function()
            Page.ScrollBarImageColor3 = Theme.Accent
            PageButton.BackgroundColor3 = Theme.Hover
            if CurrentPage == Page then
                PageButton.BackgroundTransparency = Theme.Alpha.Hover or 0
                for _, part in ipairs(IconParts) do
                    part.BackgroundColor3 = Theme.Accent
                end
                TabText.TextColor3 = Theme.Text
            else
                PageButton.BackgroundTransparency = 1
                for _, part in ipairs(IconParts) do
                    part.BackgroundColor3 = Theme.Muted
                end
                TabText.TextColor3 = Theme.Muted
            end
        end)

        pageData.Select = Select

        PageButton.Activated:Connect(function()
            Select()
            Bounce(PageButton)
        end)

        if #Pages == 1 then Select() end

        -- A polished hero banner for dashboard/home tabs.
        function Tab:CreateHero(options)
            options = options or {}

            local hero = Create("Frame", {
                Name = "DashboardHero",
                Size = UDim2.new(1, 0, 0, 132),
                BorderSizePixel = 0,
                ClipsDescendants = true
            }, Page)
            BindBackground(hero, "AccentDark")
            Round(hero, 14)

            local gradient = Create("UIGradient", {
                Color = ColorSequence.new({
                    ColorSequenceKeypoint.new(0, Theme.AccentDark),
                    ColorSequenceKeypoint.new(1, Theme.Accent)
                }),
                Rotation = 12
            }, hero)

            OnTheme(function()
                gradient.Color = ColorSequence.new({
                    ColorSequenceKeypoint.new(0, Theme.AccentDark),
                    ColorSequenceKeypoint.new(1, Theme.Accent)
                })
            end)

            local heroStroke = Create("UIStroke", {
                Thickness = 1,
                Transparency = 0.35
            }, hero)
            BindStroke(heroStroke)

            local overline = Create("TextLabel", {
                Position = UDim2.fromOffset(16, 13),
                Size = UDim2.new(1, -32, 0, 17),
                BackgroundTransparency = 1,
                Text = string.upper(options.Badge or "PHANTHOM HUB  •  UI LIBRARY"),
                TextColor3 = Color3.fromRGB(238, 222, 255),
                TextSize = 9,
                Font = FONT,
                TextXAlignment = Enum.TextXAlignment.Left
            }, hero)

            local title = Create("TextLabel", {
                Position = UDim2.fromOffset(16, 35),
                Size = UDim2.new(1, -32, 0, 32),
                BackgroundTransparency = 1,
                Text = options.Title or "Make it yours.",
                TextColor3 = Color3.new(1, 1, 1),
                TextSize = 22,
                Font = Enum.Font.GothamBold,
                TextXAlignment = Enum.TextXAlignment.Left
            }, hero)

            local subtitle = Create("TextLabel", {
                Position = UDim2.fromOffset(17, 72),
                Size = UDim2.new(1, -34, 0, 42),
                BackgroundTransparency = 1,
                Text = options.Description or "A clean, modular interface built around your own Luau callbacks.",
                TextColor3 = Color3.fromRGB(239, 230, 250),
                TextSize = 11,
                Font = BODY,
                TextWrapped = true,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextYAlignment = Enum.TextYAlignment.Top
            }, hero)

            local api = {}
            function api:SetTitle(value)
                title.Text = tostring(value)
            end
            function api:SetDescription(value)
                subtitle.Text = tostring(value)
            end
            function api:SetBadge(value)
                overline.Text = string.upper(tostring(value))
            end
            return api
        end

        -- Compact stat tiles for the dashboard.
        function Tab:CreateStatRow(entries)
            entries = entries or {}
            assert(type(entries) == "table", "CreateStatRow expects a table")

            local count = math.clamp(#entries, 1, 4)
            local row = Create("Frame", {
                Name = "DashboardStats",
                Size = UDim2.new(1, 0, 0, 66),
                BackgroundTransparency = 1
            }, Page)

            local layout = Create("UIListLayout", {
                FillDirection = Enum.FillDirection.Horizontal,
                HorizontalAlignment = Enum.HorizontalAlignment.Left,
                Padding = UDim.new(0, 8),
                SortOrder = Enum.SortOrder.LayoutOrder
            }, row)

            local values = {}

            for i = 1, count do
                local entry = entries[i] or {}
                local tile = Create("Frame", {
                    Size = UDim2.new(1 / count, -8, 1, 0),
                    BorderSizePixel = 0
                }, row)
                BindBackground(tile, "Card")
                Round(tile, 9)

                local tileStroke = Create("UIStroke", {Thickness = 1}, tile)
                BindStroke(tileStroke)

                local value = Create("TextLabel", {
                    Position = UDim2.fromOffset(10, 8),
                    Size = UDim2.new(1, -18, 0, 25),
                    BackgroundTransparency = 1,
                    Text = tostring(entry.Value or "--"),
                    TextColor3 = Theme.Accent,
                    TextSize = 16,
                    Font = FONT,
                    TextXAlignment = Enum.TextXAlignment.Left
                }, tile)
                BindColor(value, "TextColor3", "Accent")

                local label = Create("TextLabel", {
                    Position = UDim2.fromOffset(10, 35),
                    Size = UDim2.new(1, -18, 0, 18),
                    BackgroundTransparency = 1,
                    Text = tostring(entry.Name or "STAT"),
                    TextColor3 = Theme.Muted,
                    TextSize = 9,
                    Font = FONT,
                    TextXAlignment = Enum.TextXAlignment.Left
                }, tile)
                BindColor(label, "TextColor3", "Muted")

                values[i] = value
            end

            local api = {}
            function api:SetValue(index, newValue)
                if values[index] then
                    values[index].Text = tostring(newValue)
                end
            end
            return api
        end

        function Tab:CreateSection(sectionName)
            if type(sectionName) == "table" then
                sectionName = sectionName.Name
            end
            assert(type(sectionName) == "string" and sectionName ~= "", "CreateSection needs a section name")
            local Section = {}
            local Card = Create("Frame", {
                Size = UDim2.new(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                BorderSizePixel = 0,
                ClipsDescendants = false
            }, Page)
            BindBackground(Card, "Card")
            Round(Card, 12)
            local cardStroke = Create("UIStroke", {Thickness = 1}, Card)
            BindStroke(cardStroke)

            Create("UIListLayout", {
                Padding = UDim.new(0, 4),
                SortOrder = Enum.SortOrder.LayoutOrder
            }, Card)

            local Header = Create("TextButton", {
                Size = UDim2.new(1, 0, 0, 34),
                BackgroundTransparency = 1,
                Text = "",
                AutoButtonColor = false
            }, Card)

            local HeaderName = Create("TextLabel", {
                Position = UDim2.fromOffset(12, 0),
                Size = UDim2.new(1, -50, 1, 0),
                BackgroundTransparency = 1,
                Text = string.upper(sectionName),
                TextColor3 = Theme.Accent,
                TextSize = 11,
                Font = FONT,
                TextXAlignment = Enum.TextXAlignment.Left
            }, Header)
            BindColor(HeaderName, "TextColor3", "Accent")

            local Arrow = CreateChevron(
                Header,
                UDim2.new(1, -34, 0.5, -8),
                "Muted"
            )

            local Body = Create("Frame", {
                Size = UDim2.new(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1
            }, Card)
            Create("UIPadding", {
                PaddingLeft = UDim.new(0, 11),
                PaddingRight = UDim.new(0, 11),
                PaddingBottom = UDim.new(0, 11),
                PaddingTop = UDim.new(0, 2)
            }, Body)
            Create("UIListLayout", {
                Padding = UDim.new(0, 7),
                SortOrder = Enum.SortOrder.LayoutOrder
            }, Body)

            local sectionData = {
                Name = sectionName,
                Card = Card,
                Body = Body,
                Arrow = Arrow,
                Items = {},
                Collapsed = false
            }
            table.insert(pageData.Sections, sectionData)

            local function Register(object, controlName)
                table.insert(sectionData.Items, {
                    Object = object,
                    Name = string.lower(tostring(controlName or ""))
                })
            end

            Header.Activated:Connect(function()
                sectionData.Collapsed = not sectionData.Collapsed
                Body.Visible = not sectionData.Collapsed
                Arrow.Rotation = sectionData.Collapsed and 0 or 180
                Bounce(Header)
            end)

            -- LABEL
            function Section:CreateLabel(text)
                local object = Create("TextLabel", {
                    Size = UDim2.new(1, 0, 0, 25),
                    BackgroundTransparency = 1,
                    Text = tostring(text or "Label"),
                    TextColor3 = Theme.Text,
                    TextSize = 12,
                    Font = BODY,
                    TextXAlignment = Enum.TextXAlignment.Left
                }, Body)
                BindColor(object, "TextColor3", "Text")
                Register(object, text)
                local api = {}
                function api:SetText(value) object.Text = tostring(value) end
                return api
            end

            -- PARAGRAPH
            function Section:CreateParagraph(options)
                options = options or {}
                local root = Create("Frame", {
                    Size = UDim2.new(1, 0, 0, 0),
                    AutomaticSize = Enum.AutomaticSize.Y,
                    BackgroundTransparency = 1
                }, Body)
                Create("UIListLayout", {Padding = UDim.new(0, 3)}, root)
                local heading = Create("TextLabel", {
                    Size = UDim2.new(1, 0, 0, 21),
                    BackgroundTransparency = 1,
                    Text = options.Title or "Information",
                    TextColor3 = Theme.Text,
                    TextSize = 12,
                    Font = FONT,
                    TextXAlignment = Enum.TextXAlignment.Left
                }, root)
                BindColor(heading, "TextColor3", "Text")
                local description = Create("TextLabel", {
                    Size = UDim2.new(1, 0, 0, 0),
                    AutomaticSize = Enum.AutomaticSize.Y,
                    BackgroundTransparency = 1,
                    Text = options.Content or "",
                    TextColor3 = Theme.Muted,
                    TextSize = 11,
                    Font = BODY,
                    TextWrapped = true,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    TextYAlignment = Enum.TextYAlignment.Top
                }, root)
                BindColor(description, "TextColor3", "Muted")
                Register(root, options.Title or "Paragraph")
                local api = {}
                function api:SetContent(value) description.Text = tostring(value) end
                return api
            end

            -- DIVIDER
            function Section:CreateDivider()
                local divider = Create("Frame", {
                    Size = UDim2.new(1, 0, 0, 1),
                    BorderSizePixel = 0
                }, Body)
                BindBackground(divider, "Border")
                Register(divider, "divider")
                return divider
            end

            -- BUTTON
            function Section:CreateButton(options)
                options = options or {}
                local button = Create("TextButton", {
                    Size = UDim2.new(1, 0, 0, 35),
                    BackgroundColor3 = Theme.Element,
                    Text = options.Name or "Button",
                    TextColor3 = Theme.Text,
                    TextSize = 12,
                    Font = FONT,
                    AutoButtonColor = false
                }, Body)
                BindBackground(button, "Element")
                BindColor(button, "TextColor3", "Text")
                Round(button, 9)
                local stroke = Create("UIStroke", {Thickness = 1}, button)
                BindStroke(stroke)
                button.MouseEnter:Connect(function()
                    button.BackgroundColor3 = Theme.Hover
                end)
                button.MouseLeave:Connect(function()
                    button.BackgroundColor3 = Theme.Element
                end)
                OnTheme(function()
                    button.BackgroundColor3 = Theme.Element
                end)
                button.Activated:Connect(function()
                    Bounce(button)
                    Dispatch(options)
                end)
                Register(button, options.Name or "Button")
                local api = {}
                function api:SetText(value) button.Text = tostring(value) end
                function api:SetCallback(fn)
                    if fn ~= nil and type(fn) ~= "function" then return false end
                    options.Callback = fn
                    return true
                end
                function api:SetAction(name)
                    if name ~= nil and type(name) ~= "string" then return false end
                    options.Action = name
                    return true
                end
                return api
            end

            -- TOGGLE
            function Section:CreateToggle(options)
                options = options or {}
                local enabled = options.Default == true
                local row = Create("Frame", {
                    Size = UDim2.new(1, 0, 0, 36),
                    BackgroundTransparency = 1
                }, Body)
                local name = Create("TextLabel", {
                    Size = UDim2.new(1, -60, 1, 0),
                    BackgroundTransparency = 1,
                    Text = options.Name or "Toggle",
                    TextColor3 = Theme.Text,
                    TextSize = 12,
                    Font = FONT,
                    TextXAlignment = Enum.TextXAlignment.Left
                }, row)
                BindColor(name, "TextColor3", "Text")
                local switch = Create("TextButton", {
                    Size = UDim2.fromOffset(36, 19),
                    Position = UDim2.new(1, -36, 0.5, -9),
                    Text = "",
                    AutoButtonColor = false
                }, row)
                BindBackground(switch, "Element")
                Round(switch, 20)
                local knob = Create("Frame", {
                    Size = UDim2.fromOffset(13, 13),
                    Position = UDim2.fromOffset(3, 3),
                    BorderSizePixel = 0
                }, switch)
                BindColor(knob, "BackgroundColor3", "Text")
                Round(knob, 20)

                local function render(animate)
                    local props = {
                        BackgroundColor3 = enabled and Theme.Accent or Theme.Element
                    }
                    if animate then Animate(switch, props) else switch.BackgroundColor3 = props.BackgroundColor3 end
                    local knobProps = {
                        Position = enabled and UDim2.new(1, -16, 0, 3) or UDim2.fromOffset(3, 3)
                    }
                    if animate then Animate(knob, knobProps, 0.18, Enum.EasingStyle.Back) else knob.Position = knobProps.Position end
                end
                local function set(value, callCallback)
                    enabled = value == true
                    render(true)
                    if callCallback then Dispatch(options, enabled) end
                end
                switch.Activated:Connect(function()
                    set(not enabled, true)
                    Bounce(switch)
                end)
                OnTheme(function() render(false) end)
                render(false)
                local api = {}
                function api:Set(value) set(value, true) end
                function api:Get() return enabled end
                function api:SetCallback(fn)
                    if fn ~= nil and type(fn) ~= "function" then return false end
                    options.Callback = fn
                    return true
                end
                function api:SetAction(name)
                    if name ~= nil and type(name) ~= "string" then return false end
                    options.Action = name
                    return true
                end
                Register(row, options.Name or "Toggle")
                if options.Flag then Window.Flags[options.Flag] = api end
                return api
            end

            -- SLIDER
            function Section:CreateSlider(options)
                options = options or {}
                local minimum = options.Min or 0
                local maximum = options.Max or 100
                local increment = options.Increment or 1
                assert(maximum > minimum, "Slider Max must exceed Min")
                assert(increment > 0, "Slider increment must be positive")
                local value = math.clamp(options.Default or minimum, minimum, maximum)
                local row = Create("Frame", {
                    Size = UDim2.new(1, 0, 0, 63),
                    BackgroundTransparency = 1
                }, Body)
                local name = Create("TextLabel", {
                    Size = UDim2.new(0.7, 0, 0, 24),
                    BackgroundTransparency = 1,
                    Text = options.Name or "Slider",
                    TextColor3 = Theme.Text,
                    TextSize = 12,
                    Font = FONT,
                    TextXAlignment = Enum.TextXAlignment.Left
                }, row)
                BindColor(name, "TextColor3", "Text")
                local valueText = Create("TextLabel", {
                    Position = UDim2.new(0.7, 0, 0, 0),
                    Size = UDim2.new(0.3, 0, 0, 24),
                    BackgroundTransparency = 1,
                    Text = tostring(value),
                    TextColor3 = Theme.Accent,
                    TextSize = 12,
                    Font = FONT,
                    TextXAlignment = Enum.TextXAlignment.Right
                }, row)
                BindColor(valueText, "TextColor3", "Accent")
                local hitbox = Create("TextButton", {
                    Position = UDim2.fromOffset(0, 28),
                    Size = UDim2.new(1, 0, 0, 27),
                    Text = "",
                    BackgroundTransparency = 1,
                    AutoButtonColor = false
                }, row)
                local track = Create("Frame", {
                    Position = UDim2.fromOffset(0, 10),
                    Size = UDim2.new(1, 0, 0, 7),
                    BorderSizePixel = 0
                }, hitbox)
                BindBackground(track, "Element")
                Round(track, 10)
                local fill = Create("Frame", {
                    Size = UDim2.new(0, 0, 1, 0),
                    BorderSizePixel = 0
                }, track)
                BindBackground(fill, "Accent")
                Round(fill, 10)
                local dot = Create("Frame", {
                    Size = UDim2.fromOffset(14, 14),
                    Position = UDim2.new(0, -7, 0.5, -7),
                    BackgroundColor3 = Theme.Text,
                    BorderSizePixel = 0,
                    ZIndex = 5
                }, track)
                BindColor(dot, "BackgroundColor3", "Text")
                Round(dot, 20)

                local function set(newValue, callCallback)
                    local steps = math.floor((newValue - minimum) / increment + 0.5)
                    value = math.clamp(minimum + steps * increment, minimum, maximum)
                    local percent = (value - minimum) / (maximum - minimum)
                    fill.Size = UDim2.new(percent, 0, 1, 0)
                    dot.Position = UDim2.new(percent, -7, 0.5, -7)
                    valueText.Text = tostring(value)
                    if callCallback then Dispatch(options, value) end
                end
                local function updatePosition(x)
                    local width = track.AbsoluteSize.X
                    if width <= 0 then return end
                    local percent = math.clamp((x - track.AbsolutePosition.X) / width, 0, 1)
                    set(minimum + (maximum - minimum) * percent, true)
                end
                local mouseDragging = false
                local activeTouch = nil
                hitbox.InputBegan:Connect(function(input)
                    if input.UserInputType == Enum.UserInputType.MouseButton1 then
                        mouseDragging = true
                        updatePosition(input.Position.X)
                    elseif input.UserInputType == Enum.UserInputType.Touch then
                        activeTouch = input
                        updatePosition(input.Position.X)
                    end
                end)
                Connect(UIS.InputChanged, function(input)
                    if mouseDragging and input.UserInputType == Enum.UserInputType.MouseMovement then
                        updatePosition(input.Position.X)
                    end
                end)
                Connect(UIS.TouchMoved, function(input)
                    if activeTouch and input == activeTouch then
                        updatePosition(input.Position.X)
                    end
                end)
                Connect(UIS.InputEnded, function(input)
                    if input.UserInputType == Enum.UserInputType.MouseButton1 then mouseDragging = false end
                    if input == activeTouch then activeTouch = nil end
                end)
                local api = {}
                function api:Set(newValue) set(newValue, true) end
                function api:Get() return value end
                function api:SetCallback(fn)
                    if fn ~= nil and type(fn) ~= "function" then return false end
                    options.Callback = fn
                    return true
                end
                function api:SetAction(name)
                    if name ~= nil and type(name) ~= "string" then return false end
                    options.Action = name
                    return true
                end
                set(value, false)
                Register(row, options.Name or "Slider")
                if options.Flag then Window.Flags[options.Flag] = api end
                return api
            end

            -- DROPDOWN / MULTI SELECT
            function Section:CreateDropdown(options)
                options = options or {}
                local choices = options.Options or {}
                assert(#choices > 0, "Dropdown needs options")
                local multi = options.Multi == true
                local selected = multi and {} or (options.Default or choices[1])
                if multi and type(options.Default) == "table" then selected = table.clone(options.Default) end
                local open = false
                local widget = Create("Frame", {
                    Size = UDim2.new(1, 0, 0, 36),
                    AutomaticSize = Enum.AutomaticSize.Y,
                    BackgroundTransparency = 1
                }, Body)
                Create("UIListLayout", {Padding = UDim.new(0, 5)}, widget)
                local header = Create("TextButton", {
                    Size = UDim2.new(1, 0, 0, 36),
                    BackgroundColor3 = Theme.Element,
                    Text = "",
                    AutoButtonColor = false
                }, widget)
                BindBackground(header, "Element")
                Round(header, 9)
                local name = Create("TextLabel", {
                    Position = UDim2.fromOffset(10, 0),
                    Size = UDim2.new(0.55, 0, 1, 0),
                    BackgroundTransparency = 1,
                    Text = options.Name or "Dropdown",
                    TextColor3 = Theme.Text,
                    TextSize = 12,
                    Font = FONT,
                    TextXAlignment = Enum.TextXAlignment.Left
                }, header)
                BindColor(name, "TextColor3", "Text")
                local selectedText = Create("TextLabel", {
                    Position = UDim2.new(0.55, 0, 0, 0),
                    Size = UDim2.new(0.4, -25, 1, 0),
                    BackgroundTransparency = 1,
                    TextColor3 = Theme.Accent,
                    TextSize = 11,
                    Font = FONT,
                    TextXAlignment = Enum.TextXAlignment.Right
                }, header)
                BindColor(selectedText, "TextColor3", "Accent")
                local arrow = CreateChevron(
                    header,
                    UDim2.new(1, -24, 0.5, -8),
                    "Muted"
                )
                local holder = Create("Frame", {
                    Size = UDim2.new(1, 0, 0, 0),
                    AutomaticSize = Enum.AutomaticSize.Y,
                    Visible = false,
                    ClipsDescendants = true
                }, widget)
                BindBackground(holder, "Element")
                Round(holder, 9)
                Create("UIListLayout", {Padding = UDim.new(0, 3)}, holder)
                Create("UIPadding", {
                    PaddingTop = UDim.new(0, 5), PaddingBottom = UDim.new(0, 5),
                    PaddingLeft = UDim.new(0, 5), PaddingRight = UDim.new(0, 5)
                }, holder)
                local optionEntries = {}
                local function isSelected(value)
                    return multi and table.find(selected, value) ~= nil or (not multi and selected == value)
                end
                local function updateText()
                    if multi then
                        selectedText.Text = #selected == 0 and "None" or (#selected .. " selected")
                    else
                        selectedText.Text = tostring(selected)
                    end
                end
                local function updateOptions()
                    for _, entry in ipairs(optionEntries) do
                        if entry.Button.Parent then
                            entry.Button.TextColor3 = isSelected(entry.Value) and Theme.Accent or Theme.Muted
                        end
                    end
                end
                for _, choice in ipairs(choices) do
                    local option = Create("TextButton", {
                        Size = UDim2.new(1, 0, 0, 30),
                        BackgroundTransparency = 1,
                        Text = "   " .. tostring(choice),
                        TextColor3 = Theme.Muted,
                        TextSize = 11,
                        Font = FONT,
                        TextXAlignment = Enum.TextXAlignment.Left,
                        AutoButtonColor = false
                    }, holder)
                    Round(option, 6)
                    table.insert(optionEntries, {Button = option, Value = choice})
                    option.Activated:Connect(function()
                        if multi then
                            local index = table.find(selected, choice)
                            if index then table.remove(selected, index) else table.insert(selected, choice) end
                        else
                            selected = choice
                            open = false
                            holder.Visible = false
                            arrow.Rotation = 0
                        end
                        updateText()
                        updateOptions()
                        Dispatch(options, multi and table.clone(selected) or selected)
                    end)
                end
                updateText()
                updateOptions()
                OnTheme(updateOptions)
                header.Activated:Connect(function()
                    open = not open
                    holder.Visible = open
                    Animate(arrow, {Rotation = open and 180 or 0})
                    Bounce(header)
                end)
                local api = {}
                function api:Get() return multi and table.clone(selected) or selected end
                function api:SetCallback(fn)
                    if fn ~= nil and type(fn) ~= "function" then return false end
                    options.Callback = fn
                    return true
                end
                function api:SetAction(name)
                    if name ~= nil and type(name) ~= "string" then return false end
                    options.Action = name
                    return true
                end
                function api:Set(value)
                    if multi then
                        selected = {}
                        if type(value) == "table" then
                            for _, item in ipairs(value) do
                                if table.find(choices, item) then table.insert(selected, item) end
                            end
                        end
                    elseif table.find(choices, value) then
                        selected = value
                    else
                        return
                    end
                    updateText()
                    updateOptions()
                    Dispatch(options, multi and table.clone(selected) or selected)
                end
                Register(widget, options.Name or "Dropdown")
                if options.Flag then Window.Flags[options.Flag] = api end
                return api
            end

            -- TEXTBOX
            function Section:CreateTextbox(options)
                options = options or {}
                local row = Create("Frame", {
                    Size = UDim2.new(1, 0, 0, 62),
                    BackgroundTransparency = 1
                }, Body)
                local name = Create("TextLabel", {
                    Size = UDim2.new(1, 0, 0, 22),
                    BackgroundTransparency = 1,
                    Text = options.Name or "Textbox",
                    TextColor3 = Theme.Text,
                    TextSize = 12,
                    Font = FONT,
                    TextXAlignment = Enum.TextXAlignment.Left
                }, row)
                BindColor(name, "TextColor3", "Text")
                local input = Create("TextBox", {
                    Position = UDim2.fromOffset(0, 25),
                    Size = UDim2.new(1, 0, 0, 34),
                    BackgroundColor3 = Theme.Element,
                    Text = options.Default or "",
                    PlaceholderText = options.Placeholder or "Enter text...",
                    PlaceholderColor3 = Theme.Muted,
                    TextColor3 = Theme.Text,
                    TextSize = 11,
                    Font = BODY,
                    ClearTextOnFocus = false,
                    TextXAlignment = Enum.TextXAlignment.Left
                }, row)
                BindBackground(input, "Element")
                BindColor(input, "TextColor3", "Text")
                BindColor(input, "PlaceholderColor3", "Muted")
                Round(input, 9)
                Create("UIPadding", {
                    PaddingLeft = UDim.new(0, 9), PaddingRight = UDim.new(0, 9)
                }, input)
                input.FocusLost:Connect(function(enter)
                    Dispatch(options, input.Text, enter)
                end)
                local api = {}
                function api:Get() return input.Text end
                function api:Set(value) input.Text = tostring(value) end
                function api:SetCallback(fn)
                    if fn ~= nil and type(fn) ~= "function" then return false end
                    options.Callback = fn
                    return true
                end
                function api:SetAction(name)
                    if name ~= nil and type(name) ~= "string" then return false end
                    options.Action = name
                    return true
                end
                Register(row, options.Name or "Textbox")
                if options.Flag then Window.Flags[options.Flag] = api end
                return api
            end

            -- KEYBIND
            function Section:CreateKeybind(options)
                options = options or {}
                local key = options.Default or Enum.KeyCode.Unknown
                local listening = false
                local row = Create("Frame", {
                    Size = UDim2.new(1, 0, 0, 36),
                    BackgroundTransparency = 1
                }, Body)
                local name = Create("TextLabel", {
                    Size = UDim2.new(1, -95, 1, 0),
                    BackgroundTransparency = 1,
                    Text = options.Name or "Keybind",
                    TextColor3 = Theme.Text,
                    TextSize = 12,
                    Font = FONT,
                    TextXAlignment = Enum.TextXAlignment.Left
                }, row)
                BindColor(name, "TextColor3", "Text")
                local button = Create("TextButton", {
                    Size = UDim2.fromOffset(85, 29),
                    Position = UDim2.new(1, -85, 0.5, -14),
                    Text = key == Enum.KeyCode.Unknown and "None" or key.Name,
                    TextColor3 = Theme.Accent,
                    TextSize = 11,
                    Font = FONT,
                    AutoButtonColor = false
                }, row)
                BindBackground(button, "Element")
                BindColor(button, "TextColor3", "Accent")
                Round(button, 8)
                local entry = {Key = key, Listening = false, Button = button, Callback = options.Callback, Action = options.Action, OnChanged = options.OnChanged}
                local function setKey(newKey, callChanged)
                    if typeof(newKey) ~= "EnumItem" or newKey.EnumType ~= Enum.KeyCode then return end
                    entry.Key = newKey
                    entry.Listening = false
                    button.Text = newKey.Name
                    if callChanged then SafeCallback(entry.OnChanged, newKey) end
                end
                button.Activated:Connect(function()
                    entry.Listening = true
                    button.Text = "Press key..."
                    Bounce(button)
                end)
                table.insert(Keybinds, entry)
                local api = {}
                function api:Set(newKey) setKey(newKey, true) end
                function api:Get() return entry.Key end
                function api:SetCallback(fn)
                    if fn ~= nil and type(fn) ~= "function" then return false end
                    entry.Callback = fn
                    return true
                end
                function api:SetAction(name)
                    if name ~= nil and type(name) ~= "string" then return false end
                    entry.Action = name
                    return true
                end
                Register(row, options.Name or "Keybind")
                if options.Flag then Window.Flags[options.Flag] = api end
                return api
            end

            -- COLOR PICKER: HEX INPUT + PRESETS
            -- Uses the compact layout from v1.9 to avoid the RGB field overflow
            -- that could interrupt initialization on smaller screens.
            function Section:CreateColorPicker(options)
                options = options or {}
                local color = options.Default or Theme.Accent

                local row = Create("Frame", {
                    Size = UDim2.new(1, 0, 0, 70),
                    BackgroundTransparency = 1
                }, Body)

                local name = Create("TextLabel", {
                    Size = UDim2.new(1, 0, 0, 23),
                    BackgroundTransparency = 1,
                    Text = options.Name or "Custom Accent Color",
                    TextColor3 = Theme.Text,
                    TextSize = 12,
                    Font = FONT,
                    TextXAlignment = Enum.TextXAlignment.Left
                }, row)
                BindColor(name, "TextColor3", "Text")

                local preview = Create("Frame", {
                    Position = UDim2.fromOffset(0, 29),
                    Size = UDim2.fromOffset(36, 25),
                    BackgroundColor3 = color,
                    BorderSizePixel = 0
                }, row)
                Round(preview, 8)
                local previewStroke = Create("UIStroke", {
                    Color = Theme.Border,
                    Thickness = 1
                }, preview)
                BindStroke(previewStroke)

                local hex = Create("TextBox", {
                    Position = UDim2.fromOffset(44, 29),
                    Size = UDim2.fromOffset(105, 25),
                    BackgroundColor3 = Theme.Element,
                    Text = "#" .. color:ToHex(),
                    TextColor3 = Theme.Text,
                    PlaceholderText = "#RRGGBB",
                    PlaceholderColor3 = Theme.Muted,
                    TextSize = 10,
                    Font = FONT,
                    ClearTextOnFocus = false
                }, row)
                BindBackground(hex, "Element")
                BindColor(hex, "TextColor3", "Text")
                BindColor(hex, "PlaceholderColor3", "Muted")
                Round(hex, 7)

                local palette = Create("Frame", {
                    Position = UDim2.new(0, 157, 0, 29),
                    Size = UDim2.new(1, -157, 0, 25),
                    BackgroundTransparency = 1
                }, row)
                Create("UIListLayout", {
                    FillDirection = Enum.FillDirection.Horizontal,
                    Padding = UDim.new(0, 5)
                }, palette)

                local presets = {
                    Color3.fromRGB(160, 100, 255),
                    Color3.fromRGB(80, 160, 255),
                    Color3.fromRGB(255, 100, 185),
                    Color3.fromRGB(85, 220, 150),
                    Color3.fromRGB(255, 85, 105),
                    Color3.fromRGB(255, 155, 75)
                }

                local function setColor(newColor, callCallback)
                    if typeof(newColor) ~= "Color3" then return false end
                    color = newColor
                    preview.BackgroundColor3 = color
                    hex.Text = "#" .. color:ToHex()
                    if callCallback then Dispatch(options, color) end
                    return true
                end

                for _, preset in ipairs(presets) do
                    local swatch = Create("TextButton", {
                        Size = UDim2.fromOffset(22, 22),
                        BackgroundColor3 = preset,
                        Text = "",
                        AutoButtonColor = false
                    }, palette)
                    Round(swatch, 7)
                    swatch.Activated:Connect(function()
                        setColor(preset, true)
                        Bounce(swatch)
                    end)
                end

                hex.FocusLost:Connect(function()
                    local parsed = HexToColor(hex.Text)
                    if parsed then
                        setColor(parsed, true)
                    else
                        hex.Text = "#" .. color:ToHex()
                    end
                end)

                local api = {}
                function api:Get() return color end
                function api:GetHex() return "#" .. color:ToHex() end
                function api:GetRGB()
                    return math.floor(color.R * 255 + 0.5),
                        math.floor(color.G * 255 + 0.5),
                        math.floor(color.B * 255 + 0.5)
                end
                function api:Set(value) return setColor(value, true) end
                function api:SetHex(value)
                    local parsed = HexToColor(value)
                    if not parsed then return false end
                    return setColor(parsed, true)
                end
                function api:SetRGB(r, g, b)
                    r, g, b = tonumber(r), tonumber(g), tonumber(b)
                    if not r or not g or not b then return false end
                    return setColor(Color3.fromRGB(
                        math.clamp(math.floor(r + 0.5), 0, 255),
                        math.clamp(math.floor(g + 0.5), 0, 255),
                        math.clamp(math.floor(b + 0.5), 0, 255)
                    ), true)
                end
                function api:SetCallback(fn)
                    if fn ~= nil and type(fn) ~= "function" then return false end
                    options.Callback = fn
                    return true
                end
                function api:SetAction(actionName)
                    if actionName ~= nil and type(actionName) ~= "string" then return false end
                    options.Action = actionName
                    return true
                end

                Register(row, options.Name or "Custom Accent Color")
                if options.Flag then Window.Flags[options.Flag] = api end
                return api
            end

            -- PROGRESS BAR
            function Section:CreateProgress(options)
                options = options or {}
                local row = Create("Frame", {
                    Size = UDim2.new(1, 0, 0, 48),
                    BackgroundTransparency = 1
                }, Body)
                local name = Create("TextLabel", {
                    Size = UDim2.new(0.7, 0, 0, 20),
                    BackgroundTransparency = 1,
                    Text = options.Name or "Progress",
                    TextColor3 = Theme.Text,
                    TextSize = 12,
                    Font = FONT,
                    TextXAlignment = Enum.TextXAlignment.Left
                }, row)
                BindColor(name, "TextColor3", "Text")
                local valueText = Create("TextLabel", {
                    Position = UDim2.new(0.7, 0, 0, 0),
                    Size = UDim2.new(0.3, 0, 0, 20),
                    BackgroundTransparency = 1,
                    TextColor3 = Theme.Accent,
                    TextSize = 11,
                    Font = FONT,
                    TextXAlignment = Enum.TextXAlignment.Right
                }, row)
                BindColor(valueText, "TextColor3", "Accent")
                local track = Create("Frame", {
                    Position = UDim2.fromOffset(0, 27),
                    Size = UDim2.new(1, 0, 0, 6),
                    BorderSizePixel = 0
                }, row)
                BindBackground(track, "Element")
                Round(track, 10)
                local fill = Create("Frame", {
                    Size = UDim2.new(0, 0, 1, 0),
                    BorderSizePixel = 0
                }, track)
                BindBackground(fill, "Accent")
                Round(fill, 10)
                local api = {}
                function api:Set(number)
                    number = math.clamp(number, 0, 100)
                    Animate(fill, {Size = UDim2.new(number / 100, 0, 1, 0)})
                    valueText.Text = tostring(number) .. "%"
                end
                api:Set(options.Default or 0)
                Register(row, options.Name or "Progress")
                return api
            end

            -- Short aliases make custom tabs quicker to build.
            Section.AddLabel = Section.CreateLabel
            Section.AddParagraph = Section.CreateParagraph
            Section.AddDivider = Section.CreateDivider
            Section.AddButton = Section.CreateButton
            Section.AddToggle = Section.CreateToggle
            Section.AddSlider = Section.CreateSlider
            Section.AddDropdown = Section.CreateDropdown
            Section.CreateSelector = Section.CreateDropdown
            Section.AddSelector = Section.CreateDropdown
            function Section:CreateMultiSelector(options)
                options = table.clone(options or {})
                options.Multi = true
                return self:CreateDropdown(options)
            end
            Section.AddMultiSelector = Section.CreateMultiSelector
            Section.AddTextbox = Section.CreateTextbox
            Section.AddKeybind = Section.CreateKeybind
            Section.AddColorPicker = Section.CreateColorPicker
            Section.AddProgress = Section.CreateProgress

            return Section
        end

        Tab.AddSection = Tab.CreateSection
        return Tab
    end

    -- Short aliases and programmatic navigation.
    Window.AddTab = Window.CreateTab

    function Window:SelectTab(tabName)
        for _, data in ipairs(Pages) do
            if string.lower(data.Name) == string.lower(tostring(tabName)) then
                if data.Select then data.Select() end
                return true
            end
        end
        return false
    end

    function Window:GetVersion()
        return "2.1.0"
    end

    --====================================================
    -- SESSION CONFIGURATION
    --====================================================

    local function Copy(value)
        if type(value) ~= "table" then return value end
        local result = {}
        for key, item in pairs(value) do result[key] = Copy(item) end
        return result
    end

    function Window:SaveConfig(name)
        name = name or "Default"
        local values = {}
        for flag, object in pairs(Window.Flags) do
            values[flag] = Copy(object:Get())
        end
        Configurations[name] = values
        return true
    end

    function Window:LoadConfig(name)
        local values = Configurations[name]
        if not values then return false end
        for flag, value in pairs(values) do
            local object = Window.Flags[flag]
            if object then object:Set(Copy(value)) end
        end
        return true
    end

    function Window:GetConfigs()
        local names = {}
        for name in pairs(Configurations) do table.insert(names, name) end
        table.sort(names)
        return names
    end

    --====================================================
    -- VISIBILITY / TOGGLE KEY / DRAG
    --====================================================

    local Minimize = Create("TextButton", {
        Size = UDim2.fromOffset(28, 28),
        Position = UDim2.new(1, -67, 0.5, -14),
        BackgroundColor3 = Theme.Element,
        Text = "-",
        TextColor3 = Theme.Text,
        TextSize = 19,
        Font = FONT,
        AutoButtonColor = false
    }, Topbar)
    BindBackground(Minimize, "Element")
    BindColor(Minimize, "TextColor3", "Text")
    Round(Minimize, 8)

    local Close = Create("TextButton", {
        Size = UDim2.fromOffset(28, 28),
        Position = UDim2.new(1, -33, 0.5, -14),
        BackgroundColor3 = Color3.fromRGB(75, 35, 49),
        Text = "X",
        TextColor3 = Color3.fromRGB(255, 135, 155),
        TextSize = 19,
        Font = FONT,
        AutoButtonColor = false
    }, Topbar)
    Round(Close, 8)

    -- Treat devices with both a keyboard and mouse as desktop PCs,
    -- including touchscreen Windows laptops. Only touch-first devices
    -- receive the floating mobile launcher.
    local IsPC = UIS.KeyboardEnabled and UIS.MouseEnabled
    local IsMobile = UIS.TouchEnabled and not IsPC

    Window.DeviceType = IsPC and "PC" or (IsMobile and "Mobile" or "Other")
    Window.IsPC = function() return IsPC end
    Window.IsMobile = function() return IsMobile end

    local Reopen = Create("TextButton", {
        Size = UDim2.fromOffset(112, 38),
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(1, -76, 1, -118),
        BackgroundColor3 = Theme.AccentDark,
        Text = "Phanthom",
        TextColor3 = Color3.new(1, 1, 1),
        TextSize = 12,
        Font = FONT,
        -- Floating launcher is mobile-only. Desktop uses its configurable keybind.
        Visible = IsMobile,
        AutoButtonColor = false,
        ZIndex = 20
    }, Screen)
    BindBackground(Reopen, "AccentDark")
    Round(Reopen, 12)
    local reopenStroke = Create("UIStroke", {Thickness = 1}, Reopen)
    BindStroke(reopenStroke)

    local function SetVisible(value)
        Main.Visible = value
        Reopen.Visible = IsMobile
        Reopen.Text = "Phanthom"
    end

    function Window:Toggle()
        SetVisible(not Main.Visible)
    end

    -- The floating mobile-only button can be moved anywhere on screen.
    -- Desktop PCs do not receive this launcher; use the configurable menu key.
    -- A drag is distinguished from a tap so dragging does not toggle the menu.
    local reopenPointerDown = false
    local reopenInput = nil
    local reopenDragStart = nil
    local reopenStartCenter = nil
    local reopenMoved = false

    local function ClampReopenPosition(x, y)
        local camera = workspace.CurrentCamera
        if not camera then return end

        local viewport = camera.ViewportSize
        local halfW = Reopen.AbsoluteSize.X / 2
        local halfH = Reopen.AbsoluteSize.Y / 2

        x = math.clamp(x, halfW + 8, viewport.X - halfW - 8)
        y = math.clamp(y, halfH + 8, viewport.Y - halfH - 8)

        Reopen.Position = UDim2.fromOffset(x, y)
    end

    Reopen.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch
        or input.UserInputType == Enum.UserInputType.MouseButton1 then
            reopenPointerDown = true
            reopenInput = input
            reopenDragStart = input.Position
            reopenStartCenter = Vector2.new(
                Reopen.AbsolutePosition.X + Reopen.AbsoluteSize.X / 2,
                Reopen.AbsolutePosition.Y + Reopen.AbsoluteSize.Y / 2
            )
            reopenMoved = false
        end
    end)

    local function MoveReopen(input)
        if not reopenPointerDown then return end

        local delta = input.Position - reopenDragStart
        if delta.Magnitude > 6 then
            reopenMoved = true
            ClampReopenPosition(
                reopenStartCenter.X + delta.X,
                reopenStartCenter.Y + delta.Y
            )
        end
    end

    Connect(UIS.InputChanged, function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement
        and UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then
            MoveReopen(input)
        elseif input.UserInputType == Enum.UserInputType.Touch
        and input == reopenInput then
            MoveReopen(input)
        end
    end)

    Connect(UIS.TouchMoved, function(input)
        if input == reopenInput then
            MoveReopen(input)
        end
    end)

    Connect(UIS.InputEnded, function(input)
        local isMouseRelease = input.UserInputType == Enum.UserInputType.MouseButton1
            and reopenPointerDown
        local isTouchRelease = input == reopenInput

        if isMouseRelease or isTouchRelease then
            local wasMoved = reopenMoved
            reopenPointerDown = false
            reopenInput = nil

            -- Handle taps here instead of Activated so a drag never clicks.
            if not wasMoved then
                Bounce(Reopen)
                Window:Toggle()
            end
        end
    end)

    local dragging = false
    local dragInput
    local dragStart
    local startPosition

    Topbar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragInput = input
            dragStart = input.Position
            startPosition = Main.Position
        end
    end)

    Connect(UIS.InputChanged, function(input)
        if not dragging then return end
        if input.UserInputType == Enum.UserInputType.MouseMovement then
            local delta = input.Position - dragStart
            Main.Position = UDim2.new(startPosition.X.Scale, startPosition.X.Offset + delta.X,
                startPosition.Y.Scale, startPosition.Y.Offset + delta.Y)
        end
    end)

    Connect(UIS.TouchMoved, function(input)
        if dragging and input == dragInput then
            local delta = input.Position - dragStart
            Main.Position = UDim2.new(startPosition.X.Scale, startPosition.X.Offset + delta.X,
                startPosition.Y.Scale, startPosition.Y.Offset + delta.Y)
        end
    end)

    Connect(UIS.InputEnded, function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input == dragInput then
            dragging = false
            dragInput = nil
        end
    end)

    Minimize.Activated:Connect(function()
        Bounce(Minimize)
        SetVisible(false)
    end)

    Close.Activated:Connect(function()
        Window:Destroy()
    end)

    -- One central keyboard dispatcher handles the close key and all keybinds.
    Connect(UIS.InputBegan, function(input, processed)
        if input.UserInputType ~= Enum.UserInputType.Keyboard then return end

        -- Key capture takes priority so the selected key is not treated as a shortcut.
        for _, binding in ipairs(Keybinds) do
            if binding.Listening then
                if input.KeyCode == Enum.KeyCode.Escape then
                    binding.Listening = false
                    binding.Button.Text = binding.Key == Enum.KeyCode.Unknown and "None" or binding.Key.Name
                else
                    binding.Key = input.KeyCode
                    binding.Listening = false
                    binding.Button.Text = input.KeyCode.Name
                    SafeCallback(binding.OnChanged, input.KeyCode)
                end
                return
            end
        end

        if processed then return end

        if input.KeyCode == ToggleKey then
            Window:Toggle()
            return
        end

        for _, binding in ipairs(Keybinds) do
            if input.KeyCode == binding.Key and input.KeyCode ~= Enum.KeyCode.Unknown then
                SafeCallback(binding.Callback, input.KeyCode)
                if binding.Action then
                    Window:RunAction(binding.Action, input.KeyCode)
                end
            end
        end
    end)

    -- Cleanup
    function Window:Destroy()
        if Destroyed then return end
        Destroyed = true
        for _, connection in ipairs(Connections) do
            pcall(function() connection:Disconnect() end)
        end
        if cameraConnection then cameraConnection:Disconnect() end
        Screen:Destroy()
    end

    return Window
end

-- Return the library table for a single-line GitHub loader.
return Hub

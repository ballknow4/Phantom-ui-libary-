--[[
    ZINC v1.5.1 | CUSTOMIZABLE SINGLE-FILE ROBLOX UI LIBRARY

    INSTALL:
      1. Create ONE LocalScript in StarterPlayer > StarterPlayerScripts.
      2. Paste this entire file into it.
      3. Press Play.

    IMPORTANT:
      - No ModuleScript is required.
      - No separate starter LocalScript is required.
      - No require() call is needed.
      - Edit the section marked "YOUR CUSTOM UI STARTS HERE" near the bottom.

    RAYFIELD-STYLE WORKFLOW:
      local Window = Zinc:CreateWindow({...})
      local Tab = Window:CreateTab("HOME", "house")
      local Section = Tab:CreateSection("General")
      Section:CreateToggle({...})

    This is a customizable UI library for your own Roblox Studio experience. Add your own tabs, sections, and controls in the setup area.
]]

--========================================================
-- ZINC v1.5.1 | SINGLE-FILE LIBRARY + MOBILE + LUCIDE
-- Standalone LocalScript for YOUR Roblox Studio experience. No ModuleScript or require() needed.
-- Reusable UI controls; put your own game logic inside their callbacks.
-- Default palette: light black, dark grey, and grey.
--========================================================

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Stats = game:GetService("Stats")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

local previous = PlayerGui:FindFirstChild("ZincUI")
if previous then previous:Destroy() end

--========================================================
-- THEMES
--========================================================

local Themes = {
    Zinc = {
        -- Light-black outer backdrop
        Background = Color3.fromRGB(17, 17, 19),

        -- Dark-grey panels
        Panel = Color3.fromRGB(29, 29, 32),

        -- Neutral grey headers and controls
        Header = Color3.fromRGB(43, 43, 47),
        Row = Color3.fromRGB(36, 36, 40),
        Hover = Color3.fromRGB(57, 57, 62),

        -- Soft silver accent keeps the palette monochrome
        Accent = Color3.fromRGB(184, 184, 190),
        Text = Color3.fromRGB(242, 242, 244),
        Muted = Color3.fromRGB(164, 164, 171),
        Border = Color3.fromRGB(76, 76, 82),
        Overlay = 0.43,
        PanelAlpha = 0.035,
        RowAlpha = 0.035,
    },
    Dark = {
        Background = Color3.fromRGB(5, 6, 8),
        Panel = Color3.fromRGB(12, 13, 16),
        Header = Color3.fromRGB(17, 18, 22),
        Row = Color3.fromRGB(25, 26, 31),
        Hover = Color3.fromRGB(38, 39, 47),
        Accent = Color3.fromRGB(164, 119, 255),
        Text = Color3.fromRGB(240, 240, 244),
        Muted = Color3.fromRGB(143, 143, 153),
        Border = Color3.fromRGB(43, 44, 52),
        Overlay = 0.48,
        PanelAlpha = 0.02,
        RowAlpha = 0.04,
    },
    Light = {
        Background = Color3.fromRGB(225, 230, 236),
        Panel = Color3.fromRGB(245, 247, 250),
        Header = Color3.fromRGB(233, 237, 242),
        Row = Color3.fromRGB(226, 231, 237),
        Hover = Color3.fromRGB(211, 220, 230),
        Accent = Color3.fromRGB(44, 133, 190),
        Text = Color3.fromRGB(38, 45, 53),
        Muted = Color3.fromRGB(102, 113, 124),
        Border = Color3.fromRGB(194, 203, 212),
        Overlay = 0.12,
        PanelAlpha = 0,
        RowAlpha = 0,
    },
    Coffee = {
        Background = Color3.fromRGB(25, 19, 17),
        Panel = Color3.fromRGB(39, 29, 25),
        Header = Color3.fromRGB(49, 36, 30),
        Row = Color3.fromRGB(59, 44, 36),
        Hover = Color3.fromRGB(78, 56, 44),
        Accent = Color3.fromRGB(215, 158, 108),
        Text = Color3.fromRGB(246, 232, 216),
        Muted = Color3.fromRGB(186, 158, 136),
        Border = Color3.fromRGB(91, 66, 52),
        Overlay = 0.42,
        PanelAlpha = 0.04,
        RowAlpha = 0.02,
    },
    Purple = {
        Background = Color3.fromRGB(12, 10, 17),
        Panel = Color3.fromRGB(20, 17, 27),
        Header = Color3.fromRGB(28, 23, 37),
        Row = Color3.fromRGB(39, 32, 51),
        Hover = Color3.fromRGB(57, 45, 75),
        Accent = Color3.fromRGB(166, 111, 255),
        Text = Color3.fromRGB(244, 239, 250),
        Muted = Color3.fromRGB(162, 151, 177),
        Border = Color3.fromRGB(69, 54, 88),
        Overlay = 0.44,
        PanelAlpha = 0.04,
        RowAlpha = 0.02,
    },
}

local Theme = table.clone(Themes.Zinc)
local FONT = Enum.Font.GothamBold
local BOLD = Enum.Font.GothamBold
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
            warn("[Zinc] Property error:", className, key, err)
        end
    end
    object.Parent = parent
    return object
end

local function Round(object, radius)
    Create("UICorner", {CornerRadius = UDim.new(0, radius or 7)}, object)
end

local function Tween(object, properties, duration, style)
    local tween = TweenService:Create(
        object,
        TweenInfo.new(duration or 0.16, style or Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
        properties
    )
    tween:Play()
    return tween
end

local function SafeCall(callback, ...)
    if type(callback) ~= "function" then return end
    local ok, err = pcall(callback, ...)
    if not ok then warn("[Zinc callback]", err) end
end

local function HexToColor(hex)
    local clean = tostring(hex or ""):gsub("#", ""):gsub("%s", "")
    if #clean ~= 6 or not clean:match("^%x%x%x%x%x%x$") then return nil end
    local n = tonumber(clean, 16)
    if not n then return nil end
    return Color3.fromRGB(
        bit32.rshift(n, 16),
        bit32.band(bit32.rshift(n, 8), 255),
        bit32.band(n, 255)
    )
end

-- Icon values can be: a Lucide icon name (for example "house"), a glyph,
-- a Roblox image asset id, a numeric asset id, or a custom image table.
-- Lucide names resolve through the optional sprite atlas + generated icon map.
local ActiveLucideAtlas = nil
local ActiveLucideIconMap = {}

local BuiltinIcons = {
    home = "⌂", core = "◆", components = "▦", inputs = "⌨",
    check = "✓", toggle = "◉", star = "★", list = "☷", module = "▣",
    appearance = "◐", settings = "⚙", search = "⌕", visuals = "◉",
    eye = "◉", player = "●", user = "●", movement = "↗",
    world = "◎", render = "▧", layout = "▤", misc = "◇",
    utilities = "⌘", actions = "ϟ", combat = "✦", info = "ⓘ",
    sound = "♫", network = "⌁", folder = "▣", script = "⌘",
}

local function NormalizeLucideName(value)
    local name = tostring(value or "")
    name = name:gsub("^lucide:", "")
    name = name:gsub("([a-z0-9])([A-Z])", "%1-%2")
    name = name:gsub("[%s_]+", "-")
    return string.lower(name)
end

local function ResolveIcon(value)
    local tint = nil
    if type(value) == "table" then
        tint = typeof(value.Color) == "Color3" and value.Color or nil
        value = value.Image or value.Asset or value.Glyph or value.Text or value.Name
    end

    if type(value) == "number" then
        return "image", "rbxassetid://" .. tostring(math.floor(value)), tint
    end

    if type(value) ~= "string" or value == "" then
        return nil, nil, tint
    end

    if value:match("^rbxassetid://%d+$") then
        return "image", value, tint
    end

    local normalized = NormalizeLucideName(value)
    local atlasOffset = ActiveLucideIconMap and ActiveLucideIconMap[normalized]
    if ActiveLucideAtlas and atlasOffset then
        if type(atlasOffset) == "table" then
            atlasOffset = Vector2.new(tonumber(atlasOffset.X or atlasOffset.x or atlasOffset[1]) or 0,
                tonumber(atlasOffset.Y or atlasOffset.y or atlasOffset[2]) or 0)
        end
        if typeof(atlasOffset) == "Vector2" then
            return "atlas", {Image = ActiveLucideAtlas, Offset = atlasOffset}, tint
        end
    end

    local lower = string.lower(value)
    if BuiltinIcons[lower] then
        return "glyph", BuiltinIcons[lower], tint
    end

    return "glyph", value, tint
end

--========================================================
-- LIBRARY
--========================================================

local Zinc = {}

function Zinc:CreateWindow(config)
    config = config or {}

    ActiveLucideAtlas = config.LucideAtlas or config.IconAtlas or nil
    ActiveLucideIconMap = config.LucideIconMap or config.IconMap or {}
    if type(ActiveLucideIconMap) ~= "table" then
        warn("[Zinc] LucideIconMap must be a table. Lucide name icons will use text fallbacks.")
        ActiveLucideIconMap = {}
    end

    local Window = {
        Brand = tostring(config.Name or config.Brand or "Zinc"),
        Version = "1.5.1",
        Flags = {},
        CurrentTheme = config.Theme or "Zinc",
        Layout = "CompactPanels",
    }

    if Themes[Window.CurrentTheme] then
        Theme = table.clone(Themes[Window.CurrentTheme])
    else
        Window.CurrentTheme = "Zinc"
    end

    local Connections = {}
    local ColorBindings = {}
    local BackgroundBindings = {}
    local StrokeBindings = {}
    local ThemeCallbacks = {}
    local Overlay -- forward declaration used by RefreshTheme
    local Panels = {}
    local SearchRecords = {}
    -- Keep the optional search-panel reference in a local upvalue.
    -- Window is inferred as a sealed Luau table, so dynamically adding
    -- Window.SearchPanel causes a strict type-checker "Key not found" error.
    local SearchPanel: any = nil
    local Actions = {}
    local Configurations = {}
    local Destroyed = false

    local function Connect(signal, callback)
        local connection = signal:Connect(function(...)
            if Destroyed then return end
            local ok, err = pcall(callback, ...)
            if not ok then warn("[Zinc]", err) end
        end)
        table.insert(Connections, connection)
        return connection
    end

    local function BindColor(object, property, role)
        table.insert(ColorBindings, {Object = object, Property = property, Role = role})
        object[property] = Theme[role]
    end

    local function BackgroundAlpha(role)
        if role == "Panel" then return Theme.PanelAlpha or 0 end
        if role == "Row" then return Theme.RowAlpha or 0 end
        if role == "Hover" then return 0.08 end
        return 0
    end

    local function BindBackground(object, role)
        table.insert(BackgroundBindings, {Object = object, Role = role})
        object.BackgroundColor3 = Theme[role]
        object.BackgroundTransparency = BackgroundAlpha(role)
    end

    local function BindStroke(stroke)
        table.insert(StrokeBindings, stroke)
        stroke.Color = Theme.Border
    end

    local function CreateIcon(parent, iconValue, position, size, zIndex)
        local kind, content, customTint = ResolveIcon(iconValue)
        if not kind then return nil end

        if kind == "image" or kind == "atlas" then
            local imageProperties = {
                Position = position or UDim2.fromOffset(0, 0),
                Size = size or UDim2.fromOffset(15, 15),
                BackgroundTransparency = 1,
                Image = kind == "atlas" and content.Image or content,
                ImageColor3 = customTint or Theme.Accent,
                ScaleType = Enum.ScaleType.Fit,
                ZIndex = zIndex or 8,
            }
            if kind == "atlas" then
                imageProperties.ImageRectOffset = content.Offset
                imageProperties.ImageRectSize = Vector2.new(32, 32)
            end
            local image = Create("ImageLabel", imageProperties, parent)
            if not customTint then BindColor(image, "ImageColor3", "Accent") end
            return image
        end

        local glyph = Create("TextLabel", {
            Position = position or UDim2.fromOffset(0, 0),
            Size = size or UDim2.fromOffset(15, 15),
            BackgroundTransparency = 1,
            Text = content,
            TextColor3 = customTint or Theme.Accent,
            TextSize = 13,
            Font = BOLD,
            TextXAlignment = Enum.TextXAlignment.Center,
            TextYAlignment = Enum.TextYAlignment.Center,
            TextTruncate = Enum.TextTruncate.AtEnd,
            ZIndex = zIndex or 8,
        }, parent)
        if not customTint then BindColor(glyph, "TextColor3", "Accent") end
        return glyph
    end

    local function AttachControlIcon(row, iconValue)
        if not iconValue or iconValue == "" then return end

        local host = row
        if row:IsA("Frame") then
            -- Only dropdown/multi-selector widgets have a UIListLayout wrapping
            -- a compact header button. Ignore full-row click overlays on buttons/keybinds.
            local hasVerticalLayout = row:FindFirstChildOfClass("UIListLayout") ~= nil
            if hasVerticalLayout then
                for _, child in ipairs(row:GetChildren()) do
                    if child:IsA("TextButton") and child.Size.Y.Scale < 0.99 then
                        host = child
                        break
                    end
                end
            end
        end

        local iconSize = 14
        local hostHeight = host.AbsoluteSize.Y
        local declaredHeight = host.Size.Y.Offset
        local iconY = math.max(2, math.floor((hostHeight > 0 and hostHeight or 29 - iconSize) / 2))
        if declaredHeight > 34 or host:FindFirstChildOfClass("UIListLayout") then
            iconY = 2
        end
        CreateIcon(host, iconValue, UDim2.fromOffset(5, iconY), UDim2.fromOffset(iconSize, iconSize), 9)

        if host:IsA("TextLabel") then
            local padding = host:FindFirstChildOfClass("UIPadding")
            if not padding then padding = Create("UIPadding", {}, host) end
            padding.PaddingLeft = UDim.new(0, 22)
            return
        end

        -- Nudge the first left-aligned title label so it never overlaps the icon.
        for _, child in ipairs(host:GetChildren()) do
            if child:IsA("TextLabel")
                and child.TextXAlignment == Enum.TextXAlignment.Left
                and child.Position.X.Offset <= 7
                and child.Size.X.Scale >= 0.4 then
                child.Position = UDim2.new(
                    child.Position.X.Scale,
                    child.Position.X.Offset + 20,
                    child.Position.Y.Scale,
                    child.Position.Y.Offset
                )
                child.Size = UDim2.new(
                    child.Size.X.Scale,
                    child.Size.X.Offset - 20,
                    child.Size.Y.Scale,
                    child.Size.Y.Offset
                )
                break
            end
        end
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
                item.Object.BackgroundTransparency = BackgroundAlpha(item.Role)
            end
        end
        for _, stroke in ipairs(StrokeBindings) do
            if stroke.Parent then stroke.Color = Theme.Border end
        end
        for _, callback in ipairs(ThemeCallbacks) do
            SafeCall(callback)
        end
        if Overlay and Overlay.Parent then
            Overlay.BackgroundTransparency = Theme.Overlay
        end
    end

    function Window:SetTheme(name)
        if not Themes[name] then return false end
        Theme = table.clone(Themes[name])
        Window.CurrentTheme = name
        RefreshTheme()
        return true
    end

    function Window:SetAccent(color)
        if typeof(color) ~= "Color3" then return false end
        Theme = table.clone(Theme)
        Theme.Accent = color
        RefreshTheme()
        return true
    end

    function Window:RegisterAction(name, callback)
        assert(type(name) == "string" and name ~= "", "Action name required")
        assert(type(callback) == "function", "Action callback must be a function")
        Actions[name] = callback
        return true
    end

    function Window:RunAction(name, ...)
        local action = Actions[name]
        if not action then return false end
        SafeCall(action, ...)
        return true
    end

    --====================================================
    -- SCREEN + DIMMED BACKDROP
    --====================================================

    local Screen = Create("ScreenGui", {
        Name = "ZincUI",
        ResetOnSpawn = false,
        IgnoreGuiInset = true,
        DisplayOrder = 900,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    }, PlayerGui)

    Overlay = Create("Frame", {
        Name = "WorldDimmer",
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = Theme.Background,
        BackgroundTransparency = Theme.Overlay,
        BorderSizePixel = 0,
        Active = false,
        ZIndex = 1,
    }, Screen)

    -- Invisible scroll workspace allows overflow on narrow screens.
    local Workspace = Create("ScrollingFrame", {
        Name = "PanelWorkspace",
        Position = UDim2.fromScale(0, 0),
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 0,
        ScrollingDirection = Enum.ScrollingDirection.X,
        ScrollingEnabled = true,
        CanvasPosition = Vector2.zero,
        CanvasSize = UDim2.fromOffset(0, 0),
        ZIndex = 2,
    }, Screen)

    local panelWidth = 218
    local panelGap = 12
    local panelTop = 42
    local panelHeightLimit = 600
    local nextPanelX = 24
    -- Treat touch devices as compact immediately; the viewport check below
    -- refines the layout once Roblox reports the actual screen dimensions.
    local mobileLayout = UIS.TouchEnabled
    local windowVisible = true
    local mobileActivePanel = nil
    local mobileNavButtons = {}
    local mobileNav = Create("ScrollingFrame", {
        Name = "MobileCategoryBar",
        Position = UDim2.fromOffset(12, 8),
        Size = UDim2.new(1, -68, 0, 38),
        BackgroundColor3 = Theme.Panel,
        BackgroundTransparency = Theme.PanelAlpha,
        BorderSizePixel = 0,
        ScrollBarThickness = 0,
        ScrollingDirection = Enum.ScrollingDirection.X,
        CanvasSize = UDim2.fromOffset(0, 0),
        Visible = false,
        ZIndex = 10,
    }, Screen)
    Round(mobileNav, 8)
    BindBackground(mobileNav, "Panel")
    local mobileToggleButton = Create("TextButton", {
        Name = "MobileMenuToggle",
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -12, 0, 8),
        Size = UDim2.fromOffset(38, 38),
        BackgroundColor3 = Theme.Header,
        BorderSizePixel = 0,
        Text = "×",
        TextColor3 = Theme.Text,
        TextSize = 22,
        Font = BOLD,
        AutoButtonColor = false,
        Visible = false,
        ZIndex = 12,
    }, Screen)
    Round(mobileToggleButton, 8)
    BindBackground(mobileToggleButton, "Header")
    BindColor(mobileToggleButton, "TextColor3", "Text")
    local mobileNavPadding = Create("UIPadding", {
        PaddingLeft = UDim.new(0, 4),
        PaddingRight = UDim.new(0, 4),
    }, mobileNav)
    local mobileNavLayout = Create("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        HorizontalAlignment = Enum.HorizontalAlignment.Left,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 5),
    }, mobileNav)

    local function IsCompactLayout()
        return mobileLayout
    end

    local function ResponsiveTouchHeight(normalHeight, touchHeight)
        return mobileLayout and (touchHeight or math.max(normalHeight, normalHeight + 7)) or normalHeight
    end

    local function UpdateMobileNav()
        for panelData, button in pairs(mobileNavButtons) do
            if button and button.Parent then
                button.Visible = panelData.Visible and panelData.SearchMatch ~= false
                local selected = panelData == mobileActivePanel
                button.BackgroundColor3 = selected and Theme.Accent or Theme.Header
                button.TextColor3 = selected and Theme.Background or Theme.Text
            end
        end
        mobileNav.CanvasSize = UDim2.fromOffset(mobileNavLayout.AbsoluteContentSize.X + 12, 0)
    end

    local function SetMobileActivePanel(panelData)
        if not panelData then return end
        mobileActivePanel = panelData
        for _, entry in ipairs(Panels) do
            local visible = entry.Visible and (entry.SearchMatch ~= false)
            if mobileLayout then
                entry.Panel.Visible = visible and entry == mobileActivePanel
            else
                entry.Panel.Visible = visible
            end
        end
        UpdateMobileNav()
    end

    local function RegisterMobileNavPanel(panelData)
        local buttonWidth = math.clamp(36 + (#panelData.Name * 7), 76, 126)
        local button = Create("TextButton", {
            Name = "Nav_" .. panelData.Name:gsub("%W", ""),
            Size = UDim2.fromOffset(buttonWidth, 30),
            BackgroundColor3 = Theme.Header,
            BorderSizePixel = 0,
            Text = string.upper(panelData.Name),
            TextColor3 = Theme.Text,
            TextSize = 10,
            Font = BOLD,
            AutoButtonColor = false,
            LayoutOrder = #Panels,
            ZIndex = 11,
        }, mobileNav)
        Round(button, 6)
        mobileNavButtons[panelData] = button
        button.Activated:Connect(function()
            SetMobileActivePanel(panelData)
            if mobileLayout then
                Workspace.CanvasPosition = Vector2.zero
            end
        end)
        UpdateMobileNav()
        return button
    end

    mobileNavLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(UpdateMobileNav)

    local function UpdateCanvas()
        local view = Workspace.AbsoluteSize
        if mobileLayout then
            Workspace.CanvasSize = UDim2.fromOffset(view.X, view.Y)
            Workspace.CanvasPosition = Vector2.zero
            Workspace.ScrollingEnabled = false
            return
        end

        local widthNeeded = 24
        for _, panelData in ipairs(Panels) do
            widthNeeded = math.max(
                widthNeeded,
                (panelData.X or 0) + (panelData.Width or panelWidth) + 24
            )
        end
        Workspace.CanvasSize = UDim2.fromOffset(math.max(widthNeeded, view.X), view.Y)
        Workspace.ScrollingEnabled = true
    end

    local function CalculatePanelWidth(count, viewportWidth)
        count = math.max(1, count)
        local available = (viewportWidth - 48 - panelGap * (count - 1)) / count
        return math.clamp(available, 150, 218)
    end

    local function RefreshResponsiveLayout()
        local view = Workspace.AbsoluteSize
        if view.X < 100 or view.Y < 100 then return end

        local touchPreferred = UIS.TouchEnabled
            and UIS.PreferredInput == Enum.PreferredInput.Touch
        local compactNow = view.X <= (tonumber(config.MobileBreakpoint) or 760)
            or (touchPreferred and view.X <= 1100)
        mobileLayout = compactNow
        mobileNav.Visible = mobileLayout and windowVisible
        mobileToggleButton.Visible = mobileLayout
        mobileToggleButton.Text = windowVisible and "×" or "☰"

        if mobileLayout then
            panelTop = 54
            panelWidth = math.clamp(view.X - 24, 200, 680)
            local panelX = math.floor((view.X - panelWidth) / 2)
            for _, panelData in ipairs(Panels) do
                panelData.Mobile = true
                panelData.Width = panelWidth
                panelData.X = panelX
                panelData.Y = panelTop
                panelData.Panel.Position = UDim2.fromOffset(panelX, panelTop)
                panelData.Panel.Size = UDim2.fromOffset(panelWidth, math.max(110, view.Y - panelTop - 8))
                if panelData.RefreshSize then panelData.RefreshSize() end
            end
            if not mobileActivePanel then
                for _, panelData in ipairs(Panels) do
                    if panelData.Visible then mobileActivePanel = panelData break end
                end
            end
            for _, panelData in ipairs(Panels) do
                panelData.Panel.Visible = panelData.Visible
                    and panelData.SearchMatch ~= false
                    and panelData == mobileActivePanel
            end
            UpdateMobileNav()
        else
            mobileActivePanel = mobileActivePanel or Panels[1]
            panelTop = math.clamp(view.Y * 0.055, 25, 42)
            panelWidth = CalculatePanelWidth(#Panels, view.X)
            local x = 24
            for _, panelData in ipairs(Panels) do
                panelData.Mobile = false
                panelData.Width = panelWidth
                panelData.X = x
                local currentHeight = panelData.Panel.AbsoluteSize.Y
                local maxY = math.max(panelTop, view.Y - currentHeight - 8)
                panelData.Y = math.clamp(panelData.Y or panelTop, panelTop, maxY)
                panelData.Panel.Position = UDim2.fromOffset(panelData.X, panelData.Y)
                panelData.Panel.Size = UDim2.fromOffset(panelWidth, currentHeight)
                if panelData.RefreshSize then panelData.RefreshSize() end
                x += panelWidth + panelGap
            end
            nextPanelX = x
            for _, panelData in ipairs(Panels) do
                panelData.Panel.Visible = panelData.Visible and panelData.SearchMatch ~= false
            end
        end

        UpdateCanvas()
    end

    Connect(Workspace:GetPropertyChangedSignal("AbsoluteSize"), function()
        task.defer(RefreshResponsiveLayout)
    end)

    --====================================================
    -- GLOBAL SEARCH INDEX
    --====================================================

    local RefreshSearchResults: any = nil

    local function NormalizeSearchText(value)
        local text = string.lower(tostring(value or ""))
        text = text:gsub("[_%-%./\\]+", " ")
        text = text:gsub("[^%w%s]", " ")
        text = text:gsub("%s+", " ")
        return (text:match("^%s*(.-)%s*$") or "")
    end

    local function SplitSearchTokens(value)
        local tokens = {}
        for token in NormalizeSearchText(value):gmatch("%S+") do
            table.insert(tokens, token)
        end
        return tokens
    end

    -- Small, bounded edit-distance check for forgiving typo matching.
    local function EditDistanceAtMost(a, b, limit)
        if math.abs(#a - #b) > limit then return limit + 1 end
        if a == b then return 0 end
        if #a == 0 then return #b end
        if #b == 0 then return #a end

        -- Luau arrays are 1-based. Store the empty-prefix value at index 1,
        -- then use index + 1 for each character prefix.
        local previous = {0}
        for j = 1, #b do
            previous[j + 1] = j
        end

        for i = 1, #a do
            local current = {[1] = i}
            local rowMin = i
            for j = 1, #b do
                local cost = (a:sub(i, i) == b:sub(j, j)) and 0 or 1
                current[j + 1] = math.min(
                    previous[j + 1] + 1,
                    current[j] + 1,
                    previous[j] + cost
                )
                if current[j + 1] < rowMin then
                    rowMin = current[j + 1]
                end
            end
            if rowMin > limit then return limit + 1 end
            previous = current
        end

        return previous[#b + 1] or (limit + 1)
    end

    local SearchTypeAliases = {
        switch = "toggle",
        switches = "toggle",
        toggles = "toggle",
        module = "toggle",
        modules = "toggle",
        selector = "dropdown",
        selectors = "dropdown",
        select = "dropdown",
        multiselect = "multi selector",
        multi = "multi selector",
        textbox = "text input",
        input = "text input",
        hotkey = "keybind",
        hotkeys = "keybind",
        color = "color picker",
        colours = "color picker",
        colors = "color picker",
    }

    local function FlattenSearchMetadata(value, output, depth)
        output = output or {}
        depth = depth or 0
        if depth > 4 or value == nil then return output end

        if type(value) == "table" then
            for key, item in pairs(value) do
                if type(key) == "string" and item == true then
                    table.insert(output, key)
                else
                    FlattenSearchMetadata(item, output, depth + 1)
                end
            end
        elseif type(value) == "string" or type(value) == "number" then
            table.insert(output, tostring(value))
        end

        return output
    end

    local function RegisterSearch(name, tabData, row, metadata)
        metadata = metadata or {}
        local keywordParts = FlattenSearchMetadata(
            metadata.Keywords or metadata.SearchTerms or ""
        )
        local keywordText = table.concat(keywordParts, " ")

        local record = {
            Name = tostring(name or ""),
            Tab = tabData,
            Row = row,
            Section = tostring(metadata.Section or ""),
            Kind = tostring(metadata.Kind or "control"),
            Keywords = tostring(keywordText or ""),
        }

        record.Normalized = NormalizeSearchText(table.concat({
            record.Name,
            tabData and tabData.Name or "",
            record.Section,
            record.Kind,
            record.Keywords,
        }, " "))
        record.Tokens = SplitSearchTokens(record.Normalized)
        table.insert(SearchRecords, record)

        -- Search stays live when builders add controls after the window opens.
        if RefreshSearchResults and SearchPanel and SearchPanel.Input
            and SearchPanel.Input.Text ~= "" then
            task.defer(RefreshSearchResults, SearchPanel.Input.Text)
        end

        return record
    end

    local function ScoreSearchRecord(record, query)
        local rawQuery = string.lower(tostring(query or ""))
        local normalized = NormalizeSearchText(rawQuery)
        if normalized == "" then return 0 end

        local tabFilter, sectionFilter, typeFilter = nil, nil, nil
        local remaining = {}

        -- Parse field filters before punctuation normalization removes colons.
        for rawToken in rawQuery:gmatch("%S+") do
            local key, rawValue = rawToken:match("^(%w+):(.+)$")
            if key and rawValue then
                local value = NormalizeSearchText(rawValue)
                if key == "tab" or key == "in" or key == "category" then
                    tabFilter = value
                elseif key == "section" then
                    sectionFilter = value
                elseif key == "type" or key == "kind" then
                    typeFilter = SearchTypeAliases[value] or value
                else
                    for _, token in ipairs(SplitSearchTokens(rawToken)) do
                        table.insert(remaining, token)
                    end
                end
            else
                for _, token in ipairs(SplitSearchTokens(rawToken)) do
                    table.insert(remaining, token)
                end
            end
        end

        local tabName = NormalizeSearchText(record.Tab and record.Tab.Name or "")
        local sectionName = NormalizeSearchText(record.Section)
        local kindName = NormalizeSearchText(record.Kind)

        if tabFilter and not string.find(tabName, tabFilter, 1, true) then
            return nil
        end
        if sectionFilter and not string.find(sectionName, sectionFilter, 1, true) then
            return nil
        end
        if typeFilter then
            local aliasKind = SearchTypeAliases[typeFilter] or typeFilter
            if not string.find(kindName, aliasKind, 1, true) then
                return nil
            end
        end

        if #remaining == 0 then
            return 100
        end

        local score = 0
        local corpus = record.Normalized
        local haystack = record.Tokens or {}

        for _, queryToken in ipairs(remaining) do
            local best = 0

            for _, word in ipairs(haystack) do
                if word == queryToken then
                    best = math.max(best, 100)
                elseif word:sub(1, #queryToken) == queryToken then
                    best = math.max(best, 82)
                elseif string.find(word, queryToken, 1, true) then
                    best = math.max(best, 68)
                elseif #queryToken >= 4 then
                    local allowed = (#queryToken >= 8) and 2 or 1
                    local distance = EditDistanceAtMost(queryToken, word, allowed)
                    if distance <= allowed then
                        best = math.max(best, 48 - distance * 8)
                    end
                end
            end

            -- Also permit a token to match a phrase split across metadata.
            if best == 0 and string.find(corpus, queryToken, 1, true) then
                best = 62
            end

            -- Search-friendly type aliases (e.g. "switch" finds toggles).
            local alias = SearchTypeAliases[queryToken]
            if best == 0 and alias and string.find(corpus, alias, 1, true) then
                best = 66
            end

            if best == 0 then return nil end
            score += best
        end

        if string.find(corpus, normalized, 1, true) then
            score += 35
        end
        if string.sub(corpus, 1, #normalized) == normalized then
            score += 15
        end

        return score
    end

    -- While search is active, hide every non-matching module row and any
    -- category panel with no matches. Clearing search restores user visibility.
    local function ApplyLiveModuleFilter(query)
        local active = NormalizeSearchText(query) ~= ""

        for _, panelData in ipairs(Panels) do
            local isSearchPanel = SearchPanel and SearchPanel.Data == panelData
            if not isSearchPanel then
                local panelHasMatch = false

                for _, sectionData in ipairs(panelData.Sections or {}) do
                    local sectionMatches = active
                        and sectionData.SearchRecord ~= nil
                        and ScoreSearchRecord(sectionData.SearchRecord, query) ~= nil

                    local sectionHasMatch = false

                    for _, item in ipairs(sectionData.Items or {}) do
                        local itemMatches = not active
                            or sectionMatches
                            or (item.SearchRecord ~= nil
                                and ScoreSearchRecord(item.SearchRecord, query) ~= nil)

                        if item.Row and item.Row.Parent then
                            item.Row.Visible = itemMatches
                        end

                        if itemMatches then sectionHasMatch = true end
                    end

                    if sectionData.Heading and sectionData.Heading.Parent then
                        sectionData.Heading.Visible = not active or sectionHasMatch
                    end

                    if sectionHasMatch then panelHasMatch = true end
                end

                panelData.SearchMatch = not active or panelHasMatch
                panelData.Panel.Visible = panelData.Visible and panelData.SearchMatch
                    and (not mobileLayout or panelData == mobileActivePanel)

                if panelData.RefreshSize then
                    task.defer(panelData.RefreshSize)
                end
            end
        end
        UpdateMobileNav()
    end

    --====================================================
    -- PANEL CREATION
    --====================================================

    local function CreatePanel(name, iconText)
        local index = #Panels + 1
        local width = panelWidth
        local panel = Create("Frame", {
            Name = "Panel_" .. name:gsub("%W", ""),
            Position = UDim2.fromOffset(nextPanelX, panelTop),
            Size = UDim2.fromOffset(width, 66),
            BackgroundColor3 = Theme.Panel,
            BackgroundTransparency = Theme.PanelAlpha,
            BorderSizePixel = 0,
            ClipsDescendants = true,
            Active = true,
            ZIndex = 3,
        }, Workspace)
        Round(panel, 10)
        BindBackground(panel, "Panel")

        local stroke = Create("UIStroke", {
            Color = Theme.Border,
            Transparency = 0.38,
            Thickness = 1,
        }, panel)
        BindStroke(stroke)

        local header = Create("TextButton", {
            Name = "Header",
            Size = UDim2.new(1, 0, 0, 34),
            BackgroundColor3 = Theme.Header,
            BackgroundTransparency = 0.04,
            BorderSizePixel = 0,
            Text = "",
            AutoButtonColor = false,
            ZIndex = 5,
        }, panel)
        Round(header, 9)
        BindBackground(header, "Header")

        local icon = Create("Frame", {
            Position = UDim2.fromOffset(8, 8),
            Size = UDim2.fromOffset(17, 17),
            BackgroundColor3 = Theme.Accent,
            BorderSizePixel = 0,
            ZIndex = 6,
        }, header)

        local iconKind, iconContent = ResolveIcon(iconText)
        local iconGlyph = nil
        if iconKind == "image" or iconKind == "atlas" then
            icon.BackgroundTransparency = 1
            CreateIcon(icon, iconText, UDim2.fromScale(0, 0), UDim2.fromScale(1, 1), 7)
        else
            Round(icon, 5)
            BindColor(icon, "BackgroundColor3", "Accent")
            local iconInitial = iconContent or string.sub(name, 1, 1)
            if #tostring(iconInitial) > 2 then
                iconInitial = string.sub(tostring(iconInitial), 1, 1)
            end
            iconGlyph = Create("TextLabel", {
                Size = UDim2.fromScale(1, 1),
                BackgroundTransparency = 1,
                Text = string.upper(tostring(iconInitial)),
                TextColor3 = Color3.fromRGB(17, 19, 24),
                TextSize = 10,
                Font = BOLD,
                TextXAlignment = Enum.TextXAlignment.Center,
                TextYAlignment = Enum.TextYAlignment.Center,
                ZIndex = 7,
            }, icon)
        end

        local iconLabel = Create("TextLabel", {
            Position = UDim2.fromOffset(31, 0),
            Size = UDim2.new(1, -65, 1, 0),
            BackgroundTransparency = 1,
            Text = string.upper(name),
            TextColor3 = Theme.Text,
            TextSize = 14,
            Font = FONT,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            ZIndex = 6,
        }, header)
        BindColor(iconLabel, "TextColor3", "Text")

        local collapse = Create("TextButton", {
            Position = UDim2.new(1, -27, 0, 6),
            Size = UDim2.fromOffset(22, 22),
            BackgroundTransparency = 1,
            Text = "-",
            TextColor3 = Theme.Muted,
            TextSize = 14,
            Font = BOLD,
            AutoButtonColor = false,
            ZIndex = 7,
        }, header)
        BindColor(collapse, "TextColor3", "Muted")

        local body = Create("ScrollingFrame", {
            Name = "Items",
            Position = UDim2.fromOffset(0, 34),
            Size = UDim2.new(1, 0, 0, 22),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ScrollBarThickness = 2,
            ScrollBarImageColor3 = Theme.Accent,
            CanvasSize = UDim2.fromOffset(0, 0),
            AutomaticCanvasSize = Enum.AutomaticSize.None,
            ScrollingDirection = Enum.ScrollingDirection.Y,
            ZIndex = 4,
        }, panel)

        Create("UIPadding", {
            PaddingTop = UDim.new(0, 4),
            PaddingBottom = UDim.new(0, 4),
            PaddingLeft = UDim.new(0, 4),
            PaddingRight = UDim.new(0, 4),
        }, body)

        local bodyLayout = Create("UIListLayout", {
            Padding = UDim.new(0, 3),
            SortOrder = Enum.SortOrder.LayoutOrder,
        }, body)

        local data = {
            Name = name,
            Icon = iconText,
            Panel = panel,
            Header = header,
            Body = body,
            Layout = bodyLayout,
            Width = width,
            X = nextPanelX,
            Y = panelTop,
            Collapsed = false,
            Mobile = false,
            CollapseButton = collapse,
            Sections = {},
            Visible = true,
            Select = nil,
        }

        table.insert(Panels, data)
        if not mobileActivePanel then mobileActivePanel = data end
        RegisterMobileNavPanel(data)
        nextPanelX += width + panelGap
        UpdateCanvas()

        local function RefreshSize()
            if not panel.Parent then return end
            width = data.Width or width
            local total = bodyLayout.AbsoluteContentSize.Y + 8
            local viewport = Workspace.AbsoluteSize.Y
            local headerHeight = data.Mobile and 40 or 34
            local availableBody = math.max(72, viewport - (data.Y or panelTop) - headerHeight - 8)
            local maxBody = data.Mobile and availableBody or math.max(58, math.min(panelHeightLimit, availableBody))
            local bodyHeight
            if data.Mobile then
                bodyHeight = maxBody
            else
                bodyHeight = math.clamp(total, 22, maxBody)
            end
            header.Size = UDim2.new(1, 0, 0, headerHeight)
            body.Position = UDim2.fromOffset(0, headerHeight)
            body.Size = UDim2.new(1, 0, 0, data.Collapsed and 0 or bodyHeight)
            body.CanvasSize = UDim2.fromOffset(0, total)
            panel.Size = UDim2.fromOffset(width, headerHeight + (data.Collapsed and 0 or bodyHeight))
            body.Visible = not data.Collapsed
        end

        bodyLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(RefreshSize)
        task.defer(RefreshSize)

        collapse.Activated:Connect(function()
            data.Collapsed = not data.Collapsed
            collapse.Text = data.Collapsed and "+" or "−"
            RefreshSize()
        end)

        -- Drag only by the header. On a tap, the panel remains unchanged.
        local dragInput, dragStart, startPos
        local dragging = false

        local function DragTo(position)
            if mobileLayout then return end
            if not dragInput or not startPos then return end
            local delta = position - dragStart
            if delta.Magnitude < 5 and not dragging then return end
            dragging = true
            Workspace.ScrollingEnabled = false

            local maxX = math.max(0, Workspace.CanvasSize.X.Offset - panel.AbsoluteSize.X)
            local maxY = math.max(0, Workspace.AbsoluteSize.Y - panel.AbsoluteSize.Y - 4)

            data.X = math.clamp(startPos.X.Offset + delta.X, 0, maxX)
            data.Y = math.clamp(startPos.Y.Offset + delta.Y, 2, maxY)
            panel.Position = UDim2.fromOffset(data.X, data.Y)
        end

        header.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
                dragInput = input
                dragStart = input.Position
                startPos = panel.Position
                dragging = false
            end
        end)

        Connect(UIS.InputChanged, function(input)
            if not dragInput then return end
            if input.UserInputType == Enum.UserInputType.MouseMovement
            and dragInput.UserInputType == Enum.UserInputType.MouseButton1 then
                DragTo(input.Position)
            elseif input == dragInput then
                DragTo(input.Position)
            end
        end)

        Connect(UIS.TouchMoved, function(input)
            if dragInput and input == dragInput then
                DragTo(input.Position)
            end
        end)

        Connect(UIS.InputEnded, function(input)
            local released = dragInput and (
                input == dragInput or
                (input.UserInputType == Enum.UserInputType.MouseButton1
                    and dragInput.UserInputType == Enum.UserInputType.MouseButton1)
            )
            if released then
                dragInput = nil
                dragStart = nil
                startPos = nil
                dragging = false
                Workspace.ScrollingEnabled = not mobileLayout
            end
        end)

        OnTheme(function()
            panel.BackgroundColor3 = Theme.Panel
            panel.BackgroundTransparency = Theme.PanelAlpha
            header.BackgroundColor3 = Theme.Header
            body.ScrollBarImageColor3 = Theme.Accent
            stroke.Color = Theme.Border
            if iconKind ~= "image" and iconKind ~= "atlas" then
                icon.BackgroundColor3 = Theme.Accent
                if iconGlyph then iconGlyph.TextColor3 = Theme.Background end
            end
            iconLabel.TextColor3 = Theme.Text
            collapse.TextColor3 = Theme.Muted
            UpdateMobileNav()
        end)

        data.RefreshSize = RefreshSize
        data.Records = {}
        RefreshResponsiveLayout()
        task.defer(RefreshResponsiveLayout)
        return data
    end

    --====================================================
    -- CATEGORY TABS
    --====================================================

    function Window:CreateTab(name, icon)
        assert(type(name) == "string" and name ~= "", "CreateTab needs a name")
        local data = CreatePanel(name, icon)
        local Tab = {Name = name, Data = data}
        data.Tab = Tab

        function Tab:SetVisible(value)
            data.Visible = value == true
            if mobileLayout and not data.Visible and mobileActivePanel == data then
                for _, panelData in ipairs(Panels) do
                    if panelData.Visible and panelData.SearchMatch ~= false then
                        SetMobileActivePanel(panelData)
                        break
                    end
                end
            else
                data.Panel.Visible = data.Visible and (not mobileLayout or mobileActivePanel == data)
            end
        end

        function Tab:IsVisible()
            return data.Visible
        end

        function Tab:SetPosition(x, y)
            data.X, data.Y = x, y
            data.Panel.Position = UDim2.fromOffset(x, y)
        end

        function Tab:GetPosition()
            return data.X, data.Y
        end

        -- SECTIONS
        function Tab:CreateSection(sectionName, sectionIcon)
            local Section = {Name = sectionName}
            local heading = Create("TextLabel", {
                Size = UDim2.new(1, 0, 0, 20),
                BackgroundTransparency = 1,
                Text = string.upper(tostring(sectionName)),
                TextColor3 = Theme.Accent,
                TextSize = 11,
                Font = FONT,
                TextXAlignment = Enum.TextXAlignment.Left,
                ZIndex = 5,
            }, data.Body)
            BindColor(heading, "TextColor3", "Accent")
            local sectionData = {Name = sectionName, Heading = heading, Items = {}}
            table.insert(data.Sections, sectionData)
            sectionData.SearchRecord = RegisterSearch(sectionName, data, heading, {
                Section = sectionName,
                Kind = "section",
                Keywords = "section group category",
            })
            if sectionIcon then AttachControlIcon(heading, sectionIcon) end

            local function Register(nameText, row, kind, keywords, iconValue)
                local item = {
                    Name = tostring(nameText or ""),
                    Row = row,
                    Target = data,
                    Section = tostring(sectionName or ""),
                    Kind = tostring(kind or "control"),
                    Keywords = keywords or "",
                }
                table.insert(sectionData.Items, item)
                table.insert(data.Records, item)
                item.SearchRecord = RegisterSearch(item.Name, data, row, {
                    Section = sectionName,
                    Kind = kind,
                    Keywords = keywords,
                })
                if iconValue then AttachControlIcon(row, iconValue) end
                data.RefreshSize()
            end

            local function MakeRow(nameText, height)
                local rowHeight = ResponsiveTouchHeight(height or 28, math.max(height or 28, 36))
                local row = Create("Frame", {
                    Size = UDim2.new(1, 0, 0, rowHeight),
                    BackgroundColor3 = Theme.Row,
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    ZIndex = 5,
                }, data.Body)
                Round(row, 7)
                local label = Create("TextLabel", {
                    Position = UDim2.fromOffset(5, 0),
                    Size = UDim2.new(1, -47, 1, 0),
                    BackgroundTransparency = 1,
                    Text = string.upper(tostring(nameText or "CONTROL")),
                    TextColor3 = Theme.Text,
                    TextSize = 12,
                    Font = FONT,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    ZIndex = 6,
                }, row)
                BindColor(label, "TextColor3", "Text")
                row.MouseEnter:Connect(function()
                    Tween(row, {BackgroundTransparency = 0}, 0.12)
                    row.BackgroundColor3 = Theme.Hover
                end)
                row.MouseLeave:Connect(function()
                    Tween(row, {BackgroundTransparency = Theme.RowAlpha or 0}, 0.14)
                    row.BackgroundColor3 = Theme.Row
                end)
                OnTheme(function()
                    row.BackgroundColor3 = Theme.Row
                    row.BackgroundTransparency = Theme.RowAlpha or 0
                    label.TextColor3 = Theme.Text
                end)
                return row, label
            end

            -- BUTTON
            function Section:CreateButton(options)
                options = options or {}
                local row, label = MakeRow(options.Name or "BUTTON", 29)
                label.Size = UDim2.new(1, -10, 1, 0)
                label.TextXAlignment = Enum.TextXAlignment.Center
                local button = Create("TextButton", {
                    Size = UDim2.fromScale(1, 1),
                    BackgroundTransparency = 1,
                    Text = "",
                    AutoButtonColor = false,
                    ZIndex = 7,
                }, row)
                button.Activated:Connect(function()
                    Tween(row, {BackgroundTransparency = 0.2}, 0.08)
                    task.delay(0.1, function()
                        if row.Parent then Tween(row, {BackgroundTransparency = 1}, 0.12) end
                    end)
                    SafeCall(options.Callback)
                    if options.Action then Window:RunAction(options.Action) end
                end)
                Register(options.Name, row, "button",  {options.SearchTerms or options.Keywords or "", options.Description or ""}, options.Icon)
                local API = {}
                function API:SetText(value) label.Text = tostring(value) end
                function API:SetCallback(fn) options.Callback = fn end
                function API:SetAction(name) options.Action = name end
                function API:SetVisible(visible) row.Visible = visible == true; data.RefreshSize() end
                function API:Destroy() row:Destroy(); data.RefreshSize() end
                return API
            end

            -- TOGGLE / MODULE
            function Section:CreateToggle(options)
                options = options or {}
                local enabled = options.Default == true
                local row, label = MakeRow(options.Name or "TOGGLE", 29)
                label.Size = UDim2.new(1, -38, 1, 0)

                local track = Create("Frame", {
                    Position = UDim2.new(1, -30, 0.5, -6),
                    Size = UDim2.fromOffset(23, 12),
                    BackgroundColor3 = Theme.Muted,
                    BorderSizePixel = 0,
                    ZIndex = 7,
                }, row)
                Round(track, 8)
                local dot = Create("Frame", {
                    Position = UDim2.fromOffset(1, 1),
                    Size = UDim2.fromOffset(10, 10),
                    BackgroundColor3 = Color3.fromRGB(235, 237, 240),
                    BorderSizePixel = 0,
                    ZIndex = 8,
                }, track)
                Round(dot, 8)

                local function Update(callCallback)
                    Tween(track, {BackgroundColor3 = enabled and Theme.Accent or Theme.Muted}, 0.12)
                    Tween(dot, {Position = enabled and UDim2.fromOffset(12, 1) or UDim2.fromOffset(1, 1)}, 0.12)
                    if callCallback then
                        SafeCall(options.Callback, enabled)
                        if options.Action then Window:RunAction(options.Action, enabled) end
                    end
                    if options.Flag then Window.Flags[options.Flag] = enabled end
                end

                local click = Create("TextButton", {
                    Size = UDim2.fromScale(1, 1),
                    BackgroundTransparency = 1,
                    Text = "",
                    AutoButtonColor = false,
                    ZIndex = 9,
                }, row)
                click.Activated:Connect(function()
                    enabled = not enabled
                    Update(true)
                end)

                OnTheme(function()
                    track.BackgroundColor3 = enabled and Theme.Accent or Theme.Muted
                end)
                Update(false)
                Register(options.Name, row, "toggle",  {options.SearchTerms or options.Keywords or "", options.Description or ""}, options.Icon)

                local API = {}
                function API:Set(value) enabled = value == true; Update(true) end
                function API:Get() return enabled end
                function API:SetCallback(fn) options.Callback = fn end
                function API:SetAction(name) options.Action = name end
                function API:SetVisible(visible) row.Visible = visible == true; data.RefreshSize() end
                function API:Destroy() row:Destroy(); data.RefreshSize() end
                if options.Flag then Window.Flags[options.Flag] = API end
                return API
            end
            Section.CreateModule = Section.CreateToggle

            -- SLIDER
            function Section:CreateSlider(options)
                options = options or {}
                local minimum = options.Min or 0
                local maximum = options.Max or 100
                local step = options.Increment or 1
                assert(maximum > minimum and step > 0, "Invalid slider range")
                local value = math.clamp(options.Default or minimum, minimum, maximum)

                local sliderHeight = ResponsiveTouchHeight(49, 62)
                local sliderHitboxY = mobileLayout and 36 or 27
                local row = Create("Frame", {
                    Size = UDim2.new(1, 0, 0, sliderHeight),
                    BackgroundTransparency = 1,
                    ZIndex = 5,
                }, data.Body)

                local label = Create("TextLabel", {
                    Position = UDim2.fromOffset(5, 0),
                    Size = UDim2.new(1, -48, 0, 21),
                    BackgroundTransparency = 1,
                    Text = string.upper(options.Name or "SLIDER"),
                    TextColor3 = Theme.Text,
                    TextSize = 12,
                    Font = FONT,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    ZIndex = 6,
                }, row)
                BindColor(label, "TextColor3", "Text")

                local valueText = Create("TextLabel", {
                    Position = UDim2.new(1, -44, 0, 0),
                    Size = UDim2.fromOffset(39, 21),
                    BackgroundTransparency = 1,
                    Text = tostring(value),
                    TextColor3 = Theme.Accent,
                    TextSize = 11,
                    Font = FONT,
                    TextXAlignment = Enum.TextXAlignment.Right,
                    ZIndex = 6,
                }, row)
                BindColor(valueText, "TextColor3", "Accent")

                local hitbox = Create("TextButton", {
                    Position = UDim2.fromOffset(5, sliderHitboxY),
                    Size = UDim2.new(1, -10, 0, mobileLayout and 22 or 18),
                    BackgroundTransparency = 1,
                    Text = "",
                    AutoButtonColor = false,
                    ZIndex = 6,
                }, row)
                local rail = Create("Frame", {
                    Position = UDim2.fromOffset(0, mobileLayout and 8 or 6),
                    Size = UDim2.new(1, 0, 0, 5),
                    BackgroundColor3 = Theme.Muted,
                    BackgroundTransparency = 0.55,
                    BorderSizePixel = 0,
                    ZIndex = 6,
                }, hitbox)
                Round(rail, 4)
                local fill = Create("Frame", {
                    Size = UDim2.new(0, 0, 1, 0),
                    BackgroundColor3 = Theme.Accent,
                    BorderSizePixel = 0,
                    ZIndex = 7,
                }, rail)
                Round(fill, 4)
                local dot = Create("Frame", {
                    Size = UDim2.fromOffset(12, 12),
                    Position = UDim2.new(0, -6, 0.5, -6),
                    BackgroundColor3 = Theme.Text,
                    BorderSizePixel = 0,
                    ZIndex = 8,
                }, rail)
                Round(dot, 8)

                local function SetValue(newValue, callCallback)
                    local steps = math.floor((newValue - minimum) / step + 0.5)
                    value = math.clamp(minimum + steps * step, minimum, maximum)
                    local pct = (value - minimum) / (maximum - minimum)
                    fill.Size = UDim2.new(pct, 0, 1, 0)
                    dot.Position = UDim2.new(pct, -6, 0.5, -6)
                    valueText.Text = tostring(value)
                    if callCallback then
                        SafeCall(options.Callback, value)
                        if options.Action then Window:RunAction(options.Action, value) end
                    end
                    if options.Flag then Window.Flags[options.Flag] = value end
                end

                local function UpdateFromX(x)
                    local width = rail.AbsoluteSize.X
                    if width <= 0 then return end
                    local pct = math.clamp((x - rail.AbsolutePosition.X) / width, 0, 1)
                    SetValue(minimum + pct * (maximum - minimum), true)
                end

                local mouseDragging, activeTouch = false, nil
                hitbox.InputBegan:Connect(function(input)
                    if input.UserInputType == Enum.UserInputType.MouseButton1 then
                        mouseDragging = true
                        UpdateFromX(input.Position.X)
                    elseif input.UserInputType == Enum.UserInputType.Touch then
                        activeTouch = input
                        UpdateFromX(input.Position.X)
                    end
                end)
                Connect(UIS.InputChanged, function(input)
                    if mouseDragging and input.UserInputType == Enum.UserInputType.MouseMovement then
                        UpdateFromX(input.Position.X)
                    end
                end)
                Connect(UIS.TouchMoved, function(input)
                    if activeTouch == input then UpdateFromX(input.Position.X) end
                end)
                Connect(UIS.InputEnded, function(input)
                    if input.UserInputType == Enum.UserInputType.MouseButton1 then mouseDragging = false end
                    if activeTouch == input then activeTouch = nil end
                end)

                OnTheme(function()
                    fill.BackgroundColor3 = Theme.Accent
                    valueText.TextColor3 = Theme.Accent
                    label.TextColor3 = Theme.Text
                    dot.BackgroundColor3 = Theme.Text
                end)

                SetValue(value, false)
                Register(options.Name, row, "slider",  {options.SearchTerms or options.Keywords or "", options.Description or ""}, options.Icon)
                local API = {}
                function API:Set(v) SetValue(v, true) end
                function API:Get() return value end
                function API:SetCallback(fn) options.Callback = fn end
                function API:SetAction(name) options.Action = name end
                function API:SetVisible(visible) row.Visible = visible == true; data.RefreshSize() end
                function API:Destroy() row:Destroy(); data.RefreshSize() end
                if options.Flag then Window.Flags[options.Flag] = API end
                return API
            end

            -- DROPDOWN / SINGLE SELECTOR
            function Section:CreateDropdown(options)
                options = options or {}
                local choices = options.Options or {}
                assert(#choices > 0, "Dropdown requires at least one option")
                local selected = options.Default or choices[1]
                local open = false
                local widget = Create("Frame", {
                    Size = UDim2.new(1, 0, 0, ResponsiveTouchHeight(29, 37)),
                    AutomaticSize = Enum.AutomaticSize.Y,
                    BackgroundTransparency = 1,
                    ZIndex = 5,
                }, data.Body)
                Create("UIListLayout", {Padding = UDim.new(0, 2)}, widget)
                local head = Create("TextButton", {
                    Size = UDim2.new(1, 0, 0, ResponsiveTouchHeight(29, 37)),
                    BackgroundColor3 = Theme.Row,
                    BackgroundTransparency = Theme.RowAlpha,
                    Text = "",
                    AutoButtonColor = false,
                    ZIndex = 6,
                }, widget)
                Round(head, 7)
                local title = Create("TextLabel", {
                    Position = UDim2.fromOffset(5, 0),
                    Size = UDim2.new(0.57, 0, 1, 0),
                    BackgroundTransparency = 1,
                    Text = string.upper(options.Name or "SELECTOR"),
                    TextColor3 = Theme.Text,
                    TextSize = 11,
                    Font = FONT,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    ZIndex = 7,
                }, head)
                BindColor(title, "TextColor3", "Text")
                local selectedText = Create("TextLabel", {
                    Position = UDim2.new(0.57, 0, 0, 0),
                    Size = UDim2.new(0.43, -6, 1, 0),
                    BackgroundTransparency = 1,
                    Text = tostring(selected),
                    TextColor3 = Theme.Accent,
                    TextSize = 11,
                    Font = FONT,
                    TextXAlignment = Enum.TextXAlignment.Right,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    ZIndex = 7,
                }, head)
                BindColor(selectedText, "TextColor3", "Accent")
                local optionsHolder = Create("Frame", {
                    Size = UDim2.new(1, 0, 0, 0),
                    AutomaticSize = Enum.AutomaticSize.Y,
                    BackgroundColor3 = Theme.Header,
                    Visible = false,
                    ZIndex = 9,
                }, widget)
                BindBackground(optionsHolder, "Header")
                Round(optionsHolder, 7)
                Create("UIListLayout", {Padding = UDim.new(0, 1)}, optionsHolder)
                Create("UIPadding", {PaddingTop = UDim.new(0, 3), PaddingBottom = UDim.new(0, 3)}, optionsHolder)
                local optionButtons = {}
                local function RefreshOptions()
                    for _, entry in ipairs(optionButtons) do
                        entry.TextColor3 = entry:GetAttribute("Value") == tostring(selected) and Theme.Accent or Theme.Muted
                    end
                end
                for _, choice in ipairs(choices) do
                    local option = Create("TextButton", {
                        Size = UDim2.new(1, 0, 0, ResponsiveTouchHeight(27, 35)),
                        BackgroundTransparency = 1,
                        Text = string.upper(tostring(choice)),
                        TextColor3 = Theme.Muted,
                        TextSize = 11,
                        Font = FONT,
                        TextXAlignment = Enum.TextXAlignment.Left,
                        AutoButtonColor = false,
                        ZIndex = 10,
                    }, optionsHolder)
                    option:SetAttribute("Value", tostring(choice))
                    Create("UIPadding", {PaddingLeft = UDim.new(0, 7)}, option)
                    table.insert(optionButtons, option)
                    option.Activated:Connect(function()
                        selected = choice
                        selectedText.Text = tostring(choice)
                        open = false
                        optionsHolder.Visible = false
                        RefreshOptions()
                        SafeCall(options.Callback, selected)
                        if options.Action then Window:RunAction(options.Action, selected) end
                        if options.Flag then Window.Flags[options.Flag] = selected end
                    end)
                end
                head.Activated:Connect(function()
                    open = not open
                    optionsHolder.Visible = open
                end)
                OnTheme(function()
                    head.BackgroundColor3 = Theme.Row
                    optionsHolder.BackgroundColor3 = Theme.Header
                    selectedText.TextColor3 = Theme.Accent
                    RefreshOptions()
                end)
                local API = {}
                function API:Set(v, silent)
                    if table.find(choices, v) then
                        selected = v
                        selectedText.Text = tostring(v)
                        RefreshOptions()
                        if not silent then
                            SafeCall(options.Callback, v)
                            if options.Action then Window:RunAction(options.Action, v) end
                        end
                        if options.Flag then Window.Flags[options.Flag] = v end
                    end
                end
                function API:Get() return selected end
                function API:SetCallback(fn) options.Callback = fn end
                function API:SetAction(name) options.Action = name end
                function API:SetVisible(visible) widget.Visible = visible == true; data.RefreshSize() end
                function API:Destroy() widget:Destroy(); data.RefreshSize() end
                Register(options.Name, widget, "dropdown", {options.SearchTerms or options.Keywords or "", options.Description or "", table.concat(choices, " ")}, options.Icon)
                if options.Flag then Window.Flags[options.Flag] = selected end
                return API
            end
            Section.CreateSelector = Section.CreateDropdown
            Section.CreateSelection = Section.CreateDropdown
            Section.AddSelection = Section.CreateDropdown

            -- MULTI SELECTOR
            function Section:CreateMultiSelector(options)
                options = options or {}
                options.Multi = true
                local choices = options.Options or {}
                local selected = type(options.Default) == "table" and table.clone(options.Default) or {}
                local widget = Create("Frame", {
                    Size = UDim2.new(1, 0, 0, ResponsiveTouchHeight(25, 37)),
                    AutomaticSize = Enum.AutomaticSize.Y,
                    BackgroundTransparency = 1,
                    ZIndex = 5,
                }, data.Body)
                Create("UIListLayout", {Padding = UDim.new(0, 2)}, widget)
                local head = Create("TextButton", {
                    Size = UDim2.new(1, 0, 0, ResponsiveTouchHeight(25, 37)),
                    BackgroundColor3 = Theme.Row,
                    BackgroundTransparency = Theme.RowAlpha,
                    Text = "",
                    AutoButtonColor = false,
                    ZIndex = 6,
                }, widget)
                Round(head, 7)
                local title = Create("TextLabel", {
                    Position = UDim2.fromOffset(5, 0),
                    Size = UDim2.new(0.58, 0, 1, 0),
                    BackgroundTransparency = 1,
                    Text = string.upper(options.Name or "MULTI SELECT"),
                    TextColor3 = Theme.Text,
                    TextSize = 11,
                    Font = FONT,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    ZIndex = 7,
                }, head)
                BindColor(title, "TextColor3", "Text")
                local valueText = Create("TextLabel", {
                    Position = UDim2.new(0.58, 0, 0, 0),
                    Size = UDim2.new(0.42, -6, 1, 0),
                    BackgroundTransparency = 1,
                    Text = tostring(#selected) .. " SELECTED",
                    TextColor3 = Theme.Accent,
                    TextSize = 10,
                    Font = FONT,
                    TextXAlignment = Enum.TextXAlignment.Right,
                    ZIndex = 7,
                }, head)
                BindColor(valueText, "TextColor3", "Accent")
                local holder = Create("Frame", {
                    Size = UDim2.new(1, 0, 0, 0),
                    AutomaticSize = Enum.AutomaticSize.Y,
                    BackgroundColor3 = Theme.Header,
                    Visible = false,
                    ZIndex = 9,
                }, widget)
                BindBackground(holder, "Header")
                Round(holder, 7)
                Create("UIListLayout", {Padding = UDim.new(0, 1)}, holder)
                Create("UIPadding", {PaddingTop = UDim.new(0, 3), PaddingBottom = UDim.new(0, 3)}, holder)
                local entries = {}
                local function Has(value) return table.find(selected, value) ~= nil end
                local function Update()
                    valueText.Text = tostring(#selected) .. " SELECTED"
                    for _, entry in ipairs(entries) do
                        entry.TextColor3 = Has(entry:GetAttribute("Value")) and Theme.Accent or Theme.Muted
                    end
                end
                for _, choice in ipairs(choices) do
                    local option = Create("TextButton", {
                        Size = UDim2.new(1, 0, 0, ResponsiveTouchHeight(27, 35)),
                        BackgroundTransparency = 1,
                        Text = string.upper(tostring(choice)),
                        TextColor3 = Theme.Muted,
                        TextSize = 11,
                        Font = FONT,
                        TextXAlignment = Enum.TextXAlignment.Left,
                        AutoButtonColor = false,
                        ZIndex = 10,
                    }, holder)
                    option:SetAttribute("Value", tostring(choice))
                    Create("UIPadding", {PaddingLeft = UDim.new(0, 7)}, option)
                    table.insert(entries, option)
                    option.Activated:Connect(function()
                        local index = table.find(selected, choice)
                        if index then table.remove(selected, index) else table.insert(selected, choice) end
                        Update()
                        SafeCall(options.Callback, table.clone(selected))
                        if options.Action then Window:RunAction(options.Action, table.clone(selected)) end
                        if options.Flag then Window.Flags[options.Flag] = table.clone(selected) end
                    end)
                end
                head.Activated:Connect(function()
                    holder.Visible = not holder.Visible
                end)
                OnTheme(function()
                    head.BackgroundColor3 = Theme.Row
                    holder.BackgroundColor3 = Theme.Header
                    Update()
                end)
                local API = {}
                function API:Get() return table.clone(selected) end
                function API:Set(values, silent)
                    selected = {}
                    if type(values) == "table" then
                        for _, value in ipairs(values) do
                            if table.find(choices, value) then table.insert(selected, value) end
                        end
                    end
                    Update()
                    if not silent then
                        SafeCall(options.Callback, table.clone(selected))
                        if options.Action then Window:RunAction(options.Action, table.clone(selected)) end
                    end
                    if options.Flag then Window.Flags[options.Flag] = table.clone(selected) end
                end
                function API:SetCallback(fn) options.Callback = fn end
                function API:SetAction(name) options.Action = name end
                function API:SetVisible(visible) widget.Visible = visible == true; data.RefreshSize() end
                function API:Destroy() widget:Destroy(); data.RefreshSize() end
                Register(options.Name, widget, "multi selector", {options.SearchTerms or options.Keywords or "", options.Description or "", table.concat(choices, " ")}, options.Icon)
                if options.Flag then Window.Flags[options.Flag] = table.clone(selected) end
                return API
            end
            Section.CreateMultiSelection = Section.CreateMultiSelector
            Section.CreateMultiDropdown = Section.CreateMultiSelector
            Section.AddMultiSelection = Section.CreateMultiSelector

            -- TEXTBOX
            function Section:CreateTextbox(options)
                options = options or {}
                local row = Create("Frame", {Size = UDim2.new(1, 0, 0, ResponsiveTouchHeight(54, 62)), BackgroundTransparency = 1}, data.Body)
                local label = Create("TextLabel", {
                    Size = UDim2.new(1, 0, 0, 19), BackgroundTransparency = 1,
                    Text = string.upper(options.Name or "TEXT INPUT"), TextColor3 = Theme.Text,
                    TextSize = 11, Font = FONT, TextXAlignment = Enum.TextXAlignment.Left,
                }, row)
                BindColor(label, "TextColor3", "Text")
                local input = Create("TextBox", {
                    Position = UDim2.fromOffset(0, 22), Size = UDim2.new(1, 0, 0, ResponsiveTouchHeight(30, 36)),
                    BackgroundColor3 = Theme.Row, BackgroundTransparency = Theme.RowAlpha,
                    Text = options.Default or "", PlaceholderText = options.Placeholder or "Type here...",
                    PlaceholderColor3 = Theme.Muted, TextColor3 = Theme.Text,
                    TextSize = 11, Font = BODY, ClearTextOnFocus = false,
                    TextXAlignment = Enum.TextXAlignment.Left,
                }, row)
                BindBackground(input, "Row")
                BindColor(input, "TextColor3", "Text")
                BindColor(input, "PlaceholderColor3", "Muted")
                Round(input, 7)
                Create("UIPadding", {PaddingLeft = UDim.new(0, 7), PaddingRight = UDim.new(0, 6)}, input)
                input.FocusLost:Connect(function(enterPressed)
                    SafeCall(options.Callback, input.Text, enterPressed)
                    if options.Flag then Window.Flags[options.Flag] = input.Text end
                end)
                local API = {}
                function API:Get() return input.Text end
                function API:Set(value) input.Text = tostring(value) end
                Register(options.Name, row, "text input", {options.SearchTerms or options.Keywords or "", options.Description or "", options.Placeholder or ""}, options.Icon)
                if options.Flag then Window.Flags[options.Flag] = API end
                return API
            end

            -- KEYBIND
            function Section:CreateKeybind(options)
                options = options or {}
                local current = options.Default or Enum.KeyCode.Unknown
                local listening = false
                local row, label = MakeRow(options.Name or "KEYBIND", 29)
                label.Size = UDim2.new(1, -55, 1, 0)
                local keyLabel = Create("TextLabel", {
                    Position = UDim2.new(1, -49, 0, 0), Size = UDim2.fromOffset(44, 25),
                    BackgroundTransparency = 1, Text = current == Enum.KeyCode.Unknown and "NONE" or current.Name,
                    TextColor3 = Theme.Accent, TextSize = 11, Font = FONT,
                    TextXAlignment = Enum.TextXAlignment.Right,
                }, row)
                BindColor(keyLabel, "TextColor3", "Accent")
                local capture = Create("TextButton", {
                    Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
                    Text = "", AutoButtonColor = false, ZIndex = 8,
                }, row)
                capture.Activated:Connect(function()
                    listening = true
                    keyLabel.Text = "PRESS KEY"
                end)
                local API = {}
                function API:Get() return current end
                function API:Set(key)
                    if typeof(key) == "EnumItem" and key.EnumType == Enum.KeyCode then
                        current = key
                        listening = false
                        keyLabel.Text = key.Name
                    end
                end
                Connect(UIS.InputBegan, function(input, processed)
                    if input.UserInputType ~= Enum.UserInputType.Keyboard then return end
                    if listening then
                        if input.KeyCode == Enum.KeyCode.Escape then
                            listening = false
                            keyLabel.Text = current == Enum.KeyCode.Unknown and "NONE" or current.Name
                        else
                            current = input.KeyCode
                            listening = false
                            keyLabel.Text = current.Name
                            SafeCall(options.OnChanged, current)
                        end
                        return
                    end
                    if not processed and input.KeyCode == current and current ~= Enum.KeyCode.Unknown then
                        SafeCall(options.Callback, current)
                    end
                end)
                Register(options.Name, row, "keybind",  {options.SearchTerms or options.Keywords or "", options.Description or ""}, options.Icon)
                return API
            end

            -- COLOR PICKER: HEX INPUT + PRESET SWATCHES
            function Section:CreateColorPicker(options)
                options = options or {}
                local color = options.Default or Theme.Accent
                local row = Create("Frame", {Size = UDim2.new(1, 0, 0, ResponsiveTouchHeight(52, 62)), BackgroundTransparency = 1}, data.Body)
                local label = Create("TextLabel", {
                    Size = UDim2.new(1, 0, 0, 19), BackgroundTransparency = 1,
                    Text = string.upper(options.Name or "CUSTOM COLOR"), TextColor3 = Theme.Text,
                    TextSize = 11, Font = FONT, TextXAlignment = Enum.TextXAlignment.Left,
                }, row)
                BindColor(label, "TextColor3", "Text")
                local preview = Create("Frame", {
                    Position = UDim2.fromOffset(0, 23), Size = UDim2.fromOffset(38, ResponsiveTouchHeight(26, 32)),
                    BackgroundColor3 = color, BorderSizePixel = 0,
                }, row)
                Round(preview, 6)
                local hex = Create("TextBox", {
                    Position = UDim2.fromOffset(45, 23), Size = UDim2.new(1, -45, 0, ResponsiveTouchHeight(26, 32)),
                    BackgroundColor3 = Theme.Row, BackgroundTransparency = Theme.RowAlpha,
                    Text = "#" .. color:ToHex(), PlaceholderText = "#RRGGBB",
                    TextColor3 = Theme.Text, PlaceholderColor3 = Theme.Muted,
                    TextSize = 11, Font = FONT, ClearTextOnFocus = false,
                }, row)
                BindBackground(hex, "Row")
                BindColor(hex, "TextColor3", "Text")
                BindColor(hex, "PlaceholderColor3", "Muted")
                Round(hex, 6)
                local function SetColor(newColor, callback)
                    if typeof(newColor) ~= "Color3" then return end
                    color = newColor
                    preview.BackgroundColor3 = color
                    hex.Text = "#" .. color:ToHex()
                    if callback then SafeCall(options.Callback, color) end
                    if options.Flag then Window.Flags[options.Flag] = color end
                end
                hex.FocusLost:Connect(function()
                    local parsed = HexToColor(hex.Text)
                    if parsed then SetColor(parsed, true) else hex.Text = "#" .. color:ToHex() end
                end)
                local API = {}
                function API:Get() return color end
                function API:Set(value) SetColor(value, true) end
                function API:SetHex(value)
                    local parsed = HexToColor(value)
                    if parsed then SetColor(parsed, true); return true end
                    return false
                end
                Register(options.Name, row, "color picker",  {options.SearchTerms or options.Keywords or "", options.Description or ""}, options.Icon)
                return API
            end

            -- LABEL / PARAGRAPH / DIVIDER / PROGRESS
            function Section:CreateLabel(text, iconValue)
                local label = Create("TextLabel", {
                    Size = UDim2.new(1, 0, 0, 22), BackgroundTransparency = 1,
                    Text = tostring(text or "LABEL"), TextColor3 = Theme.Text,
                    TextSize = 11, Font = BODY, TextXAlignment = Enum.TextXAlignment.Left,
                }, data.Body)
                BindColor(label, "TextColor3", "Text")
                Register(text, label, "label", nil, iconValue)
                local API = {}
                function API:SetText(value) label.Text = tostring(value) end
                return API
            end

            function Section:CreateParagraph(options)
                options = options or {}
                local row = Create("Frame", {
                    Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
                    BackgroundTransparency = 1,
                }, data.Body)
                Create("UIListLayout", {Padding = UDim.new(0, 2)}, row)
                local heading = Create("TextLabel", {
                    Size = UDim2.new(1, 0, 0, 18), BackgroundTransparency = 1,
                    Text = string.upper(options.Title or "INFO"), TextColor3 = Theme.Text,
                    TextSize = 11, Font = FONT, TextXAlignment = Enum.TextXAlignment.Left,
                }, row)
                BindColor(heading, "TextColor3", "Text")
                local desc = Create("TextLabel", {
                    Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
                    BackgroundTransparency = 1, Text = options.Content or "",
                    TextColor3 = Theme.Muted, TextSize = 11, Font = BODY,
                    TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left,
                    TextYAlignment = Enum.TextYAlignment.Top,
                }, row)
                BindColor(desc, "TextColor3", "Muted")
                local API = {}
                function API:SetContent(value) desc.Text = tostring(value) end
                Register(options.Title or "Paragraph", row, "paragraph", options.Content, options.Icon)
                return API
            end

            function Section:CreateDivider()
                local line = Create("Frame", {
                    Size = UDim2.new(1, 0, 0, 1),
                    BackgroundColor3 = Theme.Border,
                    BorderSizePixel = 0,
                }, data.Body)
                BindBackground(line, "Border")
                return line
            end

            function Section:CreateProgress(options)
                options = options or {}
                local row = Create("Frame", {Size = UDim2.new(1, 0, 0, 35), BackgroundTransparency = 1}, data.Body)
                local label = Create("TextLabel", {
                    Size = UDim2.new(1, 0, 0, 16), BackgroundTransparency = 1,
                    Text = string.upper(options.Name or "PROGRESS"),
                    TextColor3 = Theme.Text, TextSize = 11, Font = FONT,
                    TextXAlignment = Enum.TextXAlignment.Left,
                }, row)
                BindColor(label, "TextColor3", "Text")
                local rail = Create("Frame", {
                    Position = UDim2.fromOffset(0, 22), Size = UDim2.new(1, 0, 0, 5),
                    BackgroundColor3 = Theme.Row, BorderSizePixel = 0,
                }, row)
                BindBackground(rail, "Row")
                Round(rail, 4)
                local fill = Create("Frame", {
                    Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = Theme.Accent,
                    BorderSizePixel = 0,
                }, rail)
                BindColor(fill, "BackgroundColor3", "Accent")
                Round(fill, 4)
                local API = {}
                function API:Set(value)
                    value = math.clamp(tonumber(value) or 0, 0, 100)
                    Tween(fill, {Size = UDim2.new(value / 100, 0, 1, 0)}, 0.15)
                end
                API:Set(options.Default or 0)
                Register(options.Name or "Progress", row, "progress",  {options.SearchTerms or options.Keywords or "", options.Description or ""}, options.Icon)
                return API
            end

            -- Consistent shortcuts.
            Section.AddButton = Section.CreateButton
            Section.AddToggle = Section.CreateToggle
            Section.AddModule = Section.CreateModule
            Section.AddSlider = Section.CreateSlider
            Section.AddDropdown = Section.CreateDropdown
            Section.AddSelector = Section.CreateDropdown
            Section.AddMultiSelector = Section.CreateMultiSelector
            Section.AddMultiSelection = Section.CreateMultiSelector
            Section.AddMultiDropdown = Section.CreateMultiSelector
            Section.AddTextbox = Section.CreateTextbox
            Section.AddKeybind = Section.CreateKeybind
            Section.AddColorPicker = Section.CreateColorPicker
            Section.AddLabel = Section.CreateLabel
            Section.AddParagraph = Section.CreateParagraph
            Section.AddDivider = Section.CreateDivider
            Section.AddProgress = Section.CreateProgress

            return Section
        end

        Tab.CreateSection = Tab.CreateSection
        Tab.AddSection = Tab.CreateSection
        return Tab
    end

    --====================================================
    -- IMPROVED GLOBAL SEARCH PANEL
    --====================================================

    function Window:GetSearchPanel()
        return SearchPanel
    end

    function Window:CreateSearchPanel(name)
        if SearchPanel then return SearchPanel end

        local data = CreatePanel(name or "SEARCH", "search")
        local inputRow = Create("Frame", {
            Size = UDim2.new(1, 0, 0, ResponsiveTouchHeight(28, 38)),
            BackgroundTransparency = 1,
        }, data.Body)

        local box = Create("TextBox", {
            Size = UDim2.new(1, -29, 1, 0),
            BackgroundColor3 = Theme.Row,
            BackgroundTransparency = Theme.RowAlpha or 0,
            BorderSizePixel = 0,
            Text = "",
            PlaceholderText = "Search all panels...",
            PlaceholderColor3 = Theme.Muted,
            TextColor3 = Theme.Text,
            TextSize = 11,
            Font = BODY,
            ClearTextOnFocus = false,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
        }, inputRow)
        Round(box, 7)
        Create("UIPadding", {
            PaddingLeft = UDim.new(0, 7),
            PaddingRight = UDim.new(0, 7),
        }, box)

        local clear = Create("TextButton", {
            Position = UDim2.new(1, -25, 0, 0),
            Size = UDim2.fromOffset(25, ResponsiveTouchHeight(28, 38)),
            BackgroundColor3 = Theme.Row,
            BackgroundTransparency = Theme.RowAlpha or 0,
            BorderSizePixel = 0,
            Text = "×",
            TextColor3 = Theme.Muted,
            TextSize = 17,
            Font = BOLD,
            AutoButtonColor = false,
        }, inputRow)
        Round(clear, 7)

        local status = Create("TextLabel", {
            Size = UDim2.new(1, 0, 0, 18),
            BackgroundTransparency = 1,
            Text = "TYPE TO SEARCH ALL PANELS",
            TextColor3 = Theme.Muted,
            TextSize = 9,
            Font = BOLD,
            TextXAlignment = Enum.TextXAlignment.Left,
        }, data.Body)

        local results = Create("Frame", {
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
        }, data.Body)
        Create("UIListLayout", {
            Padding = UDim.new(0, 3),
            SortOrder = Enum.SortOrder.LayoutOrder,
        }, results)

        local resultRows = {}
        local currentResults = {}
        local MAX_RESULTS = 40

        local function ClearResults()
            for _, object in ipairs(resultRows) do
                if object and object.Parent then object:Destroy() end
            end
            table.clear(resultRows)
            table.clear(currentResults)
        end

        local function ShowHint(message)
            local hint = Create("TextLabel", {
                Size = UDim2.new(1, 0, 0, 36),
                BackgroundTransparency = 1,
                Text = message,
                TextColor3 = Theme.Muted,
                TextSize = 10,
                Font = BODY,
                TextWrapped = true,
                TextXAlignment = Enum.TextXAlignment.Left,
            }, results)
            table.insert(resultRows, hint)
        end

        local function RevealRecord(record)
            local target = record.Tab
            if not target or not target.Panel or not target.Panel.Parent then return end

            target.Visible = true
            if mobileLayout then SetMobileActivePanel(target) end
            target.Panel.Visible = true

            if target.Collapsed then
                target.Collapsed = false
                if target.CollapseButton then
                    target.CollapseButton.Text = "−"
                end
                target.RefreshSize()
            end

            -- Bring the matched category into view first, then calculate
            -- the row's vertical offset after Roblox has updated layout.
            Workspace.CanvasPosition = Vector2.new(math.max(0, target.X - 18), 0)

            task.defer(function()
                if not target.Panel.Parent or not record.Row or not record.Row.Parent then
                    return
                end

                RunService.Heartbeat:Wait()

                local y = record.Row.AbsolutePosition.Y
                    - target.Body.AbsolutePosition.Y
                    + target.Body.CanvasPosition.Y

                local maxScroll = math.max(
                    0,
                    target.Body.CanvasSize.Y.Offset - target.Body.AbsoluteSize.Y
                )

                target.Body.CanvasPosition = Vector2.new(
                    0,
                    math.clamp(y - 10, 0, maxScroll)
                )

                if record.Row:IsA("Frame") then
                    Tween(record.Row, {
                        BackgroundColor3 = Theme.Accent,
                        BackgroundTransparency = 0.62,
                    }, 0.12)
                    task.delay(0.65, function()
                        if record.Row and record.Row.Parent then
                            Tween(record.Row, {
                                BackgroundColor3 = Theme.Row,
                                BackgroundTransparency = Theme.RowAlpha or 0,
                            }, 0.22)
                        end
                    end)
                end
            end)
        end

        local function Update(query)
            ClearResults()
            if mobileLayout and NormalizeSearchText(query) ~= "" then
                SetMobileActivePanel(data)
            end
            ApplyLiveModuleFilter(query)

            local normalized = NormalizeSearchText(query)
            if normalized == "" then
                status.Text = "TYPE TO SEARCH ALL PANELS"
                ShowHint("Search control names, categories, sections, control types or keywords.\nTry: type:toggle, tab:render, section:settings")
                data.RefreshSize()
                return
            end

            local ranked = {}
            for _, record in ipairs(SearchRecords) do
                local score = ScoreSearchRecord(record, normalized)
                if score then
                    table.insert(ranked, {
                        Record = record,
                        Score = score,
                    })
                end
            end

            table.sort(ranked, function(a, b)
                if a.Score == b.Score then
                    local at = string.lower(a.Record.Tab.Name)
                    local bt = string.lower(b.Record.Tab.Name)
                    if at == bt then
                        return string.lower(a.Record.Name) < string.lower(b.Record.Name)
                    end
                    return at < bt
                end
                return a.Score > b.Score
            end)

            local total = #ranked
            status.Text = string.format(
                "%d RESULT%s%s",
                total,
                total == 1 and "" or "S",
                total > MAX_RESULTS and ("  •  SHOWING FIRST " .. MAX_RESULTS) or ""
            )

            if total == 0 then
                ShowHint("NO MATCHES FOUND\nTry fewer words or use tab:, type: or section: filters.")
            else
                for index = 1, math.min(total, MAX_RESULTS) do
                    local record = ranked[index].Record
                    local result = Create("TextButton", {
                        Size = UDim2.new(1, 0, 0, ResponsiveTouchHeight(27, 36)),
                        BackgroundColor3 = Theme.Row,
                        BackgroundTransparency = Theme.RowAlpha or 0,
                        BorderSizePixel = 0,
                        Text = string.upper(string.format(
                            "%s  /  %s  /  %s",
                            record.Tab.Name,
                            record.Section ~= "" and record.Section or "GENERAL",
                            record.Name
                        )),
                        TextColor3 = Theme.Text,
                        TextSize = 9,
                        Font = FONT,
                        TextXAlignment = Enum.TextXAlignment.Left,
                        TextTruncate = Enum.TextTruncate.AtEnd,
                        AutoButtonColor = false,
                    }, results)
                    Round(result, 6)
                    Create("UIPadding", {
                        PaddingLeft = UDim.new(0, 6),
                        PaddingRight = UDim.new(0, 5),
                    }, result)
                    table.insert(resultRows, result)
                    table.insert(currentResults, record)

                    result.MouseEnter:Connect(function()
                        result.BackgroundColor3 = Theme.Hover
                        result.BackgroundTransparency = 0
                    end)
                    result.MouseLeave:Connect(function()
                        result.BackgroundColor3 = Theme.Row
                        result.BackgroundTransparency = Theme.RowAlpha or 0
                    end)
                    result.Activated:Connect(function()
                        RevealRecord(record)
                    end)
                end
            end

            data.RefreshSize()
        end

        RefreshSearchResults = Update

        Connect(box:GetPropertyChangedSignal("Text"), function()
            Update(box.Text)
        end)

        clear.Activated:Connect(function()
            box.Text = ""
            box:CaptureFocus()
        end)

        OnTheme(function()
            box.BackgroundColor3 = Theme.Row
            box.BackgroundTransparency = Theme.RowAlpha or 0
            box.TextColor3 = Theme.Text
            box.PlaceholderColor3 = Theme.Muted
            clear.BackgroundColor3 = Theme.Row
            clear.TextColor3 = Theme.Muted
            status.TextColor3 = Theme.Muted
            for _, object in ipairs(resultRows) do
                if object:IsA("TextButton") then
                    object.BackgroundColor3 = Theme.Row
                    object.TextColor3 = Theme.Text
                elseif object:IsA("TextLabel") then
                    object.TextColor3 = Theme.Muted
                end
            end
        end)

        SearchPanel = {
            Name = data.Name,
            Data = data,
            Input = box,
            Status = status,
            Update = Update,
            GetResults = function()
                local names = {}
                for _, record in ipairs(currentResults) do
                    table.insert(names, {
                        Tab = record.Tab.Name,
                        Section = record.Section,
                        Name = record.Name,
                        Type = record.Kind,
                    })
                end
                return names
            end,
            Clear = function()
                box.Text = ""
            end,
            Focus = function()
                box:CaptureFocus()
            end,
            SetQuery = function(_, value)
                box.Text = tostring(value or "")
            end,
        }

        Update("")
        return SearchPanel
    end

    function Window:Search(query)
        if not SearchPanel then
            self:CreateSearchPanel("SEARCH")
        end
        local value = tostring(query or "")
        if SearchPanel.Input.Text ~= value then
            SearchPanel.Input.Text = value
        else
            SearchPanel.Update(value)
        end
        return SearchPanel:GetResults()
    end

    --====================================================
    -- WINDOW-LEVEL PANEL MANAGEMENT
    --====================================================

    function Window:SetTabVisible(name, visible)
        for _, panel in ipairs(Panels) do
            if string.lower(panel.Name) == string.lower(tostring(name)) then
                panel.Visible = visible == true
                if mobileLayout then
                    if panel.Visible then
                        SetMobileActivePanel(panel)
                    elseif mobileActivePanel == panel then
                        local nextPanel = nil
                        for _, candidate in ipairs(Panels) do
                            if candidate.Visible and candidate.SearchMatch ~= false then
                                nextPanel = candidate
                                break
                            end
                        end
                        if nextPanel then SetMobileActivePanel(nextPanel) end
                    else
                        panel.Panel.Visible = false
                        UpdateMobileNav()
                    end
                else
                    local queryActive = SearchPanel and NormalizeSearchText(SearchPanel.Input.Text) ~= ""
                    panel.Panel.Visible = panel.Visible and (not queryActive or panel.SearchMatch ~= false)
                    UpdateMobileNav()
                end
                return true
            end
        end
        return false
    end

    function Window:ToggleTab(name)
        for _, panel in ipairs(Panels) do
            if string.lower(panel.Name) == string.lower(tostring(name)) then
                return self:SetTabVisible(name, not panel.Visible)
            end
        end
        return false
    end

    function Window:MoveTab(name, index)
        local target
        for _, panel in ipairs(Panels) do
            if string.lower(panel.Name) == string.lower(tostring(name)) then target = panel break end
        end
        if not target then return false end
        table.remove(Panels, table.find(Panels, target))
        index = math.clamp(math.floor(tonumber(index) or 1), 1, #Panels + 1)
        table.insert(Panels, index, target)
        self:ArrangeTabs()
        return true
    end

    function Window:SetTabPosition(name, x, y)
        for _, panel in ipairs(Panels) do
            if string.lower(panel.Name) == string.lower(tostring(name)) then
                panel.X, panel.Y = tonumber(x) or panel.X, tonumber(y) or panel.Y
                panel.Panel.Position = UDim2.fromOffset(panel.X, panel.Y)
                UpdateCanvas()
                return true
            end
        end
        return false
    end

    function Window:GetTabPosition(name)
        for _, panel in ipairs(Panels) do
            if string.lower(panel.Name) == string.lower(tostring(name)) then
                return panel.X, panel.Y
            end
        end
    end

    function Window:ArrangeTabs()
        if mobileLayout then
            RefreshResponsiveLayout()
            return true
        end
        local x = 24
        for _, panel in ipairs(Panels) do
            panel.X = x
            panel.Y = panelTop
            panel.Panel.Position = UDim2.fromOffset(x, panelTop)
            if panel.RefreshSize then panel.RefreshSize() end
            x += panel.Width + panelGap
        end
        nextPanelX = x
        UpdateCanvas()
        return true
    end

    function Window:ShowAllTabs()
        for _, panel in ipairs(Panels) do panel.Visible = true end
        if mobileLayout then
            if not mobileActivePanel or not mobileActivePanel.Visible then
                mobileActivePanel = Panels[1]
            end
            SetMobileActivePanel(mobileActivePanel)
        else
            for _, panel in ipairs(Panels) do panel.Panel.Visible = true end
        end
    end

    function Window:SelectTab(name)
        for _, panel in ipairs(Panels) do
            if string.lower(panel.Name) == string.lower(tostring(name)) then
                panel.Visible = true
                if mobileLayout then
                    SetMobileActivePanel(panel)
                else
                    panel.Panel.Visible = true
                    Workspace.CanvasPosition = Vector2.new(math.max(0, panel.X - 25), 0)
                end
                return true
            end
        end
        return false
    end

    function Window:GetTabs()
        local names = {}
        for _, panel in ipairs(Panels) do table.insert(names, panel.Name) end
        return names
    end

    --====================================================
    -- NOTIFICATIONS
    --====================================================

    local ToastHolder = Create("Frame", {
        Position = UDim2.new(1, -235, 0, 14),
        Size = UDim2.fromOffset(220, 270),
        BackgroundTransparency = 1,
        ZIndex = 100,
    }, Screen)
    Create("UIListLayout", {
        Padding = UDim.new(0, 6),
        HorizontalAlignment = Enum.HorizontalAlignment.Right,
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, ToastHolder)

    local toastOrder = 0
    function Window:Notify(options)
        options = options or {}
        toastOrder += 1
        local toast = Create("Frame", {
            Size = UDim2.new(1, 0, 0, 53),
            BackgroundColor3 = Theme.Panel,
            BorderSizePixel = 0,
            LayoutOrder = -toastOrder,
            ZIndex = 101,
        }, ToastHolder)
        Round(toast, 9)
        local stroke = Create("UIStroke", {Color = Theme.Border, Transparency = 0.2}, toast)
        BindStroke(stroke)
        local title = Create("TextLabel", {
            Position = UDim2.fromOffset(9, 5), Size = UDim2.new(1, -18, 0, 17),
            BackgroundTransparency = 1, Text = options.Title or Window.Brand,
            TextColor3 = Theme.Accent, TextSize = 12, Font = FONT,
            TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 102,
        }, toast)
        BindColor(title, "TextColor3", "Accent")
        local body = Create("TextLabel", {
            Position = UDim2.fromOffset(9, 22), Size = UDim2.new(1, -18, 0, 23),
            BackgroundTransparency = 1, Text = options.Content or "Notification",
            TextColor3 = Theme.Text, TextSize = 11, Font = BODY,
            TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left,
            TextYAlignment = Enum.TextYAlignment.Top, ZIndex = 102,
        }, toast)
        BindColor(body, "TextColor3", "Text")
        task.delay(options.Duration or 3, function()
            if toast.Parent then
                Tween(toast, {BackgroundTransparency = 1}, 0.18)
                task.wait(0.2)
                if toast.Parent then toast:Destroy() end
            end
        end)
        return toast
    end

    --====================================================
    -- KEYBOARD TOGGLE / FPS / PING / CLEANUP
    --====================================================

    local toggleKey = config.ToggleKey or Enum.KeyCode.RightShift

    function Window:SetToggleKey(key)
        if typeof(key) ~= "EnumItem" or key.EnumType ~= Enum.KeyCode then return false end
        toggleKey = key
        return true
    end

    function Window:Toggle()
        windowVisible = not windowVisible
        Overlay.Visible = windowVisible
        Workspace.Visible = windowVisible
        ToastHolder.Visible = windowVisible
        mobileNav.Visible = mobileLayout and windowVisible
        mobileToggleButton.Visible = mobileLayout
        mobileToggleButton.Text = windowVisible and "×" or "☰"
    end

    -- Connect this after Window:Toggle is defined. This avoids reading a
    -- method from the Window table before Luau has seen its declaration.
    mobileToggleButton.Activated:Connect(function()
        Window:Toggle()
    end)

    Connect(UIS.InputBegan, function(input, processed)
        if processed then return end
        if input.KeyCode == Enum.KeyCode.F
            and (UIS:IsKeyDown(Enum.KeyCode.LeftControl) or UIS:IsKeyDown(Enum.KeyCode.RightControl)) then
            if not SearchPanel then Window:CreateSearchPanel("SEARCH") end
            SearchPanel.Input:CaptureFocus()
            return
        end
        if input.KeyCode == toggleKey then
            Window:Toggle()
        end
    end)

    -- Optional top-right status text. The three screenshot toggles control it.
    local displayConfig = type(config.DisplayOptions) == "table" and config.DisplayOptions or {}
    local displayOptions = {
        FPS = displayConfig.FPS ~= false,
        Ping = displayConfig.Ping ~= false,
        Branding = displayConfig.Branding ~= false,
    }
    local brandingText = string.upper(tostring(config.BrandingText or (Window.Brand .. " CLIENT")))
    local latestFPS = "--"
    local latestPing = "--"

    local watermark = Create("TextLabel", {
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -12, 0, 9),
        Size = UDim2.fromOffset(280, 18),
        BackgroundTransparency = 1,
        Text = brandingText,
        TextColor3 = Theme.Muted,
        TextSize = 11,
        Font = FONT,
        TextXAlignment = Enum.TextXAlignment.Right,
        ZIndex = 20,
    }, Screen)
    BindColor(watermark, "TextColor3", "Muted")

    local function RefreshWatermark()
        local parts = {}
        if displayOptions.Branding then
            table.insert(parts, brandingText)
        end
        if displayOptions.FPS then
            table.insert(parts, "FPS " .. latestFPS)
        end
        if displayOptions.Ping then
            table.insert(parts, "PING " .. latestPing)
        end
        watermark.Text = table.concat(parts, "  |  ")
        watermark.Visible = not mobileLayout and #parts > 0
    end

    function Window:SetDisplayOption(option, enabled)
        local key = string.lower(tostring(option or ""))
        if key == "fps" or key == "showfps" or key == "show-fps" then
            key = "FPS"
        elseif key == "ping" or key == "showping" or key == "show-ping" then
            key = "Ping"
        elseif key == "branding" or key == "showbranding" or key == "show-branding" then
            key = "Branding"
        else
            return false
        end
        displayOptions[key] = enabled == true
        RefreshWatermark()
        return true
    end

    function Window:GetDisplayOption(option)
        local key = string.lower(tostring(option or ""))
        if key == "fps" or key == "showfps" or key == "show-fps" then
            return displayOptions.FPS
        elseif key == "ping" or key == "showping" or key == "show-ping" then
            return displayOptions.Ping
        elseif key == "branding" or key == "showbranding" or key == "show-branding" then
            return displayOptions.Branding
        end
        return nil
    end

    local function RefreshSmallScreenOverlays()
        RefreshWatermark()
        if mobileLayout then
            ToastHolder.Position = UDim2.new(1, -232, 1, -280)
        else
            ToastHolder.Position = UDim2.new(1, -235, 0, 14)
        end
    end
    Connect(Workspace:GetPropertyChangedSignal("AbsoluteSize"), function()
        task.defer(RefreshSmallScreenOverlays)
    end)
    task.defer(RefreshSmallScreenOverlays)

    local fpsFrames = 0
    local fpsStart = os.clock()
    Connect(RunService.RenderStepped, function()
        fpsFrames += 1
        local now = os.clock()
        if now - fpsStart >= 0.5 then
            local fps = math.floor(fpsFrames / (now - fpsStart) + 0.5)
            fpsFrames = 0
            fpsStart = now
            latestFPS = tostring(fps)
            local ping = "--"
            pcall(function()
                local item = Stats:FindFirstChild("Data Ping", true)
                if item then
                    local value = tonumber(tostring(item:GetValueString()):match("[%d%.]+"))
                    if value then ping = tostring(math.floor(value + 0.5)) .. "ms" end
                end
            end)
            latestPing = ping
            RefreshWatermark()
        end
    end)

    function Window:Destroy()
        if Destroyed then return end
        Destroyed = true
        for _, connection in ipairs(Connections) do
            pcall(function() connection:Disconnect() end)
        end
        Screen:Destroy()
    end

    -- aliases and optional search panel
    Window.AddTab = Window.CreateTab
    Window.CreateSearch = Window.CreateSearchPanel

    OnTheme(function()
        watermark.TextColor3 = Theme.Muted
        UpdateMobileNav()
    end)

    return Window
end

--========================================================
-- ZINC v1.5.1 | YOUR CUSTOM UI STARTS HERE
--========================================================
-- This is the only part you need to edit to build your UI.
-- The library above already contains the window system, mobile layout,
-- global search, themes, notifications, controls, and icon support.
--
-- BASIC STRUCTURE:
--   Window -> Tab -> Section -> Controls
--
-- You can create as many tabs and sections as your project needs.
-- There is NO built-in CLIENT/CORE panel and no pre-made feature list.
-- The SEARCH panel is created automatically and searches every control
-- you add to every tab.
--========================================================

-- OPTIONAL LUCIDE ICON SETUP
-- To use Lucide names such as "house", "search", "gamepad-2", or
-- "shield-check", upload the generated atlas PNG to Roblox and set its
-- asset ID below. Paste the generated icon map entries into the table.
-- This setup is optional. Roblox image asset IDs and text/glyph icons
-- can still be used without a Lucide atlas.

local ZINC_LUCIDE_ATLAS = nil -- Example: "rbxassetid://1234567890"
local ZINC_LUCIDE_ICON_MAP = {
    -- Paste generated entries here, for example:
    -- ["house"] = Vector2.new(0, 0),
}

-- CREATE YOUR WINDOW
local Window = Zinc:CreateWindow({
    Name = "My UI",                         -- Name shown by the library
    Theme = "Zinc",                         -- Zinc, Dark, Light, Coffee, Purple
    ToggleKey = Enum.KeyCode.RightShift,     -- PC show/hide key
    MobileBreakpoint = 760,                  -- Switch to mobile layout below this width
    BrandingText = "MY UI",
    DisplayOptions = {
        FPS = false,
        Ping = false,
        Branding = false,
    },
    LucideAtlas = ZINC_LUCIDE_ATLAS,
    LucideIconMap = ZINC_LUCIDE_ICON_MAP,
})

-- Keep global search enabled. It automatically indexes tabs, sections,
-- and controls that you create below this line.
Window:CreateSearchPanel("SEARCH")

--========================================================
-- ADD YOUR OWN TABS AND CONTROLS BELOW
--========================================================
-- Starter example:
-- Rename this tab/section, replace its controls, or delete this example
-- and create your own tabs using the same pattern.

local HomeTab = Window:CreateTab("HOME", "house")
local HomeSection = HomeTab:CreateSection("GET STARTED")

HomeSection:CreateParagraph({
    Title = "Your UI starts here",
    Content = "Rename this tab and section, then add your own buttons, toggles, sliders, and other controls below.",
})

-- EXAMPLE: BUTTON
HomeSection:CreateButton({
    Name = "Example button",
    Callback = function()
        Window:Notify({
            Title = "Button clicked",
            Content = "Replace this callback with your own code.",
            Duration = 2,
        })
    end,
})

-- EXAMPLE: TOGGLE
HomeSection:CreateToggle({
    Name = "Example toggle",
    Default = false,
    Callback = function(enabled)
        print("Example toggle:", enabled)
        -- Put the code you want to run when the toggle changes here.
    end,
})

--========================================================
-- COPY-AND-EDIT CONTROL EXAMPLES
--========================================================
-- Uncomment the examples you need, or copy them into another section.
-- These are all UI controls; put your own game code inside callbacks.

-- SLIDER:
-- HomeSection:CreateSlider({
--     Name = "Walk speed setting",
--     Min = 0,
--     Max = 100,
--     Increment = 1,
--     Default = 16,
--     Callback = function(value)
--         print("Slider value:", value)
--     end,
-- })

-- DROPDOWN (one choice):
-- HomeSection:CreateDropdown({
--     Name = "Choose a mode",
--     Options = {"Easy", "Normal", "Hard"},
--     Default = "Normal",
--     Callback = function(choice)
--         print("Selected:", choice)
--     end,
-- })

-- MULTI-SELECT (more than one choice):
-- HomeSection:CreateMultiSelector({
--     Name = "Choose options",
--     Options = {"Option A", "Option B", "Option C"},
--     Default = {"Option A"},
--     Callback = function(selectedItems)
--         print("Selected options:", table.concat(selectedItems, ", "))
--     end,
-- })

-- TEXTBOX:
-- HomeSection:CreateTextbox({
--     Name = "Your text",
--     Placeholder = "Type something...",
--     Default = "",
--     Callback = function(value, enterPressed)
--         print("Entered:", value, enterPressed)
--     end,
-- })

-- KEYBIND:
-- HomeSection:CreateKeybind({
--     Name = "Example keybind",
--     Default = Enum.KeyCode.G,
--     Callback = function(key)
--         print("Pressed:", key.Name)
--     end,
-- })

-- COLOR PICKER:
-- HomeSection:CreateColorPicker({
--     Name = "Choose a color",
--     Default = Color3.fromRGB(180, 180, 190),
--     Callback = function(color)
--         print("Picked color:", color)
--     end,
-- })

-- LABEL:
-- HomeSection:CreateLabel("A simple line of text", "info")

-- PARAGRAPH:
-- HomeSection:CreateParagraph({
--     Title = "Information",
--     Content = "Put a longer description here.",
-- })

-- DIVIDER:
-- HomeSection:CreateDivider()

-- PROGRESS BAR:
-- local Progress = HomeSection:CreateProgress({
--     Name = "Loading progress",
--     Default = 25,
-- })
-- Progress:Set(75) -- Set the progress to a number from 0 to 100.

--========================================================
-- ADD MORE TABS LIKE THIS
--========================================================
-- local SettingsTab = Window:CreateTab("SETTINGS", "settings")
-- local SettingsSection = SettingsTab:CreateSection("Preferences")
-- SettingsSection:CreateToggle({
--     Name = "Enable option",
--     Default = true,
--     Callback = function(enabled)
--         print("Option enabled:", enabled)
--     end,
-- })

-- Arrange your panels neatly on desktop. On phones, Zinc switches to
-- its mobile navigation and touch-friendly panel layout automatically.
Window:ArrangeTabs()

print("Zinc v1.5.1 customizable standalone loaded.")

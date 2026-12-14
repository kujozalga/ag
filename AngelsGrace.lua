-- Angels Grace | Standalone Holy Automation Panel
-- One tab, one master switch. Dry run defaults ON.

--[[ T009_RESPONSIVE_LAYOUT_BEGIN ]]
-- Pure geometry used by the production window and by deterministic layout checks.
-- A narrow viewport uses compact horizontal navigation and stacked content columns;
-- a wider viewport preserves the original 140 px sidebar and two-column layout.

-- The AG label remains visible behind each independently configured image. A
-- failed or empty image therefore cannot erase the fallback, while a loaded
-- tribute image renders above it.
local function calculateLogoLayerState(hasAsset)
    return {
        fallbackVisible = true,
        fallbackZIndex = 1,
        imageVisible = hasAsset == true,
        imageZIndex = 2,
    }
end

-- The visible 42 x 22 switch remains unchanged inside a 44 x 44 hit target.
local function calculateToggleGeometry()
    return {
        hitWidth = 44,
        hitHeight = 44,
        visualWidth = 42,
        visualHeight = 22,
        knobSize = 16,
    }
end

-- The closed-state rate control grows for the measured one-line label while
-- remaining inside the viewport's 16 px outer inset.
local function calculateClosedRateLayout(viewportWidth, textWidth)
    local safeViewportWidth = math.max(1, tonumber(viewportWidth) or 1)
    local safeTextWidth = math.max(0, tonumber(textWidth) or 0)
    local minimumWidth = 170
    local maximumWidth = math.min(300, math.max(1, safeViewportWidth - 32))
    local desiredWidth = math.max(minimumWidth, safeTextWidth + 54)
    local width = math.min(maximumWidth, desiredWidth)
    return {
        width = width,
        labelWidth = math.max(1, width - 58),
        maximumWidth = maximumWidth,
    }
end

-- Converts a desired root center into an offset that respects reserved and
-- viewport-safe bounds. Production dragging uses this same function.
local function calculateClampedRootPosition(viewportWidth, viewportHeight, rootWidth, rootHeight,
    minimumX, minimumY, maximumX, maximumY, desiredCenterX, desiredCenterY)
    local function clamp(value, minimum, maximum)
        if maximum < minimum then maximum = minimum end
        if value < minimum then return minimum end
        if value > maximum then return maximum end
        return value
    end

    local safeViewportWidth = math.max(1, tonumber(viewportWidth) or 1)
    local safeViewportHeight = math.max(1, tonumber(viewportHeight) or 1)
    local safeRootWidth = math.max(1, tonumber(rootWidth) or 1)
    local safeRootHeight = math.max(1, tonumber(rootHeight) or 1)
    local safeMinimumX = math.max(0, tonumber(minimumX) or 0)
    local safeMinimumY = math.max(0, tonumber(minimumY) or 0)
    local safeMaximumX = math.max(safeMinimumX, tonumber(maximumX) or safeMinimumX)
    local safeMaximumY = math.max(safeMinimumY, tonumber(maximumY) or safeMinimumY)
    local desiredX = tonumber(desiredCenterX) or safeViewportWidth / 2
    local desiredY = tonumber(desiredCenterY) or safeViewportHeight / 2
    local left = clamp(desiredX - safeRootWidth / 2, safeMinimumX, safeMaximumX)
    local top = clamp(desiredY - safeRootHeight / 2, safeMinimumY, safeMaximumY)
    local centerX = left + safeRootWidth / 2
    local centerY = top + safeRootHeight / 2

    return {
        left = left,
        top = top,
        centerX = centerX,
        centerY = centerY,
        offsetX = centerX - safeViewportWidth / 2,
        offsetY = centerY - safeViewportHeight / 2,
    }
end

local function calculateResponsiveLayout(viewportWidth, viewportHeight, preferredWidth, preferredHeight)
    local function positiveNumberOrDefault(value, fallback)
        local number = tonumber(value)
        if not number or number ~= number or number == math.huge or number == -math.huge or number <= 0 then
            return fallback
        end
        return number
    end

    local safeViewportWidth = positiveNumberOrDefault(viewportWidth, 1280)
    local safeViewportHeight = positiveNumberOrDefault(viewportHeight, 720)
    local safePreferredWidth = positiveNumberOrDefault(preferredWidth, 650)
    local safePreferredHeight = positiveNumberOrDefault(preferredHeight, 430)
    local margin = math.min(12, math.floor(math.min(safeViewportWidth, safeViewportHeight) / 8))
    local notificationHeight = math.min(64, math.max(1, safeViewportHeight - margin * 2))
    local notificationBottomMargin = 12
    local notificationGap = 8
    local notificationY = math.max(0, safeViewportHeight - notificationHeight - notificationBottomMargin)
    local notificationWidth = math.min(310, math.max(1, safeViewportWidth - margin * 2))
    local availableWidth = math.max(1, safeViewportWidth - margin * 2)
    local availableHeight = math.max(1, math.min(
        safeViewportHeight - margin * 2,
        notificationY - notificationGap - margin
    ))
    local rootWidth = math.min(safePreferredWidth, availableWidth)
    local rootHeight = math.min(safePreferredHeight, availableHeight)
    local rootMinimumX = margin
    local rootMinimumY = margin
    local rootMaximumX = math.max(rootMinimumX, safeViewportWidth - margin - rootWidth)
    local rootMaximumY = math.max(rootMinimumY, notificationY - notificationGap - rootHeight)
    local centeredX = (safeViewportWidth - rootWidth) / 2
    local centeredY = (safeViewportHeight - rootHeight) / 2
    local rootX = math.max(rootMinimumX, math.min(centeredX, rootMaximumX))
    local rootY = math.max(rootMinimumY, math.min(centeredY, rootMaximumY))
    local rootOffsetX = rootX + rootWidth / 2 - safeViewportWidth / 2
    local rootOffsetY = rootY + rootHeight / 2 - safeViewportHeight / 2
    local narrow = safeViewportWidth <= 560
    local headerHeight = 62
    local sidebarWidth = narrow and 0 or 140
    local navigationHeight = narrow and 40 or 0
    local contentX = sidebarWidth
    local contentY = headerHeight + navigationHeight
    local contentWidth = math.max(1, rootWidth - sidebarWidth)
    local contentHeight = math.max(1, rootHeight - contentY)
    local automationHeight = math.min(86, math.max(1, contentHeight - 112))
    local narrowStatusY = automationHeight + 16
    local narrowStatusHeight = math.max(1, contentHeight - narrowStatusY - 8)
    local desktopColumnWidth = math.max(1, contentWidth * 0.5 - 17)
    local notificationX = math.max(margin, math.min(rootX, safeViewportWidth - notificationWidth - margin))
    local closedRate = calculateClosedRateLayout(safeViewportWidth, 0)

    return {
        viewportWidth = safeViewportWidth,
        viewportHeight = safeViewportHeight,
        margin = margin,
        rootWidth = rootWidth,
        rootHeight = rootHeight,
        rootX = rootX,
        rootY = rootY,
        rootOffsetX = rootOffsetX,
        rootOffsetY = rootOffsetY,
        rootMinimumX = rootMinimumX,
        rootMinimumY = rootMinimumY,
        rootMaximumX = rootMaximumX,
        rootMaximumY = rootMaximumY,
        narrow = narrow,
        headerHeight = headerHeight,
        sidebarWidth = sidebarWidth,
        navigationHeight = navigationHeight,
        navigationHorizontal = narrow,
        navigationButtonWidth = math.min(180, math.max(1, rootWidth - 20)),
        contentX = contentX,
        contentY = contentY,
        contentWidth = contentWidth,
        contentHeight = contentHeight,
        automationFrame = {
            x = 11,
            y = 8,
            width = math.max(1, contentWidth - 22),
            height = automationHeight,
        },
        statusFrame = {
            x = 11,
            y = narrowStatusY,
            width = math.max(1, contentWidth - 22),
            height = narrowStatusHeight,
        },
        desktopLeftFrame = {
            x = 11,
            y = 11,
            width = desktopColumnWidth,
            height = math.max(1, contentHeight - 22),
        },
        desktopRightFrame = {
            x = contentWidth * 0.5 + 6,
            y = 11,
            width = desktopColumnWidth,
            height = math.max(1, contentHeight - 22),
        },
        mobileWidth = closedRate.width,
        mobileMaximumWidth = closedRate.maximumWidth,
        mobileLabelWidth = closedRate.labelWidth,
        notificationWidth = notificationWidth,
        notificationFrame = {
            x = notificationX,
            y = notificationY,
            width = notificationWidth,
            height = notificationHeight,
            gap = notificationGap,
        },
        headerRect = {
            x = rootX,
            y = rootY,
            width = rootWidth,
            height = headerHeight,
        },
        closeRect = {
            x = rootX + rootWidth - 46,
            y = rootY + 15,
            width = 32,
            height = 32,
        },
    }
end

-- Owns exactly one viewport listener for the active camera and one camera-replacement
-- listener. Replacing the camera disconnects the old viewport listener; unloading
-- disconnects both listeners.
local function createViewportLayoutController(workspaceService, onViewportChanged)
    local currentCamera = nil
    local viewportConnection = nil
    local cameraConnection = nil

    local function disconnectViewportConnection()
        if viewportConnection then
            pcall(viewportConnection.Disconnect, viewportConnection)
            viewportConnection = nil
        end
    end

    local function attachCamera(camera)
        disconnectViewportConnection()
        currentCamera = camera
        if not camera then return end
        viewportConnection = camera:GetPropertyChangedSignal('ViewportSize'):Connect(function()
            if currentCamera ~= camera then return end
            local viewport = camera.ViewportSize
            onViewportChanged(viewport.X, viewport.Y)
        end)
    end

    cameraConnection = workspaceService:GetPropertyChangedSignal('CurrentCamera'):Connect(function()
        local camera = workspaceService.CurrentCamera
        attachCamera(camera)
        if camera then
            local viewport = camera.ViewportSize
            onViewportChanged(viewport.X, viewport.Y)
        else
            onViewportChanged(1280, 720)
        end
    end)

    attachCamera(workspaceService.CurrentCamera)
    local camera = workspaceService.CurrentCamera
    if camera then
        local viewport = camera.ViewportSize
        onViewportChanged(viewport.X, viewport.Y)
    else
        onViewportChanged(1280, 720)
    end

    local controller = {}
    function controller:Disconnect()
        disconnectViewportConnection()
        if cameraConnection then
            pcall(cameraConnection.Disconnect, cameraConnection)
            cameraConnection = nil
        end
        currentCamera = nil
    end

    return controller
end
--[[ T009_RESPONSIVE_LAYOUT_END ]]

if not game:IsLoaded() then game.Loaded:Wait() end
if game.GameId ~= 212154879 then return end
local __agFunction = game:GetService('ReplicatedStorage'):WaitForChild('Function')
if game.PlaceId == 659222129 then __agFunction:InvokeServer('Login') return end
if game.PlaceId ~= 572487908 and game.PlaceId ~= 580239979 and game.PlaceId ~= 573267292 then
    warn('Angels Grace: supported places are Hidden Wilds (572487908) and Desolate Dunes (580239979); initialization refused')
    return
end
local Library = (function()
-- Kujo's Panel UI: standalone, dependency-free Roblox GUI library.
-- Implements the small Obsidian-compatible API surface used by KujosPanel.lua.

local Players = game:GetService('Players')
local UserInputService = game:GetService('UserInputService')
local TextService = game:GetService('TextService')

local Library = {
    Options = {},
    Toggles = {},
    ToggleKeybind = nil,
    _connections = {},
    _themeBindings = {},
    _themeRefreshers = {},
    _openDropdown = nil,
    _activeKeyPicker = nil,
}

local Themes = {
    Holy = {
        Background = Color3.fromRGB(44, 37, 22),
        Sidebar = Color3.fromRGB(58, 49, 28),
        Surface = Color3.fromRGB(72, 62, 38),
        SurfaceAlt = Color3.fromRGB(94, 82, 52),
        Stroke = Color3.fromRGB(235, 209, 130),
        Text = Color3.fromRGB(255, 252, 236),
        Subtext = Color3.fromRGB(230, 216, 170),
        Accent = Color3.fromRGB(248, 227, 140),
        AccentSoft = Color3.fromRGB(165, 142, 88),
        AccentText = Color3.fromRGB(48, 38, 14),
        Orange = Color3.fromRGB(245, 208, 120),
    },
Midnight = {
        Background = Color3.fromRGB(15, 5, 9),
        Sidebar = Color3.fromRGB(27, 7, 13),
        Surface = Color3.fromRGB(37, 11, 19),
        SurfaceAlt = Color3.fromRGB(57, 16, 27),
        Stroke = Color3.fromRGB(119, 27, 46),
        Text = Color3.fromRGB(255, 232, 237),
        Subtext = Color3.fromRGB(196, 126, 142),
        Accent = Color3.fromRGB(255, 48, 79),
        AccentSoft = Color3.fromRGB(86, 17, 34),
        AccentText = Color3.fromRGB(24, 4, 9),
        Orange = Color3.fromRGB(255, 96, 133),
    },
    Halloween = {
        Background = Color3.fromRGB(19, 13, 20),
        Sidebar = Color3.fromRGB(28, 17, 28),
        Surface = Color3.fromRGB(35, 23, 34),
        SurfaceAlt = Color3.fromRGB(52, 33, 45),
        Stroke = Color3.fromRGB(91, 52, 65),
        Text = Color3.fromRGB(255, 244, 231),
        Subtext = Color3.fromRGB(193, 158, 172),
        Accent = Color3.fromRGB(255, 126, 34),
        AccentSoft = Color3.fromRGB(87, 45, 28),
        AccentText = Color3.fromRGB(27, 15, 19),
        Orange = Color3.fromRGB(178, 92, 255),
    },
    Slate = {
        Background = Color3.fromRGB(15, 22, 29),
        Sidebar = Color3.fromRGB(20, 29, 38),
        Surface = Color3.fromRGB(26, 37, 47),
        SurfaceAlt = Color3.fromRGB(36, 50, 62),
        Stroke = Color3.fromRGB(48, 69, 82),
        Text = Color3.fromRGB(234, 243, 248),
        Subtext = Color3.fromRGB(151, 174, 187),
        Accent = Color3.fromRGB(71, 173, 203),
        AccentSoft = Color3.fromRGB(31, 65, 78),
        AccentText = Color3.fromRGB(255, 255, 255),
        Orange = Color3.fromRGB(239, 174, 80),
    },
}

local Theme = Themes.Holy

local function connect(connection)
    table.insert(Library._connections, connection)
    return connection
end

local function bind(instance, property, themeKey)
    table.insert(Library._themeBindings, {
        Instance = instance,
        Property = property,
        Key = themeKey,
    })
    instance[property] = Theme[themeKey]
end

local function onTheme(callback)
    table.insert(Library._themeRefreshers, callback)
    callback()
end

local function create(className, properties, parent)
    local instance = Instance.new(className)
    for property, value in pairs(properties or {}) do
        instance[property] = value
    end
    if parent then instance.Parent = parent end
    return instance
end

local function corner(parent, radius)
    return create('UICorner', {
        CornerRadius = UDim.new(0, radius or 7),
    }, parent)
end

local function padding(parent, amount)
    return create('UIPadding', {
        PaddingTop = UDim.new(0, amount),
        PaddingBottom = UDim.new(0, amount),
        PaddingLeft = UDim.new(0, amount),
        PaddingRight = UDim.new(0, amount),
    }, parent)
end

local function stroke(parent)
    local outline = create('UIStroke', {
        Thickness = 1,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    }, parent)
    bind(outline, 'Color', 'Stroke')
    return outline
end

local function label(parent, text, size, bold)
    local textLabel = create('TextLabel', {
        BackgroundTransparency = 1,
        Font = bold and Enum.Font.GothamBold or Enum.Font.Gotham,
        Text = text or '',
        TextSize = size or 13,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
    }, parent)
    bind(textLabel, 'TextColor3', bold and 'Text' or 'Subtext')
    return textLabel
end

local function constrainTextSize(instance, minimum, maximum)
    return create('UITextSizeConstraint', {
        MinTextSize = minimum,
        MaxTextSize = maximum,
    }, instance)
end

local function listLayout(parent, direction, spacing)
    return create('UIListLayout', {
        FillDirection = direction or Enum.FillDirection.Vertical,
        HorizontalAlignment = Enum.HorizontalAlignment.Left,
        VerticalAlignment = Enum.VerticalAlignment.Top,
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, spacing or 0),
    }, parent)
end

local function fireCallbacks(control)
    for _, callback in ipairs(control._callbacks) do
        task.spawn(callback, control.Value)
    end
end

local function makeControlMethods(control)
    function control:OnChanged(callback)
        table.insert(self._callbacks, callback)
        return self
    end
    return control
end

local function displayPlayer(value)
    if typeof(value) == 'Instance' and value:IsA('Player') then
        return value.DisplayName .. ' (@' .. value.Name .. ')'
    end
    return tostring(value)
end

local Container = {}
Container.__index = Container

function Container:_add(instance)
    instance.Parent = self._container
    self._layoutOrder += 1
    instance.LayoutOrder = self._layoutOrder
    return instance
end

function Container:AddToggle(id, config)
    config = config or {}
    local toggleGeometry = calculateToggleGeometry()
    local row = self:_add(create('Frame', {
        Name = id .. 'Toggle',
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, toggleGeometry.hitHeight),
    }))

    local text = label(row, config.Text or id, 13, false)
    text.Position = UDim2.fromOffset(0, 0)
    text.Size = UDim2.new(1, -58, 1, 0)
    text.TextColor3 = Theme.Text
    text.TextScaled = true
    text.TextTruncate = Enum.TextTruncate.AtEnd
    constrainTextSize(text, 11, 13)

    local button = create('TextButton', {
        AutoButtonColor = false,
        BackgroundTransparency = 1,
        Size = UDim2.fromOffset(toggleGeometry.hitWidth, toggleGeometry.hitHeight),
        Position = UDim2.new(1, -toggleGeometry.hitWidth, 0.5, -toggleGeometry.hitHeight / 2),
        Text = '',
    }, row)

    local switchSurface = create('Frame', {
        Size = UDim2.fromOffset(toggleGeometry.visualWidth, toggleGeometry.visualHeight),
        Position = UDim2.new(0, 1, 0.5, -toggleGeometry.visualHeight / 2),
        BorderSizePixel = 0,
    }, button)
    corner(switchSurface, 11)
    bind(switchSurface, 'BackgroundColor3', 'SurfaceAlt')

    local knob = create('Frame', {
        Size = UDim2.fromOffset(toggleGeometry.knobSize, toggleGeometry.knobSize),
        Position = UDim2.fromOffset(3, 3),
    }, switchSurface)
    corner(knob, 8)
    bind(knob, 'BackgroundColor3', 'AccentText')

    local toggle = makeControlMethods({
        Value = config.Default == true,
        _callbacks = {},
    })

    local function refresh()
        switchSurface.BackgroundColor3 = toggle.Value and Theme.Accent or Theme.SurfaceAlt
        knob.Position = toggle.Value and UDim2.fromOffset(23, 3) or UDim2.fromOffset(3, 3)
        text.TextColor3 = toggle.Value and Theme.Text or Theme.Subtext
    end

    function toggle:SetValue(value)
        value = value == true
        local changed = self.Value ~= value
        self.Value = value
        refresh()
        if changed then fireCallbacks(self) end
    end

    button.Activated:Connect(function()
        toggle:SetValue(not toggle.Value)
    end)

    onTheme(refresh)
    Library.Toggles[id] = toggle
    refresh()
    return toggle
end

function Container:AddSlider(id, config)
    config = config or {}
    local minimum = config.Min or 0
    local maximum = config.Max or 100
    local rounding = config.Rounding or 0
    local suffix = config.Suffix or ''
    local height = config.Compact and 43 or 51

    local row = self:_add(create('Frame', {
        Name = id .. 'Slider',
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, height),
    }))

    local text = label(row, config.Text or id, 12, false)
    text.Size = UDim2.new(1, -95, 0, 20)
    text.TextColor3 = Theme.Text

    local valueLabel = label(row, '', 12, true)
    valueLabel.Position = UDim2.new(1, -100, 0, 0)
    valueLabel.Size = UDim2.fromOffset(100, 20)
    valueLabel.TextXAlignment = Enum.TextXAlignment.Right

    local bar = create('TextButton', {
        AutoButtonColor = false,
        Position = UDim2.fromOffset(0, height - 13),
        Size = UDim2.new(1, 0, 0, 7),
        Text = '',
    }, row)
    corner(bar, 4)
    bind(bar, 'BackgroundColor3', 'SurfaceAlt')

    local fill = create('Frame', {
        Size = UDim2.fromScale(0, 1),
    }, bar)
    corner(fill, 4)
    bind(fill, 'BackgroundColor3', 'Accent')

    local knob = create('Frame', {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0, 0.5),
        Size = UDim2.fromOffset(13, 13),
        ZIndex = 2,
    }, bar)
    corner(knob, 7)
    bind(knob, 'BackgroundColor3', 'Text')

    local slider = makeControlMethods({
        Value = config.Default,
        Min = minimum,
        Max = maximum,
        _callbacks = {},
    })

    local function round(value)
        local step = 10 ^ -rounding
        return math.floor(value / step + 0.5) * step
    end

    local function formatted(value)
        if config.FormatDisplayValue then
            local success, result = pcall(config.FormatDisplayValue, slider, value)
            if success and result ~= nil then return tostring(result) end
        end
        local number = rounding > 0 and string.format('%.' .. rounding .. 'f', value) or tostring(math.floor(value + 0.5))
        return suffix ~= '' and number .. ' ' .. suffix or number
    end

    local function refresh()
        local alpha = maximum == minimum and 0 or (slider.Value - minimum) / (maximum - minimum)
        alpha = math.clamp(alpha, 0, 1)
        fill.Size = UDim2.fromScale(alpha, 1)
        knob.Position = UDim2.fromScale(alpha, 0.5)
        valueLabel.Text = formatted(slider.Value)
    end

    function slider:SetValue(value)
        value = math.clamp(tonumber(value) or minimum, minimum, maximum)
        value = math.clamp(round(value), minimum, maximum)
        self.Value = value
        refresh()
        fireCallbacks(self)
    end

    slider.Value = math.clamp(round(config.Default or minimum), minimum, maximum)
    refresh()

    local dragging = false
    local function update(input)
        local width = math.max(bar.AbsoluteSize.X, 1)
        local alpha = math.clamp((input.Position.X - bar.AbsolutePosition.X) / width, 0, 1)
        slider:SetValue(minimum + (maximum - minimum) * alpha)
    end

    bar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            update(input)
        end
    end)
    connect(UserInputService.InputChanged:Connect(function(input)
        if not dragging then return end
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            update(input)
        end
    end))
    connect(UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end))

    Library.Options[id] = slider
    return slider
end

function Container:AddDropdown(id, config)
    config = config or {}
    local multi = config.Multi == true
    local playerDropdown = config.SpecialType == 'Player'
    local row = self:_add(create('Frame', {
        Name = id .. 'Dropdown',
        BackgroundTransparency = 1,
        AutomaticSize = Enum.AutomaticSize.Y,
        Size = UDim2.new(1, 0, 0, 0),
    }))
    listLayout(row, Enum.FillDirection.Vertical, 4)

    local main = create('TextButton', {
        AutoButtonColor = false,
        Size = UDim2.new(1, 0, 0, config.Compact and 29 or 34),
        Text = '',
    }, row)
    corner(main, 6)
    bind(main, 'BackgroundColor3', 'SurfaceAlt')

    local title = label(main, config.Text or id, 12, false)
    title.Position = UDim2.fromOffset(9, 0)
    title.Size = UDim2.new(1, -36, 1, 0)
    title.TextTruncate = Enum.TextTruncate.AtEnd
    title.TextColor3 = Theme.Text

    local arrow = label(main, 'v', 12, true)
    arrow.AnchorPoint = Vector2.new(1, 0)
    arrow.Position = UDim2.new(1, -9, 0, 0)
    arrow.Size = UDim2.fromOffset(16, config.Compact and 29 or 34)
    arrow.TextXAlignment = Enum.TextXAlignment.Center

    local list = create('ScrollingFrame', {
        Visible = false,
        Size = UDim2.new(1, 0, 0, 0),
        CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollBarThickness = 3,
        ScrollBarImageTransparency = 0.25,
        BorderSizePixel = 0,
        BackgroundTransparency = 0,
    }, row)
    corner(list, 6)
    bind(list, 'BackgroundColor3', 'Surface')
    bind(list, 'ScrollBarImageColor3', 'Accent')
    listLayout(list, Enum.FillDirection.Vertical, 2)
    padding(list, 4)

    local dropdown = makeControlMethods({
        Value = multi and {} or nil,
        Values = config.Values or {},
        _callbacks = {},
        _optionButtons = {},
    })

    local function selectedText()
        if multi then
            local selected = {}
            for _, value in ipairs(dropdown.Values) do
                local key = playerDropdown and value or value
                if dropdown.Value[key] then table.insert(selected, displayPlayer(value)) end
            end
            for value, enabled in pairs(dropdown.Value) do
                if enabled and playerDropdown and typeof(value) == 'Instance' and not table.find(dropdown.Values, value) then
                    table.insert(selected, displayPlayer(value))
                elseif enabled and not playerDropdown and type(value) == 'string' and not table.find(dropdown.Values, value) then
                    table.insert(selected, value)
                end
            end
            return #selected > 0 and table.concat(selected, ', ') or (config.Text or id) .. '...'
        end
        if dropdown.Value == nil then return (config.Text or id) .. '...' end
        return displayPlayer(dropdown.Value)
    end

    local function refresh()
        title.Text = selectedText()
        title.TextColor3 = (multi and next(dropdown.Value) or dropdown.Value ~= nil) and Theme.Text or Theme.Subtext
        for value, button in pairs(dropdown._optionButtons) do
            local selected = multi and dropdown.Value[value] == true or dropdown.Value == value
            button.BackgroundColor3 = selected and Theme.AccentSoft or Theme.Surface
            button.TextColor3 = selected and Theme.Accent or Theme.Subtext
        end
    end

    local function close()
        list.Visible = false
        list.Size = UDim2.new(1, 0, 0, 0)
        arrow.Text = 'v'
        if Library._openDropdown == close then Library._openDropdown = nil end
    end

    local function rebuild()
        for _, child in ipairs(list:GetChildren()) do
            if child:IsA('TextButton') then child:Destroy() end
        end
        table.clear(dropdown._optionButtons)
        for index, value in ipairs(dropdown.Values) do
            local option = create('TextButton', {
                AutoButtonColor = false,
                Size = UDim2.new(1, 0, 0, 27),
                Font = Enum.Font.Gotham,
                Text = displayPlayer(value),
                TextSize = 12,
                TextXAlignment = Enum.TextXAlignment.Left,
                LayoutOrder = index,
            }, list)
            create('UIPadding', { PaddingLeft = UDim.new(0, 7) }, option)
            corner(option, 4)
            dropdown._optionButtons[value] = option
            option.Activated:Connect(function()
                if multi then
                    local newValue = table.clone(dropdown.Value)
                    newValue[value] = not newValue[value] or nil
                    dropdown:SetValue(newValue)
                else
                    local newValue = value
                    if config.AllowNull and dropdown.Value == value then newValue = nil end
                    dropdown:SetValue(newValue)
                    close()
                end
            end)
        end
        list.Size = list.Visible and UDim2.new(1, 0, 0, math.min(#dropdown.Values * 29 + 8, 174)) or UDim2.new(1, 0, 0, 0)
        refresh()
    end

    function dropdown:SetValue(value)
        if multi then
            local result = {}
            if type(value) == 'table' then
                for key, selected in pairs(value) do
                    if type(key) == 'number' and selected ~= true then
                        result[selected] = true
                    elseif selected == true then
                        result[key] = true
                    end
                end
            end
            self.Value = result
        else
            if type(value) == 'number' and not playerDropdown then value = self.Values[value] end
            self.Value = value
        end
        refresh()
        fireCallbacks(self)
    end

    function dropdown:SetValues(values)
        if not playerDropdown then self.Values = values or {} end
        if multi then
            local newValue = {}
            for key, selected in pairs(self.Value) do
                if selected and (table.find(self.Values, key) or (playerDropdown and typeof(key) == 'Instance')) then
                    newValue[key] = true
                end
            end
            self.Value = newValue
        elseif self.Value ~= nil and not playerDropdown and not table.find(self.Values, self.Value) then
            self.Value = nil
        elseif playerDropdown and self.Value ~= nil and not table.find(self.Values, self.Value) then
            self.Value = nil
        end
        rebuild()
    end

    main.Activated:Connect(function()
        if list.Visible then return close() end
        if Library._openDropdown then Library._openDropdown() end
        Library._openDropdown = close
        list.Visible = true
        list.Size = UDim2.new(1, 0, 0, math.max(34, math.min(#dropdown.Values * 29 + 8, 174)))
        arrow.Text = '^'
    end)

    local function refreshPlayers()
        dropdown.Values = Players:GetPlayers()
        rebuild()
    end

    if playerDropdown then
        refreshPlayers()
        connect(Players.PlayerAdded:Connect(refreshPlayers))
        connect(Players.PlayerRemoving:Connect(refreshPlayers))
    else
        rebuild()
    end

    if config.Default ~= nil then
        if multi then
            local default = {}
            for key, value in pairs(config.Default) do
                if type(key) == 'number' then default[value] = true else default[key] = value == true or nil end
            end
            dropdown.Value = default
        elseif type(config.Default) == 'number' then
            dropdown.Value = dropdown.Values[config.Default]
        else
            dropdown.Value = config.Default
        end
        refresh()
    end

    onTheme(refresh)
    Library.Options[id] = dropdown
    return dropdown
end

function Container:AddInput(id, config)
    config = config or {}
    local row = self:_add(create('Frame', {
        Name = id .. 'Input',
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 53),
    }))
    local title = label(row, config.Text or id, 12, false)
    title.Size = UDim2.new(1, 0, 0, 20)
    title.TextColor3 = Theme.Text

    local box = create('TextBox', {
        Position = UDim2.fromOffset(0, 23),
        Size = UDim2.new(1, 0, 0, 30),
        ClearTextOnFocus = false,
        Font = Enum.Font.Gotham,
        Text = config.Default ~= nil and tostring(config.Default) or '',
        PlaceholderText = tostring(config.Placeholder or ''),
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
    }, row)
    create('UIPadding', { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) }, box)
    corner(box, 6)
    bind(box, 'BackgroundColor3', 'SurfaceAlt')
    bind(box, 'TextColor3', 'Text')
    bind(box, 'PlaceholderColor3', 'Subtext')

    local input = makeControlMethods({
        Value = config.Default ~= nil and tostring(config.Default) or '',
        _callbacks = {},
        _suppress = false,
    })

    function input:SetValue(value)
        self.Value = tostring(value == nil and '' or value)
        self._suppress = true
        box.Text = self.Value
        self._suppress = false
        fireCallbacks(self)
    end

    local function changed()
        if input._suppress then return end
        if config.Numeric and box.Text ~= '' and not tonumber(box.Text) then return end
        input.Value = box.Text
        fireCallbacks(input)
    end

    if config.Finished then
        box.FocusLost:Connect(changed)
    else
        box:GetPropertyChangedSignal('Text'):Connect(changed)
    end

    Library.Options[id] = input
    return input
end

function Container:AddButton(config, callback)
    if type(config) == 'string' then config = { Text = config, Func = callback } end
    config = config or {}
    local button = self:_add(create('TextButton', {
        AutoButtonColor = false,
        Size = UDim2.new(1, 0, 0, 32),
        Font = Enum.Font.GothamMedium,
        Text = config.Text or 'Button',
        TextSize = 12,
    }))
    corner(button, 6)
    bind(button, 'BackgroundColor3', 'AccentSoft')
    bind(button, 'TextColor3', 'Accent')
    button.Activated:Connect(function()
        if config.Func then task.spawn(config.Func) end
    end)
    return button
end

function Container:AddLabel(text)
    local textLabel = self:_add(label(nil, text or '', 12, false))
    textLabel.AutomaticSize = Enum.AutomaticSize.Y
    textLabel.Size = UDim2.new(1, 0, 0, 0)
    textLabel.TextWrapped = true
    textLabel.TextYAlignment = Enum.TextYAlignment.Top

    local control = { _label = textLabel }

    function control:SetText(value)
        textLabel.Text = tostring(value)
    end

    function control:AddKeyPicker(id, config)
        config = config or {}
        textLabel.Size = UDim2.new(1, 0, 0, 25)
        textLabel.AutomaticSize = Enum.AutomaticSize.None
        textLabel.TextYAlignment = Enum.TextYAlignment.Center

        local button = create('TextButton', {
            AnchorPoint = Vector2.new(1, 0),
            Position = UDim2.new(1, -2, 0, 0),
            Size = UDim2.fromOffset(66, 25),
            Font = Enum.Font.GothamMedium,
            Text = config.Default or 'Tab',
            TextSize = 11,
        }, textLabel)
        corner(button, 5)
        bind(button, 'BackgroundColor3', 'SurfaceAlt')
        bind(button, 'TextColor3', 'Accent')

        local picker = makeControlMethods({
            Value = config.Default or 'Tab',
            _callbacks = {},
        })
        function picker:SetValue(value)
            self.Value = typeof(value) == 'EnumItem' and value.Name or tostring(value)
            button.Text = self.Value
            Library._activeKeyPicker = nil
            fireCallbacks(self)
        end
        button.Activated:Connect(function()
            Library._activeKeyPicker = picker
            button.Text = '...'
        end)
        Library.Options[id] = picker
        return picker
    end

    return control
end

function Container:AddScrollingList(id, config)
    config = config or {}
    local height = config.Height or 220
    local row = self:_add(create('Frame', {
        Name = id .. 'ScrollingList',
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, height + 26),
    }))

    local rankHeader = label(row, config.RankTitle or 'RANK', 10, true)
    rankHeader.Size = UDim2.fromOffset(43, 22)
    local playerHeader = label(row, config.PlayerTitle or 'PLAYER', 10, true)
    playerHeader.Position = UDim2.fromOffset(47, 0)
    playerHeader.Size = UDim2.new(1, -112, 0, 22)
    local runsHeader = label(row, config.RunsTitle or 'RUNS', 10, true)
    runsHeader.AnchorPoint = Vector2.new(1, 0)
    runsHeader.Position = UDim2.new(1, -4, 0, 0)
    runsHeader.Size = UDim2.fromOffset(58, 22)
    runsHeader.TextXAlignment = Enum.TextXAlignment.Right

    local list = create('ScrollingFrame', {
        Name = 'List',
        Position = UDim2.fromOffset(0, 25),
        Size = UDim2.new(1, 0, 0, height),
        CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollBarThickness = 4,
        ScrollBarImageTransparency = 0.15,
        VerticalScrollBarInset = Enum.ScrollBarInset.ScrollBar,
        BorderSizePixel = 0,
        ClipsDescendants = true,
    }, row)
    corner(list, 6)
    bind(list, 'BackgroundColor3', 'Surface')
    bind(list, 'ScrollBarImageColor3', 'Accent')
    listLayout(list, Enum.FillDirection.Vertical, 3)
    padding(list, 4)

    local status = label(list, 'Waiting for leaderboard data...', 11, false)
    status.Name = 'Status'
    status.Size = UDim2.new(1, -8, 0, 42)
    status.TextWrapped = true
    status.TextYAlignment = Enum.TextYAlignment.Top

    local control = { _list = list, _status = status }

    function control:SetStatus(value)
        status.Text = tostring(value or '')
    end

    function control:SetEntries(entries)
        local previousCanvasPosition = list.CanvasPosition
        for _, child in ipairs(list:GetChildren()) do
            if child.Name == 'Entry' then child:Destroy() end
        end
        entries = entries or {}
        status.Visible = #entries == 0
        for index, entry in ipairs(entries) do
            local item = create('Frame', {
                Name = 'Entry',
                Size = UDim2.new(1, -7, 0, 29),
                BorderSizePixel = 0,
                LayoutOrder = index,
            }, list)
            corner(item, 5)
            item.BackgroundColor3 = entry.Local and Theme.AccentSoft or Theme.SurfaceAlt

            local rank = label(item, tostring(entry.Rank or index), 11, entry.Local == true)
            rank.Position = UDim2.fromOffset(7, 0)
            rank.Size = UDim2.fromOffset(36, 29)
            if entry.Local then rank.TextColor3 = Theme.Accent end

            local name = label(item, tostring(entry.Name or 'Unknown'), 11, entry.Local == true)
            name.Position = UDim2.fromOffset(47, 0)
            name.Size = UDim2.new(1, -116, 0, 29)
            name.TextTruncate = Enum.TextTruncate.AtEnd

            local runs = label(item, tostring(entry.Runs or 0), 11, entry.Local == true)
            runs.AnchorPoint = Vector2.new(1, 0)
            runs.Position = UDim2.new(1, -7, 0, 0)
            runs.Size = UDim2.fromOffset(58, 29)
            runs.TextXAlignment = Enum.TextXAlignment.Right
            if entry.Local then runs.TextColor3 = Theme.Accent end
        end
        task.defer(function()
            if list.Parent then list.CanvasPosition = previousCanvasPosition end
        end)
    end

    return control
end

function Container:AddDivider()
    local row = self:_add(create('Frame', {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 8),
    }))
    local line = create('Frame', {
        Position = UDim2.fromOffset(0, 3),
        Size = UDim2.new(1, 0, 0, 1),
        BorderSizePixel = 0,
    }, row)
    bind(line, 'BackgroundColor3', 'Stroke')
    return row
end

local function makeContainer(frame)
    return setmetatable({
        _container = frame,
        _layoutOrder = 0,
    }, Container)
end

local function createGroup(parent, title)
    local frame = create('Frame', {
        AutomaticSize = Enum.AutomaticSize.Y,
        Size = UDim2.new(1, 0, 0, 0),
    }, parent)
    corner(frame, 8)
    stroke(frame)
    padding(frame, 9)
    listLayout(frame, Enum.FillDirection.Vertical, 6)
    bind(frame, 'BackgroundColor3', 'Surface')

    local heading = label(frame, title, 13, true)
    heading.Size = UDim2.new(1, 0, 0, 23)
    heading.TextTruncate = Enum.TextTruncate.AtEnd
    return makeContainer(frame)
end

local function createTabbox(parent)
    local frame = create('Frame', {
        AutomaticSize = Enum.AutomaticSize.Y,
        Size = UDim2.new(1, 0, 0, 0),
    }, parent)
    corner(frame, 8)
    stroke(frame)
    padding(frame, 8)
    listLayout(frame, Enum.FillDirection.Vertical, 7)
    bind(frame, 'BackgroundColor3', 'Surface')

    local tabs = create('Frame', {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 27),
    }, frame)
    listLayout(tabs, Enum.FillDirection.Horizontal, 5)

    local pages = create('Frame', {
        BackgroundTransparency = 1,
        AutomaticSize = Enum.AutomaticSize.Y,
        Size = UDim2.new(1, 0, 0, 0),
    }, frame)
    listLayout(pages, Enum.FillDirection.Vertical, 0)

    local box = { _tabs = {}, _selected = nil }

    function box:AddTab(title)
        local button = create('TextButton', {
            AutoButtonColor = false,
            Size = UDim2.new(1 / math.max(#self._tabs + 1, 1), -5, 1, 0),
            Font = Enum.Font.GothamMedium,
            Text = title,
            TextSize = 11,
        }, tabs)
        corner(button, 5)

        local page = create('Frame', {
            Visible = false,
            BackgroundTransparency = 1,
            AutomaticSize = Enum.AutomaticSize.Y,
            Size = UDim2.new(1, 0, 0, 0),
        }, pages)
        listLayout(page, Enum.FillDirection.Vertical, 6)
        local container = makeContainer(page)

        local entry = { Button = button, Page = page, Container = container }
        table.insert(self._tabs, entry)
        for _, tab in ipairs(self._tabs) do
            tab.Button.Size = UDim2.new(1 / #self._tabs, -5, 1, 0)
        end

        local function select()
            self._selected = entry
            for _, tab in ipairs(self._tabs) do
                local active = tab == entry
                tab.Page.Visible = active
                tab.Button.BackgroundColor3 = active and Theme.AccentSoft or Theme.SurfaceAlt
                tab.Button.TextColor3 = active and Theme.Accent or Theme.Subtext
            end
        end
        button.Activated:Connect(select)
        entry.Select = select
        onTheme(function()
            if self._selected then
                for _, tab in ipairs(self._tabs) do
                    local active = tab == self._selected
                    tab.Button.BackgroundColor3 = active and Theme.AccentSoft or Theme.SurfaceAlt
                    tab.Button.TextColor3 = active and Theme.Accent or Theme.Subtext
                end
            else
                button.BackgroundColor3 = Theme.SurfaceAlt
                button.TextColor3 = Theme.Subtext
            end
        end)
        if #self._tabs == 1 then select() end
        return container
    end

    return box
end

local Tab = {}
Tab.__index = Tab

function Tab:AddLeftGroupbox(title)
    return createGroup(self._left, title)
end

function Tab:AddRightGroupbox(title)
    return createGroup(self._right, title)
end

function Tab:AddLeftTabbox()
    return createTabbox(self._left)
end

function Tab:AddRightTabbox()
    return createTabbox(self._right)
end

function Library:CreateWindow(config)
    config = config or {}
    if self._window and self._window._disconnectViewport then
        self._window._disconnectViewport()
    end
    if self._screen then self._screen:Destroy() end

    local player = Players.LocalPlayer or Players:GetPropertyChangedSignal('LocalPlayer'):Wait()
    local screen = create('ScreenGui', {
        Name = 'AngelsGraceUI',
        ResetOnSpawn = false,
        IgnoreGuiInset = true,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        DisplayOrder = 1000,
    })
    local parentSuccess = false
    if gethui then
        parentSuccess = pcall(function() screen.Parent = gethui() end)
    end
    if not parentSuccess then screen.Parent = player:WaitForChild('PlayerGui') end
    self._screen = screen

    local preferredWidth = (config.Size and config.Size.X.Offset) or 780
    local preferredHeight = (config.Size and config.Size.Y.Offset) or 560
    local initialLayout = calculateResponsiveLayout(
        workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize.X or 1280,
        workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize.Y or 720,
        preferredWidth,
        preferredHeight
    )

    local root = create('Frame', {
        Name = 'Window',
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(initialLayout.rootWidth, initialLayout.rootHeight),
        ClipsDescendants = true,
        Visible = config.AutoShow ~= false,
    }, screen)
    corner(root, 11)
    stroke(root)
    bind(root, 'BackgroundColor3', 'Background')

    local topbar = create('Frame', {
        Name = 'Header',
        Size = UDim2.new(1, 0, 0, 62),
        BorderSizePixel = 0,
    }, root)
    bind(topbar, 'BackgroundColor3', 'Sidebar')

    local headerGradient = create('UIGradient', {
        Rotation = 0,
    }, topbar)
    onTheme(function()
        headerGradient.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Theme.Sidebar),
            ColorSequenceKeypoint.new(0.65, Theme.Background),
            ColorSequenceKeypoint.new(1, Theme.AccentSoft),
        })
    end)

    local logoFrame = create('Frame', {
        Position = UDim2.fromOffset(14, 8),
        Size = UDim2.fromOffset(46, 46),
        ClipsDescendants = true,
    }, topbar)
    corner(logoFrame, 13)
    stroke(logoFrame)
    bind(logoFrame, 'BackgroundColor3', 'AccentSoft')

    local headerLogoState = calculateLogoLayerState(config.Logo ~= nil and config.Logo ~= '')
    local logoImage = create('ImageLabel', {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(42, 42),
        BackgroundTransparency = 1,
        Image = config.Logo or '',
        Visible = headerLogoState.imageVisible,
        ZIndex = headerLogoState.imageZIndex,
        ScaleType = Enum.ScaleType.Crop,
    }, logoFrame)
    corner(logoImage, 11)

    local logoFallback = label(logoFrame, 'AG', 19, true)
    logoFallback.Size = UDim2.fromScale(1, 1)
    logoFallback.TextXAlignment = Enum.TextXAlignment.Center
    logoFallback.Visible = config.Logo == nil or headerLogoState.fallbackVisible
    logoFallback.ZIndex = headerLogoState.fallbackZIndex
    bind(logoFallback, 'TextColor3', 'Accent')

    local title = label(topbar, config.Title or "Kujo's Panel", 19, true)
    title.Position = UDim2.fromOffset(72, 8)
    title.Size = UDim2.new(1, -190, 0, 25)
    title.TextScaled = true
    title.TextTruncate = Enum.TextTruncate.AtEnd
    local titleSizeConstraint = constrainTextSize(title, 12, 19)

    local footer = label(topbar, config.Footer or '', 11, false)
    footer.Position = UDim2.fromOffset(72, 34)
    footer.Size = UDim2.new(1, -190, 0, 18)
    footer.TextTruncate = Enum.TextTruncate.AtEnd
    footer.TextScaled = true
    local footerSizeConstraint = constrainTextSize(footer, 9, 11)

    local status = label(topbar, 'HOLY // ONLINE', 10, true)
    status.AnchorPoint = Vector2.new(1, 0)
    status.Position = UDim2.new(1, -58, 0, 22)
    status.Size = UDim2.fromOffset(125, 20)
    status.TextXAlignment = Enum.TextXAlignment.Right
    status.TextScaled = true
    constrainTextSize(status, 8, 10)
    bind(status, 'TextColor3', 'Accent')

    local accentLine = create('Frame', {
        Position = UDim2.new(0, 0, 1, -2),
        Size = UDim2.new(1, 0, 0, 2),
        BorderSizePixel = 0,
    }, topbar)
    bind(accentLine, 'BackgroundColor3', 'Accent')

    local close = create('TextButton', {
        Name = 'Close',
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -14, 0, 15),
        Size = UDim2.fromOffset(32, 32),
        AutoButtonColor = false,
        Font = Enum.Font.GothamBold,
        Text = 'x',
        TextSize = 15,
    }, topbar)
    corner(close, 7)
    bind(close, 'BackgroundColor3', 'SurfaceAlt')
    bind(close, 'TextColor3', 'Subtext')

    local sidebar = create('Frame', {
        Name = 'Navigation',
        Position = UDim2.fromOffset(0, 62),
        Size = UDim2.new(0, 140, 1, -62),
        BorderSizePixel = 0,
    }, root)
    bind(sidebar, 'BackgroundColor3', 'Sidebar')
    padding(sidebar, 10)
    listLayout(sidebar, Enum.FillDirection.Vertical, 7)

    local content = create('Frame', {
        Name = 'Pages',
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(140, 62),
        Size = UDim2.new(1, -140, 1, -62),
    }, root)

    local window = {
        _tabs = {},
        _selected = nil,
        _root = root,
        _content = content,
        _layout = initialLayout,
    }
    self._window = window

    local mobile
    local function setVisible(value)
        root.Visible = value
        if mobile then mobile.Visible = not value end
        if not value and Library._openDropdown then Library._openDropdown() end
    end
    window.SetVisible = function(_, value)
        setVisible(value)
    end
    close.Activated:Connect(function() setVisible(false) end)

    mobile = create('TextButton', {
        Name = 'MobileToggle',
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -16, 0, 80),
        Size = UDim2.fromOffset(210, 64),
        AutoButtonColor = false,
        Text = '',
        Visible = not root.Visible,
    }, screen)
    corner(mobile, 9)
    stroke(mobile)
    bind(mobile, 'BackgroundColor3', 'Sidebar')

    local reopenLogoAsset = config.ReopenLogo or config.Logo
    local reopenLogoState = calculateLogoLayerState(reopenLogoAsset ~= nil and reopenLogoAsset ~= '')
    local mobileLogo = create('ImageLabel', {
        Name = 'Logo',
        Position = UDim2.fromOffset(4, 12),
        Size = UDim2.fromOffset(40, 40),
        BackgroundTransparency = 1,
        Image = reopenLogoAsset or '',
        Visible = reopenLogoState.imageVisible,
        ZIndex = reopenLogoState.imageZIndex,
        ScaleType = Enum.ScaleType.Crop,
    }, mobile)
    corner(mobileLogo, 7)

    local mobileLogoFallback = label(mobile, 'AG', 16, true)
    mobileLogoFallback.Position = UDim2.fromOffset(4, 4)
    mobileLogoFallback.Size = UDim2.fromOffset(40, 40)
    mobileLogoFallback.TextXAlignment = Enum.TextXAlignment.Center
    mobileLogoFallback.Visible = reopenLogoState.fallbackVisible
    mobileLogoFallback.ZIndex = reopenLogoState.fallbackZIndex
    bind(mobileLogoFallback, 'TextColor3', 'Accent')

    local mobileKillRate = label(mobile, 'Kills/min: 0.0', 12, true)
    mobileKillRate.Position = UDim2.fromOffset(52, 2)
    mobileKillRate.Size = UDim2.new(1, -58, 1, -4)
    mobileKillRate.TextScaled = false
    mobileKillRate.TextSize = 12
    mobileKillRate.TextWrapped = true
    mobileKillRate.TextTruncate = Enum.TextTruncate.AtEnd
    mobileKillRate.TextXAlignment = Enum.TextXAlignment.Left
    mobileKillRate.TextYAlignment = Enum.TextYAlignment.Top
    bind(mobileKillRate, 'TextColor3', 'Accent')

    local function measureMobileRate(text)
        local success, measured = pcall(function()
            return TextService:GetTextSize(text, mobileKillRate.Font, 13)
        end)
        if success and measured then return measured.X end
        return #text * 8
    end

    local function updateMobileRateLayout()
        local layout = window._layout
        if not layout then return end
        local longest = 0
        for line in string.gmatch(mobileKillRate.Text, '[^\n]+') do
            local width = measureMobileRate(line)
            if width > longest then longest = width end
        end
        local rateLayout = calculateClosedRateLayout(layout.viewportWidth, longest)
        mobile.Size = UDim2.fromOffset(rateLayout.width, 64)
        mobileKillRate.Size = UDim2.new(1, -58, 1, -4)
    end

    local function setMobileStats(rateValue, sessionValue, totalValue, timeValue)
        local rate = tonumber(rateValue) or 0
        local session = tonumber(sessionValue) or 0
        local total = tonumber(totalValue) or 0
        local clockText = tostring(timeValue or '00:00')
        mobileKillRate.Text = string.format('Kills/min: %.1f\nSession: %d\nTotal: %d\nTime: %s',
            rate, session, total, clockText)
        updateMobileRateLayout()
    end

    window.SetActiveKillRate = function(_, value)
        local s = getgenv().AngelsGraceState
        setMobileStats(value, s and s.sessionKills or 0, s and s.scriptTotalKills or 0,
            s and s.sessionClockText or '00:00')
    end
    window.SetActiveStats = function(_, rate, session, total, timeText)
        setMobileStats(rate, session, total, timeText)
    end
    mobile.Activated:Connect(function() setVisible(not root.Visible) end)

    local notifications = create('ScrollingFrame', {
        Name = 'Notifications',
        Position = UDim2.fromOffset(initialLayout.notificationFrame.x, initialLayout.notificationFrame.y),
        Size = UDim2.fromOffset(initialLayout.notificationFrame.width, initialLayout.notificationFrame.height),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollBarThickness = 4,
        ScrollingDirection = Enum.ScrollingDirection.Y,
        VerticalScrollBarInset = Enum.ScrollBarInset.ScrollBar,
        ClipsDescendants = true,
        Active = false,
        Selectable = false,
        Visible = true,
    }, screen)
    listLayout(notifications, Enum.FillDirection.Vertical, 8)
    self._notifications = notifications

    local sidebarPadding = sidebar:FindFirstChildOfClass('UIPadding')
    local sidebarLayout = sidebar:FindFirstChildOfClass('UIListLayout')

    local function applyResponsiveLayout(layout)
        local function setRect(frame, rect)
            frame.Position = UDim2.fromOffset(math.max(0, rect.x), math.max(0, rect.y))
            frame.Size = UDim2.fromOffset(math.max(1, rect.width), math.max(1, rect.height))
        end

        root.Size = UDim2.fromOffset(layout.rootWidth, layout.rootHeight)
        root.Position = UDim2.new(0.5, layout.rootOffsetX, 0.5, layout.rootOffsetY)
        window._layout = layout

        if layout.narrow then
            title.Position = UDim2.fromOffset(66, 8)
            title.Size = UDim2.fromOffset(math.max(1, layout.rootWidth - 118), 25)
            title.TextSize = 17
            titleSizeConstraint.MaxTextSize = 17
            footer.Position = UDim2.fromOffset(66, 34)
            footer.Size = UDim2.fromOffset(math.max(1, layout.rootWidth - 118), 18)
            footer.TextSize = 10
            footerSizeConstraint.MaxTextSize = 10
            status.Visible = false

            sidebar.Position = UDim2.fromOffset(0, layout.headerHeight)
            sidebar.Size = UDim2.fromOffset(layout.rootWidth, layout.navigationHeight)
            if sidebarPadding then
                sidebarPadding.PaddingTop = UDim.new(0, 4)
                sidebarPadding.PaddingBottom = UDim.new(0, 4)
                sidebarPadding.PaddingLeft = UDim.new(0, 8)
                sidebarPadding.PaddingRight = UDim.new(0, 8)
            end
            if sidebarLayout then
                sidebarLayout.FillDirection = Enum.FillDirection.Horizontal
                sidebarLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
                sidebarLayout.VerticalAlignment = Enum.VerticalAlignment.Center
                sidebarLayout.Padding = UDim.new(0, 6)
            end
        else
            title.Position = UDim2.fromOffset(72, 8)
            title.Size = UDim2.new(1, -190, 0, 25)
            title.TextSize = 19
            titleSizeConstraint.MaxTextSize = 19
            footer.Position = UDim2.fromOffset(72, 34)
            footer.Size = UDim2.new(1, -190, 0, 18)
            footer.TextSize = 11
            footerSizeConstraint.MaxTextSize = 11
            status.Visible = true

            sidebar.Position = UDim2.fromOffset(0, layout.headerHeight)
            sidebar.Size = UDim2.fromOffset(140, math.max(1, layout.rootHeight - layout.headerHeight))
            if sidebarPadding then
                sidebarPadding.PaddingTop = UDim.new(0, 10)
                sidebarPadding.PaddingBottom = UDim.new(0, 10)
                sidebarPadding.PaddingLeft = UDim.new(0, 10)
                sidebarPadding.PaddingRight = UDim.new(0, 10)
            end
            if sidebarLayout then
                sidebarLayout.FillDirection = Enum.FillDirection.Vertical
                sidebarLayout.HorizontalAlignment = Enum.HorizontalAlignment.Left
                sidebarLayout.VerticalAlignment = Enum.VerticalAlignment.Top
                sidebarLayout.Padding = UDim.new(0, 7)
            end
        end

        content.Position = UDim2.fromOffset(layout.contentX, layout.contentY)
        content.Size = UDim2.fromOffset(layout.contentWidth, layout.contentHeight)
        for _, entry in ipairs(window._tabs) do
            local tab = entry.Tab
            tab._page.Size = UDim2.fromScale(1, 1)
            if layout.narrow then
                entry.Button.Size = UDim2.fromOffset(layout.navigationButtonWidth, 30)
                entry.Button.TextSize = 11
                entry.TextConstraint.MaxTextSize = 11
                setRect(tab._left, layout.automationFrame)
                setRect(tab._right, layout.statusFrame)
            else
                entry.Button.Size = UDim2.new(1, 0, 0, 40)
                entry.Button.TextSize = 12
                entry.TextConstraint.MaxTextSize = 12
                setRect(tab._left, layout.desktopLeftFrame)
                setRect(tab._right, layout.desktopRightFrame)
            end
        end

        updateMobileRateLayout()
        setRect(notifications, layout.notificationFrame)
    end

    local viewportController
    local function updateResponsiveLayout(viewportWidth, viewportHeight)
        applyResponsiveLayout(calculateResponsiveLayout(
            viewportWidth,
            viewportHeight,
            preferredWidth,
            preferredHeight
        ))
    end

    applyResponsiveLayout(initialLayout)
    viewportController = createViewportLayoutController(workspace, updateResponsiveLayout)
    window._disconnectViewport = function()
        if viewportController then
            viewportController:Disconnect()
            viewportController = nil
        end
    end

    local dragging = false
    local dragInput, dragStart, startPosition
    topbar.InputBegan:Connect(function(input)
        if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then return end
        dragging = true
        dragInput = input
        dragStart = input.Position
        startPosition = root.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then dragging = false end
        end)
    end)
    connect(UserInputService.InputChanged:Connect(function(input)
        if not dragging then return end
        if input ~= dragInput
            and input.UserInputType ~= Enum.UserInputType.MouseMovement
            and input.UserInputType ~= Enum.UserInputType.Touch then return end
        local layout = window._layout
        if not layout then return end
        local delta = input.Position - dragStart
        local startCenterX = startPosition.X.Scale * layout.viewportWidth + startPosition.X.Offset
        local startCenterY = startPosition.Y.Scale * layout.viewportHeight + startPosition.Y.Offset
        local clamped = calculateClampedRootPosition(
            layout.viewportWidth,
            layout.viewportHeight,
            layout.rootWidth,
            layout.rootHeight,
            layout.rootMinimumX,
            layout.rootMinimumY,
            layout.rootMaximumX,
            layout.rootMaximumY,
            startCenterX + delta.X,
            startCenterY + delta.Y
        )
        root.Position = UDim2.new(0.5, clamped.offsetX, 0.5, clamped.offsetY)
    end))
    connect(UserInputService.InputEnded:Connect(function(input)
        if input == dragInput
            or input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end))

    function window:AddTab(name)
        local index = #self._tabs + 1
        local button = create('TextButton', {
            Name = name .. 'TabButton',
            AutoButtonColor = false,
            Size = UDim2.new(1, 0, 0, 40),
            Font = Enum.Font.GothamMedium,
            Text = name,
            TextSize = 12,
            TextScaled = true,
            TextTruncate = Enum.TextTruncate.AtEnd,
            LayoutOrder = index,
        }, sidebar)
        corner(button, 7)
        local buttonSizeConstraint = constrainTextSize(button, 9, 12)

        local page = create('Frame', {
            Name = name .. 'Tab',
            Visible = false,
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 1),
        }, content)

        local left = create('ScrollingFrame', {
            Position = UDim2.fromOffset(11, 11),
            Size = UDim2.new(0.5, -17, 1, -22),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            CanvasSize = UDim2.new(),
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            ScrollBarThickness = 4,
            VerticalScrollBarInset = Enum.ScrollBarInset.ScrollBar,
        }, page)
        bind(left, 'ScrollBarImageColor3', 'Accent')
        listLayout(left, Enum.FillDirection.Vertical, 10)

        local right = create('ScrollingFrame', {
            Position = UDim2.new(0.5, 6, 0, 11),
            Size = UDim2.new(0.5, -17, 1, -22),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            CanvasSize = UDim2.new(),
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            ScrollBarThickness = 4,
            VerticalScrollBarInset = Enum.ScrollBarInset.ScrollBar,
        }, page)
        bind(right, 'ScrollBarImageColor3', 'Accent')
        listLayout(right, Enum.FillDirection.Vertical, 10)

        local tab = setmetatable({ _left = left, _right = right, _page = page }, Tab)
        local entry = { Button = button, Page = page, Tab = tab, TextConstraint = buttonSizeConstraint }
        table.insert(self._tabs, entry)

        local function select()
            self._selected = tab
            if Library._openDropdown then Library._openDropdown() end
            for _, item in ipairs(self._tabs) do
                local active = item == entry
                item.Page.Visible = active
                item.Button.BackgroundColor3 = active and Theme.AccentSoft or Theme.Sidebar
                item.Button.TextColor3 = active and Theme.Accent or Theme.Subtext
            end
        end
        button.Activated:Connect(select)
        entry.Select = select
        onTheme(function()
            local active = self._selected == tab
            button.BackgroundColor3 = active and Theme.AccentSoft or Theme.Sidebar
            button.TextColor3 = active and Theme.Accent or Theme.Subtext
        end)
        if index == 1 then select() end
        if window._layout then applyResponsiveLayout(window._layout) end
        return tab
    end

    if config.ToggleKeybind then
        self._defaultToggleKey = config.ToggleKeybind.Name
    end
    return window
end

function Library:Notify(text, duration)
    if not self._notifications then return end
    local frame = create('Frame', {
        AutomaticSize = Enum.AutomaticSize.Y,
        Size = UDim2.new(1, 0, 0, 0),
        Visible = true,
        Active = false,
    }, self._notifications)
    corner(frame, 8)
    stroke(frame)
    padding(frame, 10)
    bind(frame, 'BackgroundColor3', 'Surface')

    local stripe = create('Frame', {
        Size = UDim2.new(0, 3, 1, 0),
        BorderSizePixel = 0,
    }, frame)
    bind(stripe, 'BackgroundColor3', 'Accent')

    local textLabel = label(frame, tostring(text), 12, false)
    textLabel.Position = UDim2.fromOffset(10, 0)
    textLabel.Size = UDim2.new(1, -10, 0, 0)
    textLabel.AutomaticSize = Enum.AutomaticSize.Y
    textLabel.TextWrapped = true
    textLabel.TextYAlignment = Enum.TextYAlignment.Top
    textLabel.TextColor3 = Theme.Text

    task.delay(duration or 4, function()
        if frame.Parent then frame:Destroy() end
    end)
end

function Library:SetTheme(name)
    Theme = Themes[name] or Themes.Midnight
    for _, binding in ipairs(self._themeBindings) do
        local instance = binding.Instance
        if instance then instance[binding.Property] = Theme[binding.Key] end
    end
    for _, callback in ipairs(self._themeRefreshers) do
        task.spawn(callback)
    end
end

function Library:Unload()
    if self._openDropdown then self._openDropdown() end
    if self._window and self._window._disconnectViewport then
        self._window._disconnectViewport()
    end
    for _, connection in ipairs(self._connections) do
        pcall(connection.Disconnect, connection)
    end
    table.clear(self._connections)
    if self._screen then self._screen:Destroy() end
    self._screen = nil
    self._window = nil
    self._notifications = nil
end

connect(UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if Library._activeKeyPicker then
        if input.UserInputType == Enum.UserInputType.Keyboard then
            local picker = Library._activeKeyPicker
            picker:SetValue(input.KeyCode)
        end
        return
    end
    if input.UserInputType ~= Enum.UserInputType.Keyboard then return end
    local picker = Library.ToggleKeybind
    local selected = picker and picker.Value or Library._defaultToggleKey
    if selected and input.KeyCode.Name == selected and Library._window then
        Library._window:SetVisible(not Library._window._root.Visible)
    end
end))

return Library

end)()



-- Angels Grace standalone controller
local function startAngelsGrace()
    if getgenv().AngelsGraceCleanup then pcall(getgenv().AngelsGraceCleanup) end
    getgenv().AngelsGrace = true

    local Players = game:GetService('Players')
    local RunService = game:GetService('RunService')
    local ReplicatedStorage = game:GetService('ReplicatedStorage')
    local TeleportService = game:GetService('TeleportService')
    local HttpService = game:GetService('HttpService')
    local VirtualUser = game:GetService('VirtualUser')
    local LocalPlayer = Players.LocalPlayer
    local Function = ReplicatedStorage:WaitForChild('Function')
    local Event = ReplicatedStorage:WaitForChild('Event')
    local HIDDEN_WILDS_PLACE_ID = 572487908
    local DESOLATE_DUNES_PLACE_ID = 580239979
    local MOUNT_MISERY_PLACE_ID = 573267292
    local PLACE_ID = game.PlaceId
    local IS_DUNES = PLACE_ID == DESOLATE_DUNES_PLACE_ID
    local IS_MOUNT_MISERY = PLACE_ID == MOUNT_MISERY_PLACE_ID
    local IS_HIDDEN_WILDS = PLACE_ID == HIDDEN_WILDS_PLACE_ID
    if not IS_HIDDEN_WILDS and not IS_DUNES and not IS_MOUNT_MISERY then
        getgenv().AngelsGrace = false
        Library:Unload()
        warn('Angels Grace: supported places are Hidden Wilds (572487908), Desolate Dunes (580239979) and Mount Misery (573267292); initialization refused')
        return
    end
    local PLACE_LABEL = IS_DUNES and 'Desolate Dunes'
        or (IS_MOUNT_MISERY and 'Mount Misery' or 'Hidden Wilds')
    -- Security and rejoin logic must initialize even while the character is still loading.
    local Mobs = workspace:WaitForChild('Mobs')
    local Profiles = ReplicatedStorage:WaitForChild('Profiles')
    local Profile = Profiles:WaitForChild(LocalPlayer.Name)
    local Inventory = Profile:WaitForChild('Inventory')
    local Equip = Profile:WaitForChild('Equip')
    local MySkills = Profile:WaitForChild('Skills')
    local Exp = Profile:WaitForChild('Stats'):WaitForChild('Exp')
    local Database = ReplicatedStorage:WaitForChild('Database')
    local Items = Database:WaitForChild('Items')
    local Skills = Database:WaitForChild('Skills')

    local FOLDER = 'KujosPanel/Swordburst 2'
    local SCRIPT_PATH = FOLDER .. '/AngelsGrace.lua'
    local AUTOEXEC_PATH = FOLDER .. '/autoexec'
    local RESUME_PATH = FOLDER .. '/angels-grace-resume'
    local DRY_RUN_PATH = FOLDER .. '/angels-grace-dry-run'
    local RECENT_JOBS_PATH = FOLDER .. '/angels-grace-recent-jobs'
    local SOLO_ONLY_PATH = FOLDER .. '/angels-grace-solo-only'
    local KILL_TOTALS_PATH = FOLDER .. '/angels-grace-total-kills.json'

    if makefolder then
        pcall(makefolder, 'KujosPanel')
        pcall(makefolder, FOLDER)
    end

    local state = {
        running = false,
        generation = 0,
        rejoining = false,
        rejoinRequestId = 0,
        teleportInitiatedId = nil,
        nextRejoinAt = 0,
        soloOnly = false,
        soloHopAttempts = 0,
        status = 'Disabled',
        activation = 'Waiting for a valid server',
        regions = 0,
        clusters = 0,
        liveMobs = 0,
        liveChests = 0,
        liveTargets = 0,
        attacks = 0,
        equipped = 'Checking',
        skill = 'None',
        totalConfirmedKills = 0,
        sessionKills = 0,
        mobConfirmedKills = 0,
        chestConfirmedKills = 0,
        activeKillsPerMinute = 0,
        activeKillRateStale = true,
        activeDuration = 0,
        activeStartedAt = 0,
        rollingKillWindowSeconds = 60,
        rollingKillTimestamps = {},
        confirmedKillKeys = setmetatable({}, {__mode = 'k'}),
        targetCounts = { mobs = 0, chests = 0, total = 0 },
        unassignedTargets = 0,
        totalControllerCount = 0,
        eligibleControllerCount = 0,
        excludedControllerCount = 0,
        expectedControllerCount = IS_HIDDEN_WILDS and 20 or (IS_DUNES and 12 or 21),
        expectedEligibleControllerCount = IS_HIDDEN_WILDS and 14 or (IS_DUNES and 5 or 19),
        expectedExcludedControllerCount = IS_HIDDEN_WILDS and 6 or (IS_DUNES and 7 or 2),
        controllerAuditMatchesExpected = false,
        controllerNames = {},
        excludedControllerNames = {},
        regionManifest = {},
        groupTargetCounts = {},
        physicalGroupCount = 3,
        confirmedGroupCount = IS_HIDDEN_WILDS and 3 or (IS_DUNES and 5 or 19),
        candidateRegionCount = IS_HIDDEN_WILDS and 2 or 0,
        pendingCandidateCount = IS_HIDDEN_WILDS and 3 or 0,
        manifestGroupCount = IS_HIDDEN_WILDS and 8 or (IS_DUNES and 5 or 19),
        safeGroupCount = 0,
        safePhysicalGroupCount = 0,
        pendingControllerCount = 0,
        pendingGroupCount = 0,
        pendingIdentities = {},
        currentGroupIndex = 0,
        currentGroupName = 'None',
        currentGroupTargets = 0,
        rotationCycle = 0,
        groupEmptyObservation = 6,
        groupReplicationWindow = 3,
        groupClearQuiet = 0.5,
        groupClearGrace = 0.35,
        -- A group whose manifest still reports targets but provides no reachable
        -- (in-range) live target must not hold the character forever.
        groupStaleEscape = 4,
        followTargetRefresh = 0.25,
        -- Negative offset places the character at/under the mob's body instead of
        -- hovering above it. The layer clamp still prevents sinking into the void.
        followTargetOffsetY = -2,
        -- D-024: farming positions the character under the map, ten studs beneath the
        -- freshly validated floor/terrain at the target's X/Z.
        underFloorEnabled = true,
        underFloorDepth = 10,
        followNearbyRadius = 3000,
        followLayerDelta = 200,
        followVoidReturnDepth = 80,
        followLayerVerticalTolerance = 150,
    }
    getgenv().AngelsGraceState = state
    -- Persistent per-player script kill total. Only kills confirmed by this script are
    -- counted; in-game player stats are never read or modified.
    local killTotals = {}
    if isfile and isfile(KILL_TOTALS_PATH) then
        pcall(function()
            local saved = HttpService:JSONDecode(readfile(KILL_TOTALS_PATH))
            if type(saved) == 'table' then killTotals = saved end
        end)
    end
    local killTotalKey = tostring(LocalPlayer.UserId)
    state.scriptTotalKills = tonumber(killTotals[killTotalKey]) or 0
    local lastKillTotalSave = 0
    local function saveKillTotals(force)
        local now = os.clock()
        if not force and now - lastKillTotalSave < 2 then return end
        lastKillTotalSave = now
        killTotals[killTotalKey] = state.scriptTotalKills
        pcall(writefile, KILL_TOTALS_PATH, HttpService:JSONEncode(killTotals))
    end
    -- Wait a few seconds after loading before judging server occupancy, so a slow
    -- player list or a joining friend cannot trigger an instant hop.
    state.occupiedGraceUntil = os.clock() + 3
    state.sessionStartedAt = os.clock()

    local dryRun = getgenv().AngelsGraceDryRun ~= false
    if isfile and isfile(DRY_RUN_PATH) then dryRun = readfile(DRY_RUN_PATH) ~= 'false' end
    state.dryRun = dryRun

    local resumeRequested = getgenv().AngelsGraceResume == true
        or (isfile and isfile(RESUME_PATH) and readfile(RESUME_PATH) == 'true')
    if resumeRequested and game.PlaceId ~= PLACE_ID then resumeRequested = false end

    local function setResume(value)
        resumeRequested = value == true
        getgenv().AngelsGraceResume = resumeRequested
        pcall(writefile, RESUME_PATH, tostring(resumeRequested))
    end

    -- Solo-only switch: when on, the farm refuses to share a server and hops to a
    -- fresh one (preferring an empty public server, otherwise blocking one present
    -- player and rejoining so matchmaking cannot place us with them again).
    local soloOnlyRequested = getgenv().AngelsGraceSoloOnly == true
        or (isfile and isfile(SOLO_ONLY_PATH) and readfile(SOLO_ONLY_PATH) == 'true')
    state.soloOnly = soloOnlyRequested
    local function setSoloOnly(value)
        soloOnlyRequested = value == true
        getgenv().AngelsGraceSoloOnly = soloOnlyRequested
        pcall(writefile, SOLO_ONLY_PATH, tostring(soloOnlyRequested))
        state.soloOnly = soloOnlyRequested
    end

    local recentJobOrder, recentJobSet = {}, {}
    if isfile and isfile(RECENT_JOBS_PATH) then
        pcall(function()
            local saved = HttpService:JSONDecode(readfile(RECENT_JOBS_PATH))
            if type(saved) == 'table' then
                for _, jobId in ipairs(saved) do
                    if type(jobId) == 'string' and not recentJobSet[jobId] then
                        recentJobSet[jobId] = true
                        table.insert(recentJobOrder, jobId)
                    end
                end
            end
        end)
    end
    local function saveRecentJobs()
        pcall(writefile, RECENT_JOBS_PATH, HttpService:JSONEncode(recentJobOrder))
    end
    local function rememberJob(jobId)
        if type(jobId) ~= 'string' or jobId == '' then return end
        if not recentJobSet[jobId] then
            recentJobSet[jobId] = true
            table.insert(recentJobOrder, jobId)
        end
        while #recentJobOrder > 25 do
            local oldest = table.remove(recentJobOrder, 1)
            recentJobSet[oldest] = nil
        end
        saveRecentJobs()
    end
    rememberJob(game.JobId)

    local autoConnections = {}
    local lifetimeConnections = {}
    local killTrackers = {}
    local collisionOriginals = {}
    local disabledIdleConnections = {}
    local function track(connection, lifetime)
        table.insert(lifetime and lifetimeConnections or autoConnections, connection)
        return connection
    end

    -- Approved Angel's Grace tribute Decal. The library displays its AG text
    -- fallback whenever no logo asset is supplied.
    local ANGELS_GRACE_TRIBUTE_LOGO = 'rbxassetid://16344233892'
    local function resolveLogo()
        return ANGELS_GRACE_TRIBUTE_LOGO
    end

    local Window = Library:CreateWindow({
        Title = 'Angels Grace',
        Logo = resolveLogo(),
        ReopenLogo = resolveLogo(),
        Footer = 'Swordburst 2  |  Holy automation',
        Center = true,
        AutoShow = true,
        ToggleKeybind = Enum.KeyCode.Tab,
        Size = UDim2.fromOffset(650, 430),
    })
    local Tab = Window:AddTab('Angels Grace')
    local Automation = Tab:AddLeftGroupbox('Automation')
    local Stats = Tab:AddRightGroupbox('Stats')
    local rateLabel = Stats:AddLabel('Kills/min: 0.0')
    local sessionLabel = Stats:AddLabel('Session kills: 0')
    local totalLabel = Stats:AddLabel('Total kills: 0')
    local timeLabel = Stats:AddLabel('Time: 00:00')

    -- Two user switches: the farm master switch and the solo-only server switch.
    local masterToggle = Automation:AddToggle('AutoAngelGrace', { Text = "Auto Angel's Grace" })
    local soloOnlyToggle = Automation:AddToggle('SoloServersOnly', {
        Text = 'Solo servers only',
        Default = soloOnlyRequested,
    })

    local function updateStatus()
        if getgenv().AngelsGraceDryRun == true then state.dryRun = true end
        if getgenv().AngelsGraceDryRun == false then state.dryRun = false end
        local rateSuffix = state.activeKillRateStale and ' (stale)' or ''
        local elapsed = math.max(0, os.clock() - (state.sessionStartedAt or os.clock()))
        local seconds = math.floor(elapsed)
        local hours = math.floor(seconds / 3600)
        local minutes = math.floor((seconds % 3600) / 60)
        local secs = seconds % 60
        local timeText
        if hours > 0 then
            timeText = string.format('%d:%02d:%02d', hours, minutes, secs)
        else
            timeText = string.format('%02d:%02d', minutes, secs)
        end
        state.sessionClockText = timeText
        rateLabel:SetText(string.format('Kills/min: %.1f%s', state.activeKillsPerMinute, rateSuffix))
        sessionLabel:SetText(string.format('Session kills: %d', state.sessionKills or 0))
        totalLabel:SetText(string.format('Total kills: %d', state.scriptTotalKills or 0))
        timeLabel:SetText('Time: ' .. timeText)
        if Window.SetActiveStats then
            Window:SetActiveStats(state.activeKillsPerMinute, state.sessionKills or 0,
                state.scriptTotalKills or 0, timeText)
        elseif Window.SetActiveKillRate then
            Window:SetActiveKillRate(state.activeKillsPerMinute)
        end
    end

    local function setStatus(text)
        state.status = text
        updateStatus()
    end

    local mods = {
    12671,
    4402987,
    7858636,
    13444058,
    24156180,
    35311411,
    38559058,
    45035796,
    48662268,
    50879012,
    51696441,
    55715138,
    57436909,
    59341698,
    60673083,
    62240513,
    66489540,
    68210875,
    72480719,
    75043989,
    76999375,
    81113783,
    90258662,
    93988508,
    101291900,
    102706901,
    104541778,
    109105759,
    111051084,
    121104177,
    129806297,
    151751026,
    154847513,
    154876159,
    161577703,
    161949719,
    163733925,
    167655046,
    167856414,
    173116569,
    184366742,
    194755784,
    220726786,
    225179429,
    269112100,
    271388254,
    309775741,
    349854657,
    354326302,
    357870914,
    358748060,
    367879806,
    371108489,
    373676463,
    429690599,
    434696913,
    440458342,
    448343431,
    454205259,
    455293249,
    461121215,
    478848349,
    500009807,
    533787513,
    542470517,
    571218846,
    575623917,
    630696850,
    810458354,
    852819491,
    874771971,
    918971121,
    1033291447,
    1033291716,
    1058240421,
    1099119770,
    1114937945,
    1190978597,
    1266604023,
    1379309318,
    1390415574,
    1416070243,
    1584345084,
    1607227678,
    1648776562,
    1650372835,
    1666720713,
    1728535349,
    1785469599,
    1794965093,
    1801714748,
    1868318363,
    1998442044,
    2034822362,
    2216826820,
    2324028828,
    2462374233,
    2787915712,
    360470140,
    2475151189,
    3522932153,
    3772282131,
    7557087747,
    5536587740,
    3931735673,
    33903799,
    22026533,
    417576199,
    80692318,
    102583875,
    492574273,
    468344010,
    1560324163
}

    local function findOtherPlayer()
        local normal
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= LocalPlayer then
                if table.find(mods, player.UserId) then return player, true end
                normal = normal or player
            end
        end
        return normal, false
    end

    local function soloOnlyEnabled()
        return soloOnlyRequested == true
    end

    local function occupiedFarmingAllowed()
        -- D-023: occupied farming is the default product behavior. The Solo servers
        -- only switch (or the explicit test global) restores solo-only hopping.
        return not soloOnlyEnabled() and getgenv().AngelsGraceStrictSolo ~= true
    end
    local function occupiedServerTestEnabled()
        return occupiedFarmingAllowed()
    end

    -- Solo hopping helper. Blocking is best-effort: if the executor lacks the API we
    -- still attempt a plain rejoin, and a max of five players are blocked per session.
    local blockedForSolo = {}
    local blockedForSoloCount = 0
    local function blockForSolo(player)
        if not player or type(player.UserId) ~= 'number' then return false end
        if blockedForSolo[player.UserId] then return false end
        if blockedForSoloCount >= 5 then return false end
        local ok = pcall(function() Players:BlockPlayer(player.UserId) end)
        if not ok and type(AddToBlockList) == 'function' then
            ok = pcall(function() AddToBlockList({ player.UserId }) end)
        end
        if ok then
            blockedForSolo[player.UserId] = true
            blockedForSoloCount += 1
        end
        return ok
    end

    local function enabled()
        return getgenv().AngelsGrace == true and masterToggle.Value and game.PlaceId == PLACE_ID
    end
    local function active(generation)
        return enabled() and state.running and state.generation == generation and not state.rejoining
    end
    local function combatAllowed()
        -- An explicit true immediately blocks combat, even between status refreshes.
        return state.dryRun == false and getgenv().AngelsGraceDryRun ~= true
    end

    local stopFunctions
    local function kickForMod(player)
        setResume(false)
        state.rejoinRequestId += 1
        state.rejoining = false
        state.teleportInitiatedId = nil
        masterToggle:SetValue(false)
        stopFunctions('Staff detected; kicked without rejoin')
        LocalPlayer:Kick('\n\nStaff/developer ' .. player.Name .. ' detected by Angels Grace.\n')
    end

    stopFunctions = function(reason)
        state.generation += 1
        state.running = false
        for _, connection in ipairs(autoConnections) do pcall(connection.Disconnect, connection) end
        table.clear(autoConnections)
        for _, tracker in pairs(killTrackers) do
            if tracker.disconnect then pcall(tracker.disconnect) end
        end
        killTrackers = {}
        for part, canCollide in pairs(collisionOriginals) do
            pcall(function() part.CanCollide = canCollide end)
        end
        table.clear(collisionOriginals)
        state.attacks = 0
        state.liveMobs = 0
        state.liveChests = 0
        state.liveTargets = 0
        state.targetCounts = { mobs = 0, chests = 0, total = 0 }
        state.regions = 0
        state.clusters = state.confirmedGroupCount
        state.physicalGroupCount = state.confirmedGroupCount
        state.safeGroupCount = 0
        state.safePhysicalGroupCount = 0
        state.pendingControllerCount = 0
        state.pendingGroupCount = 0
        state.pendingIdentities = {}
        state.regionManifest = {}
        state.groupTargetCounts = {}
        state.currentGroupIndex = 0
        state.currentGroupName = 'None'
        state.currentGroupTargets = 0
        state.totalConfirmedKills = 0
        state.mobConfirmedKills = 0
        state.chestConfirmedKills = 0
        state.activeKillsPerMinute = 0
        state.activeKillRateStale = true
        state.activeDuration = 0
        state.activeStartedAt = 0
        state.rollingKillTimestamps = {}
        state.confirmedKillKeys = setmetatable({}, {__mode = 'k'})
        state.activation = 'Activation stopped'
        state.selectedSkill = nil
        state.skillActiveUntil = nil
        state.skill = 'None'
        pcall(saveKillTotals, true)
        if reason then setStatus(reason) end
    end

    local function requestRejoin(reason, otherPlayer)
        if occupiedServerTestEnabled() then return end
        if not enabled() or not getgenv().AngelsGraceResume then return end
        if os.clock() < (state.occupiedGraceUntil or 0) then
            -- Give the fresh server a few seconds before treating it as occupied.
            state.nextRejoinAt = state.occupiedGraceUntil
            setStatus(reason .. '\nWaiting a few seconds after load before swapping servers...')
            return
        end
        if state.rejoining or os.clock() < state.nextRejoinAt then return end
        if soloOnlyEnabled() then
            state.soloHopAttempts = (state.soloHopAttempts or 0) + 1
            if state.soloHopAttempts > 8 then
                state.rejoining = false
                state.nextRejoinAt = 0
                setStatus('Solo-only: no empty server found after 8 attempts; stopping')
                Library:Notify('Solo servers only: no empty server found; Auto AG stopped')
                masterToggle:SetValue(false)
                return
            end
        end
        stopFunctions(reason)
        state.rejoinRequestId += 1
        local requestId = state.rejoinRequestId
        state.rejoining = true
        state.teleportInitiatedId = nil
        state.nextRejoinAt = os.clock() + 3
        local function requestIsCurrent()
            return state.rejoinRequestId == requestId and state.rejoining
                and enabled() and getgenv().AngelsGraceResume
        end
        task.spawn(function()
            if not requestIsCurrent() then return end
            if soloOnlyEnabled() then
                -- Roblox can allocate a brand-new reserved server for this place, which
                -- is a guaranteed solo instance instead of joining someone's server.
                setStatus(reason .. '\nRequesting a fresh server...')
                local reservedOk = false
                if TeleportService.TeleportAsync then
                    reservedOk = pcall(function()
                        local options = Instance.new('TeleportOptions')
                        options.ShouldReserveServer = true
                        TeleportService:TeleportAsync(PLACE_ID, { LocalPlayer }, options)
                    end)
                end
                if reservedOk then return end
                if not requestIsCurrent() then return end
                setStatus(reason .. '\nFresh server unavailable; looking for an empty server...')
            end
            setStatus(reason .. '\nSelecting a different ' .. PLACE_LABEL .. ' server...')
            local candidates, cursor, pages = {}, nil, 0
            local quietCandidates, quietMin = {}, nil
            local fetchError
            repeat
                pages += 1
                local url = 'https://games.roblox.com/v1/games/' .. tostring(PLACE_ID)
                    .. '/servers/Public?sortOrder=Asc&limit=100' .. (cursor and '&cursor=' .. cursor or '')
                local ok, body = pcall(game.HttpGet, game, url)
                if not ok then fetchError = body break end
                local decodeOk, data = pcall(HttpService.JSONDecode, HttpService, body)
                if not decodeOk or type(data) ~= 'table' then fetchError = 'Invalid server list response' break end
                for _, server in ipairs(data.data or {}) do
                    if type(server.id) == 'string' and type(server.playing) == 'number'
                        and type(server.maxPlayers) == 'number' and server.playing < server.maxPlayers
                        and not recentJobSet[server.id] then
                        if not soloOnlyEnabled() then
                            table.insert(candidates, server.id)
                        elseif server.playing == 0 then
                            table.insert(candidates, server.id)
                        else
                            if not quietMin or server.playing < quietMin then
                                quietMin = server.playing
                                quietCandidates = { server.id }
                            elseif server.playing == quietMin then
                                table.insert(quietCandidates, server.id)
                            end
                        end
                    end
                end
                cursor = data.nextPageCursor
            until not cursor or #candidates > 0 or pages >= 3
            if not requestIsCurrent() then return end
            if #candidates == 0 and soloOnlyEnabled() and #quietCandidates > 0 then
                -- No truly empty server listed; take the quietest listed one instead.
                candidates = quietCandidates
            end
            if #candidates == 0 then
                if soloOnlyEnabled() then
                    -- No empty public server is listed. Block one present player and
                    -- rejoin the same place so matchmaking should place us elsewhere.
                    local other = otherPlayer or select(1, findOtherPlayer())
                    local blocked = blockForSolo(other)
                    state.teleportInitiatedId = requestId
                    setStatus(reason .. (blocked
                        and '\nBlocked a player; rejoining for a fresh server...'
                        or '\nRejoining for a fresh server...'))
                    local teleportOk = false
                    if TeleportService.TeleportAsync then
                        teleportOk = pcall(function()
                            TeleportService:TeleportAsync(PLACE_ID, { LocalPlayer })
                        end)
                    end
                    if not teleportOk then
                        teleportOk = pcall(TeleportService.Teleport, TeleportService, PLACE_ID, LocalPlayer)
                    end
                    if not teleportOk and requestIsCurrent() then
                        state.rejoining = false
                        state.teleportInitiatedId = nil
                        state.nextRejoinAt = os.clock() + 5
                        setStatus('Solo rejoin failed; retrying')
                    end
                    return
                end
                state.rejoining = false
                state.nextRejoinAt = os.clock() + 5
                setStatus('No different public server available; retrying' .. (fetchError and ': ' .. tostring(fetchError) or ''))
                return
            end
            local serverId = candidates[math.random(#candidates)]
            rememberJob(serverId)
            state.teleportInitiatedId = requestId
            setStatus(reason .. '\nTeleporting to a different ' .. PLACE_LABEL .. ' server...')
            local ok, err = pcall(TeleportService.TeleportToPlaceInstance, TeleportService, PLACE_ID, serverId, LocalPlayer)
            if not ok and requestIsCurrent() then
                state.rejoining = false
                state.teleportInitiatedId = nil
                setStatus('Rejoin failed: ' .. tostring(err) .. '; retrying')
            end
        end)
    end

    type SpawnControllerEntry = {
        instance: Model,
        name: string,
        normalizedName: string,
        controllerIdentity: string,
        controllerPosition: Vector3,
        manifestId: string,
        observedAnchor: boolean,
        anchor: Vector3?,
    }

    type LiveTarget = {
        mob: Model,
        root: BasePart,
        position: Vector3,
        normalizedName: string,
        controllerIdentity: string,
        isChest: boolean,
    }

    type ActivationGroup = {
        index: number,
        signature: string,
        name: string,
        manifestState: string,
        classification: string,
        allowControllerDerivedAnchor: boolean,
        checkpointId: number?,
        anchor: Vector3?,
        controllers: { SpawnControllerEntry },
        expectedControllerNames: { string },
        observedControllerCount: number,
        targetCount: number,
        mobTargetCount: number,
        chestTargetCount: number,
        hasObservedAnchor: boolean,
    }

    -- These are the fourteen approved normal-mob/chest controllers. Unknown ASpawn*
    -- controllers remain excluded so a new boss/miniboss cannot become a target by accident.
    local hiddenEligibleControllerNames = {
        ASpawnDungeonBambooSpiderling = true,
        ASpawnBambooSpiderling = true,
        ASpawnTreeray = true,
        ASpawnBambooSpider = true,
        ASpawnBoneling = true,
        ASpawnBirchman = true,
        ASpawnLionProtector = true,
        ASpawnTreehorse = true,
        ASpawnDungeonDweller = true,
        ASpawnWattlechin = true,
        ASpawnWoodChest = true,
        ASpawnGoldChest = true,
        ASpawnIronChest = true,
        ASpawnAncientChest = true,
    }

    -- Normalized names of the six audited mini/boss controllers. These are never eligible.
    local hiddenExcludedControllerNames = {
        MiniBambooSpiderling = true,
        MiniDungeonDweller = true,
        Miniboss = true,
        MiniBoneling = true,
        Boss = true,
        MiniBambooSpider = true,
    }

    local function normalizeLabel(value)
        return tostring(value or ''):lower():gsub('[^%a%d]', '')
    end

    local function normalizedControllerName(name)
        local normalized = tostring(name or '')
        if normalized:sub(1, 6) == 'ASpawn' then normalized = normalized:sub(7) end
        return normalizeLabel(normalized)
    end

    -- Exact controller-to-target identity map. It is intentionally not derived from
    -- controller-pivot distance: a target must resolve to its own approved identity.
    local hiddenControllerTargetMap = {
        ASpawnBambooSpider = 'BambooSpider',
        ASpawnDungeonBambooSpiderling = 'DungeonBambooSpiderling',
        ASpawnDungeonDweller = 'DungeonDweller',
        ASpawnBoneling = 'Boneling',
        ASpawnGoldChest = 'GoldChest',
        ASpawnLionProtector = 'LionProtector',
        ASpawnBirchman = 'Birchman',
        ASpawnTreehorse = 'Treehorse',
        ASpawnTreeray = 'Treeray',
        ASpawnAncientChest = 'AncientChest',
        ASpawnWattlechin = 'Wattlechin',
        ASpawnBambooSpiderling = 'BambooSpiderling',
        ASpawnWoodChest = 'WoodChest',
        ASpawnIronChest = 'IronChest',
    }

    -- Exact approved Mobs model identities (normalized aliases). Unknown model names
    -- fail closed, even when they are children of workspace.Mobs.
    local hiddenTargetIdentityAliases = {
        bamboospider = { 'BambooSpider' },
        dungeonbamboospiderling = { 'DungeonBambooSpiderling' },
        dungeondweller = { 'DungeonDweller' },
        boneling = { 'Boneling' },
        goldchest = { 'GoldChest' },
        lionprotector = { 'LionProtector' },
        birchman = { 'Birchman' },
        treehorse = { 'Treehorse' },
        treeray = { 'Treeray' },
        ancientchest = { 'AncientChest' },
        wattlechin = { 'Wattlechin' },
        wattlechincrocodile = { 'Wattlechin' },
        -- The live Catacombs model and the separate pending-region model share this
        -- exact name. Context resolution below may choose only these two identities.
        bamboospiderling = { 'DungeonBambooSpiderling', 'BambooSpiderling' },
        woodchest = { 'WoodChest' },
        ironchest = { 'IronChest' },
    }

    local approvedChestTargetIdentities = {
        GoldChest = true,
        AncientChest = true,
        WoodChest = true,
        IronChest = true,
    }

    -- Exact audited duplicate-name context rules. The bands are region-scale so
    -- normal vertical variation inside one layer cannot silently drop a real mob,
    -- while the two regions stay thousands of studs apart and mutually exclusive.
    local hiddenDuplicateTargetContextRules = {
        bamboospiderling = {
            { identity = 'DungeonBambooSpiderling', minimumY = 1800, maximumY = 2050 },
            { identity = 'BambooSpiderling', minimumY = 5000, maximumY = 5400 },
        },
    }

    -- Desolate Dunes (place 580239979) Floor 5 configuration. Only normal Floor-5 mob
    -- controllers are eligible; boss, miniboss, patrol/defender and other-floor chest
    -- controllers stay excluded.
    local dunesEligibleControllerNames = {
        ASpawnGirdledLizard = true,
        ASpawnDesertVulture = true,
        ASpawnSandScorpion = true,
        ASpawnAngryCactus = true,
        ASpawnGiantCentipede = true,
    }
    local dunesExcludedControllerNames = {
        Boss = true,
        Miniboss = true,
        CentaurianDefender = true,
        ElitePatrol = true,
        GreenPatrol = true,
        GoldChest = true,
        IronChest = true,
    }
    local dunesControllerTargetMap = {
        ASpawnGirdledLizard = 'GirdledLizard',
        ASpawnDesertVulture = 'DesertVulture',
        ASpawnSandScorpion = 'SandScorpion',
        ASpawnAngryCactus = 'AngryCactus',
        ASpawnGiantCentipede = 'GiantCentipede',
    }
    local dunesTargetIdentityAliases = {
        girdledlizard = { 'GirdledLizard' },
        desertvulture = { 'DesertVulture' },
        sandscorpion = { 'SandScorpion' },
        angrycactus = { 'AngryCactus' },
        giantcentipede = { 'GiantCentipede' },
    }
    local dunesDuplicateTargetContextRules = {}

    -- Mount Misery (place 573267292, Floor 9). Only the two "Mini" controllers are
    -- excluded; every other normal-mob/chest controller is eligible. Several
    -- controllers share one mob type, so targets resolve to the nearest same-identity
    -- controller.
    local miseryEligibleControllerNames = {
        ASpawnBattingEye1 = true,
        ASpawnBattingEye2 = true,
        ASpawnDungeonReptasaurus = true,
        ASpawnDungeonUndeadWarrior = true,
        ASpawnEnragedLingerer = true,
        ASpawnEnt1 = true,
        ASpawnEnt2 = true,
        ASpawnEnt3 = true,
        ASpawnFishrockSpider1 = true,
        ASpawnFishrockSpider2 = true,
        ASpawnGoldChest = true,
        ASpawnIronChest = true,
        ASpawnLingerer1 = true,
        ASpawnLingerer2 = true,
        ASpawnLingerer3 = true,
        ASpawnReptasaurus = true,
        ASpawnUndeadBerserker = true,
        ASpawnUndeadWarriors1 = true,
        ASpawnUndeadWarriors2 = true,
    }
    local miseryExcludedControllerNames = {
        GargReaperMini = true,
        PolySerpMini = true,
    }
    local miseryControllerTargetMap = {
        ASpawnBattingEye1 = 'BattingEye',
        ASpawnBattingEye2 = 'BattingEye',
        ASpawnDungeonReptasaurus = 'DungeonReptasaurus',
        ASpawnDungeonUndeadWarrior = 'DungeonUndeadWarrior',
        ASpawnEnragedLingerer = 'EnragedLingerer',
        ASpawnEnt1 = 'Ent',
        ASpawnEnt2 = 'Ent',
        ASpawnEnt3 = 'Ent',
        ASpawnFishrockSpider1 = 'FishrockSpider',
        ASpawnFishrockSpider2 = 'FishrockSpider',
        ASpawnGoldChest = 'GoldChest',
        ASpawnIronChest = 'IronChest',
        ASpawnLingerer1 = 'Lingerer',
        ASpawnLingerer2 = 'Lingerer',
        ASpawnLingerer3 = 'Lingerer',
        ASpawnReptasaurus = 'Reptasaurus',
        ASpawnUndeadBerserker = 'UndeadBerserker',
        ASpawnUndeadWarriors1 = 'UndeadWarriors',
        ASpawnUndeadWarriors2 = 'UndeadWarriors',
    }
    local miseryTargetIdentityAliases = {
        battingeye = { 'BattingEye' },
        dungeonreptasaurus = { 'DungeonReptasaurus' },
        dungeonundeadwarrior = { 'DungeonUndeadWarrior' },
        enragedlingerer = { 'EnragedLingerer' },
        ent = { 'Ent' },
        fishrockspider = { 'FishrockSpider' },
        goldchest = { 'GoldChest' },
        ironchest = { 'IronChest' },
        lingerer = { 'Lingerer' },
        reptasaurus = { 'Reptasaurus' },
        undeadberserker = { 'UndeadBerserker' },
        undeadwarrior = { 'UndeadWarriors' },
        undeadwarriors = { 'UndeadWarriors' },
    }
    local miseryDuplicateTargetContextRules = {}

    local eligibleControllerNames = IS_DUNES and dunesEligibleControllerNames
        or (IS_MOUNT_MISERY and miseryEligibleControllerNames or hiddenEligibleControllerNames)
    local excludedControllerNames = IS_DUNES and dunesExcludedControllerNames
        or (IS_MOUNT_MISERY and miseryExcludedControllerNames or hiddenExcludedControllerNames)
    local approvedControllerTargetMap = IS_DUNES and dunesControllerTargetMap
        or (IS_MOUNT_MISERY and miseryControllerTargetMap or hiddenControllerTargetMap)
    local approvedTargetIdentityAliases = IS_DUNES and dunesTargetIdentityAliases
        or (IS_MOUNT_MISERY and miseryTargetIdentityAliases or hiddenTargetIdentityAliases)
    local auditedDuplicateTargetContextRules = IS_DUNES and dunesDuplicateTargetContextRules
        or (IS_MOUNT_MISERY and miseryDuplicateTargetContextRules or hiddenDuplicateTargetContextRules)

    local eligibleControllerLookup = {}
    local approvedControllerIdentityByNormalized = {}
    local approvedTargetIdentityLookup = {}
    for name in pairs(eligibleControllerNames) do
        local controllerName = name
        if controllerName:sub(1, 6) == 'ASpawn' then controllerName = controllerName:sub(7) end
        local normalized = normalizeLabel(controllerName)
        eligibleControllerLookup[normalized] = true
        local targetIdentity = approvedControllerTargetMap[name]
        if targetIdentity then
            approvedControllerIdentityByNormalized[normalized] = targetIdentity
            approvedTargetIdentityLookup[targetIdentity] = true
        end
    end

    local excludedControllerLookup = {}
    for name in pairs(excludedControllerNames) do
        excludedControllerLookup[normalizeLabel(name)] = true
    end
    local excludedTargetModelNames = {}
    for name in pairs(excludedControllerNames) do
        excludedTargetModelNames[normalizeLabel(name)] = true
    end

    -- Truthful audit manifest. Only the first three entries are confirmed physical
    -- co-activation groups. AncientChest/Wattlechin are candidate regions, while the
    -- last three controllers remain explicitly pending until a safe anchor is observed.
    local hiddenManifestDefinitions = {
        {
            id = 'catacombs-inner',
            name = 'Catacombs inner',
            manifestState = 'confirmed',
            classification = 'confirmed co-activation group',
            checkpointId = 1,
            controllers = {
                'ASpawnBambooSpider',
                'ASpawnDungeonBambooSpiderling',
                'ASpawnDungeonDweller',
                'ASpawnBoneling',
            },
        },
        {
            id = 'lions-throne',
            name = "Lion's Throne / boss-side",
            manifestState = 'confirmed',
            classification = 'confirmed co-activation group',
            checkpointId = 2,
            controllers = {
                'ASpawnGoldChest',
                'ASpawnLionProtector',
            },
        },
        {
            id = 'northern-surface',
            name = 'Northern surface',
            manifestState = 'confirmed',
            classification = 'confirmed co-activation group',
            checkpointId = 3,
            controllers = {
                'ASpawnBirchman',
                'ASpawnTreehorse',
                'ASpawnTreeray',
            },
        },
        {
            id = 'ancient-chest-candidate',
            name = 'AncientChest',
            manifestState = 'candidate',
            classification = 'candidate standalone region',
            allowControllerDerivedAnchor = true,
            controllers = { 'ASpawnAncientChest' },
        },
        {
            id = 'wattlechin-candidate',
            name = 'Wattlechin',
            manifestState = 'candidate',
            classification = 'candidate standalone region',
            allowControllerDerivedAnchor = true,
            controllers = { 'ASpawnWattlechin' },
        },
        {
            id = 'bamboo-spiderling-pending',
            name = 'BambooSpiderling',
            manifestState = 'pending',
            classification = 'candidate pending anchor',
            controllers = { 'ASpawnBambooSpiderling' },
        },
        {
            id = 'wood-chest-pending',
            name = 'WoodChest',
            manifestState = 'pending',
            classification = 'candidate pending anchor',
            controllers = { 'ASpawnWoodChest' },
        },
        {
            id = 'iron-chest-pending',
            name = 'IronChest',
            manifestState = 'pending',
            classification = 'candidate pending anchor',
            controllers = { 'ASpawnIronChest' },
        },
    }

    -- Desolate Dunes Floor 5: one region per approved spawn controller. Their ground
    -- points are derived from the controller pivots at runtime.
    local dunesManifestDefinitions = {
        {
            id = 'dunes-girdled-lizard',
            name = 'Girdled Lizard',
            manifestState = 'confirmed',
            classification = 'spawn region',
            controllers = { 'ASpawnGirdledLizard' },
        },
        {
            id = 'dunes-desert-vulture',
            name = 'Desert Vulture',
            manifestState = 'confirmed',
            classification = 'spawn region',
            controllers = { 'ASpawnDesertVulture' },
        },
        {
            id = 'dunes-sand-scorpion',
            name = 'Sand Scorpion',
            manifestState = 'confirmed',
            classification = 'spawn region',
            controllers = { 'ASpawnSandScorpion' },
        },
        {
            id = 'dunes-angry-cactus',
            name = 'Angry Cactus',
            manifestState = 'confirmed',
            classification = 'spawn region',
            controllers = { 'ASpawnAngryCactus' },
        },
        {
            id = 'dunes-giant-centipede',
            name = 'Giant Centipede',
            manifestState = 'confirmed',
            classification = 'spawn region',
            controllers = { 'ASpawnGiantCentipede' },
        },
    }

    -- Mount Misery: one region per eligible controller so duplicate mob types are
    -- still farmed at their own spawn points.
    local miseryControllerRegions = {
        { 'ASpawnBattingEye1', 'misery-batting-eye-1', 'Batting Eye' },
        { 'ASpawnBattingEye2', 'misery-batting-eye-2', 'Batting Eye' },
        { 'ASpawnDungeonReptasaurus', 'misery-dungeon-reptasaurus', 'Dungeon Reptasaurus' },
        { 'ASpawnDungeonUndeadWarrior', 'misery-dungeon-undead-warrior', 'Dungeon Undead Warrior' },
        { 'ASpawnEnragedLingerer', 'misery-enraged-lingerer', 'Enraged Lingerer' },
        { 'ASpawnEnt1', 'misery-ent-1', 'Ent' },
        { 'ASpawnEnt2', 'misery-ent-2', 'Ent' },
        { 'ASpawnEnt3', 'misery-ent-3', 'Ent' },
        { 'ASpawnFishrockSpider1', 'misery-fishrock-spider-1', 'Fishrock Spider' },
        { 'ASpawnFishrockSpider2', 'misery-fishrock-spider-2', 'Fishrock Spider' },
        { 'ASpawnGoldChest', 'misery-gold-chest', 'Gold Chest' },
        { 'ASpawnIronChest', 'misery-iron-chest', 'Iron Chest' },
        { 'ASpawnLingerer1', 'misery-lingerer-1', 'Lingerer' },
        { 'ASpawnLingerer2', 'misery-lingerer-2', 'Lingerer' },
        { 'ASpawnLingerer3', 'misery-lingerer-3', 'Lingerer' },
        { 'ASpawnReptasaurus', 'misery-reptasaurus', 'Reptasaurus' },
        { 'ASpawnUndeadBerserker', 'misery-undead-berserker', 'Undead Berserker' },
        { 'ASpawnUndeadWarriors1', 'misery-undead-warriors-1', 'Undead Warrior' },
        { 'ASpawnUndeadWarriors2', 'misery-undead-warriors-2', 'Undead Warrior' },
    }
    local miseryManifestDefinitions = {}
    for _, entry in ipairs(miseryControllerRegions) do
        table.insert(miseryManifestDefinitions, {
            id = entry[2],
            name = entry[3],
            manifestState = 'confirmed',
            classification = 'spawn region',
            controllers = { entry[1] },
        })
    end

    local controllerManifestDefinitions = IS_DUNES and dunesManifestDefinitions
        or (IS_MOUNT_MISERY and miseryManifestDefinitions or hiddenManifestDefinitions)

    local manifestDefinitionByController = {}
    for _, definition in ipairs(controllerManifestDefinitions) do
        for _, controllerName in ipairs(definition.controllers) do
            manifestDefinitionByController[controllerName] = definition
        end
    end

    -- Audited checkpoint positions are only physical-region metadata. Each one must
    -- pass a fresh, conservative downward surface validation before becoming an anchor.
    local hiddenCheckpointMetadata = {
        [1] = { name = 'Catacombs inner', position = Vector3.new(-2064.54, 1920.16, 1271.87), groundDepthHint = 18.2 },
        [2] = { name = "Lion's Throne", position = Vector3.new(-2318.71, 2101.21, 480.50), groundDepthHint = 31.15 },
        [3] = { name = 'Northern surface', position = Vector3.new(-1308.11, 5165.49, -758.73) },
    }

    local checkpointMetadata = IS_HIDDEN_WILDS and hiddenCheckpointMetadata or {}

    local function isExcludedTargetModel(mob)
        if not mob or not mob:IsA('Model') then return true end
        local name = normalizedControllerName(mob.Name)
        for excludedName in pairs(excludedTargetModelNames) do
            if name == excludedName or name:sub(1, #excludedName) == excludedName then return true end
        end
        for _, marker in ipairs({'Boss', 'IsBoss', 'Miniboss', 'MiniBoss', 'IsMiniboss', 'IsMiniBoss'}) do
            if mob:GetAttribute(marker) == true then return true end
        end
        local entity = mob:FindFirstChild('Entity')
        if entity then
            for _, marker in ipairs({'Boss', 'IsBoss', 'Miniboss', 'MiniBoss', 'IsMiniboss', 'IsMiniBoss'}) do
                if entity:FindFirstChild(marker) or entity:GetAttribute(marker) == true then return true end
            end
        end
        return false
    end

    local runtimeEligibleControllers = {}
    -- Anchors validated during this session are reused for groups that are
    -- currently empty, so every reachable region stays in the rotation.
    local cachedGroupAnchors = {}
    -- Spawn-controller ground probes are expensive; cache them per controller
    -- instance and only re-probe when the controller moves or a failed probe ages.
    local spawnAnchorCache = setmetatable({}, {__mode = 'k'})

    local function finitePosition(position)
        return position.X == position.X and position.Y == position.Y and position.Z == position.Z
            and math.abs(position.X) < 10000000 and math.abs(position.Y) < 10000000
            and math.abs(position.Z) < 10000000
    end

    local function finiteNumber(value)
        return type(value) == 'number' and value == value
            and value ~= math.huge and value ~= -math.huge
    end

    local function resolveAuditedDuplicateTargetIdentity(alias, candidates, rootY)
        if type(alias) ~= 'string' or type(candidates) ~= 'table' or not finiteNumber(rootY) then
            return nil
        end

        local rules = auditedDuplicateTargetContextRules[alias]
        if not rules or #rules ~= 2 or #candidates ~= 2 then return nil end

        local candidateSet = {}
        local candidateCount = 0
        for _, identity in ipairs(candidates) do
            if type(identity) ~= 'string' or candidateSet[identity] then return nil end
            candidateSet[identity] = true
            candidateCount += 1
        end

        local ruleSet = {}
        local ruleCount = 0
        for _, rule in ipairs(rules) do
            local identity = rule.identity
            if type(identity) ~= 'string' or ruleSet[identity]
                or not finiteNumber(rule.minimumY) or not finiteNumber(rule.maximumY)
                or rule.minimumY > rule.maximumY then return nil end
            ruleSet[identity] = true
            ruleCount += 1
        end

        -- Exact set equality is required; order and distance are irrelevant.
        if candidateCount ~= ruleCount then return nil end
        for identity in pairs(candidateSet) do
            if not ruleSet[identity] then return nil end
        end
        for identity in pairs(ruleSet) do
            if not candidateSet[identity] then return nil end
        end

        local matches = {}
        for _, rule in ipairs(rules) do
            if rootY >= rule.minimumY and rootY <= rule.maximumY then
                table.insert(matches, rule.identity)
            end
        end
        if #matches ~= 1 then return nil end
        return matches[1]
    end

    local function controllerForIdentity(controllers, identity, referencePosition)
        -- Multiple controllers can share one mob identity (for example several Ent or
        -- Lingerer spawners). Resolve to the nearest same-identity controller instead
        -- of failing, so duplicate spawners stay farmable.
        local best, bestDistance = nil, math.huge
        for _, controller in ipairs(controllers or {}) do
            if controller.controllerIdentity == identity then
                if referencePosition then
                    local distance = (controller.controllerPosition - referencePosition).Magnitude
                    if distance < bestDistance then
                        best, bestDistance = controller, distance
                    end
                elseif not best then
                    best = controller
                end
            end
        end
        return best
    end

    local function approvedTargetCandidates(mob)
        if not mob or not mob:IsA('Model') or mob.Parent ~= Mobs then return nil end
        if Players:GetPlayerFromCharacter(mob) or isExcludedTargetModel(mob) then return nil end
        local name = mob.Name:lower()
        if name == 'irath the lion' or name == 'rotling' or name:find('boss', 1, true)
            or name:find('miniboss', 1, true) or name:find('mini boss', 1, true) then return nil end
        local candidates = approvedTargetIdentityAliases[normalizeLabel(mob.Name)]
        if not candidates then return nil end
        for _, identity in ipairs(candidates) do
            if not approvedTargetIdentityLookup[identity] then return nil end
        end
        return candidates
    end

    local function resolveApprovedTargetIdentity(mob)
        local candidates = approvedTargetCandidates(mob)
        if not candidates then return nil end
        if #candidates == 1 then return candidates[1] end
        if #candidates ~= 2 then return nil end

        -- The duplicate alias is resolved only from a real live root and the
        -- exact audited Y bands. A model pivot or controller position is never
        -- a substitute for the observed root context.
        local root = mob:FindFirstChild('HumanoidRootPart')
        if not root or not root:IsA('BasePart') then return nil end
        local rootPosition = root.Position
        if not finitePosition(rootPosition) then return nil end
        return resolveAuditedDuplicateTargetIdentity(
            normalizeLabel(mob.Name),
            candidates,
            rootPosition.Y
        )
    end

    local function targetControllerIdentity(mob)
        return resolveApprovedTargetIdentity(mob)
    end

    local function isTargetMob(mob)
        return targetControllerIdentity(mob) ~= nil
    end

    local function isDead(mob)
        local entity = mob and mob:FindFirstChild('Entity')
        local health = entity and entity:FindFirstChild('Health')
        return not (mob and mob.Parent and mob:FindFirstChild('HumanoidRootPart') and health
            and health.Value > 0 and (not entity:FindFirstChild('HitLives') or entity.HitLives.Value > 0))
    end

    local function collectLiveTargets()
        local targets = {}
        for _, mob in ipairs(Mobs:GetChildren()) do
            local identity = resolveApprovedTargetIdentity(mob)
            if identity and not isDead(mob) then
                local root = mob:FindFirstChild('HumanoidRootPart')
                if root and root:IsA('BasePart') then
                    table.insert(targets, {
                        mob = mob,
                        root = root,
                        position = root.Position,
                        normalizedName = identity,
                        controllerIdentity = identity,
                        isChest = approvedChestTargetIdentities[identity] == true
                            or mob.Name:lower():find('chest', 1, true) ~= nil,
                    })
                end
            end
        end
        return targets
    end

    local function discoverSpawnControllers()
        local allControllers, eligibleControllers = {}, {}
        local allNames, excludedNames = {}, {}
        for _, descendant in ipairs(workspace:GetDescendants()) do
            if descendant:IsA('Model') and descendant.Name:sub(1, 6) == 'ASpawn' then
                local normalizedName = normalizedControllerName(descendant.Name)
                local controllerIdentity = approvedControllerIdentityByNormalized[normalizedName]
                local definition = manifestDefinitionByController[descendant.Name]
                local controllerPosition = descendant.WorldPivot.Position
                local entry = {
                    instance = descendant,
                    name = descendant.Name,
                    normalizedName = normalizedName,
                    controllerIdentity = controllerIdentity or '',
                    controllerPosition = controllerPosition,
                    manifestId = definition and definition.id or '',
                    observedAnchor = false,
                    anchor = nil,
                }
                table.insert(allControllers, entry)
                table.insert(allNames, descendant.Name)
                if controllerIdentity and eligibleControllerLookup[normalizedName]
                    and not excludedControllerLookup[normalizedName] then
                    table.insert(eligibleControllers, entry)
                else
                    table.insert(excludedNames, descendant.Name)
                end
            end
        end
        table.sort(allControllers, function(a, b)
            if a.name == b.name then return a.instance:GetFullName() < b.instance:GetFullName() end
            return a.name < b.name
        end)
        table.sort(eligibleControllers, function(a, b)
            if a.name == b.name then return a.instance:GetFullName() < b.instance:GetFullName() end
            return a.name < b.name
        end)
        table.sort(allNames)
        table.sort(excludedNames)
        state.totalControllerCount = #allControllers
        state.eligibleControllerCount = #eligibleControllers
        state.excludedControllerCount = #allControllers - #eligibleControllers
        state.controllerAuditMatchesExpected = state.totalControllerCount == state.expectedControllerCount
            and state.eligibleControllerCount == state.expectedEligibleControllerCount
            and state.excludedControllerCount == state.expectedExcludedControllerCount
        state.controllerNames = allNames
        state.excludedControllerNames = excludedNames
        return eligibleControllers
    end

    local activationGroundParams = RaycastParams.new()
    activationGroundParams.FilterType = Enum.RaycastFilterType.Exclude
    local excludedRaycastInstances = { Mobs }
    local charactersFolder = workspace:FindFirstChild('Characters')
    if charactersFolder then table.insert(excludedRaycastInstances, charactersFolder) end
    local localCharacter = LocalPlayer.Character
    if localCharacter then table.insert(excludedRaycastInstances, localCharacter) end
    activationGroundParams.FilterDescendantsInstances = excludedRaycastInstances
    activationGroundParams.IgnoreWater = true
    activationGroundParams.RespectCanCollide = true

    -- Same filters, but allowed to detect the two audited decorative surfaces that
    -- are non-collidable. Only `safeAnchorFromController` may use this probe.
    local surfaceProbeParams = RaycastParams.new()
    surfaceProbeParams.FilterType = Enum.RaycastFilterType.Exclude
    surfaceProbeParams.FilterDescendantsInstances = excludedRaycastInstances
    surfaceProbeParams.IgnoreWater = true

    local groundSearchOffsets = {
        Vector3.new(0, 0, 0),
        Vector3.new(12, 0, 0), Vector3.new(-12, 0, 0),
        Vector3.new(0, 0, 12), Vector3.new(0, 0, -12),
        Vector3.new(12, 0, 12), Vector3.new(-12, 0, -12),
        Vector3.new(12, 0, -12), Vector3.new(-12, 0, 12),
        Vector3.new(24, 0, 0), Vector3.new(-24, 0, 0),
        Vector3.new(0, 0, 24), Vector3.new(0, 0, -24),
    }

    local function validateSafeGroundHit(hit, source, maximumHeightAboveSource)
        if not hit or not finitePosition(hit.Position) or hit.Normal.Y < 0.5 then return nil end
        if maximumHeightAboveSource and hit.Position.Y > source.Y + maximumHeightAboveSource then return nil end

        local instance = hit.Instance
        if instance:IsA('Terrain') then return hit end
        if not instance:IsA('BasePart') or not instance.CanCollide then return nil end

        local effectiveLocalTransparency = math.clamp(
            instance.Transparency + instance.LocalTransparencyModifier,
            0,
            1
        )
        if effectiveLocalTransparency > 0.01 then return nil end

        local path = string.lower(instance:GetFullName())
        local partName = string.lower(instance.Name)
        -- These audited geometries are known unsafe even if they happen to collide.
        if path:find('invisibleroof', 1, true) or path:find('surfaceinviswalls', 1, true)
            or path:find('waterbarrier', 1, true) then return nil end
        if path:find('canopy', 1, true) or path:find('leaf', 1, true)
            or path:find('leaves', 1, true) or path:find('foliage', 1, true)
            or path:find('treetop', 1, true) or path:find('tree_top', 1, true) then return nil end
        if path:find('rain', 1, true) then return nil end
        -- Only audited traversable floor/stairs layers are eligible. Generic Invis,
        -- MainWalls and MainRoofs ancestor paths are allowed for such a floor.
        if not path:find('floor', 1, true) and not path:find('stairs', 1, true) then return nil end
        if partName:find('roof', 1, true) or partName:find('wall', 1, true)
            or partName:find('barrier', 1, true) then return nil end
        return hit
    end

    local function safeGroundRaycast(source, verticalUp, verticalDown, maximumHeightAboveSource)
        if not finitePosition(source) then return nil end
        -- This is strictly downward. No controller pivot is ever probed upward.
        local start = source + Vector3.new(0, verticalUp, 0)
        local hit = workspace:Raycast(start, Vector3.new(0, -(verticalUp + verticalDown), 0), activationGroundParams)
        return validateSafeGroundHit(hit, source, maximumHeightAboveSource)
    end

    local auditedCandidateSurfacePaths = {
        ASpawnAncientChest = {
            'workspace.optimizedmap.surfacedetails.secretcavern.floorrocks.small rocks1',
        },
        ASpawnWattlechin = {
            'workspace.optimizedmap.surfacedetails.floorplants.a_cove.meshpart',
        },
    }

    -- Maximum vertical drops are bounded from the audited F4 hits (0.308 and
    -- 2.917 studs). A changed, vanished or materially displaced hit fails closed.
    local auditedCandidateMaximumDrops = {
        ASpawnAncientChest = 1,
        ASpawnWattlechin = 4,
    }

    local function safeAnchorFromController(controllerName, controllerPosition)
        -- Audited candidate-only path: the exact controller pivot is search metadata,
        -- while the destination is always the independently validated hit position.
        local allowedPaths = auditedCandidateSurfacePaths[controllerName]
        if not allowedPaths or not finitePosition(controllerPosition) then return nil end
        local maximumDrop = auditedCandidateMaximumDrops[controllerName]
        if not maximumDrop then return nil end

        local function auditedPathMatches(instance)
            local path = string.lower(instance:GetFullName())
            for _, allowedPath in ipairs(allowedPaths) do
                if path == allowedPath then return true end
            end
            return false
        end

        local function acceptAuditedHit(hit)
            if not hit or not hit.Instance:IsA('BasePart') then return nil end
            if not auditedPathMatches(hit.Instance) then return nil end
            if hit.Normal.Y < 0.9 then return nil end
            if math.abs(hit.Position.X - controllerPosition.X) > 0.01
                or math.abs(hit.Position.Z - controllerPosition.Z) > 0.01 then return nil end
            local verticalDrop = controllerPosition.Y - hit.Position.Y
            if verticalDrop < 0 or verticalDrop > maximumDrop then return nil end
            return hit.Position + Vector3.new(0, 4, 0)
        end

        -- Strict pass: collidable floor/stairs geometry only.
        local strictHit = workspace:Raycast(controllerPosition, Vector3.new(0, -400, 0), activationGroundParams)
        local strictAnchor = acceptAuditedHit(validateSafeGroundHit(strictHit, controllerPosition, 8))
        if strictAnchor then return strictAnchor end

        -- Audited decorative surface pass: these two whitelisted surfaces are
        -- opaque, upward-facing and directly beneath their controller but are not
        -- collidable. The destination is still the exact audited hit, bounded by
        -- the same measured maximum drop.
        local auditedHit = workspace:Raycast(controllerPosition, Vector3.new(0, -400, 0), surfaceProbeParams)
        if auditedHit and auditedHit.Instance:IsA('BasePart') then
            local part = auditedHit.Instance
            local effectiveTransparency = math.clamp(
                part.Transparency + part.LocalTransparencyModifier, 0, 1)
            local path = string.lower(part:GetFullName())
            local unsafePath = path:find('invisibleroof', 1, true) or path:find('surfaceinviswalls', 1, true)
                or path:find('waterbarrier', 1, true) or path:find('canopy', 1, true)
                or path:find('rain', 1, true)
            if effectiveTransparency <= 0.01 and not unsafePath then
                return acceptAuditedHit(auditedHit)
            end
        end
        return nil
    end

    -- Ground point directly beneath a spawn controller. The controller pivot is
    -- discovery metadata only: the destination is always the independently probed
    -- surface, and it must be opaque, upward-facing and within a short drop.
    local function raycastSpawnGround(source, maximumDrop)
        if not finitePosition(source) then return nil end
        local origin = source + Vector3.new(0, 6, 0)
        local remaining = maximumDrop + 6
        -- Transparent decorative planes (for example F9SurfaceAsh) and canopy layers
        -- can sit above the real floor; skip past unusable hits instead of failing.
        for _ = 1, 4 do
            local hit = workspace:Raycast(origin, Vector3.new(0, -remaining, 0), surfaceProbeParams)
            if not hit then return nil end
            local instance = hit.Instance
            local drop = source.Y - hit.Position.Y
            local usable = false
            if instance:IsA('Terrain') then
                usable = hit.Normal.Y >= 0.9 and drop >= -2 and drop <= maximumDrop
            elseif instance:IsA('BasePart') then
                local effective = math.clamp(instance.Transparency + instance.LocalTransparencyModifier, 0, 1)
                local path = string.lower(instance:GetFullName())
                local partName = string.lower(instance.Name)
                local unsafe = path:find('invisibleroof', 1, true) or path:find('surfaceinviswalls', 1, true)
                    or path:find('waterbarrier', 1, true) or path:find('canopy', 1, true)
                    or path:find('rain', 1, true) or path:find('foliage', 1, true)
                    or path:find('treetop', 1, true) or path:find('leaves', 1, true)
                    or path:find('ash', 1, true)
                usable = effective <= 0.01 and not unsafe and hit.Normal.Y >= 0.9
                    and not partName:find('roof', 1, true) and not partName:find('wall', 1, true)
                    and not partName:find('barrier', 1, true)
                    and drop >= -2 and drop <= maximumDrop
            end
            if usable then return hit end
            local consumed = origin.Y - hit.Position.Y
            remaining = remaining - consumed - 1
            if remaining <= 0 then return nil end
            origin = Vector3.new(origin.X, hit.Position.Y - 1, origin.Z)
        end
        return nil
    end

    local function safeSpawnAnchorFromController(controllerPosition)
        -- Desert and mountain controller pivots can sit above cliffs or decorative
        -- layers; the nearest valid ground is still the destination, so allow a
        -- larger drop outside Hidden Wilds.
        local maximumDrop = IS_HIDDEN_WILDS and 60 or 200
        for _, offset in ipairs(groundSearchOffsets) do
            local hit = raycastSpawnGround(controllerPosition + offset, maximumDrop)
            if hit then return hit.Position + Vector3.new(0, 4, 0) end
        end
        return nil
    end

    local function safeAnchorNearTarget(position)
        for _, offset in ipairs(groundSearchOffsets) do
            local source = position + offset
            local hit = safeGroundRaycast(source, 8, 64, 6)
            if hit then return hit.Position + Vector3.new(0, 4, 0) end
        end
        return nil
    end

    -- Under-map spots inside thick terrain are rejected by the server for melee, so
    -- only use them when the exact point is free of geometry.
    local clearanceParams = OverlapParams.new()
    clearanceParams.FilterType = Enum.RaycastFilterType.Exclude
    local function positionClear(position)
        if not finitePosition(position) then return false end
        local character = LocalPlayer.Character
        local filter = { Mobs }
        if character then table.insert(filter, character) end
        clearanceParams.FilterDescendantsInstances = filter
        local ok, parts = pcall(workspace.GetPartBoundsInBox, workspace,
            CFrame.new(position), Vector3.new(2, 4, 2), clearanceParams)
        if not ok then return false end
        return #parts == 0
    end

    local function safeAnchorNearCheckpoint(checkpoint)
        if not checkpoint then return nil end
        for _, offset in ipairs(groundSearchOffsets) do
            local source = checkpoint.position + offset
            local hit = safeGroundRaycast(source, 6, 96, 8)
            if hit then
                if checkpoint.groundDepthHint then
                    local depth = source.Y - hit.Position.Y
                    if math.abs(depth - checkpoint.groundDepthHint) > 12 then
                        -- A stale depth hint must not permanently block a region whose
                        -- current hit is still the same audited floor/stairs geometry
                        -- directly beneath the checkpoint.
                        local accepted = offset == Vector3.new(0, 0, 0)
                            and depth >= 0 and depth <= 45 and hit.Normal.Y >= 0.9
                        if not accepted then continue end
                    end
                end
                return hit.Position + Vector3.new(0, 4, 0)
            end
        end
        return nil
    end

    local function resolveTargetController(controllers, target)
        local best, bestDistance = nil, math.huge
        for _, controller in ipairs(controllers or {}) do
            if controller.controllerIdentity == target.controllerIdentity then
                local distance = target.position
                    and (controller.controllerPosition - target.position).Magnitude or 0
                if distance < bestDistance then
                    best, bestDistance = controller, distance
                end
            end
        end
        return best
    end

    local function buildActivationGroups(controllers)
        local groups = {}
        local groupById = {}
        for _, definition in ipairs(controllerManifestDefinitions) do
            local group = {
                index = #groups + 1,
                signature = definition.id,
                name = definition.name,
                manifestState = definition.manifestState,
                classification = definition.classification,
                allowControllerDerivedAnchor = definition.allowControllerDerivedAnchor == true,
                checkpointId = definition.checkpointId,
                anchor = nil,
                controllers = {},
                expectedControllerNames = definition.controllers,
                observedControllerCount = 0,
                targetCount = 0,
                mobTargetCount = 0,
                chestTargetCount = 0,
                hasObservedAnchor = false,
            }
            table.insert(groups, group)
            groupById[definition.id] = group
        end

        for _, controller in ipairs(controllers) do
            local definition = manifestDefinitionByController[controller.name]
            local group = definition and groupById[definition.id] or nil
            if group then
                table.insert(group.controllers, controller)
                group.observedControllerCount += 1
            end
        end

        -- Only the two audited candidate standalone groups may use a controller-derived
        -- anchor. The pivot is never a destination; the exact audited hit is revalidated.
        for _, group in ipairs(groups) do
            if group.allowControllerDerivedAnchor then
                for _, controller in ipairs(group.controllers) do
                    local anchor = safeAnchorFromController(controller.name, controller.controllerPosition)
                    if anchor then
                        group.anchor = anchor
                        group.hasObservedAnchor = true
                        break
                    end
                end
            end
        end

        -- Spawn-controller ground points are the real farm positions; checkpoints are
        -- only a fallback. A controller must sit near its audited checkpoint so a
        -- misplaced controller pivot can never become a destination.
        for _, group in ipairs(groups) do
            local points = {}
            local checkpoint = group.checkpointId and checkpointMetadata[group.checkpointId] or nil
            if checkpoint or not IS_HIDDEN_WILDS then
                for _, controller in ipairs(group.controllers) do
                    local position = controller.controllerPosition
                    if finitePosition(position)
                        and (not checkpoint
                            or ((position - checkpoint.position).Magnitude <= 1500
                                and math.abs(position.Y - checkpoint.position.Y) <= 300)) then
                        local cached = spawnAnchorCache[controller.instance]
                        local anchor
                        if cached and (cached.position - position).Magnitude <= 0.5
                            and (cached.anchor ~= nil or os.clock() - cached.at < 5) then
                            anchor = cached.anchor
                        else
                            anchor = safeSpawnAnchorFromController(position)
                            spawnAnchorCache[controller.instance] = {
                                position = position,
                                anchor = anchor,
                                at = os.clock(),
                            }
                        end
                        if anchor then
                            local duplicate = false
                            for _, existing in ipairs(points) do
                                if (existing - anchor).Magnitude < 40 then duplicate = true break end
                            end
                            if not duplicate then table.insert(points, anchor) end
                        end
                    end
                end
            end
            group.spawnAnchors = points
            if #points > 0 and not group.anchor then
                group.anchor = points[1]
                group.hasObservedAnchor = true
            end
        end

        -- Confirmed checkpoint anchors remain independent physical-region metadata.
        -- Duplicate target identity uses only the audited live-root Y bands.
        for _, group in ipairs(groups) do
            if not group.anchor and group.manifestState == 'confirmed' and group.checkpointId then
                local checkpoint = checkpointMetadata[group.checkpointId]
                if checkpoint then
                    group.anchor = safeAnchorNearCheckpoint(checkpoint)
                    group.hasObservedAnchor = group.anchor ~= nil
                end
            end
        end

        local targets = collectLiveTargets()
        local unassignedTargets = 0
        for _, target in ipairs(targets) do
            local controller = resolveTargetController(controllers, target)
            local group = controller and groupById[controller.manifestId] or nil
            if group then
                group.targetCount += 1
                if target.isChest then group.chestTargetCount += 1 else group.mobTargetCount += 1 end
                if not group.anchor then
                    -- The target identity is exact; the ground anchor is independently
                    -- corroborated by a fresh downward raycast at the live target.
                    -- Pending groups have no controller/checkpoint fallback, so this
                    -- live-target-plus-strict-ground path is their only anchor source.
                    group.anchor = safeAnchorNearTarget(target.position)
                    group.hasObservedAnchor = group.anchor ~= nil
                end
            else
                unassignedTargets += 1
            end
        end

        -- Reuse a validated anchor from an earlier visit when the group is currently
        -- empty. A raycast only works on streamed parts, so an unstreamed area keeps
        -- its previously validated anchor; a hit at a materially different point
        -- invalidates it instead.
        for _, group in ipairs(groups) do
            if group.anchor then
                cachedGroupAnchors[group.signature] = group.anchor
            else
                local cached = cachedGroupAnchors[group.signature]
                if cached then
                    local revalidated = safeAnchorNearTarget(cached)
                    if revalidated == nil then
                        group.anchor = cached
                        group.hasObservedAnchor = true
                    elseif (revalidated - cached).Magnitude <= 12 then
                        group.anchor = revalidated
                        group.hasObservedAnchor = true
                    else
                        cachedGroupAnchors[group.signature] = nil
                    end
                end
            end
        end

        for _, group in ipairs(groups) do
            for _, controller in ipairs(group.controllers) do
                controller.anchor = group.anchor
                controller.observedAnchor = group.anchor ~= nil
            end
        end

        state.unassignedTargets = unassignedTargets
        return groups, targets
    end

    local lastAttacks = {}
    -- Targets that take attacks without losing health (for example chests that need a
    -- key/interaction) must not hold a region forever. A target with no health change
    -- for four seconds while being attacked is skipped for ten seconds, then retried,
    -- so a transient problem can never disable a real mob permanently.
    local targetProgress = {}
    local stalledUntil = setmetatable({}, {__mode = 'k'})
    local stalledStrikes = setmetatable({}, {__mode = 'k'})
    local unproductive = setmetatable({}, {__mode = 'k'})
    -- Some under-map spots sit inside thick terrain where the server rejects melee.
    -- After one no-damage cycle the target is attacked from above the floor instead.
    local aboveFloorUntil = setmetatable({}, {__mode = 'k'})
    local function isStalled(mob, now)
        if unproductive[mob] then return true end
        local untilTime = stalledUntil[mob]
        if not untilTime then return false end
        if now >= untilTime then
            stalledUntil[mob] = nil
            return false
        end
        return true
    end
    local function noteTargetProgress(mob, now)
        local entity = mob:FindFirstChild('Entity')
        local health = entity and entity:FindFirstChild('Health')
        if not health then return end
        local record = targetProgress[mob]
        if not record then
            targetProgress[mob] = { health = health.Value, since = now, attempts = 1 }
            return
        end
        if health.Value ~= record.health then
            record.health = health.Value
            record.since = now
            record.attempts = 0
            stalledUntil[mob] = nil
            stalledStrikes[mob] = nil
            unproductive[mob] = nil
            aboveFloorUntil[mob] = nil
        else
            record.attempts = (record.attempts or 0) + 1
            if now - record.since >= 4 and record.attempts >= 8 then
                local strikes = (stalledStrikes[mob] or 0) + 1
                stalledStrikes[mob] = strikes
                if strikes >= 2 then
                    -- Repeatedly attacked with zero health change: this target is not
                    -- damageable by the combat remote (for example a locked chest), so
                    -- stop letting it hold a region.
                    unproductive[mob] = true
                else
                    aboveFloorUntil[mob] = now + 15
                    stalledUntil[mob] = now + 1
                end
                record.since = now
                record.attempts = 0
            end
        end
    end
    local function refreshRegionManifest()
        local raycastExclusions = { Mobs }
        local currentCharactersFolder = workspace:FindFirstChild('Characters')
        if currentCharactersFolder then table.insert(raycastExclusions, currentCharactersFolder) end
        local currentCharacter = LocalPlayer.Character
        if currentCharacter then table.insert(raycastExclusions, currentCharacter) end
        activationGroundParams.FilterDescendantsInstances = raycastExclusions

        for mob in pairs(lastAttacks) do
            if not mob.Parent then lastAttacks[mob] = nil end
        end
        for mob in pairs(targetProgress) do
            if not mob.Parent then targetProgress[mob] = nil end
        end
        local controllers = discoverSpawnControllers()
        local groups, targets = buildActivationGroups(controllers)
        runtimeEligibleControllers = controllers
        local mobCount, chestCount = 0, 0
        for _, target in ipairs(targets) do
            if target.isChest then chestCount += 1 else mobCount += 1 end
        end
        state.liveMobs = mobCount
        state.liveChests = chestCount
        state.liveTargets = #targets
        state.targetCounts = { mobs = mobCount, chests = chestCount, total = #targets }
        state.regionManifest = groups
        state.groupTargetCounts = {}
        state.safeGroupCount = 0
        state.pendingGroupCount = 0
        state.pendingControllerCount = 0
        state.pendingIdentities = {}
        for _, group in ipairs(groups) do
            state.groupTargetCounts[group.index] = group.targetCount
            if group.anchor then
                state.safeGroupCount += 1
            else
                state.pendingGroupCount += 1
                state.pendingControllerCount += #group.expectedControllerNames
                for _, controllerName in ipairs(group.expectedControllerNames) do
                    table.insert(state.pendingIdentities, controllerName)
                end
            end
        end
        state.safePhysicalGroupCount = state.safeGroupCount
        -- Only the three audited checkpoint sets are definitive physical co-activation groups.
        state.physicalGroupCount = state.confirmedGroupCount
        state.clusters = state.confirmedGroupCount
        state.regions = #groups
        return groups
    end
    local function inCombatRange(mob)
        local character = LocalPlayer.Character
        local root = character and character:FindFirstChild('HumanoidRootPart')
        local targetRoot = mob and mob:FindFirstChild('HumanoidRootPart')
        return root and targetRoot and (targetRoot.Position - root.Position).Magnitude <= 60
    end

    local rpcKey
    local function dealDamage(target, attackName, generation)
        if not rpcKey then rpcKey = Function:InvokeServer('RPCKey', {}) end
        -- RPCKey may yield: revalidate every safety condition before firing Combat.
        if not combatAllowed() or not active(generation) or not isTargetMob(target) or isDead(target) or not inCombatRange(target) then return false end
        Event:FireServer('Combat', rpcKey, {'Attack', target, attackName, '2'})
        return true
    end

    local function attack(mob, generation)
        if not combatAllowed() or not active(generation) or not isTargetMob(mob) or isDead(mob) or not inCombatRange(mob) then return end
        local now = os.clock()
        if isStalled(mob, now) then return end
        noteTargetProgress(mob, now)
        if lastAttacks[mob] and now - lastAttacks[mob] < 0.025 then return end
        lastAttacks[mob] = now
        local attackName = state.skillActiveUntil and now < state.skillActiveUntil and state.selectedSkill or nil
        local ok, dealt = pcall(dealDamage, mob, attackName, generation)
        if ok and dealt then state.attacks += 1 end
    end

    local function refreshActiveKillRate()
        if not state.running then
            state.activeDuration = 0
            state.activeKillsPerMinute = 0
            state.activeKillRateStale = true
            return
        end
        state.activeDuration = math.max(0, os.clock() - state.activeStartedAt)
        local cutoff = state.activeDuration - state.rollingKillWindowSeconds
        while #state.rollingKillTimestamps > 0 and state.rollingKillTimestamps[1] < cutoff do
            table.remove(state.rollingKillTimestamps, 1)
        end
        local observedDuration = math.min(state.activeDuration, state.rollingKillWindowSeconds)
        if observedDuration <= 0 then
            state.activeKillsPerMinute = 0
            state.activeKillRateStale = true
            return
        end
        state.activeKillsPerMinute = (#state.rollingKillTimestamps / observedDuration) * 60
        state.activeKillRateStale = #state.rollingKillTimestamps == 0
    end

    local function recordConfirmedKill(mob, isChest, generation)
        if not active(generation) or state.confirmedKillKeys[mob] then return false end
        if not isTargetMob(mob) or isExcludedTargetModel(mob) then return false end
        state.confirmedKillKeys[mob] = true
        state.totalConfirmedKills += 1
        state.sessionKills = (state.sessionKills or 0) + 1
        state.scriptTotalKills = (state.scriptTotalKills or 0) + 1
        saveKillTotals(false)
        if isChest then
            state.chestConfirmedKills += 1
        else
            state.mobConfirmedKills += 1
        end
        local activeTime = math.max(0, os.clock() - state.activeStartedAt)
        table.insert(state.rollingKillTimestamps, activeTime)
        refreshActiveKillRate()
        return true
    end

    local function registerKillTracker(mob, generation)
        if not active(generation) or not isTargetMob(mob) or killTrackers[mob] then return end
        local identity = targetControllerIdentity(mob)
        local tracker = {
            eligible = true,
            identity = identity,
            isChest = approvedChestTargetIdentities[identity] == true
                or mob.Name:lower():find('chest', 1, true) ~= nil,
            counted = false,
            confirmedDeath = false,
            hadPositiveHealth = false,
            hadPositiveHitLives = false,
            hasHitLives = false,
            observedLive = false,
            healthConnection = nil,
            hitLivesConnection = nil,
            disconnect = nil,
        }
        killTrackers[mob] = tracker

        local function disconnectTrackerSignals()
            if tracker.healthConnection then
                pcall(tracker.healthConnection.Disconnect, tracker.healthConnection)
                tracker.healthConnection = nil
            end
            if tracker.hitLivesConnection then
                pcall(tracker.hitLivesConnection.Disconnect, tracker.hitLivesConnection)
                tracker.hitLivesConnection = nil
            end
        end

        local function confirmObservedDeath()
            if not active(generation) or tracker.confirmedDeath or tracker.counted then return end
            -- A confirmed kill requires an observed eligible live-to-zero transition.
            -- Initial zero health, initial zero HitLives and model removal do not qualify.
            if not tracker.hadPositiveHealth or not tracker.observedLive then return end
            tracker.confirmedDeath = true
            tracker.counted = true
            recordConfirmedKill(mob, tracker.isChest, generation)
            disconnectTrackerSignals()
        end

        local function observeHealthChanged(value)
            if not active(generation) or tracker.confirmedDeath or type(value) ~= 'number' then return end
            if value > 0 then
                tracker.hadPositiveHealth = true
                if not tracker.hasHitLives or tracker.hadPositiveHitLives then tracker.observedLive = true end
            else
                confirmObservedDeath()
            end
        end

        local function observeHitLivesChanged(value)
            if not active(generation) or tracker.confirmedDeath or type(value) ~= 'number' then return end
            if value > 0 then
                tracker.hadPositiveHitLives = true
                tracker.observedLive = tracker.hadPositiveHealth
            else
                confirmObservedDeath()
            end
        end

        tracker.disconnect = disconnectTrackerSignals

        local function bindHealthValues(entity)
            if not active(generation) or tracker.confirmedDeath or not entity then return end
            local health = entity:FindFirstChild('Health')
            local hitLives = entity:FindFirstChild('HitLives')
            if health then
                tracker.healthConnection = health.Changed:Connect(function()
                    observeHealthChanged(health.Value)
                end)
                if health.Value > 0 then tracker.hadPositiveHealth = true end
            end
            if hitLives then
                tracker.hasHitLives = true
                tracker.hitLivesConnection = hitLives.Changed:Connect(function()
                    observeHitLivesChanged(hitLives.Value)
                end)
                if hitLives.Value > 0 then tracker.hadPositiveHitLives = true end
            end
            if tracker.hadPositiveHealth then
                tracker.observedLive = not tracker.hasHitLives or tracker.hadPositiveHitLives
            end
        end

        local entity = mob:FindFirstChild('Entity')
        if entity then
            if entity:FindFirstChild('Health') then
                bindHealthValues(entity)
            else
                task.spawn(function()
                    local waitedHealth = entity:WaitForChild('Health', 2)
                    if not active(generation) or tracker.confirmedDeath or not waitedHealth then return end
                    bindHealthValues(entity)
                end)
            end
        else
            task.spawn(function()
                -- Correct API and bounded waits: only Instance:WaitForChild is used here.
                local waitedEntity = mob:WaitForChild('Entity', 2)
                if not active(generation) or tracker.confirmedDeath or not waitedEntity then return end
                local waitedHealth = waitedEntity:WaitForChild('Health', 2)
                if not active(generation) or tracker.confirmedDeath or not waitedHealth then return end
                bindHealthValues(waitedEntity)
            end)
        end
    end

    local function getLevel() return math.floor(Exp.Value ^ (1/3)) end
    local function getItemById(id)
        for _, item in ipairs(Inventory:GetChildren()) do if item.Value == id then return item end end
    end
    local maxUpgrades = { Common=10, Uncommon=10, Rare=15, Legendary=20, Tribute=20, Burst=25 }
    local maxUpgradeMultipliers = { [10]=0.4, [15]=0.6, [20]=1, [25]=1.5 }
    local function weaponDamage(item)
        local data = Items:FindFirstChild(item.Name)
        local stats = data and data:FindFirstChild('Stats')
        local damage = stats and stats:FindFirstChild('Damage')
        if not damage then return -1 end
        local baseStat = damage.Value
        local scale = data:FindFirstChild('ScaleByLevel')
        if scale then baseStat *= scale.Value * getLevel() end
        local upgrade = item:FindFirstChild('Upgrade')
        local upgradeValue = upgrade and upgrade.Value or 0
        if upgradeValue == 0 then return baseStat end
        local rarity = data:FindFirstChild('Rarity')
        local maxUpgrade = rarity and maxUpgrades[rarity.Value]
        local maxUpgradeAmount = 0.4
        local multiplier = maxUpgrade and maxUpgradeMultipliers[maxUpgrade]
        if multiplier then maxUpgradeAmount = multiplier end
        local damageUpgrade = stats:FindFirstChild('DamageUpgrade')
        if damageUpgrade then maxUpgradeAmount = damageUpgrade.Value or maxUpgradeAmount end
        return math.floor(baseStat + (maxUpgrade and upgradeValue / maxUpgrade * maxUpgradeAmount * baseStat or 0))
    end
    local function autoEquipBestWeapon(generation)
        if not active(generation) then return end
        local best, bestDamage
        for _, item in ipairs(Inventory:GetChildren()) do
            local data = Items:FindFirstChild(item.Name)
            local itemType = data and data:FindFirstChild('Type')
            local level = data and data:FindFirstChild('Level')
            if itemType and itemType.Value == 'Weapon' and (not level or level.Value <= getLevel()) then
                local damage = weaponDamage(item)
                if damage >= 0 and (not bestDamage or damage > bestDamage) then best, bestDamage = item, damage end
            end
        end
        if not best then state.equipped = 'No usable weapon' return end
        local right = Equip:FindFirstChild('Right')
        local current = right and getItemById(right.Value)
        state.equipped = current and current.Name or 'Empty'
        if right and right.Value ~= best.Value then
            local ok = pcall(Function.InvokeServer, Function, 'Equipment', {'EquipWeapon', best, 'Right'})
            if not active(generation) then return end
            if ok then state.equipped = 'Equipping ' .. best.Name end
        end
    end

    local skillDurations = {
        ['Sweeping Strike']=1.4, ['Downward Smash']=1, ['Leaping Slash']=1.8,
        ['Piercing Dash']=1, ['Beam Rush']=2.8, ['Summon Pistol']=0.2, ['Meteor Shot']=1,
        ['Everfrost Strike']=1.5, ['Cursed Three Fold Slash']=3.3, ['Water Blast']=1.2,
        ['Spearitual Strike']=1,
    }
    local skillPriority = {
        'Spearitual Strike', 'Water Blast', 'Cursed Three Fold Slash', 'Summon Pistol',
        'Everfrost Strike', 'Meteor Shot', 'Leaping Slash', 'Piercing Dash',
        'Beam Rush', 'Downward Smash', 'Sweeping Strike',
    }
    local nextSkillAt = 0
    local function selectCompatibleSkill()
        local rightSlot = Equip:FindFirstChild('Right')
        if not rightSlot then state.selectedSkill = nil state.skill = 'No equipment slot' return end
        local right = getItemById(rightSlot.Value)
        local rightData = right and Items:FindFirstChild(right.Name)
        local rightClass = rightData and rightData:FindFirstChild('Class')
        for _, name in ipairs(skillPriority) do
            local data = Skills:FindFirstChild(name)
            if data and (not data:FindFirstChild('Unlock') or MySkills:FindFirstChild(name)) then
                local level = data:FindFirstChild('Level')
                local class = data:FindFirstChild('Class')
                local requiredClass = class and (class.Value == 'SingleSword' and '1HSword' or class.Value) or nil
                if (not level or level.Value <= getLevel()) and (not requiredClass or (rightClass and rightClass.Value == requiredClass)) then
                    state.selectedSkill = name
                    state.skill = name
                    state.skillCooldown = data:FindFirstChild('Cooldown') and data.Cooldown.Value or 5
                    state.skillCost = data:FindFirstChild('Cost') and data.Cost.Value or 0
                    return
                end
            end
        end
        state.selectedSkill = nil
        state.skill = 'None compatible'
    end
    local function useCompatibleSkill(generation)
        if not combatAllowed() or not active(generation) or not state.selectedSkill then return end
        local now = os.clock()
        local character = LocalPlayer.Character
        local entity = character and character:FindFirstChild('Entity')
        local stamina = entity and entity:FindFirstChild('Stamina')
        if not stamina or now < nextSkillAt or stamina.Value < (state.skillCost or 0) then return end
        local root = character and character:FindFirstChild('HumanoidRootPart')
        if not root then return end
        local ok = pcall(Event.FireServer, Event, 'Skills', {'UseSkill', state.selectedSkill, {Direction=root.CFrame.LookVector}})
        if ok then
            nextSkillAt = now + (state.skillCooldown or 5)
            state.skillActiveUntil = now + (skillDurations[state.selectedSkill] or 0)
        end
    end

    local function startFunctions()
        if not enabled() or state.rejoining then return end
        local character = LocalPlayer.Character
        local humanoid = character and character:FindFirstChildWhichIsA('Humanoid')
        local root = character and character:FindFirstChild('HumanoidRootPart')
        if not character or not humanoid or humanoid.Health <= 0 or not root then
            setStatus('Waiting for a living character')
            return
        end
        local other, isMod = findOtherPlayer()
        if other and isMod then
            kickForMod(other)
            return
        end
        if other and not occupiedServerTestEnabled() then
            requestRejoin(other.Name .. ' is present; finding a solo server', other)
            return
        end
        if not other then state.soloHopAttempts = 0 end

        stopFunctions()
        state.running = true
        state.activeStartedAt = os.clock()
        state.activeKillRateStale = false
        local generation = state.generation
        lastAttacks = {}
        table.clear(targetProgress)
        table.clear(stalledUntil)
        table.clear(stalledStrikes)
        table.clear(unproductive)
        table.clear(aboveFloorUntil)
        nextSkillAt = 0

        local groups = refreshRegionManifest()
        local currentGroupSignature = nil
        local currentGroupIndex = nil
        local currentVisit = nil
        local visitedThisCycle = {}
        local spawnVisitCounts = {}
        local cycleNumber = 0
        local nextManifestRefresh = os.clock() + 1
        local nextAnchorScout = 0

        local function findCurrentGroup()
            if not currentGroupSignature then return nil end
            for _, group in ipairs(groups) do
                if group.signature == currentGroupSignature then return group end
            end
            return nil
        end

        local function setCurrentGroup(group)
            currentGroupSignature = group.signature
            currentGroupIndex = group.index
            local spawnAnchors = group.spawnAnchors or {}
            local visitNumber = spawnVisitCounts[group.signature] or 0
            spawnVisitCounts[group.signature] = visitNumber + 1
            local visitAnchor = nil
            if #spawnAnchors > 0 then
                visitAnchor = spawnAnchors[(visitNumber % #spawnAnchors) + 1]
            else
                visitAnchor = group.anchor
            end
            local idleDestination = visitAnchor
            local idleClear = false
            if visitAnchor and state.underFloorEnabled then
                local under = Vector3.new(visitAnchor.X,
                    visitAnchor.Y - 4 - state.underFloorDepth, visitAnchor.Z)
                if positionClear(under) then
                    idleDestination = under
                    idleClear = true
                end
            end
            currentVisit = {
                enteredAt = os.clock(),
                anchor = visitAnchor,
                idleDestination = idleDestination,
                idleClear = idleClear,
                firstLiveAt = nil,
                lastLiveAt = nil,
                clearSince = os.clock(),
                clearGraceStartedAt = nil,
                replicationWindowConfirmed = false,
            }
            visitedThisCycle[group.signature] = true
            state.currentGroupIndex = group.index
            state.currentGroupTargets = group.targetCount
            state.currentGroupName = string.format('%s [%s] (%d controllers)',
                group.name, group.classification, #group.expectedControllerNames)
            state.activation = string.format('Observing manifest group %d/%d (%s)',
                group.index, #groups, group.classification)
            state.currentSpawnPoint = visitAnchor and string.format('%.0f, %.0f, %.0f',
                visitAnchor.X, visitAnchor.Y, visitAnchor.Z) or nil
            local streamPosition = visitAnchor
            task.spawn(function()
                if active(generation) and streamPosition then
                    pcall(function()
                        LocalPlayer:RequestStreamAroundAsync(streamPosition)
                    end)
                end
            end)
        end

        local function observeCurrentGroupTarget(mob, now)
            if not currentVisit or not currentGroupSignature or isDead(mob) or isStalled(mob, now) then return false end
            local identity = targetControllerIdentity(mob)
            if not identity then return false end
            local mobRoot = mob:FindFirstChild('HumanoidRootPart')
            local controller = controllerForIdentity(runtimeEligibleControllers, identity,
                mobRoot and mobRoot.Position)
            local definition = controller and manifestDefinitionByController[controller.name] or nil
            if not definition then return false end
            local group
            for _, candidate in ipairs(state.regionManifest) do
                if candidate.signature == definition.id then
                    group = candidate
                    break
                end
            end
            if not group or group.signature ~= currentGroupSignature then return false end
            -- Only a target the script can actually reach counts as live. A stale
            -- manifest entry whose mobs wandered out of attack range must not keep
            -- the group "live" forever (permanent fixed-anchor stall).
            if not inCombatRange(mob) then return false end
            if not currentVisit.firstLiveAt then currentVisit.firstLiveAt = now end
            currentVisit.lastLiveAt = now
            currentVisit.clearSince = nil
            currentVisit.clearGraceStartedAt = nil
            return true
        end

        local function chooseNextGroup(excludedSignature)
            local safeGroups = {}
            for _, group in ipairs(groups) do
                if group.anchor then table.insert(safeGroups, group) end
            end
            if #safeGroups == 0 then return nil end

            local unvisited = {}
            for _, group in ipairs(safeGroups) do
                if group.signature ~= excludedSignature
                    and not visitedThisCycle[group.signature] then table.insert(unvisited, group) end
            end
            if #unvisited == 0 then
                visitedThisCycle = {}
                cycleNumber += 1
                state.rotationCycle = cycleNumber
                unvisited = {}
                for _, group in ipairs(safeGroups) do
                    if group.signature ~= excludedSignature then table.insert(unvisited, group) end
                end
            end

            -- Live-target groups are selected before empty groups in each rotation.
            -- A just-cleared current group is excluded so a stale manifest count
            -- cannot reset its visit timer instead of rotating promptly.
            for _, group in ipairs(safeGroups) do
                if group.signature ~= excludedSignature and group.targetCount > 0 then return group end
            end

            for _, group in ipairs(unvisited) do
                if not currentGroupIndex or group.index > currentGroupIndex then return group end
            end
            return unvisited[1]
        end

        -- Nearest live mob that belongs to the given group, regardless of current
        -- distance. Used only to pick a movement destination so the character can
        -- reach targets that spawn or wander outside attack range. Targets that have
        -- fallen far below the layer floor are heavily de-prioritised so the player
        -- never follows one into the void while another reachable target exists.
        local function nearestGroupLiveTarget(group, layerY)
            if not group then return nil end
            local character = LocalPlayer.Character
            local root = character and character:FindFirstChild('HumanoidRootPart')
            local nearest, nearestScore = nil, math.huge
            for _, mob in ipairs(Mobs:GetChildren()) do
                if isTargetMob(mob) and not isDead(mob) and not isStalled(mob, os.clock()) then
                    local identity = targetControllerIdentity(mob)
                    local mobRoot = mob:FindFirstChild('HumanoidRootPart')
                    local controller = identity and controllerForIdentity(
                        runtimeEligibleControllers, identity, mobRoot and mobRoot.Position) or nil
                    local definition = controller and manifestDefinitionByController[controller.name] or nil
                    if definition and definition.id == group.signature and mobRoot then
                        local distance = root and (mobRoot.Position - root.Position).Magnitude or 0
                        local score = distance
                        if layerY and math.abs(mobRoot.Position.Y - layerY) > state.followLayerVerticalTolerance then
                            score += 100000
                        end
                        if score < nearestScore then
                            nearest, nearestScore = mob, score
                        end
                    end
                end
            end
            return nearest
        end

        -- Nearest approved live target in the same vertical layer. This keeps the
        -- farm responsive when a real mob exists nearby but the current manifest
        -- group does not include it (for example a pending-anchor region). A target
        -- that has dropped far below the floor is only chosen when nothing else is
        -- available.
        local function nearestApprovedTargetNearby(maxDistance, maxLayerDelta, layerY)
            local character = LocalPlayer.Character
            local root = character and character:FindFirstChild('HumanoidRootPart')
            if not root then return nil end
            local nearest, nearestScore = nil, math.huge
            for _, mob in ipairs(Mobs:GetChildren()) do
                if isTargetMob(mob) and not isDead(mob) and not isStalled(mob, os.clock()) then
                    local mobRoot = mob:FindFirstChild('HumanoidRootPart')
                    if mobRoot and math.abs(mobRoot.Position.Y - root.Position.Y) <= maxLayerDelta then
                        local distance = (mobRoot.Position - root.Position).Magnitude
                        if distance <= maxDistance then
                            local score = distance
                            if layerY and math.abs(mobRoot.Position.Y - layerY) > state.followLayerVerticalTolerance then
                                score += 100000
                            end
                            if score < nearestScore then
                                nearest, nearestScore = mob, score
                            end
                        end
                    end
                end
            end
            return nearest
        end

        local followTarget = nil
        local followDestination = nil
        local followFloorAnchor = nil
        local followUnderClear = false
        local nextFollowRefresh = 0

        track(RunService.Stepped:Connect(function()
            if not active(generation) then return end
            local character = LocalPlayer.Character
            if character then
                for _, part in ipairs(character:GetChildren()) do
                    if part:IsA('BasePart') then
                        if collisionOriginals[part] == nil then collisionOriginals[part] = part.CanCollide end
                        part.CanCollide = false
                    end
                end
                -- Hold the computed destination every frame. The manifest/rotation
                -- work is heavy enough to starve the follow thread for a moment, and
                -- with character parts non-collidable that let the character free-fall
                -- below the map between writes. This keeps the exact position stable.
                local root = character:FindFirstChild('HumanoidRootPart')
                state.stepCount = (state.stepCount or 0) + 1
                if root and followDestination then
                    state.holdWrites = (state.holdWrites or 0) + 1
                    root.CFrame = CFrame.new(followDestination)
                    -- Parts are non-collidable and the humanoid free-falls, so gravity
                    -- keeps accumulating downward speed between writes. Zeroing it here
                    -- prevents the character from sinking tens of studs below the held
                    -- position before the next frame.
                    if root.AssemblyLinearVelocity.Magnitude > 1 then
                        root.AssemblyLinearVelocity = Vector3.zero
                    end
                end
            end
        end))

        for _, mob in ipairs(Mobs:GetChildren()) do registerKillTracker(mob, generation) end
        track(Mobs.ChildAdded:Connect(function(mob)
            if not active(generation) or not isTargetMob(mob) then return end
            registerKillTracker(mob, generation)
            task.spawn(function()
                local mobRoot = mob:WaitForChild('HumanoidRootPart', 2)
                local entity = mob:WaitForChild('Entity', 2)
                local health = entity and entity:WaitForChild('Health', 2)
                if active(generation) and mobRoot and health then attack(mob, generation) end
            end)
        end))
        track(Mobs.ChildRemoved:Connect(function(mob)
            -- Removal is cleanup-only. A kill is counted only after the tracker has
            -- observed a prior positive-health live state followed by zero/death evidence.
            local tracker = killTrackers[mob]
            if tracker and tracker.disconnect then pcall(tracker.disconnect) end
            killTrackers[mob] = nil
            state.confirmedKillKeys[mob] = nil
            lastAttacks[mob] = nil
            targetProgress[mob] = nil
            stalledUntil[mob] = nil
            stalledStrikes[mob] = nil
            unproductive[mob] = nil
            aboveFloorUntil[mob] = nil
        end))

        task.spawn(function()
            while active(generation) do
                local now = os.clock()
                local currentGroupHasLive = false
                for _, mob in ipairs(Mobs:GetChildren()) do
                    if observeCurrentGroupTarget(mob, now) then currentGroupHasLive = true end
                    attack(mob, generation)
                end
                if not currentGroupHasLive and currentVisit and currentVisit.firstLiveAt
                    and not currentVisit.clearSince then
                    currentVisit.clearSince = now
                end
                task.wait(0.025)
            end
        end)

        task.spawn(function()
            while active(generation) do
                local now = os.clock()
                refreshActiveKillRate()
                if now >= nextManifestRefresh then
                    groups = refreshRegionManifest()
                    nextManifestRefresh = now + 1
                end
                -- Nothing to farm right now: request streaming around one unanchored
                -- region at a time so its ground can be validated without ever
                -- teleporting to an unvalidated point.
                if now >= nextAnchorScout and (state.liveTargets or 0) == 0 then
                    nextAnchorScout = now + 2
                    for _, group in ipairs(groups) do
                        if not group.anchor then
                            local controller = group.controllers[1]
                            local scoutPosition = controller and controller.controllerPosition
                            if scoutPosition then
                                pcall(function() LocalPlayer:RequestStreamAroundAsync(scoutPosition) end)
                                break
                            end
                        end
                    end
                end

                local currentGroup = findCurrentGroup()
                if not currentGroup then
                    currentGroupSignature = nil
                    currentVisit = nil
                    currentGroup = chooseNextGroup()
                    if currentGroup then setCurrentGroup(currentGroup) end
                end

                if currentGroup then
                    state.currentGroupIndex = currentGroup.index
                    state.currentGroupTargets = currentGroup.targetCount
                    if not currentVisit then
                        currentVisit = {
                            enteredAt = now,
                            anchor = currentGroup.anchor,
                            idleDestination = currentGroup.anchor,
                            idleClear = false,
                            firstLiveAt = nil,
                            lastLiveAt = nil,
                            clearSince = now,
                            clearGraceStartedAt = nil,
                            replicationWindowConfirmed = false,
                        }
                    end
                    local hasRecentlyObservedLive = currentVisit.lastLiveAt
                        and now - currentVisit.lastLiveAt <= 0.1
                    local groupIsLive = currentGroup.targetCount > 0
                        and (not currentVisit.clearSince or hasRecentlyObservedLive)
                    if groupIsLive then
                        if not currentVisit.firstLiveAt then
                            currentVisit.firstLiveAt = now
                            currentVisit.lastLiveAt = now
                        end
                        if currentVisit.lastLiveAt and now - currentVisit.lastLiveAt <= 0.1 then
                            currentVisit.clearSince = nil
                            currentVisit.clearGraceStartedAt = nil
                        end
                        if now - currentVisit.firstLiveAt >= state.groupReplicationWindow then
                            currentVisit.replicationWindowConfirmed = true
                        end
                        state.activation = string.format('Farming %s [%s] (%d targets; replication window %s)',
                            currentGroup.name, currentGroup.classification, currentGroup.targetCount,
                            currentVisit.replicationWindowConfirmed and 'confirmed' or 'observing')
                    elseif currentVisit.firstLiveAt then
                        -- Policy fallback: firstLiveAt + 3 seconds, followed by a quiet
                        -- period with no eligible live target. A newly observed target
                        -- cancels the clear grace and restarts the quiet policy.
                        if not currentVisit.clearSince and not hasRecentlyObservedLive then
                            currentVisit.clearSince = now
                        end
                        if not currentVisit.clearSince then
                            state.activation = string.format(
                                'Farming %s [%s] (target reappeared; clear grace reset)',
                                currentGroup.name, currentGroup.classification)
                        else
                            local replicationWindowEnd = currentVisit.firstLiveAt + state.groupReplicationWindow
                            local quietWindowEnd = currentVisit.clearSince + state.groupClearQuiet
                            local requiredDwellEnd = math.max(replicationWindowEnd, quietWindowEnd)
                            local remaining = math.max(0, requiredDwellEnd - now)
                            if now >= requiredDwellEnd then
                                -- Rotation requires a separate prompt-clear grace. A live
                                -- target resets this timer and restarts the quiet policy.
                                if not currentVisit.clearGraceStartedAt then
                                    currentVisit.clearGraceStartedAt = now
                                end
                                local clearGraceEnd = currentVisit.clearGraceStartedAt + state.groupClearGrace
                                if now >= clearGraceEnd then
                                    local nextGroup = chooseNextGroup(currentGroupSignature)
                                    if nextGroup then
                                        setCurrentGroup(nextGroup)
                                        currentGroup = nextGroup
                                    end
                                else
                                    state.activation = string.format(
                                        'Observing %s [%s] (clear grace %.1fs remaining)',
                                        currentGroup.name, currentGroup.classification,
                                        math.max(0, clearGraceEnd - now))
                                end
                            else
                                state.activation = string.format(
                                    'Observing %s [%s] (replication/quiet window %.1fs remaining)',
                                    currentGroup.name, currentGroup.classification, remaining)
                            end
                        end
                    else
                        -- A never-live safe group receives the measured six-second empty
                        -- observation window. Prior visits cannot shorten this visit. If
                        -- the manifest still claims targets, the short stale window keeps
                        -- an unreachable group from holding the character forever.
                        local observationWindow = state.groupEmptyObservation
                        if currentGroup.targetCount > 0 then
                            observationWindow = math.min(observationWindow, state.groupStaleEscape)
                        end
                        local emptyDeadline = currentVisit.enteredAt + observationWindow
                        local remaining = math.max(0, emptyDeadline - now)
                        if now >= emptyDeadline then
                            local nextGroup = chooseNextGroup(currentGroupSignature)
                            if nextGroup then
                                setCurrentGroup(nextGroup)
                                currentGroup = nextGroup
                            end
                        else
                            state.activation = string.format(
                                'Observing %s [%s] (empty observation %.1fs remaining)',
                                currentGroup.name, currentGroup.classification, remaining)
                        end
                    end
                else
                    state.currentGroupIndex = 0
                    state.currentGroupName = 'None (safe anchors pending)'
                    state.currentGroupTargets = 0
                    state.activation = 'Waiting for validated ground anchors'
                end

                local character = LocalPlayer.Character
                local characterRoot = character and character:FindFirstChild('HumanoidRootPart')
                local characterHumanoid = character and character:FindFirstChildWhichIsA('Humanoid')
                if characterRoot and characterHumanoid and characterHumanoid.Health > 0 and currentGroup then
                    -- Stand at the actual spawn-controller ground point for this visit
                    -- (rotating through the region's spawn points), never at the
                    -- checkpoint unless there is no validated spawn point. Live targets
                    -- are chased from there.
                    local visitAnchor = (currentVisit and currentVisit.anchor) or currentGroup.anchor
                    local hoverY = (visitAnchor and visitAnchor.Y) or characterRoot.Position.Y
                    if now >= nextFollowRefresh then
                        nextFollowRefresh = now + state.followTargetRefresh
                        followTarget = nearestGroupLiveTarget(currentGroup, hoverY)
                        if not followTarget then
                            followTarget = nearestApprovedTargetNearby(
                                state.followNearbyRadius, state.followLayerDelta, hoverY)
                        end
                        local selectedRoot = followTarget and followTarget:FindFirstChild('HumanoidRootPart')
                        -- Cache the validated floor beneath the target; the under-map
                        -- destination is derived from it, not from the mob's own height.
                        followFloorAnchor = (selectedRoot and safeAnchorNearTarget(selectedRoot.Position)) or nil
                        followUnderClear = false
                        if selectedRoot and followFloorAnchor and state.underFloorEnabled then
                            followUnderClear = positionClear(Vector3.new(
                                selectedRoot.Position.X,
                                followFloorAnchor.Y - 4 - state.underFloorDepth,
                                selectedRoot.Position.Z))
                        end
                    end
                    local targetRoot = followTarget and followTarget:FindFirstChild('HumanoidRootPart') or nil
                    if followTarget and (not followTarget.Parent or not targetRoot or isDead(followTarget)) then
                        followTarget = nil
                        targetRoot = nil
                        followFloorAnchor = nil
                    end
                    local destination
                    if targetRoot then
                        local anchorY = visitAnchor and visitAnchor.Y or nil
                        local offLayer = anchorY
                            and math.abs(targetRoot.Position.Y - anchorY) > state.followLayerVerticalTolerance
                        if offLayer then
                            -- A target far off the layer (for example a mob falling
                            -- through the map) is never chased; stay on the validated
                            -- spawn point instead of crossing the map to its X/Z.
                            destination = visitAnchor
                        elseif state.underFloorEnabled and followFloorAnchor and followUnderClear
                            and not (aboveFloorUntil[followTarget] and os.clock() < aboveFloorUntil[followTarget]) then
                            -- D-024: ten studs beneath the validated floor at the same
                            -- X/Z, so the character sits under the map but still inside
                            -- attack range of the mob above.
                            destination = Vector3.new(
                                targetRoot.Position.X,
                                followFloorAnchor.Y - 4 - state.underFloorDepth,
                                targetRoot.Position.Z)
                        else
                            destination = Vector3.new(
                                targetRoot.Position.X,
                                targetRoot.Position.Y + state.followTargetOffsetY,
                                targetRoot.Position.Z)
                        end
                    elseif visitAnchor then
                        destination = (currentVisit and currentVisit.idleDestination) or visitAnchor
                    end
                    local recoveryDepth = state.underFloorEnabled
                        and (state.underFloorDepth + state.followVoidReturnDepth)
                        or state.followVoidReturnDepth
                    if visitAnchor and characterRoot.Position.Y < hoverY - recoveryDepth then
                        -- Recovery: if we ever do end up far below the layer, return to the
                        -- validated spawn point instead of continuing to fall.
                        destination = (currentVisit and currentVisit.idleDestination) or visitAnchor
                        followDestination = nil
                    end
                    if destination then
                        -- The Stepped guard applies this destination every frame, so a
                        -- momentary stall in this thread can no longer let the character
                        -- free-fall below the map. A changed destination is applied
                        -- immediately to avoid one frame of lag during target switches.
                        local changed = not followDestination
                            or (destination - followDestination).Magnitude > 1
                        followDestination = destination
                        if changed then
                            local liveRoot = LocalPlayer.Character
                                and LocalPlayer.Character:FindFirstChild('HumanoidRootPart')
                            if liveRoot then
                                liveRoot.CFrame = CFrame.new(destination)
                                liveRoot.AssemblyLinearVelocity = Vector3.zero
                            end
                        end
                        state.holdDestinationY = destination.Y
                        state.visitAnchorY = visitAnchor and visitAnchor.Y or nil
                    else
                        state.holdDestinationY = nil
                        state.visitAnchorY = visitAnchor and visitAnchor.Y or nil
                    end
                    state.followGroupTarget = followTarget and followTarget.Name or nil
                else
                    followTarget = nil
                    followDestination = nil
                    state.followGroupTarget = nil
                end
                task.wait()
            end
        end)

        task.spawn(function()
            while active(generation) do
                pcall(autoEquipBestWeapon, generation)
                if not active(generation) then break end
                if not state.selectedSkill or state.skill == 'None compatible' then pcall(selectCompatibleSkill) end
                if not active(generation) then break end
                useCompatibleSkill(generation)
                updateStatus()
                task.wait(0.5)
            end
        end)
        setStatus((state.soloOnly and 'Solo-only farming; ' or 'Occupied farming enabled; ')
            .. 'activation and farming running')
    end
    masterToggle:OnChanged(function(value)
        if not value then
            setResume(false)
            state.rejoinRequestId += 1
            state.rejoining = false
            state.teleportInitiatedId = nil
            state.nextRejoinAt = 0
            stopFunctions('Disabled; no automatic rejoin')
            return
        end
        if game.PlaceId ~= PLACE_ID then
            setResume(false)
            masterToggle:SetValue(false)
            setStatus(PLACE_LABEL .. ' only; enable refused')
            Library:Notify("Auto Angel's Grace works only in supported places")
            return
        end
        setResume(true)
        state.rejoining = false
        state.attacks = 0
        local other, isMod = findOtherPlayer()
        if other and isMod then
            kickForMod(other)
        elseif other and not occupiedServerTestEnabled() then
            requestRejoin(other.Name .. ' is present; finding a solo server', other)
        else
            startFunctions()
        end
    end)

    soloOnlyToggle:OnChanged(function(value)
        setSoloOnly(value)
        if value and masterToggle.Value then
            local other, isMod = findOtherPlayer()
            if other and not isMod then
                requestRejoin(other.Name .. ' is present; solo-only mode', other)
            end
        end
        updateStatus()
    end)

    track(Players.PlayerAdded:Connect(function(player)
        if table.find(mods, player.UserId) then kickForMod(player) return end
        if enabled() and not occupiedServerTestEnabled() then
            requestRejoin(player.Name .. ' joined; stopping and rejoining', player)
        end
    end), true)
    track(TeleportService.TeleportInitFailed:Connect(function(player, _, message)
        if player == LocalPlayer and enabled() and state.rejoining
            and state.teleportInitiatedId ~= nil and state.teleportInitiatedId == state.rejoinRequestId then
            state.rejoining = false
            state.teleportInitiatedId = nil
            setStatus('Rejoin failed: ' .. tostring(message) .. '; retrying')
        end
    end), true)
    track(LocalPlayer.CharacterRemoving:Connect(function()
        if enabled() then stopFunctions('Character removed; farming stopped') end
    end), true)
    track(LocalPlayer.CharacterAdded:Connect(function(character)
        if not enabled() then return end
        stopFunctions('Respawning; waiting for character')
        task.spawn(function()
            local humanoid = character:WaitForChild('Humanoid', 10)
            local root = character:WaitForChild('HumanoidRootPart', 10)
            if humanoid and root and enabled() and not state.rejoining then startFunctions() end
        end)
    end), true)

    local rightSlot = Equip:FindFirstChild('Right')
    if rightSlot then
        track(rightSlot.Changed:Connect(function()
            state.selectedSkill = nil
            state.skillActiveUntil = nil
            state.skill = 'Rechecking'
            nextSkillAt = 0
            local item = getItemById(rightSlot.Value)
            state.equipped = item and item.Name or 'Empty'
        end), true)
    end

    -- Anti-AFK is independent of the master switch.
    pcall(function()
        for _, connection in ipairs(getconnections(LocalPlayer.Idled)) do
            if connection.Enabled ~= false then
                table.insert(disabledIdleConnections, connection)
                connection:Disable()
            end
        end
    end)
    track(LocalPlayer.Idled:Connect(function() VirtualUser:ClickButton2(Vector2.new()) end), true)

    task.spawn(function()
        while getgenv().AngelsGrace do
            local other, isMod = findOtherPlayer()
            if isMod then
                kickForMod(other)
            elseif masterToggle.Value then
                if game.PlaceId ~= PLACE_ID then
                    masterToggle:SetValue(false)
                elseif other and not occupiedServerTestEnabled() then
                    requestRejoin(other.Name .. ' is present; finding a solo server', other)
                elseif not state.running and not state.rejoining then
                    startFunctions()
                end
            end
            updateStatus()
            task.wait(0.5)
        end
    end)

    getgenv().AngelsGraceCleanup = function()
        getgenv().AngelsGrace = false
        state.rejoinRequestId += 1
        state.rejoining = false
        state.teleportInitiatedId = nil
        stopFunctions('Unloaded')
        pcall(saveKillTotals, true)
        for _, connection in ipairs(lifetimeConnections) do pcall(connection.Disconnect, connection) end
        table.clear(lifetimeConnections)
        for _, connection in ipairs(disabledIdleConnections) do pcall(connection.Enable, connection) end
        table.clear(disabledIdleConnections)
        Library:Unload()
    end

    local queue = queue_on_teleport or queueonteleport or (syn and syn.queue_on_teleport)
    if queue then
        queue([[if isfile('KujosPanel/Swordburst 2/autoexec') and readfile('KujosPanel/Swordburst 2/autoexec') == 'true' and isfile('KujosPanel/Swordburst 2/AngelsGrace.lua') then loadstring(readfile('KujosPanel/Swordburst 2/AngelsGrace.lua'))() end]])
    end

    updateStatus()
    if resumeRequested and game.PlaceId == PLACE_ID then
        -- File-backed resume must not depend on a global from the previous DataModel.
        task.defer(function() if resumeRequested and not masterToggle.Value then masterToggle:SetValue(true) end end)
    end
    Library:Notify('Angels Grace loaded | Dry run: ' .. tostring(state.dryRun))
end

startAngelsGrace()

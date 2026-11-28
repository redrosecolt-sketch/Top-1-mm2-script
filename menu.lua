 -- ═══════════════════════════════════════════════════════════════════════════
--  ███╗   ███╗███╗   ███╗██████╗     ██╗   ██╗██╗  ████████╗██╗███╗   ███╗
--  ████╗ ████║████╗ ████║╚════██╗    ██║   ██║██║  ╚══██╔══╝██║████╗ ████║
--  ██╔████╔██║██╔████╔██║ █████╔╝    ██║   ██║██║     ██║   ██║██╔████╔██║
--  ██║╚██╔╝██║██║╚██╔╝██║ ╚═══██╗    ██║   ██║██║     ██║   ██║██║╚██╔╝██║
--  ██║ ╚═╝ ██║██║ ╚═╝ ██║██████╔╝    ╚██████╔╝███████╗██║   ██║██║ ╚═╝ ██║
--  ╚═╝     ╚═╝╚═╝     ╚═╝╚═════╝      ╚═════╝ ╚══════╝╚═╝   ╚═╝╚═╝     ╚═╝
--                     ULTIMATE EDITION — V1.0
-- ═══════════════════════════════════════════════════════════════════════════

--[[ SERVICES ]]--
local Players            = game:GetService("Players")
local ReplicatedStorage  = game:GetService("ReplicatedStorage")
local Workspace          = game:GetService("Workspace")
local RunService         = game:GetService("RunService")
local UserInputService   = game:GetService("UserInputService")
local TweenService       = game:GetService("TweenService")
local Lighting           = game:GetService("Lighting")
local CoreGui            = game:GetService("CoreGui")
local VirtualUser        = game:GetService("VirtualUser")
local HttpService        = game:GetService("HttpService")
local StarterGui         = game:GetService("StarterGui")

local LP        = Players.LocalPlayer
local Camera    = Workspace.CurrentCamera

--[[ CONFIG / STATE ]]--
local State = {
    WalkSpeed        = 16,
    JumpPower        = 50,
    InfJump          = false,
    Noclip           = false,
    Fly              = false,
    FlySpeed         = 100,
    Fullbright       = false,
    ESP_Players      = false,
    ESP_Coins        = false,
    ESP_Items        = false,
    ESP_Gun          = false,
    Aimbot           = false,
    AimbotKey        = "E",
    AimbotFOV        = 200,
    AimbotSmooth     = 0.15,
    AimbotPart       = "Head",
    KillAura         = false,
    KillAuraRange    = 10,
    AutoShoot        = false,
    AutoShootDelay   = 0.1,
    XRay             = false,
    AntiAFK          = false,
    AutoFarmCoins    = false,
    AutoClaimRewards = false,
    AutoDrop         = false,
    FPSBoost         = false,
    NoFog            = false,
    CameraLock       = false,
    Tracers          = false,
    HitboxExpander   = 0,
    AutoPlay         = false,
}

--[[ HELPERS ]]--
local function getChar()
    return LP.Character or LP.CharacterAdded:Wait()
end
local function getHRP()
    local c = getChar()
    return c:FindFirstChild("HumanoidRootPart")
end
local function getHum()
    local c = getChar()
    return c:FindFirstChildOfClass("Humanoid")
end
local function getBackpack()
    return LP:FindFirstChild("Backpack")
end
local function notify(t)
    pcall(function() StarterGui:SetCore("SendNotification", {
        Title = t.Title or "MM2 Ultimate",
        Text = t.Text or "",
        Duration = t.Duration or 3,
    }) end)
end

--[[ UI FRAMEWORK CUSTOM ]]--
-- Palette
local Palette = {
    Bg        = Color3.fromRGB(15, 15, 20),
    Bg2       = Color3.fromRGB(22, 22, 30),
    Bg3       = Color3.fromRGB(30, 30, 40),
    Accent    = Color3.fromRGB(139, 92, 246),  -- violet
    Accent2   = Color3.fromRGB(99, 102, 241),  -- indigo
    Accent3   = Color3.fromRGB(236, 72, 153),  -- rose
    Text      = Color3.fromRGB(240, 240, 245),
    TextDim   = Color3.fromRGB(150, 150, 165),
    Success   = Color3.fromRGB(34, 197, 94),
    Danger    = Color3.fromRGB(239, 68, 68),
    Warning   = Color3.fromRGB(250, 204, 21),
}

-- Créer le container principal
local GUI = Instance.new("ScreenGui")
GUI.Name = "MM2_Ultimate"
GUI.ResetOnSpawn = false
GUI.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
GUI.IgnoreGuiInset = true
pcall(function()
    if syn and syn.protect_gui then
        syn.protect_gui(GUI)
        GUI.Parent = CoreGui
    elseif gethui then
        GUI.Parent = gethui()
    else
        GUI.Parent = CoreGui
    end
end)

-- === UTILS UI ===
local function new(class, props)
    local obj = Instance.new(class)
    for k, v in pairs(props or {}) do obj[k] = v end
    return obj
end
local function corner(parent, r)
    return new("UICorner", {CornerRadius = UDim.new(0, r or 8), Parent = parent})
end
local function stroke(parent, color, thickness, transparency)
    return new("UIStroke", {
        Color = color or Palette.Accent,
        Thickness = thickness or 1,
        Transparency = transparency or 0,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        Parent = parent,
    })
end
local function padding(parent, p)
    return new("UIPadding", {
        PaddingTop = UDim.new(0, p), PaddingBottom = UDim.new(0, p),
        PaddingLeft = UDim.new(0, p), PaddingRight = UDim.new(0, p),
        Parent = parent,
    })
end

-- === MAIN WINDOW ===
local Main = new("Frame", {
    Name = "Main",
    Parent = GUI,
    Size = UDim2.new(0, 720, 0, 480),
    Position = UDim2.new(0.5, -360, 0.5, -240),
    BackgroundColor3 = Palette.Bg,
    BorderSizePixel = 0,
    Active = true,
})
corner(Main, 14)
stroke(Main, Palette.Accent, 1.5, 0.4)

-- Topbar (draggable)
local TopBar = new("Frame", {
    Parent = Main,
    Size = UDim2.new(1, 0, 0, 50),
    BackgroundColor3 = Palette.Bg2,
    BorderSizePixel = 0,
})
corner(TopBar, 14)

-- Effet gradient en haut
local Grad = new("UIGradient", {
    Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Palette.Accent),
        ColorSequenceKeypoint.new(0.5, Palette.Accent2),
        ColorSequenceKeypoint.new(1, Palette.Accent3),
    }),
    Rotation = 0,
    Parent = TopBar.BackgroundColor3 and TopBar or TopBar,
})

-- Logo
local Logo = new("TextLabel", {
    Parent = TopBar,
    Size = UDim2.new(0, 200, 1, 0),
    Position = UDim2.new(0, 20, 0, 0),
    BackgroundTransparency = 1,
    Text = "⚔  MM2 ULTIMATE",
    TextColor3 = Palette.Text,
    Font = Enum.Font.GothamBlack,
    TextSize = 18,
    TextXAlignment = Enum.TextXAlignment.Left,
})

-- Version
new("TextLabel", {
    Parent = TopBar,
    Size = UDim2.new(0, 100, 1, 0),
    Position = UDim2.new(1, -170, 0, 0),
    BackgroundTransparency = 1,
    Text = "v1.0",
    TextColor3 = Palette.TextDim,
    Font = Enum.Font.GothamBold,
    TextSize = 12,
    TextXAlignment = Enum.TextXAlignment.Right,
})

-- Bouton fermer
local CloseBtn = new("TextButton", {
    Parent = TopBar,
    Size = UDim2.new(0, 30, 0, 30),
    Position = UDim2.new(1, -42, 0.5, -15),
    BackgroundColor3 = Palette.Danger,
    Text = "✕",
    TextColor3 = Palette.Text,
    Font = Enum.Font.GothamBold,
    TextSize = 14,
    BorderSizePixel = 0,
    AutoButtonColor = false,
})
corner(CloseBtn, 8)
CloseBtn.MouseButton1Click:Connect(function()
    TweenService:Create(Main, TweenInfo.new(0.2), {Size = UDim2.new(0, 0, 0, 0)}):Play()
    task.wait(0.2)
    GUI.Enabled = false
end)

-- Sidebar
local Sidebar = new("Frame", {
    Parent = Main,
    Size = UDim2.new(0, 160, 1, -60),
    Position = UDim2.new(0, 10, 0, 55),
    BackgroundColor3 = Palette.Bg2,
    BorderSizePixel = 0,
})
corner(Sidebar, 10)

local SidebarScroll = new("ScrollingFrame", {
    Parent = Sidebar,
    Size = UDim2.new(1, -10, 1, -10),
    Position = UDim2.new(0, 5, 0, 5),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 2,
    ScrollBarImageColor3 = Palette.Accent,
    CanvasSize = UDim2.new(0, 0, 0, 0),
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
})
new("UIListLayout", {
    Parent = SidebarScroll,
    Padding = UDim.new(0, 5),
    SortOrder = Enum.SortOrder.LayoutOrder,
})

-- Content area
local Content = new("Frame", {
    Parent = Main,
    Size = UDim2.new(1, -190, 1, -70),
    Position = UDim2.new(0, 180, 0, 60),
    BackgroundColor3 = Palette.Bg2,
    BorderSizePixel = 0,
    ClipsDescendants = true,
})
corner(Content, 10)

local ContentTitle = new("TextLabel", {
    Parent = Content,
    Size = UDim2.new(1, -20, 0, 35),
    Position = UDim2.new(0, 10, 0, 5),
    BackgroundTransparency = 1,
    Text = "Accueil",
    TextColor3 = Palette.Text,
    Font = Enum.Font.GothamBold,
    TextSize = 18,
    TextXAlignment = Enum.TextXAlignment.Left,
})

local ContentScroll = new("ScrollingFrame", {
    Parent = Content,
    Size = UDim2.new(1, -20, 1, -50),
    Position = UDim2.new(0, 10, 0, 45),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 3,
    ScrollBarImageColor3 = Palette.Accent,
    CanvasSize = UDim2.new(0, 0, 0, 0),
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
})
new("UIListLayout", {
    Parent = ContentScroll,
    Padding = UDim.new(0, 8),
    SortOrder = Enum.SortOrder.LayoutOrder,
})
new("UIPadding", {
    Parent = ContentScroll,
    PaddingRight = UDim.new(0, 6),
})

-- Drag & drop
local dragStart, startPos
TopBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragStart = input.Position
        startPos = Main.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragStart = nil
            end
        end)
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if dragStart and input.UserInputType == Enum.UserInputType.MouseMovement then
        local delta = input.Position - dragStart
        Main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X,
                                   startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)

-- === TABS SYSTEM ===
local Tabs = {}
local ActiveTab = nil
local function MakeTab(name, icon)
    local btn = new("TextButton", {
        Parent = SidebarScroll,
        Size = UDim2.new(1, 0, 0, 34),
        BackgroundColor3 = Palette.Bg3,
        Text = "  " .. icon .. "  " .. name,
        TextColor3 = Palette.TextDim,
        Font = Enum.Font.GothamMedium,
        TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left,
        BorderSizePixel = 0,
        AutoButtonColor = false,
    })
    corner(btn, 8)
    local frame = new("ScrollingFrame", {
        Parent = ContentScroll,
        Size = UDim2.new(1, -6, 0, 0),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 0,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        Visible = false,
    })
    new("UIListLayout", {
        Parent = frame,
        Padding = UDim.new(0, 6),
        SortOrder = Enum.SortOrder.LayoutOrder,
    })
    local tab = {btn = btn, frame = frame, name = name}
    Tabs[name] = tab

    btn.MouseButton1Click:Connect(function()
        for _, t in pairs(Tabs) do
            t.frame.Visible = false
            TweenService:Create(t.btn, TweenInfo.new(0.15), {BackgroundColor3 = Palette.Bg3, TextColor3 = Palette.TextDim}):Play()
        end
        frame.Visible = true
        TweenService:Create(btn, TweenInfo.new(0.15), {BackgroundColor3 = Palette.Accent, TextColor3 = Palette.Text}):Play()
        ContentTitle.Text = name
    end)
    return tab
end

-- === WIDGETS ===
local function Section(parent, title)
    local holder = new("Frame", {
        Parent = parent,
        Size = UDim2.new(1, 0, 0, 28),
        BackgroundTransparency = 1,
    })
    new("TextLabel", {
        Parent = holder,
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        Text = "▸ " .. title,
        TextColor3 = Palette.Accent,
        Font = Enum.Font.GothamBold,
        TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left,
    })
    local line = new("Frame", {
        Parent = holder,
        Size = UDim2.new(1, 0, 0, 1),
        Position = UDim2.new(0, 0, 1, -3),
        BackgroundColor3 = Palette.Accent,
        BackgroundTransparency = 0.7,
        BorderSizePixel = 0,
    })
    return holder
end

local function Label(parent, text)
    local frame = new("Frame", {
        Parent = parent,
        Size = UDim2.new(1, 0, 0, 24),
        BackgroundTransparency = 1,
    })
    new("TextLabel", {
        Parent = frame,
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        Text = text,
        TextColor3 = Palette.TextDim,
        Font = Enum.Font.Gotham,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
    })
    return frame
end

local function Button(parent, text, callback)
    local btn = new("TextButton", {
        Parent = parent,
        Size = UDim2.new(1, 0, 0, 34),
        BackgroundColor3 = Palette.Bg3,
        Text = text,
        TextColor3 = Palette.Text,
        Font = Enum.Font.GothamMedium,
        TextSize = 13,
        BorderSizePixel = 0,
        AutoButtonColor = false,
    })
    corner(btn, 8)
    stroke(btn, Palette.Accent, 1, 0.6)
    btn.MouseEnter:Connect(function()
        TweenService:Create(btn, TweenInfo.new(0.15), {BackgroundColor3 = Palette.Accent}):Play()
    end)
    btn.MouseLeave:Connect(function()
        TweenService:Create(btn, TweenInfo.new(0.15), {BackgroundColor3 = Palette.Bg3}):Play()
    end)
    btn.MouseButton1Click:Connect(function()
        pcall(callback)
        -- Feedback
        TweenService:Create(btn, TweenInfo.new(0.1), {BackgroundColor3 = Palette.Success}):Play()
        task.delay(0.15, function()
            TweenService:Create(btn, TweenInfo.new(0.15), {BackgroundColor3 = Palette.Bg3}):Play()
        end)
    end)
    return btn
end

local function Toggle(parent, text, default, callback)
    local isOn = default or false
    local frame = new("Frame", {
        Parent = parent,
        Size = UDim2.new(1, 0, 0, 34),
        BackgroundColor3 = Palette.Bg3,
        BorderSizePixel = 0,
    })
    corner(frame, 8)
    new("TextLabel", {
        Parent = frame,
        Size = UDim2.new(1, -80, 1, 0),
        Position = UDim2.new(0, 12, 0, 0),
        BackgroundTransparency = 1,
        Text = text,
        TextColor3 = Palette.Text,
        Font = Enum.Font.GothamMedium,
        TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left,
    })
    local track = new("Frame", {
        Parent = frame,
        Size = UDim2.new(0, 44, 0, 22),
        Position = UDim2.new(1, -56, 0.5, -11),
        BackgroundColor3 = isOn and Palette.Accent or Palette.Bg,
        BorderSizePixel = 0,
    })
    corner(track, 11)
    local knob = new("Frame", {
        Parent = track,
        Size = UDim2.new(0, 18, 0, 18),
        Position = isOn and UDim2.new(1, -20, 0.5, -9) or UDim2.new(0, 2, 0.5, -9),
        BackgroundColor3 = Palette.Text,
        BorderSizePixel = 0,
    })
    corner(knob, 9)
    local click = new("TextButton", {
        Parent = frame,
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        Text = "",
    })
    click.MouseButton1Click:Connect(function()
        isOn = not isOn
        TweenService:Create(track, TweenInfo.new(0.2), {BackgroundColor3 = isOn and Palette.Accent or Palette.Bg}):Play()
        TweenService:Create(knob, TweenInfo.new(0.2), {
            Position = isOn and UDim2.new(1, -20, 0.5, -9) or UDim2.new(0, 2, 0.5, -9)
        }):Play()
        pcall(callback, isOn)
    end)
    return frame
end

local function Slider(parent, text, min, max, default, callback)
    local frame = new("Frame", {
        Parent = parent,
        Size = UDim2.new(1, 0, 0, 55),
        BackgroundColor3 = Palette.Bg3,
        BorderSizePixel = 0,
    })
    corner(frame, 8)
    local title = new("TextLabel", {
        Parent = frame,
        Size = UDim2.new(1, -20, 0, 20),
        Position = UDim2.new(0, 12, 0, 6),
        BackgroundTransparency = 1,
        Text = text,
        TextColor3 = Palette.Text,
        Font = Enum.Font.GothamMedium,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
    })
    local valueLbl = new("TextLabel", {
        Parent = frame,
        Size = UDim2.new(0, 60, 0, 20),
        Position = UDim2.new(1, -72, 0, 6),
        BackgroundTransparency = 1,
        Text = tostring(default),
        TextColor3 = Palette.Accent,
        Font = Enum.Font.GothamBold,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Right,
    })
    local bar = new("Frame", {
        Parent = frame,
        Size = UDim2.new(1, -24, 0, 6),
        Position = UDim2.new(0, 12, 0, 36),
        BackgroundColor3 = Palette.Bg,
        BorderSizePixel = 0,
    })
    corner(bar, 3)
    local fill = new("Frame", {
        Parent = bar,
        Size = UDim2.new((default - min) / (max - min), 0, 1, 0),
        BackgroundColor3 = Palette.Accent,
        BorderSizePixel = 0,
    })
    corner(fill, 3)
    local click = new("TextButton", {
        Parent = frame,
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        Text = "",
    })
    local function update(x)
        local rel = math.clamp((x - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
        local val = math.floor(min + (max - min) * rel)
        fill.Size = UDim2.new(rel, 0, 1, 0)
        valueLbl.Text = tostring(val)
        pcall(callback, val)
    end
    local dragging = false
    click.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true; update(input.Position.X)
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            update(input.Position.X)
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
    end)
    return frame
end

local function Dropdown(parent, text, options, callback)
    local open = false
    local frame = new("Frame", {
        Parent = parent,
        Size = UDim2.new(1, 0, 0, 34),
        BackgroundColor3 = Palette.Bg3,
        BorderSizePixel = 0,
        ClipsDescendants = true,
    })
    corner(frame, 8)
    local selected = options[1] or ""
    local title = new("TextButton", {
        Parent = frame,
        Size = UDim2.new(1, 0, 0, 34),
        BackgroundTransparency = 1,
        Text = "  " .. text .. " : " .. selected,
        TextColor3 = Palette.Text,
        Font = Enum.Font.GothamMedium,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
    })
    local list = new("Frame", {
        Parent = frame,
        Size = UDim2.new(1, 0, 0, 0),
        Position = UDim2.new(0, 0, 0, 34),
        BackgroundTransparency = 1,
    })
    new("UIListLayout", {
        Parent = list,
        Padding = UDim.new(0, 3),
        SortOrder = Enum.SortOrder.LayoutOrder,
    })
    local function rebuild(opts)
        for _, c in pairs(list:GetChildren()) do
            if c:IsA("TextButton") then c:Destroy() end
        end
        for _, opt in ipairs(opts) do
            local b = new("TextButton", {
                Parent = list,
                Size = UDim2.new(1, 0, 0, 26),
                BackgroundColor3 = Palette.Bg2,
                Text = "   " .. opt,
                TextColor3 = Palette.TextDim,
                Font = Enum.Font.Gotham,
                TextSize = 11,
                TextXAlignment = Enum.TextXAlignment.Left,
                BorderSizePixel = 0,
            })
            corner(b, 6)
            b.MouseButton1Click:Connect(function()
                selected = opt
                title.Text = "  " .. text .. " : " .. selected
                pcall(callback, opt)
            end)
        end
    end
    rebuild(options)
    title.MouseButton1Click:Connect(function()
        open = not open
        local h = open and (34 + #options * 29 + 10) or 34
        TweenService:Create(frame, TweenInfo.new(0.2), {Size = UDim2.new(1, 0, 0, h)}):Play()
    end)
    return {frame = frame, rebuild = rebuild}
end

local function Input(parent, text, default, callback)
    local frame = new("Frame", {
        Parent = parent,
        Size = UDim2.new(1, 0, 0, 34),
        BackgroundColor3 = Palette.Bg3,
        BorderSizePixe              sm.CFrame = p.Character.HumanoidRootPart.CFrame * CFrame.new(0, 0, 3)
                notify({Text = "TP vers " .. p.Name})
                break
            end
        end
    end)

    Button(t.frame, "📍 TP vers Murderer", function()
        local sm = getHRP(); if not sm then return end
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LP then
                local bp = p:FindFirstChild("Backpack")
                if (bp and bp:FindFirstChild("Knife")) or (p.Character and p.Character:FindFirstChild("Knife")) then
                    if p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
                        sm.CFrame = p.Character.HumanoidRootPart.CFrame * CFrame.new(0, 0, 5)
                        notify({Text = "TP vers Murderer : " .. p.Name})
                    end
                    break
                end
            end
        end
    end)

    Button(t.frame, "📍 TP vers Sheriff", function()
        local sm = getHRP(); if not sm then return end
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LP then
                local bp = p:FindFirstChild("Backpack")
                if (bp and bp:FindFirstChild("Gun")) or (p.Character and p.Character:FindFirstChild("Gun")) then
                    if p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
                        sm.CFrame = p.Character.HumanoidRootPart.CFrame * CFrame.new(0, 0, 5)
                        notify({Text = "TP vers Sheriff : " .. p.Name})
                    end
                    break
                end
            end
        end
    end)

    Section(t.frame, "Téléports rapides")
    Button(t.frame, "📦 TP vers un coin aléatoire", function()
        local coins = {}
        for _, obj in ipairs(Workspace:GetDescendants()) do
            if obj.Name == "Coin" and obj:IsA("BasePart") then table.insert(coins, obj) end
        end
        if #coins > 0 then
            local c = coins[math.random(1, #coins)]
            local hrp = getHRP(); if hrp then hrp.CFrame = c.CFrame + Vector3.new(0, 3, 0) end
            notify({Text = "TP vers un coin"})
        else
            notify({Text = "Aucun coin trouvé"})
        end
    end)

    Button(t.frame, "🎁 TP vers un item au sol", function()
        for _, obj in ipairs(Workspace:GetDescendants()) do
            if obj:IsA("Tool") and obj:FindFirstChild("Handle") then
                local hrp = getHRP(); if hrp then hrp.CFrame = obj.Handle.CFrame + Vector3.new(0, 3, 0) end
                notify({Text = "TP vers : " .. obj.Name})
                return
            end
        end
        notify({Text = "Aucun item au sol"})
    end)

    Button(t.frame, "🌍 Retour au spawn", function()
        local spawn = Workspace:FindFirstChildOfClass("SpawnLocation")
        if spawn then
            local hrp = getHRP(); if hrp then hrp.CFrame = spawn.CFrame + Vector3.new(0, 3, 0) end
        end
    end)

    Button(t.frame, "⬆️ TP en l'air (50 studs)", function()
        local hrp = getHRP(); if hrp then hrp.CFrame = hrp.CFrame + Vector3.new(0, 50, 0) end
    end)
end

-- ─────── COINS / FARM ───────
do
    local t = MakeTab("Farm Coins", "💰")
    Section(t.frame, "Anti-AFK & Farm")
    Toggle(t.frame, "Anti-AFK", false, function(v)
        State.AntiAFK = v
    end)
    task.spawn(function()
        while task.wait(60) do
            if State.AntiAFK then
                pcall(function()
                    VirtualUser:CaptureController()
                    VirtualUser:ClickButton2(Vector2.new())
                end)
            end
        end
    end)

    Toggle(t.frame, "Auto-Farm Coins", false, function(v)
        State.AutoFarmCoins = v
        task.spawn(function()
            while State.AutoFarmCoins do
                task.wait(0.5)
                local hrp = getHRP(); if not hrp then continue end
                local nearest, dist = nil, math.huge
                for _, obj in ipairs(Workspace:GetDescendants()) do
                    if (obj.Name == "Coin" or obj.Name == "CoinBag") and obj:IsA("BasePart") then
                        local d = (obj.Position - hrp.Position).Magnitude
                        if d < dist then dist = d; nearest = obj end
                    end
                end
                if nearest then
                    pcall(function() hrp.CFrame = nearest.CFrame + Vector3.new(0, 2, 0) end)
                end
            end
        end)
    end)

    Toggle(t.frame, "Auto-Claim Rewards", false, function(v)
        State.AutoClaimRewards = v
        task.spawn(function()
            while State.AutoClaimRewards do
                task.wait(2)
                pcall(function()
                    for _, obj in ipairs(LP:GetDescendants()) do
                        if obj:IsA("TextButton") and (obj.Text:lower():find("claim") or obj.Text:lower():find("reward")) then
                            local btn = obj
                            for _ = 1, 3 do
                                if firesignal then firesignal(btn.MouseButton1Click) else btn:Activate() end
                            end
                        end
                    end
                end)
            end
        end)
    end)

    Section(t.frame, "Statistiques")
    local coinsDisplay = Label(t.frame, "💰 Coins détectés : ...")
    task.spawn(function()
        while task.wait(1) do
            local coins = 0
            for _, obj in pairs(LP:GetChildren()) do
                if obj:IsA("NumberValue") and (obj.Name:lower():find("coin") or obj.Name:lower():find("money")) then
                    coins = obj.Value
                end
            end
            pcall(function()
                local ls = LP:FindFirstChild("leaderstats")
                if ls and ls:FindFirstChild("Coins") then coins = ls.Coins.Value end
            end)
            local lbl = coinsDisplay:FindFirstChildOfClass("TextLabel")
            if lbl then lbl.Text = "💰 Coins détectés : " .. tostring(coins) end
        end
    end)

    Section(t.frame, "Actions")
    Button(t.frame, "📥 Ouvrir inventaire", function()
        pcall(function()
            local backpack = getBackpack()
            for _, gui in pairs(CoreGui:GetChildren()) do
                if gui.Name == "Backpack" then gui.Enabled = true end
            end
        end)
    end)

    Button(t.frame, "🎁 Drop tout", function()
        local bp = getBackpack()
        if bp then
            for _, tool in ipairs(bp:GetChildren()) do
                if tool:IsA("Tool") and tool.Name ~= "Knife" and tool.Name ~= "Gun" then
                    pcall(function() tool.Parent = Workspace end)
                end
            end
        end
    end)

    Button(t.frame, "🏪 Ouvrir le shop", function()
        pcall(function()
            local shop = LP.PlayerGui:FindFirstChild("ShopGui")
            if shop then shop.Enabled = not shop.Enabled end
        end)
    end)
end

-- ─────── INVENTAIRE ───────
do
    local t = MakeTab("Inventaire", "🎒")
    Section(t.frame, "Inventaire des joueurs")
    local invHolder = new("Frame", {Parent = t.frame, Size = UDim2.new(1, 0, 0, 200), BackgroundTransparency = 1})
    new("UIListLayout", {Parent = invHolder, Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder})

    local function refreshInv()
        for _, c in pairs(invHolder:GetChildren()) do
            if c:IsA("Frame") then c:Destroy() end
        end
        for _, p in ipairs(Players:GetPlayers()) do
            local bp = p:FindFirstChild("Backpack")
            local tools = {}
            if bp then
                for _, tool in ipairs(bp:GetChildren()) do
                    if tool:IsA("Tool") then table.insert(tools, tool.Name) end
                end
            end
            if p.Character then
                for _, tool in ipairs(p.Character:GetChildren()) do
                    if tool:IsA("Tool") then table.insert(tools, tool.Name .. " (equipped)") end
                end
            end
            local f = new("Frame", {Parent = invHolder, Size = UDim2.new(1, 0, 0, 22), BackgroundColor3 = Palette.Bg3, BorderSizePixel = 0})
            corner(f, 6)
            new("TextLabel", {Parent = f, Size = UDim2.new(0, 150, 1, 0), Position = UDim2.new(0, 10, 0, 0), BackgroundTransparency = 1, Text = p.Name, TextColor3 = Palette.Accent, Font = Enum.Font.GothamBold, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left})
            new("TextLabel", {Parent = f, Size = UDim2.new(1, -160, 1, 0), Position = UDim2.new(0, 160, 0, 0), BackgroundTransparency = 1, Text = table.concat(tools, ", ") ~= "" and table.concat(tools, ", ") or "—", TextColor3 = Palette.TextDim, Font = Enum.Font.Gotham, TextSize = 10, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd})
        end
    end
    Button(t.frame, "🔄 Rafraîchir l'inventaire", refreshInv)

    Section(t.frame, "Rechercher un item")
    Input(t.frame, "Nom de l'item (ex: Chroma)", "", function(txt)
        for _, p in ipairs(Players:GetPlayers()) do
            local bp = p:FindFirstChild("Backpack")
            if bp then
                for _, tool in ipairs(bp:GetChildren()) do
                    if tool:IsA("Tool") and tool.Name:lower():find(txt:lower()) then
                        notify({Text = p.Name .. " possède " .. tool.Name})
                    end
                end
            end
        end
    end)

    Section(t.frame, "Value de l'inventaire (estimation)")
    Button(t.frame, "💎 Calculer la valeur totale", function()
        local values = {
            Knife = 1, Gun = 1, Revolver = 1,
            Common = 10, Uncommon = 50, Rare = 100, Legendary = 500, Godly = 2000, Ancient = 5000,
        }
        local total = 0
        local bp = getBackpack()
        if bp then
            for _, tool in ipairs(bp:GetChildren()) do
                if tool:IsA("Tool") then
                    for k, v in pairs(values) do
                        if tool.Name:lower():find(k:lower()) then total += v break end
                    end
                    total += 10
                end
            end
        end
        notify({Title = "Valeur estimée", Text = "≈ " .. total .. " value", Duration = 5})
    end)
end

-- ─────── MISC / UTILS ───────
do
    local t = MakeTab("Divers", "⚙️")
    Section(t.frame, "Personnage")
    Button(t.frame, "🔄 Reset personnage", function()
        local hum = getHum()
        if hum then hum.Health = 0 end
    end)
    Button(t.frame, "📍 Reset caméra", function()
        Camera.CameraType = Enum.CameraType.Custom
        local hum = getHum()
        if hum then Camera.CameraSubject = hum end
    end)
    Button(t.frame, "👻 Fantôme (transparence)", function()
        local char = LP.Character
        if char then
            for _, p in ipairs(char:GetDescendants()) do
                if p:IsA("BasePart") and p.Name ~= "HumanoidRootPart" then p.Transparency = 1 end
            end
        end
    end)
    Button(t.frame, "🎨 Visible", function()
        local char = LP.Character
        if char then
            for _, p in ipairs(char:GetDescendants()) do
                if p:IsA("BasePart") and p.Name ~= "HumanoidRootPart" then p.Transparency = 0 end
            end
        end
    end)

    Section(t.frame, "Serveur")
    Button(t.frame, "📋 Copier JobId", function()
        pcall(function() setclipboard(game.JobId) end)
        notify({Text = "JobId copié"})
    end)
    Button(t.frame, "🔄 Rejoindre serveur (JobId)", function()
        local id = ""
        pcall(function() id = getclipboard() end)
        if id and #id > 10 then
            pcall(function()
                game:GetService("TeleportService"):TeleportToPlaceInstance(game.PlaceId, id, LP)
            end)
        else
            notify({Text = "Aucun JobId dans le presse-papier"})
        end
    end)
    Button(t.frame, "🎲 Server Hop (serveur aléatoire)", function()
        pcall(function()
            local url = ("https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=Asc&limit=100"):format(game.PlaceId)
            local res = HttpService:JSONDecode(game:HttpGet(url))
            local servers = {}
            for _, s in pairs(res.data) do
                if s.playing < s.maxPlayers and s.id ~= game.JobId then table.insert(servers, s.id) end
            end
            if #servers > 0 then
                game:GetService("TeleportService"):TeleportToPlaceInstance(game.PlaceId, servers[math.random(1,#servers)], LP)
            else
                notify({Text = "Aucun serveur dispo"})
            end
        end)
    end)
    Button(t.frame, "🚪 Quitter", function()
        LP:Kick("Merci d'avoir utilisé MM2 Ultimate !")
    end)

    Section(t.frame, "Autres")
    Toggle(t.frame, "Auto-Rejoindre (après dead)", false, function(v)
        if v then
            LP.CharacterAdded:Connect(function(c)
                task.wait(1)
                local hum = c:FindFirstChildOfClass("Humanoid")
                if hum then hum.WalkSpeed = State.WalkSpeed; hum.JumpPower = State.JumpPower; hum.UseJumpPower = true end
            end)
        end
    end)
    Button(t.frame, "🔊 Son notification", function()
        pcall(function()
            local s = Instance.new("Sound", Workspace)
            s.SoundId = "rbxassetid://9046936048"
            s.Volume = 0.5
            s:Play()
            task.delay(3, function() s:Destroy() end)
        end)
    end)
end

-- ═══════════════════════════════════════════════════════════════════════════
--  LOOPS GLOBAUX
-- ═══════════════════════════════════════════════════════════════════════════

-- Noclip + InfJump
RunService.Stepped:Connect(function()
    local char = LP.Character
    if not char then return end
    if State.Noclip then
        for _, p in ipairs(char:GetDescendants()) do
            if p:IsA("BasePart") and p.CanCollide then p.CanCollide = false end
        end
    end
end)
UserInputService.JumpRequest:Connect(function()
    if State.InfJump then
        local hum = getHum()
        if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
    end
end)

-- Reapply WalkSpeed on respawn
LP.CharacterAdded:Connect(function(c)
    task.wait(1)
    local hum = c:FindFirstChildOfClass("Humanoid")
    if hum then
        hum.WalkSpeed = State.WalkSpeed
        hum.UseJumpPower = true
        hum.JumpPower = State.JumpPower
    end
end)

-- Raccourcis clavier
UserInputService.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.KeyCode == Enum.KeyCode.F1 then
        GUI.Enabled = not GUI.Enabled
    elseif input.KeyCode == Enum.KeyCode.F2 then
        State.Aimbot = not State.Aimbot
        notify({Text = "Aimbot : " .. (State.Aimbot and "ON" or "OFF")})
    end
end)

-- Ouverture par défaut
Tabs["Accueil"].btn:GetPropertyChangedSignal("BackgroundColor3"):Connect(function() end)
-- Activer l'onglet Accueil
Tabs["Accueil"].frame.Visible = true
Tabs["Accueil"].btn.BackgroundColor3 = Palette.Accent
Tabs["Accueil"].btn.TextColor3 = Palette.Text
ContentTitle.Text = "Accueil"

-- Message final
notify({Title = "MM2 Ultimate", Text = "Menu chargé avec succès ! F1 pour toggle", Duration = 5})

--[[ FIN DU SCRIPT ]]--

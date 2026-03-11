local CoreGui = game:GetService("CoreGui")
local TweenService = game:GetService("TweenService")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local LocalPlayer = game.Players.LocalPlayer

local Library = {
    Flags = {},
    ToggleKey = Enum.KeyCode.RightControl,
    Theme = {
        Main = Color3.fromRGB(15, 15, 15),
        Sidebar = Color3.fromRGB(22, 22, 22),
        Element = Color3.fromRGB(28, 28, 28),
        Accent = Color3.fromRGB(0, 170, 255),
        Text = Color3.fromRGB(255, 255, 255),
        TextDark = Color3.fromRGB(150, 150, 150),
        Border = Color3.fromRGB(40, 40, 40)
    }
}

local function Create(class, props)
    local inst = Instance.new(class)
    for i, v in pairs(props) do inst[i] = v end
    return inst
end

local function Tween(obj, time, props)
    local t = TweenService:Create(obj, TweenInfo.new(time, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), props)
    t:Play()
    return t
end

function Library:CreateWindow(cfg)
    local Window = {Tabs = {}, FirstTab = nil}
    if CoreGui:FindFirstChild("SmartMan_Master") then CoreGui.SmartMan_Master:Destroy() end

    local Gui = Create("ScreenGui", {Name = "SmartMan_Master", Parent = CoreGui, ResetOnSpawn = false})
    self.MainGui = Gui
    
    local Main = Create("Frame", {
        Name = "MainFrame",
        Size = UDim2.new(0, 550, 0, 400),
        Position = UDim2.new(0.5, -275, 0.5, -200),
        BackgroundColor3 = self.Theme.Main,
        ClipsDescendants = false,
        Parent = Gui
    })
    Create("UICorner", {CornerRadius = UDim.new(0, 8), Parent = Main})
    Create("UIStroke", {Color = self.Theme.Border, Thickness = 1.2, Parent = Main})

    local TopBar = Create("Frame", {
        Name = "TopBar",
        Size = UDim2.new(1, 0, 0, 40),
        BackgroundTransparency = 1,
        Parent = Main
    })
    
    local dragging, dragStart, startPos
    TopBar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            dragStart = input.Position
            startPos = Main.Position
        end
    end)

    UIS.InputChanged:Connect(function(input)
        if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            local delta = input.Position - dragStart
            Main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)

    UIS.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
    end)

    local ResizeBtn = Create("TextButton", {
        Size = UDim2.new(0, 12, 0, 12),
        Position = UDim2.new(1, -12, 1, -12),
        BackgroundColor3 = self.Theme.Accent,
        Text = "",
        ZIndex = 10,
        Parent = Main
    })
    Create("UICorner", {CornerRadius = UDim.new(1, 0), Parent = ResizeBtn})

    local resizing = false
    local resMouseStart, resSizeStart

    ResizeBtn.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            resizing = true
            resMouseStart = input.Position
            resSizeStart = Main.Size
        end
    end)

    UIS.InputChanged:Connect(function(input)
        if resizing and input.UserInputType == Enum.UserInputType.MouseMovement then
            local diff = input.Position - resMouseStart
            local NewX = math.max(450, resSizeStart.X.Offset + diff.X)
            local NewY = math.max(300, resSizeStart.Y.Offset + diff.Y)
            Main.Size = UDim2.new(0, NewX, 0, NewY)
        end
    end)

    UIS.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then resizing = false end
    end)

    local Title = Create("TextLabel", {
        Size = UDim2.new(1, -20, 0, 40),
        Position = UDim2.new(0, 15, 0, 0),
        Text = cfg.Title or "SmartMan Hub",
        Font = "GothamBold",
        TextSize = 15,
        TextColor3 = self.Theme.Text,
        BackgroundTransparency = 1,
        TextXAlignment = "Left",
        Parent = TopBar
    })

    local Sidebar = Create("ScrollingFrame", {
        Size = UDim2.new(0, 140, 1, -60),
        Position = UDim2.new(0, 10, 0, 50),
        BackgroundTransparency = 1,
        ScrollBarThickness = 0,
        Parent = Main
    })
    Create("UIListLayout", {Parent = Sidebar, Padding = UDim.new(0, 5)})

    local Container = Create("Frame", {
        Size = UDim2.new(1, -170, 1, -60),
        Position = UDim2.new(0, 160, 0, 50),
        BackgroundTransparency = 1,
        Parent = Main
    })

    function Window:AddTab(name)
        local Tab = {}
        local TabBtn = Create("TextButton", {
            Size = UDim2.new(1, 0, 0, 35),
            BackgroundColor3 = Library.Theme.Sidebar,
            Text = name,
            Font = "GothamMedium",
            TextSize = 13,
            TextColor3 = Library.Theme.TextDark,
            AutoButtonColor = false,
            Parent = Sidebar
        })
        Create("UICorner", {CornerRadius = UDim.new(0, 6), Parent = TabBtn})

        local Page = Create("ScrollingFrame", {
            Size = UDim2.new(1, 0, 1, 0),
            BackgroundTransparency = 1,
            Visible = false,
            ScrollBarThickness = 2,
            ScrollBarImageColor3 = Library.Theme.Accent,
            Parent = Container
        })
        Create("UIListLayout", {Parent = Page, Padding = UDim.new(0, 8), HorizontalAlignment = "Center"})

        TabBtn.MouseButton1Click:Connect(function()
            for _, v in pairs(Container:GetChildren()) do if v:IsA("ScrollingFrame") then v.Visible = false end end
            for _, v in pairs(Sidebar:GetChildren()) do if v:IsA("TextButton") then v.TextColor3 = Library.Theme.TextDark end end
            Page.Visible = true
            TabBtn.TextColor3 = Library.Theme.Accent
        end)

        if not self.FirstTab then
            self.FirstTab = true
            Page.Visible = true
            TabBtn.TextColor3 = Library.Theme.Accent
        end

        function Tab:AddToggle(text, def, flag, callback)
            Library.Flags[flag] = def
            local Tgl = Create("TextButton", {Size = UDim2.new(1, -10, 0, 40), BackgroundColor3 = Library.Theme.Element, Text = "", Parent = Page})
            Create("UICorner", {CornerRadius = UDim.new(0, 6), Parent = Tgl})
            
            local Lbl = Create("TextLabel", {Size = UDim2.new(1, -60, 1, 0), Position = UDim2.new(0, 15, 0, 0), Text = text, Font = "Gotham", TextSize = 13, TextColor3 = Library.Theme.Text, BackgroundTransparency = 1, TextXAlignment = "Left", Parent = Tgl})
            local BG = Create("Frame", {Size = UDim2.new(0, 36, 0, 18), Position = UDim2.new(1, -50, 0.5, -9), BackgroundColor3 = Color3.fromRGB(50,50,50), Parent = Tgl})
            Create("UICorner", {CornerRadius = UDim.new(1, 0), Parent = BG})
            local Dot = Create("Frame", {Size = UDim2.new(0, 14, 0, 14), Position = UDim2.new(0, 2, 0.5, -7), BackgroundColor3 = Color3.new(1,1,1), Parent = BG})
            Create("UICorner", {CornerRadius = UDim.new(1, 0), Parent = Dot})

            local function Set(s)
                Library.Flags[flag] = s
                Tween(BG, 0.2, {BackgroundColor3 = s and Library.Theme.Accent or Color3.fromRGB(50,50,50)})
                Tween(Dot, 0.2, {Position = s and UDim2.new(1, -16, 0.5, -7) or UDim2.new(0, 2, 0.5, -7)})
                callback(s)
            end
            Tgl.MouseButton1Click:Connect(function() Set(not Library.Flags[flag]) end)
            Set(def)
        end

        function Tab:AddSlider(text, min, max, def, flag, callback)
            local SFrame = Create("Frame", {Size = UDim2.new(1, -10, 0, 50), BackgroundColor3 = Library.Theme.Element, Parent = Page})
            Create("UICorner", {CornerRadius = UDim.new(0, 6), Parent = SFrame})
            local Lbl = Create("TextLabel", {Size = UDim2.new(1, -20, 0, 30), Position = UDim2.new(0, 15, 0, 0), Text = text .. " : " .. def, Font = "Gotham", TextSize = 13, TextColor3 = Library.Theme.Text, BackgroundTransparency = 1, TextXAlignment = "Left", Parent = SFrame})
            
            local SliderBar = Create("Frame", {Size = UDim2.new(1, -30, 0, 6), Position = UDim2.new(0.5, 0, 1, -12), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = Color3.fromRGB(45,45,45), Parent = SFrame})
            Create("UICorner", {Parent = SliderBar})
            local Fill = Create("Frame", {Size = UDim2.new((def-min)/(max-min), 0, 1, 0), BackgroundColor3 = Library.Theme.Accent, Parent = SliderBar})
            Create("UICorner", {Parent = Fill})

            local function Update(input)
                local pos = math.clamp((input.Position.X - SliderBar.AbsolutePosition.X) / SliderBar.AbsoluteSize.X, 0, 1)
                local val = math.floor(((max - min) * pos) + min)
                Fill.Size = UDim2.new(pos, 0, 1, 0)
                Lbl.Text = text .. " : " .. val
                Library.Flags[flag] = val
                callback(val)
            end

            local sliding = false
            SFrame.InputBegan:Connect(function(input) 
                if input.UserInputType == Enum.UserInputType.MouseButton1 then 
                    sliding = true; Update(input) 
                end 
            end)
            UIS.InputChanged:Connect(function(input)
                if sliding and input.UserInputType == Enum.UserInputType.MouseMovement then Update(input) end
            end)
            UIS.InputEnded:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 then sliding = false end
            end)
        end

        function Tab:AddButton(text, callback)
            local B = Create("TextButton", {Size = UDim2.new(1, -10, 0, 40), BackgroundColor3 = Library.Theme.Element, Text = text, Font = "Gotham", TextSize = 13, TextColor3 = Library.Theme.Text, AutoButtonColor = false, Parent = Page})
            Create("UICorner", {CornerRadius = UDim.new(0, 6), Parent = B})
            B.MouseButton1Click:Connect(function()
                Tween(B, 0.1, {BackgroundColor3 = Library.Theme.Accent})
                task.wait(0.1)
                Tween(B, 0.1, {BackgroundColor3 = Library.Theme.Element})
                callback()
            end)
        end

        function Tab:AddTextbox(text, placeholder, flag, callback)
            local TBoxFrame = Create("Frame", {Size = UDim2.new(1, -10, 0, 40), BackgroundColor3 = Library.Theme.Element, Parent = Page})
            Create("UICorner", {CornerRadius = UDim.new(0, 6), Parent = TBoxFrame})
            Create("TextLabel", {Size = UDim2.new(0.4, 0, 1, 0), Position = UDim2.new(0, 15, 0, 0), Text = text, Font = "Gotham", TextSize = 13, TextColor3 = Library.Theme.Text, BackgroundTransparency = 1, TextXAlignment = "Left", Parent = TBoxFrame})
            
            local Input = Create("TextBox", {
                Size = UDim2.new(0.4, 0, 0, 26), Position = UDim2.new(1, -10, 0.5, 0), AnchorPoint = Vector2.new(1, 0.5),
                BackgroundColor3 = Color3.fromRGB(35,35,35), Text = "", PlaceholderText = placeholder,
                Font = "Gotham", TextSize = 12, TextColor3 = Library.Theme.Text, Parent = TBoxFrame
            })
            Create("UICorner", {CornerRadius = UDim.new(0, 4), Parent = Input})
            Input.FocusLost:Connect(function() callback(Input.Text) end)
        end

        function Tab:AddKeybind(text, def, flag, callback)
            Library.Flags[flag] = def
            local KeyName = def.Name
            
            local BindFrame = Create("TextButton", {Size = UDim2.new(1, -10, 0, 40), BackgroundColor3 = Library.Theme.Element, Text = "", Parent = Page})
            Create("UICorner", {CornerRadius = UDim.new(0, 6), Parent = BindFrame})
            
            local Lbl = Create("TextLabel", {Size = UDim2.new(1, -60, 1, 0), Position = UDim2.new(0, 15, 0, 0), Text = text, Font = "Gotham", TextSize = 13, TextColor3 = Library.Theme.Text, BackgroundTransparency = 1, TextXAlignment = "Left", Parent = BindFrame})
            local KeyLbl = Create("TextLabel", {Size = UDim2.new(0, 80, 0, 26), Position = UDim2.new(1, -10, 0.5, 0), AnchorPoint = Vector2.new(1, 0.5), BackgroundColor3 = Color3.fromRGB(35,35,35), Text = KeyName, Font = "Gotham", TextSize = 12, TextColor3 = Library.Theme.Accent, Parent = BindFrame})
            Create("UICorner", {CornerRadius = UDim.new(0, 4), Parent = KeyLbl})

            BindFrame.MouseButton1Click:Connect(function()
                KeyLbl.Text = "..."
                local inputwait = UIS.InputBegan:Wait()
                if inputwait.KeyCode ~= Enum.KeyCode.Unknown then
                    Library.Flags[flag] = inputwait.KeyCode
                    KeyLbl.Text = inputwait.KeyCode.Name
                    if flag == "ui_toggle" then
                        Library.ToggleKey = inputwait.KeyCode
                    end
                    callback(inputwait.KeyCode)
                end
            end)
        end

        return Tab
    end

    UIS.InputBegan:Connect(function(i, g) 
        if not g and i.KeyCode == Library.ToggleKey then 
            Gui.Enabled = not Gui.Enabled 
        end 
    end)

    return Window
end

local Window = Library:CreateWindow({Title = "SMART MAN | "..game:GetService("MarketplaceService"):GetProductInfo(game.PlaceId).Name..""})

local MainTab = Window:AddTab("Main")

MainTab:AddSlider("WalkSpeed", 16, 250, 16, "ws", function(v)
    if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then
        LocalPlayer.Character.Humanoid.WalkSpeed = v
    end
end)

MainTab:AddToggle("God Mode", false, "god", function(v)
    print("God Mode Status:", v)
end)

MainTab:AddButton("Destroy UI", function()
    CoreGui.SmartMan_Master:Destroy()
end)

local ConfigTab = Window:AddTab("Configs")

ConfigTab:AddKeybind("เปิด/ปิดเมนู GUI", Enum.KeyCode.RightControl, "ui_toggle", function(key)
    print("เปลี่ยนปุ่มลัดเป็น: " .. key.Name)
end)

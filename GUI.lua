-- SmartMan UI V8 FIXED

local SmartMan = {}

local UIS = game:GetService("UserInputService")

-------------------------------------------------
-- THEME
-------------------------------------------------

local Theme = {
Background = Color3.fromRGB(20,20,20),
Sidebar = Color3.fromRGB(25,25,25),
Item = Color3.fromRGB(35,35,35),
Accent = Color3.fromRGB(0,170,255),
Text = Color3.fromRGB(255,255,255)
}

-------------------------------------------------
-- CREATE WINDOW
-------------------------------------------------

function SmartMan:CreateWindow(cfg)

local Window = {}

-------------------------------------------------
-- GUI
-------------------------------------------------

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "SmartManUI"
ScreenGui.Parent = game.CoreGui

-------------------------------------------------

local Main = Instance.new("Frame")
Main.Size = UDim2.new(0,720,0,460)
Main.Position = UDim2.new(.5,-360,.5,-230)
Main.BackgroundColor3 = Theme.Background
Main.Parent = ScreenGui

Instance.new("UICorner",Main).CornerRadius = UDim.new(0,10)

-------------------------------------------------
-- TITLE
-------------------------------------------------

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1,0,0,40)
Title.Text = cfg.Title or "SmartMan Hub"
Title.Font = Enum.Font.GothamBold
Title.TextSize = 20
Title.TextColor3 = Theme.Text
Title.BackgroundTransparency = 1
Title.Parent = Main

-------------------------------------------------
-- SIDEBAR
-------------------------------------------------

local Sidebar = Instance.new("Frame")
Sidebar.Size = UDim2.new(0,150,1,-40)
Sidebar.Position = UDim2.new(0,0,0,40)
Sidebar.BackgroundColor3 = Theme.Sidebar
Sidebar.Parent = Main

Instance.new("UIListLayout",Sidebar).Padding = UDim.new(0,6)

-------------------------------------------------
-- CONTENT
-------------------------------------------------

local Content = Instance.new("Frame")
Content.Size = UDim2.new(1,-150,1,-40)
Content.Position = UDim2.new(0,150,0,40)
Content.BackgroundTransparency = 1
Content.Parent = Main

-------------------------------------------------
-- DRAG WINDOW
-------------------------------------------------

local dragging = false
local dragStart
local startPos

Title.InputBegan:Connect(function(input)

if input.UserInputType == Enum.UserInputType.MouseButton1 then

dragging = true
dragStart = input.Position
startPos = Main.Position

end

end)

UIS.InputChanged:Connect(function(input)

if dragging then

local delta = input.Position - dragStart

Main.Position = startPos + UDim2.new(0,delta.X,0,delta.Y)

end

end)

UIS.InputEnded:Connect(function(input)

if input.UserInputType == Enum.UserInputType.MouseButton1 then
dragging = false
end

end)

-------------------------------------------------
-- RESIZE
-------------------------------------------------

local Resize = Instance.new("Frame")
Resize.Size = UDim2.new(0,14,0,14)
Resize.Position = UDim2.new(1,-14,1,-14)
Resize.BackgroundColor3 = Theme.Accent
Resize.Parent = Main

local resizing = false
local startSize
local startMouse

Resize.InputBegan:Connect(function(input)

if input.UserInputType == Enum.UserInputType.MouseButton1 then

resizing = true
startSize = Main.Size
startMouse = input.Position

end

end)

UIS.InputChanged:Connect(function(input)

if resizing then

local delta = input.Position - startMouse

Main.Size = UDim2.new(
0,startSize.X.Offset + delta.X,
0,startSize.Y.Offset + delta.Y
)

end

end)

UIS.InputEnded:Connect(function(input)

if input.UserInputType == Enum.UserInputType.MouseButton1 then
resizing = false
end

end)

-------------------------------------------------
-- TAB SYSTEM
-------------------------------------------------

function Window:AddTab(name)

local Tab = {}

local Button = Instance.new("TextButton")
Button.Text = name
Button.Size = UDim2.new(1,0,0,32)
Button.BackgroundColor3 = Theme.Item
Button.TextColor3 = Theme.Text
Button.Parent = Sidebar

Instance.new("UICorner",Button).CornerRadius = UDim.new(0,6)

local Page = Instance.new("Frame")
Page.Size = UDim2.new(1,0,1,0)
Page.BackgroundTransparency = 1
Page.Visible = false
Page.Parent = Content

local Layout = Instance.new("UIListLayout",Page)
Layout.Padding = UDim.new(0,8)

Button.MouseButton1Click:Connect(function()

for _,v in pairs(Content:GetChildren()) do
if v:IsA("Frame") then
v.Visible = false
end
end

Page.Visible = true

end)

-------------------------------------------------
-- LABEL
-------------------------------------------------

function Tab:AddLabel(text)

local Label = Instance.new("TextLabel")

Label.Text = text
Label.Size = UDim2.new(1,-20,0,20)
Label.Position = UDim2.new(0,10,0,0)
Label.BackgroundTransparency = 1
Label.TextColor3 = Theme.Text
Label.Font = Enum.Font.Gotham
Label.TextSize = 14
Label.Parent = Page

end

-------------------------------------------------
-- SEPARATOR
-------------------------------------------------

function Tab:AddSeparator()

local Line = Instance.new("Frame")

Line.Size = UDim2.new(1,-20,0,1)
Line.Position = UDim2.new(0,10,0,0)
Line.BackgroundColor3 = Color3.fromRGB(60,60,60)
Line.Parent = Page

end

-------------------------------------------------
-- BUTTON
-------------------------------------------------

function Tab:AddButton(text,callback)

local Btn = Instance.new("TextButton")

Btn.Text = text
Btn.Size = UDim2.new(1,-20,0,36)
Btn.Position = UDim2.new(0,10,0,0)
Btn.BackgroundColor3 = Theme.Item
Btn.TextColor3 = Theme.Text
Btn.Parent = Page

Instance.new("UICorner",Btn).CornerRadius = UDim.new(0,6)

Btn.MouseButton1Click:Connect(function()

if callback then
callback()
end

end)

end

-------------------------------------------------
-- TOGGLE
-------------------------------------------------

function Tab:AddToggle(text,callback)

local Toggle = Instance.new("TextButton")

Toggle.Text = text.." : OFF"
Toggle.Size = UDim2.new(1,-20,0,36)
Toggle.Position = UDim2.new(0,10,0,0)
Toggle.BackgroundColor3 = Theme.Item
Toggle.TextColor3 = Theme.Text
Toggle.Parent = Page

Instance.new("UICorner",Toggle).CornerRadius = UDim.new(0,6)

local state = false

Toggle.MouseButton1Click:Connect(function()

state = not state

Toggle.Text = text.." : "..(state and "ON" or "OFF")

if callback then
callback(state)
end

end)

end

-------------------------------------------------
-- TEXTBOX
-------------------------------------------------

function Tab:AddTextbox(name,callback)

local Box = Instance.new("TextBox")

Box.PlaceholderText = name
Box.Size = UDim2.new(1,-20,0,36)
Box.Position = UDim2.new(0,10,0,0)
Box.BackgroundColor3 = Theme.Item
Box.TextColor3 = Theme.Text
Box.Parent = Page

Instance.new("UICorner",Box).CornerRadius = UDim.new(0,6)

Box.FocusLost:Connect(function()

if callback then
callback(Box.Text)
end

end)

end

return Tab

end

return Window

end

return SmartMan

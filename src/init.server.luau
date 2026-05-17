local UserInputService = game:GetService('UserInputService')
local Fusion = require(script.Packages.Fusion)
local OnyxUI = require(script.Packages.OnyxUI)

local peek = Fusion.peek

local toolbar = plugin:CreateToolbar('virtualinput-test')

local button = toolbar:CreateButton('vi-test', 'do cool thing', 'rbxassetid://15384541', 'toggle ui')

local Scope = Fusion.innerScope(Fusion:scoped(), OnyxUI.Util, OnyxUI.Components)
local GuiEnabled = Scope:Value(false)
local Theme = OnyxUI.Themer.Theme:now()

local widgetInfo = DockWidgetPluginGuiInfo.new(
    Enum.InitialDockState.Right,
    false, -- Enabled by default
    false, -- Rerunnable
    500, -- Initial Width
    250, -- Initial Height
    200, -- Minimum Width
    200 -- Minimum Height
)

-- Create the Widget GUI
local widget = plugin:CreateDockWidgetPluginGuiAsync('MyPluginWidget', widgetInfo)
widget.Title = 'My Plugin GUI'

local Observer = Scope:Observer(GuiEnabled)
Observer:onBind(function()
    widget.Enabled = peek(GuiEnabled)
    button:SetActive(peek(GuiEnabled))
end)

local function sendCopyCommand()
    local virtualInput = UserInputService:CreateVirtualInput() :: any
    virtualInput:SendKey(true, Enum.KeyCode.LeftControl)
    virtualInput:SendKey(true, Enum.KeyCode.C)

    virtualInput:SendKey(false, Enum.KeyCode.LeftControl)
    virtualInput:SendKey(false, Enum.KeyCode.C)
end

local function selectAllText(textBox: TextBox)
    textBox:CaptureFocus()
    textBox.CursorPosition = #textBox.Text + 1
    textBox.SelectionStart = 1
end

local UI = Scope:Frame {
    AutomaticSize = Enum.AutomaticSize.None,
    AnchorPoint = Vector2.one * 0.5,
    Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.fromScale(1, 1),

    Padding = {
        All = Scope:UDim(0, Theme.Padding['1']),
    },

    List = {
        Padding = UDim.new(0.05, 8),
        SortOrder = Enum.SortOrder.LayoutOrder,
        VerticalAlignment = Enum.VerticalAlignment.Top,
        HorizontalAlignment = Enum.HorizontalAlignment.Center,
        FillDirection = Enum.FillDirection.Vertical,
    },
    Parent = widget,
}

local textBox = Scope:TextArea {
    AutomaticSize = Enum.AutomaticSize.Y,
    BackgroundColor3 = Theme.Colors.Base.Main,
    BackgroundTransparency = 0,
    PlaceholderText = 'type anything, basically. then click that button below.',
    -- TextEditable = false,
    Size = UDim2.fromScale(1, 0),
    Parent = UI,
} :: TextBox

local content = Scope:Value { 'rbxassetid://11295289733', 'Copy to clipboard' }

Scope:Button {
    AutomaticSize = Enum.AutomaticSize.None,
    Color = Theme.Colors.Primary.Main,
    Content = content,
    Parent = UI,
    Size = UDim2.new(1, 0, 0, 40),

    OnActivate = function()
        selectAllText(textBox)
        sendCopyCommand()
        content:set { 'rbxassetid://11295289733', 'Copied!' }
        task.wait(3)
        content:set { 'rbxassetid://11295289733', 'Copy to clipboard' }
    end,
}

button.Click:Connect(function()
    local currentState = peek(GuiEnabled)
    GuiEnabled:set(not currentState)
end)

plugin.Unloading:Connect(function()
    Scope:doCleanup()
end)

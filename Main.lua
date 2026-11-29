
-- AZUE PANEL V3 | DELTA CLIENT
-- UI + CONFIG + MACRO DEMO

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")

local player = Players.LocalPlayer
local pg = player:WaitForChild("PlayerGui")

local old = pg:FindFirstChild("AZUE_PANEL")
if old then old:Destroy() end

local BLUE = Color3.fromRGB(0,190,255)
local DARK = Color3.fromRGB(15,18,25)
local config = {}
local macro = {}
local recording = false

local gui = Instance.new("ScreenGui")
gui.Name = "AZUE_PANEL"
gui.ResetOnSpawn = false
gui.Parent = pg

local function create(class, props, parent)
    local obj = Instance.new(class)
    for k,v in pairs(props) do
        obj[k] = v
    end
    obj.Parent = parent
    return obj
end

local function round(obj, radius)
    create("UICorner", {
        CornerRadius = UDim.new(0,radius)
    },obj)
end

-- LOADING
local loading = create("Frame", {
    Size = UDim2.fromScale(1,1),
    BackgroundColor3 = Color3.fromRGB(8,10,15)
},gui)

create("TextLabel", {
    Size = UDim2.new(1,0,0,70),
    Position = UDim2.new(0,0,0.35,0),
    BackgroundTransparency = 1,
    Text = "AZUE",
    TextColor3 = BLUE,
    TextSize = 48,
    Font = Enum.Font.GothamBlack
},loading)

local barBG = create("Frame", {
    Size = UDim2.new(.55,0,0,7),
    Position = UDim2.new(.225,0,.54,0),
    BackgroundColor3 = Color3.fromRGB(40,45,55)
},loading)
round(barBG,8)

local bar = create("Frame", {
    Size = UDim2.new(0,0,1,0),
    BackgroundColor3 = BLUE
},barBG)
round(bar,8)

local percent = create("TextLabel", {
    Size = UDim2.new(1,0,0,25),
    Position = UDim2.new(0,0,.57,0),
    BackgroundTransparency = 1,
    Text = "0%",
    TextColor3 = Color3.new(1,1,1),
    TextSize = 13
},loading)

for i=1,100 do
    bar.Size = UDim2.new(i/100,0,1,0)
    percent.Text = i.."%"
    task.wait(.012)
end
loading:Destroy()

-- MAIN
local main = create("Frame", {
    Size = UDim2.new(.92,0,.72,0),
    Position = UDim2.fromScale(.5,.5),
    AnchorPoint = Vector2.new(.5,.5),
    BackgroundColor3 = DARK,
    BorderSizePixel = 0
},gui)
round(main,12)

create("UIStroke", {
    Color = BLUE,
    Thickness = 1.5
},main)

local top = create("Frame", {
    Size = UDim2.new(1,0,0,42),
    BackgroundColor3 = Color3.fromRGB(23,29,39)
},main)
round(top,10)

create("TextLabel", {
    Size = UDim2.new(1,-90,1,0),
    Position = UDim2.fromOffset(12,0),
    BackgroundTransparency = 1,
    Text = "AZUE PANEL V3",
    TextColor3 = BLUE,
    TextSize = 17,
    Font = Enum.Font.GothamBlack,
    TextXAlignment = Enum.TextXAlignment.Left
},top)

local close = create("TextButton", {
    Size = UDim2.fromOffset(32,28),
    Position = UDim2.new(1,-38,0,7),
    BackgroundColor3 = Color3.fromRGB(170,45,55),
    Text = "X",
    TextColor3 = Color3.new(1,1,1),
    Font = Enum.Font.GothamBold
},top)
round(close,6)

-- DRAG MOBILE + PC
local dragging, start, original

top.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        start = input.Position
        original = main.Position
    end
end)

UIS.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
    or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position-start
        main.Position = UDim2.new(
            original.X.Scale,original.X.Offset+delta.X,
            original.Y.Scale,original.Y.Offset+delta.Y
        )
    end
end)

UIS.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

local reopen = create("TextButton", {
    Size = UDim2.fromOffset(75,38),
    Position = UDim2.new(0,12,.5,0),
    BackgroundColor3 = Color3.fromRGB(0,130,200),
    Text = "AZUE",
    TextColor3 = Color3.new(1,1,1),
    Font = Enum.Font.GothamBlack,
    Visible = false
},gui)
round(reopen,9)

close.MouseButton1Click:Connect(function()
    main.Visible = false
    reopen.Visible = true
end)

reopen.MouseButton1Click:Connect(function()
    main.Visible = true
    reopen.Visible = false
end)

-- CONTENT
local side = create("Frame", {
    Size = UDim2.new(0,105,1,-52),
    Position = UDim2.fromOffset(7,47),
    BackgroundColor3 = Color3.fromRGB(20,25,34)
},main)
round(side,8)

local content = create("ScrollingFrame", {
    Size = UDim2.new(1,-120,1,-52),
    Position = UDim2.fromOffset(113,47),
    BackgroundColor3 = Color3.fromRGB(20,25,34),
    BorderSizePixel = 0,
    ScrollBarThickness = 3,
    CanvasSize = UDim2.new(0,0,0,500)
},main)
round(content,8)

local pages = {
    Lobby = {"Auto Join"},
    Unit = {"Auto Place Unit","Auto Upgrade Unit","Copy Unit"},
    ["Auto Play"] = {"Auto AFK Left-Right","Auto Skip Waves","Auto Speed Scale"},
    ["Auto Config"] = {"Save Config","Load Config"},
    Macros = {"Record","Playback"},
    Misc = {"Anti-Ban Info","Version"}
}

local function save()
    if not (writefile and makefolder) then return end
    pcall(function()
        if not isfolder("AZUE") then
            makefolder("AZUE")
        end
        writefile("AZUE/config.json",
            HttpService:JSONEncode(config))
    end)
end

local function loadConfig()
    if not (readfile and isfile) then return end
    pcall(function()
        if isfile("AZUE/config.json") then
            config = HttpService:JSONDecode(
                readfile("AZUE/config.json"))
        end
    end)
end

local current

local function showPage(name)
    if current then current:Destroy() end

    current = create("Frame", {
        Size = UDim2.new(1,0,0,500),
        BackgroundTransparency = 1
    },content)

    create("TextLabel", {
        Size = UDim2.new(1,-20,0,35),
        Position = UDim2.fromOffset(10,5),
        BackgroundTransparency = 1,
        Text = name,
        TextColor3 = BLUE,
        TextSize = 18,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Left
    },current)

    for i,option in ipairs(pages[name]) do
        local button = create("TextButton", {
            Size = UDim2.new(1,-20,0,35),
            Position = UDim2.fromOffset(10,45+(i-1)*43),
            BackgroundColor3 = Color3.fromRGB(40,48,60),
            TextColor3 = Color3.new(1,1,1),
            TextSize = 11,
            Font = Enum.Font.GothamBold,
            Text = option
        },current)
        round(button,7)

        if option == "Version" then
            button.Text = "AZUE V3"
        elseif option == "Anti-Ban Info" then
            button.Text = "No exploit is guaranteed undetectable"
        else
            button.MouseButton1Click:Connect(function()
                if option == "Save Config" then
                    save()
                    button.Text = "Saved!"
                elseif option == "Load Config" then
                    loadConfig()
                    button.Text = "Loaded!"
                elseif option == "Record" then
                    recording = not recording
                    if recording then macro = {} end
                    button.Text = recording and "Recording..." or "Record"
                elseif option == "Playback" then
                    for _,step in ipairs(macro) do
                        config[step.name] = step.value
                        task.wait(.2)
                    end
                else
                    config[option] = not config[option]
                    if recording then
                        table.insert(macro,{
                            name=option,
                            value=config[option]
                        })
                    end
                    button.Text = option..
                        (config[option] and " [ON]" or " [OFF]")
                    button.BackgroundColor3 = config[option]
                        and Color3.fromRGB(0,125,90)
                        or Color3.fromRGB(40,48,60)
                    save()
                end
            end)
        end
    end
end

for i,name in ipairs({
    "Lobby","Unit","Auto Play","Auto Config","Macros","Misc"
}) do
    local b = create("TextButton", {
        Size = UDim2.new(1,-10,0,33),
        Position = UDim2.fromOffset(5,5+(i-1)*39),
        BackgroundColor3 = Color3.fromRGB(35,43,55),
        Text = name,
        TextColor3 = Color3.new(1,1,1),
        TextSize = 10,
        Font = Enum.Font.GothamBold
    },side)
    round(b,7)
    b.MouseButton1Click:Connect(function()
        showPage(name)
    end)
end

showPage("Lobby")
print("AZUE PANEL V3 LOADED")

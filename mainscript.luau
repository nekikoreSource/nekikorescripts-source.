-- i have to write comments because im new to coding and i cant really find the things that does what i want
-- all the things (do not copy)
-- © 2026 nekikoreSource. All rights reserved.
local commandsrightnow = 37
local Players = game:GetService('Players')
local TextChatService = game:GetService('TextChatService')
local TeleportService = game:GetService("TeleportService")
local UIS = game:GetService('UserInputService')
local SavedPos = 0.2090209
local infjumpenabled = false
local banned1 = '\''
local infjumpenabled = false
local infjumpconnection
local Player = Players.LocalPlayer
local char = Player.Character or Player.CharacterAdded:Wait()
local Humanoid = char:WaitForChild("Humanoid")
local TextChatService = game:GetService('TextChatService')
local StarterGui = game:GetService("StarterGui")
local godmodeEnabled = false
local flyenabled = false
local RunService = game:GetService('RunService')
local noclipEnabled = false
local noclipconnection
local noclipParts = {}
local commandalias = {}
local cmds = 1
local root = (Player.Character or Player.CharacterAdded:Wait()):WaitForChild('HumanoidRootPart')
local freezeenabled = false
local freezepart
local flyenabled = false
local UserInputService = game:GetService('UserInputService')
local prefix = '/'
--needed in commands (do not copy)


local function SendNotification(title, text, dur)
    StarterGui:SetCore('SendNotification', { -- ooh setcore new!!
        Title = tostring(title),
        Text = tostring(text),
        Duration = tonumber(dur)
    })
end
status = isfile("nekis_admin/prefix/savedprefix.txt")
if status == true then
    prefix = readfile("nekis_admin/prefix/savedprefix.txt")
else
    writefile('nekis_admin/prefix/savedprefix.txt', '/')
    prefix = '/'
end
local espEnabled = false
local espConnections = {}
local commands = {}
local function makeCMD(name, alias, callback) -- make sure it isnt function(makecmd())
    SendNotification('LOADED COMMAND:', alias, 0.01)
    cmds = cmds + 1
    table.insert(commandalias, alias)
    Player.Chatted:Connect(function(chatted)
        local a = string.len(alias) + 1
        if chatted:sub(2, a) == alias then
            if chatted:sub(1, 1) == prefix then
                SendNotification('commandManager', 'used command (' ..alias ..')')
                callback(Player, chatted:sub(2))
            end
        end
    end)
end
local function makeCMDprimary(name, alias, callback)
    SendNotification('LOADED COMMAND:', alias, 0.01)
    cmds = cmds + 1
    table.insert(commandalias, alias)
    Player.Chatted:Connect(function(chatted)
    aliaslen = string.len(tostring(alias))
        if chatted:sub(1, aliaslen) == alias then
            callback(Player, chatted)
            SendNotification('commandManager', 'used command (' ..alias ..')')
        end
    end)
end
local function addName(player)
    local function OnChar(character)
        local head = character:WaitForChild('Head')
        local billboard1 = Instance.new('BillboardGui') -- billboard for NameEsp (so i dont forget ofc)
        billboard1.Name = "NT"
        billboard1.Adornee = head
        billboard1.StudsOffset = Vector3.new(0, 2, 0) -- this is studs so its not 0.2
        billboard1.Size = UDim2.fromOffset(200, 50) -- btw for anyone wondering 1 is full screen
        billboard1.AlwaysOnTop = true -- "true", "false" aren't strings.
        billboard1.Parent = head

        local label = Instance.new('TextLabel')
        label.Size = UDim2.fromScale(1, 1)
        label.Text = player.Name
        label.BackgroundTransparency = 1 -- hide background
        label.TextColor3 = Color3.fromRGB(255, 255, 255) -- white text
        label.TextStrokeColor3 = Color3.fromRGB(0, 0, 0) -- black stroke
        label.TextStrokeTransparency = 0 -- fully visible
        label.TextScaled = true -- my friend told me to do this idk what this does pls tell me
        label.Parent = billboard1
    end

    if player.Character then
        OnChar(player.Character)
    end
    table.insert(espConnections, player.CharacterAdded:Connect(OnChar))
end

-- main code (do not copy)
makeCMD('tp', 'TP', function(source, text)
    local target = text:sub(4)
    local Target = Players:FindFirstChild(target)

    if not Target or not Target.Character then
        SendNotification('error', 'player not found')
        return
    end

    local root = Player.Character:WaitForChild('HumanoidRootPart')
    local targetRoot = Target.Character:WaitForChild("HumanoidRootPart")
    root.CFrame = targetRoot.CFrame
end)
wait(0.05)
makeCMD('nameesp', 'nameesp', function(source, text)
    if espEnabled == true then
        SendNotification('error', 'you already have ESP enabled.')
    else
        espEnabled = true
        for _, player in Players:GetPlayers() do
            addName(player)
        end
        table.insert(espConnections, Players.PlayerAdded:Connect(addName))
    end
end)
wait(0.05)
makeCMD('unnameesp', 'unnameesp', function(source, text)
    if not espEnabled then
        SendNotification('error', 'you have nameESP disabled. /nameesp to turn it on.')
    else
        espEnabled = false

        for _, connection in espConnections do
            connection:Disconnect()
        end
        table.clear(espConnections)

        for _, player in Players:GetPlayers() do
            if player.Character then
                local tag = player.Character:FindFirstChild('NT', true)
                if tag then
                    tag:Destroy()
                end
            end
        end
    end
end)
wait(0.05)
makeCMD("godmode","godmode", function(source, text)
    if godmodeEnabled == true then
        SendNotification('error','godmode already enabled, you have to disable and re-enable it if you respawned.')
    else
        godmodeEnabled = true
        SendNotification('be careful!', 'this godmode does not work in most of the games, but some games it works.')
        local humanoid = Player.Character:WaitForChild("Humanoid")
        humanoid.MaxHealth = 9999999999999999999999999999999999
        humanoid.Health = 9999999999999999999999999999999999
    end
end)
wait(0.05)
makeCMD("Checkhealth", "checkhealth", function(source, text)
    local humanoid = Player.Character:WaitForChild("Humanoid")
    SendNotification('health', humanoid.Health)
end)
wait(0.05)
makeCMD("ungodmode", "ungodmode", function(source, text)
    if not godmodeEnabled then
        SendNotification('error','godmode already off')
    else
        godmodeEnabled = false
        local humanoid = Player.Character:WaitForChild("Humanoid")
        SendNotification('turned off godmode', 'godmode off')
        humanoid.MaxHealth = 100
        humanoid.Health = 100
    end
end)
wait(0.05)
makeCMD('noclip', 'noclip', function(source, text)
    if noclipEnabled then
        SendNotification('error', 'noclip already active')
    else
        SendNotification('noclip', 'noclip is now on.')
        noclipEnabled = true
        noclipconnection = RunService.Stepped:Connect(function()
            local character = Player.Character
            if character then
                for _,part in character:GetDescendants() do
                    if part:IsA('BasePart') then
                        if noclipParts[part] == nil then
                            noclipParts[part] = part.CanCollide
                        end
                        part.CanCollide = false
                    end
                end
            end
        end)
    end
end)
wait(0.05)
makeCMD('unnoclip', 'unnoclip', function(source, text)
    if noclipEnabled == false then
        SendNotification('error','noclip already off.')
    else
        noclipEnabled = false
        noclipconnection:Disconnect()
        for part, original in noclipParts do
            if part.Parent then
                part.CanCollide = original
            end
        end
        table.clear(noclipParts)
    end
end)
wait(0.05)
makeCMD('notification', 'notify', function(source, text)
    SendNotification('you said:', text:sub(8))
end)
wait(0.05)
makeCMD('reset', 'die', function(source, text)
    SendNotification('may not work', 'in some games.')
    game.Players.LocalPlayer.Character.Humanoid.Health = 0
end)
wait(0.05)
makeCMD('exit', 'quit', function(source, text)
    Player:Kick('quitted the game')
end)
wait(0.05)
makeCMD('walkspeed', 'walkspeed', function(source, text) -- this took like solid 1 hour because i didnt know how to modify walkspeed and had to search devforums :C
    local speed = tonumber(text:sub(11))
    if not speed then
        SendNotification('error', 'use /walkspeed <number>')
        return
    end
    Player.Character.Humanoid.WalkSpeed = speed
end)
wait(0.05)
makeCMD('jumppower', 'jumppower', function(source, text) -- took like solid 20 minutes of trying to fix it but i remembered dead rails blocked jumppower change..
    local power = tonumber(text:sub(11))
    if not power then
        SendNotification('error', 'use /jumppower <number>')
        return
    end
    Player.Character.Humanoid.UseJumpPower = true
    Player.Character.Humanoid.JumpPower = power
end)
wait(0.05)
makeCMD('commands', 'amountofcommands', function(source, text)
    SendNotification('commands amount right now:', cmds)
end)
wait(0.05)
makeCMD('freeze', 'freeze', function(source, text)
    if freezeenabled then
        SendNotification('freeze already on', 'frreeze already on bro')
    else
        root = Player.Character:WaitForChild('HumanoidRootPart')
        freezeenabled = true
        freezepart = Instance.new('Part')
        freezepart.Position = root.Position
        freezepart.Transparency = 1
        freezepart.CanTouch = false
        while freezeenabled == true do
            root.CFrame = freezepart.CFrame
            wait(0.01)
        end
    end
end)
wait(0.05)
makeCMD('disablefreeze', 'unfreeze', function(source, text)
    freezeenabled = false
    if freezepart then
        freezepart:Destroy()
        freezepart = nil
    end
end)
wait(0.05)
makeCMD('executelua', 'executelua', function(source, text)
    local target_script = text:sub(12)
    local ok, err = pcall(function()
        local fn, compileError = loadstring(target_script)
        if not fn then
            error(compileError)
        end
        fn()
    end)
    if not ok then
        SendNotification('error', err)
    end
end)
wait(0.05)
makeCMD('crash', 'crash', function(source, text)
    while true do
    print('crasher')
    end
end)
wait(0.05)
makeCMD('Tp2coords', 'TpUsingVector3', function(source, text)
    local coords = text:sub(16):split(' ')
    local x, y, z = tonumber(coords[1]), tonumber(coords[2]), tonumber(coords[3])
    if not (x and y and z) then
        SendNotification('error', 'use command TpUsingVector3 x y z')
        return
    end
    local tpbrick = Instance.new('Part')
    tpbrick.Position = Vector3.new(x, y, z)
    tpbrick.CanCollide = false
    Player.Character.HumanoidRootPart.CFrame = tpbrick.CFrame
    tpbrick:Destroy()
end)
local infoGui
wait(0.05)
makeCMD('infoui', 'infoui', function()
    if infoGui then
        SendNotification('error', 'ui already open')
        return
    end

    infoGui = Instance.new('ScreenGui')
    infoGui.Name = 'InfoGui'
    infoGui.ResetOnSpawn = false
    infoGui.Parent = Player:WaitForChild('PlayerGui')

    local frame = Instance.new('Frame')
    frame.Size = UDim2.fromOffset(300, 350)
    frame.Position = UDim2.fromScale(0.5, 0.5)
    frame.AnchorPoint = Vector2.new(0.5, 0.5)
    frame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
    frame.Parent = infoGui

    local title = Instance.new('TextLabel')
    title.Size = UDim2.new(1, 0, 0, 35)
    title.BackgroundTransparency = 1
    title.Text = 'Commands'
    title.TextColor3 = Color3.fromRGB(255, 255, 255)
    title.Font = Enum.Font.Code
    title.TextSize = 22
    title.Parent = frame

    local scroll = Instance.new('ScrollingFrame')
    scroll.Size = UDim2.new(1, -20, 1, -50)
    scroll.Position = UDim2.fromOffset(10, 40)
    scroll.BackgroundTransparency = 1
    scroll.ScrollBarThickness = 6
    scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
    scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
    scroll.Parent = frame

    local layout = Instance.new('UIListLayout')
    layout.Padding = UDim.new(0, 4)
    layout.Parent = scroll

    for _, alias in commandalias do
        local label = Instance.new('TextLabel')
        label.Size = UDim2.new(1, -10, 0, 24)
        label.BackgroundTransparency = 1
        label.Text = alias
        label.TextColor3 = Color3.fromRGB(255, 255, 255)
        label.TextXAlignment = Enum.TextXAlignment.Left
        label.Font = Enum.Font.Code
        label.TextSize = 18
        label.Parent = scroll
    end

    SendNotification('info ui', 'hello. close this ui by saying "/disableui" in the chat.')
end)
wait(0.05)

makeCMD('disableui', 'disableui', function()
    if infoGui then
        infoGui:Destroy()
        infoGui = nil
    else
        SendNotification('error', 'no ui is open')
    end
end)
wait(0.05)
makeCMDprimary('prefix', '!prefix', function(source, text)
    if string.len(tostring(text:sub(9, 9))) == 0 then
        SendNotification('error', 'prefix cannot be 0 letters.')
    elseif text:sub(9, 9) == " " then
        SendNotification('error', 'you cannot use those characters in a prefix.')
    else
        prefix = text:sub(9, 9)
        SendNotification('prefix', 'prefix is now:' ..prefix)
    end
end)
wait(0.05)
makeCMDprimary('saveprefix', '!saveprefix', function(source, text)
    if text:sub(13, 13) == " " then
        SendNotification('nope', 'cannot use those characters as a prefix.')
    elseif string.len(tostring(text:sub(13, 13))) == 0 then
        SendNotification('nope', 'cannot use empty as a prefix.')
    else
        writefile('nekis_admin/prefix/savedprefix.txt', text:sub(13, 13))
        SendNotification('yes', 'saved as ' ..text:sub(13, 13))
    end
end)
wait(0.05)
makeCMD('ping', 'ping', function(source, text)
    task.wait(2)
    SendNotification('pong!', 'ping: ' ..game.Players.LocalPlayer:GetNetworkPing() * 1000)
end)
wait(0.05)
makeCMD('jump', 'forcejump', function(source, text)
    local hum = Player.Character and Player.Character:FindFirstChildOfClass('Humanoid')
    if hum then
        hum:ChangeState(Enum.HumanoidStateType.Jumping)
    end
end)
wait(0.05)
makeCMD('infjump', 'infjump', function(source, text)
    if infjumpenabled then
        SendNotification('error', 'infjump already on')
        return
    end
    infjumpenabled = true
    infjumpconnection = UIS.InputBegan:Connect(function(input, IsTyping)
        if input.KeyCode == Enum.KeyCode.Space and not IsTyping then
            local hum = Player.Character and Player.Character:FindFirstChildOfClass('Humanoid')
            if hum then
                hum:ChangeState(Enum.HumanoidStateType.Jumping)
            end
        end
    end)
end)
wait(0.05)
makeCMD('disableinfjump', 'uninfjump', function(source, text)
    infjumpenabled = false
    if infjumpconnection then
        infjumpconnection:Disconnect()
        infjumpconnection = nil
    end
end)
wait(0.05)
makeCMD('SavePos', 'savepos', function(source, text)
    PosSaved = Player.Character:GetPivot()
    SendNotification('position saver', 'saved position, use loadpos to load the position you saved.')
end)
wait(0.05)
makeCMD('loadpos', 'loadpos', function(source, text)
    SendNotification('warning', 'you need to use savepos first, if you havent.')
    if not PosSaved then
        SendNotification('error', 'you do not have any position saved.')
    else
        Player.Character:PivotTo(PosSaved)
        SendNotification('teleported', 'teleported to ' ..tostring(PosSaved))
    end
end)
wait(0.05)
makeCMD('getuserid', 'getuserid', function(source, text)
    user = text:sub(11)
    SendNotification('info', 'username = ' ..user)
    userid = Players:GetUserIdFromNameAsync(tostring(user))
    setclipboard(userid)
    SendNotification('userid', user .."'s userid is the following: " ..userid .." and is copied in your clipboard.")
end)
wait(0.05)
makeCMD('discord', 'linkcommunityserver', function(source, text)
    setclipboard('https://discord.gg/3yMRZjHVBg')
    SendNotification('discord', 'discord server link copied!')
end)
wait(0.05)
makeCMD('devs', 'scriptdev', function(source, text)
    SendNotification('devs', 'current dev is me and me only. join the community server if you want to help in developing this script!')
end)
wait(0.05)
-- from here, is V8.0, 4 new commands.
makeCMD('joingameid', 'joingameid', function(source, text)
    local gameid = text:sub(12)
    TeleportService:Teleport(gameid)
end)
wait(0.05)
makeCMD('rejoin', 'rejoin', function(source, text)
    local JID = game.JobId
    local PID = game.PlaceId
    TeleportService:TeleportToPlaceInstance(PID, JID, Player)
end)
wait(0.05)
makeCMD('day', 'day', function(source, text)
    game.Lighting.ClockTime = 12
end)
wait(0.05)
makeCMD('night', 'night', function(source, text)
    game.Lighting.ClockTime = 0
end)
--from here, is V9.1. 4 new commands.
makeCMD('print', 'print', function(source, text)
    print(text:sub(7))
end)
makeCMD('clientDMG', 'damage', function(source, text)
    local amount = tonumber(text:sub(8))
    if not amount then
        SendNotification('error', 'use damage <number>')
        return
    end
    Player.Character.Humanoid.Health = Player.Character.Humanoid.Health - amount
    SendNotification('damaged', 'damage is on client-side, others might not see if the game has anticheat.')
end)
local flyBody
local flyConnection
local function stopFly()
    flyenabled = false
    if flyConnection then
        flyConnection:Disconnect()
        flyConnection = nil
    end
    if flyBody then
        flyBody:Destroy()
        flyBody = nil
    end
    local hum = Player.Character and Player.Character:FindFirstChildOfClass('Humanoid')
    if hum then
        hum.PlatformStand = false
    end
end
makeCMD('fly', 'fly', function(source, text)
    if flyenabled then
        SendNotification('already enabled', 'already enabled.')
        return
    end

    local character = Player.Character
    local root = character and character:FindFirstChild('HumanoidRootPart')
    local hum = character and character:FindFirstChildOfClass('Humanoid')
    if not root or not hum then
        SendNotification('error', 'character not loaded')
        return
    end

    local FlySpeed = tonumber(text:sub(5)) or 50
    flyenabled = true

    flyBody = Instance.new('BodyVelocity')
    flyBody.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
    flyBody.Velocity = Vector3.zero
    flyBody.Parent = root

    hum.PlatformStand = true

    flyConnection = RunService.Heartbeat:Connect(function()
        if not flyenabled or not root.Parent then
            stopFly()
            return
        end

        local cam = workspace.CurrentCamera
        local FlyD = Vector3.zero

        if not UIS:GetFocusedTextBox() then
            if UIS:IsKeyDown(Enum.KeyCode.W) then
                FlyD += cam.CFrame.LookVector
            end
            if UIS:IsKeyDown(Enum.KeyCode.S) then
                FlyD -= cam.CFrame.LookVector
            end
            if UIS:IsKeyDown(Enum.KeyCode.D) then
                FlyD += cam.CFrame.RightVector
            end
            if UIS:IsKeyDown(Enum.KeyCode.A) then
                FlyD -= cam.CFrame.RightVector
            end
            if UIS:IsKeyDown(Enum.KeyCode.E) then
                FlyD += cam.CFrame.UpVector
            end
            if UIS:IsKeyDown(Enum.KeyCode.Q) then
                FlyD -= cam.CFrame.UpVector
            end
        end

        if FlyD.Magnitude > 0 then
            FlyD = FlyD.Unit
        end

        flyBody.Velocity = FlyD * FlySpeed
    end)
end)
makeCMD('disablefly', 'unfly', function(source, text)
    if not flyenabled then
        SendNotification('error', 'fly is not on')
        return
    end
    stopFly()
end)
SendNotification('script loader..', 'waiting for the script loading to finish just in case..')
wait(0.5)

local waitconnection
waitconnection = RunService.Heartbeat:Connect(function(dt)
    if cmds == 41 then -- UPDATEEE
        waitconnection:Disconnect()
    else
        SendNotification('command did not fully load', 'waiting for the script to fully load..')
        wait(1)
    end
end)
SendNotification('nekiko4', "neki's admin v10.4 loaded! your prefix: "..prefix)
SendNotification('nekiko4', 'thanks for using my script! still WIP.')
SendNotification('nekiko4', 'according to /amountofcommands, i made ' ..cmds .." commands!")

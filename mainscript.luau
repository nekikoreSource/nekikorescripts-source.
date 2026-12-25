-- copyright 2026. nekikoreSource All rights reserved
local Players = game:GetService('Players')
local TeleportService = game:GetService('TeleportService')
local UIS = game:GetService('UserInputService')
local RunService = game:GetService('RunService')
local TextChatService = game:GetService('TextChatService')

local Player = Players.LocalPlayer

local prefix = '/'
local cmds = 0
local commands = {}
local primaryCommands = {}
local commandalias = {}

local godmodeEnabled = false
local flyenabled = false
local noclipEnabled = false
local freezeenabled = false
local infjumpenabled = false
local espEnabled = false
local nocollideEnabled = false

local noclipconnection
local noclipParts = {}
local infjumpconnection
local espConnections = {}
local flyBody
local flyConnection
local infoGui
local PosSaved
local nocollideConnection
local nocollideParts = {}

local notifications = loadstring(game:HttpGet('https://scriptblox.com/raw/Universal-Script-simple-notifications-243967'))()

local red = {170, 40, 40}
local green = {40, 140, 60}
local yellow = {180, 140, 0}

local titleColors = {
    ['error'] = red,
    ['nope'] = red,
    ['already enabled'] = red,
    ['freeze already on'] = red,
    ['LOADED COMMAND:'] = green,
    ['noclip'] = green,
    ['antifling'] = green,
    ['nocollision'] = green,
    ['collision'] = green,
    ['turned off godmode'] = green,
    ['position saver'] = green,
    ['teleported'] = green,
    ['prefix'] = green,
    ['yes'] = green,
    ['userid'] = green,
    ['discord'] = green,
}

local function SendNotification(title, text, dur)
    local color = titleColors[title] or yellow
    task.spawn(notifications.SendNotification, 0.3, color[1], color[2], color[3], dur or 5, tostring(text), tostring(title))
end

pcall(function()
    if not isfolder('nekis_admin') then
        makefolder('nekis_admin')
    end
    if not isfolder('nekis_admin/prefix') then
        makefolder('nekis_admin/prefix')
    end
    if isfile('nekis_admin/prefix/savedprefix.txt') then
        local saved = readfile('nekis_admin/prefix/savedprefix.txt')
        if #saved > 0 then
            prefix = saved:sub(1, 1)
        end
    else
        writefile('nekis_admin/prefix/savedprefix.txt', '/')
    end
end)

local function makeCMD(name, alias, callback)
    SendNotification('LOADED COMMAND:', alias, 0.01)
    cmds = cmds + 1
    table.insert(commandalias, alias)
    commands[alias:lower()] = callback
    task.wait(0.05)
end

local function makeCMDprimary(name, alias, callback)
    SendNotification('LOADED COMMAND:', alias, 0.01)
    cmds = cmds + 1
    table.insert(commandalias, alias)
    primaryCommands[alias:lower()] = callback
    task.wait(0.05)
end

local function runCommand(text)
    local firstWord = text:match('^%S+')
    if not firstWord then
        return
    end

    local primary = primaryCommands[firstWord:lower()]
    if primary then
        SendNotification('commandManager', 'used command (' .. firstWord .. ')')
        task.spawn(primary, Player, text)
        return
    end

    if text:sub(1, 1) ~= prefix then
        return
    end

    local alias = firstWord:sub(2):lower()
    local callback = commands[alias]
    if callback then
        SendNotification('commandManager', 'used command (' .. alias .. ')')
        task.spawn(callback, Player, text:sub(2))
    end
end

local lastChatText = ''
local lastChatTime = 0
local function handleChat(text)
    local now = os.clock()
    if text == lastChatText and now - lastChatTime < 0.5 then
        return
    end
    lastChatText = text
    lastChatTime = now
    runCommand(text)
end

local function addName(player)
    local function OnChar(character)
        local head = character:WaitForChild('Head')
        local billboard1 = Instance.new('BillboardGui')
        billboard1.Name = 'NT'
        billboard1.Adornee = head
        billboard1.StudsOffset = Vector3.new(0, 2, 0)
        billboard1.Size = UDim2.fromOffset(200, 50)
        billboard1.AlwaysOnTop = true
        billboard1.Parent = head

        local label = Instance.new('TextLabel')
        label.Size = UDim2.fromScale(1, 1)
        label.Text = player.Name
        label.BackgroundTransparency = 1
        label.TextColor3 = Color3.fromRGB(255, 255, 255)
        label.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
        label.TextStrokeTransparency = 0
        label.TextScaled = true
        label.Parent = billboard1
    end

    if player.Character then
        task.spawn(OnChar, player.Character)
    end
    table.insert(espConnections, player.CharacterAdded:Connect(OnChar))
end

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

local function startNoCollide()
    if nocollideEnabled then
        return false
    end
    nocollideEnabled = true
    nocollideConnection = RunService.Stepped:Connect(function()
        for _, other in Players:GetPlayers() do
            if other ~= Player and other.Character then
                for _, part in other.Character:GetDescendants() do
                    if part:IsA('BasePart') then
                        if nocollideParts[part] == nil then
                            nocollideParts[part] = part.CanCollide
                        end
                        part.CanCollide = false
                    end
                end
            end
        end
    end)
    return true
end

local function stopNoCollide()
    if not nocollideEnabled then
        return false
    end
    nocollideEnabled = false
    if nocollideConnection then
        nocollideConnection:Disconnect()
        nocollideConnection = nil
    end
    for part, original in nocollideParts do
        if part.Parent then
            part.CanCollide = original
        end
    end
    table.clear(nocollideParts)
    return true
end

makeCMD('tp', 'TP', function(source, text)
    local Target = Players:FindFirstChild(text:sub(4))

    if not Target or not Target.Character then
        SendNotification('error', 'player not found')
        return
    end

    local root = Player.Character and Player.Character:FindFirstChild('HumanoidRootPart')
    local targetRoot = Target.Character:FindFirstChild('HumanoidRootPart')
    if not root or not targetRoot then
        SendNotification('error', 'character not loaded')
        return
    end
    root.CFrame = targetRoot.CFrame
end)

makeCMD('nameesp', 'nameesp', function(source, text)
    if espEnabled then
        SendNotification('error', 'you already have ESP enabled.')
        return
    end
    espEnabled = true
    for _, player in Players:GetPlayers() do
        addName(player)
    end
    table.insert(espConnections, Players.PlayerAdded:Connect(addName))
end)

makeCMD('unnameesp', 'unnameesp', function(source, text)
    if not espEnabled then
        SendNotification('error', 'you have nameESP disabled. /nameesp to turn it on.')
        return
    end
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
end)

makeCMD('godmode', 'godmode', function(source, text)
    if godmodeEnabled then
        SendNotification('error', 'godmode already enabled, you have to disable and re-enable it if you respawned.')
        return
    end
    godmodeEnabled = true
    SendNotification('be careful!', 'this godmode does not work in most of the games, but some games it works.')
    local humanoid = Player.Character:WaitForChild('Humanoid')
    humanoid.MaxHealth = 9999999999999999999999999999999999
    humanoid.Health = 9999999999999999999999999999999999
end)

makeCMD('Checkhealth', 'checkhealth', function(source, text)
    local humanoid = Player.Character:WaitForChild('Humanoid')
    SendNotification('health', humanoid.Health)
end)

makeCMD('ungodmode', 'ungodmode', function(source, text)
    if not godmodeEnabled then
        SendNotification('error', 'godmode already off')
        return
    end
    godmodeEnabled = false
    local humanoid = Player.Character:WaitForChild('Humanoid')
    SendNotification('turned off godmode', 'godmode off')
    humanoid.MaxHealth = 100
    humanoid.Health = 100
end)

makeCMD('noclip', 'noclip', function(source, text)
    if noclipEnabled then
        SendNotification('error', 'noclip already active')
        return
    end
    SendNotification('noclip', 'noclip is now on.')
    noclipEnabled = true
    noclipconnection = RunService.Stepped:Connect(function()
        local character = Player.Character
        if character then
            for _, part in character:GetDescendants() do
                if part:IsA('BasePart') then
                    if noclipParts[part] == nil then
                        noclipParts[part] = part.CanCollide
                    end
                    part.CanCollide = false
                end
            end
        end
    end)
end)

makeCMD('unnoclip', 'unnoclip', function(source, text)
    if not noclipEnabled then
        SendNotification('error', 'noclip already off.')
        return
    end
    noclipEnabled = false
    if noclipconnection then
        noclipconnection:Disconnect()
        noclipconnection = nil
    end
    for part, original in noclipParts do
        if part.Parent then
            part.CanCollide = original
        end
    end
    table.clear(noclipParts)
end)

makeCMD('notification', 'notify', function(source, text)
    SendNotification('you said:', text:sub(8))
end)

makeCMD('reset', 'die', function(source, text)
    SendNotification('may not work', 'in some games.')
    local hum = Player.Character and Player.Character:FindFirstChildOfClass('Humanoid')
    if hum then
        hum.Health = 0
    end
end)

makeCMD('exit', 'quit', function(source, text)
    Player:Kick('quitted the game')
end)

makeCMD('walkspeed', 'walkspeed', function(source, text)
    local speed = tonumber(text:sub(11))
    local hum = Player.Character and Player.Character:FindFirstChildOfClass('Humanoid')
    if not speed or not hum then
        SendNotification('error', 'use /walkspeed <number> while alive')
        return
    end
    hum.WalkSpeed = speed
end)

makeCMD('jumppower', 'jumppower', function(source, text)
    local power = tonumber(text:sub(11))
    local hum = Player.Character and Player.Character:FindFirstChildOfClass('Humanoid')
    if not power or not hum then
        SendNotification('error', 'use /jumppower <number> while alive')
        return
    end
    hum.UseJumpPower = true
    hum.JumpPower = power
end)

makeCMD('commands', 'amountofcommands', function(source, text)
    SendNotification('commands amount right now:', cmds)
end)

makeCMD('freeze', 'freeze', function(source, text)
    if freezeenabled then
        SendNotification('freeze already on', 'freeze already on bro')
        return
    end
    local root = Player.Character and Player.Character:FindFirstChild('HumanoidRootPart')
    if not root then
        SendNotification('error', 'character not loaded')
        return
    end
    freezeenabled = true
    local frozenCFrame = root.CFrame
    while freezeenabled do
        if not root.Parent then
            freezeenabled = false
            break
        end
        root.CFrame = frozenCFrame
        task.wait(0.01)
    end
end)

makeCMD('disablefreeze', 'unfreeze', function(source, text)
    freezeenabled = false
end)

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

makeCMD('crash', 'crash', function(source, text)
    while true do
        print('crasher')
    end
end)

makeCMD('Tp2coords', 'TpUsingVector3', function(source, text)
    local coords = text:sub(16):split(' ')
    local x, y, z = tonumber(coords[1]), tonumber(coords[2]), tonumber(coords[3])
    if not (x and y and z) then
        SendNotification('error', 'use command TpUsingVector3 x y z')
        return
    end
    if Player.Character then
        Player.Character:PivotTo(CFrame.new(x, y, z))
    end
end)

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

    SendNotification('info ui', 'hello. close this ui by saying "' .. prefix .. 'disableui" in the chat.')
end)

makeCMD('disableui', 'disableui', function()
    if infoGui then
        infoGui:Destroy()
        infoGui = nil
    else
        SendNotification('error', 'no ui is open')
    end
end)

makeCMDprimary('prefix', '!prefix', function(source, text)
    local char = text:sub(9, 9)
    if char == '' then
        SendNotification('error', 'prefix cannot be 0 letters.')
    elseif char == ' ' then
        SendNotification('error', 'you cannot use those characters in a prefix.')
    else
        prefix = char
        SendNotification('prefix', 'prefix is now: ' .. prefix)
    end
end)

makeCMDprimary('saveprefix', '!saveprefix', function(source, text)
    local char = text:sub(13, 13)
    if char == '' then
        SendNotification('nope', 'cannot use empty as a prefix.')
    elseif char == ' ' then
        SendNotification('nope', 'cannot use those characters as a prefix.')
    else
        local ok = pcall(writefile, 'nekis_admin/prefix/savedprefix.txt', char)
        if ok then
            SendNotification('yes', 'saved as ' .. char)
        else
            SendNotification('error', 'could not save the prefix.')
        end
    end
end)

makeCMD('ping', 'ping', function(source, text)
    task.wait(2)
    SendNotification('pong!', 'ping: ' .. math.floor(Player:GetNetworkPing() * 1000) .. ' ms')
end)

makeCMD('jump', 'forcejump', function(source, text)
    local hum = Player.Character and Player.Character:FindFirstChildOfClass('Humanoid')
    if hum then
        hum:ChangeState(Enum.HumanoidStateType.Jumping)
    end
end)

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

makeCMD('disableinfjump', 'uninfjump', function(source, text)
    infjumpenabled = false
    if infjumpconnection then
        infjumpconnection:Disconnect()
        infjumpconnection = nil
    end
end)

makeCMD('SavePos', 'savepos', function(source, text)
    if not Player.Character then
        SendNotification('error', 'character not loaded')
        return
    end
    PosSaved = Player.Character:GetPivot()
    SendNotification('position saver', 'saved position, use loadpos to load the position you saved.')
end)

makeCMD('loadpos', 'loadpos', function(source, text)
    if not PosSaved or not Player.Character then
        SendNotification('error', 'no saved position, or character not loaded.')
        return
    end
    Player.Character:PivotTo(PosSaved)
    SendNotification('teleported', 'teleported to ' .. tostring(PosSaved.Position))
end)

makeCMD('getuserid', 'getuserid', function(source, text)
    local user = text:sub(11)
    SendNotification('info', 'username = ' .. user)
    local ok, userid = pcall(function()
        return Players:GetUserIdFromNameAsync(user)
    end)
    if not ok then
        SendNotification('error', 'user not found')
        return
    end
    pcall(setclipboard, tostring(userid))
    SendNotification('userid', user .. "'s userid is the following: " .. userid .. ' and is copied in your clipboard.')
end)

makeCMD('discord', 'linkcommunityserver', function(source, text)
    pcall(setclipboard, 'https://discord.gg/3yMRZjHVBg')
    SendNotification('discord', 'discord server link copied!')
end)

makeCMD('devs', 'scriptdev', function(source, text)
    SendNotification('devs', 'current dev is me and me only. join the community server if you want to help in developing this script!')
end)

makeCMD('joingameid', 'joingameid', function(source, text)
    local gameid = tonumber(text:sub(12))
    if not gameid then
        SendNotification('error', 'use joingameid <number>')
        return
    end
    TeleportService:Teleport(gameid)
end)

makeCMD('rejoin', 'rejoin', function(source, text)
    TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, Player)
end)

makeCMD('day', 'day', function(source, text)
    game.Lighting.ClockTime = 12
end)

makeCMD('night', 'night', function(source, text)
    game.Lighting.ClockTime = 0
end)

makeCMD('print', 'print', function(source, text)
    print(text:sub(7))
end)

makeCMD('clientDMG', 'damage', function(source, text)
    local amount = tonumber(text:sub(8))
    local hum = Player.Character and Player.Character:FindFirstChildOfClass('Humanoid')
    if not amount or not hum then
        SendNotification('error', 'use damage <number> while alive')
        return
    end
    hum.Health = hum.Health - amount
    SendNotification('damaged', 'damage is on client-side, others might not see if the game has anticheat.')
end)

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

makeCMD('antifling', 'antifling', function(source, text)
    if startNoCollide() then
        SendNotification('antifling', 'antifling is now on.')
    else
        SendNotification('error', 'antifling already on')
    end
end)

makeCMD('nocollisionothers', 'nocollisionothers', function(source, text)
    if startNoCollide() then
        SendNotification('nocollision', 'other players no longer collide with you.')
    else
        SendNotification('error', 'already on')
    end
end)

makeCMD('unantifling', 'unantifling', function(source, text)
    if stopNoCollide() then
        SendNotification('antifling', 'antifling is now off.')
    else
        SendNotification('error', 'antifling already off')
    end
end)

makeCMD('collisionothers', 'collisionothers', function(source, text)
    if stopNoCollide() then
        SendNotification('collision', 'other players collide with you again.')
    else
        SendNotification('error', 'already off')
    end
end)

Player.CharacterAdded:Connect(function()
    godmodeEnabled = false
end)

Player.Chatted:Connect(handleChat)

TextChatService.MessageReceived:Connect(function(message)
    local source = message.TextSource
    if source and source.UserId == Player.UserId then
        handleChat(message.Text)
    end
end)

local cmdbar2S = Instance.new('ScreenGui')
cmdbar2S.Name = 'CmdBar'
cmdbar2S.ResetOnSpawn = false
cmdbar2S.Parent = Player:WaitForChild('PlayerGui')

local cmdbar2Frame = Instance.new('Frame')
cmdbar2Frame.AnchorPoint = Vector2.new(0.5, 1)
cmdbar2Frame.Position = UDim2.new(0.5, 0, 1, -20)
cmdbar2Frame.Size = UDim2.fromOffset(400, 40)
cmdbar2Frame.BorderColor3 = Color3.fromRGB(255, 0, 0)
cmdbar2Frame.BackgroundColor3 = Color3.fromRGB(100, 100, 100)
cmdbar2Frame.BackgroundTransparency = 0.5
cmdbar2Frame.Parent = cmdbar2S

local cmdbox = Instance.new('TextBox')
cmdbox.Size = UDim2.fromScale(1, 1)
cmdbox.BackgroundTransparency = 1
cmdbox.TextColor3 = Color3.fromRGB(255, 0, 0)
cmdbox.PlaceholderText = 'type a command (example: (prefix here)fly)'
cmdbox.Text = ''
cmdbox.ClearTextOnFocus = false
cmdbox.Parent = cmdbar2Frame

cmdbox.FocusLost:Connect(function(enterPressed)
    if not enterPressed then
        return
    end
    local text = cmdbox.Text
    cmdbox.Text = ''
    runCommand(text)
end)
SendNotification('nekiko4', "neki's admin v11.0 loaded! your prefix: " .. prefix)
SendNotification('nekiko4', 'thanks for using my script! still WIP.')
SendNotification('nekiko4', 'according to /amountofcommands, i made ' .. cmds .. ' commands!')

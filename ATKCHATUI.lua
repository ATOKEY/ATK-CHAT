
--==================================================
-- ATK CHAT | COMPLETE UI
-- PUBLIC CHAT + SETTINGS + DEVELOPERS
--==================================================

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local ContentProvider = game:GetService("ContentProvider")

local player = Players.LocalPlayer
local guiParent = player:WaitForChild("PlayerGui")

local remotes = ReplicatedStorage:WaitForChild("ATKChatRemotes")
local SendMessage = remotes:WaitForChild("SendMessage")
local ReceiveMessage = remotes:WaitForChild("ReceiveMessage")
local SetNickname = remotes:WaitForChild("SetNickname")
local GetHistory = remotes:WaitForChild("GetHistory")

local old = guiParent:FindFirstChild("ATKCHATUI")
if old then old:Destroy() end

-- COLORS
local BG = Color3.fromRGB(9, 11, 17)
local PANEL = Color3.fromRGB(17, 22, 32)
local CARD = Color3.fromRGB(25, 32, 45)
local WHITE = Color3.fromRGB(245, 248, 255)
local MUTED = Color3.fromRGB(145, 158, 180)
local ACCENT = Color3.fromRGB(35, 145, 255)

local Themes = {
	{"أزرق", Color3.fromRGB(35,145,255)},
	{"بنفسجي", Color3.fromRGB(155,85,255)},
	{"أحمر", Color3.fromRGB(245,65,80)},
	{"أخضر", Color3.fromRGB(35,200,130)}
}

-- UI HELPERS
local function make(class, parent, props)
	local obj = Instance.new(class)

	for k, v in pairs(props) do
		obj[k] = v
	end

	obj.Parent = parent
	return obj
end

local function round(obj, radius)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius or 10)
	c.Parent = obj
end

local function outline(obj)
	local s = Instance.new("UIStroke")
	s.Color = ACCENT
	s.Thickness = 1.5
	s.Parent = obj
	return s
end

-- SCREEN GUI
local gui = make("ScreenGui", guiParent, {
	Name = "ATKCHATUI",
	ResetOnSpawn = false,
	IgnoreGuiInset = true
})

-- OPEN BUTTON
local open = make("ImageButton", gui, {
	Name = "ATK_OPEN",
	Size = UDim2.fromOffset(66,66),
	Position = UDim2.new(0,22,0.5,-33),
	BackgroundColor3 = PANEL,
	Image = "rbxassetid://135845974296096",
	ScaleType = Enum.ScaleType.Fit,
	ImageTransparency = 0,
	AutoButtonColor = true,
	ZIndex = 5
})

round(open,15)
outline(open)

local fallback = make("TextLabel", open, {
	Name = "FallbackText",
	Size = UDim2.fromScale(1,1),
	BackgroundColor3 = PANEL,
	BackgroundTransparency = 0.1,
	Text = "ATK\nCHAT",
	TextColor3 = WHITE,
	Font = Enum.Font.GothamBlack,
	TextSize = 14,
	TextWrapped = true,
	ZIndex = 6
})

round(fallback,15)

task.spawn(function()
	pcall(function()
		ContentProvider:PreloadAsync({open})
	end)

	if open.IsLoaded then
		fallback.Visible = false
	end
end)

-- MAIN WINDOW
local main = make("Frame", gui, {
	Name = "Main",
	Size = UDim2.fromOffset(850,520),
	Position = UDim2.new(0.5,-425,0.5,-260),
	BackgroundColor3 = BG,
	Visible = false,
	ClipsDescendants = true
})

round(main,18)

local mainStroke = outline(main)
mainStroke.Thickness = 2

-- HEADER
local header = make("Frame", main, {
	Size = UDim2.new(1,0,0,65),
	BackgroundColor3 = PANEL
})

round(header,16)

make("TextLabel", header, {
	Position = UDim2.fromOffset(20,6),
	Size = UDim2.fromOffset(260,32),
	BackgroundTransparency = 1,
	Text = "ATK CHAT",
	TextColor3 = ACCENT,
	Font = Enum.Font.GothamBlack,
	TextSize = 25,
	TextXAlignment = Enum.TextXAlignment.Left
})

make("TextLabel", header, {
	Position = UDim2.fromOffset(22,36),
	Size = UDim2.fromOffset(250,18),
	BackgroundTransparency = 1,
	Text = "PUBLIC CHAT",
	TextColor3 = MUTED,
	Font = Enum.Font.Gotham,
	TextSize = 10,
	TextXAlignment = Enum.TextXAlignment.Left
})

local function headerButton(text, x, color)
	local b = make("TextButton", header, {
		Position = UDim2.new(1,x,0,13),
		Size = UDim2.fromOffset(38,38),
		BackgroundColor3 = color,
		Text = text,
		TextColor3 = WHITE,
		Font = Enum.Font.GothamBold,
		TextSize = 18
	})

	round(b,9)
	return b
end

local close = headerButton("X",-50,Color3.fromRGB(85,35,45))
local minimize = headerButton("—",-96,CARD)

-- SIDEBAR
local sidebar = make("Frame", main, {
	Position = UDim2.fromOffset(12,77),
	Size = UDim2.fromOffset(180,430),
	BackgroundColor3 = PANEL
})

round(sidebar,13)

make("TextLabel", sidebar, {
	Position = UDim2.fromOffset(10,12),
	Size = UDim2.new(1,-20,0,30),
	BackgroundTransparency = 1,
	Text = "القائمة",
	TextColor3 = MUTED,
	Font = Enum.Font.GothamBold,
	TextSize = 15,
	TextXAlignment = Enum.TextXAlignment.Right
})

local function nav(text,y)
	local b = make("TextButton", sidebar, {
		Position = UDim2.fromOffset(10,y),
		Size = UDim2.new(1,-20,0,48),
		BackgroundColor3 = CARD,
		Text = text,
		TextColor3 = WHITE,
		Font = Enum.Font.GothamBold,
		TextSize = 14
	})

	round(b,10)
	return b
end

local chatNav = nav("💬  الشات العام",60)
local settingsNav = nav("⚙  الإعدادات",116)
local developersNav = nav("👑  المطورون",172)

-- CONTENT
local content = make("Frame", main, {
	Position = UDim2.fromOffset(204,77),
	Size = UDim2.fromOffset(634,430),
	BackgroundTransparency = 1
})

local chatPage = make("Frame",content,{
	Size=UDim2.fromScale(1,1),
	BackgroundTransparency=1
})

local settingsPage = make("Frame",content,{
	Size=UDim2.fromScale(1,1),
	BackgroundTransparency=1,
	Visible=false
})

local developersPage = make("Frame",content,{
	Size=UDim2.fromScale(1,1),
	BackgroundTransparency=1,
	Visible=false
})

-- CHAT PAGE
make("TextLabel",chatPage,{
	Size=UDim2.new(1,0,0,35),
	BackgroundTransparency=1,
	Text="الشات العام",
	TextColor3=WHITE,
	Font=Enum.Font.GothamBold,
	TextSize=20,
	TextXAlignment=Enum.TextXAlignment.Right
})

local messages = make("ScrollingFrame",chatPage,{
	Position=UDim2.fromOffset(0,42),
	Size=UDim2.new(1,0,1,-112),
	BackgroundColor3=PANEL,
	BorderSizePixel=0,
	ScrollBarThickness=4,
	ScrollBarImageColor3=ACCENT,
	CanvasSize=UDim2.new(),
	AutomaticCanvasSize=Enum.AutomaticSize.Y
})

round(messages,12)

local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0,8)
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Parent = messages

local pad = Instance.new("UIPadding")
pad.PaddingTop = UDim.new(0,10)
pad.PaddingBottom = UDim.new(0,10)
pad.PaddingLeft = UDim.new(0,10)
pad.PaddingRight = UDim.new(0,10)
pad.Parent = messages

local input = make("TextBox",chatPage,{
	Position=UDim2.new(0,0,1,-58),
	Size=UDim2.new(1,-174,0,48),
	BackgroundColor3=CARD,
	PlaceholderText="اكتب رسالتك هنا...",
	PlaceholderColor3=MUTED,
	Text="",
	TextColor3=WHITE,
	Font=Enum.Font.Gotham,
	TextSize=14,
	ClearTextOnFocus=false
})

round(input,10)

local send = make("TextButton",chatPage,{
	Position=UDim2.new(1,-166,1,-58),
	Size=UDim2.fromOffset(78,48),
	BackgroundColor3=ACCENT,
	Text="إرسال",
	TextColor3=WHITE,
	Font=Enum.Font.GothamBold,
	TextSize=13
})

round(send,10)

local spam = make("TextButton",chatPage,{
	Position=UDim2.new(1,-80,1,-58),
	Size=UDim2.fromOffset(80,48),
	BackgroundColor3=Color3.fromRGB(190,45,60),
	Text="SPAM: OFF",
	TextColor3=WHITE,
	Font=Enum.Font.GothamBlack,
	TextSize=11
})

round(spam,10)
outline(spam)

-- SETTINGS PAGE
make("TextLabel",settingsPage,{
	Size=UDim2.new(1,0,0,35),
	BackgroundTransparency=1,
	Text="الإعدادات",
	TextColor3=WHITE,
	Font=Enum.Font.GothamBold,
	TextSize=21,
	TextXAlignment=Enum.TextXAlignment.Right
})

make("TextLabel",settingsPage,{
	Position=UDim2.fromOffset(0,55),
	Size=UDim2.new(1,0,0,25),
	BackgroundTransparency=1,
	Text="تغيير الاسم المستعار",
	TextColor3=WHITE,
	Font=Enum.Font.GothamBold,
	TextSize=14,
	TextXAlignment=Enum.TextXAlignment.Right
})

local nickname = make("TextBox",settingsPage,{
	Position=UDim2.fromOffset(0,88),
	Size=UDim2.new(1,-120,0,45),
	BackgroundColor3=CARD,
	PlaceholderText="اكتب اسمك الجديد",
	PlaceholderColor3=MUTED,
	Text="",
	TextColor3=WHITE,
	Font=Enum.Font.Gotham,
	TextSize=14,
	ClearTextOnFocus=false
})

round(nickname,10)

local save = make("TextButton",settingsPage,{
	Position=UDim2.new(1,-110,0,88),
	Size=UDim2.fromOffset(110,45),
	BackgroundColor3=ACCENT,
	Text="حفظ الاسم",
	TextColor3=WHITE,
	Font=Enum.Font.GothamBold,
	TextSize=13
})

round(save,10)

make("TextLabel",settingsPage,{
	Position=UDim2.fromOffset(0,165),
	Size=UDim2.new(1,0,0,28),
	BackgroundTransparency=1,
	Text="اختيار لون الواجهة",
	TextColor3=WHITE,
	Font=Enum.Font.GothamBold,
	TextSize=14,
	TextXAlignment=Enum.TextXAlignment.Right
})

-- DEVELOPERS PAGE
make("TextLabel",developersPage,{
	Size=UDim2.new(1,0,0,35),
	BackgroundTransparency=1,
	Text="المطورون",
	TextColor3=WHITE,
	Font=Enum.Font.GothamBold,
	TextSize=21,
	TextXAlignment=Enum.TextXAlignment.Right
})

make("TextLabel",developersPage,{
	Position=UDim2.fromOffset(0,35),
	Size=UDim2.new(1,0,0,24),
	BackgroundTransparency=1,
	Text="حسابات فريق ATK CHAT",
	TextColor3=MUTED,
	Font=Enum.Font.Gotham,
	TextSize=12,
	TextXAlignment=Enum.TextXAlignment.Right
})

-- DEVELOPER CARD WITH ROBLOX AVATAR
local developerCards = {}

local function developerCard(y, title, robloxName, tiktokName, instagramName)
	local card = make("Frame", developersPage, {
		Position = UDim2.fromOffset(0, y),
		Size = UDim2.new(1, 0, 0, 145),
		BackgroundColor3 = PANEL
	})

	round(card,13)

	local cardStroke = outline(card)
	cardStroke.Thickness = 1.5

	table.insert(developerCards, card)

	-- AVATAR
	local avatar = make("ImageLabel", card, {
		Position = UDim2.new(1,-88,0,12),
		Size = UDim2.fromOffset(76,76),
		BackgroundColor3 = CARD,
		Image = "",
		ScaleType = Enum.ScaleType.Crop
	})

	round(avatar,12)
	outline(avatar)

	-- LOAD ROBLOX PROFILE IMAGE
	task.spawn(function()
		local success, userId = pcall(function()
			return Players:GetUserIdFromNameAsync(robloxName)
		end)

		if not success or not userId then
			warn("Could not find Roblox user:", robloxName)
			return
		end

		local imageSuccess, imageUrl = pcall(function()
			return Players:GetUserThumbnailAsync(
				userId,
				Enum.ThumbnailType.HeadShot,
				Enum.ThumbnailSize.Size420x420
			)
		end)

		if imageSuccess and avatar.Parent then
			avatar.Image = imageUrl
		else
			warn("Could not load avatar:", robloxName)
		end
	end)

	make("TextLabel", card, {
		Position = UDim2.fromOffset(14,10),
		Size = UDim2.new(1,-115,0,28),
		BackgroundTransparency = 1,
		Text = title,
		TextColor3 = ACCENT,
		Font = Enum.Font.GothamBlack,
		TextSize = 18,
		TextXAlignment = Enum.TextXAlignment.Right
	})

	local function detail(yPos, label, value)
		make("TextLabel", card, {
			Position = UDim2.fromOffset(14,yPos),
			Size = UDim2.new(1,-115,0,22),
			BackgroundTransparency = 1,
			Text = label .. " : " .. value,
			TextColor3 = WHITE,
			Font = Enum.Font.Gotham,
			TextSize = 13,
			TextXAlignment = Enum.TextXAlignment.Right
		})
	end

	detail(45,"Roblox",robloxName)
	detail(72,"TikTok",tiktokName)
	detail(99,"Instagram",instagramName)

	return card
end

developerCard(70,"المطور عتوكي",
	"mustafa1abbas7","@ma_8ox","@atokey_123")

developerCard(230,"المطور نايف",
	"NAIF_DREAMS10","@nas3m7","@njm016001")

-- THEME BUTTONS
for i,theme in ipairs(Themes) do
	local b = make("TextButton",settingsPage,{
		Position=UDim2.fromOffset((i-1)*115,205),
		Size=UDim2.fromOffset(105,42),
		BackgroundColor3=theme[2],
		Text=theme[1],
		TextColor3=WHITE,
		Font=Enum.Font.GothamBold,
		TextSize=13
	})

	round(b,10)

	b.MouseButton1Click:Connect(function()
		ACCENT=theme[2]

		mainStroke.Color=ACCENT
		open:FindFirstChildOfClass("UIStroke").Color=ACCENT
		spam:FindFirstChildOfClass("UIStroke").Color=ACCENT
		send.BackgroundColor3=ACCENT
		save.BackgroundColor3=ACCENT

		for _,card in ipairs(developerCards) do
			local stroke=card:FindFirstChildOfClass("UIStroke")
			if stroke then
				stroke.Color=ACCENT
			end

			local title=card:FindFirstChildWhichIsA("TextLabel")
			if title then
				title.TextColor3=ACCENT
			end
		end
	end)
end

-- PAGE SWITCH
local function showPage(which)
	chatPage.Visible = which=="chat"
	settingsPage.Visible = which=="settings"
	developersPage.Visible = which=="developers"

	chatNav.BackgroundColor3 = which=="chat" and ACCENT or CARD
	settingsNav.BackgroundColor3 = which=="settings" and ACCENT or CARD
	developersNav.BackgroundColor3 = which=="developers" and ACCENT or CARD
end

chatNav.MouseButton1Click:Connect(function()
	showPage("chat")
end)

settingsNav.MouseButton1Click:Connect(function()
	showPage("settings")
end)

developersNav.MouseButton1Click:Connect(function()
	showPage("developers")
end)

-- MESSAGE DISPLAY
local messageCount=0

local function addMessage(data)
	if type(data)~="table" then
		return
	end

	messageCount+=1

	local row=make("Frame",messages,{
		Size=UDim2.new(1,-4,0,76),
		BackgroundColor3=CARD,
		LayoutOrder=messageCount
	})

	round(row,10)

	make("TextLabel",row,{
		Position=UDim2.fromOffset(12,7),
		Size=UDim2.new(1,-24,0,22),
		BackgroundTransparency=1,
		Text=tostring(data.senderName or "لاعب").."  •  @"..
			tostring(data.username or "Player"),
		TextColor3=ACCENT,
		Font=Enum.Font.GothamBold,
		TextSize=12,
		TextXAlignment=Enum.TextXAlignment.Right
	})

	make("TextLabel",row,{
		Position=UDim2.fromOffset(12,30),
		Size=UDim2.new(1,-24,0,38),
		BackgroundTransparency=1,
		Text=tostring(data.text or ""),
		TextColor3=WHITE,
		Font=Enum.Font.Gotham,
		TextSize=14,
		TextWrapped=true,
		TextXAlignment=Enum.TextXAlignment.Right,
		TextYAlignment=Enum.TextYAlignment.Top
	})

	while messageCount>50 do
		local first=messages:FindFirstChildWhichIsA("Frame")
		if not first then break end
		first:Destroy()
		messageCount-=1
	end

	task.defer(function()
		messages.CanvasPosition=Vector2.new(
			0,
			math.max(0,messages.AbsoluteCanvasSize.Y-messages.AbsoluteSize.Y)
		)
	end)
end

ReceiveMessage.OnClientEvent:Connect(addMessage)

-- SEND MESSAGE
local function sendMessage()
	local value=input.Text

	if value:gsub("%s","")=="" then
		return
	end

	SendMessage:FireServer(value)
	input.Text=""
end

send.MouseButton1Click:Connect(sendMessage)

input.FocusLost:Connect(function(enter)
	if enter then
		sendMessage()
	end
end)

-- NICKNAME
save.MouseButton1Click:Connect(function()
	local ok,result=pcall(function()
		return SetNickname:InvokeServer(nickname.Text)
	end)

	save.Text=ok and "تم الحفظ" or "خطأ"

	task.wait(1.5)
	save.Text="حفظ الاسم"
end)

-- SPAM BUTTON
local spamOn=false
local spamToken=0
local spamCooling=false

local function updateSpamButton()
	if spamOn then
		spam.Text="SPAM: ON"
		spam.BackgroundColor3=Color3.fromRGB(35,150,90)
	else
		spam.Text="SPAM: OFF"
		spam.BackgroundColor3=Color3.fromRGB(190,45,60)
	end
end

updateSpamButton()

spam.MouseButton1Click:Connect(function()
	if spamOn then
		spamOn=false
		spamToken+=1
		updateSpamButton()
		return
	end

	if spamCooling then
		return
	end

	local message=input.Text

	if message:gsub("%s","")=="" then
		input.PlaceholderText="اكتب الرسالة أولاً"
		return
	end

	spamOn=true
	spamCooling=true
	spamToken+=1

	local token=spamToken

	updateSpamButton()
	input.Text=""

	task.spawn(function()
		for i=1,10 do
			if not spamOn or spamToken~=token then
				break
			end

			SendMessage:FireServer(message)

			if i<10 then
				task.wait(1.7)
			end
		end

		if spamToken==token then
			spamOn=false
			updateSpamButton()
		end

		task.wait(20)
		spamCooling=false
	end)
end)

-- LOAD HISTORY
task.spawn(function()
	local ok,history=pcall(function()
		return GetHistory:InvokeServer()
	end)

	if ok and type(history)=="table" then
		for _,data in ipairs(history) do
			addMessage(data)
		end
	end
end)

-- OPEN / CLOSE
open.MouseButton1Click:Connect(function()
	main.Visible=not main.Visible

	if main.Visible then
		showPage("chat")
	end
end)

close.MouseButton1Click:Connect(function()
	main.Visible=false
end)

-- MINIMIZE
local minimized=false

minimize.MouseButton1Click:Connect(function()
	minimized=not minimized

	sidebar.Visible=not minimized
	content.Visible=not minimized

	main.Size=minimized
		and UDim2.fromOffset(850,65)
		or UDim2.fromOffset(850,520)

	minimize.Text=minimized and "□" or "—"
end)

-- DRAG WINDOW
local dragging=false
local dragStart
local startPosition

header.InputBegan:Connect(function(obj)
	if obj.UserInputType==Enum.UserInputType.MouseButton1
		or obj.UserInputType==Enum.UserInputType.Touch then

		dragging=true
		dragStart=obj.Position
		startPosition=main.Position
	end
end)

UserInputService.InputChanged:Connect(function(obj)
	if dragging and (
		obj.UserInputType==Enum.UserInputType.MouseMovement
			or obj.UserInputType==Enum.UserInputType.Touch
		) then

		local delta=obj.Position-dragStart

		main.Position=UDim2.new(
			startPosition.X.Scale,
			startPosition.X.Offset+delta.X,
			startPosition.Y.Scale,
			startPosition.Y.Offset+delta.Y
		)
	end
end)

UserInputService.InputEnded:Connect(function(obj)
	if obj.UserInputType==Enum.UserInputType.MouseButton1
		or obj.UserInputType==Enum.UserInputType.Touch then
		dragging=false
	end
end)

print("ATK CHAT COMPLETE UI READY")
print("ATK DEVELOPERS AVATARS READY")

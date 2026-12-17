
--==================================================
-- ATK CHAT | PUBLIC SERVER
-- PUBLIC CHAT + NICKNAME + SAFE REPEAT
--==================================================

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TextService = game:GetService("TextService")
local HttpService = game:GetService("HttpService")

-- SETTINGS
local MAX_MESSAGE_LENGTH = 200
local MAX_NICKNAME_LENGTH = 20
local MESSAGE_COOLDOWN = 1.5
local MAX_HISTORY = 50

-- REMOTE FOLDER
local folder = ReplicatedStorage:FindFirstChild("ATKChatRemotes")

if not folder then
	folder = Instance.new("Folder")
	folder.Name = "ATKChatRemotes"
	folder.Parent = ReplicatedStorage
end

local function getRemote(name, className)
	local remote = folder:FindFirstChild(name)

	if remote and not remote:IsA(className) then
		remote:Destroy()
		remote = nil
	end

	if not remote then
		remote = Instance.new(className)
		remote.Name = name
		remote.Parent = folder
	end

	return remote
end

-- REMOTES
local SendMessage = getRemote("SendMessage", "RemoteEvent")
local ReceiveMessage = getRemote("ReceiveMessage", "RemoteEvent")
local SetNickname = getRemote("SetNickname", "RemoteFunction")
local GetNickname = getRemote("GetNickname", "RemoteFunction")
local GetHistory = getRemote("GetHistory", "RemoteFunction")

-- DATA
local nicknames = {}
local cooldowns = {}
local nicknameCooldowns = {}
local history = {}

--==================================================
-- HELPERS
--==================================================

local function trim(text)
	return text:match("^%s*(.-)%s*$")
end

local function validText(text, maxLength)
	if typeof(text) ~= "string" then
		return false
	end

	local length = utf8.len(text)

	if not length or length < 1 or length > maxLength then
		return false
	end

	if text:match("^%s*$") then
		return false
	end

	return true
end

local function filterForEveryone(player, text)
	local success, result = pcall(function()
		local filtered = TextService:FilterStringAsync(
			text,
			player.UserId,
			Enum.TextFilterContext.PublicChat
		)

		return filtered:GetNonChatStringForBroadcastAsync()
	end)

	if not success then
		warn("ATK CHAT FILTER ERROR:", result)
		return nil
	end

	return result
end

local function canSend(player)
	local now = os.clock()
	local last = cooldowns[player.UserId] or 0

	if now - last < MESSAGE_COOLDOWN then
		return false
	end

	cooldowns[player.UserId] = now
	return true
end

local function getDisplayName(player)
	return nicknames[player.UserId] or player.DisplayName
end

--==================================================
-- NICKNAME SYSTEM
--==================================================

SetNickname.OnServerInvoke = function(player, requestedName)
	if typeof(requestedName) ~= "string" then
		return false, "الاسم غير صالح."
	end

	local now = os.clock()
	local last = nicknameCooldowns[player.UserId] or 0

	if now - last < 3 then
		return false, "انتظر قليلاً قبل تغيير الاسم."
	end

	local cleanName = trim(requestedName:gsub("[%c]", ""))

	-- CLEAR NICKNAME
	if cleanName == "" then
		nicknames[player.UserId] = nil
		nicknameCooldowns[player.UserId] = now

		return true, ""
	end

	if not validText(cleanName, MAX_NICKNAME_LENGTH) then
		return false, "الاسم يجب أن يكون من 1 إلى 20 حرفاً."
	end

	local safeName = filterForEveryone(player, cleanName)

	if not safeName or safeName:match("^%s*$") then
		return false, "تعذر قبول هذا الاسم."
	end

	nicknames[player.UserId] = safeName
	nicknameCooldowns[player.UserId] = now

	print("ATK NICKNAME UPDATED:", player.Name)

	return true, safeName
end

GetNickname.OnServerInvoke = function(player)
	return nicknames[player.UserId] or ""
end

--==================================================
-- PUBLIC HISTORY
--==================================================

GetHistory.OnServerInvoke = function(player)
	return history, nicknames[player.UserId] or ""
end

--==================================================
-- PUBLIC CHAT
--==================================================

SendMessage.OnServerEvent:Connect(function(player, message)
	if not validText(message, MAX_MESSAGE_LENGTH) then
		return
	end

	if not canSend(player) then
		warn("ATK CHAT: MESSAGE COOLDOWN:", player.Name)
		return
	end

	message = message:gsub("[%c]", " ")

	local safeMessage = filterForEveryone(player, message)

	if not safeMessage then
		return
	end

	local messageData = {
		id = HttpService:GenerateGUID(false),
		senderName = getDisplayName(player),
		username = player.Name,
		senderUserId = player.UserId,
		text = safeMessage,
		timestamp = os.time()
	}

	table.insert(history, messageData)

	while #history > MAX_HISTORY do
		table.remove(history, 1)
	end

	-- PUBLIC: SEND TO EVERY PLAYER
	ReceiveMessage:FireAllClients(messageData)

	print("ATK PUBLIC MESSAGE SENT:", player.Name)
end)

--==================================================
-- CLEANUP
--==================================================

Players.PlayerRemoving:Connect(function(player)
	cooldowns[player.UserId] = nil
	nicknameCooldowns[player.UserId] = nil
	nicknames[player.UserId] = nil
end)

print("================================")
print("ATK CHAT PUBLIC SERVER READY")
print("NICKNAME SYSTEM READY")
print("PUBLIC BROADCAST READY")
print("================================")

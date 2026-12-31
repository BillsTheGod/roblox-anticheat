-- @billsthegod

local actor = script:GetActor()

if not actor then
	return
end

actor:SetAttribute("r", true)
local attempts = 0
local reportRemote

while true do
	local remoteHolder = actor:FindFirstChildOfClass("ObjectValue")
	reportRemote = remoteHolder and remoteHolder.Value
	if reportRemote and reportRemote:IsA("RemoteEvent") then
		break
	end
	attempts += 1
	local wait = task.wait
	local retryDelay

	if attempts >= 300 then
		retryDelay = 1
	else
		retryDelay = 0.1
	end

	wait(retryDelay)
end

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local LogService = game:GetService("LogService")
local localPlayer = Players.LocalPlayer

local function fireReport(...)
	pcall(reportRemote.FireServer, reportRemote, ...)
end

local SESSION_KEY = "L5owUKV7M8yhSpwu6jTyxYhtncWY"

local function hashText(text)
	local hash = 2166136261

	for round = 1, 3 do
		local state = hash

		for index = 1, #text do
			local mixed = bit32.bxor(state, string.byte(text, index))
			local mixed2 = bit32.bxor(mixed, bit32.lshift(mixed, 13))
			local mixed3 = bit32.bxor(mixed2, bit32.rshift(mixed2, 7))
			state = bit32.bxor(mixed3, bit32.lshift(mixed3, 17))
		end

		hash = bit32.bxor(state, round * 2654435761 % 4294967296)
	end

	return string.format("%08x", hash)
end

pcall(function()
	reportRemote.OnClientEvent:Connect(function(kind, nonce)
		if kind == "q" then
			if type(nonce) == "string" and not (#nonce > 40) then
				local GuiService = game:GetService("GuiService")

				local ok, isConsole = pcall(function()
					return GuiService:IsTenFootInterface()
				end)

				local okAgain, isConsoleAgain = pcall(function()
					return GuiService:IsTenFootInterface()
				end)

				if ok and type(isConsole) == "boolean" then
					local consoleFlag

					if okAgain then
						if type(isConsoleAgain) ~= "boolean" then
							if isConsole then
								consoleFlag = "1"
							else
								consoleFlag = "0"
							end
						elseif isConsole and isConsoleAgain then
							consoleFlag = "1"
							fireReport(
								"r",
								nonce,
								hashText(
									nonce
										.. "|"
										.. SESSION_KEY
										.. "|"
										.. tostring(localPlayer.UserId)
										.. "|d"
										.. consoleFlag
								),
								consoleFlag
							)
							return
						else
							consoleFlag = "0"
							fireReport(
								"r",
								nonce,
								hashText(
									nonce
										.. "|"
										.. SESSION_KEY
										.. "|"
										.. tostring(localPlayer.UserId)
										.. "|d"
										.. consoleFlag
								),
								consoleFlag
							)
							return
						end
					elseif isConsole then
						consoleFlag = "1"
						fireReport(
							"r",
							nonce,
							hashText(
								nonce
									.. "|"
									.. SESSION_KEY
									.. "|"
									.. tostring(localPlayer.UserId)
									.. "|d"
									.. consoleFlag
							),
							consoleFlag
						)
						return
					else
						consoleFlag = "0"
						fireReport(
							"r",
							nonce,
							hashText(
								nonce
									.. "|"
									.. SESSION_KEY
									.. "|"
									.. tostring(localPlayer.UserId)
									.. "|d"
									.. consoleFlag
							),
							consoleFlag
						)
						return
					end

					fireReport(
						"r",
						nonce,
						hashText(
							nonce .. "|" .. SESSION_KEY .. "|" .. tostring(localPlayer.UserId) .. "|d" .. consoleFlag
						),
						consoleFlag
					)
				else
					fireReport("r", nonce, hashText(nonce .. "|" .. SESSION_KEY .. "|" .. tostring(localPlayer.UserId)))
				end

				return
			end
		end
	end)
end)

local attributeCount = 0

local function storeAttribute(text)
	if attributeCount >= 12 then
		return
	end
	attributeCount += 1
	pcall(actor.SetAttribute, actor, "q" .. attributeCount, text)
end

local reported = {}

local function flag(detail, dedupeKey)
	local key = dedupeKey or detail
	if reported[key] then
		return
	end
	reported[key] = true
	local shortDetail = string.sub(detail, 1, 60)
	storeAttribute(shortDetail)
	fireReport("c", shortDetail)
end

local function sanitize(value, maxLength)
	local cleaned = string.sub(string.gsub(tostring(value or ""), "[^%w _%-%.]", ""), 1, maxLength)
	return cleaned
end

local localCounts = { input = 0, gui = 0, log = 0, attr = 0 }

UserInputService.InputBegan:Connect(function()
	localCounts.input = localCounts.input + 1
end)

local messageOut = LogService.MessageOut

messageOut:Connect(function()
	localCounts.log = localCounts.log + 1
end)
local attributeChanged = localPlayer.AttributeChanged

attributeChanged:Connect(function()
	localCounts.attr = localCounts.attr + 1
end)

task.spawn(function()
	local playerGui = localPlayer:WaitForChild("PlayerGui", 60)

	if playerGui then
		playerGui.ChildAdded:Connect(function()
			localCounts.gui = localCounts.gui + 1
		end)

		return
	end
end)

local watchdogErrors = 0

pcall(function()
	game:GetService("ScriptContext").Error:Connect(function(message, trace, source)
		if type(message) ~= "string" then
			return
		end

		if string.find(message, "stack overflow", 1, true) ~= nil then
			local ok, isSuspicious = pcall(function()
				if typeof(source) == "Instance" and source:IsA("LocalScript") and source.Name == "" then
					local folder = source.Parent

					if folder ~= nil and folder:IsA("Folder") and folder.Parent == nil then
						local scriptCount = 0

						for _, child in ipairs(folder:GetChildren()) do
							if child:IsA("LocalScript") then
								scriptCount += 1
							end
						end

						if not (10 > scriptCount) then
							return true
						end
					end
				end

				for _, line in ipairs({ message, trace }) do
					if type(line) ~= "string" then
						continue
					end

					if string.find(line, "ReplicatedFirst%.%a+%.[,:]") then
						return true
					end

					if string.find(line, "ReplicatedFirst%.%a+%.'") then
						return true
					end
				end

				return false
			end)

			if ok and isSuspicious then
				watchdogErrors += 1
				if not (3 > watchdogErrors) then
					flag("4596:wd:" .. watchdogErrors, "4596")
					return
				end
			end

			return
		end
	end)
end)

local TOLERANCES = { ws = 0.5, jp = 0.5, jh = 0.25, hh = 0.25, g = 0.5 }
local mismatchStreak = {}

local function formatValue(value)
	if typeof(value) ~= "Vector3" then
		return ("%.2f"):format(value)
	end
	return ("%d/%d/%d"):format(value.X, value.Y, value.Z)
end

local function compareValue(name, mismatched, claimed, actual)
	if mismatched then
		mismatchStreak[name] = (mismatchStreak[name] or 0) + 1
		if 3 > mismatchStreak[name] then
			return
		end
		flag(("4552:%s:%s:%s"):format(name, formatValue(claimed), formatValue(actual)), "4552:" .. name)
		return
	end

	mismatchStreak[name] = 0
end

local comparedCount = 0
local lateCount = 0
local isStudio = game:GetService("RunService"):IsStudio()

local function compareSnapshot(snapshot)
	if type(snapshot) ~= "table" then
		return
	end

	if type(snapshot.t) ~= "number" then
		return
	end
	local sentAt = snapshot.t
	if os.clock() - sentAt > 0.1 then
		lateCount += 1
		return
	end
	local character = localPlayer.Character

	if character then
		if snapshot.char ~= character then
			return
		end
		local humanoid = character:FindFirstChildOfClass("Humanoid")
		local humanoidRootPart = character:FindFirstChild("HumanoidRootPart")
		local currentCamera = workspace.CurrentCamera
		if not humanoid then
			return
		end

		if not humanoidRootPart then
			return
		end

		if not currentCamera then
			return
		end
		comparedCount += 1

		local actual = {
			ws = humanoid.WalkSpeed,
			jp = humanoid.JumpPower,
			jh = humanoid.JumpHeight,
			hh = humanoid.HipHeight,
			g = workspace.Gravity,
		}

		for name, tolerance in TOLERANCES do
			if type(snapshot[name]) == "number" then
				local actualValue = actual[name]
				local claimedValue = snapshot[name]
				compareValue(name, math.abs(snapshot[name] - actual[name]) > tolerance, claimedValue, actualValue)
			end
		end

		if typeof(snapshot.pos) == "Vector3" then
			compareValue(
				"pos",
				(snapshot.pos - humanoidRootPart.Position).Magnitude > 20,
				snapshot.pos,
				humanoidRootPart.Position
			)
		end

		if typeof(snapshot.cam) == "Vector3" then
			compareValue(
				"cam",
				(snapshot.cam - currentCamera.CFrame.Position).Magnitude > 20,
				snapshot.cam,
				currentCamera.CFrame.Position
			)
			return
		end
		return
	end
end

local remoteCounts = nil
local lastPing = nil
local startedAt = os.clock()

actor:BindToMessage("p", function(input, gui, log, attr, snapshot)
	if type(input) ~= "number" then
		return
	end
	remoteCounts = { input = input, gui = gui or 0, log = log or 0, attr = attr or 0 }
	lastPing = os.clock()
	pcall(compareSnapshot, snapshot)
	if isStudio then
		actor:SetAttribute("prop", ("%d compared, %d late"):format(comparedCount, lateCount))
		return
	end
end)

local relayCount = 0
local relayWindowStart = os.clock()

actor:BindToMessage("l", function(code, detail)
	local now = os.clock()

	if not (60 >= now - relayWindowStart) then
		relayCount = 0
		relayWindowStart = now
	end

	if 5 > relayCount then
		relayCount += 1
		local relayText = "4557:" .. sanitize(code, 20) .. ":" .. sanitize(detail, 30)
		storeAttribute(relayText)
		fireReport("c", relayText)
		return
	end
end)

local COUNTER_NAMES = { "input", "gui", "log", "attr" }
local previousLocal = nil
local previousRemote = nil
local stalledStreak = {}

local function checkCounters()
	if remoteCounts then
		local currentLocal = table.clone(localCounts)
		local currentRemote = table.clone(remoteCounts)

		if previousLocal and previousRemote then
			for _, counter in COUNTER_NAMES do
				local localDelta = currentLocal[counter] - previousLocal[counter]
				local remoteDelta = currentRemote[counter] - previousRemote[counter]

				if 8 > localDelta then
					stalledStreak[counter] = 0
				elseif remoteDelta ~= 0 then
					stalledStreak[counter] = 0
				else
					stalledStreak[counter] = (stalledStreak[counter] or 0) + 1

					if not (2 > stalledStreak[counter]) then
						flag(("4550:%s:%d:0"):format(counter, localDelta), "4550:" .. counter)
					end
				end
			end
		end

		previousLocal = currentLocal
		previousRemote = currentRemote
		return
	end
end

local lastHistorySize = nil
local lastHistoryEntry = nil
local lastLogCount = nil
local frozenStreak = 0

local function checkLogHistory()
	local ok, history = pcall(LogService.GetLogHistory, LogService)

	if ok then
		if type(history) ~= "table" then
			return
		end
		local historySize = #history
		local newest = history[historySize]
		local newestEntry

		if newest then
			newestEntry = tostring(newest.timestamp) .. "|" .. tostring(newest.message)
		else
			newestEntry = ""
		end

		if lastHistorySize then
			if not (50 > lastHistorySize or historySize >= lastHistorySize * 0.5) then
				flag(("4551:cleared:%d:%d"):format(lastHistorySize, historySize), "4551:cleared")
			end
		end

		if lastLogCount then
			if 5 > localCounts.log - lastLogCount then
				frozenStreak = 0
			elseif newestEntry ~= lastHistoryEntry then
				frozenStreak = 0
			else
				frozenStreak += 1

				if not (2 > frozenStreak) then
					flag(("4551:frozen:%d"):format(localCounts.log - lastLogCount), "4551:frozen")
				end
			end
		else
			frozenStreak = 0
		end

		local logCount = localCounts.log
		lastHistorySize = historySize
		lastHistoryEntry = newestEntry
		lastLogCount = logCount
		return
	end
end

local function checkMainPing()
	local now = os.clock()

	if lastPing then
		if not (30 >= now - lastPing) then
			flag(("4556:%d"):format(math.floor(now - lastPing)), "4556")
			return
		end
	elseif not (120 >= now - startedAt) then
		flag("4556:never", "4556")
		return
	end
end

local function watchMouseAndFocus(UserInputService, GuiService, RunService, clock, flagOnce)
	local MENU_KEYS = {
		[Enum.KeyCode.Insert] = "Ins",
		[Enum.KeyCode.Delete] = "Del",
		[Enum.KeyCode.Home] = "Home",
		[Enum.KeyCode.End] = "End",
		[Enum.KeyCode.PageUp] = "PgUp",
		[Enum.KeyCode.PageDown] = "PgDn",
		[Enum.KeyCode.RightShift] = "RShift",
	}

	local SWITCH_KEYS = {
		[Enum.KeyCode.LeftAlt] = true,
		[Enum.KeyCode.RightAlt] = true,
		[Enum.KeyCode.LeftSuper] = true,
		[Enum.KeyCode.RightSuper] = true,
		[Enum.KeyCode.LeftMeta] = true,
		[Enum.KeyCode.RightMeta] = true,
		[Enum.KeyCode.Tab] = true,
	}

	local MODIFIER_KEYS = {
		[Enum.KeyCode.LeftControl] = true,
		[Enum.KeyCode.RightControl] = true,
		[Enum.KeyCode.LeftShift] = true,
		[Enum.KeyCode.Print] = true,
	}

	local MENU_KEY_WINDOW = 10
	local MIN_JUMP = 80
	local MAX_FRAME_TIME = 0.034
	local EDGE_MARGIN = 2
	local heldSwitchKeys = {}
	local lastSwitchKey = -1e9
	local lastModifierKey = -1e9
	local lastMouseButton = -1e9
	local lastMenuKey = -1e9
	local lastMenuKeyName = "?"
	local lastBehaviorChange = -1e9
	local windowFocused = true
	local focusedAt = clock()
	local lastMousePosition = UserInputService:GetMouseLocation()
	local lastMouseMove = clock()
	local travelled = 0
	local mouseVelocity = Vector2.zero
	local pendingJump = nil
	local focusFlags = 0
	local jumpFlags = 0

	local function isInsideViewport(position)
		local currentCamera = workspace.CurrentCamera
		local viewportSize

		if currentCamera then
			viewportSize = currentCamera.ViewportSize
		else
			viewportSize = nil
		end

		viewportSize = viewportSize or Vector2.new(1920, 1080)
		local inside = position.X > EDGE_MARGIN
			and position.Y > EDGE_MARGIN
			and position.X < viewportSize.X - EDGE_MARGIN
		if inside then
			return position.Y < viewportSize.Y - EDGE_MARGIN
		end
		return inside
	end

	local function isMouseFree()
		return UserInputService.MouseBehavior == Enum.MouseBehavior.Default
	end

	UserInputService.InputBegan:Connect(function(input)
		local now = clock()

		if input.UserInputType ~= Enum.UserInputType.Keyboard then
			if string.find(input.UserInputType.Name, "MouseButton", 1, true) then
				lastMouseButton = now
				return
			end
		else
			local keyCode = input.KeyCode

			if SWITCH_KEYS[keyCode] then
				heldSwitchKeys[keyCode] = true
				lastSwitchKey = now
				return
			end

			if MODIFIER_KEYS[keyCode] then
				lastModifierKey = now
				return
			end

			if MENU_KEYS[keyCode] then
				local keyName = MENU_KEYS[keyCode]
				lastMenuKey = now
				lastMenuKeyName = keyName
				return
			end
		end
	end)

	UserInputService.InputEnded:Connect(function(input)
		if SWITCH_KEYS[input.KeyCode] then
			heldSwitchKeys[input.KeyCode] = nil
			lastSwitchKey = clock()
			return
		end
	end)

	local behaviorChanged = UserInputService:GetPropertyChangedSignal("MouseBehavior")
	local behaviorSignal = behaviorChanged
	local connect = behaviorChanged.Connect

	connect(behaviorSignal, function()
		lastBehaviorChange = clock()
	end)

	UserInputService.WindowFocusReleased:Connect(function()
		local releasedAt = clock()
		local mousePosition = lastMousePosition
		local velocity = mouseVelocity
		local sinceMouseMove = releasedAt - lastMouseMove
		local distance = travelled
		local sinceFocus = releasedAt - focusedAt
		windowFocused = false
		pendingJump = nil
		travelled = 0

		if MENU_KEY_WINDOW >= releasedAt - lastMenuKey then
			if next(heldSwitchKeys) ~= nil then
				return
			end

			if not (releasedAt - lastSwitchKey >= 1) then
				return
			end

			if not isMouseFree() then
				return
			end

			if not (releasedAt - lastModifierKey >= 0.4) then
				return
			end

			if not (releasedAt - lastMouseButton >= 0.1) then
				return
			end

			if not (sinceFocus >= 0.25) then
				return
			end

			if not (distance >= 1) then
				return
			end

			if not (sinceMouseMove >= 0.08) then
				return
			end

			if not (10 >= sinceMouseMove) then
				return
			end

			if GuiService.MenuIsOpen then
				return
			end

			if not isInsideViewport(mousePosition) then
				return
			end

			if isInsideViewport(mousePosition + velocity * 0.05) then
				task.delay(0.3, function()
					if windowFocused then
						return
					end

					if releasedAt >= focusedAt then
						if not (releasedAt >= lastMouseMove) then
							return
						end

						if GuiService.MenuIsOpen then
							return
						end

						if not (3 > focusFlags) then
							return
						end
						focusFlags += 1
						local flagKey = "4586:" .. focusFlags
						flagOnce(("4586:%s:%d"):format(lastMenuKeyName, focusFlags), flagKey)
						return
					end
				end)

				return
			end

			return
		end
	end)

	local focusSignal = UserInputService.WindowFocused

	focusSignal:Connect(function()
		table.clear(heldSwitchKeys)
		local now = clock()
		windowFocused = true
		focusedAt = now
		pendingJump = nil
		local zero = Vector2.zero
		lastMousePosition = UserInputService:GetMouseLocation()
		lastMouseMove = now
		travelled = 0
		mouseVelocity = zero
	end)

	RunService.Heartbeat:Connect(function(deltaTime)
		local mousePosition = UserInputService:GetMouseLocation()

		if mousePosition ~= lastMousePosition then
			local now = clock()
			local delta = mousePosition - lastMousePosition

			if windowFocused then
				if not (0.25 >= now - focusedAt or 0 >= deltaTime) then
					if pendingJump then
						if
							not (
								now - pendingJump.t >= 0.15
								or delta.Magnitude * 2.5 >= pendingJump.jump
								or now - lastMenuKey > MENU_KEY_WINDOW
							) and jumpFlags < 3
						then
							jumpFlags += 1
							local flagKey = "4587:" .. jumpFlags
							flagOnce(("4587:%s:%d"):format(lastMenuKeyName, math.floor(pendingJump.jump)), flagKey)
						end

						pendingJump = nil
					elseif
						not (
							0.15 > now - lastMouseMove
							or MIN_JUMP > delta.Magnitude
							or deltaTime >= MAX_FRAME_TIME
							or not isMouseFree()
							or 0.5 >= now - lastBehaviorChange
							or lastMouseButton >= lastMouseMove
						)
					then
						if
							not GuiService.MenuIsOpen
							and isInsideViewport(lastMousePosition)
							and isInsideViewport(mousePosition)
						then
							pendingJump = { jump = delta.Magnitude, t = now }
						end
					end

					travelled += delta.Magnitude
					mouseVelocity = delta / deltaTime
				end
			end

			lastMousePosition = mousePosition
			lastMouseMove = now
			return
		end
	end)
end

task.spawn(function()
	local GuiService = game:GetService("GuiService")

	local ok, isDesktop = pcall(function()
		local mouseEnabled = UserInputService.MouseEnabled
		local touchEnabled

		if mouseEnabled then
			touchEnabled = UserInputService.TouchEnabled
			mouseEnabled = not touchEnabled
		else
			touchEnabled = true
		end

		if touchEnabled then
			return mouseEnabled
		end
		return not GuiService:IsTenFootInterface()
	end)

	if ok then
		if not isDesktop then
			return
		end
		local clock = os.clock
		pcall(watchMouseAndFocus, UserInputService, GuiService, game:GetService("RunService"), clock, flag)
		return
	end
end)

task.spawn(function()
	local GuiService = game:GetService("GuiService")

	local ok, isDesktop = pcall(function()
		local mouseEnabled = UserInputService.MouseEnabled
		local touchEnabled

		if mouseEnabled then
			touchEnabled = UserInputService.TouchEnabled
			mouseEnabled = not touchEnabled
		else
			touchEnabled = true
		end

		if touchEnabled then
			return mouseEnabled
		end
		return not GuiService:IsTenFootInterface()
	end)

	if ok then
		if not isDesktop then
			return
		end

		if actor:GetAttribute("np") == true then
			return
		end
		local gotService, MicroProfilerService = pcall(game.GetService, game, "MicroProfilerService")
		if not gotService then
			return
		end

		if not MicroProfilerService then
			return
		end
		local responseBuffer = buffer.create(256)

		local function sendCommand(hex)
			local bytes = string.gsub(hex, "%x%x", function(pair)
				return string.char(tonumber(pair, 16))
			end)

			local request = buffer.fromstring(bytes)
			local len = buffer.len
			MicroProfilerService:ProcessCommand(request, 0, buffer.len(request), responseBuffer, 0, len(responseBuffer))
		end

		local SCRIPT_UNKNOWN = "\14\0\0\0Script_Unknown\0"
		local MAX_CAPTURE_SIZE = 25165824

		local function startCapture()
			sendCommand("00000000413042460a000100010000000104000001000000010000000100000001")
			sendCommand("000000004130424614000100020000000104000001000000010000000100000001")
		end

		if not pcall(startCapture) then
			return
		end
		task.wait(2)

		local gotSize, initialSize = pcall(function()
			return MicroProfilerService:GetDataSize(0)
		end)
		if not gotSize then
			return
		end

		if type(initialSize) ~= "number" then
			return
		end

		if initialSize == 0 then
			return
		end
		task.wait(6)
		local hitStreak = 0

		while actor:GetAttribute("np") ~= true do
			local capture = nil
			local captureSize = 0

			pcall(function()
				sendCommand("000000004130424614000100020000000104000001000000010000000100000001")
				captureSize = MicroProfilerService:GetDataSize(0)

				if not (0 >= captureSize or captureSize > MAX_CAPTURE_SIZE) then
					local data = buffer.create(captureSize)
					if MicroProfilerService:GetDataInRange(0, 0, captureSize, data, 0) == captureSize then
						capture = data
						return
					end
				end
			end)

			if capture then
				local unknownCount = -1

				pcall(function()
					task.desynchronize()
					local captureText = buffer.tostring(capture)
					local searchFrom = 1
					local found = 0

					while true do
						local position = string.find(captureText, "\14\0\0\0Script_Unknown\0", searchFrom, true)

						if position then
							found += 1
							searchFrom = position + #SCRIPT_UNKNOWN
						else
							break
						end
					end

					unknownCount = found
				end)
				pcall(task.synchronize)
				capture = nil

				if 2 > unknownCount then
					if not (0 > unknownCount) then
						hitStreak = 0
					end
				else
					hitStreak += 1
					if not (2 > hitStreak) then
						flag(("4588:%d:%d"):format(unknownCount, math.floor(captureSize / 1024)), "4588")
						return
					end
				end
			end

			local wait = task.wait
			local pause

			if 0 >= hitStreak then
				pause = 15
			else
				pause = 3
			end

			wait(pause)
		end

		return
	end
end)

local lastTick = os.clock()
local tick = 0

while true do
	task.wait(5)
	local now = os.clock()

	if now - lastTick > 12 and lastPing then
		lastPing = now
	end

	tick += 1
	pcall(checkMainPing)

	if tick % 3 == 0 then
		pcall(checkCounters)
		pcall(checkLogHistory)
	end

	if tick % 4 ~= 0 then
		lastTick = now
		continue
	end
	fireReport("a")
	lastTick = now
end

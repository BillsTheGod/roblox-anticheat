-- @billsthegod

local function LPH_CRASH() end

local findLinked, actor, reports, sessionKey, rotatingKey, encodeReport, decodeReport, makeDecoyReport, loopTicks
local checkBeforeReply, startedNormally, checkBeforeReply2, checkWatchedTables, eventCounts, onServerText, SECRET, violation, localPlayer, handshake
local sendStage, characterNotReady, reportViolation, guardedValue, checkReportQueue, logService, proof1, proof2, proof3, proof4
local proof5, proof6, proof7, proof8, proof10, proof11, proof12, proof14, proof15, proof16
local proof17, proof18, proof19, proof20, proof21, proof9, proof13, proof22, proof25, proof23
local proof24, proof26, challenge, hmacSha256Hex, getPlatform, chacha20

do
	local LogService, Selection, ReplicatedFirst, PointsService, loopNotReady, clockNow, n30, isExecutorEnv, isTampered
	local Players_, ScriptContext_, UserInputService_, RunService_, TestService_, ContentProvider_, Stats_, gunControl, v20
	local getToken, wrapInCoroutines, isReferencedElsewhere, v24

	do
		print("Drill City Chicago - Vanguard")
		local parent = script.Parent

		findLinked = function(arg)
			if not parent then
				return nil
			end

			for _, v25 in parent:GetChildren() do
				if v25:IsA("ObjectValue") and v25.Value then
					if v25.Value:IsA(arg) then
						return v25.Value
					end
				end
			end

			return nil
		end

		actor = findLinked("Actor")
		script.Parent.Parent = nil
		script.Archivable = false

		task.spawn(function()
			local random = Random.new()

			while true do
				local length = random:NextInteger(6, 16)
				local chars = table.create(length)

				for i = 1, length do
					local at = random:NextInteger(1, 63)
					chars[i] = ("abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789_"):sub(at, at)
				end

				pcall(function()
					script.Name = table.concat(chars)
				end)

				task.wait(random:NextNumber(1, 4))
			end
		end)

		repeat
			wait()
		until game:IsLoaded()

		reports = nil
		sessionKey = nil
		rotatingKey = nil
		local random = Random.new()
		local keyA = random:NextInteger(1, 2147483646)
		local keyB = random:NextInteger(1, 2147483646)
		local sequence = random:NextInteger(0, 65535)

		local function keyFor(arg)
			local v28 = bit32.bxor(keyA, arg * 40503 % 4294967296, bit32.lrotate(keyB, arg % 31))
			if v28 ~= 0 then
				return v28
			end
			return keyB
		end

		local function encode(arg)
			local kind = type(arg)
			if kind ~= "string" and kind ~= "number" then
				return arg
			end
			sequence = (sequence + 1) % 65536
			local tag

			if kind ~= "number" then
				tag = "s"
			else
				tag = "n"
			end

			local plain = tag .. string.gsub(tostring(arg), "\031", " ")
			local state = keyFor(sequence)
			local bytes = table.create(#plain + 1)
			local n35 = #plain
			local checksum = 0

			for i = 1, n35 do
				local v30 = bit32.bxor(state, bit32.lshift(state, 13))
				local v31 = bit32.bxor(v30, bit32.rshift(v30, 17))
				state = bit32.bxor(v31, bit32.lshift(v31, 5))
				local v32 = string.byte(plain, i)
				checksum = (checksum + v32 * i) % 256
				bytes[i + 1] = string.format("%02x", bit32.bxor(v32, bit32.band(state, 255)))
			end

			bytes[1] = string.format("~%04x%02x", sequence, bit32.bxor(checksum, bit32.band(keyB, 255)))
			return table.concat(bytes)
		end

		local function decode(arg)
			if type(arg) ~= "string" then
				return arg
			end

			if not (#arg >= 9) then
				return arg
			end

			if #arg % 2 ~= 1 then
				return arg
			end

			if string.sub(arg, 1, 1) ~= "~" then
				return arg
			end

			if string.find(arg, "[^%x]", 2) then
				return arg
			end
			local state = keyFor(tonumber(string.sub(arg, 2, 5), 16))
			local expected = tonumber(string.sub(arg, 6, 7), 16)
			local n35 = (#arg - 7) // 2
			local bytes = table.create(n35)
			local checksum = 0

			for i = 1, n35 do
				local v30 = bit32.bxor(state, bit32.lshift(state, 13))
				local v31 = bit32.bxor(v30, bit32.rshift(v30, 17))
				state = bit32.bxor(v31, bit32.lshift(v31, 5))
				local band = bit32.band
				local v32 = bit32.bxor(tonumber(string.sub(arg, 6 + i * 2, 7 + i * 2), 16), band(state, 255))
				checksum = (checksum + v32 * i) % 256
				bytes[i] = string.char(v32)
			end

			local v30 = bit32.bxor(checksum, bit32.band(keyB, 255))
			if v30 ~= expected then
				return arg
			end
			local tagged = table.concat(bytes)
			local plain = string.sub(tagged, 2)
			if string.sub(tagged, 1, 1) ~= "n" then
				return plain
			end
			local num2 = tonumber(plain)
			if num2 then
				return num2
			end
			return plain
		end

		local function decoyFrom(arg)
			local n35 = tonumber(string.sub(arg, 1, 2), 16) or 0
			local n36 = tonumber(string.sub(arg, 3, 6), 16) or 0
			local n37 = tonumber(string.sub(arg, 7, 8), 16) or 0
			local n38 = n35 % 8
			if n38 <= 1 then
				return ("4593:%d:%d"):format(3 + n37 % 40, 150 + n36 % 1700)
			end

			if not (n38 > 3) then
				return ("4594:%d:%d"):format(4 + n37 % 9, 2 + n36 % 25)
			end

			if n38 == 4 then
				return ("4561:%d"):format(1 + n36 % 900)
			end

			if n38 == 5 then
				return ("8965:%d"):format(1 + n36 % 900)
			end

			if n38 ~= 6 then
				local tbl3 = { "Net.Relay", "GunFx.kick", "Gun.spreadOf", "Camera.punch", "Hud.hitmark", "Net.Batch" }
				return "4541:" .. tbl3[1 + n36 % #tbl3] .. ".replaced"
			end
			return ("4702:%d:%d:%d:%dx%d"):format(n37 % 100, n36 % 100, 3 + n35 % 6, 40 + n36 % 400, 10 + n37 % 90)
		end

		encodeReport = encode
		decodeReport = decode
		makeDecoyReport = decoyFrom
		loopTicks = { 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }

		checkBeforeReply = function() end

		debug.info(1, "l")
		debug.info(1, "l")

		pcall(function()
			return (nil).x
		end)

		startedNormally = true

		checkBeforeReply2 = function() end

		local watchers = {}
		local watcherCount = 0
		local flag2 = false

		local function watchTable(arg, arg2)
			if arg ~= nil then
				if type(arg2) ~= "table" then
					return
				end
				local n37 = 0
				local flag3 = false

				for k in arg2 do
					n37 += 1
				end

				watcherCount += 1

				watchers[watcherCount] = function()
					local n38 = 0

					for k in arg2 do
						n38 += 1
					end

					if n38 >= n37 then
						n37 = n38
						return nil
					end

					if flag3 then
						return nil
					end
					flag3 = true
					return arg .. ":" .. n38 .. "/" .. n37
				end

				return
			end

			if reports then
				local n37 = 0

				for k in watchers do
					n37 += 1
				end

				if n37 ~= watcherCount and not flag2 then
					flag2 = true
					reports[#reports + 1] = encodeReport("4578:watch:" .. n37 .. "/" .. watcherCount)
				end

				for _, v28 in watchers do
					local ok, result = pcall(v28)

					if ok and result then
						reports[#reports + 1] = encodeReport("4578:" .. result)
					end
				end

				return
			end
		end

		watchTable("loops", loopTicks)
		checkWatchedTables = watchTable
		local n37 = 3288334336
		eventCounts = { input = 0, gui = 0, log = 0, attr = 0, so = 0 }

		pcall(function()
			local script_ = script

			game:GetService("ScriptContext").Error:Connect(function(arg, arg2, arg3)
				if type(arg) ~= "string" then
					return
				end

				if string.find(arg, "stack overflow", 1, true) ~= nil then
					if arg3 ~= nil and arg3 == script_ then
						eventCounts.so = eventCounts.so + 1
						return
					end
					local ok, result

					if type(arg2) ~= "string" then
						ok = nil
					else
						ok, result = pcall(script_.GetFullName, script_)
					end

					if not ok or type(result) ~= "string" then
						return
					end

					if string.find(arg2, result, 1, true) ~= nil then
						eventCounts.so = eventCounts.so + 1
						return
					end
					return
				end
			end)
		end)

		onServerText = function() end

		SECRET = "jpFqXVSFp6qxhy7deHzV24uR"
		violation = 0
		local Players = game:GetService("Players")
		game:GetService("HttpService")
		local ScriptContext = game:GetService("ScriptContext")
		game:GetService("CaptureService")
		local UserInputService = game:GetService("UserInputService")
		local ReplicatedStorage = game:GetService("ReplicatedStorage")
		game:GetService("MarketplaceService")
		local RunService = game:GetService("RunService")
		local TestService = game:GetService("TestService")
		local ContentProvider = game:GetService("ContentProvider")
		game:GetService("ContextActionService")
		game:GetService("PolicyService")
		LogService = game:GetService("LogService")
		Selection = game:GetService("Selection")
		ReplicatedFirst = game:GetService("ReplicatedFirst")
		PointsService = game:GetService("PointsService")
		local Stats = game:GetService("Stats")
		localPlayer = Players.LocalPlayer

		local function findHandshake()
			return findLinked("RemoteFunction") or ReplicatedStorage:FindFirstChild("Handshake"), 257214027
		end

		local v28
		handshake, v28 = findHandshake()

		if not handshake then
			local now = os.clock()

			repeat
				task.wait(0.1)
				local v29
				handshake, v29 = findHandshake()
			until handshake or not (30 >= os.clock() - now)
		end

		handshake = handshake or ReplicatedStorage:WaitForChild("Handshake")

		sendStage = function(arg)
			task.spawn(pcall, function()
				handshake:InvokeServer("s", tostring(arg))
			end)
		end

		sendStage("start")
		local fust = ReplicatedStorage:FindFirstChild("Fust")
		local v29

		if fust then
			v29 = require(fust:WaitForChild("GunControl"))
		else
			v29 = nil
		end

		v29 = v29 or nil
		characterNotReady = "wait"
		loopNotReady = "wait"
		clockNow = 0

		task.spawn(function()
			local now = os.clock()

			localPlayer.CharacterAdded:Connect(function()
				now = os.clock()
			end)

			while true do
				clockNow = os.clock()
				local character = localPlayer.Character
				local humanoid

				if character then
					humanoid = character:FindFirstChildOfClass("Humanoid")
				else
					humanoid = nil
				end

				if humanoid then
					if humanoid.Health > 0 then
						if os.clock() - now >= 10 then
							characterNotReady = nil
						else
							characterNotReady = "wait"
						end
					else
						characterNotReady = "wait"
					end
				else
					characterNotReady = "wait"
				end

				loopNotReady = nil
				task.wait(0.25)
			end
		end)

		local tokens = {}
		n30 = 151011392

		local function tokenMask(arg2, arg3)
			return bit32.bxor(arg2, 3548444886, bit32.band(arg3 * 2654435761, 4294967295))
		end

		local exitTo2 = nil
		local result

		for i = 1, 6 do
			local ok

			ok, result = pcall(function()
				return handshake:InvokeServer("k", 2)
			end)

			if ok and type(result) == "table" and type(result[1]) == "number" and type(result[2]) == "table" then
				exitTo2 = 1
				break
			else
				task.wait(0.4)
			end
		end

		local baitReports, sentinelTrace, queueNewindex, throwSentinel, queueIndex, queueMeta, queueLen, packedReports, checkedEnvs, reportCount, guard, reportList, ownSource, canary, alreadyReported, canaryDone, tokenAt, listTamperReported, checkEnv, baitTamperReported, wrapDeep, packItem, isHeldElsewhere, unpackReports, tbl9, appendReport, repairQueue, fn30, identityOf, watchedFunctions, newindexIdentity, foreignFrame, indexIdentity, watchFunction, lenIdentity, appendIdentity, queueTamperReported, checkQueue, ok, inspectStack, fn35, n40

		if exitTo2 == 1 then
			local v37 = result[1]

			for k, v38 in result[2] do
				if type(v38) == "number" then
					tokens[k] = bit32.bxor(v38, tokenMask(v37, k + 100))
				end
			end
		end

		packedReports = ""
		reportCount = 0
		reportList = {}
		baitReports = { "4999:0", "4998:0", "4997:0" }
		canary = nil
		canaryDone = nil
		listTamperReported = false
		baitTamperReported = false

		packItem = function(arg)
			local str5

			if type(arg) ~= "number" then
				str5 = "s"
			else
				str5 = "n"
			end

			return str5 .. string.gsub(tostring(arg), "\031", " ") .. "\031"
		end

		unpackReports = function()
			local tbl11 = {}

			for match in string.gmatch(packedReports, "([^\031]+)") do
				local str5 = string.sub(match, 2)
				local n41 = #tbl11 + 1

				if string.sub(match, 1, 1) == "n" then
					str5 = tonumber(str5) or str5
				end

				tbl11[n41] = str5
			end

			return tbl11
		end

		appendReport = function(arg)
			packedReports ..= packItem(arg)
			reportCount += 1
			reportList[reportCount] = arg
		end

		repairQueue = function()
			if
				not (0 >= reportCount)
				and (#reportList ~= reportCount or reportList[1] == nil or reportList[reportCount] == nil)
			then
				reportList = unpackReports()

				if not listTamperReported then
					listTamperReported = true
					appendReport(encodeReport("4578:list"))
				end
			end

			if baitReports[1] == nil or baitReports[2] == nil or baitReports[3] == nil then
				local v37 = baitReports
				local v38 = baitReports
				baitReports[1] = "4999:0"
				v37[2] = "4998:0"
				v38[3] = "4997:0"

				if not baitTamperReported then
					baitTamperReported = true
					appendReport(encodeReport("4578:bait"))
					return
				end
			end
		end

		queueMeta = {
			__newindex = function(arg, arg2, arg3)
				if arg2 == "canary" then
					canary = arg3
					return
				end

				if arg2 ~= "canaryDone" then
					if type(arg2) ~= "number" then
						return
					end

					if type(arg3) ~= "string" and type(arg3) ~= "number" then
						return
					end
					repairQueue()
					if arg2 == reportCount + 1 then
						appendReport(arg3)
						return
					end

					if 1 > arg2 or arg2 > reportCount or arg2 % 1 ~= 0 then
						return
					end
					local v37 = unpackReports()
					v37[arg2] = arg3
					local v38 = table.create(#v37)

					for i = 1, #v37 do
						v38[i] = packItem(v37[i])
					end

					packedReports = table.concat(v38)
					reportList = v37
					return
				end

				canaryDone = arg3
			end,
			__index = function(arg, arg2)
				if arg2 == "canary" then
					return canary
				end

				if arg2 == "canaryDone" then
					return canaryDone
				end

				if type(arg2) ~= "number" then
					return nil
				end
				repairQueue()
				return reportList[arg2]
			end,
			__len = function()
				repairQueue()
				return reportCount
			end,
		}

		reports = setmetatable({}, queueMeta)
		queueNewindex = queueMeta.__newindex
		queueIndex = queueMeta.__index
		queueLen = queueMeta.__len

		identityOf = function(arg)
			local ok2, result3, result4, result5, result6 = pcall(debug.info, arg, "sla")
			if ok2 then
				return tostring(result3)
					.. ":"
					.. tostring(result4)
					.. ":"
					.. tostring(result5)
					.. ":"
					.. tostring(result6)
			end
			return "?"
		end

		newindexIdentity = identityOf(queueNewindex)
		indexIdentity = identityOf(queueIndex)
		lenIdentity = identityOf(queueLen)
		appendIdentity = identityOf(appendReport)
		queueTamperReported = false

		checkQueue = function()
			if queueTamperReported then
				return
			end
			local str5

			if rawget(queueMeta, "__newindex") ~= queueNewindex then
				str5 = "swap"
			elseif rawget(queueMeta, "__index") ~= queueIndex then
				str5 = "swap"
			elseif rawget(queueMeta, "__len") ~= queueLen then
				str5 = "swap"
			elseif getmetatable(reports) ~= queueMeta then
				str5 = "table"
			elseif identityOf(queueNewindex) ~= newindexIdentity then
				str5 = "hook"
			elseif identityOf(queueIndex) ~= indexIdentity then
				str5 = "hook"
			elseif identityOf(queueLen) ~= lenIdentity then
				str5 = "hook"
			else
				str5 = nil
				if identityOf(appendReport) == appendIdentity then
					return
				end
				str5 = "hook"
			end

			queueTamperReported = true
			appendReport(encodeReport("4578:meta:" .. str5))
		end

		alreadyReported = {}

		reportViolation = function()
			local v37 = violation
			if type(v37) ~= "number" and type(v37) ~= "string" then
				return
			end
			local str5 = tostring(v37)
			if alreadyReported[str5] then
				return
			end
			local num = tonumber(v37)
			local ok2, result3

			if num then
				if (2301 > num or num > 2329) and num ~= 2361 then
					ok2 = nil
				else
					ok2, result3 = pcall(function()
						local localPlayer2 = game:GetService("Players").LocalPlayer
						local character = localPlayer2.Character
						local flag7

						if character then
							character = localPlayer2.Character:FindFirstChild("HumanoidRootPart")

							if character ~= nil then
								flag7 = (character.Position - Vector3.new(1500, 30, -1500)).Magnitude < 80
							else
								flag7 = nil
							end
						elseif character ~= nil then
							flag7 = (character.Position - Vector3.new(1500, 30, -1500)).Magnitude < 80
						else
							flag7 = nil
						end

						if flag7 then
							return flag7
						end
						return localPlayer2:GetNetworkPing() > 2.5
					end)
				end
			else
				ok2 = nil
			end

			if ok2 and result3 then
				return
			end
			alreadyReported[str5] = true
			reports[#reports + 1] = encodeReport(v37)
		end

		tokenAt = function(arg)
			return tokens[arg]
		end

		isExecutorEnv = function(arg)
			if arg.getgenv then
				return true
			end

			if arg.hookfunction then
				return true
			end

			if arg.identifyexecutor then
				return true
			end

			if arg.getexecutorname then
				return true
			end

			if arg.loadfile then
				return true
			end

			if arg.appendfile then
				return true
			end

			if arg.writefile then
				return true
			end

			if arg.restorefunction then
				return true
			end

			if arg.isexecutorclosure then
				return true
			end

			if arg.getgc then
				return true
			end

			if arg.getrenv then
				return true
			end

			if arg.getrawmetatable then
				return true
			end

			if arg.hookmetamethod then
				return true
			end

			if arg.newcclosure then
				return true
			end

			if arg.checkcaller then
				return true
			end

			if arg.setstack then
				return true
			end

			if arg.getstack then
				return true
			end

			if arg.getupvalue then
				return true
			end

			if arg.setupvalue then
				return true
			end

			if arg.getupvalues then
				return true
			end

			if arg.getconstant then
				return true
			end

			if arg.getconstants then
				return true
			end

			if arg.setconstant then
				return true
			end

			if arg.getproto then
				return true
			end

			if arg.getprotos then
				return true
			end

			if arg._G ~= _G then
				return true
			end

			local function fn36()
				return arg.game.HttpGet
			end

			if pcall(fn36) then
				return true
			end

			local function fn37()
				return arg.game.HttpPost
			end

			if pcall(fn37) then
				return true
			end
			return false
		end

		checkedEnvs = setmetatable({}, { __mode = "k" })

		checkEnv = function(arg)
			local now = os.clock()
			local v37 = checkedEnvs[arg]
			if v37 ~= nil and not (now - v37 >= 10) then
				return false
			end

			if isExecutorEnv(arg) then
				return true
			end
			checkedEnvs[arg] = now
			return false
		end

		isTampered = function()
			for i = 2, 11 do
				local ok2, result3 = pcall(getfenv, i)
				if not ok2 then
					break
				end

				if checkEnv(result3) then
					return true
				end
			end

			return false
		end

		guard = setmetatable({}, {
			__call = function(arg)
				for i = 1, 40 do
					local ok2, result3 = pcall(getfenv, i)

					if ok2 and isExecutorEnv(result3) then
						violation = 2132
						reportViolation()
						return
					end
				end

				local value = rawget(arg, "_")
				if value then
					return value
				end
				return 0
			end,
			__newindex = function(arg, arg2, arg3)
				for i = 1, 40 do
					local ok2, result3 = pcall(getfenv, i)

					if ok2 and isExecutorEnv(result3) then
						violation = 2133
						reportViolation()
						return
					end
				end

				rawset(arg, "_", arg3)
			end,
			__tostring = function()
				violation = 2134
				reportViolation()
			end,
		})

		wrapDeep = function(arg, arg2)
			for n41 = 1, 197 do
				arg = coroutine.wrap(arg)

				if n41 % 5 == 0 then
					task.wait()

					if arg2 then
						arg2()
					end
				end
			end

			return arg
		end

		tokenAt(3)

		isHeldElsewhere = function(arg)
			local obj4 = setmetatable({ {}, 1, "String", arg }, { __mode = "kv" })

			repeat
				task.wait()
			until not obj4[1]

			task.wait(0.2)
			if #obj4 ~= 3 then
				return true
			end

			if rawlen(obj4) ~= 3 then
				return true
			end
			return false
		end

		n40 = (n37 + 1112137534) % 4294967296 // 1
		tbl9 = {
			[pcall] = true,
			[xpcall] = true,
			[error] = true,
			[select] = true,
			[debug.info] = true,
			[table.unpack] = true,
		}

		fn35 = function()
			local v37 = debug.info(1, "s")

			for i = 2, 30 do
				local v38, v39 = debug.info(i, "sf")
				if v38 == nil then
					return nil
				end

				if v38 ~= "[C]" then
					if v38 ~= v37 then
						return nil
					end
					continue
				end

				if v39 and not tbl9[v39] then
					return v39
				end
			end

			return nil
		end

		fn30 = function(arg)
			local ok2, result3 = xpcall(function()
				if arg == "__index" then
					return game._
				end

				if arg == "__namecall" then
					game:_()
				end

				if arg ~= "__newindex" then
					return
				end
				game._ = nil
			end, function()
				return (fn35())
			end)

			return result3
		end

		watchedFunctions = {}
		ownSource = debug.info(1, "s")
		foreignFrame = false

		watchFunction = function(arg, arg2)
			if watchedFunctions[arg2] then
				return
			end
			local v37, v38, v39, v40 = debug.info(arg2, "sla")
			local env

			if v37 ~= "[C]" then
				env = getfenv(arg2)
			else
				env = nil
			end

			env = env or nil
			local v41 = watchedFunctions
			local tbl11 = {}
			local v42 = env and getmetatable(env)
			tbl11[1] = v37
			tbl11[2] = v38
			tbl11[3] = v39
			tbl11[4] = v40
			tbl11[5] = env
			tbl11[6] = v42
			v41[arg2] = tbl11
		end

		throwSentinel = function()
			error("sentinel", 1)
		end

		inspectStack = function(arg)
			local n41 = 1

			while true do
				local v37 = debug.info(n41, "s")

				if v37 then
					if v37 ~= "[C]" and v37 ~= ownSource then
						foreignFrame = true
						return arg
					end
					n41 += 1
				else
					break
				end
			end

			return arg
		end

		ok, sentinelTrace = xpcall(throwSentinel, inspectStack)
		foreignFrame = false

		for _, v37 in next, { throwSentinel, inspectStack, debug.info, getfenv, xpcall, getmetatable, rawequal } do
			watchFunction(243002126, v37)
		end

		local function fn36(arg2)
			return (arg2:gsub(".", function(arg3)
				return string.format("%02x", string.byte(arg3))
			end))
		end

		local function fn37(arg2)
			return (arg2:gsub("%x%x", function(arg3)
				return string.char(tonumber(arg3, 16))
			end))
		end

		local function fn38(arg2, arg3)
			local str5 = tostring(arg2)
			local v37 = bit32.bxor(2166136261, arg3)

			for i = 1, #str5 do
				local v38 = bit32.bxor(v37, string.byte(str5, i))
				local v39 = bit32.bxor(v38, bit32.lshift(v38, 13))
				local v40 = bit32.bxor(v39, bit32.rshift(v39, 7))
				v37 = bit32.bxor(v40, bit32.lshift(v40, 17))
			end

			return v37
		end

		local function fn39(arg, arg2, arg3, arg4, arg5)
			local n41 = bit32.bxor(arg3, arg2)

			if n41 == 0 then
				if arg4 ~= 0 then
					n41 = arg4 or 1
				else
					n41 = 1
				end
			end

			local v37 = table.create(#arg)

			for i = 1, #arg do
				local v38 = table.pack(bit32.lshift(n41, 13))
				v38.n = 2 + v38.n - 1
				table.move(v38, 1, v38.n, 2, v38)
				v38[1] = n41
				local v40 = bit32.bxor(table.unpack(v38, 1, v38.n))
				local v41 = table.pack(bit32.rshift(v40, 17))
				v41.n = 2 + v41.n - 1
				table.move(v41, 1, v41.n, 2, v41)
				v41[1] = v40
				local v43 = bit32.bxor(table.unpack(v41, 1, v41.n))
				local v44 = table.pack(bit32.lshift(v43, 5))
				v44.n = 2 + v44.n - 1
				table.move(v44, 1, v44.n, 2, v44)
				v44[1] = v43
				n41 = bit32.bxor(table.unpack(v44, 1, v44.n))
				local v46 = bit32.band(bit32.rshift(n41, 11), 255)
				v37[i] = string.char(bit32.bxor(string.byte(arg, i), v46))
			end

			local v38 = table.pack(table.concat(v37))
			if arg5 ~= 270119018 then
				return table.unpack(v38, 1, v38.n)
			end
			return table.unpack(v38, 1, v38.n)
		end

		local str5 = ""
		tokenAt(5)

		local function fn40(arg, arg2, arg3, arg4, arg5, arg6)
			local str6 = tostring(arg)

			if str6 ~= "table: 0xabb873cfc15081b0" then
				local tbl11 = {}
				local num = nil
				local num2 = nil

				for match in string.gmatch(str5, "[^\001]+") do
					if num then
						local num3 = tonumber(string.sub(match, 1, 8), 16)
						local v42 = fn39(fn37(string.sub(match, 9)), num3, num, num2, 270119018)
						if v42 ~= str6 then
							tbl11[#tbl11 + 1] = v42
							continue
						end
						return
					end

					num = tonumber(string.sub(match, 1, 8), 16)
					num2 = tonumber(string.sub(match, 9, 16), 16)
				end

				local n41 = math.random(1, 2147483647)
				local n42 = math.random(1, 2147483647)
				local n43 = math.random(1, 2147483647)
				tbl11[#tbl11 + 1] = str6
				local v42 = table.create(#tbl11 + 1)
				v42[1] = string.format("%08x%08x", n41, n42)

				for i = 1, #tbl11 do
					local v43 = fn38(tbl11[i], n43)
					local n44 = i + 1
					local str7 = string.format("%08x", v43)
					local v45 = table.pack(fn39(tbl11[i], v43, n41, n42, 270119018))
					v42[n44] = str7 .. fn36(table.unpack(v45, 1, v45.n))
				end

				str5 = table.concat(v42, "\001")
				table.clear(tbl11)
				table.clear(v42)
				if table.isfrozen(arg) then
					return
				end
				local tbl12 = {}

				for k, v43 in arg do
					tbl12[k] = v43
				end

				table.clear(arg)
				local setmetatable_ = setmetatable

				local tbl13 = {
					__metatable = "nil",
					__index = function(arg7, arg8)
						if not isTampered() then
							return tbl12[arg8]
						end
						violation = arg2
						reportViolation()
					end,
				}

				local function newindex2(arg7, arg8, arg9)
					if isTampered() then
						violation = arg3
						reportViolation()
						return
					end

					tbl12[arg8] = arg9
				end

				tbl13.__newindex = newindex2

				local function tostring_()
					if not isTampered() then
						return "table: 0xabb873cfc15081b0"
					end
					violation = arg4
					arg2(arg4)
					reportViolation()
					return "table: 0xabb873cfc15081b0"
				end

				tbl13.__tostring = tostring_
				setmetatable_(arg, tbl13)

				for _, v43 in next, tbl12 do
					if type(v43) == "function" and arg6 ~= "OnSaturday" then
						watchFunction(243002126, v43)
					end
				end

				return
			end
		end

		if fust then
			local n41 = n30 + v28
			local name = fust.GunControl.Name
			fn40(require(fust.GunControl), 5424, 5425, 5426, 467464877, name)
			local name2 = fust.Items.Name
			fn40(require(fust.Items), 5424, 5425, 5426, n41 + 59239458, name2)
			local name3 = fust.Features.Name
			fn40(require(fust.Features), 5424, 5425, 5426, n40 + 361960303, name3)
			local name4 = fust.WeaponSkins.Name
			fn40(require(fust.WeaponSkins), 5424, 5425, 5426, 467464877, name4)
			n30 = (n41 + 4037753269) % 4294967296 // 1
		end

		task.spawn(function()
			while true do
				task.wait(math.random(5, 15))
				foreignFrame = false
				local ok2, result3 = xpcall(throwSentinel, inspectStack)

				if ok2 then
					violation = 5427
					reportViolation()
				elseif foreignFrame then
					violation = 5427
					reportViolation()
				elseif result3 ~= sentinelTrace then
					violation = 5427
					reportViolation()
				end

				for k, v37 in next, watchedFunctions do
					local v38, v39, v40, v41 = debug.info(k, "sla")

					if v38 ~= v37[1] then
						violation = 5428
						reportViolation()
						break
					end

					if v39 ~= v37[2] then
						violation = 5428
						reportViolation()
						break
					end

					if v40 ~= v37[3] then
						violation = 5428
						reportViolation()
						break
					end

					if v41 ~= v37[4] then
						violation = 5428
						reportViolation()
						break
					end

					if v37[5] then
						local env = getfenv(k)

						if rawequal(env, v37[5]) then
							local v42 = v37[6]
							if rawequal(getmetatable(env), v42) then
								continue
							end
							violation = 5429
							reportViolation()
							break
						end

						violation = 5429
						reportViolation()
						break
					end
				end
			end
		end)

		local function fn41()
			if isTampered() then
				violation = 5124
				reportViolation()
				p100 = 0
				return
			end
		end

		task.spawn(function()
			while true do
				local v37 = table.pack(math.random(5, 15))

				if task.wait(table.unpack(v37, 1, v37.n)) then
					for k in next, watchedFunctions do
						if type(k) == "function" then
							xpcall(k, fn41)
						end
					end
				else
					break
				end
			end
		end)

		Players_ = Players
		ScriptContext_ = ScriptContext
		UserInputService_ = UserInputService
		RunService_ = RunService
		TestService_ = TestService
		ContentProvider_ = ContentProvider
		Stats_ = Stats
		gunControl = v29
		v20 = nil
		getToken = tokenAt
		guardedValue = guard
		wrapInCoroutines = wrapDeep
		isReferencedElsewhere = isHeldElsewhere
		v24 = fn30
		checkReportQueue = checkQueue
	end

	logService = LogService
	local index = v24("__index")
	local namecall = v24("__namecall")
	local newindex = v24("__newindex")
	local n32 = 0

	local function serverTime()
		local ok, result = pcall(workspace.GetServerTimeNow, workspace)
		if ok and type(result) == "number" and result == result and not (1 >= result) then
			n32 = result
			return result
		end
		return n32
	end

	sendStage("time-wait")
	local now = os.clock()

	while not (serverTime() > 1 or os.clock() - now > 30) do
		task.wait()
	end

	sendStage("time-ok")

	if not (n32 > 1) then
		n32 = os.time()
	end

	proof1 = serverTime() * 9224
	proof2 = serverTime() / 8123
	proof3 = serverTime() * 2642
	proof4 = serverTime() * 5891
	proof5 = serverTime() / 9321
	proof6 = serverTime() * 5213
	proof7 = serverTime() * 9312
	proof8 = serverTime() * 2415
	local n34 = serverTime() / 7819
	proof10 = serverTime() * 9482
	proof11 = serverTime() * 5812
	proof12 = serverTime() * 2414
	local n35 = serverTime() / 5891
	proof14 = serverTime() * 8289
	proof15 = serverTime() * 8531
	proof16 = serverTime() * 5312
	proof17 = serverTime() / 8351
	proof18 = serverTime() * 8453
	proof19 = serverTime() * 5102
	proof20 = serverTime() / 5832
	proof21 = serverTime() * 6921
	local n37 = serverTime() * 3912
	local n38 = serverTime() * 5321
	local Lighting = game:GetService("Lighting")
	local sky = Lighting:FindFirstChildOfClass("Sky")
	local v26 = nil
	local tbl3

	if sky then
		tbl3 = { sky.SkyboxBk, sky.SkyboxDn, sky.SkyboxFt, sky.SkyboxLf, sky.SkyboxRt, sky.SkyboxUp }
	else
		tbl3 = v26
	end

	debug.info(task.spawn, "s")
	local mouseEnabled = UserInputService_.MouseEnabled
	local keyboardEnabled = UserInputService_.KeyboardEnabled
	local n39 = 0

	for _, v27 in Lighting:GetChildren() do
		if v27:IsA("BlurEffect") and v27.Name ~= "Blur" and v27.Name ~= "DeathUI" then
			n39 += 1
		end
	end

	local shadowSoftness = Lighting.ShadowSoftness
	local geographicLatitude = Lighting.GeographicLatitude
	local atmosphere = Lighting:FindFirstChildOfClass("Atmosphere")
	local density

	if atmosphere then
		density = atmosphere.Density
	else
		density = 0.3
	end

	local flag2 = not (Lighting:FindFirstChildOfClass("SunRaysEffect") == nil)
	local flag3 = not (Lighting:FindFirstChildOfClass("DepthOfFieldEffect") == nil)
	local n40 = math.min(density, 0.22) * 0.25
	local tbl4 = {
		{ 0, 0.55 },
		{ 4.6, 0.55 },
		{ 5.4, 0.6 },
		{ 6.2, 0.9 },
		{ 7.5, 1.0404 },
		{ 10.5, 1.08 },
		{ 14, 1.08 },
		{ 16.6, 1.0404 },
		{ 17.8, 0.9 },
		{ 18.5, 0.6 },
		{ 19.4, 0.55 },
		{ 24, 0.55 },
	}
	local tbl5 = { -0.1, 0, 0.1 }

	local function fn14(arg, arg2)
		if not (0 > arg.lk) then
			return arg.lk % 24
		end

		if not (arg.cs >= 0) then
			return nil
		end
		local n41 = math.max(arg.cy, 60)
		local ds = arg.ds
		local ns = arg.ns
		local n42 = (ns - ds) % 24
		local n43 = 24 - n42
		local n44 = n41 * n42 / (n42 + n43 / math.max(arg.sp, 0.1))
		local n45 = n41 - n44
		local n46 = (arg2 - arg.cs) % n41
		local n47

		if n46 >= n44 then
			n47 = ns + n43 * (n46 - n44) / n45
		else
			n47 = ds + n42 * n46 / n44
		end

		return n47 % 24
	end

	local function hourDistance(arg, arg2)
		local n41 = math.abs(arg - arg2) % 24
		return math.min(n41, 24 - n41)
	end

	local tbl6 = {}

	local function fn16(arg, arg2)
		if not arg2 then
			tbl6[arg] = nil
			return false
		end
		local v28 = tbl6[arg]
		if v28 ~= nil then
			return v28 < clockNow
		end
		tbl6[arg] = clockNow
		return false
	end

	local function fn17(arg, arg2)
		local tbl7 = { #tbl4 - 1 + 0, 0, 1, nil, nil }

		for n41 = 1, tbl7[1] do
			local v30 = tbl4[n41]
			local v31 = tbl4[n41 + 1]
			if v30[1] > arg2 or arg2 > v31[1] then
				continue
			end
			local n42

			if v30[1] >= v31[1] then
				n42 = 0
			else
				n42 = (arg2 - v30[1]) / (v31[1] - v30[1])
			end

			return arg * (v30[2] + (v31[2] - v30[2]) * (n42 * n42 * (3 - 2 * n42)))
		end

		return arg * 0.55
	end

	local function fn18(arg, arg2)
		local n41 = arg * 1.08

		if arg2 then
			n41 = 0

			for _, v28 in tbl5 do
				local v29 = fn17(arg, (arg2 + v28) % 24)

				if not (n41 >= v29) then
					n41 = v29
				end
			end
		end

		return n41 * 1.08 * 1.02 + 0.05
	end

	local function fn19(arg)
		return math.max(3.3, arg + 0.4)
	end

	local function fn20(arg)
		if arg then
			return math.max(0.62, arg.a) + 0.04
		end
		return 0.8
	end

	local function fn21(arg)
		if arg then
			return math.max(0.651, math.min(1, arg.o * 1.22)) + 0.04
		end
		return 0.8
	end

	sendStage("part-1")
	local obj2 = setmetatable({}, { __mode = "kv" })
	local v28 = getmetatable(obj2)
	local proxy = newproxy(true)
	local v29 = getmetatable(proxy)
	local n41 = 0
	getToken(7)

	v29.__tostring = function()
		local n42 = 2

		while true do
			local ok, result = pcall(getfenv, n42)

			if ok then
				if isExecutorEnv(result) then
					violation = 2100
					reportViolation()
					return ""
				end

				n42 += 1
			else
				break
			end
		end

		return ""
	end

	getToken(1)

	task.spawn(function()
		n41 += 1

		while task.wait(6) do
			loopTicks[1] = loopTicks[1] + 1
			local flag4 = false

			if workspace:FindFirstChild("ReachOutlineEdge") then
				violation = 1387
				reportViolation()
			else
				local flag5 = false

				task.spawn(function()
					flag5 = true

					if isReferencedElsewhere(game:GetService("CoreGui")) then
						violation = 6767
						reportViolation()
						flag4 = true
						return
					end
				end)

				repeat
					task.wait()
				until flag5

				if flag4 then
				else
					proof5 = serverTime() / 9321
				end
			end
		end
	end)

	getToken(2)

	task.spawn(function()
		n41 += 1

		UserInputService_.TextBoxFocused:Connect(function(arg)
			local playerGui = localPlayer:FindFirstChildOfClass("PlayerGui")
			local ok, result = pcall(arg.IsDescendantOf, arg, playerGui)
			if ok and result then
				return
			end

			local ok2, result2 = pcall(function()
				return arg.Name
			end)

			if ok2 then
				if result2 ~= "Input" then
					return
				end
				violation = 5214
				reportViolation()
				return
			end
		end)

		local n43 = 0

		while task.wait(4) do
			if RunService_:IsStudio() then
				proof3 = serverTime() * 2642
				continue
			end

			if game:FindService("VirtualInputManager") then
				if not (n43 >= 15) then
					return
				end
				violation = 8965
				reportViolation()
				return
			end

			local ok, result = pcall(function()
				local localPlayer2 = game:GetService("Players").LocalPlayer
				localPlayer2 = localPlayer2 and localPlayer2.Character
				local flag4 = game:IsLoaded() and localPlayer2 ~= nil
				if flag4 then
					return localPlayer2:FindFirstChildOfClass("Humanoid") ~= nil
				end
				return flag4
			end)

			if ok and result then
				n43 += 1
			end

			proof3 = serverTime() * 2642
		end
	end)

	getToken(3)

	task.spawn(function()
		n41 += 1

		while task.wait(2) do
			local env = getfenv(1)

			if env.filtergc then
				violation = 2023
				reportViolation()
			end

			if env.setrawmetatable then
				violation = 2024
				reportViolation()
			end

			if pcall(loadstring, "") then
				violation = 6563
				reportViolation()
				return
			end

			local function fn24()
				return game.HttpGet
			end

			if pcall(fn24) then
				violation = 8722
				reportViolation()
				return
			end

			local function fn25()
				return game.HttpPost
			end

			if pcall(fn25) then
				violation = 1281
				reportViolation()
				return
			end

			local env2 = getfenv(1)

			if env2.identifyexecutor then
				violation = 2001
				reportViolation()
				return
			end

			if env2.loadfile then
				violation = 2002
				reportViolation()
				return
			end

			if env2.restorefunction then
				violation = 2003
				reportViolation()
				return
			end

			if env2.appendfile then
				violation = 2004
				reportViolation()
				return
			end

			if env2.isexecutorclosure then
				violation = 2005
				reportViolation()
				return
			end

			if env2.getgc then
				violation = 2006
				reportViolation()
				return
			end

			if env2.getgenv then
				violation = 2007
				reportViolation()
				return
			end

			if env2.hookmetamethod then
				violation = 2008
				reportViolation()
				return
			end

			if env2.checkcaller then
				violation = 2009
				reportViolation()
				return
			end

			if env2.setstack then
				violation = 2011
				reportViolation()
				return
			end

			if env2.getstack then
				violation = 2012
				reportViolation()
				return
			end

			if env2.getupvalue then
				violation = 2013
				reportViolation()
				return
			end

			if env2.setupvalue then
				violation = 2014
				reportViolation()
				return
			end

			if env2.getupvalues then
				violation = 2015
				reportViolation()
				return
			end

			if env2.getconstants then
				violation = 2016
				reportViolation()
				return
			end

			if env2.getproto then
				violation = 2017
				reportViolation()
				return
			end

			if env2.gethui then
				violation = 2018
				reportViolation()
				return
			end

			if env2.cloneref then
				violation = 2019
				reportViolation()
				return
			end

			if env2.getnilinstances then
				violation = 2020
				reportViolation()
				return
			end

			if env2.firesignal then
				violation = 2021
				reportViolation()
				return
			end

			if env2.sethiddenproperty then
				violation = 2022
				reportViolation()
				return
			end

			proof2 = serverTime() / 8123
		end
	end)

	task.spawn(function()
		n41 += 1

		local function fn24()
			proof1 = serverTime() * 9224
		end

		while task.wait(2) do
			local ok, result = pcall(wrapInCoroutines(xpcall, fn24))
			local ok2, result2 = pcall(wrapInCoroutines(task.spawn, fn24))
			local ok3, result3 = pcall(wrapInCoroutines(getfenv, fn24))
			local ok4, result4 = pcall(wrapInCoroutines(debug.info, fn24))
			local ok5, result5 = pcall(wrapInCoroutines(type, fn24))

			if result ~= "missing argument #2 to 'xpcall' (function expected)" then
				violation = 1463
				reportViolation()
				return
			end

			if result2 ~= "invalid argument #1 to 'spawn' (function or thread expected)" then
				violation = 7422
				reportViolation()
				return
			end

			if result3 ~= "invalid argument #1 to 'getfenv' (invalid level)" then
				violation = 4570
				reportViolation()
				return
			end

			if result4 ~= "invalid argument #1 to 'info' (function or level expected)" then
				violation = 1235
				reportViolation()
				return
			end

			if result5 ~= "missing argument #1" then
				violation = 5345
				reportViolation()
				return
			end

			proof1 = serverTime() * 9224
		end
	end)

	task.spawn(function()
		n41 += 1

		local function fn24()
			proof4 = serverTime() * 5891
		end

		while task.wait(2) do
			proof4 = serverTime() * 5891
		end
	end)

	task.spawn(function()
		n41 += 1
		local now2 = os.clock()
		local n44 = 0
		local v30 = nil
		local n45 = 0

		while task.wait(0.25) do
			local join = false
			loopTicks[2] = loopTicks[2] + 1
			local v31 = string.char(0)
			local ok, result = pcall(collectgarbage, "count" .. v31 .. "a" .. math.random(1, 1000))
			local ok2, result2 = pcall(collectgarbage, "count")
			local ok3, result3 = pcall(gcinfo)

			if ok then
				if ok2 then
					if ok3 then
						if type(result) ~= "number" then
							n44 = 0
							join = true
						elseif type(result2) ~= "number" then
							n44 = 0
							join = true
						elseif type(result3) ~= "number" then
							n44 = 0
							join = true
						else
							local join2 = false

							if math.min(result, result2, result3) ~= math.max(result, result2, result3) then
								local n46 = n44 + 1

								if 14 > n46 then
									n44 = n46
									join2 = true
								else
									violation = 7720
									reportViolation()
								end
							else
								n44 = 0
								join2 = true
							end

							if join2 then
								if v30 then
									local join3 = false
									local join4 = false
									local n46 = result2 - v30

									if 15 > os.clock() - now2 then
										if 21000 > n46 then
											join4 = true
										else
											join3 = true
										end
									elseif 15000 > n46 then
										join4 = true
									else
										join3 = true
									end

									if join3 then
										local n47 = n45 + 1

										if 3 > n47 then
											v30 = result2
											n45 = n47
											join = true
										else
											violation = 7723
											reportViolation()
										end
									end

									if join4 then
										n45 = 0
										v30 = result2
										join = true
									end
								else
									v30 = result2
									join = true
								end
							end
						end
					else
						n44 = 0
						join = true
					end
				else
					n44 = 0
					join = true
				end
			else
				n44 = 0
				join = true
			end

			if join then
				if pcall(collectgarbage, v31 .. "count") then
					violation = 7721
					reportViolation()
				elseif pcall(collectgarbage) then
					violation = 7722
					reportViolation()
				else
					proof6 = serverTime() * 5213
				end
			end
		end
	end)

	getToken(7)

	task.spawn(function()
		n41 += 1

		while task.wait(3) do
			if getmetatable(obj2) ~= v28 then
				violation = 2140
				reportViolation()
				return
			end

			local flag4 = false

			for k, v30 in next, v28 do
				if k == "__mode" and v30 == "kv" then
					flag4 = true
				end
			end

			if flag4 then
				proof8 = serverTime() * 2415
				continue
			end
			violation = 2140
			reportViolation()
			return
		end
	end)

	task.spawn(function()
		n41 += 1

		while task.wait(2.5) do
			local env = getfenv(1)

			if env ~= getfenv(1) then
				violation = 2110
				reportViolation()
				return
			end

			if type(getmetatable(env)) ~= "string" then
				violation = 2111
				reportViolation()
				return
			end

			if getmetatable(env) ~= "The metatable is locked" then
				violation = 2111
				reportViolation()
				return
			end

			xpcall(function()
				return game["\000OrTfwuJj"]
			end, function(arg)
				if type(arg) ~= "string" then
					violation = 2080
					reportViolation()
					return
				end

				if string.find(arg, "is not a valid member of DataModel") then
					return
				end
				violation = 2080
				reportViolation()
			end)

			if
				xpcall(function()
					game.PlaceId = game.PlaceId
				end, function(arg)
					if type(arg) ~= "string" then
						violation = 2090
						reportViolation()
						return
					end

					if string.find(arg, "Property is read only") then
						return
					end
					violation = 2090
					reportViolation()
				end)
			then
				violation = 2090
				reportViolation()
				return
			end

			if violation ~= guardedValue() then
				return
			end
			proof7 = serverTime() * 9312
		end
	end)

	local v30 = Random.new()
	getToken(4)

	task.spawn(function()
		n41 += 1
		local v31 = violation

		while task.wait(5) do
			if v31 == violation then
				violation = v30:NextNumber(1, 9999)
				guardedValue[math.random(1, 99)] = violation
				v31 = violation
			end
		end
	end)

	getToken(1)

	task.spawn(function()
		n41 += 1

		while task.wait(2) do
			loopTicks[3] = loopTicks[3] + 1

			local ok, result = pcall(function()
				Instance.new("RemoteEvent").FireServer()
			end)

			if ok then
				violation = 2150
				reportViolation()
			elseif result then
				if string.find(result, "Expected ':' not '.' calling member function FireServer") then
					local ok2, result2 = pcall(TestService_.RunAsync, TestService_)

					if ok2 then
						violation = 2050
						reportViolation()
					elseif type(result2) ~= "string" then
						violation = 2050
						reportViolation()
					end
				else
					violation = 2150
					reportViolation()
				end
			end
		end
	end)

	getToken(2)

	task.spawn(function()
		n41 += 1

		while task.wait(10) do
			loopTicks[4] = loopTicks[4] + 1
			local sky2 = Lighting:FindFirstChildOfClass("Sky")

			if sky or not sky2 then
				if sky or sky2 then
					if sky2 then
						if tbl3 and sky2.SkyboxBk ~= tbl3[1] then
							violation = 2308
							reportViolation()
						else
							proof14 = serverTime() * 8289
						end
					else
						violation = 2306
						reportViolation()
					end

					continue
				end

				proof14 = serverTime() * 8289
			else
				violation = 2307
				reportViolation()
			end
		end
	end)

	getToken(3)

	task.spawn(function()
		n41 += 1

		while task.wait(5) do
			tostring(proxy)
			proof15 = serverTime() * 8531
		end
	end)

	getToken(4)

	task.spawn(function()
		n41 += 1

		while _G.Loading ~= nil or _G.Loading == false or not localPlayer.Character do
			task.wait(0.1)
			proof16 = serverTime() * 5312
		end

		local n46 = serverTime() + 100

		localPlayer.CharacterAdded:Connect(function()
			n46 = serverTime() + 100
		end)

		local now2 = os.clock()
		local n47 = -100

		local function fn24(arg)
			local loadingScreen = localPlayer.PlayerGui:FindFirstChild("LoadingScreen")
			if loadingScreen and loadingScreen:IsA("ScreenGui") and loadingScreen.Enabled then
				return true
			end
			local humanoid = arg:FindFirstChildOfClass("Humanoid")
			if not humanoid then
				return true
			end

			if not (humanoid.Health > 0) then
				return true
			end
			local playerGui = localPlayer.PlayerGui
			if playerGui:FindFirstChild("InstaPicLive") then
				return true
			end

			if playerGui:FindFirstChild("GraphicsBenchmark") then
				return true
			end

			if playerGui:FindFirstChild("PictureMode") then
				return true
			end

			if localPlayer:GetAttribute("OnCourt") == true then
				n47 = os.clock()
			end

			if localPlayer.PlayerGui:FindFirstChild("CharacterCreation") then
				return true
			end

			if localPlayer:GetAttribute("IntroDone") ~= true and not (os.clock() - now2 >= 300) then
				return true
			end

			if localPlayer:GetAttribute("Seated") == true then
				return true
			end

			if localPlayer:GetAttribute("UiWindowOpen") == true then
				return true
			end

			if localPlayer:GetAttribute("HotbarHidden") == true then
				return true
			end

			if localPlayer:GetAttribute("InShopRoom") == true then
				return true
			end

			if localPlayer:GetAttribute("Spectating") == true then
				return true
			end

			if localPlayer:GetAttribute("InCall") == true then
				return true
			end

			if localPlayer:GetAttribute("InventoryOpen") == true then
				return true
			end

			if arg:GetAttribute("Ragdolled") == true then
				return true
			end

			if arg:GetAttribute("IsDunking") ~= true then
				return os.clock() - n47 < 4
			end
			return true
		end

		local flag4 = false

		while task.wait(1) do
			loopTicks[5] = loopTicks[5] + 1
			local v31 = serverTime()

			if workspace.CurrentCamera then
				if 110 >= workspace.CurrentCamera.FieldOfView then
					if workspace.CurrentCamera.FieldOfView >= 5 then
						local character = localPlayer.Character

						if character then
							local humanoid = character:FindFirstChildOfClass("Humanoid")
							local humanoidRootPart = character:FindFirstChild("HumanoidRootPart")

							if not humanoid then
								humanoidRootPart = nil
							end

							if humanoidRootPart and humanoid.Health > 0 then
								local dead = Enum.HumanoidStateType.Dead

								if humanoid:GetState() ~= dead then
									if flag4 then
										if n46 > v31 then
											flag4 = true
										elseif characterNotReady then
											flag4 = true
										elseif loopNotReady then
											flag4 = true
										elseif fn24(character) then
											flag4 = true
										else
											local magnitude = (
												workspace.CurrentCamera.CFrame.Position - humanoidRootPart.Position
											).Magnitude

											if math.max(50, localPlayer.CameraMaxZoomDistance + 15) >= magnitude then
												flag4 = true
											else
												flag4 = true
											end
										end
									else
										n46 = math.max(n46, v31 + 100)

										if n46 > v31 then
											proof16 = serverTime() * 5312
											flag4 = true
										else
											if characterNotReady then
												flag4 = true
											elseif loopNotReady then
												flag4 = true
											elseif fn24(character) then
												flag4 = true
											else
												local magnitude = (
													workspace.CurrentCamera.CFrame.Position - humanoidRootPart.Position
												).Magnitude

												if
													math.max(50, localPlayer.CameraMaxZoomDistance + 15) >= magnitude
												then
													flag4 = true
												else
													flag4 = true
												end
											end

											proof16 = serverTime() * 5312
										end

										continue
									end
								else
									flag4 = false
								end
							else
								flag4 = false
								proof16 = serverTime() * 5312
								continue
							end

							proof16 = serverTime() * 5312
							continue
						else
							proof16 = serverTime() * 5312
							flag4 = false
						end
					else
						violation = "2331:" .. math.floor(workspace.CurrentCamera.FieldOfView + 0.5)
						reportViolation()
					end
				else
					violation = "2330:" .. math.floor(workspace.CurrentCamera.FieldOfView + 0.5)
					reportViolation()
				end

				continue
			end

			proof16 = serverTime() * 5312
		end
	end)

	getToken(5)

	task.spawn(function()
		n41 += 1

		while task.wait(6) do
			if game:FindService("AppUpdateService\000") then
				violation = 2210
				reportViolation()
				return
			end

			if game:FindService("AccountService\000") then
				violation = 2211
				reportViolation()
				return
			end

			if game:FindService("OmniRecommendationsService\000") then
				violation = 2212
				reportViolation()
				return
			end

			local v31 = game:FindService("UGCValidationService\000")

			if v31 and not RunService_:IsStudio() then
				violation = 2213
				reportViolation()
				return
			end

			if game:FindService("HttpService\000") then
				proof17 = serverTime() / 8351
				continue
			end
			violation = 2214
			reportViolation()
			return
		end
	end)

	getToken(6)

	task.spawn(function()
		n41 += 1
		local n46 = -100
		local obj3 = setmetatable({}, { __mode = "k" })

		local function fn24(arg)
			if arg:IsA("BodyVelocity") then
				return arg.MaxForce.Magnitude == 0
			end

			if arg:IsA("BodyPosition") then
				return arg.MaxForce.Magnitude == 0
			end

			if arg:IsA("BodyGyro") then
				return arg.MaxTorque.Magnitude == 0
			end

			if arg:IsA("BodyAngularVelocity") then
				return arg.MaxTorque.Magnitude == 0
			end

			if arg:IsA("BodyForce") then
				return arg.Force.Magnitude == 0
			end

			if arg:IsA("BodyThrust") then
				return arg.Force.Magnitude == 0
			end

			if not arg:IsA("LinearVelocity") then
				return false
			end

			if arg.ForceLimitMode ~= Enum.ForceLimitMode.PerAxis then
				return arg.MaxForce == 0
			end
			return arg.MaxAxesForce.Magnitude == 0
		end

		local function fn25(arg, arg2)
			local maxForce

			pcall(function()
				if arg:IsA("BodyVelocity") then
					maxForce = arg.MaxForce
					return
				end

				if arg:IsA("BodyPosition") then
					maxForce = arg.MaxForce
					return
				end

				if arg:IsA("BodyGyro") then
					maxForce = arg.MaxTorque
					return
				end

				if arg:IsA("BodyAngularVelocity") then
					maxForce = arg.MaxTorque
					return
				end

				if arg:IsA("BodyForce") then
					maxForce = arg.Force
					return
				end

				if arg:IsA("BodyThrust") then
					maxForce = arg.Force
					return
				end

				if arg:IsA("VectorForce") then
					maxForce = arg.Force
					return
				end

				if arg:IsA("LinearVelocity") then
					local maxAxesForce

					if arg.ForceLimitMode ~= Enum.ForceLimitMode.PerAxis then
						maxAxesForce = nil
					else
						maxAxesForce = arg.MaxAxesForce
					end

					maxForce = maxAxesForce or Vector3.one * arg.MaxForce
					return
				end
			end)

			local str4

			if maxForce then
				local str5

				if maxForce.X ~= 0 then
					str5 = "x"
				else
					str5 = ""
				end

				local str6

				if maxForce.Y ~= 0 then
					str6 = "y"
				else
					str6 = ""
				end

				local str7

				if maxForce.Z ~= 0 then
					str7 = "z"
				else
					str7 = ""
				end

				str4 = str5 .. str6 .. str7

				if str4 == "" then
					str4 = "none"
				end
			else
				str4 = "?"
			end

			local str5 = string.sub(arg.ClassName, 1, 14)
			local n47 = math.floor(math.min(arg2, 999))
			local str6

			if localPlayer:GetAttribute("HasBall") ~= true then
				str6 = ""
			else
				str6 = ":HB"
			end

			return str5 .. ":" .. str4 .. ":c" .. n47 .. str6
		end

		local CourtRegistry = nil
		local flag4 = false

		local function fn26(arg)
			if not flag4 then
				flag4 = true

				pcall(function()
					CourtRegistry = require(
						game:GetService("ReplicatedStorage")
							:WaitForChild("Basketball", 5)
							:WaitForChild("Modules", 5)
							:WaitForChild("CourtRegistry", 5)
					)
				end)
			end

			if not CourtRegistry then
				return false
			end

			local ok, result = pcall(function()
				for _, v31 in ipairs(CourtRegistry.GetAllCourts()) do
					local courtBounds = v31:FindFirstChild("CourtBounds")

					if courtBounds and courtBounds:IsA("BasePart") then
						local v32 = courtBounds.CFrame:PointToObjectSpace(arg)
						local n47 = courtBounds.Size / 2
						local n48 = n47.X + 6
						if math.abs(v32.X) > n48 then
							continue
						end
						local n49 = n47.Y + 6
						if math.abs(v32.Y) > n49 then
							continue
						end
						local n50 = n47.Z + 6
						if math.abs(v32.Z) > n50 then
							continue
						end
						return true
					end
				end

				return false
			end)

			if ok then
				return result == true
			end
			return ok
		end

		local function fn27(arg, arg2)
			if arg:IsA("VectorForce") and arg.Name == "MoonGravity" then
				local force = arg.Force
				local parent = arg.Parent

				if force.X == 0 and force.Z == 0 and (force.Y >= 0 and parent and parent:IsA("BasePart")) then
					local n47 = 35

					pcall(function()
						n47 = game:GetService("ReplicatedStorage").Basketball:GetAttribute("Gravity") or 35
					end)

					local n48 = parent.AssemblyMass * math.max(workspace.Gravity - n47, 0) * 1.05 + 1
					if not (n48 ~= n48 or n48 >= math.huge or force.Y > n48) and fn26(parent.Position) then
						return true
					end
				end
			end

			if arg:IsA("VectorForce") and arg.Name == "MoonGravity" then
				local force = arg.Force
				local parent = arg.Parent

				if
					force.X == 0
					and force.Z == 0
					and (not (force.Y < 0) and parent and parent:IsA("BasePart"))
					and not (force.Y > parent.AssemblyMass * workspace.Gravity)
				then
					local v31 = obj3[arg]
					if not v31 then
						obj3[arg] = os.clock()
						return true
					end

					if not (os.clock() - v31 >= 3) then
						return true
					end
				end
			end

			if arg:IsA("LinearVelocity") and arg.Name == "GunShove" then
				local v31 = obj3[arg]
				if not v31 then
					obj3[arg] = os.clock()
					return true
				end

				if not (os.clock() - v31 >= 1.5) then
					return true
				end
			end

			if fn24(arg) then
				return true
			end

			if arg:IsA("BodyGyro") and arg.MaxTorque.X == 0 and arg.MaxTorque.Z == 0 then
				return true
			end

			if not (os.clock() - n46 > 20) then
				if arg:IsA("BodyVelocity") and arg.MaxForce.Y == 0 then
					return true
				end

				if arg:IsA("LinearVelocity") and arg.ForceLimitMode == Enum.ForceLimitMode.PerAxis then
					if arg.MaxAxesForce.Y == 0 then
						return true
					end
				end
			end

			if not (os.clock() - n46 <= 4) then
				return false
			end

			if arg:IsA("BodyVelocity") then
				return arg.MaxForce.Y == 0
			end

			if arg:IsA("LinearVelocity") then
				local flag5 = arg.ForceLimitMode == Enum.ForceLimitMode.PerAxis
				if flag5 then
					return arg.MaxAxesForce.Y == 0
				end
				return flag5
			end

			if arg:IsA("BodyGyro") then
				local flag5 = arg.MaxTorque.X == 0
				if flag5 then
					return arg.MaxTorque.Z == 0
				end
				return flag5
			end

			if arg:IsA("BodyPosition") then
				local flag5 = arg.MaxForce.X == 0 and arg.MaxForce.Z == 0
				if flag5 then
					return arg2:GetAttribute("IsDunking") == true
				end
				return flag5
			end

			if not arg:IsA("VectorForce") then
				return false
			end
			local force = arg.Force
			local flag5 = arg.Name == "MoonGravity" and force.X == 0 and force.Z == 0
			if flag5 then
				return force.Y >= 0
			end
			return flag5
		end

		while task.wait(1) do
			loopTicks[6] = loopTicks[6] + 1
			local character = localPlayer.Character

			if localPlayer:GetAttribute("OnCourt") == true or localPlayer:GetAttribute("HasBall") == true then
				n46 = os.clock()
			end

			local humanoidRootPart

			if character then
				humanoidRootPart = character:FindFirstChild("HumanoidRootPart")
			else
				humanoidRootPart = nil
			end

			if humanoidRootPart and os.clock() - n46 > 4 then
				for _, v31 in humanoidRootPart:GetChildren() do
					if
						(
							v31:IsA("BodyGyro")
							or v31:IsA("BodyVelocity")
							or v31:IsA("BodyForce")
							or v31:IsA("BodyAngularVelocity")
							or v31:IsA("BodyPosition")
							or v31:IsA("BodyThrust")
							or v31:IsA("AlignPosition")
							or v31:IsA("AlignOrientation")
							or v31:IsA("LinearVelocity")
							or v31:IsA("AngularVelocity")
							or v31:IsA("VectorForce")
							or v31:IsA("Torque")
						)
						and not characterNotReady
						and not loopNotReady
						and not fn27(v31, character)
					then
						violation = "2340:" .. fn25(v31, os.clock() - n46)
						reportViolation()
					end
				end
			end

			proof18 = serverTime() * 8453
		end
	end)

	getToken(7)

	task.spawn(function()
		n41 += 1

		while task.wait(10) do
			local flag4 = not mouseEnabled

			if mouseEnabled then
				if UserInputService_.MouseEnabled == false then
					continue
				end
			elseif not flag4 then
				continue
			end

			if keyboardEnabled then
				if UserInputService_.KeyboardEnabled ~= false then
					proof19 = serverTime() * 5102
				end
			else
				proof19 = serverTime() * 5102
			end
		end
	end)

	getToken(8)

	task.spawn(function()
		n41 += 1

		while task.wait(5) do
			local ok, result = pcall(function()
				return localPlayer:GetNetworkPing()
			end)

			if ok and type(result) == "number" and not (result >= 0) then
				violation = 2361
				reportViolation()
				return
			end

			proof20 = serverTime() / 5832
		end
	end)

	getToken(1)

	task.spawn(function()
		n41 += 1

		while task.wait(1) do
			local g

			if v20 then
				g = v20.g
			else
				g = 196.2
			end

			if fn16("grav", math.abs(workspace.Gravity - g) > 5) then
				violation = 2300
				reportViolation()
				return
			end

			proof10 = serverTime() * 9482
		end
	end)

	getToken(2)

	task.spawn(function()
		n41 += 1
		local flag4 = false

		while task.wait(1) do
			if characterNotReady then
				tbl6.clk = nil
			elseif loopNotReady then
				tbl6.clk = nil
			else
				local v31 = v20
				local ambient = Lighting.Ambient

				if math.max(ambient.R, ambient.G, ambient.B) > fn20(nil) then
					violation = 2301
					reportViolation()
					return
				end

				local outdoorAmbient = Lighting.OutdoorAmbient

				if math.max(outdoorAmbient.R, outdoorAmbient.G, outdoorAmbient.B) > fn21(nil) then
					violation = 2302
					reportViolation()
					return
				end

				if not (1000000 >= Lighting.FogEnd) then
					violation = 2304
					reportViolation()
					return
				end

				local v32

				if v31 then
					v32 = fn14(nil, serverTime())

					if Lighting.Brightness > fn18(v31.b, nil) then
						violation = 2305
						reportViolation()
						return
					end

					if flag4 then
						if fn16("br", Lighting.Brightness > fn18(v31.b, v32)) then
							violation = 2305
							reportViolation()
							return
						end

						if Lighting.ExposureCompensation > fn19(v31.e) then
							violation = 2310
							reportViolation()
							return
						end
					elseif 0.02 * v31.b >= math.abs(Lighting.Brightness - v31.b) then
						if Lighting.ExposureCompensation > fn19(v31.e) then
							violation = 2310
							reportViolation()
							return
						end
					else
						if fn16("br", Lighting.Brightness > fn18(v31.b, v32)) then
							violation = 2305
							reportViolation()
							return
						end

						flag4 = true

						if Lighting.ExposureCompensation > fn19(v31.e) then
							violation = 2310
							reportViolation()
							return
						end
					end
				else
					v32 = nil
				end

				if not (0.95 >= Lighting.EnvironmentDiffuseScale) then
					violation = 2311
					reportViolation()
					return
				end

				if not (Lighting.EnvironmentDiffuseScale >= 0.2) then
					violation = 2311
					reportViolation()
					return
				end

				if not (1 >= Lighting.EnvironmentSpecularScale) then
					violation = 2312
					reportViolation()
					return
				end

				if not (Lighting.EnvironmentSpecularScale >= 0.1) then
					violation = 2312
					reportViolation()
					return
				end

				if not (0.05 >= math.abs(Lighting.ShadowSoftness - shadowSoftness)) then
					violation = 2313
					reportViolation()
					return
				end

				if not (0.5 >= math.abs(Lighting.GeographicLatitude - geographicLatitude)) then
					violation = 2314
					reportViolation()
					return
				end

				if atmosphere then
					local atmosphere2 = Lighting:FindFirstChildOfClass("Atmosphere")

					if atmosphere2 then
						tbl6.cm = nil
						local n46 = n40

						if v31 then
							n46 = n40

							if not (v31.d < 0) then
								n46 = 0.85 * math.min(v31.d, 0.3)
							end
						end

						if n46 > atmosphere2.Density then
							violation = 2315
							reportViolation()
							return
						end
					else
						local ok, result = pcall(function()
							local flag5 = game:GetService("Players").LocalPlayer:GetAttribute("InCarMenu") == true
							if flag5 then
								return Lighting:FindFirstChild("CarStageFocus") ~= nil
							end
							return flag5
						end)

						local flag5 = false

						if not ok or result ~= true then
							violation = 2316
							reportViolation()
							return
						end

						if Lighting.FogEnd > 500 then
							tbl6.cm = (tbl6.cm or 0) + 1
							flag5 = tbl6.cm <= 3
						else
							tbl6.cm = nil
							flag5 = true
						end

						if not flag5 then
							violation = 2316
							reportViolation()
							return
						end
					end
				end

				if flag2 and not Lighting:FindFirstChildOfClass("SunRaysEffect") then
					violation = 2317
					reportViolation()
					return
				end

				if flag3 and not Lighting:FindFirstChildOfClass("DepthOfFieldEffect") then
					violation = 2318
					reportViolation()
					return
				end

				local n46 = 0

				for _, v33 in Lighting:GetChildren() do
					if v33:IsA("BlurEffect") and v33.Name ~= "Blur" and v33.Name ~= "DeathUI" then
						n46 += 1
					end
				end

				if not (n39 >= n46) then
					violation = 2309
					reportViolation()
					return
				end

				if fn16("clk", v32 ~= nil and hourDistance(Lighting.ClockTime, v32) > 1) then
					violation = 2323
					reportViolation()
					return
				end
			end

			proof11 = serverTime() * 5812
		end
	end)

	getToken(3)

	task.spawn(function()
		n41 += 1
		local n46 = 0

		while task.wait(1) do
			local join = false
			loopTicks[7] = loopTicks[7] + 1
			local character = localPlayer.Character

			if character then
				local humanoidRootPart = character:FindFirstChild("HumanoidRootPart")
				local humanoid = character:FindFirstChildOfClass("Humanoid")
				local flag4 = not (humanoidRootPart and humanoid) or 0 >= humanoid.Health
				local join2 = false

				if flag4 then
					join2 = true
				elseif humanoid.Sit and humanoid.SeatPart ~= nil then
					join2 = true
				elseif characterNotReady then
					n46 = 0
					join = true
				elseif loopNotReady then
					n46 = 0
					join = true
				elseif character:GetAttribute("Ragdolled") ~= true then
					local state = humanoid:GetState()

					if state ~= Enum.HumanoidStateType.Physics then
						if state ~= Enum.HumanoidStateType.PlatformStanding then
							if state ~= Enum.HumanoidStateType.Dead then
								if state ~= Enum.HumanoidStateType.Seated then
									local upperTorso = character:FindFirstChild("UpperTorso")
										or character:FindFirstChild("Torso")
									local lowerTorso = character:FindFirstChild("LowerTorso")

									if upperTorso then
										if upperTorso:IsA("BasePart") then
											if upperTorso.CanCollide ~= false then
												n46 = 0
												join = true
											else
												local join3 = false

												if lowerTorso then
													if lowerTorso:IsA("BasePart") then
														if lowerTorso.CanCollide ~= false then
															n46 = 0
															join = true
														else
															join3 = true
														end
													else
														join3 = true
													end
												else
													join3 = true
												end

												if join3 then
													n46 += 1

													if n46 < 3 then
														join = true
													else
														violation = 2320
														reportViolation()
													end
												end
											end
										else
											n46 = 0
											join = true
										end
									else
										n46 = 0
										join = true
									end
								else
									n46 = 0
									join = true
								end
							else
								n46 = 0
								join = true
							end
						else
							n46 = 0
							join = true
						end
					else
						n46 = 0
						join = true
					end
				else
					n46 = 0
					join = true
				end

				if join2 then
					n46 = 0
					join = true
				end
			else
				join = true
			end

			if join then
				local fustToolViewmodel = workspace.CurrentCamera:FindFirstChild("FustToolViewmodel")

				if fustToolViewmodel then
					local descendants, v33 = fustToolViewmodel:GetDescendants()

					for _, v35 in next, descendants, v33 do
						pcall(function()
							if v35.Material ~= Enum.Material.ForceField then
								return
							end
							violation = 2322
							reportViolation()
						end)
					end
				end

				proof12 = serverTime() * 2414
			end
		end
	end)

	getToken(4)

	task.spawn(function()
		n41 += 1

		while task.wait(1) do
			loopTicks[8] = loopTicks[8] + 1
			local sz

			if v20 then
				sz = v20.sz
			else
				sz = 1
			end

			local n46 = nil

			for _, v31 in Players_:GetPlayers() do
				local character = v31.Character

				if character then
					local humanoid = character:FindFirstChildOfClass("Humanoid")
					local n47

					if humanoid then
						n47 = sz

						for _, v32 in { "BodyHeightScale", "BodyWidthScale", "BodyDepthScale", "HeadScale" } do
							local v33 = humanoid:FindFirstChild(v32)

							if v33 and v33:IsA("NumberValue") and not (1 >= v33.Value) then
								n47 = math.max(n47, v33.Value * 1.05)
							end
						end
					else
						n47 = sz
					end

					local humanoidRootPart = character:FindFirstChild("HumanoidRootPart")

					if humanoidRootPart then
						local size = humanoidRootPart.Size

						if size.X > 3 * n47 then
							n46 = n46 or 2400
						elseif size.Y > 3 * n47 then
							n46 = n46 or 2400
						elseif size.Z > 2.5 * n47 and not n46 then
							n46 = 2400
						end
					end

					local head = character:FindFirstChild("Head")

					if head then
						local size = head.Size

						if size.X > 3 * n47 then
							n46 = n46 or 2401
						elseif size.Y > 2 * n47 then
							n46 = n46 or 2401
						elseif size.Z > 2 * n47 and not n46 then
							n46 = 2401
						end
					end

					for _, v32 in { "UpperTorso", "LowerTorso", "Torso" } do
						local v33 = character:FindFirstChild(v32)

						if v33 then
							local size = v33.Size

							if size.X > 3.6 * n47 then
								n46 = n46 or 2402
							elseif size.Y > 3.6 * n47 then
								n46 = n46 or 2402
							elseif size.Z > 3 * n47 and not n46 then
								n46 = 2402
							end
						end
					end
				end
			end

			if fn16("hx", n46 ~= nil) then
				violation = n46
				reportViolation()
			else
				proof21 = serverTime() * 6921
			end
		end
	end)

	proof9 = n34
	proof13 = n35
	proof22 = n37
	proof25 = n38
	sendStage("part-2")
	getToken(5)

	task.spawn(function()
		n41 += 1

		while task.wait(8) do
			local players, v31 = Players_:GetPlayers()

			for _, v32 in next, players, v31 do
				local character = v32.Character

				if v32 ~= localPlayer and character then
					local descendants, v33 = character:GetDescendants()

					for _, v34 in next, descendants, v33 do
						v34:IsA("Highlight")
					end
				end
			end

			proof22 = serverTime() * 3912
		end
	end)

	proof23 = serverTime() / 8532
	getToken(6)

	local function fn24(arg, arg2, arg3, arg4)
		local n46 = arg4 or 4219
		local v31 = nil

		local function fn25()
			local ok, result, v32

			if pcall(function()
				v32 = arg[arg2]
			end) then
				if typeof(v32) ~= "RBXScriptSignal" then
					return
				end

				ok, result = pcall(function()
					return v32:Connect(function(...)
						local v33 = table.pack(...)
						pcall(arg3, select(1, unpack(v33, 1, v33.n)))
					end)
				end)
			else
				ok = nil
			end

			if ok then
				v31 = result
				return
			end
		end

		fn25()
		getToken(7)

		task.spawn(function()
			while task.wait(3 + math.random() * 4) do
				local function fn26()
					return arg.Parent
				end

				if pcall(fn26) or arg == game or arg == workspace then
					local flag4 = not v31

					if v31 then
						if typeof(v31) ~= "RBXScriptConnection" then
							if violation == guardedValue() then
								violation = n46
								reportViolation()
							end

							fn25()
						elseif not v31.Connected then
							if violation == guardedValue() then
								violation = n46
								reportViolation()
							end

							fn25()
						end
					elseif flag4 then
						if violation == guardedValue() then
							violation = n46
							reportViolation()
						end

						fn25()
					elseif not v31.Connected then
						if violation == guardedValue() then
							violation = n46
							reportViolation()
						end

						fn25()
					end

					continue
				end

				if v31 then
					pcall(v31.Disconnect, v31)
					return
				end
				return
			end
		end)
	end

	getToken(8)

	task.spawn(function()
		local script_ = script
		local tbl7 = {}

		local function fn25(descendant)
			local ok, result

			if descendant:IsA("LuaSourceContainer") then
				ok, result = pcall(function()
					return descendant.Name
				end)
			else
				ok = nil
			end

			if ok and type(result) == "string" then
				tbl7[result] = true
				return
			end
		end

		pcall(function()
			game.DescendantAdded:Connect(fn25)
		end)

		task.spawn(function()
			local ok, result = pcall(game.GetDescendants, game)

			if ok then
				for k, v31 in result do
					pcall(fn25, v31)

					if k % 4000 == 0 then
						task.wait()
					end
				end

				return
			end
		end)

		local tbl8 = {}
		local tbl9 = { 0, 0, 0 }

		local function fn26(arg, arg2)
			if tbl8[arg2] then
				return
			end

			if 3 > tbl9[arg] then
				tbl8[arg2] = true
				tbl9[arg] = tbl9[arg] + 1
				violation = arg2
				reportViolation()
				return
			end
		end

		local function fn27(arg, arg2)
			return (tostring(arg or ""):gsub("[^%w _%-%.]", " "):gsub("%s+", " "):sub(1, arg2))
		end

		fn24(ScriptContext_, "Error", function(arg, arg2, arg3)
			task.spawn(function()
				if arg3 ~= nil and arg3 == script_ then
					return
				end
				local join = false
				local str4

				if type(arg) ~= "string" then
					join = true
				else
					str4 = arg

					if not arg then
						join = true
					end
				end

				if join then
					str4 = ""
				end

				local join2 = false
				local str5

				if type(arg2) ~= "string" then
					join2 = true
				else
					str5 = arg2

					if arg2 then
						if str4 == "" then
							return
						end
					else
						join2 = true
					end
				end

				if join2 then
					str5 = ""
					if str4 == "" then
						return
					end
				end

				if string.match(str4, '^%[string "') or string.find(str5, '[string "', 1, true) then
					fn26(1, "2031:" .. fn27(str4, 40))
					return
				else
					local v31 = nil

					if arg3 ~= nil then
						local ok, result = pcall(function()
							return arg3:IsDescendantOf(game)
						end)

						if ok and result then
							return
						else
							local ok2, result2 = pcall(function()
								return arg3.Name
							end)

							v31 = nil

							if ok2 then
								v31 = nil

								if type(result2) == "string" then
									v31 = result2
								end
							end
						end
					end

					local exitTo = nil

					for _, v32 in { "CoreGui", "CorePackages", "RobloxGui", "roblox.com" } do
						if string.find(str4, v32, 1, true) then
							exitTo = 1
							break
						elseif string.find(str5, v32, 1, true) then
							exitTo = 2
							break
						end
					end

					if exitTo == 1 then
						return
					elseif exitTo == 2 then
						return
					elseif v31 ~= nil then
						if tbl7[v31] then
							return
						else
							fn26(2, "2032:obj " .. fn27(v31, 24) .. ":" .. fn27(str4, 20))
							return
						end
					else
						local v32, v33 = string.match(str4, "^([^\n:]+):(%d+): ")

						if v32 and not string.find(v32, ".", 1, true) and not tbl7[v32] then
							fn26(2, "2032:" .. fn27(v32, 24) .. ":" .. v33)
							return
						else
							fn26(3, 2030)
							return
						end
					end
				end
			end)
		end)

		n41 += 1

		while task.wait(5) do
			proof13 = serverTime() / 5891
		end
	end)

	local str4 = nil

	local function fn25(arg, arg2)
		local function fn26(arg3, arg5)
			return (tostring(arg3 or ""):gsub("[^%w _%-%.]", " "):gsub("%s+", " "):sub(1, arg5))
		end

		local v32 = fn26(arg, 18)
		local v34 = fn26(arg2, 38)
		return v32 .. ":" .. v34
	end

	local tbl7 = {
		"promise rejection",
		"http error",
		"httpresponse",
		"corescript",
		"corepackages",
		"robloxgui",
		"mic update",
		"friendstatus",
		"report abuse",
		"gamepass",
		"lumberyak",
		"data store",
		"contentprovider:",
		"playerscripts",
		"_workspace",
		"not enough memory",
		"infinite yield",
		"onclientevent",
		"roblox.com",
		"eventviewer",
		"controller",
		"fust",
		"vanillaguard",
		"bridge",
		"contextactionservice unexpected error",
		"contextactionservice: unexpected error",
		"failed to load workspace.",
		"script has run for over",
		"server kick message",
		"invalid entry",
	}
	local tbl8 = {
		"newcclosure",
		"newlclosure",
		"hookfunction",
		"hookmetamethod",
		"checkcaller",
		"getrawmetatable",
		"getconnections",
		"getreg",
		"getgc",
		"getsenv",
		"getrenv",
		"getfenv",
		"getupvalue",
		"setupvalue",
		"getupvalues",
		"getconstant",
		"getconstants",
		"setconstant",
		"getproto",
		"getprotos",
		"remotespy",
		"remote spy",
		"bypass",
		"cheat",
		"exploit",
		"wearedevs",
		"scriptware",
		"synapse",
		"krnl",
		"fluxus",
		"delta executor",
		"the current thread",
		" lua vm",
		" overflow",
		"upvalues",
		"lph_",
		"loadstring",
		"weak table",
		"weaktable",
		"thread: ",
		"function: ",
		"table: ",
		"identifyexecutor",
		"isexecutorclosure",
		"restorefunction",
		"appendfile",
		"writefile",
		"rconsoleprint",
		"queue_on_teleport",
		"orion library",
		"rayfield",
		"luraph",
		"[exec",
		"auto execute",
		"autoexecute",
		"potatofarm",
		"electron",
		"inv+stk",
	}

	local function fn26(arg, arg2)
		if type(arg) ~= "string" then
			return false
		end

		if arg == "" then
			return false
		end
		local str5 = arg:lower()
		local tbl9 = { nil, nil, 0, #tbl7 + 0, 1 }

		for n48 = 1, tbl9[4] do
			if str5:find(tbl7[n48], 1, true) then
				return false
			end
		end

		local v33 = tbl9[1]

		if str5:sub(1, 1) == ":" or str5:sub(2, 2) == ":" then
			local pos = str5:find(":", 3, true)

			if type(pos) == "number" then
				local tonumber_ = tonumber
				local v34 = table.pack(str5:sub(1, pos):gsub(":", ""))
				if not tonumber_(table.unpack(v34, 1, v34.n)) then
					str4 = "colon id"
					return true
				end
			end
		end

		if arg2 ~= nil then
			if arg2 ~= Enum.MessageType.MessageError then
				if str5:find(" called", 1, true) then
					str4 = "called"
					return true
				elseif str5:find("remotefunction", 1, true) then
					str4 = "remotefunction"
					return true
				elseif str5:find("remoteevent", 1, true) then
					str4 = "remoteevent"
					return true
				elseif str5:find("\\", 1, true) then
					str4 = "backslash"
					return true
				elseif str5:find("   ", 1, true) then
					str4 = "triple space"
					return true
				elseif str5:find("==", 1, true) then
					str4 = "double equals"
					return true
				elseif str5:find(">>", 1, true) then
					str4 = "double arrow right"
					return true
				elseif str5:find("<<", 1, true) then
					str4 = "double arrow left"
					return true
				elseif str5:find("userdata:", 1, true) then
					str4 = "userdata"
					return true
				elseif str5:find("[instance(", 1, true) then
					str4 = "instance ref"
					return true
				elseif str5:find("enum.", 1, true) then
					str4 = "enum"
					return true
				end
			end
		end

		if str5:find("the current thread cannot", 1, true) and str5:find("inven", 1, true) then
			return false
		else
			local tbl10 = { nil, v33, 0, 1, #tbl8 + 0 }
			local exitTo = nil
			local n48

			while true do
				local v34 = tbl10[4]
				local v35 = tbl10[5]
				n48 = tbl10[3] + v34
				local flag4 = v34 <= 0
				local flag5 = v35 <= n48
				local flag6 = n48 <= v35

				if flag4 then
					flag5 = flag5 or not flag4
				else
					flag5 = flag6
				end

				tbl10[3] = n48

				if flag5 then
					if str5:find(tbl8[n48], 1, true) then
						break
					end
				else
					exitTo = 1
					break
				end
			end

			if exitTo == 1 then
				if arg2 ~= Enum.MessageType.MessageInfo then
					if str5:find("__", 1, true) then
						str4 = "double underscore"
						return true
					elseif str5:find("|", 1, true) then
						str4 = "pipe"
						return true
					elseif str5:find("`", 1, true) then
						str4 = "backtick"
						return true
					else
						return false
					end
				else
					return false
				end
			else
				str4 = tbl8[n48]
				return true
			end
		end
	end

	local function fn27(arg, arg2)
		str4 = nil
		if fn26(arg, arg2) then
			return fn25(str4 or "pattern", arg)
		end
		return false
	end

	local tbl9 = {}
	local n48 = 0

	local function fn28(arg, arg2)
		if type(arg) ~= "string" then
			return false
		end

		if not (512 >= #arg) then
			return fn27(arg, arg2)
		end
		local flag4 = arg2 or false
		local tbl10 = tbl9[flag4]

		if tbl10 == nil then
			tbl10 = {}
			tbl9[flag4] = tbl10
		end

		local v31 = tbl10[arg]
		if v31 ~= nil then
			return v31
		end
		local v32 = fn27(arg, arg2)

		if not (2048 > n48) then
			tbl9 = {}
			n48 = 0
			tbl10 = {}
			tbl9[flag4] = tbl10
		end

		tbl10[arg] = v32
		n48 += 1
		return v32
	end

	fn24(logService, "MessageOut", function(arg, arg2)
		eventCounts.log = eventCounts.log + 1
		local v31 = fn28(arg, arg2)

		if v31 and violation == guardedValue() then
			violation = "3000:" .. tostring(v31)
			reportViolation()
			return
		end
	end, 3010)

	fn24(ScriptContext_, "Error", function(arg, arg2, arg3)
		if type(arg) ~= "string" then
			return
		end

		if arg ~= "" then
			if arg:find("roblox.com") then
				return
			end

			if arg:find("CorePackages") then
				return
			end

			if arg:find("onclientevent") then
				return
			end

			if type(arg2) == "string" then
				if arg2:find("CorePackages") then
					return
				end

				if arg2:find("RobloxGui") then
					return
				end
			end

			local ok, result = pcall(function()
				local v31 = arg3
				if arg3 then
					return (arg3:IsDescendantOf(game))
				end
				return v31
			end)

			if not ok then
				result = nil
			end

			if result and arg3 ~= script then
				return
			end
			local name = nil

			pcall(function()
				name = arg3 and arg3.Name
			end)

			if name then
				local tbl10 = { nil, 0, nil, #name + 0, 1 }
				local exitTo = nil

				for n49 = 1, tbl10[4] do
					local v33 = name:byte(n49)

					if v33 then
						local flag7

						if v33 >= 65 then
							flag7 = v33 <= 90
						else
							flag7 = nil
						end

						if flag7 then
							continue
						else
							if v33 >= 97 then
								flag7 = v33 <= 122
							end

							if flag7 then
								continue
							else
								flag7 = v33 == 32

								if flag7 then
									continue
								else
									exitTo = 1
									break
								end
							end
						end
					else
						exitTo = 1
						break
					end
				end

				if exitTo == 1 then
					if violation ~= guardedValue() then
						return
					end
					violation = "3001:" .. fn25("name " .. tostring(name), arg)
					reportViolation()
					return
				end
			end

			if violation ~= guardedValue() then
				return
			end
			violation = "3002:" .. fn25("script " .. tostring(name), arg)
			reportViolation()
			return
		end
	end, 3011)

	getToken(3)

	fn24(ReplicatedFirst, "ChildAdded", function(arg)
		if arg then
			if violation ~= guardedValue() then
				return
			end
			violation = 3020
			reportViolation()
			return
		end
	end, 3012)

	sendStage("part-3")

	for _, v31 in ipairs({ TestService_, PointsService }) do
		getToken(4)

		fn24(v31, "ChildAdded", function(arg)
			if not arg then
				return
			end
			task.wait(1)

			if arg.Parent then
				pcall(function()
					arg:Destroy()
				end)

				guardedValue()
				return
			end
		end, 3013)
	end

	getToken(5)

	fn24(Selection, "SelectionChanged", function()
		if RunService_:IsStudio() then
			return
		end

		if violation ~= guardedValue() then
			return
		end
		violation = 3030
		reportViolation()
	end, 3014)

	getToken(6)

	task.spawn(function()
		n41 += 1
		local n49 = 0
		local v31

		while task.wait(2) do
			proof23 = serverTime() / 8532

			local ok, result = pcall(function()
				return logService:GetLogHistory()
			end)

			if not ok or type(result) ~= "table" or #result == n49 then
				local exitTo = nil

				for i = n49 + 1, #result do
					local v32 = result[i]

					if v32 then
						v31 = fn28(v32.message, v32.messageType)
						if v31 then
							exitTo = 1
							break
						end
					end
				end

				if exitTo == 1 then
					if violation ~= guardedValue() then
						n49 = #result
					else
						violation = "3003:" .. tostring(v31)
						reportViolation()
						n49 = #result
					end
				else
					n49 = #result
				end
			end
		end
	end)

	proof24 = serverTime() * 2413
	getToken(7)

	task.spawn(function()
		n41 += 1
		local n49 = math.random(1, 1000)
		local tbl10 = {
			1427967925 + n49,
			5642383285 + n49,
			5642310344 + n49,
			5034718129 + n49,
			5034718180 + n49,
			5034768003 + n49,
			5054663650 + n49,
			5060023708 + n49,
			5448127505 + n49,
			6511490623 + n49,
			6579106223 + n49,
			6578871732 + n49,
			6578933307 + n49,
			6234266378 + n49,
			6401617475 + n49,
			6425281788 + n49,
			1281023007 + n49,
			1072518406 + n49,
			1072518502 + n49,
			2764171053 + n49,
			483448923 + n49,
			1352543873 + n49,
			91685317120520 + n49,
			110803789420086 + n49,
			64942289 + n49,
			125055486069298 + n49,
			83717596220569 + n49,
		}
		local n50 = #tbl10
		local tbl11 = {}

		local function fn30(arg, arg2)
			violation = arg .. "." .. arg2:match("%d+$")
			reportViolation(arg .. "." .. arg2:match("%d+$"))
		end

		local n51 = 0

		for _, v31 in next, tbl10 do
			local str5 = ("%d"):format(v31 - n49)

			for _, v32 in
				next,
				{
					"rbxassetid://" .. str5,
					"http://www.roblox.com/asset/?id=" .. str5,
					"https://www.roblox.com/asset/?id=" .. str5,
				}
			do
				tbl11[v32] = true
				n51 += 1
				local ok, result = pcall(ContentProvider_.GetAssetFetchStatusChangedSignal, ContentProvider_, v32)

				if ok and result then
					result:Connect(function(arg)
						if arg ~= Enum.AssetFetchStatus.None then
							fn30("5212", v32)
							return
						end
					end)
				end
			end
		end

		proof24 = serverTime() * 2413

		while task.wait() do
			local n52 = 0

			for k in next, tbl11 do
				n52 += 1
			end

			if n51 ~= n50 * 3 or n52 ~= n51 then
				violation = "5211"
				reportViolation("5211")
				return
			end

			for k in next, tbl11 do
				wait(0.1)
				local ok, result = pcall(ContentProvider_.GetAssetFetchStatus, ContentProvider_, k)
				if ok and result ~= Enum.AssetFetchStatus.None then
					fn30("5213", k)
					return
				end
				proof24 = serverTime() * 2413
			end

			proof24 = serverTime() * 2413
		end
	end)

	local n49 = 0
	local flag4 = true

	local function fn30(arg)
		local n50 = tick() + arg
		if n49 >= n50 then
			return
		end
		n49 = n50
	end

	UserInputService_.WindowFocusReleased:Connect(function()
		flag4 = false
	end)

	UserInputService_.WindowFocused:Connect(function()
		flag4 = true
		fn30(8)
	end)

	Players_.PlayerAdded:Connect(function()
		fn30(10)
	end)

	Players_.PlayerRemoving:Connect(function()
		fn30(5)
	end)

	localPlayer.CharacterAdded:Connect(function()
		fn30(12)
	end)

	task.spawn(function()
		n41 += 1
		local now2 = tick()

		repeat
			task.wait()
			proof25 = serverTime() * 5321
		until game:IsLoaded() or not (30 > tick() - now2)

		local now3 = tick()

		repeat
			task.wait(0.5)
			proof25 = serverTime() * 5321
		until ContentProvider_.RequestQueueSize < 8 and localPlayer.Character and tick() - now3 >= 45
			or not (180 > tick() - now3)

		local v31 = gcinfo()
		local instanceCount = Stats_.InstanceCount
		local n51 = 0
		local n52 = 0

		while true do
			local v32 = task.wait(0.1)
			local v33 = gcinfo()
			local instanceCount2 = Stats_.InstanceCount
			local n53 = v33 - v31
			local n54 = instanceCount2 - instanceCount
			proof25 = serverTime() * 5321

			if v32 > 2.5 then
				if flag4 then
					if not (tick() >= n49) then
						v31 = v33
						instanceCount = instanceCount2
						continue
					end

					if not (8 > ContentProvider_.RequestQueueSize) then
						v31 = v33
						instanceCount = instanceCount2
						continue
					end

					local n55 = n53 / v32

					if not (n54 / v32 >= 120) then
						v31 = v33
						instanceCount = instanceCount2
						continue
					end

					if not (n55 >= 2048) then
						v31 = v33
						instanceCount = instanceCount2
						continue
					end

					if not (300 >= tick() - n51) then
						n52 = 0
					end

					n52 += 1
					n51 = tick()

					if 3 > n52 then
						v31 = v33
						instanceCount = instanceCount2
						continue
					end

					if violation ~= guardedValue() then
						v31 = v33
						instanceCount = instanceCount2
						continue
					end

					violation = 3101
					reportViolation()
					v31 = v33
					instanceCount = instanceCount2
					continue
				end

				v31 = v33
				instanceCount = instanceCount2
			else
				v31 = v33
				instanceCount = instanceCount2
			end
		end
	end)

	sendStage("part-4")
	proof26 = serverTime() * 2138
	getToken(1)

	task.spawn(function()
		n41 += 1
		if not gunControl then
			return
		end
		tick()
		local n52 = 352134
		local tbl10 = {}

		setmetatable(tbl10, {
			__tostring = function()
				return serverTime() * 2138
			end,
		})

		local n53 = math.random(1, 2147483647)
		local n54 = math.random(1, 2147483647)
		local n55 = math.random(1, 2147483647)

		local function fn31(arg2)
			return (
				arg2:gsub(".", function(arg3)
					local v31 = table.pack(string.byte(arg3))
					return string.format("%02x", unpack(v31, 1, v31.n))
				end)
			)
		end

		local function fn32(arg)
			return (
				arg:gsub("%x%x", function(arg2)
					local num = tonumber(arg2, 16)
					return string.char(num)
				end)
			)
		end

		local function fn33(arg)
			local str5 = tostring(arg)
			local v31 = bit32.bxor(2166136261, n55)
			local tbl11 = { nil, nil, 0, #str5 + 0, 1 }

			for n56 = 1, tbl11[4] do
				local v34 = bit32.bxor(v31, string.byte(str5, n56))
				local v35 = bit32.bxor(v34, bit32.lshift(v34, 13))
				local v36 = bit32.bxor(v35, bit32.rshift(v35, 7))
				v31 = bit32.bxor(v36, bit32.lshift(v36, 17))
			end

			return v31
		end

		local function fn34(arg, arg2)
			local n56 = bit32.bxor(n53, arg2)

			if n56 == 0 then
				if n54 ~= 0 then
					n56 = n54 or 1
				else
					n56 = 1
				end
			end

			local v31 = table.create(#arg)
			local tbl11 = { 0, nil, 1, #arg + 0, nil }

			for n57 = 1, tbl11[4] do
				local v34 = bit32.bxor(n56, bit32.lshift(n56, 13))
				local v35 = bit32.bxor(v34, bit32.rshift(v34, 17))
				n56 = bit32.bxor(v35, bit32.lshift(v35, 5))
				local v36 = bit32.band(bit32.rshift(n56, 11), 255)
				v31[n57] = string.char(bit32.bxor(string.byte(arg, n57), v36))
			end

			return table.concat(v31)
		end

		local tbl11 = {}
		local tbl12 = {}

		for k, pattern in pairs(gunControl.PATTERNS) do
			local v31 = fn33(k)
			local kind = type(pattern)
			local str5

			if kind ~= "number" then
				if kind ~= "string" then
					if kind ~= "boolean" then
						tbl11[v31] = pattern
						continue
					end
					pattern = pattern and "1"
					str5 = "b"
					pattern = pattern or "0"
				else
					str5 = "s"
				end
			else
				pattern = tostring(pattern)
				str5 = "n"
			end

			tbl12[#tbl12 + 1] = string.format("%08x", v31) .. str5 .. fn31(fn34(pattern, v31))
		end

		local str5 = table.concat(tbl12, "\001")

		local function fn35(arg)
			return tbl11[fn33(arg)]
		end

		local flag5 = false

		local function fn36()
			if isTampered() then
				violation = 5124
				reportViolation()
				n52 = 0
				return
			end
		end

		local function fn37()
			local handlers = { next, nil, gunControl, nil }

			while true do
				local v31, v32 = handlers[1](handlers[3], handlers[2])
				handlers[2] = v31

				if v31 ~= nil then
					if type(v32) == "function" then
						xpcall(v32, fn36)
					end
				else
					break
				end
			end
		end

		table.clear(gunControl.PATTERNS)

		setmetatable(gunControl.PATTERNS, {
			__newindex = function()
				violation = 5421
				reportViolation()
				n52 = 0
			end,
			__index = function(arg, arg2)
				if isTampered() then
					violation = 5123
					reportViolation()
					n52 = 0
					return
				end

				if flag5 and arg2 == "assault_rifle" then
					flag5 = false
					return tostring(tbl10)
				end
				return fn35(arg2)
			end,
			__tostring = function()
				violation = 5421
				reportViolation()
				n52 = 0
			end,
		})

		if n52 == 352134 then
			flag5 = true
			proof26 = gunControl.PATTERNS.assault_rifle
		end

		while true do
			fn37()
			task.wait(2)

			if n52 == 352134 then
				flag5 = true
				proof26 = gunControl.PATTERNS.assault_rifle
			end
		end
	end)

	getToken(5)

	task.spawn(function()
		n41 += 1
	end)

	task.spawn(function()
		n41 += 1
		local tbl10 = {}

		for i = 1, 6 do
			local tbl11 = {}

			for i2 = 1, math.random(12, 40) do
				local tbl12 = {}

				for i3 = 1, math.random(6, 18) do
					tbl12[i3] = string.char(math.random(33, 126))
				end

				tbl11[i2 * 3 + i2] = table.concat(tbl12)
			end

			local tbl12 = {
				__index = function()
					violation = "5222"
					reportViolation("5222")
					coroutine.yield()
				end,
			}

			setmetatable(tbl11, tbl12)
			tbl10[i] = { host = tbl11, mt = tbl12 }
		end

		while task.wait(5) do
			for _, v31 in tbl10 do
				local mt = v31.mt

				if getmetatable(v31.host) ~= mt then
					violation = "5223"
					reportViolation("5223")
				end
			end
		end
	end)

	task.spawn(function()
		newproxy(true)
		buffer.create(4)
		buffer.create(1)

		local ok, result = pcall(function(arg)
			return arg.y
		end, nil)

		if type(result) == "string" then
			string.match(result, "^(.-):%d+: ")
		end

		local function fn33() end

		task.wait(2)

		while true do
			fn33()
			task.wait(12 + math.random() * 8)
		end
	end)

	local now2 = os.clock()
	sendStage("checks")

	repeat
		wait(0.1)
	until n41 >= 29 or os.clock() - now2 > 30

	if not (n41 >= 29) then
		sendStage("checks-stuck-" .. tostring(n41) .. "-of-29")
	end

	challenge = nil
	getToken(3)
	local tbl10 = {
		1116352408,
		1899447441,
		3049323471,
		3921009573,
		961987163,
		1508970993,
		2453635748,
		2870763221,
		3624381080,
		310598401,
		607225278,
		1426881987,
		1925078388,
		2162078206,
		2614888103,
		3248222580,
		3835390401,
		4022224774,
		264347078,
		604807628,
		770255983,
		1249150122,
		1555081692,
		1996064986,
		2554220882,
		2821834349,
		2952996808,
		3210313671,
		3336571891,
		3584528711,
		113926993,
		338241895,
		666307205,
		773529912,
		1294757372,
		1396182291,
		1695183700,
		1986661051,
		2177026350,
		2456956037,
		2730485921,
		2820302411,
		3259730800,
		3345764771,
		3516065817,
		3600352804,
		4094571909,
		275423344,
		430227734,
		506948616,
		659060556,
		883997877,
		958139571,
		1322822218,
		1537002063,
		1747873779,
		1955562222,
		2024104815,
		2227730452,
		2361852424,
		2428436474,
		2756734187,
		3204031479,
		3329325298,
	}
	local n53 = 4294967296

	local function sha256(arg)
		local n54 = #arg
		local str5 = arg .. "\128" .. string.rep("\000", (55 - n54) % 64) .. string.pack(">I4I4", 0, n54 * 8)
		local tbl11 = {}
		local tbl12 = { 1779033703, 3144134277, 1013904242, 2773480762, 1359893119, 2600822924, 528734635, 1541459225 }

		for i = 1, #str5, 64 do
			local v31 = i
			local v32 = v31
			v31 = v32

			for i2 = 1, 16 do
				tbl11[i2] = string.unpack(">I4", str5, v32 + (i2 - 1) * 4)
			end

			for i2 = 17, 64 do
				local v34 = tbl11[i2 - 15]
				local v35 = tbl11[i2 - 2]
				local bit32_rrotate_ret = bit32.rrotate(v34, 7)
				local bit32_rrotate_ret2 = bit32.rrotate(v34, 18)
				local bit32_rshift_ret = bit32.rshift(v34, 3)
				local bit32_bxor_ret = bit32.bxor(bit32_rrotate_ret, bit32_rrotate_ret2, bit32_rshift_ret)
				local bit32_rrotate_ret3 = bit32.rrotate(v35, 17)
				local bit32_rrotate_ret4 = bit32.rrotate(v35, 19)
				local bit32_rshift_ret2 = bit32.rshift(v35, 10)
				local bit32_bxor_ret2 = bit32.bxor(bit32_rrotate_ret3, bit32_rrotate_ret4, bit32_rshift_ret2)
				tbl11[i2] = (tbl11[i2 - 16] + bit32_bxor_ret + tbl11[i2 - 7] + bit32_bxor_ret2) % n53
			end

			local n55 = tbl12[5]
			local v34 = tbl12[6]
			local v35 = tbl12[7]
			local v36 = tbl12[8]
			local n56 = tbl12[1]
			local v37 = tbl12[2]
			local v38 = tbl12[3]
			local v39 = tbl12[4]

			for i2 = 1, 64 do
				local bit32_rrotate_ret = bit32.rrotate(n55, 6)
				local bit32_rrotate_ret2 = bit32.rrotate(n55, 11)
				local bit32_rrotate_ret3 = bit32.rrotate(n55, 25)
				local bit32_bxor_ret = bit32.bxor(bit32_rrotate_ret, bit32_rrotate_ret2, bit32_rrotate_ret3)
				local bit32_band_ret = bit32.band(n55, v34)
				local bit32_bnot_ret = bit32.bnot(n55)
				local bit32_band_ret2 = bit32.band(bit32_bnot_ret, v35)
				local bit32_bxor_ret2 = bit32.bxor(bit32_band_ret, bit32_band_ret2)
				local n57 = (v36 + bit32_bxor_ret + bit32_bxor_ret2 + tbl10[i2] + tbl11[i2]) % n53
				local bit32_rrotate_ret4 = bit32.rrotate(n56, 2)
				local bit32_rrotate_ret5 = bit32.rrotate(n56, 13)
				local bit32_rrotate_ret6 = bit32.rrotate(n56, 22)
				local bit32_bxor_ret3 = bit32.bxor(bit32_rrotate_ret4, bit32_rrotate_ret5, bit32_rrotate_ret6)
				local bit32_band_ret3 = bit32.band(n56, v37)
				local bit32_band_ret4 = bit32.band(n56, v38)
				local bit32_band_ret5 = bit32.band(v37, v38)
				local n58 = (bit32_bxor_ret3 + bit32.bxor(bit32_band_ret3, bit32_band_ret4, bit32_band_ret5)) % n53
				v36 = v35
				v35 = v34
				v34 = n55
				n55 = (v39 + n57) % n53
				v39 = v38
				v38 = v37
				v37 = n56
				n56 = (n57 + n58) % n53
			end

			tbl12[1] = (tbl12[1] + n56) % n53
			tbl12[2] = (tbl12[2] + v37) % n53
			tbl12[3] = (tbl12[3] + v38) % n53
			tbl12[4] = (tbl12[4] + v39) % n53
			tbl12[5] = (tbl12[5] + n55) % n53
			tbl12[6] = (tbl12[6] + v34) % n53
			tbl12[7] = (tbl12[7] + v35) % n53
			tbl12[8] = (tbl12[8] + v36) % n53
		end

		return string.pack(
			">I4I4I4I4I4I4I4I4",
			tbl12[1],
			tbl12[2],
			tbl12[3],
			tbl12[4],
			tbl12[5],
			tbl12[6],
			tbl12[7],
			tbl12[8]
		)
	end

	local function xorPad(arg, arg2)
		local table_create_ret = table.create(64)

		for i = 1, 64 do
			local n54 = string.byte(arg, i) or 0
			local bit32_bxor_ret = bit32.bxor(n54, arg2)
			table_create_ret[i] = string.char(bit32_bxor_ret)
		end

		return table.concat(table_create_ret)
	end

	local function hmacHex(arg, arg2)
		if #arg > 64 then
			arg = sha256(arg)
		end

		return sha256(xorPad(arg, 92) .. sha256(xorPad(arg, 54) .. arg2)):gsub(".", function(arg3)
			return string.format("%02x", string.byte(arg3))
		end)
	end

	hmacSha256Hex = hmacHex

	getPlatform = function()
		local ok, result = pcall(function()
			local UserInputService = game:GetService("UserInputService")
			local GuiService = game:GetService("GuiService")
			local v31 = GuiService:IsTenFootInterface()
			local v32 = GuiService:IsTenFootInterface()

			if v31 ~= v32 then
				if not eventCounts.tenMix then
					eventCounts.tenMix = true
					reports[#reports + 1] = encodeReport("4598:main")
				end

				if v31 then
					return "Console"
				end
			elseif v31 then
				return "Console"
			end

			if v32 then
				return "Console"
			end

			if UserInputService.VREnabled then
				return "VR"
			end

			if UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled then
				local currentCamera = workspace.CurrentCamera
				local viewportSize

				if currentCamera then
					viewportSize = currentCamera.ViewportSize
				else
					viewportSize = nil
				end

				if viewportSize and not (600 > math.min(viewportSize.X, viewportSize.Y)) then
					return "Mobile (tablet)"
				end
				return "Mobile (phone)"
			end

			if UserInputService.TouchEnabled then
				return "PC (touch screen)"
			end

			if UserInputService.GamepadEnabled and not UserInputService.KeyboardEnabled then
				return "Gamepad"
			end
			return "PC"
		end)

		if ok and result then
			return result
		end
		return "unknown"
	end

	local band = bit32.band
	local bxor = bit32.bxor
	local lrotate = bit32.lrotate
	local rshift = bit32.rshift

	local function quarterRound(arg, arg2, arg3, arg4, arg5)
		local v31 = arg[arg3]
		local v32 = arg[arg4]
		local v33 = arg[arg5]
		local v34 = band(arg[arg2] + v31, 4294967295)
		local v35 = lrotate(bxor(v33, v34), 16)
		local v36 = band(v32 + v35, 4294967295)
		local v37 = lrotate(bxor(v31, v36), 12)
		local v38 = band(v34 + v37, 4294967295)
		local v39 = lrotate(bxor(v35, v38), 8)
		local v40 = band(v36 + v39, 4294967295)
		local v41 = lrotate(bxor(v37, v40), 7)
		arg[arg2] = v38
		arg[arg3] = v41
		arg[arg4] = v40
		arg[arg5] = v39
	end

	chacha20 = function(arg, arg2)
		local table_create_ret = table.create(16, 0)
		table_create_ret[1] = 1634760805
		table_create_ret[2] = 857760878
		table_create_ret[3] = 2036477234
		table_create_ret[4] = 1797285236

		for i = 1, 8 do
			local string_sub_ret = string.sub(arg, i * 8 - 7, i * 8)
			table_create_ret[i + 4] = tonumber(string_sub_ret, 16) or 0
		end

		local table_create_ret2 = table.create(16, 0)
		local buffer_len_ret = buffer.len(arg2)
		local n54 = 0
		local n55 = 0

		while true do
			if n54 >= buffer_len_ret then
				return arg2
			end
			table_create_ret[13] = n55
			table_create_ret2[1] = table_create_ret[1]
			table_create_ret2[2] = table_create_ret[2]
			table_create_ret2[3] = table_create_ret[3]
			table_create_ret2[4] = table_create_ret[4]
			table_create_ret2[5] = table_create_ret[5]
			table_create_ret2[6] = table_create_ret[6]
			table_create_ret2[7] = table_create_ret[7]
			table_create_ret2[8] = table_create_ret[8]
			table_create_ret2[9] = table_create_ret[9]
			table_create_ret2[10] = table_create_ret[10]
			table_create_ret2[11] = table_create_ret[11]
			table_create_ret2[12] = table_create_ret[12]
			table_create_ret2[13] = table_create_ret[13]
			table_create_ret2[14] = table_create_ret[14]
			table_create_ret2[15] = table_create_ret[15]
			table_create_ret2[16] = table_create_ret[16]

			for i = 1, 4 do
				quarterRound(table_create_ret2, 1, 5, 9, 13)
				quarterRound(table_create_ret2, 2, 6, 10, 14)
				quarterRound(table_create_ret2, 3, 7, 11, 15)
				quarterRound(table_create_ret2, 4, 8, 12, 16)
				quarterRound(table_create_ret2, 1, 6, 11, 16)
				quarterRound(table_create_ret2, 2, 7, 12, 13)
				quarterRound(table_create_ret2, 3, 8, 9, 14)
				quarterRound(table_create_ret2, 4, 5, 10, 15)
			end

			for i = 1, 16 do
				if buffer_len_ret <= n54 then
					break
				end
				local v31 = band(table_create_ret2[i] + table_create_ret[i], 4294967295)

				if buffer_len_ret - n54 >= 4 then
					local v33 = bxor(buffer.readu32(arg2, n54), v31)
					buffer.writeu32(arg2, n54, v33)
					n54 = n54 + 4
				else
					for i2 = 0, buffer_len_ret - n54 - 1 do
						local v33 = bxor(buffer.readu8(arg2, n54 + i2), band(rshift(v31, i2 * 8), 255))
						buffer.writeu8(arg2, n54 + i2, v33)
					end

					n54 = buffer_len_ret
				end
			end

			n55 = n55 + 1
		end
	end
end

local deriveSessionKey, newKeyPair

do
	local function encrypt(arg, arg2, arg3, arg4)
		local fromstring = buffer.fromstring
		return chacha20(hmacSha256Hex(arg, arg2 .. "|" .. arg3), fromstring(arg4))
	end

	local function decrypt(arg, arg2, arg3, arg4)
		local v13 = buffer.create(buffer.len(arg4))
		buffer.copy(v13, 0, arg4)
		return buffer.tostring(chacha20(hmacSha256Hex(arg, arg2 .. "|" .. arg3), v13))
	end

	local encryptMessage = encrypt
	local decryptMessage = decrypt
	local floor = math.floor

	local function newField(arg)
		local table_create_ret = table.create(16, 0)

		if arg then
			for i = 1, #arg do
				table_create_ret[i] = arg[i]
			end
		end

		return table_create_ret
	end

	local function carry(arg)
		local n29 = 1

		for i = 1, 16 do
			local n30 = arg[i] + n29 + 65535
			n29 = floor(n30 / 65536)
			arg[i] = n30 - n29 * 65536
		end

		arg[1] = arg[1] + (n29 - 1 + (n29 - 1) * 37)
	end

	local function swapIf(arg, arg2, arg3)
		if arg3 == 1 then
			for i = 1, 16 do
				local v15 = arg[i]
				arg[i] = arg2[i]
				arg2[i] = v15
			end
		end
	end

	local function fieldAdd(arg, arg2, arg3)
		for i = 1, 16 do
			arg[i] = arg2[i] + arg3[i]
		end
	end

	local function fieldSub(arg, arg2, arg3)
		for i = 1, 16 do
			arg[i] = arg2[i] - arg3[i]
		end
	end

	local function fn18(arg, arg2, arg3)
		local table_create_ret = table.create(31, 0)

		for i = 1, 16 do
			local v15 = arg2[i]
			local v16 = i

			for i2 = 1, 16 do
				local n29 = v16 + i2 - 1
				table_create_ret[n29] = table_create_ret[n29] + v15 * arg3[i2]
			end
		end

		for i = 1, 15 do
			table_create_ret[i] = table_create_ret[i] + 38 * table_create_ret[i + 16]
		end

		arg[1] = table_create_ret[1]
		arg[2] = table_create_ret[2]
		arg[3] = table_create_ret[3]
		arg[4] = table_create_ret[4]
		arg[5] = table_create_ret[5]
		arg[6] = table_create_ret[6]
		arg[7] = table_create_ret[7]
		arg[8] = table_create_ret[8]
		arg[9] = table_create_ret[9]
		arg[10] = table_create_ret[10]
		arg[11] = table_create_ret[11]
		arg[12] = table_create_ret[12]
		arg[13] = table_create_ret[13]
		arg[14] = table_create_ret[14]
		arg[15] = table_create_ret[15]
		arg[16] = table_create_ret[16]
		carry(arg)
		carry(arg)
	end

	local function unpackField(arg)
		local v15 = newField()

		for i = 1, 16 do
			v15[i] = string.byte(arg, i * 2 - 1) + string.byte(arg, i * 2) * 256
		end

		v15[16] = v15[16] % 32768
		return v15
	end

	local function fn20(arg)
		local v15 = newField()
		local v16 = newField()
		v15[1] = arg[1]
		v15[2] = arg[2]
		v15[3] = arg[3]
		v15[4] = arg[4]
		v15[5] = arg[5]
		v15[6] = arg[6]
		v15[7] = arg[7]
		v15[8] = arg[8]
		v15[9] = arg[9]
		v15[10] = arg[10]
		v15[11] = arg[11]
		v15[12] = arg[12]
		v15[13] = arg[13]
		v15[14] = arg[14]
		v15[15] = arg[15]
		v15[16] = arg[16]
		carry(v15)
		carry(v15)
		carry(v15)

		for i = 1, 2 do
			v16[1] = v15[1] - 65517

			for i2 = 2, 15 do
				v16[i2] = v15[i2] - 65535 - (v16[i2 - 1] < 0 and 1 or 0)
				v16[i2 - 1] = v16[i2 - 1] % 65536
			end

			v16[16] = v15[16] - 32767 - (v16[15] < 0 and 1 or 0)
			local n29 = v16[16] < 0 and 1 or 0
			v16[15] = v16[15] % 65536
			swapIf(v15, v16, 1 - n29)
		end

		local table_create_ret = table.create(32)

		for i = 1, 16 do
			table_create_ret[i * 2 - 1] = string.char(v15[i] % 256)
			table_create_ret[i * 2] = string.char(floor(v15[i] / 256))
		end

		return table.concat(table_create_ret)
	end

	local function fn21(arg, arg2, arg3)
		local v15 = newField()
		v15[1] = arg2[1]
		v15[2] = arg2[2]
		v15[3] = arg2[3]
		v15[4] = arg2[4]
		v15[5] = arg2[5]
		v15[6] = arg2[6]
		v15[7] = arg2[7]
		v15[8] = arg2[8]
		v15[9] = arg2[9]
		v15[10] = arg2[10]
		v15[11] = arg2[11]
		v15[12] = arg2[12]
		v15[13] = arg2[13]
		v15[14] = arg2[14]
		v15[15] = arg2[15]
		v15[16] = arg2[16]

		for i = 253, 0, -1 do
			fn18(v15, v15, v15)

			if i ~= 2 and i ~= 4 then
				fn18(v15, v15, arg2)
			end

			if arg3 and i % (arg3 * 2) == 0 then
				task.wait()
			else
			end
		end

		arg[1] = v15[1]
		arg[2] = v15[2]
		arg[3] = v15[3]
		arg[4] = v15[4]
		arg[5] = v15[5]
		arg[6] = v15[6]
		arg[7] = v15[7]
		arg[8] = v15[8]
		arg[9] = v15[9]
		arg[10] = v15[10]
		arg[11] = v15[11]
		arg[12] = v15[12]
		arg[13] = v15[13]
		arg[14] = v15[14]
		arg[15] = v15[15]
		arg[16] = v15[16]
	end

	local v15 = newField({ 56129, 1 })

	local function x25519(arg, arg2, arg3)
		local table_create_ret = table.create(32)

		for i = 1, 32 do
			table_create_ret[i] = string.byte(arg, i)
		end

		local bit32_band_ret = bit32.band(table_create_ret[32], 127)
		table_create_ret[32] = bit32.bor(bit32_band_ret, 64)
		table_create_ret[1] = bit32.band(table_create_ret[1], 248)
		local v16 = unpackField(arg2)
		local v17 = newField()
		local v18 = newField()
		local v19 = newField()
		local v20 = newField()
		local v21 = newField()
		local v22 = newField()
		v18[1] = v16[1]
		v18[2] = v16[2]
		v18[3] = v16[3]
		v18[4] = v16[4]
		v18[5] = v16[5]
		v18[6] = v16[6]
		v18[7] = v16[7]
		v18[8] = v16[8]
		v18[9] = v16[9]
		v18[10] = v16[10]
		v18[11] = v16[11]
		v18[12] = v16[12]
		v18[13] = v16[13]
		v18[14] = v16[14]
		v18[15] = v16[15]
		v18[16] = v16[16]
		v17[1] = 1
		v20[1] = 1

		for i = 254, 0, -1 do
			local v23 = table_create_ret[math.floor(i / 8) + 1]
			local bit32_extract_ret = bit32.extract(v23, i % 8)
			swapIf(v17, v18, bit32_extract_ret)
			swapIf(v19, v20, bit32_extract_ret)
			fieldAdd(v21, v17, v19)
			fieldSub(v17, v17, v19)
			fieldAdd(v19, v18, v20)
			fieldSub(v18, v18, v20)
			fn18(v20, v21, v21)
			fn18(v22, v17, v17)
			fn18(v17, v19, v17)
			fn18(v19, v18, v21)
			fieldAdd(v21, v17, v19)
			fieldSub(v17, v17, v19)
			fn18(v18, v17, v17)
			fieldSub(v19, v20, v22)
			fn18(v17, v19, v15)
			fieldAdd(v17, v17, v20)
			fn18(v19, v19, v17)
			fn18(v17, v20, v22)
			fn18(v20, v18, v16)
			fn18(v18, v21, v21)
			swapIf(v17, v18, bit32_extract_ret)
			swapIf(v19, v20, bit32_extract_ret)

			if arg3 and i % arg3 == 0 then
				task.wait()
			else
			end
		end

		fn21(v19, v19, arg3)
		fn18(v17, v17, v19)
		return fn20(v17)
	end

	local function toHex(arg)
		return (string.gsub(arg, ".", function(arg2)
			return string.format("%02x", string.byte(arg2))
		end))
	end

	local function fromHex(arg)
		return (string.gsub(arg, "%x%x", function(arg2)
			return string.char(tonumber(arg2, 16))
		end))
	end

	local str3 = string.char(9) .. string.rep("\000", 31)

	local function generateKeyPair()
		local v16 = Random.new()

		local ok, result = pcall(function()
			return game:GetService("HttpService"):GenerateGUID(false)
		end)

		local concat = table.concat
		local tbl3 = {}

		if not (ok and result) then
			result = ""
		end

		local str4 = tostring(os.clock())
		local str5 = tostring(tick())
		local str6 = tostring(v16:NextInteger(0, 2147483647))
		local str7 = tostring(v16:NextNumber())
		local v17 = table.pack(tostring({}))
		tbl3[1] = result
		tbl3[2] = str4
		tbl3[3] = str5
		tbl3[4] = str6
		tbl3[5] = str7

		do
			local values = table.pack(table.unpack(v17, 1, v17.n))
			table.move(values, 1, values.n, 6, tbl3)
		end

		local v18 = fromHex(hmacSha256Hex(concat(tbl3, "|"), "vgkx-priv|" .. tostring(v16:NextInteger(0, 2147483647))))
		local v19 = table.pack(toHex(x25519(v18, str3, 16)))
		return v18, table.unpack(v19, 1, v19.n)
	end

	deriveSessionKey = function(arg, arg2, arg3)
		if type(arg3) ~= "string" then
			return nil
		end

		if #arg3 ~= 64 then
			return nil
		end

		if not string.match(arg3, "^%x+$") then
			return nil
		end
		local v16 = string.lower(arg3)
		local v17 = x25519(arg, fromHex(v16), 16)
		if v17 ~= string.rep("\000", 32) then
			return hmacSha256Hex("jpFqXVSFp6qxhy7deHzV24uR", "vgkx|" .. toHex(v17) .. "|" .. arg2 .. "|" .. v16)
		end
		return nil
	end

	handshake.OnClientInvoke = function(arg, arg2, arg3, arg4)
		if arg ~= "codes" then
			do
				local v20 = arg

				xpcall(function()
					if v20 then
						return v20 + 1
					end
				end, function()
					LPH_CRASH()
				end)

				if v20 then
					challenge = v20
				else
					challenge = (challenge - (challenge * 4.382 + challenge / 0.921 - 8123)) % 10000000
				end
			end

			local n29 = violation

			if n29 == guardedValue() then
				n29 = 0
			end

			if type(n29) ~= "number" then
				n29 = tonumber(string.match(tostring(n29), "^%d+")) or 0
			end

			local tbl3 = {
				proof1 / 9224 + (challenge * 5.235 + challenge / 0.832 - 3121),
				proof2 * 8123 + (challenge * 7.112 + challenge / 1.214 - 9921),
				proof3 / 2642 + (challenge * 3.841 + challenge / 0.551 - 631),
			}
			tbl3[4] = proof4 / 5891 + (challenge * 8.551 + challenge / 2.111 - 1112)
			tbl3[5] = proof5 * 9321 + (challenge * 4.245 + challenge / 0.912 - 7211)
			tbl3[6] = proof6 / 5213 + (challenge * 6.771 + challenge / 1.932 - 5412)
			tbl3[7] = proof7 / 9312 + (challenge * 5.871 + challenge / 1.421 - 4321)
			tbl3[8] = proof8 / 2415 + (challenge * 7.521 + challenge / 0.711 - 8821)
			tbl3[9] = proof9 * 7819 + (challenge * 6.241 + challenge / 1.831 - 6111)
			tbl3[10] = proof10 / 9482 + (challenge * 4.111 + challenge / 1.221 - 7777)
			tbl3[11] = proof11 / 5812 + (challenge * 8.333 + challenge / 0.555 - 8888)
			tbl3[12] = proof12 / 2414 + (challenge * 3.999 + challenge / 1.999 - 9999)
			tbl3[13] = proof13 * 5891 + (challenge * 4.444 + challenge / 1.444 - 4444)
			tbl3[14] = proof14 / 8289 + (challenge * 7.777 + challenge / 1.111 - 1111)
			tbl3[15] = proof15 / 8531 + (challenge * 9.111 + challenge / 1.555 - 5555)
			tbl3[16] = proof16 / 5312 + (challenge * 2.14 + challenge / 1.23 - 4142)
			tbl3[17] = proof17 * 8351 + (challenge * 6.999 + challenge / 2.222 - 2222)
			tbl3[18] = proof18 / 8453 + (challenge * 5.111 + challenge / 0.777 - 7771)
			tbl3[19] = proof19 / 5102 + (challenge * 7.333 + challenge / 1.667 - 3331)
			tbl3[20] = proof20 * 5832 + (challenge * 6.555 + challenge / 1.222 - 1331)
			tbl3[21] = proof21 / 6921 + (challenge * 8.111 + challenge / 1.555 - 5557)
			tbl3[22] = proof22 / 3912 + (challenge * 3.444 + challenge / 0.999 - 2998)
			tbl3[23] = proof23 * 8532 + (challenge * 6.842 + challenge / 1.413 - 4218)
			tbl3[24] = proof24 / 2413 + (challenge * 5.124 + challenge / 0.738 - 6294)
			tbl3[25] = proof25 / 5321 + (challenge * 7.928 + challenge / 1.873 - 3517)
			tbl3[26] = proof26 / 2138 + (challenge * 4.213 + challenge / 2.521 - 8347)
			return n29 + (challenge * 6.153 + challenge / 6.753 - 245634), tbl3
		end

		local flag2 = type(arg2) == "string" and #arg2 < 64
		local flag3 = false

		if sessionKey then
			local v20 = nil
			arg4 = nil
			local v21 = nil

			if flag2 then
				local v22 = nil
				arg4 = nil
				v21 = nil

				if typeof(arg3) ~= "buffer" then
					arg3 = v22
				else
					local v23 = nil
					arg4 = nil
					v21 = nil

					if buffer.len(arg3) > 400 then
						arg3 = v23
					else
						local ok, result = pcall(decryptMessage, sessionKey, "q", arg2, arg3)
						arg3 = nil
						arg4 = nil
						v21 = nil

						if ok then
							local ok2, result2, result3, result4, result5 = pcall(string.unpack, "<s1s1s1", result)
							arg3 = nil
							arg4 = nil
							v21 = nil

							if ok2 then
								arg3 = nil
								arg4 = nil
								v21 = nil

								if result2 == arg2 then
									arg3 = nil

									if result3 ~= "" then
										arg3 = result3
									end

									arg4 = nil

									if result4 ~= "" then
										arg4 = result4
									end

									v21 = nil

									if type(result5) == "number" then
										v21 = nil

										if not (result5 > #result) then
											local ok3, result6 = pcall(string.unpack, "<s1", result, result5)
											v21 = nil

											if ok3 then
												v21 = nil

												if type(result6) == "string" then
													v21 = result6
												end
											end
										end
									end
								end
							end
						end
					end
				end
			else
				arg3 = v20
			end

			if v21 then
				flag3 = true

				if #v21 == 16 then
					if string.sub(v21, 8, 8) == string.sub(arg2, 3, 3) then
						local ok, result =
							pcall(hmacSha256Hex, sessionKey, "dcy|" .. arg2 .. "|" .. string.sub(v21, 1, 8))

						if
							ok
							and type(result) == "string"
							and not (24 > #result)
							and string.sub(result, 1, 8) == string.sub(v21, 9, 16)
						then
							local v22 = makeDecoyReport(string.sub(result, 9))
							local delay = task.delay
							local n29 = 1 + (tonumber(string.sub(result, 17, 18), 16) or 0) / 255 * 4

							delay(n29, function()
								if reports then
									reports[#reports + 1] = encodeReport(v22)
									return
								end
							end)
						end
					end
				end
			end
		end

		if type(arg4) == "string" and not (#arg4 > 60) then
			pcall(onServerText, arg4)
		end

		pcall(checkBeforeReply)
		pcall(checkBeforeReply2)
		pcall(checkWatchedTables)
		pcall(checkReportQueue)
		local tbl3 = {}

		if type(arg3) == "string" and not (#arg3 >= 40) and reports.canaryDone ~= arg3 then
			reports.canary = arg3
		end

		local canaryDone = reports.canaryDone
		local n29 = 0

		if type(canaryDone) == "string" then
			tbl3[1] = "4510:" .. canaryDone
			n29 = 1
		end

		if flag3 then
			n29 += 1
			tbl3[n29] = "4518:2"
		end

		local so = eventCounts.so

		if so and not (1 > so) then
			n29 += 1
			tbl3[n29] = "4596:" .. math.min(eventCounts.so, 9999)
		end

		local n30 = #reports

		for i = math.max(1, n30 - (200 - n29) + 1), n30 do
			tbl3[#tbl3 + 1] = decodeReport(reports[i])
		end

		local str4 = table.concat(loopTicks, ",")
		local v20 = table.create(#tbl3)

		for i = 1, #tbl3 do
			v20[i] = tostring(tbl3[i])
		end

		local str5 = table.concat(v20, ",")
		local v21 = nil
		local v22

		if rotatingKey then
			local v23 = nil

			if type(arg2) ~= "string" then
				v22 = v23
			else
				local v24 = nil

				if #arg2 < 64 then
					local ok, result = pcall(hmacSha256Hex, rotatingKey, "v2|" .. arg2 .. "|" .. str5 .. "|" .. str4)
					local ok2, result2 = pcall(hmacSha256Hex, rotatingKey, "rot|" .. arg2)
					local v25 = nil

					if ok then
						local v26 = nil

						if ok2 then
							local v27 = nil

							if type(result) ~= "string" then
								v22 = v27
							else
								local v28 = nil

								if type(result2) ~= "string" then
									v22 = v28
								else
									rotatingKey = result2
									v22 = result
								end
							end
						else
							v22 = v26
						end
					else
						v22 = v25
					end
				else
					v22 = v24
				end
			end
		else
			v22 = v21
		end

		local v23 = nil
		local v24

		if sessionKey then
			local v25 = nil

			if flag2 then
				local ok, result = pcall(hmacSha256Hex, sessionKey, SECRET .. "|" .. arg2 .. "|" .. str5)
				local v26 = nil

				if ok then
					v24 = result
				else
					v24 = v26
				end
			else
				v24 = v25
			end
		else
			v24 = v23
		end

		local v25 = getPlatform()
		if not (sessionKey and flag2) then
			return tbl3, v24, v25, str4, v22
		end

		local ok, result = pcall(function()
			local v26 = table.create(#v20 + 1)
			v26[1] = string.pack("<s1s1s1s3s1I2", arg2, v24 or "", v25, str4, v22 or "", #v20)

			for i = 1, #v20 do
				local n31 = i + 1
				local pack = string.pack
				local n32

				if type(tbl3[i]) == "number" then
					n32 = 0
				else
					n32 = 1
				end

				v26[n31] = pack("<Bs3", n32, v20[i])
			end

			return encryptMessage(sessionKey, "a", arg2, table.concat(v26))
		end)

		if ok then
			return result
		end
		return tbl3, v24, v25, str4, v22
	end

	newKeyPair = generateKeyPair
end

task.spawn(function()
	local Lighting = game:GetService("Lighting")

	local function readLighting()
		return {
			Ambient = Lighting.Ambient,
			OutdoorAmbient = Lighting.OutdoorAmbient,
			Brightness = Lighting.Brightness,
			FogEnd = Lighting.FogEnd,
			Exposure = Lighting.ExposureCompensation,
			ClockTime = Lighting.ClockTime,
			GlobalShadows = Lighting.GlobalShadows,
		}
	end

	task.wait(5)
	local v13 = readLighting()
	local tbl3 = {}
	local tbl4 = {}

	local function fn12(arg, arg2, arg3, arg4, arg5)
		if arg2 then
			tbl3[arg] = (tbl3[arg] or 0) + 1
			local v14 = tbl3[arg]
			local ok, result, v15, n29

			if arg4 then
				if not (arg4 > v14) then
					if not arg5 then
						violation = arg3
						reportViolation()
						return
					end

					if not tbl4[arg3] then
						tbl4[arg3] = true
						ok, result = pcall(arg5)
						v15 = reports
						n29 = #reports + 1

						if not (ok and result) then
							result = "x"
						end

						v15[n29] = encodeReport(arg3 .. ":" .. result)
						return
					end
				end

				return
			else
				if 3 > v14 then
					return
				end

				if arg5 then
					if tbl4[arg3] then
						return
					end
					tbl4[arg3] = true
					ok, result = pcall(arg5)
					v15 = reports
					n29 = #reports + 1

					if not (ok and result) then
						result = "x"
					end

					v15[n29] = encodeReport(arg3 .. ":" .. result)
					return
				end
			end

			violation = arg3
			reportViolation()
			return
		end

		tbl3[arg] = 0
	end

	local now = os.clock()
	local n29 = -100
	local tbl5 = {}
	local module = nil

	pcall(function()
		local playerScripts = localPlayer:FindFirstChild("PlayerScripts")
		local graphics

		if playerScripts then
			graphics = playerScripts:FindFirstChild("Graphics")
		else
			graphics = nil
		end

		if graphics and graphics:IsA("ModuleScript") then
			module = require(graphics)
			return
		end
	end)

	local function isStorm()
		local attribute = localPlayer:GetAttribute("StormUntil")
		local flag2 = type(attribute) == "number"
		if flag2 then
			return attribute > workspace:GetServerTimeNow() - 5
		end
		return flag2
	end

	local function shouldSkip(arg)
		local loadingScreen = localPlayer.PlayerGui:FindFirstChild("LoadingScreen")
		if loadingScreen and loadingScreen:IsA("ScreenGui") and loadingScreen.Enabled then
			return true
		end
		local humanoid = arg:FindFirstChildOfClass("Humanoid")
		if not humanoid then
			return true
		end

		if not (humanoid.Health > 0) then
			return true
		end
		local playerGui = localPlayer.PlayerGui
		if playerGui:FindFirstChild("InstaPicLive") then
			return true
		end

		if playerGui:FindFirstChild("GraphicsBenchmark") then
			return true
		end

		if playerGui:FindFirstChild("PictureMode") then
			return true
		end

		if localPlayer:GetAttribute("IntroDone") ~= true and not (os.clock() - now >= 300) then
			return true
		end

		if localPlayer.PlayerGui:FindFirstChild("CharacterCreation") then
			return true
		end

		if localPlayer:GetAttribute("Seated") == true then
			return true
		end

		if localPlayer:GetAttribute("UiWindowOpen") == true then
			return true
		end

		if localPlayer:GetAttribute("HotbarHidden") == true then
			return true
		end

		if localPlayer:GetAttribute("InShopRoom") == true then
			return true
		end

		if localPlayer:GetAttribute("Spectating") == true then
			return true
		end

		if localPlayer:GetAttribute("InCall") == true then
			return true
		end

		if localPlayer:GetAttribute("InventoryOpen") == true then
			return true
		end

		if arg:GetAttribute("Ragdolled") == true then
			return true
		end

		if arg:GetAttribute("IsDunking") == true then
			return true
		end

		if os.clock() - n29 >= 4 then
			return false
		end
		return true
	end

	local clockTime = nil
	local result

	while task.wait(0.4) do
		loopTicks[9] = loopTicks[9] + 1
		local v14 = readLighting()

		if localPlayer:GetAttribute("OnCourt") == true then
			n29 = os.clock()
		end

		local v15 = isStorm()
		local flag2 = not v15
		local flag3

		if v15 then
			flag3 = flag2
		else
			flag3 = math.max(v14.Ambient.R, v14.Ambient.G, v14.Ambient.B) > 0.55
		end

		fn12("amb", flag3, 2301, 5)
		local flag4

		if v15 then
			flag4 = flag2
		else
			flag4 = math.max(v14.OutdoorAmbient.R, v14.OutdoorAmbient.G, v14.OutdoorAmbient.B) > 0.8
		end

		fn12("outamb", flag4, 2302, 5)

		local ok, result2 = pcall(function()
			local flag5 = localPlayer:GetAttribute("InCarMenu") == true
			if flag5 then
				return game:GetService("Lighting"):FindFirstChild("CarStageFocus") ~= nil
			end
			return flag5
		end)

		ok = ok and result2 == true and v14.FogEnd <= 500

		if ok then
			ok = v14.FogEnd < v13.FogEnd
		end

		local flag5

		if v15 then
			flag5 = flag2
		else
			flag5 = not ok
		end

		flag5 = flag5 and math.abs(v14.FogEnd - v13.FogEnd) > 1000
		fn12("fog", flag5, 2304, 5)
		local flag6

		if v15 then
			flag6 = flag2
		else
			flag6 = v14.Brightness > 2.15
		end

		fn12("bright", flag6, 2305, 5)
		local flag7

		if v15 then
			flag7 = flag2
		else
			flag7 = v14.Exposure > 1 or v14.Exposure < -0.3
		end

		local join = false
		fn12("exposure", flag7, 2310, 5)
		local Lighting2 = game:GetService("Lighting")
		local n30 = math.max(v14.Ambient.R, v14.Ambient.G, v14.Ambient.B)
		local n31 = math.max(v14.OutdoorAmbient.R, v14.OutdoorAmbient.G, v14.OutdoorAmbient.B)
		local str3

		if 0.6 >= n30 then
			if 0.84 >= n31 then
				if 2.3 >= v14.Brightness then
					if v14.Exposure <= 1 then
						if v14.Exposure >= -0.35 then
							str3 = nil
							n30 = nil

							if 0.97 >= Lighting2.EnvironmentDiffuseScale then
								tbl3.caps = 0
							else
								n30 = Lighting2.EnvironmentDiffuseScale
								str3 = "diffuse"
								join = true
							end
						else
							n30 = v14.Exposure
							str3 = "exposure"
							join = true
						end
					else
						n30 = v14.Exposure
						str3 = "exposure"
						join = true
					end
				else
					n30 = v14.Brightness
					str3 = "brightness"
					join = true
				end
			else
				str3 = "outdoor"
				n30 = n31
				join = true
			end
		else
			str3 = "ambient"
			join = true
		end

		if join then
			if v15 then
				tbl3.caps = 0
			else
				local caps = tbl3.caps or 0
				tbl3.caps = caps + 1

				if not (5 > tbl3.caps or tbl4[2325]) then
					tbl4[2325] = true
					reports[#reports + 1] = encodeReport(("2325:%s:%d"):format(str3, math.floor(n30 * 100 + 0.5)))
				end
			end
		end

		if clockTime then
			local n32 = math.abs(v14.ClockTime - clockTime)

			if not (math.min(n32, 24 - n32) > 1) then
				flag2 = nil
			end
		else
			flag2 = nil
		end

		if flag2 then
			local now2 = os.clock()
			tbl5[#tbl5 + 1] = now2

			while tbl5[1] and now2 - tbl5[1] > 30 do
				table.remove(tbl5, 1)
			end

			if not (3 > #tbl5) then
				violation = 2323
				reportViolation()
			end
		end

		clockTime = v14.ClockTime
		local flag8 = false

		if module then
			flag8, result = pcall(module.get, "Shadows")
		end

		fn12(
			"shadows",
			v14.GlobalShadows ~= v13.GlobalShadows and not (flag8 and result == "off") and v13.GlobalShadows == true,
			2324,
			5
		)
		local currentCamera = workspace.CurrentCamera
		local character = localPlayer.Character
		local head, humanoid

		if character then
			head = character:FindFirstChild("Head")
			humanoid = character:FindFirstChildOfClass("Humanoid")
		else
			head = character
			humanoid = character
		end

		if currentCamera then
			if not head then
				humanoid = nil
			end

			if not humanoid or characterNotReady or shouldSkip(character) then
				tbl3.scriptable = 0
				tbl3.subject = 0
				tbl3.camdist = 0
			end
		else
			head = currentCamera
			tbl3.scriptable = 0
			tbl3.subject = 0
			tbl3.camdist = 0
			continue
		end
	end
end)

do
	local StarterPlayer = game:GetService("StarterPlayer")
	local Stats = game:GetService("Stats")
	local reported = {}

	local function report(code)
		if reported[code] then
			return
		end
		reported[code] = true
		reports[#reports + 1] = encodeReport(code)
	end

	task.spawn(function()
		task.wait(8)

		while true do
			if pcall(function()
				return game.HttpGet
			end) then
				report(4107)
			end

			if
				pcall(function()
					local intValue = Instance.new("IntValue")
					intValue.RobloxLocked = true
					intValue:Destroy()
				end)
			then
				report(4108)
			end

			task.wait(30)
		end
	end)

	task.spawn(function()
		local flag2 = false
		local n29 = 0
		local tbl4 = {}

		local function fn12(arg, arg2, arg3, arg4)
			if arg2 then
				tbl4[arg] = (tbl4[arg] or 0) + 1

				if not (arg4 > tbl4[arg]) then
					if arg3 ~= 4106 then
						report(arg3)
						return
					end

					if not (flag2 or n29 >= 4) then
						flag2 = true
						n29 += 1
						local v13 = reports
						local n30 = #reports + 1
						local str3

						if n29 ~= 1 then
							str3 = "4106:" .. n29
						else
							str3 = 4106
						end

						v13[n30] = encodeReport(str3)

						task.delay(30, function()
							tbl4.sit = 0
							flag2 = false
						end)

						return
					end
				end

				return
			end

			tbl4[arg] = 0
		end

		local tbl5 = nil
		local v13 = nil

		while task.wait(0.5) do
			loopTicks[10] = loopTicks[10] + 1
			local character = localPlayer.Character
			local humanoid = character and character:FindFirstChildOfClass("Humanoid")

			if humanoid and not (humanoid.Health <= 0) and not characterNotReady then
				if character ~= v13 then
					tbl5 = {
						walk = humanoid.WalkSpeed,
						jumpP = humanoid.JumpPower,
						jumpH = humanoid.JumpHeight,
						hip = humanoid.HipHeight,
					}
					v13 = character
				end

				fn12(
					"walk",
					humanoid.WalkSpeed > math.max(math.max(StarterPlayer.CharacterWalkSpeed, tbl5.walk) + 2, 25),
					4101,
					2
				)

				if humanoid.UseJumpPower then
					fn12(
						"jump",
						humanoid.JumpPower > math.max(StarterPlayer.CharacterJumpPower, tbl5.jumpP) + 10,
						4102,
						2
					)
				else
					fn12(
						"jump",
						humanoid.JumpHeight > math.max(StarterPlayer.CharacterJumpHeight, tbl5.jumpH) + 1.3,
						4102,
						2
					)
				end

				fn12("hip", math.abs(humanoid.HipHeight - tbl5.hip) > 1.5, 4103, 2)
				local n30 = 0

				for _, child in ipairs(character:GetChildren()) do
					if child:IsA("Humanoid") then
						n30 += 1
					end
				end

				fn12("humcount", n30 > 1, 4104, 1)
				fn12("sit", humanoid.Sit and not humanoid.SeatPart, 4106, 3)
			else
				table.clear(tbl4)
				tbl5 = nil
				v13 = nil
			end
		end
	end)

	task.spawn(function()
		task.wait(10)

		pcall(function()
			Stats.MemoryTrackingEnabled = true
		end)

		local flag2 = false

		pcall(function()
			flag2 = Stats.MemoryTrackingEnabled
		end)

		if not flag2 then
			return
		end
		local tbl4 = {}

		for _, v13 in ipairs({
			"Internal",
			"Gui",
			"LuaHeap",
			"HttpCache",
			"Script",
			"Sounds",
			"Signals",
			"Animation",
			"Instances",
			"Navigation",
			"GeometryCSG",
			"PhysicsParts",
			"GraphicsParts",
			"TerrainVoxels",
			"GraphicsTerrain",
			"GraphicsTexture",
			"StreamingSounds",
			"PhysicsCollision",
			"GraphicsMeshParts",
			"GraphicsParticles",
			"GraphicsSolidModels",
			"GraphicsSpatialHash",
			"GraphicsTextureCharacter",
		}) do
			local ok, result = pcall(function()
				return Enum.DeveloperMemoryTag[v13]
			end)

			if ok and result then
				tbl4[#tbl4 + 1] = result
			end
		end

		local instanceCount = Stats.InstanceCount
		local totalMemoryUsageMb = Stats:GetTotalMemoryUsageMb()
		local n29 = 0
		local now = os.clock()
		local now2 = nil
		local v13 = nil
		local v14 = nil
		local tbl5 = {}

		while task.wait() do
			pcall(function()
				local instanceCount2 = Stats.InstanceCount
				local totalMemoryUsageMb2 = Stats:GetTotalMemoryUsageMb()
				local n30 = totalMemoryUsageMb2 - totalMemoryUsageMb
				local n31 = instanceCount2 - instanceCount
				local flag3 = totalMemoryUsageMb ~= totalMemoryUsageMb2 and n30 >= 7 and os.clock() - now > 10
				local n32 = 0

				for _, v15 in ipairs(tbl4) do
					n32 += Stats:GetMemoryUsageMbForTag(v15)
				end

				if now2 and not (3.5 > os.clock() - now2) then
					now2 = nil
				end

				local n33 = totalMemoryUsageMb2 - n32

				if flag3 then
					local n34 = n33 - n29

					if n33 ~= n29 and not (math.abs(n34 - n30) > 0.3) then
						if now2 and (not v14 or n34 >= v14 or n31 == 3) then
							local n35 = now2 and os.clock() - now2
							local n36 = math.abs(n34 - (v14 or 0))

							if now2 and (n31 == 3 or tbl5[#tbl5] == 3) then
								if
									n34 > v14
									and not (7 > n34)
									and not (n34 > 12)
									and not (0.1 > n36)
									and not (n36 > 4)
								then
									now2 = nil
									task.wait(2.5)
									local n37 = Stats:GetTotalMemoryUsageMb() - v13
									local v15 = math.ceil(#tbl5 / n35)

									if not (10 > n37 or n37 > 35 or (57 > v15 or 0.7 > n35)) then
										report(4109)
									end
								end
							end
						else
							now2 = os.clock()
							v13 = totalMemoryUsageMb
							v14 = n34
							tbl5 = {}
						end
					end
				end

				if now2 then
					table.insert(tbl5, n31)
				end

				totalMemoryUsageMb = totalMemoryUsageMb2
				instanceCount = instanceCount2
				n29 = n33
			end)
		end
	end)
end

do
	local ContentProvider = game:GetService("ContentProvider")
	local reported = {}

	local function report(code)
		if reported[code] then
			return
		end
		reported[code] = true
		reports[#reports + 1] = encodeReport(code)
	end

	task.spawn(function()
		task.wait(12)

		while true do
			for _, v13 in ipairs({
				function()
					return workspace:Kick("")
				end,
				function()
					return workspace:FireServer(1)
				end,
				function()
					return game.____
				end,
			}) do
				if pcall(v13) then
					report(4401)
				end
			end

			local remoteEvent = Instance.new("RemoteEvent")
			local tbl4 = {}
			tbl4[1] = tbl4

			if pcall(function()
				remoteEvent:FireServer(tbl4)
			end) then
				report(4402)
			end

			remoteEvent:Destroy()
			task.wait(30)
		end
	end)

	local tbl4 = {
		{ "rbxasset://gca", 4301 },
		{ "rbxasset://gca/", 4301 },
		{ "rbxasset://custom/", 4302 },
		{ "rbxasset://custom", 4302 },
		{ "rbxasset://SELIWARE", 4303 },
		{ "rbxasset://velocity_assets", 4304 },
	}

	task.spawn(function()
		task.wait(15)

		while true do
			for _, v13 in ipairs(tbl4) do
				pcall(function()
					ContentProvider:PreloadAsync({ v13[1] })
				end)

				local ok, result = pcall(function()
					return ContentProvider:GetAssetFetchStatus(v13[1])
				end)

				if ok and result == Enum.AssetFetchStatus.Success then
					report(v13[2])
				end
			end

			task.wait(30)
		end
	end)
end

local tbl3

do
	local ContentProvider = game:GetService("ContentProvider")
	local reported = {}

	local function report(code)
		if reported[code] then
			return
		end
		reported[code] = true
		reports[#reports + 1] = encodeReport(code)
	end

	local tbl5 = { 30, "rbxassetid://139628202576511" }
	tbl3 = { 38, "rbxassetid://2406617031" }
	local tbl6 = {
		{ 1, "http://www.roblox.com/asset/?id=15861930865" },
		{ 1, "http://www.roblox.com/asset/?id=13329667664" },
		{ 2, "rbxassetid://120330515197752" },
		{ 3, "rbxassetid://11558559086" },
		{ 3, "rbxassetid://14840862230" },
		{ 4, "rbxassetid://13387627918" },
		{ 5, "rbxassetid://19005999590" },
		{ 5, "rbxassetid://80114840017452" },
		{ 5, "rbxassetid://111833693501471" },
		{ 6, "rbxassetid://1204397029" },
		{ 7, "rbxassetid://74812558983299" },
		{ 8, "rbxassetid://4911962991" },
		{ 4, "rbxassetid://13711943220" },
		{ 9, "rbxassetid://74360183964831" },
		{ 9, "rbxassetid://91717322021928" },
		{ 9, "rbxassetid://106985554407226" },
		{ 9, "rbxassetid://137206543747815" },
		{ 9, "rbxassetid://76383795824440" },
		{ 9, "rbxassetid://111973669155622" },
		{ 10, "rbxassetid://4998267428" },
		{ 10, "rbxassetid://87276827891567" },
		{ 8, "rbxassetid://3570695787" },
		{ 11, "rbxasset://velocity_assets" },
		{ 12, "rbxasset://wave" },
		{ 12, "rbxasset://wave_assets" },
		{ 12, "rbxasset://wavett" },
		{ 13, "rbxassetid://6065821980" },
		{ 14, "rbxassetid://11389137937" },
		{ 14, "rbxassetid://6065821596" },
		{ 14, "rbxassetid://6065775281" },
		{ 15, "rbxassetid://15088255768" },
		{ 16, "http://www.roblox.com/asset/?id=107845011312901" },
		{ 17, "rbxassetid://5642383285" },
		{ 17, "rbxassetid://1513966937" },
		{ 17, "rbxassetid://1188942192" },
		{ 17, "rbxassetid://483437370" },
		{ 17, "rbxassetid://483448923" },
		{ 8, "rbxassetid://130516018594923" },
		{ 8, "rbxassetid://18406573371" },
		{ 8, "rbxassetid://3926305904" },
		{ 8, "rbxassetid://14122651741" },
		{ 8, "rbxassetid://6014261993" },
		{ 8, "rbxassetid://11520996670" },
		{ 8, "rbxassetid://11520882762" },
		{ 8, "rbxassetid://11436779516" },
		{ 8, "rbxassetid://11435586663" },
		{ 8, "http://www.roblox.com/asset/?id=7734053495" },
		{ 8, "http://www.roblox.com/asset/?id=7734053426" },
		{ 8, "http://www.roblox.com/asset/?id=7733960981" },
		{ 8, "http://www.roblox.com/asset/?id=10723407389" },
		{ 8, "http://www.roblox.com/asset/?id=10723406299" },
		{ 8, "http://www.roblox.com/asset/?id=10723365457" },
		{ 8, "http://www.roblox.com/asset/?id=10137941941" },
		{ 8, "http://www.roblox.com/asset/?id=11036884234" },
		{ 8, "http://www.roblox.com/asset/?id=12977615774" },
		{ 8, "http://www.roblox.com/asset/?id=9619665977" },
		{ 8, "http://www.roblox.com/asset/?id=12978095818" },
		{ 8, "rbxassetid://4155801252" },
		{ 8, "rbxassetid://4031889928" },
		{ 8, "rbxassetid://4996891970" },
		{ 8, "rbxassetid://4805639000" },
		{ 8, "http://www.roblox.com/asset/?id=6035047409" },
		{ 8, "http://www.roblox.com/asset/?id=6035067836" },
		{ 8, "http://www.roblox.com/asset/?id=6031280882" },
		{ 8, "rbxassetid://86292495586194" },
		{ 8, "rbxassetid://3560564077" },
		{ 8, "rbxassetid://9886659671" },
		{ 8, "rbxassetid://6276641225" },
		{ 8, "rbxassetid://10709791437" },
		{ 18, "http://www.roblox.com/asset/?id=130188194486745" },
		{ 18, "http://www.roblox.com/asset/?id=10734896206" },
		{ 19, "http://www.roblox.com/asset/?id=1316045217" },
		{ 20, "http://www.roblox.com/asset/?id=5554236805" },
		{ 20, "http://www.roblox.com/asset/?id=6031094682" },
		{ 21, "rbxassetid://6282522798" },
		{ 22, "http://www.roblox.com/asset/?id=6031094678" },
		{ 22, "http://www.roblox.com/asset/?id=6031094677" },
		{ 22, "http://www.roblox.com/asset/?id=6031082527" },
		{ 22, "http://www.roblox.com/asset/?id=80999662900595" },
		{ 22, "http://www.roblox.com/asset/?id=126006375824005" },
		{ 22, "http://www.roblox.com/asset/?id=117788349049947" },
		{ 23, "rbxassetid://7733717447" },
		{ 23, "rbxassetid://7733658504" },
		{ 23, "rbxassetid://6034818372" },
		{ 24, "rbxassetid://14768967526" },
		{ 25, "rbxassetid://92661965333918" },
		{ 26, "rbxassetid://10709790948" },
		{ 27, "rbxassetid://139785960036434" },
		{ 28, "rbxassetid://126987373762224" },
		{ 28, "rbxassetid://72824869889812" },
		{ 29, "rbxassetid://82522249020124" },
		{ 9, "rbxasset://RonixExploit/roni_icon123.png" },
		{ 30, "rbxassetid://137842439297855" },
		{ 30, "rbxassetid://2764171053" },
		{ 6, "rbxassetid://1352543873" },
		{ 30, "rbxassetid://14317581285" },
		{ 30, "rbxassetid://3944680095" },
		{ 30, "rbxassetid://10709818534" },
		{ 30, "rbxassetid://10709782230" },
		{ 30, "rbxassetid://10734884548" },
		{ 30, "rbxassetid://6065821086" },
		{ 30, "rbxassetid://11485237333" },
		{ 30, "rbxassetid://11481010000" },
		{ 30, "rbxassetid://5054663650" },
		{ 30, "rbxassetid://7445543667" },
		{ 30, "rbxassetid://16755289922" },
		{ 30, "rbxassetid://4483362458" },
		{ 30, "rbxassetid://14808185803" },
		{ 30, "rbxassetid://11559270573" },
		{ 30, "rbxassetid://13363121645" },
		{ 30, "rbxassetid://11558444554" },
		{ 30, "rbxassetid://13462268450" },
		{ 30, "rbxassetid://13462271395" },
		{ 30, "rbxassetid://13365407660" },
		{ 30, "rbxassetid://13569242972" },
		{ 30, "rbxassetid://14806239806" },
		{ 30, "rbxassetid://12730597972" },
		{ 30, "rbxassetid://5034768003" },
		{ 17, "rbxassetid://6578871732" },
		{ 30, "rbxassetid://6579106223" },
		{ 30, "rbxassetid://474172996" },
		{ 30, "rbxassetid://4427304036" },
		{ 30, "rbxassetid://5492252477" },
		{ 30, "rbxassetid://2454009026" },
		{ 30, "rbxassetid://588745174" },
		{ 30, "rbxassetid://5053765125" },
		{ 30, "rbxassetid://4623529748" },
		{ 30, "rbxassetid://4800232219" },
		{ 30, "rbxassetid://4640027304" },
		{ 30, "rbxassetid://4640027213" },
		{ 30, "rbxassetid://13376716936" },
		{ 30, "rbxassetid://13388360023" },
		{ 30, "rbxassetid://14806198159" },
		{ 30, "rbxassetid://7368471234" },
		{ 30, "rbxassetid://112971167999062" },
		{ 30, "rbxassetid://6034767608" },
		{ 30, "rbxassetid://6022668898" },
		{ 30, "rbxassetid://101025591575185" },
		{ 30, "rbxassetid://18274452449" },
		{ 30, "rbxassetid://128797200442698" },
		tbl5,
		{ 30, "rbxassetid://129380150574313" },
		{ 30, "rbxassetid://74268315755026" },
		{ 30, "rbxassetid://131920135912699" },
		{ 30, "rbxassetid://108270041153906" },
		{ 30, "rbxassetid://120056247050601" },
		{ 30, "rbxassetid://120458671764177" },
		{ 30, "rbxassetid://133601737414791" },
		{ 30, "rbxassetid://11801116249" },
		{ 30, "rbxassetid://17249150521" },
		{ 30, "rbxassetid://132776683490024" },
		{ 30, "rbxassetid://125286523813740" },
		{ 30, "rbxassetid://14086106160" },
		{ 30, "rbxassetid://13441695981" },
		{ 30, "rbxassetid://15055300199" },
		{ 30, "rbxassetid://10734950309" },
		{ 30, "rbxassetid://106904366047815" },
		{ 30, "rbxassetid://139029764580322" },
		{ 30, "rbxassetid://106175938923146" },
		{ 30, "rbxassetid://96845738268609" },
		{ 30, "rbxassetid://128723106852543" },
		{ 30, "rbxassetid://111247479525449" },
		{ 30, "rbxassetid://13501536501" },
		{ 30, "rbxassetid://15349103172" },
		{ 30, "rbxassetid://17844466965" },
		{ 30, "rbxassetid://17844524510" },
		{ 30, "rbxassetid://17755489650" },
		{ 30, "rbxassetid://17439455786" },
		{ 30, "rbxassetid://18274756619" },
		{ 30, "rbxassetid://18274800017" },
		{ 30, "rbxassetid://17409044030" },
		{ 30, "rbxassetid://108117559791463" },
		{ 30, "rbxassetid://110803789420086" },
		{ 30, "rbxassetid://126244162339059" },
		{ 30, "rbxassetid://108537517159060" },
		{ 30, "rbxassetid://116839398727495" },
		{ 30, "rbxassetid://112264959079193" },
		{ 30, "rbxassetid://4921527706" },
		{ 30, "rbxassetid://71968920594655" },
		{ 30, "rbxassetid://117817408534198" },
		{ 30, "rbxassetid://82909646051652" },
		{ 30, "rbxassetid://6511490623" },
		{ 30, "rbxassetid://14373395239" },
		{ 30, "rbxassetid://4695575676" },
		{ 30, "rbxassetid://4805274903" },
		{ 30, "rbxassetid://5553946656" },
		{ 30, "rbxassetid://4731371527" },
		{ 30, "rbxassetid://4544052033" },
		{ 31, "rbxasset://awp" },
		{ 32, "rbxasset://SELIWARE" },
		{ 33, "rbxasset://argon" },
		{ 11, "rbxasset://Velocity" },
		{ 9, "rbxasset://RonixExploit" },
		{ 12, "rbxasset://WaveAssets" },
		{ 6, "rbxasset://infiniteyield" },
		{ 34, "rbxasset://newvape" },
		{ 34, "rbxasset://wurst" },
		{ 34, "rbxasset://risesix" },
		{ 34, "rbxasset://newvape/assets/new/blur.png" },
		{ 35, "rbxasset://barlogo.png" },
		{ 35, "rbxasset://pin.png" },
		{ 35, "rbxasset://close.png" },
		{ 35, "rbxasset://settings.png" },
		{ 36, "rbxasset://custom_gloop" },
		{ 37, "rbxassetid://128716345240510" },
		{ 37, "rbxassetid://103881456218503" },
		{ 38, "rbxassetid://5147695474" },
		{ 38, "rbxassetid://5147488658" },
		{ 38, "rbxassetid://129697930" },
		{ 38, "rbxassetid://5147488592" },
		{ 38, "rbxassetid://4113050383" },
		tbl3,
		{ 38, "rbxassetid://6234691350" },
		{ 38, "rbxassetid://3523243755" },
		{ 39, "rbxassetid://11570895459" },
		{ 39, "rbxassetid://3120635703" },
		{ 39, "rbxassetid://4728059490" },
		{ 39, "rbxassetid://8411963035" },
		{ 40, "rbxassetid://6023565894" },
		{ 40, "rbxassetid://6023565896" },
		{ 41, "rbxassetid://97544096941083" },
		{ 42, "rbxassetid://111263549366178" },
		{ 43, "rbxassetid://266543268" },
		{ 43, "rbxassetid://6031094667" },
		{ 43, "rbxassetid://6034818379" },
		{ 44, "rbxassetid://5113592272" },
		{ 45, "rbxassetid://4384403532" },
		{ 45, "rbxassetid://8834748103" },
		{ 45, "rbxassetid://7072725342" },
		{ 45, "rbxassetid://7072719338" },
		{ 45, "rbxassetid://7072720870" },
		{ 45, "rbxassetid://3944703587" },
		{ 45, "rbxassetid://7072706796" },
		{ 45, "rbxassetid://3610239960" },
		{ 45, "rbxassetid://4483345875" },
		{ 46, "rbxassetid://107372407704319" },
		{ 47, "rbxassetid://103682857544461" },
		{ 48, "rbxassetid://114259957240071" },
		{ 49, "rbxassetid://134032283097873" },
		{ 55, "rbxassetid://97682394690683" },
		{ 50, "rbxassetid://105059922903197" },
		{ 51, "rbxassetid://84528813312016" },
		{ 52, "rbxassetid://95816097006870" },
		{ 53, "rbxassetid://136141469398409" },
		{ 54, "rbxassetid://70889581118491" },
	}

	task.spawn(function()
		task.wait(15)

		for _, v13 in ipairs(tbl6) do
			pcall(function()
				ContentProvider:GetAssetFetchStatusChangedSignal(v13[2]):Connect(function()
					local ok, result = pcall(function()
						return ContentProvider:GetAssetFetchStatus(v13[2])
					end)

					if ok and result == Enum.AssetFetchStatus.Success then
						report(4600 + v13[1])
						return
					end
				end)
			end)
		end
	end)

	task.spawn(function()
		local tbl7 = {}

		for i = 1, 6 do
			local function fn12(arg)
				return arg * (i + 2) + i
			end

			tbl7[i] = fn12
		end

		checkWatchedTables("sentinels", tbl7)
		local flag2 = false
		task.wait(14)

		while true do
			for i = 1, #tbl7 do
				local ok, result = pcall(tbl7[i], 5)
				if ok and result == 5 * (i + 2) + i then
					continue
				end

				if not flag2 then
					flag2 = true
					reports[#reports + 1] = encodeReport(4514)
				end

				break
			end

			pcall(function()
				local canary = reports.canary

				if type(canary) == "string" then
					reports.canary = nil
					if not flag2 then
						reports.canaryDone = canary
						return
					end
				end
			end)

			local function fn13()
				return ContentProvider.GetAssetFetchStatus(ContentProvider.GetAssetFetchStatus, "rbxassetid://-9999999")
			end

			if pcall(fn13) then
				report(4403)
			end

			local tbl8 = {}
			tbl8[1] = tbl8

			if pcall(function()
				return ContentProvider:GetAssetFetchStatus(tbl8)
			end) then
				report(4404)
			end

			local function fn14()
				return game["HttpGet\000"]
			end

			if pcall(fn14) then
				report(4405)
			end

			task.wait(30)
		end
	end)

	local tbl7 = {}

	local function report(code)
		local str3 = tostring(code)
		if tbl7[str3] then
			return
		end
		tbl7[str3] = true
		reports[#reports + 1] = encodeReport(code)
	end

	local link = { id = 7 }
	link.link = link
	local tbl8 = { "writeu8", "clamp", "sub" }

	local function fn13()
		return #tbl8 * 1414
	end

	task.spawn(function()
		task.wait(18)

		while true do
			pcall(function()
				if getmetatable(link) ~= nil then
					report(4511)
					return
				end

				if rawget(link, "id") ~= 7 then
					report(4511)
					return
				end

				if rawget(link, "link") ~= link then
					report(4511)
					return
				end
			end)

			local ok, result = pcall(fn13)

			if ok then
				if result ~= 4242 then
					report(4512)
				end
			else
				report(4512)
			end

			for k, v13 in pairs({
				rawset = rawset,
				rawget = rawget,
				rawequal = rawequal,
				rawlen = rawlen,
				next = next,
				select = select,
				setmetatable = setmetatable,
				getmetatable = getmetatable,
			}) do
				local ok2, result2 = pcall(debug.info, v13, "s")
				local ok3, result3 = pcall(debug.info, v13, "l")
				local ok4, result4 = pcall(debug.info, v13, "n")

				if ok2 and ok3 and ok4 then
					if result2 ~= "[C]" then
						report("4513:" .. k)
						continue
					end

					if result3 ~= -1 then
						report("4513:" .. k)
						continue
					end

					if result4 ~= k then
						report("4513:" .. k)
					end
				end
			end

			task.wait(7)
		end
	end)

	local tbl9 = {
		AntiCheat = true,
		Enabled = true,
		KickEnabled = true,
		BanEnabled = true,
		CheckSpeed = true,
		CheckFly = true,
		CheckNoclip = true,
		CheckTeleport = true,
		MaxWalkSpeed = 21,
		MaxJumpPower = 50,
		Detections = 0,
	}
	local v13 = table.clone(tbl9)
	local n33 = math.random(100000, 999999)

	local function kick(arg)
		if arg ~= n33 then
			return nil
		end
		return n33 * 3 + 1
	end

	local function detected(arg)
		if arg ~= n33 then
			return false
		end
		return n33 * 5 + 2
	end

	local function report(arg)
		if arg ~= n33 then
			return nil
		end
		return n33 * 7 + 3
	end

	tbl9.Kick = kick
	tbl9.Detected = detected
	tbl9.Report = report
	local tbl10 = { Kick = { kick, 3, 1 }, Detected = { detected, 5, 2 }, Report = { report, 7, 3 } }
	checkWatchedTables("baitFns", tbl10)
	checkWatchedTables("baitCopy", v13)
	local now = os.clock()

	local thread = task.spawn(function()
		while true do
			task.wait(2)
			now = os.clock()
		end
	end)

	local reported = {}
	local now2 = os.clock()

	local function report(code)
		if reported[code] then
			return
		end
		reported[code] = true
		reports[#reports + 1] = encodeReport(code)
	end

	checkBeforeReply = function()
		local now3 = os.clock()

		if not (10 >= now3 - now2) then
			now = now3
		end

		now2 = now3

		if getmetatable(tbl9) ~= nil then
			report("4520:metatable")
		end

		for k, v14 in v13 do
			if rawget(tbl9, k) ~= v14 then
				report("4520:" .. string.sub(tostring(k), 1, 20))
			end
		end

		for k, v14 in tbl10 do
			local v15 = v14[1]

			if rawget(tbl9, k) ~= v15 then
				report("4521:" .. k .. ":replaced")
			else
				local ok, result = pcall(v14[1], n33, n33)

				if ok then
					if result ~= n33 * v14[2] + v14[3] then
						report("4521:" .. k)
					end
				else
					report("4521:" .. k)
				end
			end
		end

		if coroutine.status(thread) ~= "dead" then
			if now3 - now > 60 then
				report("4522:frozen")
			end

			return
		end

		report("4522:killed")
	end
end

do
	local tbl4 = {
		Recoil = true,
		RecoilSpeed = true,
		RecoilDamper = true,
		RecoilKick = true,
		RecoilAimedReduction = true,
		Spread = true,
		SpreadReductionAimed = true,
		AngleXMax = true,
		AngleYMax = true,
		AngleZMax = true,
		FireRate = true,
		BurstRate = true,
		JamEnabled = true,
		JamChance = true,
		Auto = true,
		Binary = true,
		BurstFireEnabled = true,
		ReloadTime = true,
	}
	local GunConfig = nil
	local AttachmentConfig = nil
	local v14 = nil
	local tbl5 = {}
	checkWatchedTables("gunFunctions", tbl5)
	checkWatchedTables("gunKeys", tbl4)
	local obj2 = setmetatable({}, { __mode = "k" })
	local tbl6 = {}
	local n30 = 0

	local function fn11(arg)
		if type(arg) ~= "number" then
			return (tostring(arg))
		end
		return (string.format("%.4g", arg))
	end

	local function reportGun(arg, arg2, arg3)
		local v15 = string.gsub(string.sub(arg, -40), ":", ".")
		if tbl6[v15] then
			return
		end
		tbl6[v15] = true
		local str3 = "4541:" .. v15

		if arg2 ~= nil then
			local sub = string.sub
			local gsub = string.gsub
			str3 ..= ":" .. fn11(arg2) .. ":" .. gsub(sub(fn11(arg3), 1, 20), ":", ".")
		end

		reports[#reports + 1] = encodeReport(str3)
	end

	tbl3 = function(arg, arg2, arg3, arg4, arg5)
		if 6 >= arg4 then
			if arg5[arg] then
				return
			end
			arg5[arg] = true

			for k, v15 in arg do
				if tbl4[k] and (type(v15) == "number" or type(v15) == "boolean") then
					local v16 = v14
					local n31 = #v14 + 1
					local tbl7 = {}
					local str3

					if arg3 ~= "" then
						str3 = arg3 .. "."
					else
						str3 = ""
					end

					local str4 = str3 .. arg2 .. "." .. tostring(k)
					tbl7[1] = arg
					tbl7[2] = k
					tbl7[3] = v15
					tbl7[4] = str4
					v16[n31] = tbl7
				elseif type(v15) == "table" and k ~= "Products" then
					tbl3(v15, tostring(k), arg2, arg4 + 1, arg5)
				end
			end

			return
		end
	end

	task.spawn(function()
		repeat
			task.wait(1)
		until game:IsLoaded()

		local function fn13()
			local shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared", 60)
			GunConfig = require(shared:WaitForChild("GunConfig", 60))
			AttachmentConfig = require(shared:WaitForChild("AttachmentConfig", 60))
		end

		if pcall(fn13) then
			if type(GunConfig) ~= "table" then
				return
			end

			if type(AttachmentConfig) ~= "table" then
				return
			end
			local tbl7 = {}
			v14 = tbl7
			checkWatchedTables("gunValues", tbl7)
			local tbl8 = {}
			tbl3(GunConfig, "GunConfig", "", 0, tbl8)
			tbl3(AttachmentConfig, "AttachmentConfig", "", 0, tbl8)
			local ok, result = pcall(GunConfig.names)

			if ok and type(result) == "table" then
				for _, v15 in result do
					local ok2, result2 = pcall(GunConfig.get, v15)

					if ok2 and type(result2) == "table" then
						tbl3(result2, tostring(v15), "Gun", 0, tbl8)
					end
				end
			end

			local function fn14(arg, arg2)
				if type(arg) ~= "table" then
					return
				end

				for k, v15 in arg do
					if type(k) == "string" and type(v15) == "function" then
						local ok2, result2, result3 = pcall(debug.info, v15, "sl")
						local v16 = tbl5
						local n31 = #tbl5 + 1
						local tbl9 = {}
						local str3 = arg2 .. "." .. k

						if not ok2 then
							result2 = nil
							result3 = nil
						end

						tbl9[1] = arg
						tbl9[2] = k
						tbl9[3] = v15
						tbl9[4] = str3
						tbl9[5] = result2
						tbl9[6] = result3
						v16[n31] = tbl9
					end
				end
			end

			fn14(GunConfig, "GunConfig")
			fn14(AttachmentConfig, "AttachmentConfig")
			local shared = game:GetService("ReplicatedStorage"):FindFirstChild("Shared")

			for _, v15 in { "Net", "RidingVehicle" } do
				pcall(function()
					local v16 = shared and shared:FindFirstChild(v15)
					if v16 and v16:IsA("ModuleScript") then
						fn14(require(v16), v15)
						return
					end
				end)
			end

			pcall(function()
				local drillCityVanguardLink = game:GetService("ReplicatedStorage")
					:FindFirstChild("DrillCityVanguardLink")
				if drillCityVanguardLink and drillCityVanguardLink:IsA("ModuleScript") then
					fn14(require(drillCityVanguardLink), "DrillCityVanguardLink")
					return
				end
			end)

			task.delay(4, function()
				local playerScripts = game:GetService("Players").LocalPlayer:FindFirstChild("PlayerScripts")

				for _, v15 in { "GunFx", "Gun" } do
					pcall(function()
						local v16 = playerScripts and playerScripts:FindFirstChild(v15)
						if v16 and v16:IsA("ModuleScript") then
							fn14(require(v16), v15)
							return
						end
					end)
				end
			end)

			return
		end
	end)

	local v15 = nil

	checkBeforeReply2 = function()
		if v14 then
			local now = os.clock()
			if not (now >= n30) then
				return
			end
			n30 = now + 3

			for _, v16 in v14 do
				local value = rawget(v16[1], v16[2])

				if value ~= v16[3] then
					reportGun(v16[4], v16[3], value)
				end
			end

			for _, v16 in tbl5 do
				local v17 = v16[3]

				if rawget(v16[1], v16[2]) ~= v17 then
					reportGun(v16[4] .. ":replaced")
				elseif v16[5] ~= nil then
					local ok, result, result2 = pcall(debug.info, v16[3], "sl")

					if ok and (result ~= v16[5] or result2 ~= v16[6]) then
						reportGun(v16[4] .. ":replaced")
					end
				end

				if v16[2] == "forTool" then
					v15 = v16[3]
				end
			end

			local character = localPlayer.Character
			local tool

			if character then
				tool = character:FindFirstChildOfClass("Tool")
			else
				tool = nil
			end

			local result, ok

			if tool and v15 then
				ok, result = pcall(v15, tool)
			else
				ok = nil
			end

			if not ok or type(result) ~= "table" then
				return
			end
			local v16 = obj2[result]

			if v16 then
				for k, v17 in v16 do
					local value = rawget(result, k)

					if value ~= v17 then
						reportGun(tool.Name .. "." .. k, v17, value)
					end
				end

				return
			end

			local tbl7 = {}

			for k in tbl4 do
				local value = rawget(result, k)

				if type(value) ~= "number" then
					if type(value) == "boolean" then
						tbl7[k] = value
					end
				else
					tbl7[k] = value
				end
			end

			obj2[result] = tbl7
			return
		end
	end
end

do
	local RunService = game:GetService("RunService")
	local HttpService = game:GetService("HttpService")
	local value = Enum.RenderPriority.Camera.Value
	local v14 = nil
	local v15 = nil
	local v16 = nil
	local n30 = 0
	local n31 = 0
	local n32 = 0
	local now = os.clock()
	local n34 = 0
	local n35 = 0
	local now2 = os.clock()
	local flag2 = false
	local v17 = RunService:IsStudio()
	local n36 = 0

	local function fn11(arg)
		local lookVector = arg.CFrame.LookVector
		if not (lookVector.Magnitude >= 0.5) then
			return nil
		end
		return math.deg(math.asin(math.clamp(lookVector.Unit.Y, -1, 1)))
	end

	local function fn12(arg)
		if not arg then
			return false
		end

		if arg.CameraType ~= Enum.CameraType.Custom then
			return false
		end
		local character = localPlayer.Character
		local humanoid

		if character then
			humanoid = character:FindFirstChildOfClass("Humanoid")
		else
			humanoid = nil
		end

		if not humanoid then
			return false
		end

		if not (humanoid.Health > 0) then
			return false
		end

		if humanoid.SeatPart ~= nil then
			return false
		end

		if arg.CameraSubject ~= humanoid then
			return false
		end
		return character:FindFirstChildOfClass("Tool") ~= nil
	end

	local function fn13()
		now2 = os.clock()
		local v18 = v16
		local v19 = n30
		v16 = nil
		local currentCamera = workspace.CurrentCamera

		if v18 then
			if not fn12(currentCamera) then
				return
			end

			if not (math.abs(v19) >= 0.02) then
				return
			end
			local v20 = fn11(currentCamera)
			if not v20 then
				return
			end
			local n37 = v20 - v18
			n31 += 1
			local n38 = -n37 / v19

			if not (0.5 > n38 or 0.01 > math.abs(n37)) then
				n32 += 1
				n34 += math.abs(v19)
				n35 += math.abs(v19 + n37)
			end

			if not v17 then
				return
			end
			n36 = math.max(n36, math.abs(n37))
			currentCamera:SetAttribute("DCVGCamRevert", ("%d/%d maxChange %.4f"):format(n32, n31, n36))
			return
		end
	end

	local function fn14()
		local currentCamera = workspace.CurrentCamera
		local v18

		if fn12(currentCamera) then
			v18 = fn11(currentCamera)
		else
			v18 = nil
		end

		v15 = v18
	end

	local function fn15()
		local currentCamera = workspace.CurrentCamera
		local v18 = v15
		v15 = nil

		if v18 then
			if not fn12(currentCamera) then
				v16 = nil
				return
			end
			local v19 = fn11(currentCamera)

			if v19 then
				n30 = v19 - v18
				v16 = v19
				return
			end

			v16 = nil
			return
		end

		v16 = nil
	end

	local function fn16()
		if v14 then
			for _, v18 in v14 do
				pcall(RunService.UnbindFromRenderStep, RunService, v18)
			end
		end

		local tbl4 = {}
		local v18 = HttpService:GenerateGUID(false)
		local v19 = HttpService:GenerateGUID(false)
		local generateGUID = HttpService.GenerateGUID
		tbl4[1] = v18
		tbl4[2] = v19

		do
			local values = table.pack(generateGUID(HttpService, false))
			table.move(values, 1, values.n, 3, tbl4)
		end

		v14 = tbl4
		pcall(RunService.BindToRenderStep, RunService, v14[1], value - 1, fn13)
		pcall(RunService.BindToRenderStep, RunService, v14[2], value + 1, fn14)
		pcall(RunService.BindToRenderStep, RunService, v14[3], value + 3, fn15)
		now2 = os.clock()
	end

	task.spawn(function()
		repeat
			task.wait(1)
		until game:IsLoaded()

		fn16()
	end)

	local v18 = checkBeforeReply2

	checkBeforeReply2 = function()
		v18()

		if v14 then
			local now3 = os.clock()

			if not (5 >= now3 - now2) then
				fn16()
			end

			local v19, flag3

			if flag2 then
				flag3 = nil
			else
				v19 = n31

				if 15 > v19 then
					flag3 = nil
				else
					flag3 = n32 >= 12
				end
			end

			if v19 == v19 and flag3 and not (n31 * 0.6 > n32) then
				flag2 = true
				reports[#reports + 1] =
					encodeReport(("4541:camera:%d/%d:%.2f:%.2f"):format(n32, n31, n34 / n32, n35 / n32))
			end

			if 60 >= now3 - now then
				return
			end
			n31 = 0
			n32 = 0
			now = now3
			n34 = 0
			n35 = 0
			return
		end
	end
end

local UserInputService, GuiService, localPlayer2, connect

do
	local function fn11(arg)
		if arg == "" then
			return true
		end

		if arg:match("^%x%x%x%x%x%x%x%x%-%x%x%x%x%-%x%x%x%x%-%x%x%x%x%-%x%x%x%x%x%x%x%x%x%x%x%x$") then
			return true
		end

		if arg:match("^%b{}$") then
			return true
		end
		local match = arg:match("^MarketView([1-9]%d*)$")
		local num

		if match and not (#match > 10) then
			num = tonumber(match)
		else
			num = nil
		end

		if num and not (1 > num) and not (num > 9999999999) then
			return true
		end

		if arg:match("^AudioPlayback_rbxassetid://%d+$") then
			return true
		end
		local match2 = arg:match("^(.+)_Tracker$")

		if match2 then
			if game:GetService("Players"):FindFirstChild(match2) then
				return true
			end
		end

		return false
	end

	local tbl4 = {}

	for _, v14 in ipairs({
		"ContextActionGui",
		"TouchGui",
		"Chat",
		"BubbleChat",
		"PlayerList",
		"Freecam",
		"SnowPerformanceGui",
		"SnowSettingsGui",
		"SnowCollisionQueries",
		"DevConsoleMaster",
		"ScreenshotHud",
		"RobloxGui",
		"_FullscreenTestGui",
		"_DeviceTestGui",
		"DesignAttachmentStates",
		"DesignCustomizeMenu",
		"DesignCustomizeMenuLocked",
		"DesignDeathScreen",
		"DesignGunDealer",
		"Inventory",
		"AudioWaveform",
		"Main",
		"Sounds",
		"Striking",
		"EarlyCover",
		"LoadingLook",
		"TopbarStandard",
		"TopbarStandardClipped",
		"Icon",
		"Notifications",
		"Survival",
		"SurvivalHud",
		"SurvivalUI",
		"SurvivalGui",
		"AdminMenu",
		"BadSportRelease",
		"BasketballCreate",
		"BasketballKeys",
		"BasketballOffer",
		"BasketballScore",
		"BloodOverlay",
		"EmotesWindow",
		"Feedback",
		"GlobalBanner",
		"GunHitPulse",
		"GunTouchButtons",
		"GunUi",
		"LoadingScreen",
		"MarketPrice",
		"PassShop",
		"PhoneUI",
		"PurgeInfo",
		"PurgeStorm",
		"Rewards",
		"ServerBrowser",
		"SettingsWindow",
		"SkitMenu",
		"TopbarCentered",
		"TopbarCenteredClipped",
		"TurfAccessPopup",
		"VehicleHud",
		"CharacterCreation",
		"ProximityPrompts",
		"ShopFade",
		"Customizer_Barber",
		"Customizer_Clothes",
		"Customizer_Hats",
		"Customizer_Glasses",
		"Customizer_Shoes",
		"Customizer_Tattoos",
		"Jewelry",
		"Backpacks",
		"Dresser",
		"Showroom",
		"Dialogue",
		"Menus",
		"BankUI",
		"InstaPicLive",
		"GraphicsTip",
		"GraphicsBenchmark",
		"GunCustomize",
		"MarketInspect",
		"JerrycanLevel",
		"TouchButtons",
		"TouchButtonsEditor",
		"PictureMode",
		"DeathScreen",
		"DropPlaceCrosshair",
		"Intro",
		"Captures",
		"CashDropConfirm",
		"ChooseSongGui",
		"SkitVoiceIcon",
		"CrewMenu",
		"PlayerBoard",
		"RankBar",
		"CarCustomize",
		"CarCustomizeCurtain",
		"CrashDebug",
		"GarageViews",
	}) do
		tbl4[v14] = true
	end

	local tbl5 = {}
	local n33 = 0

	onServerText = function(arg)
		if tbl5[arg] then
			tbl5[arg] = nil
			n33 = math.max(0, n33 - 1)
			return
		end
	end

	local function fn12(arg)
		if arg:IsA("Sound") then
			return
		end

		if arg:IsA("SoundGroup") then
			return
		end

		if arg:IsA("GuiObject") then
			return
		end

		if tbl4[arg.Name] then
			return
		end

		if fn11(arg.Name) then
			return
		end
		local str3 = string.sub(string.gsub(tostring(arg.Name), "[^%w _%-%.]", "?"), 1, 40)
		if tbl5[str3] then
			return
		end

		if 5 > n33 then
			tbl5[str3] = true
			n33 += 1

			task.delay(2, function()
				local tbl6 = {}
				local v14 = table.pack(string.sub(arg.ClassName, 1, 20))
				tbl6[1] = str3

				do
					local values = table.pack(table.unpack(v14, 1, v14.n))
					table.move(values, 1, values.n, 2, tbl6)
				end

				if
					not pcall(function()
						local tbl7 = {}
						local tbl8 = {}
						local n34 = 0

						for _, descendant in ipairs(arg:GetDescendants()) do
							n34 += 1
							tbl7[descendant.ClassName] = (tbl7[descendant.ClassName] or 0) + 1

							if #tbl8 < 3 then
								if
									descendant:IsA("TextButton")
									or descendant:IsA("TextLabel")
									or descendant:IsA("TextBox")
								then
									local v15 = string.gsub(
										string.gsub(descendant.Text or "", "[^%w _%-%.!%?]", ""),
										"^%s+",
										""
									)

									if not (0 >= #v15) then
										tbl8[#tbl8 + 1] = string.sub(v15, 1, 18)
										if 2000 > n34 then
											continue
										end
										break
									end
								end
							end

							if 2000 > n34 then
								continue
							end
							break
						end

						local tbl9 = {}

						for k, v15 in tbl7 do
							tbl9[#tbl9 + 1] = { k, v15 }
						end

						table.sort(tbl9, function(arg2, arg3)
							return arg2[2] > arg3[2]
						end)

						local tbl10 = {}

						for i = 1, math.min(4, #tbl9) do
							tbl10[#tbl10 + 1] = tbl9[i][2] .. " " .. tbl9[i][1]
						end

						local v15 = tbl6
						local str4

						if 0 >= #tbl10 then
							str4 = ""
						else
							str4 = ": " .. table.concat(tbl10, ", ")
						end

						v15[3] = n34 .. " inside" .. str4
						tbl6[4] = table.concat(tbl8, ", ")
					end)
				then
					tbl6[3] = "?"
					tbl6[4] = ""
				end

				reports[#reports + 1] = encodeReport(string.sub("4701:" .. table.concat(tbl6, "|"), 1, 200))
			end)

			return
		end
	end

	task.spawn(function()
		local playerGui = game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")

		for _, child in ipairs(playerGui:GetChildren()) do
			fn12(child)
		end

		playerGui.ChildAdded:Connect(function(child)
			eventCounts.gui = eventCounts.gui + 1
			fn12(child)
		end)
	end)

	UserInputService = game:GetService("UserInputService")
	GuiService = game:GetService("GuiService")
	local StarterGui = game:GetService("StarterGui")
	localPlayer2 = game:GetService("Players").LocalPlayer
	local tbl6 = {}
	local tbl7 = {}
	local n34 = 0
	local tbl8 = {}
	local n35 = 0
	local n36 = 0
	local flag2 = false
	local flag3 = false
	local flag4 = false
	local flag5 = false

	local function fn13(arg)
		if arg ~= "typed" then
			flag3 = true
		else
			flag4 = true
		end

		if flag3 and flag4 and not flag5 then
			flag5 = true
			reports[#reports + 1] = encodeReport("4705")
			return
		end
	end

	local function fn14(arg, arg2, arg3)
		local n37 = 0
		local huge = math.huge
		local huge2 = math.huge
		local n38 = -math.huge
		local n39 = -math.huge

		for _, v14 in ipairs(arg) do
			if not (math.abs(v14.x - arg2) > 300 or math.abs(v14.y - arg3) > 250) then
				n37 += 1
				huge = math.min(huge, v14.x)
				huge2 = math.min(huge2, v14.y)
				n38 = math.max(n38, v14.x)
				n39 = math.max(n39, v14.y)
			end
		end

		return n37, huge, huge2, n38, n39
	end

	local function fn15(arg, arg2)
		local playerGui = localPlayer2:FindFirstChildOfClass("PlayerGui")
		if not playerGui then
			return true
		end
		local ok, result = pcall(playerGui.GetGuiObjectsAtPosition, playerGui, arg, arg2)
		if not ok then
			return true
		end

		for _, v14 in ipairs(result) do
			if v14.Active then
				return true
			end
		end

		return false
	end

	local function fn16(arg, arg2, arg3, arg4, arg5)
		local flag6 = arg >= arg3.X - arg5 and arg <= arg3.X + arg4.X + arg5 and arg2 >= arg3.Y - arg5
		if flag6 then
			return arg2 <= arg3.Y + arg4.Y + arg5
		end
		return flag6
	end

	local function fn17(arg, arg2)
		local viewportSize

		if workspace.CurrentCamera then
			viewportSize = workspace.CurrentCamera.ViewportSize
		else
			viewportSize = nil
		end

		viewportSize = viewportSize or Vector2.new(1920, 1080)
		local guiInset = GuiService:GetGuiInset()
		if arg2 < guiInset.Y + 10 then
			return true
		end

		if not (arg2 >= guiInset.Y + 120) then
			if not (math.abs(arg - viewportSize.X / 2) >= 340) then
				return true
			end
		end

		if not (viewportSize.X - 300 >= arg or arg2 >= math.max(480, viewportSize.Y * 0.8)) then
			return true
		end

		if not (viewportSize.Y - 140 >= arg2 or math.abs(arg - viewportSize.X / 2) >= 400) then
			return true
		end

		if not (viewportSize.X - 400 >= arg or viewportSize.Y - 280 >= arg2) then
			return true
		end
		local ok, result = pcall(game.GetService, game, "TextChatService")

		if not ok then
			result = nil
		end

		if
			result
			and (result.ChatVersion == Enum.ChatVersion.LegacyChatService and not (arg >= 560) and not (arg2 >= 460))
		then
			return true
		end

		if result and result.ChatVersion == Enum.ChatVersion.TextChatService then
			for _, v14 in ipairs({ "ChatWindowConfiguration", "ChatInputBarConfiguration" }) do
				local v15 = result:FindFirstChild(v14)

				if v15 then
					local ok2, result2, result3 = pcall(function()
						return v15.AbsolutePosition, v15.AbsoluteSize
					end)

					if ok2 and result2 and result3 and not (0 >= result3.X) then
						if fn16(arg, arg2, result2, result3, 12) then
							return true
						end

						if fn16(arg, arg2 - guiInset.Y, result2, result3, 12) then
							return true
						end
					end
				end
			end
		end

		return false
	end

	local function fn18()
		if GuiService.MenuIsOpen then
			return true
		end

		if UserInputService:GetFocusedTextBox() then
			return true
		end
		local ok, result = pcall(StarterGui.GetCore, StarterGui, "DevConsoleVisible")
		if ok and result == true then
			return true
		end
		return false
	end

	local n37 = 0

	local function fn19(arg)
		n37 = math.max(n37, os.clock() + arg)
	end

	local ok, result = pcall(game.GetService, game, "MarketplaceService")

	if ok and result then
		for _, v14 in ipairs({
			"PromptPurchaseRequested",
			"PromptProductPurchaseRequested",
			"PromptGamePassPurchaseRequested",
			"PromptBundlePurchaseRequested",
			"PromptPremiumPurchaseRequested",
			"PromptSubscriptionPurchaseRequested",
		}) do
			pcall(function()
				result[v14]:Connect(function()
					fn19(180)
				end)
			end)
		end

		for _, v14 in ipairs({
			"PromptPurchaseFinished",
			"PromptProductPurchaseFinished",
			"PromptGamePassPurchaseFinished",
			"PromptBundlePurchaseFinished",
			"PromptPremiumPurchaseFinished",
			"PromptSubscriptionPurchaseFinished",
		}) do
			pcall(function()
				result[v14]:Connect(function()
					tbl6 = {}
					tbl7 = {}
					n37 = os.clock() + 8
				end)
			end)
		end
	end

	local function fn20()
		tbl6 = {}
		tbl7 = {}
		n37 = os.clock() + 8
	end

	pcall(function()
		game:GetService("SocialService").GameInvitePromptClosed:Connect(fn20)
	end)

	pcall(function()
		local AvatarEditorService = game:GetService("AvatarEditorService")

		for _, v14 in ipairs({
			"PromptAllowInventoryReadAccessCompleted",
			"PromptSaveAvatarCompleted",
			"PromptCreateOutfitCompleted",
			"PromptRenameOutfitCompleted",
			"PromptDeleteOutfitCompleted",
			"PromptSetFavoriteCompleted",
		}) do
			pcall(function()
				AvatarEditorService[v14]:Connect(fn20)
			end)
		end
	end)

	pcall(function()
		GuiService.MenuClosed:Connect(function()
			n37 = math.max(n37, os.clock() + 3)
		end)
	end)

	UserInputService.InputBegan:Connect(function(input, gameProcessed)
		if gameProcessed then
			if input.UserInputType ~= Enum.UserInputType.MouseButton1 then
				return
			end

			if not (os.clock() >= n37) then
				return
			end

			if UserInputService.MouseBehavior ~= Enum.MouseBehavior.Default then
				return
			end
			local mouseLocation = UserInputService:GetMouseLocation()
			local guiInset = GuiService:GetGuiInset()
			if fn18() then
				return
			end

			if fn17(mouseLocation.X, mouseLocation.Y) then
				return
			end

			if fn15(mouseLocation.X - guiInset.X, mouseLocation.Y - guiInset.Y) then
				return
			end

			local ok2, result2 = pcall(function()
				return localPlayer2:GetMouse().Target
			end)

			if ok2 and result2 then
				if result2:FindFirstChildWhichIsA("SurfaceGui") then
					return
				end

				if result2:FindFirstChildWhichIsA("BillboardGui") then
					return
				end
			end

			local now = os.clock()
			tbl6[#tbl6 + 1] = { t = now, x = mouseLocation.X, y = mouseLocation.Y }

			while not (0 >= #tbl6 or 15 >= now - tbl6[1].t) do
				table.remove(tbl6, 1)
			end

			local n38, v14, v15, v16, v17 = fn14(tbl6, mouseLocation.X, mouseLocation.Y)

			if not (v16 - v14 >= 8 or v17 - v15 >= 8) then
				n38 = math.min(n38, 2)
			end

			if (3 > n38 or n36 ~= 0) and (8 > n38 or n36 ~= 1) or flag2 then
				return
			end
			local viewportSize

			if workspace.CurrentCamera then
				viewportSize = workspace.CurrentCamera.ViewportSize
			else
				viewportSize = nil
			end

			viewportSize = viewportSize or Vector2.new(1920, 1080)
			local str3 = ("4702:%d:%d:%d:%dx%d"):format(
				math.clamp(math.floor((v14 + v16) / 2 / viewportSize.X * 100), 0, 99),
				math.clamp(math.floor((v15 + v17) / 2 / viewportSize.Y * 100), 0, 99),
				n38,
				math.floor(v16 - v14),
				math.floor(v17 - v15)
			)
			flag2 = true

			task.delay(12, function()
				flag2 = false

				if os.clock() >= n37 then
					if n36 ~= 0 and n36 ~= 1 then
						return
					end
					n36 += 1
					reports[#reports + 1] = encodeReport(str3)
					fn13("window")
					return
				end
			end)

			return
		end
	end)

	local tbl9 = {}
	local flag6 = false
	local ok2, result2 = pcall(game.GetService, game, "TextChatService")

	local function fn21()
		if not ok2 then
			return false
		end

		if not result2 then
			return false
		end
		local chatInputBarConfiguration = result2:FindFirstChildOfClass("ChatInputBarConfiguration")
		if not chatInputBarConfiguration then
			return false
		end

		local ok3, result3 = pcall(function()
			return chatInputBarConfiguration.IsFocused
		end)

		if ok3 then
			return result3 == true
		end
		return ok3
	end

	local ContextActionService = game:GetService("ContextActionService")

	local function fn22(arg)
		local ok3, result3 = pcall(ContextActionService.GetAllBoundActionInfo, ContextActionService)
		if not ok3 then
			return false
		end

		if type(result3) ~= "table" then
			return false
		end

		for _, v14 in result3 do
			local inputTypes = type(v14) == "table" and v14.inputTypes
			if type(inputTypes) ~= "table" then
				continue
			end

			for _, v15 in inputTypes do
				if v15 ~= arg then
					continue
				end
				return true
			end
		end

		return false
	end

	local function fn23(arg)
		local playerGui = localPlayer2:FindFirstChildOfClass("PlayerGui")

		local ok3, result3 = pcall(function()
			local flag7 = playerGui ~= nil
			if flag7 then
				return (arg:IsDescendantOf(playerGui))
			end
			return flag7
		end)

		if ok3 and result3 then
			return true
		end

		local ok4, result4 = pcall(function()
			return arg:IsDescendantOf(workspace)
		end)

		if ok4 then
			return result4 == true
		end
		return ok4
	end

	local inputBegan = UserInputService.InputBegan
	connect = inputBegan.Connect

	connect(inputBegan, function(arg, arg2)
		eventCounts.input = eventCounts.input + 1
		if flag6 then
			return
		end

		if arg2 then
			if arg.UserInputType ~= Enum.UserInputType.Keyboard then
				return
			end
			local value = arg.KeyCode.Value
			if not (value >= Enum.KeyCode.A.Value) then
				return
			end

			if not (Enum.KeyCode.Z.Value >= value) then
				return
			end

			if fn21() then
				return
			end

			if GuiService.MenuIsOpen then
				return
			end
			local ok3, result3 = pcall(StarterGui.GetCore, StarterGui, "DevConsoleVisible")
			if ok3 and result3 == true then
				return
			end
			local focusedTextBox = UserInputService:GetFocusedTextBox()
			if focusedTextBox and fn23(focusedTextBox) then
				return
			end

			if not focusedTextBox and fn22(arg.KeyCode) then
				return
			end
			local now = os.clock()
			tbl9[#tbl9 + 1] = now

			while not (0 >= #tbl9 or 8 >= now - tbl9[1]) do
				table.remove(tbl9, 1)
			end

			if 5 > #tbl9 then
				return
			end
			flag6 = true
			local str3 = "nobox"

			if focusedTextBox then
				local function fn24()
					return focusedTextBox:GetFullName()
				end

				if pcall(fn24) then
					str3 = "box"
				else
					str3 = "protected"
				end
			end

			reports[#reports + 1] = encodeReport(("4704:%d:%s"):format(#tbl9, str3))
			fn13("typed")
			return
		end
	end)

	local function fn24(arg, arg2)
		local playerGui = localPlayer2:FindFirstChildOfClass("PlayerGui")
		if not playerGui then
			return true
		end
		local ok3, result3 = pcall(playerGui.GetGuiObjectsAtPosition, playerGui, arg, arg2)
		if not ok3 then
			return true
		end

		for _, v14 in ipairs(result3) do
			if v14.Active then
				return true
			end

			if v14:IsA("ScrollingFrame") then
				return true
			end

			if v14:FindFirstAncestorWhichIsA("ScrollingFrame") then
				return true
			end
		end

		return false
	end

	UserInputService.InputChanged:Connect(function(input, gameProcessed)
		if gameProcessed then
			if input.UserInputType ~= Enum.UserInputType.MouseWheel then
				return
			end

			if not (os.clock() >= n37) then
				return
			end

			if UserInputService.MouseBehavior ~= Enum.MouseBehavior.Default then
				return
			end
			local mouseLocation = UserInputService:GetMouseLocation()
			local guiInset = GuiService:GetGuiInset()
			if fn18() then
				return
			end

			if fn17(mouseLocation.X, mouseLocation.Y) then
				return
			end

			if fn24(mouseLocation.X - guiInset.X, mouseLocation.Y - guiInset.Y) then
				return
			end

			local ok3, result3 = pcall(function()
				return localPlayer2:GetMouse().Target
			end)

			if ok3 and result3 then
				if result3:FindFirstChildWhichIsA("SurfaceGui") then
					return
				end

				if result3:FindFirstChildWhichIsA("BillboardGui") then
					return
				end
			end

			local now = os.clock()
			tbl7[#tbl7 + 1] = now

			while not (0 >= #tbl7 or 2 >= now - tbl7[1]) do
				table.remove(tbl7, 1)
			end

			if not (4 > #tbl7) then
				tbl7 = {}
				tbl8[#tbl8 + 1] = { t = now, x = mouseLocation.X, y = mouseLocation.Y }

				while not (0 >= #tbl8 or 120 >= now - tbl8[1].t) do
					table.remove(tbl8, 1)
				end

				n34 = fn14(tbl8, mouseLocation.X, mouseLocation.Y)

				if not ((2 > n34 or n35 ~= 0) and (10 > n34 or n35 ~= 1)) then
					n35 += 1
					fn13("window")
					local viewportSize

					if workspace.CurrentCamera then
						viewportSize = workspace.CurrentCamera.ViewportSize
					else
						viewportSize = nil
					end

					viewportSize = viewportSize or Vector2.new(1920, 1080)
					local n38 = #reports + 1
					local clamp = math.clamp
					reports[n38] = encodeReport(
						("4703:%d:%d:%d"):format(
							math.clamp(math.floor(mouseLocation.X / viewportSize.X * 100), 0, 99),
							clamp(math.floor(mouseLocation.Y / viewportSize.Y * 100), 0, 99),
							n34
						)
					)
					return
				end
			end

			return
		end
	end)
end

do
	local flag2 = false

	local function fn11(arg)
		if flag2 then
			return
		end

		if type(arg) ~= "string" then
			return
		end

		if 24 >= #arg then
			local v14 = string.match(arg, "^%s*(%d+)%s*$")
			if not v14 then
				return
			end

			if #v14 ~= 6 then
				return
			end
			flag2 = true
			reports[#reports + 1] = encodeReport("3031:1:" .. v14)
			return
		end
	end

	pcall(function()
		for _, v14 in ipairs(logService:GetLogHistory()) do
			fn11(v14.message)
		end
	end)

	pcall(function()
		logService.MessageOut:Connect(function(arg)
			fn11(arg)
		end)
	end)
end

do
	local now = os.clock()
	local reported = {}
	local n33 = 0

	local function report(code)
		if reported[code] then
			return
		end

		if 8 > n33 then
			reported[code] = true
			n33 += 1
			reports[#reports + 1] = encodeReport(code)
			return
		end
	end

	local localPlayer3 = game:GetService("Players").LocalPlayer
	local tbl5 = { ReplicatedStorage = true, ReplicatedFirst = true, StarterPlayer = true, Lighting = true }

	connect = function(arg, arg2, arg3)
		if not (#arg2 >= arg3) then
			return true
		end

		for i = arg3, math.min(#arg2, arg3 + 3) do
			local v14 = arg:FindFirstChild(table.concat(arg2, ".", arg3, i))
			if v14 and connect(v14, arg2, i + 1) then
				return true
			end
		end

		return false
	end

	local function fn12(arg)
		local tbl6 = {}

		for match in arg:gmatch("[^%.]+") do
			tbl6[#tbl6 + 1] = match
		end

		if #tbl6 < 2 then
			return
		end
		local str3

		if localPlayer3 then
			str3 = "Players." .. localPlayer3.Name .. ".PlayerScripts"
		else
			str3 = nil
		end

		if not tbl5[tbl6[1]] then
			if not str3 then
				return
			end

			if arg:sub(1, #str3 + 1) ~= str3 .. "." then
				return
			end
		end

		if connect(game, tbl6, 1) then
			return
		end
		report(("3032:%s"):format(arg:sub(1, 56)))
	end

	local function fn13(arg, arg2)
		if type(arg) ~= "string" then
			return
		end

		if 800 >= #arg then
			local str3 = arg:lower()
			if str3:find("adonis", 1, true) then
				return
			end

			if str3:find("drillcityvanguard", 1, true) then
				return
			end

			if str3:find("drill city vanguard", 1, true) then
				return
			end
			local pos = arg:find('[string "', 1, true)

			if pos then
				report(("3033:%s"):format((arg:sub(pos + 9):match("^([^\n]*)") or ""):sub(1, 40)))
				if arg2 then
					return
				end
			elseif arg2 then
				return
			end

			if not (os.clock() - now >= 20) then
				return
			end

			if not (arg:find(":%d+: ") or arg:find("Script '", 1, true)) then
				return
			end
			local match = arg:match("^([%a_][%w_%. %-]*):%d+: ")

			if match then
				fn12(match)
			end

			for match2 in arg:gmatch("Script '([^']+)', Line %d+") do
				fn12(match2)
			end

			return
		end
	end

	pcall(function()
		for _, v14 in ipairs(logService:GetLogHistory()) do
			fn13(v14.message, true)
		end
	end)

	pcall(function()
		logService.MessageOut:Connect(function(arg)
			pcall(fn13, arg, false)
		end)
	end)
end

do
	local localPlayer3 = game:GetService("Players").LocalPlayer
	local n33 = nil
	local n34 = 0
	local n35 = 0
	os.clock()

	local function fn11(arg)
		local now = os.clock()

		if now - n35 >= 1.5 then
			n35 = now
			n34 += 1
			local str3 = "4801:" .. n34 .. (arg or "")
			local v14 = n33 and decodeReport(reports[n33])

			if type(v14) ~= "string" or v14:sub(1, 5) ~= "4801:" then
				reports[#reports + 1] = encodeReport(str3)
				n33 = #reports
				return
			end

			reports[n33] = encodeReport(str3)
			return
		end
	end

	local function fn12(arg)
		local humanoidRootPart = arg:WaitForChild("HumanoidRootPart", 10)
		if not humanoidRootPart then
			return
		end
		task.wait(3)
		local position = humanoidRootPart.Position
		local now = os.clock()
		local connection = nil

		connection = game:GetService("RunService").Heartbeat:Connect(function()
			if humanoidRootPart.Parent then
				local position2 = humanoidRootPart.Position
				local now2 = os.clock()
				position = position2
				now = now2
				return
			end

			connection:Disconnect()
		end)

		local humanoid = arg:FindFirstChildOfClass("Humanoid")
		local n36 = 0

		if humanoid then
			humanoid:GetPropertyChangedSignal("SeatPart"):Connect(function()
				n36 = os.clock() + 3
			end)
		end

		humanoidRootPart:GetPropertyChangedSignal("CFrame"):Connect(function()
			if humanoid and humanoid.SeatPart then
				n36 = os.clock() + 3
			end

			if os.clock() < n36 then
				return
			end

			if humanoid and not (humanoid.Health > 0) then
				return
			end
			local magnitude = (humanoidRootPart.Position - (position or humanoidRootPart.Position)).Magnitude
			local n37 = os.clock() - now

			if magnitude > 12 and not (n37 * 250 >= magnitude) then
				local str3 = ":" .. math.floor(math.min(magnitude, 9999)) .. "m"

				if localPlayer3:GetAttribute("Seated") == true then
					str3 ..= "S"
				end

				if arg:GetAttribute("Ragdolled") == true then
					str3 ..= "R"
				end

				if localPlayer3:GetAttribute("OnCourt") == true then
					str3 ..= "C"
				end

				if arg:GetAttribute("IsDunking") == true then
					str3 ..= "D"
				end

				if localPlayer3:GetAttribute("UiWindowOpen") == true then
					str3 ..= "U"
				end

				if localPlayer3:GetAttribute("HotbarHidden") ~= true then
					if localPlayer3:GetAttribute("InShopRoom") == true then
						str3 ..= "H"
					end
				else
					str3 ..= "H"
				end

				if localPlayer3:GetAttribute("IntroDone") ~= true then
					str3 ..= "I"
				end

				fn11(str3)
				return
			end
		end)
	end

	if localPlayer3.Character then
		task.spawn(fn12, localPlayer3.Character)
	end

	localPlayer3.CharacterAdded:Connect(function(character)
		task.spawn(fn12, character)
	end)
end

do
	local Players = game:GetService("Players")
	local tbl4 = {}
	local n33 = 0

	local function fn11(arg)
		return string.gsub(tostring(arg), "[%c`@:]", ""):sub(1, 40)
	end

	local function fn12(arg, arg2, arg3)
		local str3 = "%d:%s:%s"
		local format = ("%d:%s:%s").format
		local str4

		if arg2 ~= Players.LocalPlayer then
			local tostring_ = tostring
			local userId

			if arg2 then
				userId = arg2.UserId
			else
				userId = nil
			end

			str4 = tostring_(userId or "?")
		else
			str4 = "self"
		end

		local v14 = format(str3, arg, str4, fn11(arg3))
		if tbl4[v14] then
			return
		end

		if 6 > n33 then
			tbl4[v14] = true
			n33 += 1
			reports[#reports + 1] = encodeReport(v14)
			return
		end
	end

	local function fn13(arg, arg2)
		local nameLabel = arg2:WaitForChild("NameLabel", 15)

		if nameLabel and nameLabel:IsA("TextLabel") then
			local function fn14()
				task.delay(2, function()
					if nameLabel.Parent then
						if not arg2.Parent then
							return
						end
						local attribute = arg2:GetAttribute("DCVGText")
						local text = nameLabel.Text
						local str3 = arg and tostring(arg.UserId)
						local name = arg and arg.Name
						if type(attribute) ~= "string" then
							return
						end

						if text == attribute then
							return
						end

						if text == str3 then
							return
						end

						if text ~= name then
							fn12(4110, arg, text)
							return
						end
						return
					end
				end)
			end

			nameLabel:GetPropertyChangedSignal("Text"):Connect(fn14)
			arg2:GetAttributeChangedSignal("DCVGText"):Connect(fn14)
			fn14()
			local n34 = os.clock() + 3

			arg2.DescendantAdded:Connect(function(descendant)
				if os.clock() >= n34 then
					if descendant:IsA("TextLabel") or descendant:IsA("TextBox") or descendant:IsA("TextButton") then
						task.delay(1, function()
							if descendant.Parent then
								if descendant.Text ~= "" then
									fn12(4111, arg, descendant.Text)
									return
								end
								return
							end
						end)

						return
					end

					return
				end
			end)

			return
		end
	end

	local function fn14(arg, arg2)
		local humanoidRootPart = arg2:WaitForChild("HumanoidRootPart", 30)

		if humanoidRootPart then
			local function fn15(child)
				if child.Name ~= "NameTag" or not child:IsA("BillboardGui") then
					return
				end
				task.spawn(fn13, arg, child)
			end

			humanoidRootPart.ChildAdded:Connect(fn15)

			for _, v14 in humanoidRootPart:GetChildren() do
				fn15(v14)
			end

			return
		end
	end

	local function fn15(player)
		player.CharacterAdded:Connect(function(character)
			task.spawn(fn14, player, character)
		end)

		if player.Character then
			task.spawn(fn14, player, player.Character)
			return
		end
	end

	Players.PlayerAdded:Connect(fn15)

	for _, v14 in Players:GetPlayers() do
		task.spawn(fn15, v14)
	end
end

do
	local localPlayer3 = game:GetService("Players").LocalPlayer
	local tbl4 = {}
	local n34 = 0
	local obj2 = setmetatable({}, { __mode = "k" })

	local function fn11(arg)
		return string.gsub(tostring(arg), "[%c`@:]", ""):sub(1, 14)
	end

	local function fn12(arg, arg2)
		if type(arg) ~= "number" or type(arg2) ~= "number" then
			return arg == arg2
		end
		return math.abs(arg - arg2) <= 0.001 * math.max(1, math.abs(arg2))
	end

	local function fn13(arg, arg2, arg3)
		if obj2[arg] then
			return
		end
		obj2[arg] = true
		local tbl5 = {}
		local tbl6 = {}

		for _, v14 in arg2 do
			tbl5[v14] = true
		end

		local function fn14(arg4)
			if tbl6[arg4] then
				return
			end
			tbl6[arg4] = true

			task.delay(2, function()
				tbl6[arg4] = nil

				if arg.Parent then
					local dcvGr = arg:FindFirstChild("DCVGr")

					if dcvGr then
						dcvGr = dcvGr:GetAttribute(arg4)
						if dcvGr == nil then
							return
						end
					elseif dcvGr == nil then
						return
					end

					if fn12(arg:GetAttribute(arg4), dcvGr) then
						return
					end
					task.wait(3)
					if not arg.Parent then
						return
					end
					local dcvGr2 = arg:FindFirstChild("DCVGr")

					if dcvGr2 then
						dcvGr2 = dcvGr2:GetAttribute(arg4)
						if dcvGr2 == nil then
							return
						end
					elseif dcvGr2 == nil then
						return
					end

					local attribute = arg:GetAttribute(arg4)
					if fn12(attribute, dcvGr2) then
						return
					end
					local str3 = "4112:%s%s:%s:%s"
					local format = ("4112:%s%s:%s:%s").format
					local str4

					if arg3 then
						str4 = "@" .. fn11(arg3)
					else
						str4 = ""
					end

					local v14 = format(str3, arg4, str4, fn11(attribute), fn11(dcvGr2))
					local flag2 = arg4 == "Synced"

					if not tbl4[v14] and (flag2 or not (n34 >= 8)) then
						tbl4[v14] = true

						if not flag2 then
							n34 += 1
						end

						reports[#reports + 1] = encodeReport(v14)
					end

					return
				end
			end)
		end

		local attributeChanged = arg.AttributeChanged

		attributeChanged:Connect(function(arg4)
			if arg == localPlayer3 then
				eventCounts.attr = eventCounts.attr + 1
			end

			if tbl5[arg4] then
				fn14(arg4)
				return
			end
		end)

		local function fn16(child)
			if child.Name ~= "DCVGr" then
				return
			end

			if child:IsA("Configuration") then
				child.AttributeChanged:Connect(function(attribute)
					if tbl5[attribute] then
						fn14(attribute)
						return
					end
				end)

				for k in tbl5 do
					fn14(k)
				end

				return
			end
		end

		arg.ChildAdded:Connect(fn16)
		local dcvGr = arg:FindFirstChild("DCVGr")

		if dcvGr then
			fn16(dcvGr)
		end

		for k in tbl5 do
			fn14(k)
		end
	end

	fn13(localPlayer3, {
		"Stamina",
		"Rank",
		"PolicePermission",
		"RP",
		"Hats",
		"Masked",
		"BadSportImmune",
		"Sprinting",
		"InSafezone",
		"InCombat",
		"HandsUp",
		"Hoodie",
		"WalkStyle",
		"Seated",
		"ToolEquipped",
		"Synced",
	}, nil)
	local localPlayer4 = game:GetService("Players").LocalPlayer
	local v14 = nil

	task.spawn(function()
		local ok, result = pcall(function()
			return require(
				game:GetService("ReplicatedStorage"):WaitForChild("Packages", 60):WaitForChild("DataService", 60)
			).client
		end)

		if ok then
			v14 = result
			return
		end
	end)

	local tbl5 = {}
	local n37 = 0

	local function fn14(arg)
		return string.gsub(tostring(arg), "[%c`@:]", ""):sub(1, 18)
	end

	local function fn15(arg)
		if not v14 then
			return nil
		end

		local ok, result = pcall(function()
			return v14:get(arg)
		end)

		if ok then
			return "$"
				.. string
					.format("%d", math.floor(tonumber(result) or 0))
					:reverse()
					:gsub("(%d%d%d)", "%1,")
					:reverse()
					:gsub("^,", "")
		end
		return nil
	end

	local function fn16()
		local dcvGr = localPlayer4:FindFirstChild("DCVGr")
		dcvGr = dcvGr and dcvGr:GetAttribute("Hats")

		if dcvGr == nil then
			dcvGr = localPlayer4:GetAttribute("Hats")
		end

		local tostring_ = tostring
		if dcvGr then
			return tostring_(dcvGr)
		end
		return tostring_(0)
	end

	local str3 = "HATS"

	pcall(function()
		str3 = game:GetService("StarterGui").Inventory.Container.Buttons.HatsCounter.HatsLabel.Text
	end)

	local function fn17(arg, arg2, arg3)
		if arg and arg:IsA("TextLabel") then
			local n38 = os.clock() + 10
			local flag2 = false

			local function fn18()
				if flag2 then
					return
				end
				flag2 = true

				task.delay(2, function()
					flag2 = false

					if os.clock() >= n38 then
						if not arg.Parent then
							return
						end
						local v15 = arg3()
						if v15 == nil then
							return
						end

						if arg.Text == v15 then
							return
						end
						local str4 = ("4113:%s:%s:%s"):format(arg2, fn14(arg.Text), fn14(v15))
						if tbl5[str4] or n37 >= 8 then
							return
						end
						tbl5[str4] = true
						n37 += 1
						reports[#reports + 1] = encodeReport(str4)
						return
					end
				end)
			end

			arg:GetPropertyChangedSignal("Text"):Connect(fn18)
			task.delay(11, fn18)
			return
		end
	end

	local function fn18(arg, arg2)
		for _, v15 in arg2 do
			arg = arg and arg:WaitForChild(v15, 30)
		end

		return arg
	end

	local function fn19(arg)
		if arg.Name ~= "Inventory" then
			if arg.Name == "Main" then
				local v16 = fn18(arg, { "UI", "Main" })

				if v16 then
					fn17(fn18(v16, { "Hats", "Value" }), "Hats", fn16)

					fn17(fn18(v16, { "Cash", "Value" }), "Cash", function()
						return fn15({ "Ammo", "cash" })
					end)

					local v17 = fn18(v16, { "Bank", "Value" })

					fn17(v17, "Bank", function()
						return fn15({ "Bank" })
					end)
				end

				return
			end
		else
			local v16 = fn18(arg, { "Container", "Buttons", "HatsCounter" })

			if v16 then
				fn17(v16:WaitForChild("Value", 30), "InventoryHats", fn16)

				fn17(v16:WaitForChild("HatsLabel", 30), "HatsTitle", function()
					return str3
				end)

				return
			end
		end
	end

	task.spawn(function()
		local playerGui = localPlayer4:WaitForChild("PlayerGui", 60)

		if playerGui then
			playerGui.ChildAdded:Connect(function(child)
				task.spawn(fn19, child)
			end)

			for _, v15 in playerGui:GetChildren() do
				task.spawn(fn19, v15)
			end

			return
		end
	end)

	sendStage("ready")
end

do
	local v14 = nil
	local v15 = nil

	pcall(function()
		local v16, v17 = newKeyPair()
		v14 = v16
		v15 = v17
	end)

	local exitTo = nil
	local result

	for i = 1, 20 do
		local ok

		ok, result = pcall(function()
			local v16 = handshake
			local invokeServer = handshake.InvokeServer
			local v17 = v15
			local str3

			if startedNormally then
				str3 = "L"
			else
				str3 = "P"
			end

			return invokeServer(v16, "r", v17, str3)
		end)

		if ok then
			if type(result) == "string" and v14 then
				exitTo = 1
				break
			elseif result ~= nil or not v14 then
				exitTo = 2
				break
			else
				task.wait(1)
			end
		else
			task.wait(1)
		end
	end

	local result2

	if exitTo == 1 then
		local ok
		ok, result2 = pcall(deriveSessionKey, v14, v15, result)

		if ok and type(result2) == "string" then
			sessionKey = result2
			rotatingKey = result2
		end
	elseif exitTo == 2 then
	end
end

task.spawn(function()
	local function fn12(arg)
		local flag2 = false

		local function fn13()
			if arg == "index" then
				return game._
			end

			if arg == "namecall" then
				game:_()
			else
				game._ = nil
			end

			return nil
		end

		if
			xpcall(fn13, function()
				local debug_info_ret = debug.info(2, "s")
				local debug_info_ret2 = debug.info(3, "f")

				if debug_info_ret == "[C]" then
					if debug_info_ret2 ~= fn13 then
						flag2 = true
					end

					return
				end

				flag2 = true
			end)
		then
			flag2 = true
			return flag2
		end

		return flag2
	end

	local tbl4 = { "index", "namecall", "newindex" }
	local tbl5 = {}
	local tbl6 = {}
	local flag2 = false
	local ReplicatedFirst = game:GetService("ReplicatedFirst")
	local loadCheck = ReplicatedFirst:FindFirstChild("LoadCheck")
	local v14 = nil
	local n33 = 0

	while true do
		for _, v15 in tbl4 do
			if tbl5[v15] then
				continue
			end
			local ok, result = pcall(fn12, v15)

			if ok and result then
				tbl5[v15] = true
				reports[#reports + 1] = encodeReport("4577:" .. v15)
			end
		end

		pcall(function()
			loadCheck = loadCheck or ReplicatedFirst:FindFirstChild("LoadCheck")
			local flag3 = loadCheck ~= nil and loadCheck.Parent == ReplicatedFirst

			if flag3 then
				local attribute = loadCheck:GetAttribute("h")

				if type(attribute) == "string" then
					for _, v15 in tbl4 do
						if not tbl6[v15] and string.find(attribute, v15, 1, true) then
							tbl6[v15] = true
							reports[#reports + 1] = encodeReport("4575:" .. v15)
						end
					end
				end

				local attribute2 = loadCheck:GetAttribute("n")

				if attribute2 == v14 then
					n33 += 1
				else
					v14 = attribute2
					n33 = 0
				end
			end

			if not flag2 then
				local v15, n34, str3

				if flag3 then
					if not (8 > n33) then
						if not (8 > n33) then
							flag2 = true
							v15 = reports
							n34 = #reports + 1

							if flag3 then
								str3 = "stalled"
							else
								str3 = "missing"
							end

							v15[n34] = encodeReport("4576:" .. str3)
							return
						end
					end
				else
					n33 += 1

					if not (8 > n33) then
						flag2 = true
						v15 = reports
						n34 = #reports + 1

						if flag3 then
							str3 = "stalled"
						else
							str3 = "missing"
						end

						v15[n34] = encodeReport("4576:" .. str3)
						return
					end
				end
			end
		end)

		task.wait(5)
	end
end)

task.spawn(function()
	repeat
		task.wait(1)
	until game:IsLoaded()

	task.wait(15)
	local tbl4 = {}
	local n33 = 0

	game:GetService("ReplicatedFirst").ChildAdded:Connect(function(child)
		local ok, result = pcall(function()
			return child.ClassName
		end)

		local ok2, result2 = pcall(function()
			return child.Name
		end)

		local sub = string.sub
		local gsub = string.gsub
		local tostring_ = tostring

		if not (ok and result) then
			result = "?"
		end

		local v14 = tostring_(result)
		local tostring_2 = tostring

		if not (ok2 and result2) then
			result2 = "?"
		end

		local v15 = sub(gsub(v14 .. ":" .. tostring_2(result2), "[^%w_%-%.:]", "?"), 1, 50)
		if tbl4[v15] then
			return
		end

		if 3 > n33 then
			tbl4[v15] = true
			n33 += 1
			reports[#reports + 1] = encodeReport("4558:" .. v15)
			return
		end
	end)
end)

task.spawn(function()
	repeat
		task.wait(1)
	until game:IsLoaded()

	local LogService = game:GetService("LogService")
	local RunService = game:GetService("RunService")
	local Players = game:GetService("Players")
	local localPlayer3 = Players.LocalPlayer
	local tbl4 = {}
	local n33 = 0

	local function report(code, arg2)
		local v14 = arg2 or code
		if tbl4[v14] then
			return
		end

		if 8 > n33 then
			tbl4[v14] = true
			n33 += 1
			reports[#reports + 1] = encodeReport(code)
			return
		end
	end

	local tbl5 = {
		["Checking if compatibility layer needed..."] = "compat-check",
		["Applying compatibility layer..."] = "compat-apply",
		["Library.CreateWindow type: nil"] = "lib-window",
		["Script loader GUI loaded successfully!"] = "script-loader",
		["ZZZ Hub: Key system UI loaded"] = "zzz-hub",
		["ZZZ Hub: Initializing key system..."] = "zzz-hub",
		["creating window"] = "creating-window",
		["Initializing Calligraph session..."] = "calligraph",
		['[Services] Warning: "ChatService" is not a valid Roblox service.'] = "services-chatservice",
		["Attached Ingame!"] = "attached-ingame",
	}
	local tbl6 = {
		{ "Codex Android", "codex-android" },
		{ "attempt to call missing method 'AddRightGroupbox' of table", "linoria-error" },
		{ "GcView@awakenkn", "awaken-gcview" },
	}
	local tbl7 = { "Aimbot", "ESP", "esp", "Noclip", "SIMPLESPY_CURSOR", "ShowCursor", "furryWalls", "PotatoFarmMove" }
	checkWatchedTables("traps", tbl7)
	local tbl8 = { "sportsclub" }
	checkWatchedTables("actionTraps", tbl8)

	task.spawn(function()
		local ContextActionService = game:GetService("ContextActionService")

		while true do
			task.wait(4)
			local ok, result = pcall(ContextActionService.GetAllBoundActionInfo, ContextActionService)

			if ok and type(result) == "table" then
				for k in result do
					if type(k) ~= "string" then
						continue
					end
					local v14 = string.lower(k)

					for _, v15 in tbl8 do
						if string.find(v14, v15, 1, true) then
							report("4583:" .. string.sub(string.gsub(k, "[^%w_%-]", ""), 1, 30), "4583")
						end
					end
				end
			end
		end
	end)

	LogService.MessageOut:Connect(function(arg)
		if type(arg) ~= "string" then
			return
		end
		local v14 = tbl5[arg]

		if not v14 then
			for _, v15 in tbl6 do
				if string.find(arg, v15[1], 1, true) then
					v14 = v15[2]
					break
				end
			end
		end

		if v14 then
			report("4560:" .. v14, "4560:" .. v14)
			return
		end

		if string.find(arg, "removed different functions with same reference name", 1, true) then
			for _, v15 in tbl7 do
				if string.find(arg, "reference name " .. v15 .. " ", 1, true) then
					report("4562:" .. v15 .. ":warn", "4562:" .. v15)
				end
			end

			return
		end
	end)

	task.spawn(function()
		pcall(function()
			if not localPlayer3.Character then
				localPlayer3.CharacterAdded:Wait()
			end

			task.wait(8)
			local playerModule = game:GetService("StarterPlayer"):FindFirstChild("PlayerModule")
			local playerScripts

			if playerModule then
				playerScripts = nil
			else
				playerScripts = localPlayer3:FindFirstChild("PlayerScripts")
			end

			if playerScripts then
				playerModule = playerScripts:FindFirstChild("PlayerModule")
			end

			local clickToMoveController

			if playerModule then
				local controlModule = playerModule:FindFirstChild("ControlModule")

				if controlModule then
					clickToMoveController = controlModule:FindFirstChild("ClickToMoveController")
				else
					clickToMoveController = nil
				end
			else
				clickToMoveController = nil
			end

			if clickToMoveController then
				if not clickToMoveController:IsA("ModuleScript") then
					return
				end
				local module = require(clickToMoveController)
				if type(module) ~= "table" then
					return
				end

				if table.isfrozen(module) then
					return
				end
				local value = rawget(module, "MoveTo")
				if type(value) ~= "function" then
					return
				end

				rawset(module, "MoveTo", function(...)
					pcall(report, "4590:c2m", "4590:c2m")
					return value(...)
				end)

				return
			end
		end)
	end)

	task.spawn(function()
		while task.wait(5) do
			local ok, result = pcall(game.FindService, game, "VirtualUser")
			if ok and result then
				report("4561")
				return
			end
		end
	end)

	local tbl9 = {}
	local tbl10 = {}

	local function fn13(arg)
		pcall(RunService.BindToRenderStep, RunService, arg, Enum.RenderPriority.First.Value, function()
			tbl9[arg] = (tbl9[arg] or 0) + 1
		end)
	end

	for _, v14 in tbl7 do
		fn13(v14)
	end

	local n34 = 0

	RunService.RenderStepped:Connect(function()
		n34 += 1
	end)

	task.spawn(function()
		while task.wait(5) do
			for _, v15 in tbl7 do
				tbl10[v15] = tbl9[v15] or 0
			end
		end
	end)

	local n35 = 0

	RunService.Heartbeat:Connect(function()
		n35 += 1
	end)

	local tbl11 = {}

	pcall(function()
		local UserInputService2 = game:GetService("UserInputService")

		local function fn15(input)
			if input.UserInputType ~= Enum.UserInputType.Touch then
				return
			end
			tbl11[input] = true
		end

		UserInputService2.InputBegan:Connect(fn15)
		UserInputService2.InputChanged:Connect(fn15)

		UserInputService2.InputEnded:Connect(function(input)
			tbl11[input] = nil
		end)
	end)

	local function fn15(arg)
		local humanoidRootPart = arg:WaitForChild("HumanoidRootPart", 20)
		local humanoid = arg:WaitForChild("Humanoid", 20)

		if humanoidRootPart and humanoid then
			local tbl12 = {}

			pcall(function()
				humanoid:GetPropertyChangedSignal("WalkToPoint"):Connect(function()
					local now = os.clock()
					tbl12[#tbl12 + 1] = now

					while not (0 >= #tbl12 or 120 >= now - tbl12[1]) do
						table.remove(tbl12, 1)
					end

					if 3 > #tbl12 then
						return
					end
					report(("4590:%d:%d"):format(#tbl12, math.floor(now - tbl12[1])), "4590")
				end)
			end)

			local now = os.clock()

			local function fn16()
				local now2 = os.clock()

				if localPlayer3:GetAttribute("OnCourt") ~= true then
					if localPlayer3:GetAttribute("HasBall") ~= true then
						if localPlayer3:GetAttribute("CarAnims_Shuffling") ~= true then
							if humanoid.SeatPart ~= nil then
								now = now2
							elseif arg:GetAttribute("Ragdolled") ~= true then
								if arg:GetAttribute("IsDunking") ~= true then
									if arg:GetAttribute("InTripleThreat") ~= true then
										if localPlayer3:GetAttribute("CarAnims_Entering") ~= true then
											if localPlayer3:GetAttribute("CarAnims_Dragging") ~= true then
												if arg:FindFirstChild("CarPushOf") ~= nil then
													now = now2
												end
											else
												now = now2
											end
										else
											now = now2
										end
									else
										now = now2
									end
								else
									now = now2
								end
							else
								now = now2
							end
						else
							now = now2
						end
					else
						now = now2
					end
				else
					now = now2
				end

				return now2 - now < 5
			end

			local function fn17(arg2, arg3, arg5)
				local tbl13 = {}
				local n36 = -1

				local function fn18()
					if n35 ~= n36 then
						n36 = n35
						if fn16() then
							table.clear(tbl13)
							return
						end
						local now2 = os.clock()
						tbl13[#tbl13 + 1] = now2

						while not (0 >= #tbl13 or arg5 >= now2 - tbl13[1]) do
							table.remove(tbl13, 1)
						end

						if arg3 > #tbl13 then
							return
						end
						local str3 = "4563:" .. arg2
						report(("4563:%s:%d"):format(arg2, #tbl13), str3)
						return
					end
				end

				return fn18
			end

			local lin = fn17("lin", 150, 5)
			local ang = fn17("ang", 60, 10)

			for _, v16 in { "AssemblyLinearVelocity", "Velocity" } do
				pcall(function()
					humanoidRootPart:GetPropertyChangedSignal(v16):Connect(lin)
				end)
			end

			for _, v16 in { "AssemblyAngularVelocity", "RotVelocity" } do
				pcall(function()
					humanoidRootPart:GetPropertyChangedSignal(v16):Connect(ang)
				end)
			end

			task.spawn(function()
				local UserInputService2 = game:GetService("UserInputService")
				local tbl13 = {
					Enum.KeyCode.W,
					Enum.KeyCode.A,
					Enum.KeyCode.S,
					Enum.KeyCode.D,
					Enum.KeyCode.Up,
					Enum.KeyCode.Down,
					Enum.KeyCode.Left,
					Enum.KeyCode.Right,
				}
				local tbl14 = {
					[Enum.KeyCode.DPadUp] = true,
					[Enum.KeyCode.DPadDown] = true,
					[Enum.KeyCode.DPadLeft] = true,
					[Enum.KeyCode.DPadRight] = true,
				}

				local function fn18()
					if next(tbl11) ~= nil then
						return true
					end

					for _, v16 in tbl13 do
						if UserInputService2:IsKeyDown(v16) then
							return true
						end
					end

					for _, v16 in UserInputService2:GetConnectedGamepads() do
						for _, v17 in UserInputService2:GetGamepadState(v16) do
							local keyCode = v17.KeyCode
							if
								(keyCode == Enum.KeyCode.Thumbstick1 or keyCode == Enum.KeyCode.Thumbstick2)
								and not (0.15 >= v17.Position.Magnitude)
							then
								return true
							end

							if tbl14[keyCode] and v17.UserInputState == Enum.UserInputState.Begin then
								return true
							end
						end
					end

					return false
				end

				local flag2 = nil
				local n36 = -1000
				local n37 = -1000
				local tbl15 = {}
				local v16 = nil
				local n38 = 0
				local v17 = nil

				while arg.Parent do
					if not humanoid.Parent then
						return
					end

					if not humanoidRootPart.Parent then
						return
					end
					task.wait(0.25)

					local ok, result = pcall(function()
						local now2 = os.clock()
						local flag3 = humanoid.MoveDirection.Magnitude > 0.1
						local v18 = fn18()

						if v18 then
							n36 = now2
						end

						if UserInputService2:GetFocusedTextBox() ~= nil then
							n37 = now2
						else
							local ok, result = pcall(function()
								return game:GetService("TextChatService")
									:FindFirstChildOfClass("ChatInputBarConfiguration").IsFocused
							end)

							local ok2, result2 = pcall(function()
								return game:GetService("GuiService").MenuIsOpen
							end)

							if ok and result == true or ok2 and result2 == true then
								n37 = now2
							elseif localPlayer3:GetAttribute("InventoryOpen") ~= true then
								if localPlayer3:GetAttribute("UiWindowOpen") == true then
									n37 = now2
								end
							else
								n37 = now2
							end
						end

						if flag3 then
							if v18 then
								flag2 = nil
							elseif flag2 ~= nil then
								if flag2 then
									if now2 - flag2 > 12 then
										if now2 - n37 > 15 then
											flag2 = false
										elseif now2 - flag2 > 90 then
											flag2 = false
										end
									end
								end
							else
								if now2 - n36 > 1.5 then
									now2 = false
								end

								flag2 = now2
							end
						else
							flag2 = nil
						end

						if not (humanoid.Health > 0) then
							return false
						end

						if humanoid.SeatPart ~= nil then
							return false
						end

						if humanoid.Sit then
							return false
						end

						if humanoid.PlatformStand then
							return false
						end

						if not flag3 then
							return false
						end

						if fn16() then
							return false
						end

						if flag2 then
							return false
						end
						return not v18
					end)

					local now2 = os.clock()

					if ok then
						if result then
							local position = humanoidRootPart.Position

							if v16 then
								local magnitude = Vector3.new(position.X - v17.X, 0, position.Z - v17.Z).Magnitude
								n38 += magnitude

								if not (magnitude >= 12) then
									tbl15[#tbl15 + 1] = { now2, magnitude }
								end
							else
								n38 = 0
								v16 = now2
							end

							while #tbl15 > 0 and now2 - tbl15[1][1] > 60 do
								table.remove(tbl15, 1)
							end

							if not (8 > #tbl15) then
								local n40 = 0

								for _, v18 in tbl15 do
									n40 += v18[2]
								end

								if not (25 > n40) then
									local floor = math.floor
									report(("4593:%d:%d"):format(math.floor(#tbl15 * 0.25), floor(n40)), "4593")
									return
								end
							end

							if 4 > now2 - v16 then
								v17 = position
							else
								if not (20 > n38) then
									local floor = math.floor
									report(("4593:%d:%d"):format(math.floor(now2 - v16), floor(n38)), "4593")
									return
								end

								v17 = position
							end
						else
							v16 = nil
							v17 = nil
						end
					else
						v16 = nil
						v17 = nil
					end
				end
			end)

			return
		end
	end

	localPlayer3.CharacterAdded:Connect(function(character)
		task.spawn(fn15, character)
	end)

	if localPlayer3.Character then
		task.spawn(fn15, localPlayer3.Character)
	end

	task.spawn(function()
		local UserInputService2 = game:GetService("UserInputService")
		game:GetService("GuiService")

		local ok, result = pcall(function()
			local touchEnabled = UserInputService2.TouchEnabled
			if touchEnabled then
				return not UserInputService2.KeyboardEnabled
			end
			return touchEnabled
		end)

		if ok and result then
			return
		end
		local flag2 = true
		local flag3 = false
		local now = os.clock()
		local tbl12 = {}

		UserInputService2.WindowFocusReleased:Connect(function()
			local now2 = os.clock()
			flag2 = false
			flag3 = true
			now = now2
		end)

		UserInputService2.WindowFocused:Connect(function()
			local now2 = os.clock()
			flag2 = true
			now = now2
			table.clear(tbl12)
		end)

		UserInputService2.InputBegan:Connect(function(input)
			if flag2 then
				return
			end

			if flag3 then
				local userInputType = input.UserInputType
				local str3

				if userInputType ~= Enum.UserInputType.Keyboard then
					if
						userInputType ~= Enum.UserInputType.MouseButton1
						and userInputType ~= Enum.UserInputType.MouseButton2
						and userInputType ~= Enum.UserInputType.MouseButton3
					then
						return
					end
					str3 = "m"
				else
					str3 = "k"
				end

				local now2 = os.clock()
				if not (now2 - now >= 0.5) then
					return
				end

				if RunService:IsStudio() then
					if workspace:GetAttribute("DCVGTestUnfocused") ~= true then
						return
					end
				end

				tbl12[#tbl12 + 1] = { now2, str3 }

				while not (0 >= #tbl12 or 30 >= now2 - tbl12[1][1]) do
					table.remove(tbl12, 1)
				end

				if 5 > #tbl12 then
					return
				end
				local n36 = 0
				local n37 = 0

				for _, v15 in tbl12 do
					if v15[2] ~= "k" then
						n37 += 1
					else
						n36 += 1
					end
				end

				report(("8966:%d:%d:k%dm%d"):format(#tbl12, math.floor(now2 - tbl12[1][1]), n36, n37), "8966")
				return
			end
		end)
	end)

	task.spawn(function()
		local UserInputService2 = game:GetService("UserInputService")

		local ok, result = pcall(function()
			return game:GetService("GuiService"):IsTenFootInterface()
		end)

		if ok then
			if not result then
				return
			end
			local n36 = 0
			local n37 = 0

			UserInputService2.InputChanged:Connect(function(input)
				if input.UserInputType ~= Enum.UserInputType.MouseMovement then
					return
				end
				n36 += 1
			end)

			UserInputService2.InputBegan:Connect(function(input)
				if input.UserInputType ~= Enum.UserInputType.Keyboard then
					return
				end
				n37 += 1
			end)

			while task.wait(10) do
				if 300 > n36 or 40 > n37 then
					continue
				end
				report(("4572:%d:%d"):format(n36, n37), "4572")
				return
			end

			return
		end
	end)

	task.spawn(function()
		local UserInputService2 = game:GetService("UserInputService")
		game:GetService("GuiService")

		local ok, result = pcall(function()
			local touchEnabled = UserInputService2.TouchEnabled
			if touchEnabled then
				return touchEnabled
			end
			return not UserInputService2.KeyboardEnabled
		end)

		if ok then
			if result then
				return
			end
			local n36 = 0
			local n37 = 1
			local now = os.clock()

			RunService.RenderStepped:Connect(function(deltaTime)
				n36 += 1
				n37 = deltaTime
				now = os.clock()
			end)

			local n38 = os.clock() + 1

			UserInputService2.WindowFocused:Connect(function()
				n38 = os.clock() + 1
			end)

			pcall(function()
				UserInputService2:GetPropertyChangedSignal("MouseBehavior"):Connect(function()
					n38 = os.clock() + 1
				end)
			end)

			local position = nil

			UserInputService2.InputChanged:Connect(function(input)
				if input.UserInputType ~= Enum.UserInputType.MouseMovement then
					return
				end
				position = input.Position
			end)

			local tbl12 = {}
			local tbl13 = {}
			local tbl14 = {}
			local tbl15 = {}

			local function fn17(arg)
				local userInputType = arg.UserInputType
				if userInputType == Enum.UserInputType.Keyboard then
					return arg.KeyCode.Name, "k"
				end

				if userInputType == Enum.UserInputType.MouseButton1 then
					return "M1", "m"
				end

				if userInputType ~= Enum.UserInputType.MouseButton2 then
					return nil
				end
				return "M2", "m"
			end

			local function fn18(arg, arg2, arg3)
				arg[#arg + 1] = arg2

				while not (0 >= #arg or arg3 >= arg2 - arg[1]) do
					table.remove(arg, 1)
				end

				return #arg
			end

			UserInputService2.InputBegan:Connect(function(input)
				local v15, v16 = fn17(input)

				if v15 then
					local now2 = os.clock()
					tbl12[v15] = n36

					if v16 == "m" and position then
						if not (n38 > now2) and UserInputService2.MouseBehavior == Enum.MouseBehavior.Default then
							local position2 = input.Position
							local n39 = position2.X - position.X
							local n40 = position2.Y - position.Y

							if not (1600 >= n39 * n39 + n40 * n40 or 6 > fn18(tbl14, now2, 60)) then
								report(("8968:%d:%d"):format(#tbl14, math.floor(now2 - tbl14[1])), "8968")
							end
						end
					end

					local v17 = tbl15[v15]
					if not v17 then
						tbl15[v15] = { last = now2, gaps = {} }
						return
					end
					local n39 = now2 - v17.last
					v17.last = now2
					if not (n39 >= 0.4 and 10 >= n39) then
						table.clear(v17.gaps)
						return
					end
					v17.gaps[#v17.gaps + 1] = n39

					if not (20 >= #v17.gaps) then
						table.remove(v17.gaps, 1)
					end

					if not (20 > #v17.gaps) then
						local huge = math.huge
						local n40 = 0
						local n41 = 0

						for _, v18 in v17.gaps do
							if not (v18 >= huge) then
								huge = v18
							end

							if not (n40 >= v18) then
								n40 = v18
							end

							n41 += v18
						end

						if not (n40 - huge > 0.04) then
							local floor = math.floor
							report(
								("8969:%s:%d:%d:%d"):format(
									v15,
									#v17.gaps + 1,
									math.floor(n41 / #v17.gaps * 1000),
									floor((n40 - huge) * 1000)
								),
								"8969"
							)
							return
						end
					end

					return
				end
			end)

			UserInputService2.InputEnded:Connect(function(input)
				local v14, v15 = fn17(input)

				if v14 then
					if v15 ~= "k" then
						return
					end

					if not (tbl12[v14] ~= n36 or n37 > 0.0175 or os.clock() - now > 0.0175) then
						local now2 = os.clock()

						if not (8 > fn18(tbl13, now2, 60)) then
							report(("8967:%d:%d"):format(#tbl13, math.floor(now2 - tbl13[1])), "8967")
						end
					end

					tbl12[v14] = nil
					return
				end
			end)

			return
		end
	end)

	task.spawn(function()
		local n36, v15, n37
		local GuiService2 = game:GetService("GuiService")
		local playerScripts = localPlayer3:WaitForChild("PlayerScripts", 60)
		local gun

		if playerScripts then
			gun = playerScripts:WaitForChild("Gun", 60)
		else
			gun = nil
		end

		if gun then
			if not gun:IsA("ModuleScript") then
				return
			end
			task.wait(10)
			local ok, result = pcall(require, gun)
			if not ok then
				return
			end

			if type(result) ~= "table" then
				return
			end

			if type(result.aimPoint) ~= "function" then
				return
			end
			local mouse = localPlayer3:GetMouse()
			local tbl12 = {}
			local n38 = 0

			while true do
				task.wait(0.12 + math.random() * 0.25)
				local currentCamera = workspace.CurrentCamera
				local character = localPlayer3.Character
				if not (currentCamera and character and character:FindFirstChildOfClass("Tool")) then
					continue
				end
				local ok2, result2 = pcall(result.aimPoint)
				if not ok2 or typeof(result2) ~= "Vector3" then
					continue
				end
				local position = currentCamera.CFrame.Position
				local viewportSize = currentCamera.ViewportSize
				local huge = math.huge
				local n39 = 0
				n37 = 1
				n36 = 1 - n37

				for i = 1, 3 do
					local n40, n41

					if i ~= 1 then
						if i ~= 2 then
							n40 = viewportSize.X * 0.5
							n41 = viewportSize.Y * 0.375
						else
							n40 = viewportSize.X * 0.5
							n41 = viewportSize.Y * 0.5 - GuiService2:GetGuiInset().Y
						end
					else
						n40 = mouse.X
						n41 = mouse.Y
					end

					local unit = currentCamera:ScreenPointToRay(n40, n41).Direction.Unit
					local n42 = result2 - position
					local v16 = n42:Dot(unit)
					local magnitude

					if v16 <= 0 then
						magnitude = n42.Magnitude
					else
						magnitude = (n42 - unit * v16).Magnitude
					end

					if not (magnitude >= huge) then
						n39 = math.deg(math.atan2(magnitude, math.max(v16, 0.01)))
						huge = magnitude
					end
				end

				n37 = v15
				if not (huge > 1) then
					n38 += 1
					continue
				end

				if not (huge >= 4 and n39 >= 1.5 and n38 >= 20) then
					continue
				end
				local characters = workspace:FindFirstChild("Characters")
				local children

				if characters then
					children = characters:GetChildren()
				else
					children = {}
				end

				local flag2 = false

				for _, v16 in children do
					if v16 ~= character then
						local humanoidRootPart = v16:FindFirstChild("HumanoidRootPart")
						local humanoid = v16:FindFirstChildOfClass("Humanoid")
						if
							humanoidRootPart
							and humanoid
							and humanoid.Health > 0
							and humanoid.SeatPart == nil
							and (humanoidRootPart.Position - result2).Magnitude <= 8
						then
							flag2 = true
							break
						end
					end
				end

				n37 = v15
				if not flag2 then
					continue
				end
				local now = os.clock()
				tbl12[#tbl12 + 1] = { now, n39, huge }

				while not (now - tbl12[1][1] <= 90) do
					table.remove(tbl12, 1)
				end

				if not (#tbl12 >= 6 and now - tbl12[1][1] >= 3) then
					continue
				end
				break
			end

			local tbl13 = {}
			local tbl14 = {}

			for v17, v18 in tbl12 do
				local v19 = v18[3]
				tbl13[v17] = v18[2]
				tbl14[v17] = v19
			end

			table.sort(tbl13)
			table.sort(tbl14)
			local v17 = math.ceil(#tbl12 / 2)
			report(("4955:%d:%.1f:%.0f:%d"):format(#tbl12, tbl13[v17], tbl14[v17], math.min(n38, 9999)), "4955")
			return
		end
	end)

	task.spawn(function()
		local n36 = 0

		while true do
			task.wait(5)
			local character = localPlayer3.Character
			local humanoid

			if character then
				humanoid = character:FindFirstChildOfClass("Humanoid")
			else
				humanoid = nil
			end

			if not humanoid then
				n36 = 0
				continue
			end

			if 0 >= humanoid.Health then
				n36 = 0
				continue
			end

			if humanoid.AutoJumpEnabled ~= false then
				n36 = 0
				continue
			end

			if localPlayer3.AutoJumpEnabled ~= true then
				n36 = 0
				continue
			end
			n36 += 5
			if 30 > n36 then
				continue
			end
			break
		end

		report(("4956:%d"):format(n36), "4956")
	end)

	task.spawn(function()
		local ProximityPromptService = game:GetService("ProximityPromptService")
		local UserInputService2 = game:GetService("UserInputService")
		local n36 = 0

		local function fn17(arg)
			local userInputType = arg.UserInputType
			local flag2 = userInputType == Enum.UserInputType.Keyboard
				or userInputType == Enum.UserInputType.Touch
				or userInputType == Enum.UserInputType.MouseButton1
				or userInputType == Enum.UserInputType.MouseButton2
				or userInputType == Enum.UserInputType.MouseButton3
			if flag2 then
				return flag2
			end
			return string.sub(userInputType.Name, 1, 7) == "Gamepad"
		end

		UserInputService2.InputBegan:Connect(function(input)
			if fn17(input) then
				if input.KeyCode == Enum.KeyCode.Thumbstick1 then
					return
				end

				if input.KeyCode ~= Enum.KeyCode.Thumbstick2 then
					n36 = os.clock()
					return
				end
				return
			end
		end)

		local function fn18()
			local key = next(tbl11)
			if key ~= nil then
				return true
			end

			while 0 >= #UserInputService2:GetKeysPressed() do
				if key then
					continue
				end

				if not (0 >= #UserInputService2:GetMouseButtonsPressed()) then
					return true
				end

				for _, v14 in UserInputService2:GetConnectedGamepads() do
					for _, v15 in UserInputService2:GetGamepadState(v14) do
						local keyCode = v15.KeyCode
						if
							keyCode ~= Enum.KeyCode.Thumbstick1
							and keyCode ~= Enum.KeyCode.Thumbstick2
							and v15.UserInputState == Enum.UserInputState.Begin
						then
							return true
						end
					end
				end

				return false
			end

			return true
		end

		local tbl12 = {}

		local function fn19()
			local now = os.clock()
			local flag2 = false

			pcall(function()
				flag2 = fn18()
			end)

			task.delay(0.15, function()
				if flag2 then
					return
				end

				if math.abs(n36 - now) > 0.6 then
					if RunService:IsStudio() then
						if workspace:GetAttribute("DCVGTestPrompt") ~= true then
							return
						end
					end

					local now2 = os.clock()
					tbl12[#tbl12 + 1] = now2

					while not (0 >= #tbl12 or 120 >= now2 - tbl12[1]) do
						table.remove(tbl12, 1)
					end

					if 4 > #tbl12 then
						return
					end
					report(("4594:%d:%d"):format(#tbl12, math.floor(now2 - tbl12[1])), "4594")
					return
				end
			end)
		end

		ProximityPromptService.PromptButtonHoldBegan:Connect(function(prompt, player)
			if player ~= localPlayer3 then
				return
			end
			fn19()
		end)

		ProximityPromptService.PromptTriggered:Connect(function(prompt, player)
			if player == localPlayer3 then
				local holdDuration = prompt.HoldDuration
				if not holdDuration then
					fn19()
					return
				end

				if not (holdDuration > 0) then
					fn19()
					return
				end
			end
		end)
	end)

	task.spawn(function()
		local tbl12 = { "BodyHeightScale", "BodyWidthScale", "BodyDepthScale", "HeadScale" }
		local obj2 = setmetatable({}, { __mode = "k" })

		while task.wait(2) do
			for _, v14 in Players:GetPlayers() do
				if v14 ~= localPlayer3 then
					pcall(function()
						local character = v14.Character
						local humanoid

						if character then
							humanoid = character:FindFirstChildOfClass("Humanoid")
						else
							humanoid = nil
						end

						if humanoid then
							if not (humanoid.Health > 0) then
								obj2[v14] = nil
								return
							end
							local n36 = 1

							for _, v15 in tbl12 do
								local v16 = humanoid:FindFirstChild(v15)

								if v16 and v16:IsA("NumberValue") and not (n36 >= v16.Value) then
									n36 = v16.Value
								end
							end

							local ok, result = pcall(character.GetScale, character)

							if ok and type(result) == "number" and not (1 >= result) then
								n36 *= result
							end

							local n37 = 0
							local str3 = "?"

							for _, v15 in character:GetChildren() do
								if v15:IsA("BasePart") then
									local originalSize = v15:FindFirstChild("OriginalSize")

									if originalSize and originalSize:IsA("Vector3Value") then
										local value = originalSize.Value
										local size = v15.Size

										if not (0.05 >= value.X or 0.05 >= value.Y or 0.05 >= value.Z) then
											local n38 = math.max(size.X / value.X, size.Y / value.Y, size.Z / value.Z)
												/ n36

											if not (n37 >= n38) then
												str3 = v15.Name
												n37 = n38
											end
										end
									end
								end
							end

							if 1.75 >= n37 then
								obj2[v14] = nil
								return
							end
							obj2[v14] = (obj2[v14] or 0) + 1

							if not (2 > obj2[v14]) then
								report(
									("2403:%s:%d"):format(
										string.sub(string.gsub(str3, "[^%w]", ""), 1, 20),
										math.floor(n37 * 100)
									),
									"2403"
								)
							end

							return
						end

						obj2[v14] = nil
					end)
				end
			end
		end
	end)

	local tbl12 = { ESPCham = true, HNSEHitbox = true, HitboxOutline = true }

	local function fn18(character)
		local function fn19(descendant)
			local ok, result = pcall(function()
				return descendant.Name
			end)

			if ok and tbl12[result] then
				report("4564:" .. result, "4564")
				return
			end
		end

		for _, v14 in character:GetDescendants() do
			fn19(v14)
		end

		character.DescendantAdded:Connect(fn19)
	end

	local function fn19(player)
		if player ~= localPlayer3 then
			player.CharacterAdded:Connect(fn18)
			if player.Character then
				task.spawn(fn18, player.Character)
				return
			end
			return
		end
	end

	Players.PlayerAdded:Connect(fn19)

	for _, v14 in Players:GetPlayers() do
		task.spawn(fn19, v14)
	end
end)

task.spawn(function()
	if not actor then
		for i = 1, 30 do
			actor = findLinked("Actor")
			if not actor then
				task.wait(1)
				continue
			end
			break
		end
	end

	if actor then
		task.spawn(function()
			local tbl4 = {}

			while true do
				pcall(function()
					for i = 1, 12 do
						local str3 = "q" .. i

						if not tbl4[str3] then
							local attribute = actor:GetAttribute(str3)

							if
								type(attribute) == "string"
								and not (#attribute > 60)
								and string.match(attribute, "^455[01267]:")
							then
								tbl4[str3] = true
								reports[#reports + 1] = encodeReport(attribute)
							end
						end
					end
				end)

				task.wait(2)
			end
		end)

		task.spawn(function()
			pcall(function()
				local drillCityVanguardLink = game:GetService("ReplicatedStorage")
					:WaitForChild("DrillCityVanguardLink", 30)
				if drillCityVanguardLink then
					require(drillCityVanguardLink)._attach(actor)
					return
				end
			end)
		end)

		task.spawn(function()
			while true do
				local ok, result = pcall(function()
					local character = localPlayer.Character
					local humanoid, humanoidRootPart

					if character then
						humanoid = character:FindFirstChildOfClass("Humanoid")
						humanoidRootPart = character:FindFirstChild("HumanoidRootPart")
					else
						humanoid = character
						humanoidRootPart = character
					end

					local currentCamera = workspace.CurrentCamera
					if not humanoid then
						return nil
					end

					if not humanoidRootPart then
						return nil
					end

					if currentCamera then
						return {
							t = os.clock(),
							char = character,
							ws = humanoid.WalkSpeed,
							jp = humanoid.JumpPower,
							jh = humanoid.JumpHeight,
							hh = humanoid.HipHeight,
							g = workspace.Gravity,
							pos = humanoidRootPart.Position,
							cam = currentCamera.CFrame.Position,
						}
					end
					return nil
				end)

				local pcall_ = pcall
				local sendMessage = actor.SendMessage
				local v14 = actor
				local input = eventCounts.input
				local gui = eventCounts.gui
				local log = eventCounts.log
				local attr = eventCounts.attr

				if not ok then
					result = nil
				end

				pcall_(sendMessage, v14, "p", input, gui, log, attr, result or nil)
				task.wait(5)
			end
		end)

		return
	end
end)

getfenv().script = nil
handshake:Destroy()

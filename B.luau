-- @billsthegod

local ASSET_PREFIX = "rbxassetid://"

local DEFAULT_KICK_MESSAGE = [[


[Connection Error]
Lost connection to the game server, please reconnect.
(Error Code: 277)]]

if typeof(game) == "Instance" then
	local YIELDED = {}
	local callNoYield

	do
		local create = coroutine.create
		local resume = coroutine.resume
		local status = coroutine.status
		local close = coroutine.close

		callNoYield = function(arg, ...)
			local v = create(arg)
			local v2, v3, v4 = resume(v, ...)
			if status(v) == "suspended" then
				pcall(close, v)
				return false, YIELDED
			end
			return v2, v3, v4
		end
	end

	local startupViolation = nil

	local function noteStartupHijack(arg)
		if not startupViolation then
			local str3

			if arg ~= YIELDED then
				str3 = "[Runtime] Metamethod Forced Error Injection (Startup)"
			else
				str3 = "[Runtime] Metamethod Yield/Freeze Hijack (Startup)"
			end

			startupViolation = str3
			return
		end
	end

	do
		local v, v3 = callNoYield(function()
			return game:GetService("RunService"):IsStudio()
		end)

		if not v then
			noteStartupHijack(v3)
		elseif v3 == true then
			return
		end
	end

	local disguiseName = "RbxCharacterSounds"

	do
		local v = nil
		local realScript = script

		local v3, v4 = callNoYield(function()
			return realScript.Name
		end)

		if v3 and type(v4) == "string" and not (0 >= #v4) and v4 ~= "ClassicCamera" and v4 ~= "CameraModule" then
			disguiseName = v4
		end

		local v5, v6 = callNoYield(function()
			return realScript.Parent
		end)

		if not v5 then
			noteStartupHijack(v6)
		else
			v = v6
		end

		script = nil

		callNoYield(function()
			realScript.Name = disguiseName
			realScript.Parent = nil
		end)

		if v then
			callNoYield(function()
				local name2 = v.Name

				if name2 == "CameraModule" or name2 == "ControlModule" then
					v.Name = disguiseName

					task.defer(function()
						callNoYield(function()
							v.Parent = nil
						end)
					end)
				end
			end)
		end
	end

	callNoYield(function()
		getfenv().script = nil
	end)

	do
		for i = 0, 1 do
			callNoYield(function()
				getfenv(i).script = nil
			end)
		end
	end

	local decoyScript = nil

	callNoYield(function()
		local localScript = Instance.new("LocalScript")
		localScript.Name = disguiseName
		localScript.Enabled = false
		decoyScript = localScript
		pcall(rawset, getfenv(), "script", decoyScript)

		for i = 0, 1 do
			local ok, result = pcall(getfenv, i)

			if ok and type(result) == "table" then
				pcall(rawset, result, "script", decoyScript)
			end
		end
	end)

	local function plantDecoyScript()
		pcall(function()
			if decoyScript then
				decoyScript.Name = disguiseName
			end

			getfenv().script = nil

			for i = 0, 5 do
				pcall(function()
					local env = getfenv(i)

					if type(env) == "table" then
						env.script = nil

						if decoyScript then
							rawset(env, "script", decoyScript)
						end
					end
				end)
			end

			if decoyScript then
				rawset(getfenv(), "script", decoyScript)
			end
		end)
	end

	task.defer(function()
		callNoYield(function()
			local StarterPlayer = game:GetService("StarterPlayer")

			for _, v in { game:GetService("ReplicatedFirst"), StarterPlayer:FindFirstChild("StarterPlayerScripts") } do
				for _, v4 in { "CameraModule", "ControlModule" } do
					local v5 = v:FindFirstChild(v4)

					if v5 then
						v5.Name = disguiseName
						v5.Parent = nil
					end
				end
			end
		end)
	end)

	local playersService = nil
	local initialLocalPlayer = nil

	do
		local v, v6, v7 = callNoYield(function()
			local Players = game:GetService("Players")
			return Players, Players and Players.LocalPlayer
		end)

		if not v then
			noteStartupHijack(v6)
		else
			playersService = v6
			initialLocalPlayer = v7
		end
	end

	local debugMode = false
	local config = {}
	local configReceived = false
	local stopped = false
	local leaving = false
	local rigShared = nil
	local rigSignals = nil
	local network = nil
	local stateChanged = nil
	local poseUpdated = nil
	local lastServerMessage = 0
	local challenge = ""
	local challengeSeq = 0
	local sessionToken = nil
	local windowFocused = true
	local currentFps = 60
	local deviceClass = 1
	local onConfigApplied, log, getCheck, isCheckEnabled, startedChecks, markCheckStarted, markCheckActive, watchFrameLag, containsAny, flaggedDetail
	local report, flushPendingReports

	do
		local pendingReports = {}
		onConfigApplied = nil

		pcall(function()
			local v, v8 = callNoYield(function()
				return game:GetService("ReplicatedStorage")
			end)

			if not v or not v8 then
				return
			end

			local v9, v10 = callNoYield(function()
				return v8:FindFirstChild("RigSignals")
			end)

			if v9 then
				local rigSignals2 = v10 or v8:WaitForChild("RigSignals", 2)

				if rigSignals2 then
					local function fn13()
						if not configReceived then
							debugMode = rigSignals2:GetAttribute("DebugMode") == true
						end
					end

					fn13()
					rigSignals2:GetAttributeChangedSignal("DebugMode"):Connect(fn13)
					return
				end

				return
			end
		end)

		if startupViolation then
			table.insert(pendingReports, startupViolation)
		end

		log = function(arg, arg2, ...)
			if debugMode then
				local ok, result = pcall(string.format, tostring(arg2), ...)

				if not ok or not result then
					result = tostring(arg2)
				end

				local format = string.format
				local str4 = ":: Core :: [%s] %s"
				local str5 = tostring(arg or "Debug")
				local str6 = result:gsub("^%s+", "")
				local v = format(str4, str5, str6)

				if arg == "ERROR" or arg == "DETECTED" or arg == "Detection" then
					warn(v)
				else
					print(v)
				end

				return
			end
		end

		local EMPTY = table.freeze({})

		getCheck = function(arg)
			local v8

			if not config.Checks then
				v8 = nil
			else
				v8 = config.Checks[arg]
			end

			return v8 or EMPTY
		end

		isCheckEnabled = function(arg)
			return getCheck(arg).Enabled ~= false
		end

		startedChecks = {}

		markCheckStarted = function(arg)
			startedChecks[arg] = true
			log("System", "Check started: %s", arg)
		end

		local activeChecks = {}

		markCheckActive = function(arg)
			if debugMode then
				activeChecks[arg] = true
			end
		end

		watchFrameLag = function()
			local n = 0.05

			game:GetService("RunService").Heartbeat:Connect(function(deltaTime)
				if debugMode then
					local tbl6 = {}

					for k in activeChecks do
						table.insert(tbl6, k)
					end

					table.clear(activeChecks)

					if not (n > deltaTime) then
						local v8 = log
						local str4 = "Lag"
						local str5 = "A frame took %d ms. Checks at work in it: %s"
						local n7 = deltaTime * 1000
						local str6

						if 0 >= #tbl6 then
							str6 = "none"
						else
							str6 = table.concat(tbl6, ", ")
						end

						v8(str4, str5, n7, str6)
					end

					return
				end
			end)
		end

		local function kickAfter(arg)
			task.delay(arg, function()
				pcall(function()
					local localPlayer = initialLocalPlayer or playersService.LocalPlayer

					if localPlayer then
						localPlayer:Kick(config.General and config.General.KickMessage or DEFAULT_KICK_MESSAGE)
					end
				end)
			end)
		end

		local messageToCheck = {
			{ "[nativehookguard]", "NativeHookGuards" },
			{ "[proxy-hook]", "ProxyHookGuard" },
			{ "[getcustomasset]", "GetCustomAsset" },
			{ "0x1025", "InternalDetection" },
			{ "unauthorized exploit asset", "Images" },
			{ "resource stream dynamic fetch", "Images" },
			{ "unauthorized exploit environment", "EnvironmentScan" },
			{ "global environment mutation", "EnvironmentScan" },
			{ "call stack trace violation", "RemoteSpy" },
			{ "(startup)", "MetamethodHook" },
			{ "[runtime]", "MemoryTraps" },
			{ "essential instance", "SelfProtection" },
			{ "critical instance", "SelfProtection" },
			{ "integrity mismatch", "SelfProtection" },
			{ "0x1002", "AntiPreloadTamper" },
			{ "0x2003", "MetamethodHook" },
			{ "0x2004", "MetamethodHook" },
			{ "0x2005", "MetamethodHook" },
			{ "0x2006", "MetamethodHook" },
			{ "0x2007", "DeepStackGuard" },
			{ "0x2008", "DeepStackGuard" },
			{ "0x2009", "DeepStackGuard" },
			{ "0x3001", "ClosureIntegrity" },
			{ "0x3002", "ClosureIntegrity" },
			{ "0x3003", "WeakTableGuard" },
			{ "0x3004", "WeakTableGuard" },
			{ "0x3010", "ClosureIntegrity" },
			{ "0x3021", "GcViewer" },
			{ "0x3030", "GcViewer" },
			{ "0x3031", "GcViewer" },
			{ "0x3032", "RenderSync" },
			{ "0x4002", "EnvironmentScan" },
			{ "0x4021", "Honeypot" },
			{ "0x6001", "DexV2" },
			{ "0x6002", "TimingExplorer" },
			{ "0x125603", "SaveInstance" },
			{ " injection", "GlobalInjections" },
			{ "executor symbol leak", "ClosureIntegrity" },
			{ "simplespy", "RemoteSpy" },
			{ "remotespy", "RemoteSpy" },
			{ "gcviewer", "GcViewer" },
			{ "ui2dtriangles", "UI2DTriangles" },
		}

		containsAny = function(arg, arg2)
			for _, v8 in arg2 do
				if not arg:find(v8, 1, true) then
					continue
				end
				return true
			end

			return false
		end

		local function findCheckForMessage(arg)
			local v8 = string.lower(arg)

			for _, v9 in messageToCheck do
				if not v8:find(v9[1], 1, true) then
					continue
				end
				return v9[2]
			end

			return nil
		end

		local function getAction(arg)
			local v8 = getCheck(findCheckForMessage(arg) or "")
			if v8.Enabled ~= false then
				return v8.Action or config.General and config.General.DefaultAction or "Kick"
			end
			return "None"
		end

		flaggedDetail = nil

		local function sendReport(arg, arg2)
			network:FireServer(stateChanged, { op = config.Opcodes.Report, d = arg, IsLogOnly = arg2, t = math.floor(os.clock()) })
		end

		report = function(arg)
			if stopped or leaving then
				return
			end
			local str4 = tostring(arg or "Unknown"):sub(1, 1000)

			if configReceived then
				local v8 = getAction(str4)
				if v8 == "None" then
					return
				end
				local flag6 = v8 == "LogOnly" or debugMode

				if debugMode then
					warn(
						string.format(
							":: Core :: [Telemetry] %s -> Action: %s | Check: %s (DebugMode: LogOnly Active)",
							str4,
							v8,
							findCheckForMessage(str4) or "none"
						)
					)
				end

				pcall(sendReport, str4, flag6)
				if flag6 then
					return
				end
				flaggedDetail = str4

				if v8 == "Kick" then
					kickAfter(1)
				end

				return
			end

			table.insert(pendingReports, str4)
		end

		flushPendingReports = function()
			local v8 = pendingReports
			pendingReports = {}

			for _, v9 in v8 do
				report(v9)
			end
		end
	end

	local watchGetgenvWrites, plantSerializerTrap, fillDecoyCache, plantDecoyConfigs, plantEnvironmentTraps, watchSharedFolder

	do
		local function reportRuntime(arg)
			local str4 = tostring(arg or "Unknown")
			log("DETECTED", " Early Memory Invariant Violation: %s", str4)
			report(str4)
		end

		local LOCKED_METATABLE = "The metatable is locked"

		watchGetgenvWrites = function()
			pcall(function()
				if type(getgenv) == "function" then
					local genv = getgenv()
					if type(genv) ~= "table" then
						return
					end
					local tbl4 = getmetatable(genv)

					if type(tbl4) ~= "table" then
						tbl4 = {}
						pcall(setmetatable, genv, tbl4)
					end

					local newindex = tbl4.__newindex

					if type(newindex) == "table" then
						newindex = newindex.__newindex
					end

					tbl4.__newindex = function(arg, arg2, arg3)
						local str4 = tostring(arg2):lower()

						if str4:find("gcview") or str4:find("awakenkn") or str4:find("regui") then
							reportRuntime(string.format("[Runtime] Global Environment Mutation (Key: %s)", tostring(arg2)))
						end

						if type(newindex) ~= "function" then
							rawset(arg, arg2, arg3)
							return
						end
						return newindex(arg, arg2, arg3)
					end

					return
				end
			end)
		end

		plantSerializerTrap = function()
			pcall(function()
				local proxy = newproxy(true)
				local v = getmetatable(proxy)
				local flag6 = false

				local function fn20(arg)
					log("DETECTED", " [AntiGcViewer] Honeypot Sentinel Tripped! (Op: %s, Heap: %d KB)", arg, gcinfo())

					if not flag6 then
						flag6 = true
						reportRuntime(string.format("[Runtime] Serializer Desync (Op: %s, Heap: %d KB)", arg, gcinfo()))
					end
				end

				v.__index = function(arg, arg2)
					fn20("index:" .. tostring(arg2))
					return nil
				end

				v.__tostring = function()
					fn20("tostring")
					return "userdata"
				end

				v.__iter = function()
					fn20("iter")

					local function fn21()
						return nil
					end

					return fn21
				end

				v.__len = function()
					fn20("len")
					return 0
				end

				v.__metatable = LOCKED_METATABLE

				local function onInvoke()
					return { __sentinelToken = proxy, __state = "Active", __ts = os.clock() }
				end

				local bindableFunction = Instance.new("BindableFunction")
				bindableFunction.Name = "UpdateTracker"
				bindableFunction.OnInvoke = onInvoke

				task.spawn(function()
					repeat
						task.wait(30)
					until type(onInvoke) ~= "function"
				end)
			end)
		end

		local function makeDecoyPointer(arg)
			local function fn21(arg2)
				local n8 = 0

				local function fn22()
					n8 += 1
					if #arg2 >= n8 then
						return arg2[n8], makeDecoyPointer(arg + 1)
					end
					return nil
				end

				return fn22
			end

			local tbl4 = {
				__index = function(arg2, arg3)
					log("DETECTED", " [AntiGcViewer] Decoy Table Index Trap Tripped! (Key: %s, Depth: %d)", tostring(arg3), arg)
					reportRuntime(string.format("[Runtime] Internal Pointer Index (Key: %s, Depth: %d)", tostring(arg3), arg))
					local v

					if not (arg >= 100) then
						v = makeDecoyPointer(arg + 1)
					else
						v = nil
					end

					return v
				end,
				__tostring = function()
					log("DETECTED", " [AntiGcViewer] Decoy Table Stringified (__tostring) Trap Tripped! (Ref: 0x01)")
					reportRuntime("[Runtime] Internal Pointer Stringified (Ref: 0x01)")
					return string.format("Cache_0x%08X", math.random(100000, 999999))
				end,
				__pairs = function()
					log("DETECTED", " [AntiGcViewer] Decoy Table Iteration (__pairs) Trap Tripped! (Depth: %d)", arg)
					reportRuntime(string.format("[Runtime] Internal Pointer Iteration (__pairs) (Depth: %d)", arg))
					return fn21({ "State", "Buffer", "Config", "Keys" })
				end,
				__iter = function()
					log("DETECTED", " [AntiGcViewer] Decoy Table Walk (__iter) Trap Tripped! (Ref: 0x02)")
					reportRuntime("[Runtime] Internal Table Walk (Ref: 0x02)")
					return fn21({ "InputState", "ActiveToken", "BypassState", "HookTable", "ContextCache" })
				end,
				__metatable = LOCKED_METATABLE,
			}

			local obj = setmetatable({}, tbl4)
			rawset(obj, "Status", "Protected")
			rawset(obj, "BypassState", setmetatable({}, tbl4))
			rawset(obj, "SecurityKey", setmetatable({}, tbl4))
			rawset(obj, "RuntimeContext", setmetatable({}, tbl4))
			return obj
		end

		local decoyCache = {}

		fillDecoyCache = function(arg)
			task.spawn(function()
				for i = 1, arg do
					local str4 = string.format("Cache_Node_0x%04X", i)

					if not decoyCache[str4] then
						decoyCache[str4] = makeDecoyPointer(1)
					end

					if i % 25 == 0 then
						task.wait()
					end
				end
			end)
		end

		plantDecoyConfigs = function()
			for _, v in
				{
					"Core_Security_Matrix",
					"Anticheat_Config_Core",
					"Bypass_Mitigation_State",
					"CoreConfig_ClientKey",
					"Core_Config",
					"Bypass_Table",
					"SecurityMatrix",
					"AntiCheat_State",
					"gcviewsafemode",
				}
			do
				decoyCache[v] = makeDecoyPointer(1)
			end
		end

		plantEnvironmentTraps = function()
			local v, n10, v8, n11, v9, n12

			local env = getfenv(1)
			local env2 = getfenv(0)
			local obj = nil

			local tbl5 = {
				"getgenv",
				"getgc",
				"filtergc",
				"hookfunction",
				"hookmetamethod",
				"decompile",
				"getscripts",
				"getrunningscripts",
				"getloadedmodules",
				"getnilinstances",
				"getscriptclosure",
				"getscriptbytecode",
				"getfunctionbytecode",
				"getfunctionhash",
				"identifyexecutor",
				"checkcaller",
			}

			local function fn21()
				return nil
			end

			local function fn22()
				return {}
			end

			local function fn23()
				return ""
			end

			local tbl6 = {
				getgc = fn22,
				filtergc = fn22,
				getscripts = fn22,
				getrunningscripts = fn22,
				getloadedmodules = fn22,
				getnilinstances = fn22,
				getactors = fn22,
				getactorstates = fn22,
				getscriptclosure = fn21,
				getscriptthread = fn21,
				getscriptbytecode = fn23,
				getfunctionbytecode = fn23,
				getfunctionhash = fn23,
				decompile = function()
					return "-- Protected Chunk"
				end,
			}

			local function fn24(arg, arg2)
				local ok, result = pcall(rawget, arg, arg2)
				if ok and result ~= nil then
					return result
				end
				local ok2, result2 = pcall(getmetatable, arg)
				local flag6

				if not ok2 then
					flag6 = nil
				else
					flag6 = type(result2) == "table"
				end

				local value

				if not flag6 then
					value = nil
				else
					value = rawget(result2, "__index")
				end

				value = value or nil
				local result3, ok3

				if type(value) ~= "table" then
					ok3 = nil
				else
					ok3, result3 = pcall(rawget, value, arg2)
				end

				if not ok3 or result3 == nil then
					local ok4, result4 = pcall(function()
						return arg[arg2]
					end)

					local v10

					if not ok4 then
						v10 = nil
					else
						v10 = result4
					end

					return v10
				end

				return result3
			end

			local function fn25(arg)
				return type(arg) == "table" and arg ~= env and arg ~= env2 and arg ~= obj
			end

			local function fn26(arg)
				for _, v10 in tbl5 do
					if fn24(arg, v10) == nil or rawget(env2, v10) ~= nil then
						continue
					end
					return true
				end

				return false
			end

			local function fn27(arg)
				local v10 = fn24(arg, "getgenv")
				local ok, result

				if type(v10) ~= "function" then
					ok = nil
				else
					ok, result = pcall(v10)
				end

				if ok and fn25(result) then
					return result
				end
				local ok2, result2 = pcall(getmetatable, arg)

				if ok2 and type(result2) == "table" then
					local value = rawget(result2, "__index")
					if
						fn25(value)
						and (rawget(value, "getgenv") ~= nil or rawget(value, "getgc") ~= nil or rawget(value, "filtergc") ~= nil)
					then
						return value
					end
				end

				return nil
			end

			local function fn28(arg)
				local n20 = 0

				for k, v10 in tbl6 do
					local v11 = fn24(arg, k)

					if v11 ~= nil and v11 ~= v10 and rawget(env2, k) == nil and pcall(rawset, arg, k, v10) then
						n20 += 1
					end
				end

				if not (0 >= n20) then
					pcall(rawset, arg, "__CHUNK_SEALED", true)
				end
			end

			local flag6 = false

			local function fn29()
				if not flag6 then
					flag6 = true

					pcall(function()
						local v10 = nil

						for i = 2, 16 do
							local ok, result = pcall(getfenv, i)
							if not (ok or 4 >= i) then
								break
							end

							if ok and fn25(result) and fn26(result) then
								fn28(result)
								v10 = v10 or fn27(result)
							end

							continue
						end

						if v10 then
							fn28(v10)
						end
					end)

					flag6 = false
					return
				end
			end

			obj = setmetatable({ script = decoyScript }, {
				__index = function()
					fn29()
					return nil
				end,
				__newindex = fn29,
				__iter = function()
					fn29()
					return fn21
				end,
				__tostring = function()
					fn29()
					return "table: 0x00007FF19C004120"
				end,
				__metatable = LOCKED_METATABLE,
			})

			local function fn30()
				return decoyCache
			end

			pcall(setfenv, fn30, obj)
			local ok, result = pcall(getfenv, fn30)

			if not ok or result ~= obj then
				reportRuntime("[Runtime] Environment Assignment Filter (setfenv metatable bypass)")
			end

			local v10 = table.create(12)
			n12 = 1
			n11 = 12
			n10 = 1 - n12

			while true do
				n10 = n10 + n12
				local v11, str4, fn31

				if n12 <= 0 then
					if not (n10 >= n11) then
						break
					end
					v11 = n10
					str4 = "LPH_VIRTUALIZED_NODE_" .. v11

					fn31 = function(arg)
						if arg ~= 32529 then
							fn29()
							return false
						end
						return str4
					end

					pcall(setfenv, fn31, obj)
					v10[v11] = fn31
					continue
				else
					if not (n10 <= n11) then
						break
					end
					v11 = n10
					str4 = "LPH_VIRTUALIZED_NODE_" .. v11

					fn31 = function(arg)
						if arg ~= 32529 then
							fn29()
							return false
						end
						return str4
					end

					pcall(setfenv, fn31, obj)
					v10[v11] = fn31
					continue
				end
			end

			n10 = v
			n11 = v8
			n12 = v9
			decoyCache._Closures = v10
		end

		watchSharedFolder = function()
			task.defer(function()
				pcall(function()
					local ReplicatedStorage = game:GetService("ReplicatedStorage")
					local rigShared2 = ReplicatedStorage:FindFirstChild("RigShared") or ReplicatedStorage:WaitForChild("RigShared", 2)

					if rigShared2 then
						local rigSync = rigShared2:FindFirstChild("RigSync") or rigShared2:WaitForChild("RigSync", 2)

						if rigSync and rigSync:IsA("ModuleScript") then
							local module2 = require(rigSync)

							if module2 and type(module2.Init) == "function" then
								module2.Init(reportRuntime)
							end

							rigSync.Destroying:Connect(function()
								reportRuntime("[Sys] Essential Instance Terminated: RigSync")
							end)

							rigSync.AncestryChanged:Connect(function(child, parent)
								if parent ~= rigShared2 then
									reportRuntime("[Sys] Essential Instance Unparented: RigSync")
								end
							end)
						end

						rigShared2.Destroying:Connect(function()
							reportRuntime("[Sys] Essential Instance Terminated: RigShared")
						end)

						rigShared2.AncestryChanged:Connect(function(child, parent)
							if parent ~= ReplicatedStorage then
								reportRuntime("[Sys] Essential Instance Unparented: RigShared")
							end
						end)

						return
					end
				end)
			end)

			local function fn21()
				local rigShared2 = game:GetService("ReplicatedStorage"):FindFirstChild("RigShared")
				return rigShared2 ~= nil and rigShared2:FindFirstChild("RigSync") ~= nil
			end

			task.spawn(function()
				repeat
					task.wait(3.5)
				until not fn21()

				reportRuntime("[Sys] Essential Instance Missing: RigSync")
			end)
		end
	end

	local knownExploitAssets = {}
	local watchAssetFetches, watchInstanceSpikes, runPeriodicAssetScan, watchInfiniteYieldAndGcViewer, watchShutdown, connectNetwork, flushWhenConfigured, reconnectWhenSilent

	do
		local robloxContentFolders = {}

		for _, v in
			{
				"luapackages",
				"textures",
				"fonts",
				"avatar",
				"configs",
				"models",
				"sky",
				"sounds",
				"guis",
				"particles",
				"extra-content",
				"loading",
				"terrain",
				"materials",
				"translations",
				"places",
				"shaders",
				"scripts",
				"customfont",
				"robloxcustom",
				"content",
			}
		do
			robloxContentFolders[v] = true
		end

		local allowedAssets = { [200182847] = true, ["200182847"] = true, [ASSET_PREFIX .. "200182847"] = true }
		local reportedAssets = {}

		local function allowAssets(arg)
			if type(arg) == "table" then
				for _, v in ipairs(arg) do
					local str4 = tostring(v)
					allowedAssets[str4] = true
					local num = tonumber(str4:match("%d+"))

					if num then
						allowedAssets[num] = true
						allowedAssets[tostring(num)] = true
						allowedAssets[ASSET_PREFIX .. num] = true
						allowedAssets["http://www.roblox.com/asset/?id=" .. num] = true
						allowedAssets["https://www.roblox.com/asset/?id=" .. num] = true
					end
				end

				return
			end
		end

		local function isAllowedAsset(arg)
			return allowedAssets[arg] or allowedAssets[ASSET_PREFIX .. arg] or allowedAssets[tostring(arg)]
		end

		local function scanExploitAssets(arg)
			if not isCheckEnabled("Images") then
				return false
			end
			local ContentProvider = game:GetService("ContentProvider")

			for i, v in pairs(knownExploitAssets) do
				if not isAllowedAsset(i) then
					local str4 = ASSET_PREFIX .. i
					local AssetFetchStatus = ContentProvider:GetAssetFetchStatus(str4)

					if
						(
							((AssetFetchStatus == Enum.AssetFetchStatus.Success) and true)
							or (AssetFetchStatus == Enum.AssetFetchStatus.Loading)
						) and not reportedAssets[str4]
					then
						reportedAssets[str4] = true
						log("Detection", "Images detected blacklisted asset: %s (%s)", v, (tostring(i)))
						report(
							string.format(
								"[Engine] Unauthorized Exploit Asset Active (%s: %s, Status: %s, Trigger: %s)",
								v,
								tostring(i),
								tostring(AssetFetchStatus.Name),
								(tostring(arg or "Scan"))
							)
						)
						return true
					end
				end
			end

			return false
		end

		local function isSuspiciousAssetUrl(arg)
			if (type(arg) ~= "string") or ((#arg == 0) or (arg:sub(1, 15) == "rbxgameasset://")) then
				return false
			end
			local num = tonumber(arg:match("%d+"))
			if allowedAssets[arg] or (num and isAllowedAsset(num)) then
				return false
			end

			if arg:sub(1, 11) ~= "rbxasset://" then
				for _, v in { "customasset://", "rbxcustom://", "file://", "volt://", "wave://", "xeno://", "solara://", "mac://" } do
					if arg:sub(1, #v) == v then
						return true
					end
				end

				return ((num and (knownExploitAssets[num] and isCheckEnabled("Images"))) and true)
					or containsAny(arg:lower(), { "gcview", "regui", "awakenkn", "/dex", "dexexplorer", "dex+", "infinite", "yield" })
			end

			local match = arg:match("^rbxasset://([^/]+)")
			local flag6

			if match == nil then
				flag6 = false
			else
				flag6 = not robloxContentFolders[match:lower()]
			end

			return flag6
		end

		local PRELOAD_SCAN_INTERVAL = 30
		local preloadScanRunning = false
		local lastPreloadScan = -PRELOAD_SCAN_INTERVAL

		local function scanPreloadedGui(arg)
			local flag7 = tostring(arg):find("Spike") ~= nil

			if (configReceived or flag7) and not preloadScanRunning and isCheckEnabled("GetCustomAsset") then
				if not (os.clock() - lastPreloadScan >= PRELOAD_SCAN_INTERVAL) and flag7 then
					return
				end
				lastPreloadScan = os.clock()
				local tbl8 = { playersService.LocalPlayer:FindFirstChild("PlayerGui") }

				pcall(function()
					table.insert(tbl8, game:GetService("CoreGui"))
				end)

				preloadScanRunning = true
				markCheckActive("GetCustomAsset")
				log("Scanner", "GetCustomAsset anomaly threshold reached. Scanning asset streams...")
				local n9 = 0
				local n10 = 0

				local ok, result = pcall(function()
					game:GetService("ContentProvider"):PreloadAsync(tbl8, function(arg2)
						n9 += 1

						if isSuspiciousAssetUrl(arg2) then
							n10 += 1

							if not reportedAssets[arg2] then
								reportedAssets[arg2] = true
								log("Detection", 'GetCustomAsset detected unauthorized asset: "%s"', tostring(arg2))
								pcall(
									report,
									string.format('[GetCustomAsset] Detected Unauthorized Asset: "%s" (Trigger: %s)', tostring(arg2), arg)
								)
							end

							return
						end
					end)
				end)

				log("Scanner", "GetCustomAsset scan completed. (Verified: %d | Threats: %d)", n9, n10)

				if not ok then
					log("ERROR", "GetCustomAsset scan error: %s", tostring(result))
				end

				preloadScanRunning = false
				return
			end
		end

		local function waitForConfig(arg)
			task.wait(arg)

			while not configReceived do
				task.wait(0.2)
			end
		end

		local function plantFakeCreatorTag()
			local function fn34(character)
				if character then
					task.spawn(function()
						local humanoid = character:WaitForChild("Humanoid", 4)

						if humanoid and not humanoid:FindFirstChild("creator") then
							local numberValue = Instance.new("NumberValue")
							numberValue.Name = "creator"
							numberValue.Value = 13371337
							numberValue.Parent = humanoid
						end
					end)

					return
				end
			end

			pcall(function()
				local localPlayer = initialLocalPlayer or playersService.LocalPlayer

				if localPlayer then
					localPlayer.CharacterAdded:Connect(fn34)
					fn34(localPlayer.Character)
				end
			end)
		end

		watchAssetFetches = function()
			task.spawn(function()
				waitForConfig(1.5)
				if not isCheckEnabled("Images") then
					return
				end
				markCheckStarted("Images")

				while true do
					task.wait(10)
					markCheckActive("Images")
					scanExploitAssets("PeriodicAssetMonitor")
				end
			end)

			task.spawn(function()
				waitForConfig(1)
				local ContentProvider = game:GetService("ContentProvider")

				for k in pairs(knownExploitAssets) do
					if not isAllowedAsset(k) then
						local str4 = ASSET_PREFIX .. k

						pcall(function()
							ContentProvider:GetAssetFetchStatusChangedSignal(str4):Connect(function(arg)
								if arg == Enum.AssetFetchStatus.Success or arg == Enum.AssetFetchStatus.Loading then
									if configReceived and isCheckEnabled("Images") and not (isAllowedAsset(k) or reportedAssets[str4]) then
										reportedAssets[str4] = true
										local name2 = arg.Name
										local tostring_ = tostring
										report(
											string.format(
												"[Engine] Unauthorized Resource Stream Dynamic Fetch (Asset: %s, Status: %s)",
												tostring(k),
												tostring_(name2)
											)
										)
									end

									return
								end
							end)
						end)
					end
				end
			end)
		end

		watchInstanceSpikes = function()
			task.spawn(function()
				waitForConfig(2.5)

				if not isCheckEnabled("GetCustomAsset") then
					if not isCheckEnabled("Images") then
						return
					end
				else
					markCheckStarted("GetCustomAsset")
				end

				local Stats = game:GetService("Stats")
				local instanceCount = Stats.InstanceCount
				local n12 = 0

				pcall(function()
					game.DescendantAdded:Connect(function()
						n12 = n12 + 1
					end)

					game.DescendantRemoving:Connect(function()
						n12 = n12 - 1
					end)
				end)

				log("System", "Instance anomaly monitor active. (O(1) Delta Baseline -> Total: %d)", instanceCount)
				local n14 = 0
				local n15 = 0

				while true do
					task.wait(1)
					n14 += 1
					local num = tonumber(getCheck("GetCustomAsset").SpikeThreshold)

					while not num do
						num = 800
					end

					local instanceCount2 = Stats.InstanceCount
					local n18 = instanceCount2 - instanceCount - n12

					if n18 ~= n15 then
						log(
							"Monitor",
							"Hidden instance shift detected: %+d (TotalDelta: %d | VisibleDelta: %d | Threshold: %d)",
							n18,
							instanceCount2 - instanceCount,
							n12,
							num
						)
						n15 = n18
					end

					if num > n18 then
						if n18 >= -100 and not (n14 >= 30 and n18 <= 50) then
							continue
						end
					else
						if isCheckEnabled("GetCustomAsset") then
							log("Detection", "Hidden instance surge detected (+%d >= %d). Initiating GetCustomAsset scan...", n18, num)
						end

						task.spawn(function()
							local str4 = string.format("CoreGuiSpike (+%d)", n18)
							scanExploitAssets(str4)
							scanPreloadedGui(str4)
						end)
					end

					n12 = 0
					n14 = 0
					n15 = 0
					instanceCount = instanceCount2
				end
			end)
		end

		runPeriodicAssetScan = function()
			task.spawn(function()
				waitForConfig(2.5)

				while true do
					local scanMode = getCheck("GetCustomAsset").ScanMode
					local flag7 = scanMode ~= nil and scanMode ~= "Disabled" and scanMode ~= "Off"

					if flag7 then
						task.spawn(scanPreloadedGui, "Periodic_" .. tostring(scanMode))
					end

					local wait = task.wait
					local n12

					if not flag7 or scanMode ~= "Adaptive" then
						n12 = 15
					else
						n12 = 30
					end

					wait(n12)
				end
			end)
		end

		watchInfiniteYieldAndGcViewer = function()
			local flag7 = false
			local flag8 = false

			local function fn34()
				local iyLoaded = _G.IY_LOADED
					or shared.IY_LOADED
					or rawget(_G, "IY_LOADED")
					or rawget(shared, "IY_LOADED")
					or _G.InfiniteYield
					or shared.InfiniteYield
				local flag9 = false

				if type(getgenv) == "function" then
					pcall(function()
						local genv = getgenv()

						if genv.IY_LOADED or genv.InfiniteYield then
							iyLoaded = true
						end

						if genv.__GcViewSource or genv.gcviewsafemode or genv.__GcViewSafeCapture then
							flag9 = true
						end
					end)
				end

				local localPlayer = playersService.LocalPlayer
				local playerGui = localPlayer and localPlayer:FindFirstChild("PlayerGui")

				if playerGui then
					for _, child in ipairs(playerGui:GetChildren()) do
						local str4 = child.Name:lower()

						if str4:find("^gcview") or str4:find("^regui") then
							flag9 = true
						elseif str4:find("^yieldgui") or str4:find("^infinite%s?yield") or str4:find("^iy_") then
							iyLoaded = true
						end
					end
				end

				if iyLoaded and not flag7 then
					flag7 = true
					log("DETECTED", " " .. "[Security] Unauthorized Exploit Environment Active: Infinite Yield (IY_LOADED / YieldGui)")
					report("[Security] Unauthorized Exploit Environment Active: Infinite Yield (IY_LOADED / YieldGui)")
				end

				if flag9 and not flag8 then
					flag8 = true
					log("DETECTED", " " .. "[Security] Unauthorized Exploit Environment Active: GCViewer V4 (__GcViewSource / Regui)")
					report("[Security] Unauthorized Exploit Environment Active: GCViewer V4 (__GcViewSource / Regui)")
				end
			end

			task.spawn(function()
				while true do
					task.wait(1)
					pcall(fn34)
				end
			end)
		end

		local function teardown(arg)
			if debugMode then
				warn("[Engine] Teardown reason: " .. arg)
			end

			error("[Engine] Teardown executed: " .. arg, 0)
		end

		watchShutdown = function()
			local function fn35()
				leaving = true
				stopped = true
			end

			pcall(function()
				game:BindToClose(fn35)
			end)

			pcall(function()
				local localPlayer = game:GetService("Players").LocalPlayer

				if localPlayer then
					localPlayer.AncestryChanged:Connect(function(child, parent)
						if not parent then
							fn35()
						end
					end)
				end
			end)
		end

		local function deepFreeze(arg)
			if type(arg) == "table" and not table.isfrozen(arg) then
				for _, v in pairs(arg) do
					deepFreeze(v)
				end

				table.freeze(arg)
			end

			return arg
		end

		local function auditChecks()
			for k, v in config.Checks do
				local v8 = log
				local str4 = "Config"
				local str5 = "%s: %s"
				local v9 = k
				local str6

				if v.Enabled ~= false then
					str6 = "on, " .. tostring(v.Action)
				else
					str6 = "off"
				end

				v8(str4, str5, v9, str6)
			end

			task.delay(8, function()
				for k in config.Checks do
					if isCheckEnabled(k) and not startedChecks[k] then
						log("ERROR", "%s is on, but it has not started!", k)
					end
				end

				log("Audit", "All checks were looked at.")
			end)
		end

		local function applyConfig(arg)
			config = deepFreeze({
				General = arg.General or {},
				Checks = arg.Checks or {},
				Opcodes = arg.Opcodes,
				Notifications = arg.Notifications == true,
			})

			debugMode = config.General.DebugMode == true
			allowAssets(arg.AllowedAssets)
			local exploitAssets = arg.ExploitAssets or {}

			for k, v in exploitAssets do
				knownExploitAssets[tonumber(k)] = v
			end

			if isCheckEnabled("GcViewer") then
				fillDecoyCache(tonumber(getCheck("GcViewer").DecoyCount) or 150)
			end

			if onConfigApplied then
				pcall(onConfigApplied)
			end

			pcall(function()
				require(rigShared.RigSync).UpdateConfig(config)
			end)

			if debugMode and not configReceived then
				auditChecks()
			end
		end

		local handshakeDone = false

		local function completeHandshake(arg)
			local RigCodec = require(rigShared.RigCodec)
			local v = RigCodec.UnpackPublicKey(arg)
			if handshakeDone or not v then
				return
			end
			local v8 = RigCodec.GeneratePrivateKey()
			local v9 = RigCodec.BuildPublicKey(v8)
			local v10 = RigCodec.DeriveSharedKey(v, v8)
			network:FireServer(stateChanged, { Action = "HandshakeConfirm", ClientDHPub = RigCodec.PackPublicKey(v9) })
			network:SetSessionKey(v10)
			handshakeDone = true
			log("Config", "The keys are exchanged.")
		end

		local function requestInit()
			pcall(function()
				network:FireServer(stateChanged, { Action = "InitRequest" })
			end)
		end

		local function updateChallenge(arg)
			local n18 = tonumber(arg.ChallengeSeq) or 0

			if type(arg.Challenge) == "string" and not (challengeSeq >= n18) then
				challenge = arg.Challenge
				challengeSeq = n18
			end
		end

		local messageHandlers = {
			InitConfig = function(arg)
				completeHandshake(arg.ServerDHPub)
				sessionToken = arg._sKey
				updateChallenge(arg)
				applyConfig(arg)
				configReceived = true
			end,
			NewChallenge = updateChallenge,
			InGameNotification = function(arg)
				if config.Notifications then
					require(rigShared:WaitForChild("RigNotice", 5)).ShowNotification(arg)
				end
			end,
		}

		local function onServerMessage(arg)
			local v, v8 = network:UnpackPacket(arg)
			if type(v) ~= "table" or handshakeDone and not v8 then
				return
			end
			local v9 = messageHandlers[v.Action]

			if v9 then
				lastServerMessage = os.clock()
				v9(v)
			end
		end

		local function waitForChildOrTeardown(arg, arg2)
			local v = arg:WaitForChild(arg2, 60)

			if not v then
				teardown(string.format("%s.%s not found", arg.Name, arg2))
			end

			return v
		end

		connectNetwork = function()
			local ReplicatedStorage = game:GetService("ReplicatedStorage")
			rigShared = waitForChildOrTeardown(ReplicatedStorage, "RigShared")
			waitForChildOrTeardown(rigShared, "RigCodec")
			waitForChildOrTeardown(rigShared, "RigSync")
			network = require(waitForChildOrTeardown(rigShared, "RigChannel"))
			rigSignals = waitForChildOrTeardown(ReplicatedStorage, "RigSignals")
			poseUpdated = waitForChildOrTeardown(rigSignals, "PoseUpdated")
			stateChanged = waitForChildOrTeardown(rigSignals, "StateChanged")
			stateChanged.OnClientEvent:Connect(onServerMessage)
			requestInit()
			local now = os.clock()
			local now2 = os.clock()

			while not (configReceived or os.clock() - now > 2) do
				task.wait(0.05)

				if not (configReceived or 1 > os.clock() - now2) then
					now2 = os.clock()
					requestInit()
				end
			end

			task.spawn(function()
				while not (configReceived or stopped) do
					task.wait(2.5)

					if not configReceived then
						requestInit()
					end
				end
			end)
		end

		flushWhenConfigured = function()
			task.spawn(function()
				while not configReceived do
					task.wait(0.2)
				end

				flushPendingReports()
			end)
		end

		reconnectWhenSilent = function()
			task.spawn(function()
				while true do
					task.wait(5)

					if os.clock() - lastServerMessage >= 50 then
						requestInit()
					end
				end
			end)
		end
	end

	local getDeviceClass, trackFps, startHeartbeat, watchCriticalInstances

	do
		local function computeChallengeResponse(arg)
			return tostring(bit32.bxor(tonumber(arg) or 0, 99405397) * 13 + 37)
		end

		local function computeTierSignature(arg)
			return tostring(bit32.bxor(tonumber(arg) or 0, 1347571551) * 31 + 101)
		end

		getDeviceClass = function()
			local n13 = 1

			pcall(function()
				if not game:GetService("GuiService"):IsTenFootInterface() then
					local UserInputService = game:GetService("UserInputService")

					if not UserInputService.VREnabled then
						if UserInputService.TouchEnabled and not UserInputService.MouseEnabled then
							local currentCamera = workspace.CurrentCamera
							local viewportSize = currentCamera and currentCamera.ViewportSize
							local n14

							if not viewportSize or not (math.min(viewportSize.X, viewportSize.Y) >= 600) then
								n14 = 2
							else
								n14 = 3
							end

							n13 = n14
						end
					else
						n13 = 5
					end

					return
				end

				n13 = 4
			end)

			return n13
		end

		trackFps = function()
			pcall(function()
				local n13 = 0
				local n14 = 0

				game:GetService("RunService").RenderStepped:Connect(function(deltaTime)
					n13 = n13 + 1
					n14 = n14 + (tonumber(deltaTime) or 0)

					if n14 >= 1 then
						local math_floor_ret = math.floor((n13 / n14) + 0.5)
						currentFps = math.clamp(math_floor_ret, 1, 240)
						n13 = 0
						n14 = 0
					end
				end)
			end)
		end

		local function makeRemoteSpyTrap()
			return setmetatable({}, {
				__tostring = function()
					report("[Sys] SimpleSpy Remote Argument Formatter Intercepted via __tostring")
					return "TrapData"
				end,
				__index = function(arg, arg2)
					if arg2 == "Name" or arg2 == "ClassName" or arg2 == "Parent" then
						report("[Sys] SimpleSpy Remote Argument Formatter Intercepted via __index:" .. tostring(arg2))
					end

					return nil
				end,
			})
		end

		local heartbeatStep = 0
		local deviceClassSends = 0
		local lastFpsReport = 0
		local lastFpsSent = -1

		local function addTelemetry(arg, arg2)
			if not (deviceClassSends >= 3) then
				deviceClassSends += 1
				arg.dc = deviceClass
			end

			local n17 = arg2 - lastFpsReport

			if n17 >= 12 or not (6 > n17) and math.abs(currentFps - lastFpsSent) >= 5 then
				lastFpsReport = arg2
				lastFpsSent = currentFps
				arg.cf = currentFps
			end
		end

		local heartbeatBusy = false
		local lastHeartbeat = 0

		local function sendHeartbeat()
			local now = os.clock()
			if not configReceived or heartbeatBusy or not (now - lastHeartbeat >= 0.5) then
				return
			end
			lastHeartbeat = now
			heartbeatBusy = true

			pcall(function()
				heartbeatStep += 1

				local tbl5 = {
					op = config.Opcodes.Heartbeat,
					Step = heartbeatStep,
					StepSig = bit32.bxor(heartbeatStep, 520522) * 13,
					ServerTimeToken = bit32.bxor(math.floor(workspace:GetServerTimeNow()), 99405397) * 31 + 17,
					ChallengeResponse = computeChallengeResponse(challenge),
					TierSignature = computeTierSignature(challenge),
					_sKey = sessionToken,
					TrapPayload = makeRemoteSpyTrap(),
				}

				addTelemetry(tbl5, now)

				if flaggedDetail then
					tbl5.Flagged = true
					tbl5.Details = flaggedDetail
				end

				network:FireServer(poseUpdated, tbl5)
			end)

			heartbeatBusy = false
		end

		startHeartbeat = function()
			task.spawn(function()
				sendHeartbeat()

				while true do
					task.wait(2)
					sendHeartbeat()
				end
			end)

			pcall(function()
				local UserInputService = game:GetService("UserInputService")

				local function fn36(arg)
					windowFocused = arg
				end

				UserInputService.WindowFocused:Connect(function()
					fn36(true)
				end)

				UserInputService.WindowFocusReleased:Connect(function()
					fn36(false)
				end)
			end)
		end

		watchCriticalInstances = function()
			local function fn36()
				local ok = game:IsLoaded() and pcall(function()
					return game:GetService("RunService"):IsRunning()
				end)

				return ok
			end

			local function fn37(arg, arg2)
				if arg then
					pcall(function()
						arg.Destroying:Connect(function()
							if not leaving and fn36() then
								report(string.format("[Sys] Critical instance destroyed: %s", arg2))
							end
						end)
					end)

					pcall(function()
						arg.AncestryChanged:Connect(function(child, parent)
							if not parent and fn36() then
								report(string.format("[Sys] Critical instance parent removed: %s", arg2))
							end
						end)
					end)

					return
				end
			end

			fn37(rigSignals, rigSignals.Name)
			fn37(poseUpdated, "PoseUpdated")
			fn37(stateChanged, "StateChanged")
			fn37(rigShared, rigShared.Name)

			pcall(function()
				fn37(rigShared:FindFirstChild("RigSync"), "RigSync")
			end)

			task.spawn(function()
				while true do
					task.wait(2)

					pcall(function()
						if rigSignals.Parent ~= game:GetService("ReplicatedStorage") then
							report("[Sys] Network remotes parent integrity mismatch")
						end

						if poseUpdated.Parent ~= rigSignals then
							report("[Sys] HeartbeatRemote (ZH) parent integrity mismatch")
						end

						if stateChanged.Parent ~= rigSignals then
							report("[Sys] ActionRemote (ZA) parent integrity mismatch")
						end
					end)
				end
			end)
		end
	end

	local watchClosureIntegrity, watchMetamethodHooks, watchNativeHooks, watchExplorerTiming, watchDexReferences

	do
		local function isNativeSource(arg, arg2)
			return arg == "[C]" and not (arg2 and arg2 > 0)
		end

		watchClosureIntegrity = function()
			local function fn37()
				local ok, result, result2 = pcall(debug.info, setmetatable, "sl")

				if ok then
					if result == "[C]" then
						if result2 and not (0 >= result2) then
							report("0x3002")
						end
					else
						report("0x3001")
					end

					return
				end
			end

			local function fn38()
				local str4 = "KeepAlive_" .. tostring(math.random(100000, 999999))
				local tbl5 = { secret = str4, created = tick(), data = { 1, 2, 3 } }
				local tbl6 = { tbl5 }
				local obj = setmetatable({ tbl5 }, { __mode = "v" })
				task.wait(0.8)

				if tbl6[1].secret == str4 and obj[1] == nil then
					report("0x3003")
				end
			end

			local function fn39()
				local tbl5 = { id = "AnchorKey" }
				local tbl6 = { id = "AnchorVal" }
				local tbl7 = { tbl5, tbl6 }
				local obj = setmetatable({ [tbl5] = tbl6 }, { __mode = "kv" })
				task.wait(0.8)

				if obj[tbl5] == nil then
					report("0x3004")
				end
			end

			task.spawn(function()
				task.wait(2.5)

				while true do
					if isCheckEnabled("ClosureIntegrity") then
						fn37()
					end

					task.wait(5)
					if not isCheckEnabled("WeakTableGuard") then
						continue
					end
					fn38()
					fn39()
				end
			end)
		end

		local exploitDebugFunctions = {
			"getupvalue",
			"getupvalues",
			"setupvalue",
			"getconstants",
			"getconstant",
			"setconstant",
			"getprotos",
			"getproto",
			"setproto",
			"getstack",
			"setstack",
			"getmetatable",
			"setmetatable",
			"getinfo",
			"getregistry",
			"getlocal",
			"setlocal",
		}

		local executorGlobals = {
			"hookmetamethod",
			"hookfunction",
			"getrawmetatable",
			"setreadonly",
			"make_writeable",
			"isreadonly",
			"checkcaller",
			"getgenv",
			"getrenv",
			"newcclosure",
			"isexecutorclosure",
			"clonefunction",
		}

		watchMetamethodHooks = function()
			local tbl7 = {
				{
					name = "__index",
					code = "0x2004",
					misuse = function()
						return game.______
					end,
				},
				{
					name = "__newindex",
					code = "0x2005",
					misuse = function()
						game.______ = 1
					end,
				},
				{
					name = "__namecall",
					code = "0x2006",
					misuse = function()
						game:______()
					end,
				},
			}

			local function fn37(arg, arg2)
				local v

				if not (type(getgenv) == "function") then
					v = nil
				else
					v = getgenv()[arg]
				end

				if not v and type(getrenv) == "function" then
					v = getrenv()[arg]
				end

				return v or arg2
			end

			local function fn38()
				local getrawmetatable_ = fn37("getrawmetatable", getrawmetatable) or debug.getmetatable
				if type(getrawmetatable_) ~= "function" then
					return nil
				end
				local ok, result = pcall(getrawmetatable_, game)
				local v

				if not ok or type(result) ~= "table" then
					v = nil
				else
					v = result
				end

				return v
			end

			local function fn39()
				local v = fn38()

				for _, v8 in tbl7 do
					v8.original = v and rawget(v, v8.name)

					xpcall(v8.misuse, function()
						v8.thrower = debug.info(2, "f")
					end)
				end
			end

			local function fn40()
				if type(debug) == "table" then
					for _, v in exploitDebugFunctions do
						if rawget(debug, v) == nil then
							continue
						end
						report("0x3010")
						return
					end

					return
				end
			end

			local function fn41(arg)
				local env = getfenv(arg)

				if type(env) == "table" then
					for _, v in executorGlobals do
						if rawget(env, v) == nil then
							continue
						end
						report(string.format("[Engine] Executor Symbol Leak in Function Environment (%s): %s", tostring(arg), v))
						return
					end

					return
				end
			end

			local function fn42()
				local v = fn38()

				if v then
					local isreadonly_ = fn37("isreadonly", isreadonly)

					if type(isreadonly_) == "function" then
						local ok, result = pcall(isreadonly_, v)

						if ok and result == false then
							report("0x2003")
						end
					end

					for _, v8 in tbl7 do
						local value = rawget(v, v8.name)

						if v8.original and value and value ~= v8.original then
							report(v8.code)
						end
					end

					local isexecutorclosure_ = isexecutorclosure

					if type(getgenv) == "function" then
						local genv = getgenv()
						isexecutorclosure_ = genv.isexecutorclosure or genv.checkclosure or genv.isourclosure or isexecutorclosure_
					end

					if type(isexecutorclosure_) ~= "function" then
						return
					end

					for _, v8 in tbl7 do
						local value = rawget(v, v8.name)

						if value then
							local ok, result = pcall(isexecutorclosure_, value)

							if ok and result then
								report(v8.code)
							end
						end
					end

					return
				end
			end

			local function fn43(arg)
				local v, v8 = callNoYield(arg)
				return not v and v8 == YIELDED
			end

			local function fn44()
				if not fn43(function()
					return game.Name
				end) then
					if not fn43(function()
						return game:FindFirstChild("")
					end) then
						for _, v in tbl7 do
							xpcall(v.misuse, function()
								local v8 = debug.info(2, "f")

								if v.thrower and v8 ~= v.thrower then
									report(v.code)
								end

								local ok, result, result2 = pcall(debug.info, v8, "sl")

								if ok and not isNativeSource(result, result2) then
									report(v.code)
								end
							end)
							task.wait()
						end

						if pcall(function()
							game:_core_integrity_ping_()
						end) then
							report("0x2006")
						end

						return
					end

					report("0x2006")
					return
				end

				report("0x2004")
			end

			local function fn45(arg)
				local str4 = "rbxasset://textures/ui/GuiImagePlaceholder.png"
				local flag6 = false

				pcall(function()
					arg:PreloadAsync({ str4 }, function(arg2)
						if arg2 == str4 then
							flag6 = true
						end
					end)
				end)

				task.wait(0.8)

				if not flag6 then
					report("0x1002")
				end
			end

			task.spawn(function()
				task.wait(2)
				local ContentProvider = game:GetService("ContentProvider")
				fn39()

				while true do
					task.wait(5)

					if isCheckEnabled("ClosureIntegrity") then
						fn40()

						for _, v in { print, warn, error, pcall, xpcall, task.wait, game.GetService } do
							pcall(fn41, v)
						end
					end

					if isCheckEnabled("MetamethodHook") then
						fn42()
						fn44()
					end

					if not isCheckEnabled("AntiPreloadTamper") then
						continue
					end
					fn45(ContentProvider)
				end
			end)
		end

		watchNativeHooks = function()
			local function fn37(arg, arg2)
				local str4 = string.format("[NativeHookGuard] %s | %s", arg, tostring(arg2))

				if debugMode then
					warn(str4)
				end

				report(str4)
			end

			local function fn38(hook, arg)
				local ok, result = pcall(arg)

				if not ok and result and not string.find(tostring(result), ":") then
					fn37("Hook:" .. hook, result)
				end
			end

			local function fn39()
				fn38("coroutine.status", function()
					coroutine.status("invalid")
				end)

				fn38("coroutine.wrap", function()
					coroutine.wrap(nil)
				end)

				fn38("Instance.new", function()
					Instance.new(nil)
				end)

				fn38("math.random", function()
					math.random(10, 1)
				end)

				fn38("getfenv", function()
					getfenv({})
				end)
			end

			local function fn40(arg)
				for _, v in { "PreloadAsync", "GetAssetFetchStatus" } do
					local ok, result = pcall(function()
						arg[v]()
					end)

					if not result or not string.find(tostring(result), "Expected ':' not '.'") then
						fn37("Hook:ContentProvider." .. v, result or "")
					end
				end
			end

			local function fn41()
				local ok = pcall(function()
					return ("a"):sub(1, 1) == "a"
				end)

				local ok2 = pcall(function()
					return ("a"):find("a", 1, true) == 1
				end)

				local v = nil

				for _, v8 in { "print", "getgenv", "identifyexecutor", "game", "workspace", "warn", "task", "table" } do
					v = v or ("test")[v8]
				end

				if not ok or not ok2 or v ~= nil then
					fn37("Metatable:StringHijack", v or "StringMethodsMissing")
				end
			end

			local function fn42(arg, arg2)
				local ok, result, result2 = pcall(debug.info, arg2, "sl")

				if ok and not isNativeSource(result, result2) then
					local tostring_ = tostring
					fn37(arg, string.format("Source=%s, Line=%s", tostring(result), tostring_(result2)))
				end
			end

			local function fn43(arg, arg2)
				local ok, result, result2 = pcall(function()
					local v = nil
					local v8 = nil

					arg2(function()
						local v9, v10 = debug.info(2, "sl")
						v = v9
						v8 = v10
					end)

					return v, v8
				end)

				if not ok or not isNativeSource(result, result2) then
					local v = fn37
					local v8 = arg
					local v9

					if not ok then
						v9 = nil
					else
						v9 = result
					end

					v(v8, v9 or "CStackOverflow")
				end
			end

			local function fn44()
				fn42("Stack:PcallHooked", pcall)
				fn42("Stack:XpcallHooked", xpcall)

				fn43("Stack:PcallHooked", function(arg)
					pcall(arg)
				end)

				fn43("Stack:XpcallHooked", function(arg)
					xpcall(arg, function() end)
				end)
			end

			local function fn45()
				local proxy = newproxy(true)

				getmetatable(proxy).__tostring = function()
					for i = 1, 20 do
						local ok, result = pcall(getfenv, i)
						if
							ok
							and result
							and result ~= getfenv()
							and (rawget(result, "nodes") or rawget(result, "InstanceList") or rawget(result, "cloneref"))
						then
							fn37("Explorer:DexCallstackLeak", "Level " .. i)
							break
						end
					end

					return "Node"
				end

				return proxy
			end

			task.spawn(function()
				task.wait(1.5)
				local ContentProvider = game:GetService("ContentProvider")
				local NativeHookGuards = getCheck("NativeHookGuards")
				local tbl7 = { setting = "CheckErrorSyntax", run = fn39 }

				local tbl8 = {
					{ setting = "CheckStackCaller", run = fn44 },
					{ setting = "CheckStringMetatable", run = fn41 },
					{
						setting = "CheckContentProviderSyntax",
						run = function()
							fn40(ContentProvider)
						end,
					},
					tbl7,
				}

				local v = fn45()

				for i = #tbl8, 1, -1 do
					if NativeHookGuards[tbl8[i].setting] ~= false then
						pcall(tbl8[i].run)
					end
				end

				while not stopped do
					task.wait(tonumber(NativeHookGuards.ScanInterval) or 3)

					for _, v8 in tbl8 do
						if NativeHookGuards[v8.setting] ~= false then
							pcall(v8.run)
							task.wait()
						end
					end

					if NativeHookGuards.CheckDexProxyTrap ~= false then
						pcall(function()
							tostring(v)
						end)
					end
				end
			end)
		end

		watchExplorerTiming = function()
			if not game:GetService("RunService"):IsStudio() then
				log("STARTED", "Explorer Timing Trap started! Watching 5 core services for property inspection hooks...")

				local function fn37(arg)
					local os_clock_ret = os.clock()
					for i = 1, 300 do
						arg.Archivable = not arg.Archivable
					end
					return (os.clock() - os_clock_ret) * 1000
				end

				task.spawn(function()
					local tbl7 = {}
					local ReplicatedFirst = game:GetService("ReplicatedFirst")
					local ReplicatedStorage = game:GetService("ReplicatedStorage")
					local Lighting = game:GetService("Lighting")
					local SoundService = game:GetService("SoundService")
					local workspace_ = workspace
					tbl7[1] = ReplicatedFirst
					tbl7[2] = ReplicatedStorage
					tbl7[3] = Lighting
					tbl7[4] = SoundService
					tbl7[5] = workspace_
					task.wait(2.5)
					local TimingExplorer = getCheck("TimingExplorer")
					local n12 = tonumber(TimingExplorer.MinFps) or 15
					local n13 = tonumber(TimingExplorer.ThresholdMs) or 18
					local n14 = tonumber(TimingExplorer.ConfirmationRounds) or 3
					local n15 = 0

					while not stopped do
						task.wait(10)

						if windowFocused == false or not (currentFps >= n12) then
							n15 = 0
						else
							local tbl8 = {}
							local name2 = nil
							local v = nil

							for _, v8 in tbl7 do
								task.wait(0.1)
								markCheckActive("TimingExplorer")
								local v9 = fn37(v8)
								table.insert(tbl8, string.format("%s: %.2fms", v8.Name, v9))

								if not (n13 >= v9) then
									name2 = v8.Name
									v = v9
									break
								end
							end

							if not name2 then
								n15 = 0
							else
								n15 += 1
								log(
									"EXPLORER",
									"Property Hook Anomaly (%d/%d) on %s: %.2f ms (Threshold: %.2f ms)",
									n15,
									n14,
									name2,
									v,
									n13
								)

								if not (n14 > n15) then
									log(
										"DETECTED",
										" [Explorer] Active Explorer Property Hook Anomaly confirmed on %s: %.2f ms (Threshold: %.2f ms)!",
										name2,
										v,
										n13
									)
									n15 = 0
									report("0x6002")
								end
							end

							if debugMode and math.random(1, 4) == 1 then
								log("EXPLORER", "Property Timings: %s (Max Allowed: %.2fms)", table.concat(tbl8, " | "), n13)
							end
						end
					end
				end)

				return
			end

			log("STARTED", "Explorer Timing Trap: Paused in Studio (Active in Live Roblox Player)")
		end

		watchDexReferences = function()
			local str4 = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"

			local function fn37()
				local str5 = "Rbx_"

				for i = 1, math.random(10, 16) do
					local n11 = math.random(1, #str4)
					str5 ..= str4:sub(n11, n11)
				end

				return str5
			end

			local function fn38(arg, parent)
				local RemoteEvent = Instance.new("RemoteEvent")
				RemoteEvent.Name = fn37()
				RemoteEvent.Parent = parent
				local RemoteEvent2 = Instance.new("RemoteEvent")
				arg.bait = RemoteEvent
				arg.hidden = RemoteEvent2
				task.wait(0.4)
				pcall(RemoteEvent.Destroy, RemoteEvent)
				pcall(RemoteEvent2.Destroy, RemoteEvent2)
			end

			local function fn39(arg)
				arg.lateTable = {}
				arg.lateProxy = newproxy()
				local RemoteEvent = Instance.new("RemoteEvent")
				pcall(RemoteEvent.Destroy, RemoteEvent)
				arg.lateInstance = RemoteEvent
			end

			local function fn40()
				task.wait(2.5)

				for i = 1, 32 do
					local tbl7 = { 1, 2, 3, 4, 5, "gc_pulse" }
				end

				task.wait(2.5)
			end

			local function fn41(arg)
				local flag6
				if (arg.hidden == nil) and ((arg.lateTable == nil) and (arg.lateProxy == nil)) then
					flag6 = arg.lateInstance == nil
				else
					flag6 = false
				end
				return flag6
			end

			task.spawn(function()
				local ReplicatedStorage = game:GetService("ReplicatedStorage")
				local DexV2 = getCheck("DexV2")
				local n11 = tonumber(DexV2.ScanInterval) or 4
				local n12 = tonumber(DexV2.ConfirmationRounds) or 2
				local n13 = 0

				while true do
					if stopped then
						return
					else
						task.wait(n11)
						if stopped then
							break
						end
						local obj = setmetatable({}, { __mode = "v" })
						fn38(obj, ReplicatedStorage)
						task.wait(0.2)
						if stopped then
							return
						end
						fn39(obj)
						fn40()
						if stopped then
							return
						end

						if fn41(obj) then
							if obj.bait ~= nil then
								fn39(obj)
								fn40()

								if not stopped and fn41(obj) then
									local bait = obj.bait

									if bait ~= nil then
										n13 += 1
										pcall(bait.Destroy, bait)

										if not (n12 > n13) then
											n13 = 0
											report("0x6001")
										end
									else
										n13 = 0
									end
								end
							else
								n13 = 0
							end
						end

						continue
					end
				end
			end)
		end
	end

	local watchCoreGui

	do
		local exploitGuis = {
			{ tool = "InfiniteYield", names = { "InfiniteYield", "Cmdbar", "CMDs", "PrefixBox" } },
			{ tool = "DeltaExec", names = { "DeltaExec", "LOADERLoadingScreen" } },
			{ tool = "VexExplorer", names = { "VexExplorer" } },
			{
				tool = "SimpleSpy",
				names = { "SimpleSpy2", "SimpleSpy3", "RemoteTemplate", "FunctionTemplate" },
			},
			{
				tool = "Rayfield",
				names = { "Rayfield", "Rayfield-Old", "KeyUI-Old", "SearchTitle-fsefsefesfsefesfesfThanks" },
			},
			{ tool = "Orion", names = { "Orion" } },
			{ tool = "Hydroxide", names = { "Hydroxide" } },
			{ tool = "TurtleSpy", names = { "TurtleSpyGUI" } },
			{ tool = "DexSpy", names = { "DexSpyGUI" } },
			{ tool = "RemoteSpy", names = { "RemoteSpy" } },
			{ tool = "DarkDexV5", names = { "Dex" } },
			{ tool = "Dex", names = { "ExplorerSelections" } },
			{ tool = "ScriptDumper", names = { "ScriptDumperGui" } },
			{
				tool = "CMD-X",
				names = {
					"HoldTab",
					"opxholder",
					"opxScrolling",
					"logsholding",
					"logsholding2",
					"cmdsholder",
					"ManageHolderEnter",
				},
			},
			{ tool = "RevizAdmin", names = { "CMDSFRAME" } },
			{
				tool = "FatesAdmin",
				names = { "GlobalChatLogs", "GlobalChatLogMessage", "HttpLogs" },
			},
			{ tool = "WindUI", names = { "WindUI" } },
			{ tool = "Obsidian", names = { "Obsidian" } },
			{
				tool = "Solaris",
				names = { "dosage's solaris gui", "cens6r's solaris gui", "notiHolder" },
			},
			{ tool = "RedzLib", names = { "redz library V4", "redz Library V5" } },
			{ tool = "Wizard", names = { "CoastifiedLibrary" } },
			{ tool = "Luna", names = { "Luna-Old", "Luna UI", "Luno" } },
			{ tool = "MacLib", names = { "MacLib", "MacUi" } },
			{ tool = "Venyx", names = { "Pages_Container" } },
			{ tool = "Sirius", names = { "Sirius", "SiriusESP" } },
			{ tool = "Atlas", names = { "Atlas" } },
			{ tool = "Comet", names = { "CometUI" } },
			{ tool = "Elerium", names = { "imgui" } },
			{ tool = "MaterialLua", names = { "MaterialLua" } },
			{ tool = "Zypher", names = { "Motherframe" } },
			{ tool = "TaliskoHub", names = { "TaliskoHubGUI" } },
			{ tool = "PendulumHub", names = { "Pendulum Hub" } },
		}

		local exploitGuiGroups = {
			{
				tool = "InfiniteYield",
				needed = 2,
				names = { "SettingsButton", "ReferenceButton", "LoadingModule" },
			},
			{ tool = "KavoUI", needed = 2, names = { "MainHeader", "tabFrames", "blurFrame" } },
			{
				tool = "DarkDexV5",
				needed = 2,
				names = { "ContentFrameR", "ContentFrameL", "WelcomeFrame" },
			},
			{
				tool = "Dex",
				needed = 3,
				names = { "MainMenu", "Intro", "OpenButton", "MainFrame", "AppsFrame" },
			},
			{ tool = "CMD-X", needed = 2, names = { "LoadingFrame", "ConfirmationFrame" } },
			{ tool = "MaterialLua", needed = 3, names = { "MainFrame", "TitleBar", "Hidden" } },
			{ tool = "Zypher", needed = 2, names = { "Upline", "Sidebar", "Categories" } },
			{
				tool = "Azure",
				needed = 2,
				names = { "window_toggle", "dropdown_lbl", "section_lbl" },
			},
			{ tool = "Bracket", needed = 2, names = { "outlinecore", "tabbar", "groupboxoutline" } },
			{
				tool = "Sirius",
				needed = 2,
				names = { "CustomScriptPrompt", "SecurityPrompt", "ModeratorDetectionPrompt" },
			},
			{ tool = "VapeV4", needed = 2, names = { "ScaledGui", "ClickGui", "HudGui" } },
			{
				tool = "VapeUILib",
				needed = 2,
				names = { "ui", "TabHold", "DragFrame", "TabFolder" },
			},
			{ tool = "OwlHub", needed = 2, names = { "topBarFrame", "tabsFrame", "BodyFrame" } },
		}

		local commonGuiNames = {
			SettingsButton = true,
			MainMenu = true,
			OpenButton = true,
			MainFrame = true,
			LoadingFrame = true,
			TitleBar = true,
			Sidebar = true,
			Categories = true,
			ui = true,
		}

		watchCoreGui = function()
			local CollectionService = nil
			local game_ = game
			local str4 = "CoreGui >> "
			local tbl8 = {}
			local flag6 = false

			local function fn37()
				return flag6 or stopped or leaving
			end

			local function fn38(arg)
				local ok, result = pcall(function()
					return game:GetService(arg)
				end)

				local v

				if not ok then
					v = nil
				else
					v = result
				end

				v = v or nil
				return v
			end

			local function fn39(arg)
				markCheckActive("InternalDetection")

				local ok, result = pcall(function()
					return CollectionService:CreateCollection(table.concat(arg, ", "), game_)
				end)

				local v

				if not ok then
					v = nil
				else
					v = result
				end

				v = v or nil
				return v
			end

			local function fn40()
				local CoreGui = fn38("CoreGui")

				if CoreGui then
					game_ = CoreGui
					local v = fn39({ "GuiBase2d#__zInit0" })

					if not v then
						game_ = game
					else
						pcall(v.Destroy, v)
						str4 = ""
					end

					return
				end
			end

			local function fn41()
				for _, v in tbl8 do
					pcall(v.Destroy, v)
				end

				table.clear(tbl8)
			end

			local function fn42(arg)
				if not fn37() then
					flag6 = true
					fn41()
					report("0x1025 [CS] " .. arg)
					return
				end
			end

			local function fn43(arg)
				local tbl9 = {}

				for _, v in arg do
					local tbl10 = {}

					for _, v8 in v.names do
						table.insert(tbl10, {
							selector = str4 .. "GuiBase2d#" .. v8 .. ", " .. str4 .. "Folder#" .. v8,
							common = commonGuiNames[v8] == true,
							seen = false,
						})
					end

					table.insert(tbl9, { name = v.tool, needed = v.needed, parts = tbl10, seenCount = 0 })
				end

				return tbl9
			end

			local function fn44(arg, arg2, arg3)
				local tbl9 = {}

				for i = arg2, arg3 do
					for _, v in arg[i].parts do
						if not (v.common or v.seen) then
							table.insert(tbl9, v.selector)
						end
					end
				end

				return tbl9
			end

			local function fn45(arg)
				if #arg == 0 or fn37() then
					return false
				end
				local flag7 = false
				local v = fn39(arg)

				if v then
					v.OnAdded = function()
						flag7 = true
					end

					task.wait(0.05)
					pcall(v.Destroy, v)
					task.wait()
				end

				return flag7
			end

			local function fn46(arg)
				local tbl9 = {}
				local fn47

				fn47 = function(arg2, arg3)
					if fn45(fn44(arg, arg2, arg3)) then
						if arg2 ~= arg3 then
							local n13 = math.floor((arg2 + arg3) / 2)
							fn47(arg2, n13)
							fn47(n13 + 1, arg3)
							return
						end

						table.insert(tbl9, arg[arg2])
						return
					end
				end

				fn47(1, #arg)
				return tbl9
			end

			local function fn47()
				local v = fn43(exploitGuis)
				local flag7 = false
				local v8 = fn39(fn44(v, 1, #v))

				if v8 then
					table.insert(tbl8, v8)

					v8.OnAdded = function()
						if flag7 or fn37() then
							return
						end
						flag7 = true

						task.spawn(function()
							local v9 = fn46(v)[1]
							local v10 = fn42
							local name2

							if not v9 then
								name2 = nil
							else
								name2 = v9.name
							end

							v10(name2 or "CoreGui Exploit Interface")
							flag7 = false
						end)
					end

					return
				end
			end

			local function fn48()
				local v = fn43(exploitGuiGroups)
				local v8 = nil
				local flag7 = false
				local n17 = 0

				local function fn49()
					if v8 then
						local v9 = v8
						v8 = nil
						local v10 = table.find(tbl8, v9)

						if v10 then
							table.remove(tbl8, v10)
						end

						pcall(v9.Destroy, v9)
						return
					end
				end

				local function fn50()
					task.wait(0.15)
					local flag8 = false

					for _, v9 in fn46(v) do
						for _, v10 in v9.parts do
							if not v10.seen and fn45({ v10.selector }) then
								v10.seen = true
								v9.seenCount = v9.seenCount + 1
								flag8 = true
							end
						end

						if v9.needed > v9.seenCount then
							continue
						end
						fn49()
						fn42(v9.name)
						return nil
					end

					fn49()
					if fn37() or #fn44(v, 1, #v) == 0 then
						return nil
					end

					if not flag8 then
						n17 += 1
						if not (n17 >= 5) then
							return math.min(60, 10 * n17)
						end
						return nil
					end

					n17 = 0
					return 2
				end

				local fn51

				fn51 = function()
					local v9 = fn44(v, 1, #v)
					if #v9 == 0 or fn37() then
						return
					end
					v8 = fn39(v9)

					if v8 then
						table.insert(tbl8, v8)

						v8.OnAdded = function()
							if flag7 or fn37() then
								return
							end
							flag7 = true

							task.spawn(function()
								local v10 = fn50()

								if v10 then
									task.wait(v10)
									fn51()
								end

								flag7 = false
							end)
						end

						return
					end
				end

				fn51()
			end

			task.spawn(function()
				while not configReceived do
					task.wait(0.2)
				end

				task.wait(0.1)
				if stopped or leaving then
					return
				end

				if isCheckEnabled("InternalDetection") then
					CollectionService = fn38("CollectionService")
					if not CollectionService then
						return
					end
					fn40()
					local v = log
					local str5 = "System"
					local str6 = "InternalDetection searches in %s."
					local str7

					if str4 ~= "" then
						str7 = "the whole game"
					else
						str7 = "CoreGui"
					end

					v(str5, str6, str7)
					fn47()
					task.wait()
					if stopped or leaving then
						fn41()
						return
					end
					fn48()
					markCheckStarted("InternalDetection")
					return
				end
			end)
		end
	end

	local watchStudioServices

	local studioServices = {
		"FileManagerService",
		"UGCValidationService",
		"StudioData",
		"PluginDebugService",
		"StudioService",
		"ReflectionService",
		"RobloxPluginGuiService",
		"CSGDictionaryService",
		"NonReplicatedCSGDictionaryService",
		"DebuggerManager",
	}

	watchStudioServices = function()
		local function fn38(arg)
			local ok, result = pcall(game.FindService, game, arg)

			local ok2 = arg == "FileManagerService" and pcall(function()
				return game[arg]
			end)

			local flag6 = ok and result ~= nil or ok2
			return flag6
		end

		task.spawn(function()
			if game:GetService("RunService"):IsStudio() then
				return
			end

			while not configReceived do
				task.wait(0.2)
			end

			if not isCheckEnabled("SaveInstance") then
				return
			end
			markCheckStarted("SaveInstance")

			while true do
				if stopped then
					return
				else
					task.wait(2)

					for k, v in studioServices do
						if not fn38(v) then
							continue
						end
						local str4 = "0x125603:" .. k
						log("Detection", str4)
						report(str4)
						return
					end
				end
			end
		end)
	end

	local function watchStackDepth()
		local n = 50
		local n7 = 250
		local folder = Instance.new("Folder")
		local n8 = 0
		local v = nil
		local n9 = 1
		local v8 = nil

		local function fn39()
			n8 = n8 + 1
			v8()
		end

		local v9 = nil

		local function fn40()
			n8 = n8 + 1
			v9()
		end

		local v10 = nil

		local function fn41()
			n8 = n8 + 1

			if n8 >= n9 then
				folder.Name = ""
			end

			v10()
		end

		local v11 = nil

		local function fn42()
			n8 = n8 + 1

			if n8 >= n9 then
				game:FindFirstChild("")
			end

			v11()
		end

		local function fn43(arg)
			n8 = 0
			pcall(arg)
			return n8
		end

		local function fn44(arg)
			if v >= 200 then
				return math.abs(arg - v) > n
			end
			return false
		end

		task.spawn(function()
			task.wait(5.5)
			local n13 = tonumber(getCheck("DeepStackGuard").ScanInterval) or 15
			local n14 = 0

			while not stopped do
				if not v then
					v = fn43(fn39)
					n9 = math.max(1, v - n7)
					task.wait(0.25)
				end

				task.wait(0.25)
				markCheckActive("DeepStackGuard")
				local str4

				if n14 % 3 ~= 0 then
					if n14 % 3 ~= 1 then
						str4 = fn44(fn43(fn42)) and "0x2009"
					else
						str4 = fn44(fn43(fn41)) and "0x2008"
					end
				else
					str4 = fn44(fn43(fn40)) and "0x2007"
				end

				n14 += 1

				if str4 then
					log("Detection", str4)
					report(str4)
				end

				task.wait(n13)
			end

			pcall(folder.Destroy, folder)
		end)
	end

	local startRenderSyncWatch

	do
		local syncHostNames = {
			"CameraInputHost",
			"CharacterAudioHost",
			"GamepadCursorHost",
			"TouchInputHost",
			"AvatarRigSync",
			"ControlInputHost",
			"TopbarInsetHost",
			"SpatialAudioHost",
			"BubbleLayoutHost",
			"ViewportSyncHost",
			"ProximityUiHost",
			"InputActionHost",
		}

		local syncChildNames = {
			gui = "_RenderHost",
			actor = "RenderSync",
			script = "BaseCharacterController",
			event = "_Sync",
		}

		local function fnv1a(arg)
			local n15 = 2166136261

			for i = 1, #arg do
				local v = bit32.bxor(n15, string.byte(arg, i))
				local band = bit32.band
				n15 =
					bit32.band(bit32.band(v, 65535) * 16777619 + bit32.lshift(band(bit32.rshift(v, 16) * 16777619, 65535), 16), 4294967295)
			end

			return bit32.bxor(n15, bit32.rshift(n15, 16))
		end

		local function getSyncKeys()
			local str4 = tostring(game.PlaceId) .. "|" .. tostring(game.JobId or "")
			local n15 = #syncHostNames
			return syncHostNames[fnv1a(str4 .. "|a") % n15 + 1], string.format("RbxCore_%08x", fnv1a(str4 .. "|k"))
		end

		local function getSharedState(arg)
			local ok, result = pcall(function()
				local SharedTableRegistry = game:GetService("SharedTableRegistry")
				local sharedTable = SharedTableRegistry:GetSharedTable(arg)

				if SharedTable.size(sharedTable) == 0 then
					sharedTable = SharedTable.new({ init = 1, e = 1, d = 1, sig = 0, code = "" })
					SharedTableRegistry:SetSharedTable(arg, sharedTable)
				end

				return sharedTable
			end)

			local v

			if not ok then
				v = nil
			else
				v = result
			end

			return v
		end

		local function findActors(arg)
			local tbl8 = {}

			local function fn44(arg2)
				if arg2 then
					for _, v in arg2:GetDescendants() do
						if v:IsA("Actor") then
							table.insert(tbl8, v)
						end
					end

					return
				end
			end

			fn44(arg:FindFirstChild("PlayerScripts"))
			fn44(arg:FindFirstChild("PlayerGui"))
			fn44(game:GetService("ReplicatedFirst"))
			return tbl8
		end

		local function watchDecoyActor(arg, arg2, arg3)
			arg.AncestryChanged:Connect(function(child, parent)
				if not parent or not arg:IsDescendantOf(game) then
					arg3("Host removed")
				end
			end)

			arg.Destroying:Connect(function()
				arg3("Host destroyed")
			end)

			arg2.AncestryChanged:Connect(function(child, parent)
				if parent ~= arg or not arg2:IsDescendantOf(game) then
					arg3("Actor moved/removed")
				end
			end)

			arg2.Destroying:Connect(function()
				arg3("Actor destroyed")
			end)

			arg2.ChildRemoved:Connect(function(child)
				if child.Name == syncChildNames.script or child.Name == syncChildNames.event then
					arg3("Actor child removed: " .. child.Name)
				end
			end)

			arg2.ChildAdded:Connect(function(child)
				arg3("Actor child injected: " .. child.Name)
			end)

			for _, v in { "Z_Enabled", "Z_Deterrent", "Z_Action" } do
				arg2:GetAttributeChangedSignal(v):Connect(function()
					arg3("Attr modified: " .. v)
				end)
			end

			local v = arg2:FindFirstChild(syncChildNames.script)

			if v and v:IsA("LocalScript") then
				v:GetPropertyChangedSignal("Enabled"):Connect(function()
					if not v.Enabled then
						arg3("Script disabled")
					end
				end)

				v.Destroying:Connect(function()
					arg3("Script destroyed")
				end)
			end

			local v8 = arg2:FindFirstChild(syncChildNames.event)

			if v8 and v8:IsA("BindableEvent") then
				v8.Event:Connect(function()
					arg3("Bridge fired")
				end)
			end
		end

		local function watchRenderSync(arg)
			local v, v8 = getSyncKeys()
			local v9 = getSharedState(v8)
			local flag6 = false
			local flag7 = false
			local flag8 = false
			local flag9 = false
			local obj = setmetatable({}, { __mode = "k" })
			local obj2 = setmetatable({}, { __mode = "k" })

			local function fn46(arg2)
				if flag8 or stopped or leaving or not isCheckEnabled("RenderSync") or not arg.Parent then
					return
				end
				flag8 = true
				report("0x3032 [Tamper] RenderSync " .. arg2)
			end

			local function fn47(arg2)
				if flag9 or stopped or leaving or arg.Parent ~= playersService then
					return
				end
				flag9 = true
				report("0x4021 [Decoy] " .. arg2)
			end

			local function fn48(arg2)
				flag6 = true

				if not obj[arg2] then
					obj[arg2] = true

					arg2.AncestryChanged:Connect(function(child, parent)
						if not parent or not arg2:IsDescendantOf(game) then
							fn46("Actor removed")
						end
					end)

					arg2.Destroying:Connect(function()
						fn46("Actor destroyed")
					end)

					arg2.ChildRemoved:Connect(function(child)
						if child:IsA("LocalScript") then
							fn46("script removed")
						end
					end)

					arg2:GetAttributeChangedSignal("SyncActive"):Connect(function()
						if not flag7 and arg2:GetAttribute("SyncActive") == false then
							fn46("disabled")
						end
					end)

					for _, v10 in arg2:GetChildren() do
						if v10:IsA("LocalScript") then
							v10:GetPropertyChangedSignal("Enabled"):Connect(function()
								if not v10.Enabled then
									fn46("script disabled")
								end
							end)

							v10.Destroying:Connect(function()
								fn46("script destroyed")
							end)
						end
					end

					return
				end
			end

			local function fn49(arg2)
				if not flag6 or not arg2:IsA("ScreenGui") or obj2[arg2] then
					return
				end
				obj2[arg2] = true

				task.spawn(function()
					local v10 = arg2:WaitForChild(syncChildNames.actor, 10)

					if
						v10
						and v10:IsA("Actor")
						and v10:WaitForChild(syncChildNames.script, 10)
						and v10:WaitForChild(syncChildNames.event, 10)
					then
						watchDecoyActor(arg2, v10, fn47)
					end
				end)
			end

			local function fn50()
				local RenderSync = isCheckEnabled("RenderSync")
				local flag10 = getCheck("RenderSync").ConsoleMessage ~= false and not debugMode

				if v9 then
					pcall(function()
						local e

						if not RenderSync then
							e = 0
						else
							e = 1
						end

						v9.e = e
						local d

						if not flag10 then
							d = 0
						else
							d = 1
						end

						v9.d = d
						v9.init = 1
					end)
				end

				flag7 = true

				for _, v10 in findActors(arg) do
					if v10.Name == v then
						fn48(v10)

						pcall(function()
							v10:SetAttribute("SyncActive", RenderSync)
							v10:SetAttribute("StrictMode", flag10)
						end)
					end
				end

				flag7 = false
				local playerGui = arg:FindFirstChild("PlayerGui")
				local v10

				if not playerGui then
					v10 = nil
				else
					v10 = playerGui:FindFirstChild(syncChildNames.gui)
				end

				if v10 then
					fn49(v10)
				end
			end

			onConfigApplied = fn50

			local function fn51(child)
				if child:IsA("Actor") and child.Name == v or child:IsA("ScreenGui") and child.Name == syncChildNames.gui then
					fn50()
				end
			end

			for _, v10 in { "PlayerScripts", "PlayerGui" } do
				local v11 = arg:FindFirstChild(v10)

				if v11 then
					v11.ChildAdded:Connect(fn51)
				end
			end

			markCheckStarted("RenderSync")
			markCheckStarted("Honeypot")
			local n21 = os.clock() + 15

			while #findActors(arg) == 0 and not (os.clock() >= n21) do
				task.wait(0.25)
			end

			fn50()

			if v9 then
				local result

				while true do
					if flag8 or stopped or leaving then
						return
					else
						task.wait(0.5)
						local ok, result2

						ok, result2, result = pcall(function()
							return v9.sig, v9.code
						end)

						if not ok or result2 ~= 1 then
							continue
						end

						pcall(function()
							v9.sig = 0
						end)

						if not isCheckEnabled("RenderSync") then
							continue
						end
						break
					end
				end

				report(tostring(result or "0x3032"))
				return
			end
		end

		startRenderSyncWatch = function()
			task.spawn(function()
				local localPlayer = playersService.LocalPlayer

				if localPlayer then
					watchRenderSync(localPlayer)
				end
			end)
		end
	end

	local n9, n10, reversedBytes

	reversedBytes = function(arg)
		local v = table.create(#arg)

		for i = #arg, 1, -1 do
			local insert = table.insert
			local v8 = string.byte(arg, i)
			insert(v, v8)
		end

		return v
	end

	local commonFunctionGroups = {}

	do
		local tbl7 = {
			reversedBytes("dohtemllacemanteg"),
			reversedBytes("dohtemllacemantes"),
			reversedBytes("tpircsgnillacteg"),
			reversedBytes("hsahtpircsteg"),
		}

		local tbl8 = {
			reversedBytes("vnemteg"),
			reversedBytes("langiserif"),
			reversedBytes("langisetacilper"),
			reversedBytes("etacilperlangisnac"),
		}

		local tbl9 = {
			reversedBytes("elbatpircstes"),
			reversedBytes("elbatpircssi"),
			reversedBytes("draobpilctes"),
			reversedBytes("erusolccwensi"),
		}

		local tbl10 = {
			reversedBytes("ytitnediteg"),
			reversedBytes("ytitnedites"),
			reversedBytes("tropeletnoeueuq"),
			reversedBytes("tropeletnoeueuqraelc"),
		}

		local tbl11 = {
			reversedBytes("tropelet_no_eueuq"),
			reversedBytes("eueuq_tropelet_raelc"),
			reversedBytes("ylnodaerekam"),
			reversedBytes("eueuqtropeletraelc"),
		}

		local tbl12 = {
			reversedBytes("etaercelosnocr"),
			reversedBytes("emanelosnocr"),
			reversedBytes("draobpilcot"),
			reversedBytes("renwokrowtensi"),
		}

		local tbl13 = {
			reversedBytes("pacspftes"),
			reversedBytes("rotca_no_nur"),
			reversedBytes("ytreporprednertes"),
			reversedBytes("srotca_teg"),
		}

		commonFunctionGroups[1] = tbl7
		commonFunctionGroups[2] = tbl8
		commonFunctionGroups[3] = tbl9
		commonFunctionGroups[4] = tbl10
		commonFunctionGroups[5] = tbl11
		commonFunctionGroups[6] = tbl12
		commonFunctionGroups[7] = tbl13
	end

	local injectionSignatures = {}
	local realSignature = { name = "Real", code = "Real Injection" }

	do
		local groups = {}

		local tbl9 = {
			reversedBytes("eueuqptraelc"),
			reversedBytes("eueuq_pt_raelc"),
			reversedBytes("noitcnufruoted"),
			reversedBytes("rettimsnarthcuoterif"),
		}

		local tbl10 = {
			reversedBytes("rettamroFrelipmoceD"),
			reversedBytes("snoitpOrelipmoceD"),
			reversedBytes("epyTnoitatoRemarFC"),
			reversedBytes("cimanyDeniL"),
		}

		local tbl11 = { reversedBytes("D2tnioP"), reversedBytes("D3tnioP"), reversedBytes("ecnatsnItnioP"), reversedBytes("esuoMtnioP") }

		local tbl12 = {
			reversedBytes("tesffOtnioP"),
			reversedBytes("etats_morf_rotca_teg"),
			reversedBytes("daerht_morf_rotca_teg"),
			reversedBytes("noisrev_rotucexe_teg"),
		}

		local tbl13 = {
			reversedBytes("stcejbo_cg_teg"),
			reversedBytes("cnysAteGpttH"),
			reversedBytes("cnysAtsoPpttH"),
			reversedBytes("cnysaelifod"),
		}

		local tbl14 = {
			reversedBytes("noitcnuf_erapmoc"),
			reversedBytes("snoitcnuf_erapmoc"),
			reversedBytes("noitcnuferapmoc"),
			reversedBytes("snoitcnuferapmoc"),
		}

		groups[1] = tbl9
		groups[2] = tbl10
		groups[3] = tbl11
		groups[4] = tbl12
		groups[5] = tbl13
		groups[6] = tbl14
		realSignature.groups = groups
	end

	local madiumSignature = { name = "Madium", code = "Madium Injection" }

	do
		local groups = {}

		local tbl10 = {
			reversedBytes("langiSmuidaM"),
			reversedBytes("noitcennoCmuidaM"),
			reversedBytes("rehctaWyrotceriD"),
			reversedBytes("etaidemmIgniwarD"),
		}

		local tbl11 = {
			reversedBytes("eziseRoN_sgalFwodniWiuGmI"),
			reversedBytes("espalloCoN_sgalFwodniWiuGmI"),
			reversedBytes("ecruoSporDgarDnigeB"),
			reversedBytes("daolyaPporDgarDtpeccA"),
		}

		local tbl12 = {
			reversedBytes("retliFllA"),
			reversedBytes("retliFynA"),
			reversedBytes("retliFtnuoCgrA"),
			reversedBytes("retliFepyTatadresU"),
		}

		local tbl13 = {
			reversedBytes("retliFemaNecnatsnI"),
			reversedBytes("retliFepyTecnatsnI"),
			reversedBytes("retliFllacemaN"),
			reversedBytes("retliFrellaC"),
		}

		local tbl14 = {
			reversedBytes("llac_enilopmart"),
			reversedBytes("dekoohotorpsi"),
			reversedBytes("otorperotser"),
			reversedBytes("otorpkooh"),
		}

		local tbl15 = {
			reversedBytes("noitcennoctpircsemagsi"),
			reversedBytes("noitcennocgnitiawsi"),
			reversedBytes("langiserifc"),
			reversedBytes("ehcacecnatsniteg"),
		}

		groups[1] = tbl10
		groups[2] = tbl11
		groups[3] = tbl12
		groups[4] = tbl13
		groups[5] = tbl14
		groups[6] = tbl15
		madiumSignature.groups = groups
	end

	local volcanoSignature = { name = "Volcano", code = "Volcano Injection" }

	do
		local groups = {}

		local tbl11 = {
			reversedBytes("onacloVsI"),
			reversedBytes("dedaoL_onacloV"),
			reversedBytes("noitcnufonaclovsi"),
			reversedBytes("rotucexetahw"),
		}

		local tbl12 = {
			reversedBytes("elbaytreporptes"),
			reversedBytes("daerhtnwosi"),
			reversedBytes("elbaetacilperlangissi"),
			reversedBytes("tessamotsucnys"),
		}

		local tbl13 = { reversedBytes("xdidnifg"), reversedBytes("tsixelif"), reversedBytes("tsixeredlof"), reversedBytes("vneftegd") }

		local tbl14 = {
			reversedBytes("tpircseueuqdda"),
			reversedBytes("tpircstropeletdda"),
			reversedBytes("tpircseueuqraelc"),
			reversedBytes("tpircstropeletraelc"),
		}

		groups[1] = tbl11
		groups[2] = tbl12
		groups[3] = tbl13
		groups[4] = tbl14
		volcanoSignature.groups = groups
	end

	local velocitySignature = { name = "Velocity", code = "Velocity Injection" }

	do
		local groups = {}

		local tbl12 = {
			reversedBytes("tuoyal_langis_ecrofeturb"),
			reversedBytes("diepytytreporpteg"),
			reversedBytes("tsiletihwlangisteg"),
			reversedBytes("erusolccmotsucsi"),
		}

		local tbl13 = {
			reversedBytes("daerhtrotcateg"),
			reversedBytes("sdaerhtrotcateg"),
			reversedBytes("sdaerht_rotca_teg"),
			reversedBytes("daerht_no_nur"),
		}

		local tbl14 = {
			reversedBytes("daerhtnonur"),
			reversedBytes("langisrefed"),
			reversedBytes("tsildeppetsrednerteg"),
			reversedBytes("kcatsllacteg"),
		}

		local tbl15 = {
			reversedBytes("reniatnoclabolg"),
			reversedBytes("noitcnufecalper"),
			reversedBytes("erusolclwen"),
			reversedBytes("lellarapni"),
		}

		groups[1] = tbl12
		groups[2] = tbl13
		groups[3] = tbl14
		groups[4] = tbl15
		velocitySignature.groups = groups
	end

	local potassiumSignature = { name = "Potassium", code = "Potassium Injection" }

	do
		local groups = {}

		local tbl13 = {
			reversedBytes("dedaol_muissatop"),
			reversedBytes("erusolc_muissatop_si"),
			reversedBytes("vne_muissatop"),
			reversedBytes("vnEmuissatoP"),
		}

		local tbl14 = {
			reversedBytes("vne_muissatop_teg"),
			reversedBytes("noisrev_muissatop"),
			reversedBytes("lanretnImuissatoP"),
			reversedBytes("egdirb_muissatop"),
		}

		local tbl15 = {
			reversedBytes("rotucexEmuissatoP"),
			reversedBytes("erusolc_p_si"),
			reversedBytes("tini_muissatop"),
			reversedBytes("eroCmuissatoP"),
		}

		groups[1] = tbl13
		groups[2] = tbl14
		groups[3] = tbl15
		potassiumSignature.groups = groups
	end

	local waveSignature = { name = "Wave", code = "Wave Injection" }

	do
		local groups = {}

		local tbl14 = {
			reversedBytes("dedaol_evaw"),
			reversedBytes("rotucexEevaW"),
			reversedBytes("lanretnIevaW"),
			reversedBytes("vne_evaw"),
		}

		local tbl15 = { reversedBytes("vnEevaW"), reversedBytes("vne_evaw_teg"), reversedBytes("egdirBevaW"), reversedBytes("tinIevaW") }
		groups[1] = tbl14
		groups[2] = tbl15
		waveSignature.groups = groups
	end

	local voltSignature = { name = "Volt", code = "Volt Injection" }

	do
		local groups = {}

		local tbl15 = {
			reversedBytes("dedaol_tlov"),
			reversedBytes("rotucexEtloV"),
			reversedBytes("lanretnItloV"),
			reversedBytes("vne_tlov"),
		}

		local tbl16 = {
			reversedBytes("erusolc_tlov_si"),
			reversedBytes("egdirBtloV"),
			reversedBytes("vne_tlov_teg"),
			reversedBytes("tinItloV"),
		}

		groups[1] = tbl15
		groups[2] = tbl16
		voltSignature.groups = groups
	end

	local solaraSignature = { name = "Solara", code = "Solara Injection" }

	do
		local groups = {}

		local tbl16 = {
			reversedBytes("dedaol_aralos"),
			reversedBytes("rotucexEaraloS"),
			reversedBytes("egdirBaraloS"),
			reversedBytes("vne_aralos"),
		}

		local tbl17 = {
			reversedBytes("lanretnIaraloS"),
			reversedBytes("erusolc_aralos_si"),
			reversedBytes("vne_aralos_teg"),
			reversedBytes("tinIaraloS"),
		}

		groups[1] = tbl16
		groups[2] = tbl17
		solaraSignature.groups = groups
	end

	do
		local seliwareSignature = { name = "Seliware", code = "Seliware Injection" }
		local groups = {}

		local tbl17 = {
			reversedBytes("dedaol_erawiles"),
			reversedBytes("rotucexEerawileS"),
			reversedBytes("lanretnIerawileS"),
			reversedBytes("vne_erawiles"),
		}

		local tbl18 = {
			reversedBytes("erusolc_erawiles_si"),
			reversedBytes("egdirBerawileS"),
			reversedBytes("vne_erawiles_teg"),
			reversedBytes("tinIerawileS"),
		}

		groups[1] = tbl17
		groups[2] = tbl18
		seliwareSignature.groups = groups
		local xenoSignature = { name = "Xeno" }
		local groups2 = {}

		local tbl20 = {
			reversedBytes("oneX tcejorP"),
			reversedBytes("lno.onex//:sptth"),
			reversedBytes("hsaHnoisreVtneilCemaGxolboR"),
			reversedBytes("ONEX OT SGNOLEB :ETELED TON OD"),
		}

		local tbl21 = {
			reversedBytes("sserddaecnatsniteg"),
			reversedBytes("snoitcnufecnatsniteg"),
			reversedBytes("slangistpircsxbrteg"),
			reversedBytes("yortsedelosnocr"),
		}

		groups2[1] = tbl20
		groups2[2] = tbl21
		xenoSignature.groups = groups2
		local orionSignature = { name = "Orion" }
		local groups3 = {}

		local tbl23 = {
			reversedBytes("derahs_tes_noiro__"),
			reversedBytes("gniwarDoratihS"),
			reversedBytes("yxorPetatSauL"),
			reversedBytes("ofnistnemugralangisteg"),
		}

		local tbl24 = {
			reversedBytes("kcatsneddihsi"),
			reversedBytes("kcatsneddihtes"),
			reversedBytes("dehcuotnutes"),
			reversedBytes("dehcuotnusi"),
		}

		groups3[1] = tbl23
		groups3[2] = tbl24
		orionSignature.groups = groups3
		injectionSignatures[1] = realSignature
		injectionSignatures[2] = madiumSignature
		injectionSignatures[3] = volcanoSignature
		injectionSignatures[4] = velocitySignature
		injectionSignatures[5] = potassiumSignature
		injectionSignatures[6] = waveSignature
		injectionSignatures[7] = voltSignature
		injectionSignatures[8] = solaraSignature
		injectionSignatures[9] = seliwareSignature
		injectionSignatures[10] = xenoSignature
		injectionSignatures[11] = orionSignature
	end

	local scanMemoryForInjections

	do
		local apiClusters = {}

		local tbl17 = {
			id = "U1_FS_RW",
			tier = 0,
			adonisShared = true,
			names = { reversedBytes("elifetirw"), reversedBytes("elifdaer"), reversedBytes("elifdneppa"), reversedBytes("elifled") },
		}

		local tbl18 = {
			id = "U2_FS_DIR",
			tier = 0,
			adonisShared = true,
			names = { reversedBytes("redlofsi"), reversedBytes("redlofekam"), reversedBytes("seliftsil"), reversedBytes("redlofled") },
		}

		local tbl19 = {
			id = "U3_CORE",
			tier = 0,
			names = {
				reversedBytes("erusolccsi"),
				reversedBytes("erusolclsi"),
				reversedBytes("vnesteg"),
				reversedBytes("emanrotucexeteg"),
			},
		}

		local tbl20 = {
			id = "U4_INST",
			tier = 0,
			adonisShared = true,
			names = {
				reversedBytes("secnatsniteg"),
				reversedBytes("snoitcennocteg"),
				reversedBytes("ytreporpneddihteg"),
				reversedBytes("ytreporpneddihtes"),
			},
		}

		local tbl21 = {
			id = "U5_WORLD",
			tier = 0,
			names = {
				reversedBytes("rotcetedkcilcerif"),
				reversedBytes("tseretnihcuoterif"),
				reversedBytes("tpmorpytimixorperif"),
				reversedBytes("ytitnedidaerhtteg"),
			},
		}

		local tbl22 = {
			id = "U6_THREAD",
			tier = 0,
			names = {
				reversedBytes("ytitnedidaerhttes"),
				reversedBytes("secnatsnierapmoc"),
				reversedBytes("ytreporprednerteg"),
				reversedBytes("evitcaxbrsi"),
			},
		}

		local tbl23 = {
			id = "U7_LZ4_DRAW",
			tier = 0,
			names = {
				reversedBytes("sserpmoc4zl"),
				reversedBytes("sserpmoced4zl"),
				reversedBytes("ehcacwardraelc"),
				reversedBytes("jborednersi"),
			},
		}

		local tbl24 = {
			id = "U8_INPUT",
			tier = 0,
			names = {
				reversedBytes("kcilc1esuom"),
				reversedBytes("sserp1esuom"),
				reversedBytes("esaeler1esuom"),
				reversedBytes("sbaevomesuom"),
			},
		}

		local tbl25 = {
			id = "U9_ADV",
			tier = 1,
			names = {
				reversedBytes("elbatatemwartes"),
				reversedBytes("noitcnuferotser"),
				reversedBytes("eulavkcabllacteg"),
				reversedBytes("pacspfteg"),
			},
		}

		local tbl26 = {
			id = "U10_SNAKE_A",
			tier = 2,
			names = {
				reversedBytes("tseretni_hcuot_erif"),
				reversedBytes("elbatatem_war_teg"),
				reversedBytes("dohtematem_kooh"),
				reversedBytes("elif_etirw"),
			},
		}

		local tbl27 = {
			id = "U11_SNAKE_B",
			tier = 2,
			names = {
				reversedBytes("erusolc_rotucexe_si"),
				reversedBytes("snoitcennoc_teg"),
				reversedBytes("tessa_motsuc_teg"),
				reversedBytes("ylnodaer_tes"),
			},
		}

		apiClusters[1] = tbl17
		apiClusters[2] = tbl18
		apiClusters[3] = tbl19
		apiClusters[4] = tbl20
		apiClusters[5] = tbl21
		apiClusters[6] = tbl22
		apiClusters[7] = tbl23
		apiClusters[8] = tbl24
		apiClusters[9] = tbl25
		apiClusters[10] = tbl26
		apiClusters[11] = tbl27

		local function measureTablesPerKb()
			local table_create_ret = table.create(256)
			local table_create_ret2 = table.create(5)
			local v = gcinfo()
			local n = 0
			while (gcinfo() == v) and (n < 96) do
				n = n + 1
				table_create_ret[n] = { n }
			end
			local v8 = gcinfo()
			if v8 ~= (v + 1) then
				return nil
			end
			local flag6 = true
			for i = 1, 7 do
				local n12 = 0
				while (gcinfo() == v8) and (n12 < 80) do
					n = n + 1
					n12 = n12 + 1
					table_create_ret[n] = { n }
				end
				local v9 = gcinfo()
				local flag7 = v9 == (v8 + 1)
				if flag6 and (flag7 and ((n12 >= 4) and (n12 <= 64))) then
					table.insert(table_create_ret2, n12)
				end
				flag6 = flag7
				v8 = v9
			end
			if #table_create_ret2 < 3 then
				return nil
			end
			table.sort(table_create_ret2)
			return table_create_ret2[math.floor((#table_create_ret2 + 1) / 2)]
		end

		local function probeNames(arg, arg2)
			local table_create_ret = table.create(arg2 + 103)
			local v = gcinfo()
			local n = 0
			while (gcinfo() == v) and (n < 96) do
				n = n + 1
				table_create_ret[n] = { n }
			end
			local v8 = gcinfo()
			if v8 ~= (v + 1) then
				return "failed"
			end
			for i = 1, arg2 - 1 do
				n = n + 1
				table_create_ret[n] = { n }
			end
			if gcinfo() ~= v8 then
				return "failed"
			end
			for i = 1, #arg do
				string.char(table.unpack(arg[i]))
			end
			local v9 = gcinfo()
			local n12 = n + 1
			table_create_ret[n12] = { n12 }
			local v10 = gcinfo()
			return ((v9 == v8) and (((v10 == (v8 + 1)) and "known") or "unclear")) or "new"
		end

		local function newControlNameSource()
			local n = math.random(10000, 999999)
			local n12 = 0

			local function fn45(arg, arg2, arg3)
				for i = 1, arg3 do
					table.insert(arg, 97 + arg2 % 26)
					arg2 = math.floor(arg2 / 26)
				end
			end

			local function fn46()
				n12 += 1
				local v = table.create(4)

				for i = 1, 4 do
					local tbl28 = { 122, 110, 95, 110, 99, 95, 48 + i, 95 }
					fn45(tbl28, n, 5)
					fn45(tbl28, n12, 6)
					v[i] = tbl28
				end

				return v
			end

			return fn46
		end

		local function newSignatureScan(arg, arg2, arg3)
			local function fn46(arg4)
				return {
					groups = arg4,
					cursor = 1,
					hits = 0,
					found = false,
					hitsRound = 0,
					matched = {},
					checkedRound = {},
				}
			end

			local tbl28 = { active = arg, reported = false, suspicious = false, round = 1, searches = {} }

			for k, v in injectionSignatures do
				tbl28.searches[k] = fn46(v.groups)
			end

			local v = fn46(commonFunctionGroups)
			local str4 = "check"
			local n = 0
			local n12 = 0
			local obj = setmetatable({}, { __mode = "v" })

			local function fn47(arg4)
				arg4.hits = 0
				arg4.matched = {}
				arg4.found = false
			end

			local function fn48(arg4, arg5)
				if arg4.found and not (arg5 > arg4.hits) then
					return true, false
				end

				if not arg4.found and arg4.hitsRound ~= tbl28.round then
					fn47(arg4)
					arg4.hitsRound = tbl28.round
				end

				local n15 = #arg4.groups
				local v8 = nil

				for i = 0, n15 - 1 do
					local n16 = (arg4.cursor - 1 + i) % n15 + 1
					if arg4.checkedRound[n16] ~= tbl28.round then
						v8 = n16
						break
					end
				end

				if not v8 then
					return false, true
				end
				local v9 = probeNames(arg4.groups[v8], arg2)
				if v9 == "failed" then
					return false, false
				end
				arg4.checkedRound[v8] = tbl28.round
				arg4.cursor = v8 % n15 + 1
				if v9 == "new" then
					return false, false
				end

				if v9 == "unclear" or probeNames(arg3(), arg2) ~= "new" then
					fn47(arg4)
					return false, false
				end

				if not arg4.matched[v8] then
					arg4.matched[v8] = true
					arg4.hits = arg4.hits + 1
				end

				if arg4.hits >= arg5 then
					arg4.found = true
					return true, false
				end
				return false, false
			end

			local function fn49()
				n12 += 1

				for k, v8 in injectionSignatures do
					if not v8.code or not fn48(tbl28.searches[k], math.min(#v8.groups, 2)) then
						continue
					end
					return v8.code
				end

				if not (n12 >= 4) or not (v.hits >= 4) then
					return nil
				end
				return "Exploit Injection"
			end

			tbl28.step = function()
				local now = os.clock()
				local n17 = now - n
				local n18

				if not tbl28.suspicious then
					n18 = 1.5
				else
					n18 = 1
				end

				if n17 >= n18 then
					n = now

					if str4 ~= "check" then
						if str4 ~= "first collection" then
							if obj[1] == nil then
								tbl28.round = tbl28.round + 1
								str4 = "check"
							end
						elseif obj[1] == nil then
							obj[1] = {}
							str4 = "second collection"
						end
					else
						local v8 = fn48
						local v9 = v
						local n19

						if not tbl28.suspicious then
							n19 = 3
						else
							n19 = 4
						end

						local v10, v11 = v8(v9, n19)

						if not v10 then
							if tbl28.suspicious and v.hits == 0 then
								tbl28.suspicious = false
								n12 = 0
							end
						else
							tbl28.suspicious = true
						end

						if v11 then
							obj[1] = {}
							str4 = "first collection"
						end
					end

					local v8

					if not tbl28.suspicious or str4 ~= "check" then
						v8 = nil
					else
						v8 = fn49()
					end

					if v8 then
						tbl28.active = false
						tbl28.reported = true
						report(v8)
					end

					return
				end
			end

			return tbl28
		end

		local function newShadowProbe(arg, arg2, arg3, arg4)
			local tbl28 = { active = true, stage = "first pass" }
			local str4 = "JOIN"
			local n = 1
			local tbl29 = {}
			local tbl30 = {}
			local n12 = 0
			local n13 = 0
			local n14 = 0
			local n15 = 0
			local obj = setmetatable({}, { __mode = "v" })

			local function fn47()
				local v = arg2()

				for i = 1, 2 do
					local v8 = probeNames(v, arg)
					if v8 == "new" then
						return true
					end

					if v8 == "known" then
						return false
					end

					if v8 == "failed" then
						v = arg2()
					end

					continue
				end

				return false
			end

			local function fn48(arg5)
				for i = 1, 2 do
					local v = probeNames(arg5, arg)

					if v ~= "known" then
						if v == "new" then
							return false
						end

						if v == "unclear" then
							break
						end

						if not (i >= 2) then
							task.wait(0.02)
						end

						continue
					end

					if not fn47() then
						n13 += 1
						return false
					end
					return true
				end

				n12 += 1
				return false
			end

			local function fn49(arg5)
				if arg5.found then
					return true
				end

				for i = 1, math.min(#arg5.groups, 2) do
					if arg5.checkedRound[i] ~= arg3.round then
						local v = probeNames(arg5.groups[i], arg)

						if v ~= "failed" then
							arg5.checkedRound[i] = arg3.round
						end

						if v ~= "known" or not fn47() then
							continue
						end
						return true
					end

					if not arg5.matched[i] then
						continue
					end
					return true
				end

				return false
			end

			local function fn50(stage)
				tbl28.stage = stage
				n14 = os.clock()
				obj[1] = {}
			end

			local function fn51()
				tbl28.stage = "pause"
				n15 = os.clock() + 20
				obj[1] = {}
			end

			local function fn52(arg5, arg6)
				local tbl31 = {}

				for k, v in injectionSignatures do
					if fn49(arg3.searches[k]) then
						table.insert(tbl31, v.name)
					end
				end

				if not network or not stateChanged then
					return
				end

				pcall(function()
					network:FireServer(stateChanged, {
						Type = "ShadowProbe",
						Action = "ShadowProbe",
						phase = str4,
						elapsedSec = math.floor(os.clock() - arg4),
						matchedExecutor = tbl31[1] or "Unknown",
						matchedRings = tbl31,
						confirmedCount = #arg5,
						totalClusters = #apiClusters,
						tier0Count = arg6[0],
						tier1Count = arg6[1],
						tier2Count = arg6[2],
						hitClusters = arg5,
						noiseCount = n12,
						ctrlFailCount = n13,
						tablesPerKb = arg,
						existingGI = arg3.reported,
						probeVersion = "v2",
					})
				end)
			end

			local function fn53()
				local tbl31 = {}
				local tbl32 = { [0] = 0, 0, 0 }
				local n21 = 0

				for _, v in apiClusters do
					if tbl29[v.id] and tbl30[v.id] then
						table.insert(tbl31, v.id)
						local tier = v.tier
						tbl32[tier] = tbl32[tier] + 1

						if not v.adonisShared then
							n21 += 1
						end
					end
				end

				if n21 ~= 0 then
					fn52(tbl31, tbl32)
					tbl28.active = false
					return
				end

				fn51()
			end

			tbl28.step = function()
				local stage = tbl28.stage

				if stage ~= "first pass" then
					if stage ~= "second pass" then
						if stage ~= "pause" then
							if obj[1] == nil then
								if stage ~= "first collection" then
									tbl28.stage = "second pass"
									n = 1
								else
									fn50("second collection")
								end
							elseif os.clock() - n14 >= 120 then
								fn51()
							end
						elseif not (n15 > os.clock()) and obj[1] == nil then
							tbl29 = {}
							tbl30 = {}
							n12 = 0
							n13 = 0
							str4 = "LATE"
							tbl28.stage = "first pass"
							n = 1
						end
					else
						local v = apiClusters[n]

						if not v then
							fn53()
						else
							tbl30[v.id] = fn48(v.names)
							n += 1
						end
					end
				else
					local v = apiClusters[n]

					if not v then
						fn50("first collection")
					else
						tbl29[v.id] = fn48(v.names)
						n += 1
					end
				end
			end

			return tbl28
		end

		local function runMemoryScans()
			local now = os.clock()

			while not (configReceived or stopped or leaving) do
				task.wait(0.2)
			end

			if stopped or leaving then
				return
			end
			task.wait(0.25)
			local v = nil
			local exitTo = nil

			for i = 1, 4 do
				if stopped or leaving then
					exitTo = 1
					break
				else
					v = measureTablesPerKb()

					if not v then
						if not (i >= 4) then
							task.wait(0.5)
						end
					else
						exitTo = 2
						break
					end
				end
			end

			if exitTo == 1 then
				return
			end

			if exitTo ~= 2 then
				if not v then
					return
				end
			end

			markCheckStarted("GlobalInjections")
			local v8 = newControlNameSource()
			local v9 = newSignatureScan(isCheckEnabled("GlobalInjections"), v, v8)
			local v10 = newShadowProbe(v, v8, v9, now)

			while not (stopped or leaving) and (v9.active or v10.active) do
				if v9.active then
					v9.step()
				end

				if v10.active then
					v10.step()
				end

				if not v10.active or v10.stage ~= "first pass" and v10.stage ~= "second pass" then
					if not v9.active or not v9.suspicious then
						task.wait(1.5)
					else
						task.wait(1)
					end
				else
					task.wait(0.25)
				end
			end
		end

		scanMemoryForInjections = function()
			task.spawn(runMemoryScans)
		end
	end

	local watchDebugInfoAndGc, watchRemoteAndKickHooks

	do
		local PROXY_HOOK_PREFIX = "[Proxy-Hook] ProxyHookGuard: "

		local function checkDebugInfo(arg, arg2)
			local debug_info_ret = debug.info(arg, "s")
			local debug_info_ret2 = debug.info(arg, "l")
			local debug_info_ret3 = debug.info(arg, "n")
			local debug_info_ret4 = debug.info(arg, "f")
			local debug_info_ret5 = debug.info(arg, "s\000z")
			local debug_info_ret6 = debug.info(arg, "l\000z")
			local debug_info_ret7 = debug.info(arg, "n\000z")
			local debug_info_ret8 = debug.info(arg, "f\000slna")
			local debug_info_ret9, v, v8, _, _, v9 = debug.info(arg, "slnaf")
			if (debug_info_ret ~= "[C]") or ((debug_info_ret5 ~= "[C]") or (debug_info_ret9 ~= "[C]")) then
				return false, arg2 .. " src tamper"
			end
			if (debug_info_ret2 ~= -1) or ((debug_info_ret6 ~= -1) or (v ~= -1)) then
				return false, string.format("%s l=%s/%s/%s", arg2, tostring(debug_info_ret2), tostring(debug_info_ret6), (tostring(v)))
			end
			if (debug_info_ret3 ~= debug_info_ret7) or (debug_info_ret3 ~= v8) then
				return false,
					string.format("%s name mismatch (%s|%s|%s)", arg2, tostring(debug_info_ret3), tostring(debug_info_ret7), (tostring(v8)))
			end
			if rawequal(debug_info_ret4, arg) and (rawequal(debug_info_ret8, arg) and rawequal(v9, arg)) then
				return true
			end
			return false, arg2 .. " closure ref mismatch"
		end

		local function getErrorHandlerDepth(arg)
			local function Y(arg2)
				local n = 0
				xpcall(arg2, function()
					for i = 1, 20 do
						if pcall(getfenv, i) then
							n = i
						else
						end
					end
				end)
				return n
			end
			local v = Y(function()
				error("zref")
			end)
			return Y(arg) - v
		end

		local function getGameMetamethods()
			local function n(arg)
				local v = nil
				xpcall(arg, function()
					v = debug.info(2, "f")
				end)
				return v
			end
			return n(function()
				return game:___zDbgNc()
			end),
				n(function()
					return game.___zDbgIdx
				end),
				n(function()
					game.___zDbgIdx = 1
				end)
		end

		local function fireServerAcceptsBadArgs(arg)
			local RemoteEvent = Instance.new("RemoteEvent")
			local success = pcall(function()
				RemoteEvent:FireServer(1, table.unpack(arg))
			end)
			local success2 = pcall(function()
				RemoteEvent:FireServer(table.unpack(arg))
			end)
			RemoteEvent:Destroy()
			return success or success2
		end

		local function checkGcInfo()
			if type(collectgarbage) == "function" then
				local n = 0
				local n14 = 0
				local n15 = 0
				for i = 1, 3 do
					local v = gcinfo()
					local success, result = pcall(collectgarbage, "count")
					if success and ((type(result) == "number") and (math.abs(result - v) > 256)) then
						n = n + 1
						n15 = result
						n14 = v
					else
					end
				end
				if n >= 3 then
					return false, string.format("gcinfo/collectgarbage desync (g=%d cg=%d)", n14, n15)
				end
			end
			local flag6
			if (type(buffer) == "table") and (type(buffer.create) == "function") then
				flag6 = type(buffer.len) == "function"
			else
				flag6 = false
			end
			local function fn49()
				local v = gcinfo()
				if flag6 then
					local buffer_create_ret = buffer.create(524288)
					local v8 = gcinfo()
					if buffer.len(buffer_create_ret) > 0 then
						return v8 - v
					end
					return nil
				end
				local table_create_ret = table.create(32768, 1)
				local v8 = gcinfo()
				if #table_create_ret > 0 then
					return v8 - v
				end
				return nil
			end
			local n = 0
			for i = 1, 3 do
				local ok
				ok, n = pcall(fn49)
				if not (ok and ((n ~= nil) and (math.abs(n) < 64))) then
					return true
				end
			end
			return false, string.format("clamped/frozen gcinfo delta (last=%dKB)", n)
		end

		watchDebugInfoAndGc = function()
			local tbl16 = {}

			local function fn49(arg, arg2)
				if not tbl16[arg] then
					tbl16[arg] = true
					log("Detection", PROXY_HOOK_PREFIX .. arg2)
					report(PROXY_HOOK_PREFIX .. arg2)
				end
			end

			local function fn50()
				local ok, result, result2, result3 = pcall(getGameMetamethods)

				if not ok then
					fn49("DebugInfo", "debug.info Tampering (runtime error: " .. tostring(result) .. ")")
					result = nil
					result2 = nil
					result3 = nil
				end

				for _, v in
					{
						{ label = "debug.info", fn = debug.info },
						{ label = "gcinfo", fn = gcinfo },
						{ label = "collectgarbage", fn = collectgarbage },
						{ label = "pcall", fn = pcall },
						{ label = "xpcall", fn = xpcall },
						{ label = "mt.__namecall", fn = result },
						{ label = "mt.__index", fn = result2 },
						{ label = "mt.__newindex", fn = result3 },
					}
				do
					if not v.fn then
						continue
					end
					local ok2, result4, result5 = pcall(checkDebugInfo, v.fn, v.label)

					if ok2 then
						if result4 then
							continue
						end
						fn49("DebugInfo", "debug.info Tampering (" .. tostring(result5) .. ")")
						return
					end

					fn49("DebugInfo", "debug.info Tampering (runtime error: " .. tostring(result4) .. ")")
					return
				end
			end

			local function fn51()
				return game:IsA()
			end

			local function fn52()
				return game.___zStkProbe
			end

			task.spawn(function()
				while not (configReceived or stopped or leaving) do
					task.wait(0.2)
				end

				if stopped or leaving or not isCheckEnabled("ProxyHookGuard") then
					return
				end
				local v = getErrorHandlerDepth(fn51)
				local v8 = getErrorHandlerDepth(fn52)
				local v9 = table.create(7995, 1)
				table.insert(v9, { [{}] = 1 })
				task.wait(2.5)
				local n14 = 0
				local n15 = 0

				while not (stopped or leaving) do
					n14 += 1
					markCheckActive("ProxyHookGuard")
					fn50()
					local v10 = getErrorHandlerDepth(fn51)
					local v11 = getErrorHandlerDepth(fn52)

					if v10 ~= v or v11 ~= v8 then
						fn49("StackDepth", string.format("xpcall StackDepth Tampering (nc=%d/%d idx=%d/%d)", v10, v, v11, v8))
					end

					if n14 >= 2 then
						if fireServerAcceptsBadArgs(v9) then
							fn49("Bridge", "FireServer C++ Bridge Hook")
						end

						local v12, v13 = checkGcInfo()

						if not v12 then
							n15 += 1

							if n15 >= 4 then
								fn49("GcInfo", "Frozen/Hooked gcinfo() (" .. tostring(v13) .. ")")
							end
						else
							n15 = 0
						end
					end

					task.wait(10)
				end
			end)
		end

		local function newTrapProxy()
			local flag6 = false

			local function index()
				flag6 = true
			end

			local proxy = newproxy(true)
			local v = getmetatable(proxy)
			v.__index = index
			v.__newindex = index
			v.__namecall = index
			v.__call = index

			v.__tostring = function()
				flag6 = true
				return "TrapProxy"
			end

			local function fn50()
				return flag6
			end

			return proxy, fn50
		end

		local function callWithEnvCheck(arg, arg2)
			local env = getfenv(1)
			local v = nil
			return xpcall(arg, function()
				local env2 = getfenv(1)
				for i = 2, 5 do
					local success, result = pcall(getfenv, i)
					if not success then
						return
					end
					local flag6
					if type(result) == "table" then
						flag6 = not rawequal(result, env) and not rawequal(result, env2)
					else
						flag6 = false
					end
					if flag6 and ((rawget(result, "hookfunction") ~= nil) or (rawget(result, "getgenv") ~= nil)) then
						v = i
						return
					end
				end
			end, arg2),
				v
		end

		watchRemoteAndKickHooks = function()
			local localPlayer = playersService.LocalPlayer or playersService.PlayerAdded:Wait()
			local remoteEvent = Instance.new("RemoteEvent")
			remoteEvent.Name = "RemoteEvent"
			local n = 2
			local tbl16 = { dbg = 0, fs = 0, kick = 0, ncBlock = 0 }
			local tbl17 = {}

			local function fn51(arg, arg2, arg3)
				if arg2 then
					tbl16[arg] = tbl16[arg] + 1

					if not (n > tbl16[arg] or tbl17[arg]) then
						tbl17[arg] = true
						pcall(report, PROXY_HOOK_PREFIX .. arg3)
					end

					return
				end

				tbl16[arg] = 0
			end

			local function fn52()
				return debug.info(1, "f")
			end

			local function fn53()
				local ok, result = pcall(fn52)
				local flag6 = not ok or not rawequal(result, fn52)
				local str5

				if not ok then
					str5 = " err=" .. tostring(result)
				else
					str5 = ""
				end

				local ok2, result2, result3 = pcall(callWithEnvCheck, function()
					return debug.info(1, "Z")
				end)
				if not ok2 then
					str5 ..= " chkErr=" .. tostring(result2)
					result2 = true
					result3 = true
				end

				fn51(
					"dbg",
					flag6 or result3 or result2,
					string.format(
						"debug.info tamper (shift=%s env=%s supp=%s%s)",
						tostring(flag6),
						tostring(result3),
						tostring(result2),
						str5
					)
				)
			end

			local function fn54(arg, arg2, arg3)
				local v, v8 = newTrapProxy()
				local v9, v10 = callWithEnvCheck(arg3, v)
				local v11 = v8()
				local v12 = fn51
				local v13 = arg
				local v14 = v11 or v9 or v10
				local tostring_ = tostring
				v12(v13, v14, string.format("%s hook (tripped=%s supp=%s env=%s)", arg2, tostring(v11), tostring(v9), tostring_(v10)))
			end

			local function fn55()
				local ok = pcall(function()
					return workspace:Kick()
				end)
				local ok2 = pcall(function()
					return workspace:Disconnect()
				end)
				local bindableEvent = Instance.new("BindableEvent")

				local connection = bindableEvent.Event:Connect(function() end)

				pcall(function()
					connection:Disconnect()
				end)

				local connected = connection.Connected
				bindableEvent:Destroy()
				local v = fn51
				local str5 = "ncBlock"
				local v8 = ok or ok2 or connected
				local tostring_ = tostring
				v(
					str5,
					v8,
					string.format(
						"Namecall Kick/Disconnect block (wsKick=%s wsDisc=%s connAlive=%s)",
						tostring(ok),
						tostring(ok2),
						tostring_(connected)
					)
				)
			end

			task.spawn(function()
				local ProxyHookGuard = getCheck("ProxyHookGuard")
				local n16 = tonumber(ProxyHookGuard.ScanInterval) or 10
				n = tonumber(ProxyHookGuard.ConfirmationRounds) or 2

				while not stopped do
					fn53()

					fn54("fs", "FireServer", function(arg)
						return remoteEvent.FireServer(arg)
					end)

					fn54("kick", "LocalPlayer.Kick", function(arg)
						return localPlayer.Kick(arg)
					end)

					fn55()
					task.wait(math.max(1.5, n16))
				end
			end)
		end
	end

	do
		local gcViewerGlobals = {
			"__GcViewSource",
			"__gcview_actor_fns",
			"__GcViewSafeCapture",
			"gcviewsafemode",
			"regui",
			"waxgetcustomasset",
		}

		local simpleSpyGlobals = { "SimpleSpy", "SimpleSpyExecuted", "SimpleSpy2", "SimpleSpy3", "_SimpleSpy" }

		local function findAnyGlobal(arg)
			if type(getgenv) == "function" then
				local genv = getgenv()

				if type(genv) == "table" then
					for _, v in arg do
						if rawget(genv, v) == nil then
							continue
						end
						return v
					end
				end
			end

			for _, v in arg do
				if rawget(_G, v) ~= nil or rawget(shared, v) ~= nil then
					return v
				end
			end

			return nil
		end

		local function watchRemoteSpyGcSpike()
			task.spawn(function()
				local remoteEvent = Instance.new("RemoteEvent")
				remoteEvent.Name = "PingSync"
				remoteEvent.Parent = game:GetService("ReplicatedStorage")
				local tbl18 = {}

				for i = 1, 300 do
					tbl18 = { tbl18 }
				end

				while true do
					task.wait(5)

					if isCheckEnabled("RemoteSpy") then
						local v = gcinfo()

						pcall(function()
							remoteEvent:FireServer(tbl18)
						end)

						local n17 = gcinfo() - v
						if 64 >= n17 then
							continue
						end
						report(string.format("[Sys] Universal RemoteSpy Detected via GC Spike (+%d KB)", n17))
					end
				end
			end)
		end

		local function watchGcViewerGlobals()
			task.spawn(function()
				while true do
					task.wait(1.5)

					if isCheckEnabled("GcViewer") then
						pcall(function()
							local v = findAnyGlobal(gcViewerGlobals)

							if v then
								report("[SecGuard] GcViewer WebBridge Global Detected: " .. v)
							end
						end)
					end
				end
			end)
		end

		local function watchSandboxedProperty()
			task.spawn(function()
				task.wait(3)

				pcall(function()
					local localPlayer = initialLocalPlayer or playersService.LocalPlayer

					if localPlayer then
						local playerScripts = localPlayer:FindFirstChild("PlayerScripts") or localPlayer
						local localScript = Instance.new("LocalScript")
						localScript.Name = "FrameworkWorker_" .. math.random(1000, 9999)
						localScript.Disabled = true
						localScript.Parent = playerScripts

						while true do
							task.wait(2)
							if not isCheckEnabled("GcViewer") then
								continue
							end

							local ok, result = pcall(function()
								return localScript.Sandboxed
							end)

							if not ok or result ~= true then
								continue
							end
							break
						end

						report("[SecGuard] GcViewer SafeMode Signature: Object.Sandboxed Active")
						return
					end
				end)
			end)
		end

		local function watchSimpleSpyGlobals()
			task.spawn(function()
				while true do
					task.wait(2)

					if isCheckEnabled("RemoteSpy") then
						pcall(function()
							local v = findAnyGlobal(simpleSpyGlobals)

							if v then
								report("[Sys] SimpleSpy Global Detected: " .. v)
							end
						end)
					end
				end
			end)
		end

		local function watchMenuKeyTriangles()
			local UserInputService = game:GetService("UserInputService")
			local Stats = game:GetService("Stats")

			local tbl18 = {
				[Enum.KeyCode.RightShift] = true,
				[Enum.KeyCode.Insert] = true,
				[Enum.KeyCode.Delete] = true,
				[Enum.KeyCode.End] = true,
			}

			local n16 = 0
			local n17 = 0
			local flag6 = false

			local function fn50()
				local localPlayer = initialLocalPlayer or playersService.LocalPlayer

				if localPlayer then
					local playerGui = localPlayer:FindFirstChildOfClass("PlayerGui") or localPlayer:WaitForChild("PlayerGui", 5)

					if playerGui then
						local function fn51()
							n16 = os.clock()
						end

						playerGui.DescendantAdded:Connect(fn51)
						playerGui.DescendantRemoving:Connect(fn51)
						return
					end

					return
				end
			end

			local function fn51()
				local flag7 = pcall(function()
					return UserInputService:GetFocusedTextBox() ~= nil
				end) and UserInputService:GetFocusedTextBox() ~= nil

				return flag7
			end

			local function fn52()
				return Stats.UI2DTriangleCount
			end

			local function fn53(input, gameProcessed)
				if gameProcessed or not tbl18[input.KeyCode] or fn51() then
					return
				end
				local ok, result = pcall(fn52)
				if not ok or type(result) ~= "number" or not (result > 0) then
					return
				end
				task.wait()
				task.wait()

				if os.clock() - n16 >= 0.15 then
					local ok2, result2 = pcall(fn52)
					if not ok2 or type(result2) ~= "number" then
						return
					end
					local UI2DTriangles = getCheck("UI2DTriangles")
					local n22 = tonumber(UI2DTriangles.MinDelta) or 1200
					local n23 = tonumber(UI2DTriangles.MaxDelta) or 4500
					local n24 = tonumber(UI2DTriangles.RequiredViolations) or 3
					local n25 = result2 - result

					if n22 > n25 or n25 > n23 then
						if not flag6 then
							flag6 = true
						else
							n17 = 0
						end
					else
						n17 += 1
						flag6 = false

						if not (n24 > n17) then
							log("DETECTED", "UI2Dtriangles")
							report("UI2Dtriangles")
						end
					end

					return
				end
			end

			task.spawn(function()
				while not (configReceived or stopped) do
					task.wait(0.2)
				end

				if stopped or not isCheckEnabled("UI2DTriangles") then
					return
				end
				markCheckStarted("UI2DTriangles")
				pcall(fn50)
				UserInputService.InputBegan:Connect(fn53)
			end)
		end

		local function startCheck(arg, arg2)
			task.spawn(function()
				while not configReceived do
					task.wait(0.2)
				end

				if isCheckEnabled(arg) then
					markCheckStarted(arg)
					arg2()
				end
			end)
		end

		local function watchLeakedConfigGlobals()
			task.spawn(function()
				while not stopped do
					task.wait(1.5)

					pcall(function()
						if
							rawget(_G, "SysCoreConfig") ~= nil
							or rawget(shared, "SysCoreConfig") ~= nil
							or rawget(shared, "SysClientConfig") ~= nil
						then
							report("0x4002")
						end
					end)
				end
			end)
		end

		log("System", "Client security engine initialized. Waiting for server handshake...")

		if playersService then
			watchGetgenvWrites()
			plantSerializerTrap()
			plantDecoyConfigs()
			plantEnvironmentTraps()
			watchSharedFolder()
			plantDecoyScript()
			watchAssetFetches()
			watchInstanceSpikes()
			runPeriodicAssetScan()
			watchInfiniteYieldAndGcViewer()
			watchShutdown()
			plantDecoyScript()
			connectNetwork()
			deviceClass = getDeviceClass()
			trackFps()
			watchFrameLag()
			flushWhenConfigured()
			startHeartbeat()
			plantDecoyScript()
			watchLeakedConfigGlobals()
			watchCoreGui()
			watchStudioServices()
			startRenderSyncWatch()
			scanMemoryForInjections()
			startCheck("DeepStackGuard", watchStackDepth)
			watchClosureIntegrity()
			watchMetamethodHooks()
			startCheck("NativeHookGuards", watchNativeHooks)

			startCheck("ProxyHookGuard", function()
				watchDebugInfoAndGc()
				watchRemoteAndKickHooks()
			end)

			startCheck("DexV2", watchDexReferences)
			startCheck("TimingExplorer", watchExplorerTiming)

			for _, v in
				{
					"WeakTableGuard",
					"ClosureIntegrity",
					"MetamethodHook",
					"AntiPreloadTamper",
					"EnvironmentScan",
					"MemoryTraps",
					"SelfProtection",
					"RemoteSpy",
					"GcViewer",
				}
			do
				markCheckStarted(v)
			end

			task.defer(function()
				pcall(function()
					require(rigShared.RigSync).Init(report, config)
				end)
			end)

			watchRemoteSpyGcSpike()
			watchGcViewerGlobals()
			watchSandboxedProperty()
			watchSimpleSpyGlobals()
			watchCriticalInstances()
			flushPendingReports()
			watchMenuKeyTriangles()
			reconnectWhenSilent()
			return
		end
	end

	return
end

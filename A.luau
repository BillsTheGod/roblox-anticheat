-- @billsthegod

local ASSET_PREFIX = "rbxassetid://"

if typeof(game) == "Instance" then
	local YIELDED = {}
	local create = coroutine.create
	local resume = coroutine.resume
	local status = coroutine.status
	local close = coroutine.close

	local function callNoYield(arg, ...)
		local v = create(arg)
		local v2, v3, v4 = resume(v, ...)
		if status(v) == "suspended" then
			pcall(close, v)
			return false, YIELDED
		end
		return v2, v3, v4
	end

	local startupViolation = nil

	local function noteStartupHijack(arg)
		if not startupViolation then
			local str2

			if arg ~= YIELDED then
				str2 = "[Runtime] Metamethod Forced Error Injection (Startup)"
			else
				str2 = "[Runtime] Metamethod Yield/Freeze Hijack (Startup)"
			end

			startupViolation = str2
			return
		end
	end

	local v3, v4 = callNoYield(function()
		return game:GetService("RunService").Name
	end)

	if not v3 then
		noteStartupHijack(v4)
	end

	local disguiseName = "RbxCharacterSounds"

	local realScript = script

	local v5, v6 = callNoYield(function()
		return realScript.Name
	end)

	if v5 and type(v6) == "string" and #v6 > 0 and v6 ~= "ClassicCamera" and v6 ~= "CameraModule" then
		disguiseName = v6
	end

	local v7, v8 = callNoYield(function()
		return realScript.Parent
	end)

	if not v7 then
		noteStartupHijack(v8)
	end

	script = nil

	callNoYield(function()
		realScript.Name = disguiseName
		realScript.Parent = nil
	end)

	callNoYield(function()
		getfenv().script = nil
	end)

	for i = 0, 1 do
		callNoYield(function()
			getfenv(i).script = nil
		end)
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

	local playersService = nil
	local initialLocalPlayer = nil

	local v12, v13, v14 = callNoYield(function()
		local Players = game:GetService("Players")
		return Players, Players and Players.LocalPlayer
	end)

	if not v12 then
		noteStartupHijack(v13)
	else
		playersService = v13
		initialLocalPlayer = v14
	end

	local debugMode = false
	local config = {}
	local configReceived = false
	local stopped = false
	local leaving = false
	local sharedCore = nil
	local networkCore = nil
	local network = nil
	local za = nil
	local zh = nil
	local lastServerMessage = 0
	local challenge = ""
	local challengeSeq = 0
	local sessionToken = nil
	local windowFocused = true
	local currentFps = 60
	local deviceClass = 1
	local pendingReports = {}
	local onConfigApplied = nil

	if startupViolation then
		table.insert(pendingReports, startupViolation)
	end

	local EMPTY = table.freeze({})

	local function getCheck(arg)
		local v

		if not config.Checks then
			v = nil
		else
			v = config.Checks[arg]
		end

		return v or EMPTY
	end

	local function isCheckEnabled(arg)
		return getCheck(arg).Enabled ~= false
	end

	local function containsAny(arg, arg2)
		for _, v in arg2 do
			if not arg:find(v, 1, true) then
				continue
			end
			return true
		end

		return false
	end

	local sentReports = {}
	local detailIndex = 0

	local function sendReport(arg)
		network:FireServer(za, { op = config.Opcodes.Report, d = arg, t = math.floor(os.clock()) })
	end

	local function report(arg)
		if stopped or leaving then
			return
		end
		local str3 = tostring(arg or "Unknown"):sub(1, 1000)

		if configReceived then
			if table.find(sentReports, str3) then
				return
			end

			if #sentReports < 40 then
				table.insert(sentReports, str3)
			end

			pcall(sendReport, str3)
			return
		end

		if #pendingReports < 40 then
			table.insert(pendingReports, str3)
		end
	end

	local function nextReportDetail()
		if #sentReports ~= 0 then
			detailIndex = detailIndex % #sentReports + 1
			return sentReports[detailIndex]
		end
		return nil
	end

	local function flushPendingReports()
		local v = pendingReports
		pendingReports = {}

		for _, v18 in v do
			report(v18)
		end
	end

	local reportRuntime = report

	local function watchGetgenvWrites()
		pcall(function()
			if type(getgenv) == "function" then
				local genv = getgenv()
				if type(genv) ~= "table" then
					return
				end
				local tbl5 = getmetatable(genv)

				if type(tbl5) ~= "table" then
					tbl5 = {}
					pcall(setmetatable, genv, tbl5)
				end

				local newindex = tbl5.__newindex

				if type(newindex) == "table" then
					newindex = newindex.__newindex
				end

				tbl5.__newindex = function(arg, arg2, arg3)
					local str3 = tostring(arg2):lower()

					if str3:find("gcview") or str3:find("awakenkn") or str3:find("regui") then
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

	local function plantSerializerTrap()
		pcall(function()
			local proxy = newproxy(true)
			local v = getmetatable(proxy)
			local flag6 = false

			local function fn13(arg)
				if not flag6 then
					flag6 = true
					reportRuntime(string.format("[Runtime] Serializer Desync (Op: %s, Heap: %d KB)", arg, gcinfo()))
				end
			end

			v.__index = function(arg, arg2)
				fn13("index:" .. tostring(arg2))
				return nil
			end

			v.__tostring = function()
				fn13("tostring")
				return "userdata"
			end

			v.__iter = function()
				fn13("iter")

				local function fn14()
					return nil
				end

				return fn14
			end

			v.__len = function()
				fn13("len")
				return 0
			end

			v.__metatable = "The metatable is locked"

			local function onInvoke()
				return { sentinelToken = proxy, state = "Active", time = os.clock() }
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

	local makeDecoyPointer

	makeDecoyPointer = function(arg)
		local function fn14(arg2)
			local n48 = 0

			local function fn15()
				n48 += 1
				if not (#arg2 < n48) then
					return arg2[n48], makeDecoyPointer(arg + 1)
				end
				return nil
			end

			return fn15
		end

		local tbl5 = {
			__index = function(arg2, arg3)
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
				reportRuntime("[Runtime] Internal Pointer Stringified (Ref: 0x01)")
				return string.format("Cache0x%08X", math.random(100000, 999999))
			end,
			__pairs = function()
				reportRuntime(string.format("[Runtime] Internal Pointer Iteration (pairs) (Depth: %d)", arg))
				return fn14({ "State", "Buffer", "Config", "Keys" })
			end,
			__iter = function()
				reportRuntime("[Runtime] Internal Table Walk (Ref: 0x02)")
				return fn14({ "InputState", "ActiveToken", "BypassState", "HookTable", "ContextCache" })
			end,
			__metatable = "The metatable is locked",
		}

		local obj = setmetatable({}, tbl5)
		rawset(obj, "Status", "Protected")
		rawset(obj, "BypassState", setmetatable({}, tbl5))
		rawset(obj, "SecurityKey", setmetatable({}, tbl5))
		rawset(obj, "RuntimeContext", setmetatable({}, tbl5))
		return obj
	end

	local decoyCache = {}

	local function fillDecoyCache(arg)
		task.spawn(function()
			for i = 1, arg do
				local str3 = string.format("CacheNode0x%04X", i)

				if not decoyCache[str3] then
					decoyCache[str3] = makeDecoyPointer(1)
				end

				if i % 25 == 0 then
					task.wait()
				end
			end
		end)
	end

	local function plantDecoyConfigs()
		for _, v in
			{
				"SecurityMatrixCore",
				"AnticheatConfigCore",
				"BypassMitigationState",
				"AnticheatClientKey",
				"AnticheatConfig",
				"BypassTable",
				"SecurityMatrix",
				"AntiCheatState",
				"gcviewsafemode",
			}
		do
			decoyCache[v] = makeDecoyPointer(1)
		end
	end

	local function plantEnvironmentTraps()
		local env = getfenv(1)
		local env2 = getfenv(0)
		local obj = nil

		local tbl6 = {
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

		local function fn17()
			return nil
		end

		local function fn18()
			return {}
		end

		local function fn19()
			return ""
		end

		local tbl7 = {
			getgc = fn18,
			filtergc = fn18,
			getscripts = fn18,
			getrunningscripts = fn18,
			getloadedmodules = fn18,
			getnilinstances = fn18,
			getactors = fn18,
			getactorstates = fn18,
			getscriptclosure = fn17,
			getscriptthread = fn17,
			getscriptbytecode = fn19,
			getfunctionbytecode = fn19,
			getfunctionhash = fn19,
			decompile = function()
				return "-- Protected Chunk"
			end,
		}

		local function fn20(arg, arg2)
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

				local v

				if not ok4 then
					v = nil
				else
					v = result4
				end

				return v
			end

			return result3
		end

		local function fn21(arg)
			return type(arg) == "table" and arg ~= env and arg ~= env2 and arg ~= obj
		end

		local function fn22(arg)
			for _, v in tbl6 do
				if fn20(arg, v) == nil or rawget(env2, v) ~= nil then
					continue
				end
				return true
			end

			return false
		end

		local function fn23(arg)
			local v = fn20(arg, "getgenv")
			local ok, result

			if type(v) ~= "function" then
				ok = nil
			else
				ok, result = pcall(v)
			end

			if ok and fn21(result) then
				return result
			end
			local ok2, result2 = pcall(getmetatable, arg)

			if ok2 and type(result2) == "table" then
				local value = rawget(result2, "__index")
				if
					fn21(value) and (rawget(value, "getgenv") ~= nil or rawget(value, "getgc") ~= nil or rawget(value, "filtergc") ~= nil)
				then
					return value
				end
			end

			return nil
		end

		local function fn24(arg)
			local n59 = 0

			for k, v in tbl7 do
				local v19 = fn20(arg, k)

				if v19 ~= nil and v19 ~= v and rawget(env2, k) == nil and pcall(rawset, arg, k, v) then
					n59 += 1
				end
			end

			if n59 > 0 then
				pcall(rawset, arg, "ChunkSealed", true)
			end
		end

		local flag6 = false

		local function fn25()
			if not flag6 then
				flag6 = true

				pcall(function()
					local v = nil

					for i = 2, 16 do
						local ok, result = pcall(getfenv, i)

						if ok then
							if fn21(result) and fn22(result) then
								fn24(result)
								v = v or fn23(result)
							end

							continue
						elseif not (i > 4) then
							continue
						end

						break
					end

					if v then
						fn24(v)
					end
				end)

				flag6 = false
				return
			end
		end

		obj = setmetatable({ script = decoyScript }, {
			__index = function()
				fn25()
				return nil
			end,
			__newindex = fn25,
			__iter = function()
				fn25()
				return fn17
			end,
			__tostring = function()
				fn25()
				return "table: 0x00007FF19C004120"
			end,
			__metatable = "The metatable is locked",
		})

		local function fn26()
			return decoyCache
		end

		pcall(setfenv, fn26, obj)
		local ok, result = pcall(getfenv, fn26)

		if not ok or result ~= obj then
			reportRuntime("[Runtime] Environment Assignment Filter (setfenv metatable bypass)")
		end

		local v = table.create(12)

		for i = 1, 12 do
			local str3 = "VirtualizedNode" .. i

			local function fn27(arg)
				if arg ~= 32529 then
					fn25()
					return false
				end
				return str3
			end

			pcall(setfenv, fn27, obj)
			v[i] = fn27
		end

		decoyCache.Closures = v
	end

	local function createGcRetentionDetector(arg)
		local HttpService = game:GetService("HttpService")
		local ReplicatedStorage = game:GetService("ReplicatedStorage")
		local n51 = 2
		local flag6 = true
		local str3 = "0x3030"
		local str4 = "0x3031"
		local str5 = "SecurityVerifyMarker"

		local tbl6 = {
			"CameraModule",
			"PlayerScriptsLoader",
			"ChatServiceRunner",
			"RbxCharacterSounds",
			"MovementEngine",
			"InventoryReplication",
			"NetworkClientBridge",
			"SoundDispatcher",
			"AnimationTrackController",
		}

		local v = nil
		local flag7 = false
		local n52 = 0
		local n53 = -10

		local function fn18()
			local random = math.random
			return string.format("%s%04X", tbl6[math.random(1, #tbl6)], random(1, 65535))
		end

		local function fn19(arg2)
			local now = os.clock()
			if flag7 or now - n53 < 10 then
				return
			end
			n53 = now
			n52 += 1
			flag7 = n52 >= 3

			if v then
				v("[NetEngine] GC Retention Violation: " .. arg2)
			end
		end

		local function authSessionSync(arg2)
			if arg2 == 10061943 then
				return "BypassAuthorizationKey0x7F"
			end

			if v then
				v("0x3021")
			end

			return false
		end

		local function fn20()
			pcall(setfenv, authSessionSync, { script = arg })
			_G.AuthSessionSync = authSessionSync
		end

		local function fn21()
			local proxy = newproxy(true)
			local v19 = getmetatable(proxy)

			v19.__tostring = function()
				fn19("0x3030")
				return "AuthToken0x7F"
			end

			v19.__index = function()
				fn19("0x3030")
				return nil
			end

			v19.__metatable = "The metatable is locked"
			return proxy
		end

		local function fn22(arg2)
			return setmetatable({ token = arg2, signature = "SecurityVerifyMarker" }, {
				__iter = function()
					fn19("0x3031")

					local function fn23()
						return nil
					end

					return fn23
				end,
				__tostring = function()
					fn19("0x3031")
					return "SessionMatrix"
				end,
				__metatable = "The metatable is locked",
			})
		end

		local function fn23()
			local name = if flag6 then fn18() else "Node" .. HttpService:GenerateGUID(false):sub(1, 8)
			local LocalScript = Instance.new("LocalScript")
			LocalScript.Enabled, LocalScript.Name = false, name
			local token = fn21()
			local matrix = fn22(token)
			local env = { script = LocalScript }

			local function m()
				return str5, token, matrix
			end

			pcall(setfenv, m, env)
			LocalScript.Parent = ReplicatedStorage
			return {
				name = name,
				script = LocalScript,
				env = env,
				closure = m,
				token = token,
				matrix = matrix,
				weak = setmetatable({ script = LocalScript, closure = m, token = token, matrix = matrix }, { __mode = "v" }),
			}
		end

		local function fn24(arg2)
			pcall(function()
				arg2.script:Destroy()
			end)
			arg2.script = nil
			arg2.env.script = nil
			arg2.env = nil
			arg2.closure = nil
			arg2.token = nil
			arg2.matrix = nil
		end

		local function fn25()
			local array = table.create(512)
			for index = 1, 512 do
				array[index] = {}
			end
		end

		local function fn26()
			return (setmetatable({ {}, newproxy() }, { __mode = "v" }))
		end

		local function fn27()
			local v19 = fn26()
			local n65 = os.clock() + 90

			while true do
				fn25()
				task.wait(0.5)

				if v19[1] ~= nil or v19[2] ~= nil then
					if not (n65 <= os.clock()) then
						continue
					end
					return false
				else
					break
				end
			end

			return true
		end

		local function fn28(arg2)
			local flag8 = true
			local flag9 = true

			for _ = 1, n51 do
				if not fn27() then
					return nil
				end

				if arg2.closure == nil then
					flag8 = false
				end

				flag9 = not ((arg2.token == nil) and (arg2.matrix == nil)) and flag9
				if not (flag8 or flag9) then
					return nil
				end
			end

			return if flag8 then str3 else str4
		end

		task.spawn(function()
			fn20()
			local v19 = fn23()

			while not flag7 do
				task.wait(4)
				if flag7 then
					break
				end
				local v20 = v19
				v19 = fn23()
				fn24(v20)
				local v21 = fn28(v20.weak)

				if v21 then
					fn19(v21)
				end

				continue
			end

			pcall(function()
				v19.script:Destroy()
			end)
		end)

		return table.freeze({
			Init = function(arg2)
				v = v or arg2
			end,
		})
	end

	local function startRetentionAndCoreWatch()
		task.defer(function()
			pcall(function()
				createGcRetentionDetector(decoyScript).Init(reportRuntime)
			end)
		end)

		task.defer(function()
			pcall(function()
				local ReplicatedStorage = game:GetService("ReplicatedStorage")
				local sharedCore2 = ReplicatedStorage:FindFirstChild("SharedCore") or ReplicatedStorage:WaitForChild("SharedCore", 2)

				if sharedCore2 then
					local networkClientSync = sharedCore2:FindFirstChild("NetworkClientSync")
						or sharedCore2:WaitForChild("NetworkClientSync", 2)

					if networkClientSync and networkClientSync:IsA("ModuleScript") then
						networkClientSync.Destroying:Connect(function()
							reportRuntime("[Sys] Essential Instance Terminated: NetworkClientSync")
						end)

						networkClientSync.AncestryChanged:Connect(function(child, parent)
							if parent ~= sharedCore2 then
								reportRuntime("[Sys] Essential Instance Unparented: NetworkClientSync")
							end
						end)
					end

					sharedCore2.Destroying:Connect(function()
						reportRuntime("[Sys] Essential Instance Terminated: SharedCore")
					end)

					sharedCore2.AncestryChanged:Connect(function(child, parent)
						if parent ~= ReplicatedStorage then
							reportRuntime("[Sys] Essential Instance Unparented: SharedCore")
						end
					end)

					return
				end
			end)
		end)

		local function fn19()
			local sharedCore2 = game:GetService("ReplicatedStorage"):FindFirstChild("SharedCore")
			return sharedCore2 ~= nil and sharedCore2:FindFirstChild("NetworkClientSync") ~= nil
		end

		task.spawn(function()
			repeat
				task.wait(3.5)
			until not fn19()

			reportRuntime("[Sys] Essential Instance Missing: NetworkClientSync")
		end)
	end

	local knownExploitAssets = {}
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

	local allowedAssets = { [200182847] = true, ["200182847"] = true, ["rbxassetid://200182847"] = true }
	local reportedAssets = {}

	local function allowAssets(arg)
		if type(arg) == "table" then
			for _, v in ipairs(arg) do
				local str3 = tostring(v)
				allowedAssets[str3] = true
				local num = tonumber(str3:match("%d+"))

				if num then
					allowedAssets[num] = true
					allowedAssets[tostring(num)] = true
					allowedAssets["rbxassetid://" .. num] = true
					allowedAssets["http://www.roblox.com/asset/?id=" .. num] = true
					allowedAssets["https://www.roblox.com/asset/?id=" .. num] = true
				end
			end

			return
		end
	end

	local function isAllowedAsset(arg)
		return allowedAssets[arg] or allowedAssets["rbxassetid://" .. arg] or allowedAssets[tostring(arg)]
	end

	local function scanExploitAssets(arg)
		if not isCheckEnabled("Images") then
			return false
		end
		local ContentProvider = game:GetService("ContentProvider")

		for key, val in pairs(knownExploitAssets) do
			if not isAllowedAsset(key) then
				local joinedText = ASSET_PREFIX .. key
				local assetFetchStatus = ContentProvider:GetAssetFetchStatus(joinedText)

				if
					((assetFetchStatus == Enum.AssetFetchStatus.Success) or (assetFetchStatus == Enum.AssetFetchStatus.Loading))
					and not reportedAssets[joinedText]
				then
					reportedAssets[joinedText] = true
					report(
						string.format(
							"[Engine] Unauthorized Exploit Asset Active (%s: %s, Status: %s, Trigger: %s)",
							val,
							tostring(key),
							tostring(assetFetchStatus.Name),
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
		if ((type(arg) ~= "string") or (#arg == 0)) or (arg:sub(1, 15) == "rbxgameasset://") then
			return false
		end
		local num = tonumber(arg:match("%d+"))
		if allowedAssets[arg] or (num and isAllowedAsset(num)) then
			return false
		end

		if arg:sub(1, 11) == "rbxasset://" then
			local match = arg:match("^rbxasset://([^/]+)")
			return (match ~= nil) and not robloxContentFolders[match:lower()]
		end

		for _, val in { "customasset://", "rbxcustom://", "file://", "volt://", "wave://", "xeno://", "solara://", "mac://" } do
			if arg:sub(1, #val) == val then
				return true
			end
		end

		if (num and knownExploitAssets[num]) and isCheckEnabled("Images") then
			return true
		end
		return containsAny(arg:lower(), { "gcview", "regui", "awakenkn", "/dex", "dexexplorer", "dex+", "infinite", "yield" })
	end

	local preloadScanRunning = false
	local lastPreloadScan = -30

	local function scanPreloadedGui(arg)
		local flag7 = tostring(arg):find("Spike") ~= nil

		if (configReceived or flag7) and not preloadScanRunning and isCheckEnabled("GetCustomAsset") then
			if not (os.clock() - lastPreloadScan < 30) then
				flag7 = nil
			end

			if flag7 then
				return
			end
			lastPreloadScan = os.clock()
			local tbl10 = { playersService.LocalPlayer:FindFirstChild("PlayerGui") }

			pcall(function()
				table.insert(tbl10, game:GetService("CoreGui"))
			end)

			preloadScanRunning = true

			pcall(function()
				game:GetService("ContentProvider"):PreloadAsync(tbl10, function(arg2)
					if isSuspiciousAssetUrl(arg2) and not reportedAssets[arg2] then
						reportedAssets[arg2] = true
						pcall(
							report,
							string.format('[GetCustomAsset] Detected Unauthorized Asset: "%s" (Trigger: %s)', tostring(arg2), arg)
						)
					end
				end)
			end)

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

	local function markCachedAssets()
		local ContentProvider = game:GetService("ContentProvider")

		for k in knownExploitAssets do
			local str3 = "rbxassetid://" .. k
			local success = Enum.AssetFetchStatus.Success

			if ContentProvider:GetAssetFetchStatus(str3) == success then
				reportedAssets[str3] = true
			end
		end
	end

	local function watchAssetFetches()
		task.spawn(function()
			waitForConfig(1.5)
			if not isCheckEnabled("Images") then
				return
			end
			markCachedAssets()

			while true do
				task.wait(10)
				scanExploitAssets("PeriodicAssetMonitor")
			end
		end)

		task.spawn(function()
			waitForConfig(1)
			local ContentProvider = game:GetService("ContentProvider")

			for k in pairs(knownExploitAssets) do
				if not isAllowedAsset(k) then
					local str3 = "rbxassetid://" .. k

					pcall(function()
						ContentProvider:GetAssetFetchStatusChangedSignal(str3):Connect(function(arg)
							if arg == Enum.AssetFetchStatus.Success or arg == Enum.AssetFetchStatus.Loading then
								if configReceived and isCheckEnabled("Images") and not isAllowedAsset(k) and not reportedAssets[str3] then
									reportedAssets[str3] = true
									local name = arg.Name
									local tostring_ = tostring
									report(
										string.format(
											"[Engine] Unauthorized Resource Stream Dynamic Fetch (Asset: %s, Status: %s)",
											tostring(k),
											tostring_(name)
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

	local function watchInstanceSpikes()
		task.spawn(function()
			waitForConfig(2.5)
			if not (isCheckEnabled("GetCustomAsset") or isCheckEnabled("Images")) then
				return
			end
			local Stats = game:GetService("Stats")
			local instanceCount = Stats.InstanceCount
			local n61 = 0

			pcall(function()
				game.DescendantAdded:Connect(function()
					n61 += 1
				end)

				game.DescendantRemoving:Connect(function()
					n61 -= 1
				end)
			end)

			local n64 = 0

			while true do
				task.wait(1)
				n64 += 1
				local num = tonumber(getCheck("GetCustomAsset").SpikeThreshold)

				while not num do
					num = 800
				end

				local instanceCount2 = Stats.InstanceCount
				local n65 = instanceCount2 - instanceCount - n61

				if not (num <= n65) then
					if n65 >= -100 and not (n64 >= 30 and n65 <= 50) then
						continue
					end
				else
					task.spawn(function()
						local str3 = string.format("CoreGuiSpike (+%d)", n65)
						scanExploitAssets(str3)
						scanPreloadedGui(str3)
					end)
				end

				n61 = 0
				n64 = 0
				instanceCount = instanceCount2
			end
		end)
	end

	local function runPeriodicAssetScan()
		task.spawn(function()
			waitForConfig(2.5)

			while true do
				local scanMode = getCheck("GetCustomAsset").ScanMode
				local flag7 = scanMode ~= nil

				while true do
					flag7 = flag7 and scanMode ~= "Disabled"
					if not flag7 then
						break
					end
					flag7 = scanMode ~= "Off"
					if not flag7 then
						continue
					end
					task.spawn(scanPreloadedGui, "Periodic" .. tostring(scanMode))
					break
				end

				local wait = task.wait
				local n60

				if not flag7 or scanMode ~= "Adaptive" then
					n60 = 15
				else
					n60 = 30
				end

				wait(n60)
			end
		end)
	end

	local function watchInfiniteYieldAndGcViewer()
		local flag7 = false
		local flag8 = false

		local function fn30()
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
					local str3 = child.Name:lower()

					if str3:find("^gcview") or str3:find("^regui") then
						flag9 = true
					elseif str3:find("^yieldgui") or str3:find("^infinite%s?yield") or str3:find("^iy_") then
						iyLoaded = true
					end
				end
			end

			if iyLoaded and not flag7 then
				flag7 = true
				report("[Security] Unauthorized Exploit Environment Active: Infinite Yield (IY_LOADED / YieldGui)")
			end

			if flag9 and not flag8 then
				flag8 = true
				report("[Security] Unauthorized Exploit Environment Active: GCViewer V4 (__GcViewSource / Regui)")
			end
		end

		task.spawn(function()
			task.wait(1)

			while true do
				pcall(fn30)
				task.wait(1)
			end
		end)
	end

	local function yieldForever()
		coroutine.yield()
	end

	local function watchShutdown()
		local function fn32()
			leaving = true
			stopped = true
		end

		pcall(function()
			game:BindToClose(fn32)
		end)

		pcall(function()
			playersService.LocalPlayer.AncestryChanged:Connect(function(child, parent)
				if not parent then
					fn32()
				end
			end)
		end)
	end

	local deepFreeze

	deepFreeze = function(arg)
		if type(arg) == "table" and not table.isfrozen(arg) then
			for _, v in pairs(arg) do
				deepFreeze(v)
			end

			table.freeze(arg)
		end

		return arg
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
	end

	local function createCrypto()
		local readu8 = buffer.readu8
		local writeu8 = buffer.writeu8
		local band = bit32.band
		local bor = bit32.bor
		local bxor = bit32.bxor
		local lshift = bit32.lshift
		local rshift = bit32.rshift
		local v = table.freeze({ 4503599627370449, 3377699720527861, 2251799813685269, 1125899906842679 })
		local v19 = table.freeze({ 5, 7, 11, 13 })
		local n67 = 16
		local n68 = 2166136261
		local n69 = 16777619
		local n70 = 4294967295
		local v20 = buffer.fromstring("ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/")
		local v21 = string.byte("=")
		local v22 = buffer.create(256)

		for i = 0, 63 do
			writeu8(v22, readu8(v20, i), i)
		end

		local function fn35(arg, arg2, arg3)
			local addend = 0
			arg %= arg3
			while arg2 > 0 do
				if (arg2 % 2) >= 1 then
					addend = (addend + arg) % arg3
				end
				arg = (arg * 2) % arg3
				arg2 = math.floor(arg2 / 2)
			end
			return addend
		end

		local function fn36(arg, arg2, arg3)
			local n71 = 1
			arg %= arg3

			while arg2 > 0 do
				if (arg2 % 2) >= 1 then
					n71 = fn35(n71, arg, arg3)
				end

				arg = fn35(arg, arg, arg3)
				arg2 = math.floor(arg2 / 2)
			end

			return n71
		end

		local function fn37(arg, arg2, arg3)
			for index = 0, 5 do
				writeu8(arg, arg2 + index, arg3 % 256)
				arg3 = math.floor(arg3 / 256)
			end
		end

		local tbl10

		tbl10 = {
			GeneratePrivateKey = function()
				local v23 = Random.new()
				local tbl11 = {}

				for k, v24 in v do
					tbl11[k] = (v23:NextInteger(0, 67108863) * 67108864 + v23:NextInteger(0, 67108863)) % (v24 - 3) + 2
				end

				return tbl11
			end,
			BuildPublicKey = function(arg)
				local tbl11 = {}

				for k, v23 in v do
					tbl11[k] = fn36(v19[k], arg[k], v23)
				end

				return tbl11
			end,
			ValidatePublicKey = function(arg)
				if type(arg) ~= "table" then
					return false
				end

				for k, v23 in v do
					local v24 = arg[k]
					if type(v24) ~= "number" or v24 % 1 ~= 0 or v24 <= 1 or v23 <= v24 then
						return false
					end
				end

				return true
			end,
			PackPublicKey = function(arg)
				local v23 = table.create(#v)

				for k in v do
					v23[k] = string.format("%d", arg[k])
				end

				return table.concat(v23, ",")
			end,
			UnpackPublicKey = function(arg)
				if type(arg) ~= "string" or #arg > 100 then
					return nil
				end
				local tbl11 = {}

				for match in string.gmatch(arg, "%d+") do
					table.insert(tbl11, tonumber(match))
				end

				local v23

				if not tbl10.ValidatePublicKey(tbl11) then
					v23 = nil
				else
					v23 = tbl11
				end

				return v23
			end,
			DeriveSharedKey = function(arg, arg2)
				local v23 = buffer.create(32)

				for k, v24 in v do
					fn37(v23, (k - 1) * 6, fn36(arg[k], arg2[k], v24))
				end

				local v24 = table.create(32)

				for i = 1, 32 do
					v24[i] = readu8(v23, i - 1)
				end

				return v24
			end,
		}

		local function fn38(arg, arg2, arg3)
			local v23 = readu8(arg, arg2)
			writeu8(arg, arg2, readu8(arg, arg3))
			writeu8(arg, arg3, v23)
		end

		local function fn39(arg)
			local buf = buffer.create(256)

			for index = 0, 255 do
				writeu8(buf, index, index)
			end

			local addend = 0

			for index = 0, 255 do
				addend = band((addend + readu8(buf, index)) + arg[(index % #arg) + 1], 255)
				fn38(buf, index, addend)
			end

			return { box = buf, i = 0, j = 0 }
		end

		local function fn40(arg)
			local Box = arg.box
			local i = band(arg.i + 1, 255)
			local addend = readu8(Box, i)
			local j = band(arg.j + addend, 255)
			local addend_1 = readu8(Box, j)
			writeu8(Box, i, addend_1)
			writeu8(Box, j, addend)
			arg.i = i
			arg.j = j
			return readu8(Box, band(addend + addend_1, 255))
		end

		local function fn41(arg, arg2)
			local Box = arg.box
			local i = band(arg.i + 1, 255)
			local addend = band(arg.j + readu8(Box, i), 255)
			fn38(Box, i, addend)
			local j = band(addend + arg2, 255)
			fn38(Box, i, j)
			arg.i = i
			arg.j = j
		end

		tbl10.RC4Encrypt = function(text, arg)
			if ((type(text) ~= "string") or (type(arg) ~= "table")) or (#arg == 0) then
				return nil, "Invalid inputs"
			end
			local v23 = fn39(arg)
			local buf = buffer.fromstring(text)
			local buf_1 = buffer.create(#text + n67)

			for index = 0, #text - 1 do
				local v24 = bxor(readu8(buf, index), fn40(v23))
				writeu8(buf_1, index, v24)
				fn41(v23, v24)
			end

			for index = #text, (#text + n67) - 1 do
				writeu8(buf_1, index, fn40(v23))
			end

			return buffer.tostring(buf_1)
		end

		tbl10.RC4Decrypt = function(text, arg)
			if ((type(text) ~= "string") or (type(arg) ~= "table")) or (#arg == 0) then
				return nil, "Invalid inputs"
			end
			local size = #text - n67
			if size <= 0 then
				return nil, "Ciphertext shorter than integrity tag"
			end
			local v23 = fn39(arg)
			local buf = buffer.fromstring(text)
			local buf_1 = buffer.create(size)

			for index = 0, size - 1 do
				local v24 = readu8(buf, index)
				writeu8(buf_1, index, bxor(v24, fn40(v23)))
				fn41(v23, v24)
			end

			for index = size, #text - 1 do
				if readu8(buf, index) ~= fn40(v23) then
					return nil, "Integrity tag mismatch (Tampered or Wrong Key)"
				end
			end

			return buffer.tostring(buf_1)
		end

		local function fn42(arg)
			return type(arg) == "string" and #arg > 0
		end

		local function fn43(buf, text)
			local buf_1 = buffer.fromstring(text)

			for index = 0, buffer.len(buf) - 1 do
				writeu8(buf, index, bxor(readu8(buf, index), readu8(buf_1, index % #text)))
			end
		end

		local function fn44(buf)
			local byteLength = buffer.len(buf)
			local buf_1 = buffer.create(math.ceil(byteLength / 3) * 4)

			for index = 0, byteLength - 1, 3 do
				local difference = byteLength - index
				local total = lshift(readu8(buf, index), 16)

				if difference > 1 then
					total += lshift(readu8(buf, index + 1), 8)
				end

				if difference > 2 then
					total += readu8(buf, index + 2)
				end

				for index_1 = 0, 3 do
					local v23 = band(rshift(total, 18 - (index_1 * 6)), 63)
					writeu8(buf_1, ((index / 3) * 4) + index_1, if difference >= index_1 then readu8(v20, v23) else v21)
				end
			end

			return buffer.tostring(buf_1)
		end

		local function fn45(text)
			local replacedText = string.gsub(text, "=", "")
			local buf = buffer.create((math.floor((#replacedText * 3) / 4)))
			local n76 = 0
			local total = 0
			local count = 0

			for index = 1, #replacedText do
				n76 = band(bor(lshift(n76, 6), readu8(v22, string.byte(replacedText, index))), 65535)
				total += 6

				if total >= 8 then
					total -= 8
					writeu8(buf, count, band(rshift(n76, total), 255))
					count += 1
				end
			end

			return buf
		end

		tbl10.Encrypt = function(arg, arg2)
			if not fn42(arg) or not fn42(arg2) then
				return ""
			end
			local v23 = buffer.fromstring(arg)
			fn43(v23, arg2)
			return fn44(v23)
		end

		tbl10.Decrypt = function(arg, arg2)
			if not fn42(arg) or not fn42(arg2) then
				return ""
			end
			local v23 = fn45(arg)
			fn43(v23, arg2)
			return buffer.tostring(v23)
		end

		local function fn46(arg, arg2)
			return band(bxor(arg, arg2) * n69, n70)
		end

		tbl10.ComputeProof = function(arg, arg2, arg3, arg4)
			local remainder = (arg or n68) % (n70 + 1)
			local remainder_1 = math.floor((arg2 or os.clock()) * 1000) % (n70 + 1)
			return fn46(
				fn46(fn46(fn46(remainder, band(remainder_1, 65535)), rshift(remainder_1, 16)), (arg3 or 1) % 65536),
				(arg4 or 173) % 256
			)
		end

		return tbl10
	end

	local function createNetwork(arg)
		local HttpService = game:GetService("HttpService")
		local RunService = game:GetService("RunService")
		local v = string.char(
			78,
			159,
			130,
			177,
			124,
			58,
			93,
			110,
			16,
			164,
			43,
			153,
			63,
			140,
			113,
			222,
			85,
			106,
			119,
			142,
			153,
			175,
			187,
			205,
			18,
			63,
			86,
			122,
			154,
			188,
			222,
			241
		)
		local tbl10 = { InitConfig = true, HandshakeConfirm = true, InitRequest = true }

		local tbl11 = {
			"simplespy",
			"hydroxide",
			"%f[%w]rspy",
			"%f[%w]turtle%s?spy",
			"%f[%w]dex%f[%W]",
			"%f[%w]dexv?%d",
			"dex%s?explorer",
			"dark%s?dex",
		}

		local v19 = nil
		local proof = 2166136261
		local remoteEvent = Instance.new("RemoteEvent")
		local fireServer = remoteEvent.FireServer
		local fireClient = remoteEvent.FireClient
		remoteEvent:Destroy()

		local function fn36(arg2)
			return type(arg2) == "table" and #arg2 == 32
		end

		local function fn38()
			if RunService:IsServer() then
				return nil
			end

			for i = 1, 20 do
				local ok, result = pcall(debug.info, i + 1, "s")
				if not ok or not result then
					return nil
				end
				local str3 = result:lower():gsub("^players%.[^%.]+%.", "")

				for _, v20 in tbl11 do
					if not str3:find(v20) then
						continue
					end
					return str3
				end
			end

			return nil
		end

		local function fn39(arg2, arg3)
			local callStackTraceViolation = fn38()

			if callStackTraceViolation and arg2.Type ~= "ExploitDetected" then
				arg2 = { Type = "ExploitDetected", Details = "Call stack trace violation: " .. callStackTraceViolation }
			end

			local tbl12 = { payload = arg2, ts = math.floor(os.clock() * 1000), nonce = math.random(1000, 9999) }
			local v20 = arg3

			if v20 then
				v20 = v20 or v
			elseif not tbl10[arg2.Action] then
				v20 = v19 or v
			else
				v20 = v
			end

			local v21 = v20
			if not fn36(v21) then
				return arg.Encrypt(HttpService:JSONEncode(tbl12), v21)
			end
			proof = arg.ComputeProof(proof, tbl12.ts / 1000, tbl12.nonce, v21[1])
			arg2.proof = proof
			arg2.ts = tbl12.ts
			arg2.nonce = tbl12.nonce
			return arg.RC4Encrypt(HttpService:JSONEncode(tbl12), v21)
		end

		local function fn40(arg2, arg3)
			local pcall_ = pcall
			local decrypt

			if not fn36(arg3) then
				decrypt = arg.Decrypt
			else
				decrypt = arg.RC4Decrypt
			end

			local v20, v21 = pcall_(decrypt, arg2, arg3)
			if not v20 or type(v21) ~= "string" then
				return nil
			end
			local ok, result = pcall(HttpService.JSONDecode, HttpService, v21)
			local payload

			if not ok or type(result) ~= "table" then
				payload = nil
			else
				payload = result.payload
			end

			return payload
		end

		return table.freeze({
			SetSessionKey = function(arg2, arg3)
				v19 = arg3

				if fn36(arg3) then
					proof = arg.ComputeProof(nil, 0, 1001, arg3[1])
				end
			end,
			UnpackPacket = function(arg2, arg3)
				if type(arg3) ~= "string" then
					return nil
				end

				if v19 then
					local v20 = fn40(arg3, v19)
					if v20 ~= nil then
						return v20, true
					end
				end

				return fn40(arg3, v), false
			end,
			FireServer = function(arg2, arg3, arg4)
				local v20 = fn39(arg4)

				if not pcall(fireServer, arg3, v20) then
					pcall(function()
						arg3:FireServer(v20)
					end)
				end
			end,
			FireClient = function(arg2, arg3, arg4, arg5, arg6)
				pcall(fireClient, arg3, arg4, fn39(arg5, arg6))
			end,
		})
	end

	local crypto = nil
	local handshakeDone = false

	local function completeHandshake(arg)
		local v = crypto.UnpackPublicKey(arg)
		if handshakeDone or not v then
			return
		end
		local v20 = crypto.GeneratePrivateKey()
		local v21 = crypto.BuildPublicKey(v20)
		local v22 = crypto.DeriveSharedKey(v, v20)
		network:FireServer(za, { Action = "HandshakeConfirm", ClientDHPub = crypto.PackPublicKey(v21) })
		network:SetSessionKey(v22)
		handshakeDone = true
	end

	local function requestInit()
		pcall(function()
			network:FireServer(za, { Action = "InitRequest" })
		end)
	end

	local function updateChallenge(arg)
		local n72 = tonumber(arg.ChallengeSeq) or 0

		if type(arg.Challenge) == "string" and challengeSeq < n72 then
			challenge = arg.Challenge
			challengeSeq = n72
		end
	end

	local messageHandlers = {
		InitConfig = function(arg)
			completeHandshake(arg.ServerDHPub)
			sessionToken = arg.token
			updateChallenge(arg)
			applyConfig(arg)
			configReceived = true
		end,
		NewChallenge = updateChallenge,
		InGameNotification = function(arg)
			if config.Notifications then
				require(sharedCore:WaitForChild("NotificationUI", 5)).ShowNotification(arg)
			end
		end,
	}

	local function onServerMessage(arg)
		local v, v20 = network:UnpackPacket(arg)
		if type(v) ~= "table" or handshakeDone and not v20 then
			return
		end
		local v21 = messageHandlers[v.Action]

		if v21 then
			lastServerMessage = os.clock()
			v21(v)
		end
	end

	local function waitForChildOrHang(arg, arg2)
		local v = arg:WaitForChild(arg2, 60)

		if not v then
			yieldForever()
		end

		return v
	end

	local function connectNetwork()
		local ReplicatedStorage = game:GetService("ReplicatedStorage")
		sharedCore = waitForChildOrHang(ReplicatedStorage, "SharedCore")
		waitForChildOrHang(sharedCore, "NetworkClientSync")
		crypto = createCrypto()
		network = createNetwork(crypto)
		networkCore = waitForChildOrHang(ReplicatedStorage, "NetworkCore")
		zh = waitForChildOrHang(networkCore, "ZH")
		za = waitForChildOrHang(networkCore, "ZA")
		za.OnClientEvent:Connect(onServerMessage)
		requestInit()
		local now = os.clock()
		local now2 = os.clock()

		while not configReceived and os.clock() - now <= 2 do
			task.wait(0.05)

			if not configReceived and os.clock() - now2 >= 1 then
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

	local function flushWhenConfigured()
		task.spawn(function()
			while not configReceived do
				task.wait(0.2)
			end

			flushPendingReports()
		end)
	end

	local function reconnectWhenSilent()
		task.spawn(function()
			while true do
				task.wait(5)

				if os.clock() - lastServerMessage >= 50 then
					requestInit()
				end
			end
		end)
	end

	local function computeChallengeResponse(arg)
		return tostring(bit32.bxor(tonumber(arg) or 0, 99405397) * 13 + 37)
	end

	local function computeTierSignature(arg)
		return tostring(bit32.bxor(tonumber(arg) or 0, 1347571551) * 31 + 101)
	end

	local function getDeviceClass()
		local n96 = 1

		pcall(function()
			if not game:GetService("GuiService"):IsTenFootInterface() then
				local UserInputService = game:GetService("UserInputService")

				if not UserInputService.VREnabled then
					if UserInputService.TouchEnabled and not UserInputService.MouseEnabled then
						local currentCamera = workspace.CurrentCamera
						local viewportSize

						if not currentCamera then
							viewportSize = nil
						else
							viewportSize = currentCamera.ViewportSize
						end

						local n99

						if not viewportSize or not (math.min(viewportSize.X, viewportSize.Y) >= 600) then
							n99 = 2
						else
							n99 = 3
						end

						n96 = n99
					end
				else
					n96 = 5
				end

				return
			end

			n96 = 4
		end)

		return n96
	end

	local function trackFps()
		pcall(function()
			local n97 = 0
			local n98 = 0

			game:GetService("RunService").RenderStepped:Connect(function(deltaTime)
				n97 += 1
				n98 += tonumber(deltaTime) or 0

				if n98 >= 1 then
					currentFps = math.clamp(math.floor((n97 / n98) + 0.5), 1, 240)
					n97, n98 = 0, 0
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
		if deviceClassSends < 3 then
			deviceClassSends += 1
			arg.dc = deviceClass
		end

		local n100 = arg2 - lastFpsReport

		if n100 >= 12 or n100 >= 6 and math.abs(currentFps - lastFpsSent) >= 5 then
			lastFpsReport = arg2
			lastFpsSent = currentFps
			arg.cf = currentFps
		end
	end

	local heartbeatBusy = false
	local lastHeartbeat = 0

	local function sendHeartbeat()
		local now = os.clock()
		if not configReceived or heartbeatBusy or now - lastHeartbeat < 0.5 then
			return
		end
		lastHeartbeat = now
		heartbeatBusy = true

		pcall(function()
			heartbeatStep += 1

			local tbl11 = {
				op = config.Opcodes.Heartbeat,
				Step = heartbeatStep,
				StepSig = bit32.bxor(heartbeatStep, 520522) * 13,
				ServerTimeToken = bit32.bxor(math.floor(workspace:GetServerTimeNow()), 99405397) * 31 + 17,
				ChallengeResponse = computeChallengeResponse(challenge),
				TierSignature = computeTierSignature(challenge),
				token = sessionToken,
				TrapPayload = makeRemoteSpyTrap(),
			}

			addTelemetry(tbl11, now)
			tbl11.Details = nextReportDetail()
			network:FireServer(zh, tbl11)
		end)

		heartbeatBusy = false
	end

	local function startHeartbeat()
		task.spawn(function()
			sendHeartbeat()

			while true do
				task.wait(2)
				sendHeartbeat()
			end
		end)

		pcall(function()
			local UserInputService = game:GetService("UserInputService")

			local function fn52(arg)
				windowFocused = arg
			end

			UserInputService.WindowFocused:Connect(function()
				fn52(true)
			end)

			UserInputService.WindowFocusReleased:Connect(function()
				fn52(false)
			end)
		end)
	end

	local function watchCriticalInstances()
		local function fn53()
			local ok = game:IsLoaded() and pcall(function()
				return game:GetService("RunService"):IsRunning()
			end)

			return ok
		end

		local function fn54(arg, arg2)
			if arg then
				pcall(function()
					arg.Destroying:Connect(function()
						if not leaving and fn53() then
							report(string.format("[Sys] Critical instance destroyed: %s", arg2))
						end
					end)
				end)

				pcall(function()
					arg.AncestryChanged:Connect(function(child, parent)
						if not parent and fn53() then
							report(string.format("[Sys] Critical instance parent removed: %s", arg2))
						end
					end)
				end)

				return
			end
		end

		fn54(networkCore, networkCore.Name)
		fn54(zh, "ZH (HeartbeatRemote)")
		fn54(za, "ZA (ActionRemote)")
		fn54(sharedCore, sharedCore.Name)

		pcall(function()
			fn54(sharedCore:FindFirstChild("NetworkClientSync"), "NetworkClientSync")
		end)

		task.spawn(function()
			while true do
				task.wait(2)

				pcall(function()
					if networkCore.Parent ~= game:GetService("ReplicatedStorage") then
						report("[Sys] Network remotes parent integrity mismatch")
					end

					if zh.Parent ~= networkCore then
						report("[Sys] HeartbeatRemote (ZH) parent integrity mismatch")
					end

					if za.Parent ~= networkCore then
						report("[Sys] ActionRemote (ZA) parent integrity mismatch")
					end
				end)
			end
		end)
	end

	local function isNativeSource(arg, arg2)
		return arg == "[C]" and not (arg2 and arg2 > 0)
	end

	local function watchClosureIntegrity()
		local function fn55()
			local ok, result, result2 = pcall(debug.info, setmetatable, "sl")

			if ok then
				if result == "[C]" then
					if result2 and result2 > 0 then
						report("0x3002")
					end
				else
					report("0x3001")
				end

				return
			end
		end

		local function fn56()
			local str3 = "KeepAlive" .. tostring(math.random(100000, 999999))
			local tbl11 = { secret = str3, created = tick(), data = { 1, 2, 3 } }
			local tbl12 = { tbl11 }
			local obj = setmetatable({ tbl11 }, { __mode = "v" })
			task.wait(0.8)

			if tbl12[1].secret == str3 and obj[1] == nil then
				report("0x3003")
			end
		end

		local function fn57()
			local tbl11 = { id = "AnchorKey" }
			local tbl12 = { id = "AnchorVal" }
			local tbl13 = { tbl11, tbl12 }
			local obj = setmetatable({ [tbl11] = tbl12 }, { __mode = "kv" })
			task.wait(0.8)

			if obj[tbl11] == nil then
				report("0x3004")
			end
		end

		task.spawn(function()
			task.wait(2.5)

			while true do
				if isCheckEnabled("ClosureIntegrity") then
					fn55()
				end

				task.wait(5)
				if not isCheckEnabled("WeakTableGuard") then
					continue
				end
				fn56()
				fn57()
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

	local function watchMetamethodHooks()
		local tbl13 = {
			{
				name = "__index",
				code = "0x2004",
				misuse = function()
					return game.Qwz
				end,
			},
			{
				name = "__newindex",
				code = "0x2005",
				misuse = function()
					game.Qwz = 1
				end,
			},
			{
				name = "__namecall",
				code = "0x2006",
				misuse = function()
					game:Qwz()
				end,
			},
		}

		local function fn56(arg, arg2)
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

		local function fn57()
			local getrawmetatable_ = fn56("getrawmetatable", getrawmetatable) or debug.getmetatable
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

		local function fn58()
			local v = fn57()

			for _, v20 in tbl13 do
				v20.original = v and rawget(v, v20.name)

				xpcall(v20.misuse, function()
					v20.thrower = debug.info(2, "f")
				end)
			end
		end

		local function fn59()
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

		local function fn60(arg)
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

		local function fn61()
			local v = fn57()

			if v then
				local isreadonly_ = fn56("isreadonly", isreadonly)

				if type(isreadonly_) == "function" then
					local ok, result = pcall(isreadonly_, v)

					if ok and result == false then
						report("0x2003")
					end
				end

				for _, v20 in tbl13 do
					local value = rawget(v, v20.name)

					if v20.original and value and value ~= v20.original then
						report(v20.code)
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

				for _, v20 in tbl13 do
					local value = rawget(v, v20.name)

					if value then
						local ok, result = pcall(isexecutorclosure_, value)

						if ok and result then
							report(v20.code)
						end
					end
				end

				return
			end
		end

		local function fn62(arg)
			local v, v20 = callNoYield(arg)
			return not v and v20 == YIELDED
		end

		local function fn63()
			if not fn62(function()
				return game.Name
			end) then
				if not fn62(function()
					return game:FindFirstChild("")
				end) then
					for _, v in tbl13 do
						xpcall(v.misuse, function()
							local v20 = debug.info(2, "f")

							if v.thrower and v20 ~= v.thrower then
								report(v.code)
							end

							local ok, result, result2 = pcall(debug.info, v20, "sl")

							if ok and not isNativeSource(result, result2) then
								report(v.code)
							end
						end)

						task.wait()
					end

					if pcall(function()
						game:QwzPing()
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

		local function fn64(arg)
			local flag9 = false

			pcall(function()
				arg:PreloadAsync({ "rbxasset://textures/ui/GuiImagePlaceholder.png" }, function(arg2)
					if arg2 == "rbxasset://textures/ui/GuiImagePlaceholder.png" then
						flag9 = true
					end
				end)
			end)

			task.wait(0.8)

			if not flag9 then
				report("0x1002")
			end
		end

		task.spawn(function()
			task.wait(2)
			local ContentProvider = game:GetService("ContentProvider")
			fn58()

			while true do
				task.wait(5)

				if isCheckEnabled("ClosureIntegrity") then
					fn59()

					for _, v in { print, warn, error, pcall, xpcall, task.wait, game.GetService } do
						pcall(fn60, v)
					end
				end

				if isCheckEnabled("MetamethodHook") then
					fn61()
					fn63()
				end

				if not isCheckEnabled("AntiPreloadTamper") then
					continue
				end
				fn64(ContentProvider)
			end
		end)
	end

	local function watchNativeHooks()
		local function fn57(arg, arg2)
			report(string.format("[NativeHookGuard] %s | %s", arg, tostring(arg2)))
		end

		local function fn58(hook, arg)
			local ok, result = pcall(arg)

			if not ok and result and not string.find(tostring(result), ":") then
				fn57("Hook:" .. hook, result)
			end
		end

		local function fn59()
			fn58("coroutine.status", function()
				coroutine.status("invalid")
			end)

			fn58("coroutine.wrap", function()
				coroutine.wrap(nil)
			end)

			fn58("Instance.new", function()
				Instance.new(nil)
			end)

			fn58("math.random", function()
				math.random(10, 1)
			end)

			fn58("getfenv", function()
				getfenv({})
			end)
		end

		local function fn60(arg)
			for _, v in { "PreloadAsync", "GetAssetFetchStatus" } do
				local ok, result = pcall(function()
					arg[v]()
				end)

				if not result or not string.find(tostring(result), "Expected ':' not '.'") then
					fn57("Hook:ContentProvider." .. v, result or "")
				end
			end
		end

		local function fn61()
			local ok = pcall(function()
				return ("a"):sub(1, 1) == "a"
			end)

			local ok2 = pcall(function()
				return ("a"):find("a", 1, true) == 1
			end)

			local v = nil

			for _, v20 in { "print", "getgenv", "identifyexecutor", "game", "workspace", "warn", "task", "table" } do
				v = v or ("test")[v20]
			end

			if not ok or not ok2 or v ~= nil then
				fn57("Metatable:StringHijack", v or "StringMethodsMissing")
			end
		end

		local function fn62(arg, arg2)
			local ok, result, result2 = pcall(debug.info, arg2, "sl")

			if ok and not isNativeSource(result, result2) then
				local tostring_ = tostring
				fn57(arg, string.format("Source=%s, Line=%s", tostring(result), tostring_(result2)))
			end
		end

		local function fn63(arg, arg2)
			local ok, result, result2 = pcall(function()
				local v = nil
				local v20 = nil

				arg2(function()
					local v21, v22 = debug.info(2, "sl")
					v = v21
					v20 = v22
				end)

				return v, v20
			end)

			if not ok or not isNativeSource(result, result2) then
				local v = fn57
				local v20 = arg
				local v21

				if not ok then
					v21 = nil
				else
					v21 = result
				end

				v(v20, v21 or "CStackOverflow")
			end
		end

		local function fn64()
			fn62("Stack:PcallHooked", pcall)
			fn62("Stack:XpcallHooked", xpcall)

			fn63("Stack:PcallHooked", function(arg)
				pcall(arg)
			end)

			fn63("Stack:XpcallHooked", function(arg)
				xpcall(arg, function() end)
			end)
		end

		local function fn65()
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
						fn57("Explorer:DexCallstackLeak", "Level " .. i)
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
			local tbl13 = { setting = "CheckErrorSyntax", run = fn59 }

			local tbl14 = {
				{ setting = "CheckStackCaller", run = fn64 },
				{ setting = "CheckStringMetatable", run = fn61 },
				{
					setting = "CheckContentProviderSyntax",
					run = function()
						fn60(ContentProvider)
					end,
				},
				tbl13,
			}

			local v = fn65()

			for i = #tbl14, 1, -1 do
				if NativeHookGuards[tbl14[i].setting] ~= false then
					pcall(tbl14[i].run)
				end
			end

			while not stopped do
				task.wait(tonumber(NativeHookGuards.ScanInterval) or 3)

				for _, v20 in tbl14 do
					if NativeHookGuards[v20.setting] ~= false then
						pcall(v20.run)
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

	local function watchExplorerTiming()
		if not game:GetService("RunService"):IsStudio() then
			local function fn58(arg)
				local clockTime = os.clock()
				for _ = 1, 300 do
					arg.Archivable = not arg.Archivable
				end
				return (os.clock() - clockTime) * 1000
			end

			task.spawn(function()
				local tbl13 = {}
				local ReplicatedFirst = game:GetService("ReplicatedFirst")
				local ReplicatedStorage = game:GetService("ReplicatedStorage")
				local Lighting = game:GetService("Lighting")
				local SoundService = game:GetService("SoundService")
				local workspace_ = workspace
				tbl13[1] = ReplicatedFirst
				tbl13[2] = ReplicatedStorage
				tbl13[3] = Lighting
				tbl13[4] = SoundService
				tbl13[5] = workspace_
				task.wait(2.5)
				local TimingExplorer = getCheck("TimingExplorer")
				local n110 = tonumber(TimingExplorer.MinFps) or 15
				local n111 = tonumber(TimingExplorer.ThresholdMs) or 18
				local n112 = tonumber(TimingExplorer.ConfirmationRounds) or 3
				local n113 = 0

				while not stopped do
					task.wait(10)

					if windowFocused == false or currentFps < n110 then
						n113 = 0
					else
						local flag9 = false
						local exitTo = nil

						for _, v in tbl13 do
							task.wait(0.1)
							if n111 < fn58(v) then
								exitTo = 1
								break
							end
						end

						if exitTo == 1 then
							n113 += 1

							if n112 <= n113 then
								n113 = 0
								report("0x6002")
							end
						elseif not flag9 then
							n113 = 0
						else
							n113 += 1

							if n112 <= n113 then
								n113 = 0
								report("0x6002")
							end
						end
					end
				end
			end)

			return
		end
	end

	local function watchDexReferences()
		local function fn59()
			local str3 = "Rbx"

			for i = 1, math.random(10, 16) do
				local n108 = math.random(1, 62)
				str3 ..= ("abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"):sub(n108, n108)
			end

			return str3
		end

		local function fn60(arg, Parent)
			local RemoteEvent = Instance.new("RemoteEvent")
			RemoteEvent.Name = fn59()
			RemoteEvent.Parent = Parent
			local RemoteEvent_1 = Instance.new("RemoteEvent")
			arg.bait = RemoteEvent
			arg.hidden = RemoteEvent_1
			task.wait(0.4)
			pcall(RemoteEvent.Destroy, RemoteEvent)
			pcall(RemoteEvent_1.Destroy, RemoteEvent_1)
		end

		local function fn61(arg)
			arg.lateTable = {}
			arg.lateProxy = newproxy()
			local RemoteEvent = Instance.new("RemoteEvent")
			pcall(RemoteEvent.Destroy, RemoteEvent)
			arg.lateInstance = RemoteEvent
		end

		local function fn62()
			task.wait(2.5)

			for i = 1, 32 do
				local tbl13 = { 1, 2, 3, 4, 5, "pulse" }
			end

			task.wait(2.5)
		end

		local function fn63(arg)
			return (((arg.hidden == nil) and (arg.lateTable == nil)) and (arg.lateProxy == nil)) and (arg.lateInstance == nil)
		end

		task.spawn(function()
			local ReplicatedStorage = game:GetService("ReplicatedStorage")
			local DexV2 = getCheck("DexV2")
			local n113 = tonumber(DexV2.ScanInterval) or 4
			local n114 = tonumber(DexV2.ConfirmationRounds) or 2
			local n115 = 0

			while true do
				if stopped then
					return
				else
					task.wait(n113)
					if stopped then
						break
					end
					local obj = setmetatable({}, { __mode = "v" })
					fn60(obj, ReplicatedStorage)
					task.wait(0.2)
					if stopped then
						return
					end
					fn61(obj)
					fn62()
					if stopped then
						return
					end

					if fn63(obj) then
						if obj.bait ~= nil then
							fn61(obj)
							fn62()

							if not stopped and fn63(obj) then
								local bait = obj.bait

								if bait ~= nil then
									n115 += 1
									pcall(bait.Destroy, bait)

									if n114 <= n115 then
										n115 = 0
										report("0x6001")
									end
								else
									n115 = 0
								end
							end
						else
							n115 = 0
						end
					end

					continue
				end
			end
		end)
	end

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
		{ tool = "FatesAdmin", names = { "GlobalChatLogs", "GlobalChatLogMessage", "HttpLogs" } },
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
		{ tool = "Azure", needed = 2, names = { "window_toggle", "dropdown_lbl", "section_lbl" } },
		{ tool = "Bracket", needed = 2, names = { "outlinecore", "tabbar", "groupboxoutline" } },
		{
			tool = "Sirius",
			needed = 2,
			names = { "CustomScriptPrompt", "SecurityPrompt", "ModeratorDetectionPrompt" },
		},
		{ tool = "VapeV4", needed = 2, names = { "ScaledGui", "ClickGui", "HudGui" } },
		{ tool = "VapeUILib", needed = 2, names = { "ui", "TabHold", "DragFrame", "TabFolder" } },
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

	local function watchCoreGui()
		local CollectionService = nil
		local game_ = game
		local str3 = "CoreGui >> "
		local tbl16 = {}
		local flag9 = false

		local function fn60()
			return flag9 or stopped or leaving
		end

		local function fn61(arg)
			local ok, result = pcall(function()
				return game:GetService(arg)
			end)

			local v = ok and result or nil
			return v
		end

		local function fn62(arg)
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

		local function fn63()
			local CoreGui = fn61("CoreGui")

			if CoreGui then
				game_ = CoreGui
				local v = fn62({ "GuiBase2d#zInit0" })

				if not v then
					game_ = game
				else
					pcall(v.Destroy, v)
					str3 = ""
				end

				return
			end
		end

		local function fn64()
			for _, v in tbl16 do
				pcall(v.Destroy, v)
			end

			table.clear(tbl16)
		end

		local function fn65(arg, arg2)
			if not fn60() then
				if arg2 then
					flag9 = true
					fn64()
				end

				local v = report
				local str4

				if not arg2 then
					str4 = "0x1026"
				else
					str4 = "0x1025"
				end

				v(str4 .. " [CS] " .. arg)
				return
			end
		end

		local function fn66(arg, arg2)
			if not string.find(arg2, "^[%w_%-]+$") then
				return string.format('%s%s[Name = "%s"]', str3, arg, arg2)
			end
			return str3 .. arg .. "#" .. arg2
		end

		local function fn67(arg)
			local tbl17 = {}

			for _, v in arg do
				local tbl18 = {}

				for _, v20 in v.names do
					table.insert(tbl18, {
						selector = fn66("GuiBase2d", v20) .. ", " .. fn66("Folder", v20),
						common = commonGuiNames[v20] == true,
						seen = false,
					})
				end

				table.insert(tbl17, { name = v.tool, needed = v.needed, parts = tbl18, seenCount = 0 })
			end

			return tbl17
		end

		local function fn68(arg, arg2, arg3)
			local tbl17 = {}

			for i = arg2, arg3 do
				for _, v in arg[i].parts do
					if not (v.common or v.seen) then
						table.insert(tbl17, v.selector)
					end
				end
			end

			return tbl17
		end

		local fn69 = nil

		fn69 = function(arg)
			if #arg == 0 or fn60() then
				return false
			end
			local flag10 = false
			local v = fn62(arg)

			if v then
				v.OnAdded = function()
					flag10 = true
				end

				task.wait(0.05)
				pcall(v.Destroy, v)
				task.wait()
			elseif #arg > 1 then
				local n122 = #arg // 2
				local v20 = fn69(table.move(arg, 1, n122, 1, {})) or fn69(table.move(arg, n122 + 1, #arg, 1, {}))
				return v20
			end

			return flag10
		end

		local function fn70(arg)
			local tbl17 = {}
			local fn71

			fn71 = function(arg2, arg3)
				if fn69(fn68(arg, arg2, arg3)) then
					if arg2 ~= arg3 then
						local n123 = math.floor((arg2 + arg3) / 2)
						fn71(arg2, n123)
						fn71(n123 + 1, arg3)
						return
					end

					table.insert(tbl17, arg[arg2])
					return
				end
			end

			fn71(1, #arg)
			return tbl17
		end

		local function fn71()
			local v = fn67(exploitGuis)
			local flag10 = false

			local function onAdded()
				if flag10 or fn60() then
					return
				end
				flag10 = true

				task.spawn(function()
					local v20 = fn70(v)[1]
					fn65(v20 and v20.name or "CoreGui Exploit Interface", true)
					flag10 = false
				end)
			end

			local fn72

			fn72 = function(arg)
				local v20 = fn62(arg)

				if not v20 then
					if #arg > 1 then
						local n129 = #arg // 2
						fn72(table.move(arg, 1, n129, 1, {}))
						fn72(table.move(arg, n129 + 1, #arg, 1, {}))
					end
				else
					table.insert(tbl16, v20)
					v20.OnAdded = onAdded
				end
			end

			fn72(fn68(v, 1, #v))
		end

		local function fn72()
			local v = fn67(exploitGuiGroups)
			local v20 = nil
			local flag10 = false
			local n124 = 0

			local function fn73()
				if v20 then
					local v21 = v20
					v20 = nil
					local v22 = table.find(tbl16, v21)

					if v22 then
						table.remove(tbl16, v22)
					end

					pcall(v21.Destroy, v21)
					return
				end
			end

			local function fn74()
				task.wait(0.15)
				local flag11 = false

				for _, v21 in fn70(v) do
					for _, v22 in v21.parts do
						if not v22.seen and fn69({ v22.selector }) then
							v22.seen = true
							v21.seenCount = v21.seenCount + 1
							flag11 = true
						end
					end

					if not (v21.needed <= v21.seenCount) then
						continue
					end
					fn73()
					fn65(v21.name, false)
					return nil
				end

				fn73()
				if fn60() or #fn68(v, 1, #v) == 0 then
					return nil
				end

				if not flag11 then
					n124 += 1
					if not (n124 >= 5) then
						return math.min(60, 10 * n124)
					end
					return nil
				end

				n124 = 0
				return 2
			end

			local fn75

			fn75 = function()
				local v21 = fn68(v, 1, #v)
				if #v21 == 0 or fn60() then
					return
				end
				v20 = fn62(v21)

				if v20 then
					table.insert(tbl16, v20)

					v20.OnAdded = function()
						if flag10 or fn60() then
							return
						end
						flag10 = true

						task.spawn(function()
							local v22 = fn74()

							if v22 then
								task.wait(v22)
								fn75()
							end

							flag10 = false
						end)
					end

					return
				end
			end

			fn75()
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
				CollectionService = fn61("CollectionService")
				if not CollectionService then
					return
				end
				fn63()
				fn71()
				task.wait()
				if stopped or leaving then
					fn64()
					return
				end
				fn72()
				return
			end
		end)
	end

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
		"VirtualUser",
		"VirtualInputManager",
	}

	local virtualInputServices = { VirtualUser = true, VirtualInputManager = true }

	local function watchStudioServices()
		local function fn61(arg)
			for _, v in { arg, arg .. "\0" } do
				local ok, result = pcall(game.FindService, game, v)
				if not ok or result == nil then
					continue
				end
				return true
			end

			return false
		end

		task.spawn(function()
			waitForConfig(8)

			if isCheckEnabled("SaveInstance") then
				local tbl18 = {}

				for _, v in studioServices do
					tbl18[v] = fn61(v) or virtualInputServices[v] and deviceClass ~= 1
				end

				while not stopped do
					task.wait(2)

					for k, v in studioServices do
						if not tbl18[v] and fn61(v) then
							tbl18[v] = true
							report("0x125603:" .. k)
						end
					end
				end

				return
			end
		end)
	end

	local function watchStackDepth()
		local folder = Instance.new("Folder")
		local n114 = 0
		local v = nil
		local n115 = 1
		local v20 = nil

		local function fn62()
			n114 += 1
			v20()
		end

		local v21 = nil

		local function fn63()
			n114 += 1
			v21()
		end

		local v22 = nil

		local function fn64()
			n114 += 1

			if n114 >= n115 then
				folder.Name = ""
			end

			v22()
		end

		local v23 = nil

		local function fn65()
			n114 += 1

			if n114 >= n115 then
				game:FindFirstChild("")
			end

			v23()
		end

		local function fn66(arg)
			n114 = 0
			pcall(arg)
			return n114
		end

		local function fn67(arg)
			if not (v < 200) then
				return math.abs(arg - v) > 50
			end
			return false
		end

		task.spawn(function()
			task.wait(5.5)
			local n119 = tonumber(getCheck("DeepStackGuard").ScanInterval) or 15
			local n120 = 0

			while not stopped do
				if not v then
					v = fn66(fn62)
					n115 = math.max(1, v - 250)
					task.wait(0.25)
				end

				task.wait(0.25)
				local str3

				if n120 % 3 ~= 0 then
					if n120 % 3 ~= 1 then
						str3 = fn67(fn66(fn65)) and "0x2009"
					else
						str3 = fn67(fn66(fn64)) and "0x2008"
					end
				else
					str3 = fn67(fn66(fn63)) and "0x2007"
				end

				n120 += 1

				if str3 then
					report(str3)
				end

				task.wait(n119)
			end

			pcall(folder.Destroy, folder)
		end)
	end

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
		gui = "RenderHost",
		actor = "RenderSync",
		script = "BaseCharacterController",
		event = "SyncSignal",
	}

	local function fnv1a(arg)
		local n122 = 2166136261

		for i = 1, #arg do
			local v = bit32.bxor(n122, string.byte(arg, i))
			local band = bit32.band
			n122 = bit32.band(bit32.band(v, 65535) * 16777619 + bit32.lshift(band(bit32.rshift(v, 16) * 16777619, 65535), 16), 4294967295)
		end

		return bit32.bxor(n122, bit32.rshift(n122, 16))
	end

	local function getSyncKeys()
		local v = string.gsub(tostring(game.JobId or ""), "^[0%-]+$", "")
		local str3 = tostring(game.PlaceId) .. "|" .. v
		local n122 = #syncHostNames
		return syncHostNames[fnv1a(str3 .. "|a") % n122 + 1], string.format("RbxCore%08x", fnv1a(str3 .. "|k"))
	end

	local function getSharedState(arg)
		local ok, result = pcall(function()
			local SharedTableRegistry = game:GetService("SharedTableRegistry")
			local sharedTable = SharedTableRegistry:GetSharedTable(arg)

			if SharedTable.size(sharedTable) == 0 then
				sharedTable = SharedTable.new({ init = 1, e = 1, d = 0, sig = 0, code = "" })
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
		local tbl20 = {}

		local function fn66(arg2)
			if arg2 then
				for _, v in arg2:GetDescendants() do
					if v:IsA("Actor") then
						table.insert(tbl20, v)
					end
				end

				return
			end
		end

		fn66(arg:FindFirstChild("PlayerScripts"))
		fn66(arg:FindFirstChild("PlayerGui"))
		fn66(game:GetService("ReplicatedFirst"))
		return tbl20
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

		for _, v in { "Enabled", "Deterrent", "Action" } do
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

		local v20 = arg2:FindFirstChild(syncChildNames.event)

		if v20 and v20:IsA("BindableEvent") then
			v20.Event:Connect(function()
				arg3("Bridge fired")
			end)
		end
	end

	local function watchRenderSync(arg)
		local v, v20 = getSyncKeys()
		local v21 = getSharedState(v20)
		local flag9 = false
		local flag10 = false
		local flag11 = false
		local flag12 = false
		local obj = setmetatable({}, { __mode = "k" })
		local obj2 = setmetatable({}, { __mode = "k" })

		local function fn68(arg2)
			if flag11 or stopped or leaving or not isCheckEnabled("RenderSync") or not arg.Parent then
				return
			end
			flag11 = true
			report("0x3032 [Tamper] RenderSync " .. arg2)
		end

		local function fn69(arg2)
			if flag12 or stopped or leaving or arg.Parent ~= playersService then
				return
			end
			flag12 = true
			report("0x4021 [Decoy] " .. arg2)
		end

		local function fn70(arg2)
			flag9 = true

			if not obj[arg2] then
				obj[arg2] = true

				arg2.AncestryChanged:Connect(function(child, parent)
					if not parent or not arg2:IsDescendantOf(game) then
						fn68("Actor removed")
					end
				end)

				arg2.Destroying:Connect(function()
					fn68("Actor destroyed")
				end)

				arg2.ChildRemoved:Connect(function(child)
					if child:IsA("LocalScript") then
						fn68("script removed")
					end
				end)

				arg2:GetAttributeChangedSignal("SyncActive"):Connect(function()
					if not flag10 and arg2:GetAttribute("SyncActive") == false then
						fn68("disabled")
					end
				end)

				for _, v22 in arg2:GetChildren() do
					if v22:IsA("LocalScript") then
						v22:GetPropertyChangedSignal("Enabled"):Connect(function()
							if not v22.Enabled then
								fn68("script disabled")
							end
						end)

						v22.Destroying:Connect(function()
							fn68("script destroyed")
						end)
					end
				end

				return
			end
		end

		local function fn71(arg2)
			if not flag9 or not arg2:IsA("ScreenGui") or obj2[arg2] then
				return
			end
			obj2[arg2] = true

			task.spawn(function()
				local v22 = arg2:WaitForChild(syncChildNames.actor, 10)

				if
					v22
					and v22:IsA("Actor")
					and v22:WaitForChild(syncChildNames.script, 10)
					and v22:WaitForChild(syncChildNames.event, 10)
				then
					watchDecoyActor(arg2, v22, fn69)
				end
			end)
		end

		local function fn72()
			local RenderSync = isCheckEnabled("RenderSync")
			local flag13 = getCheck("RenderSync").ConsoleMessage == true and not debugMode

			if v21 then
				pcall(function()
					local e

					if not RenderSync then
						e = 0
					else
						e = 1
					end

					v21.e = e
					local d

					if not flag13 then
						d = 0
					else
						d = 1
					end

					v21.d = d
					v21.init = 1
				end)
			end

			flag10 = true

			for _, v22 in findActors(arg) do
				if v22.Name == v then
					fn70(v22)

					pcall(function()
						v22:SetAttribute("SyncActive", RenderSync)
						v22:SetAttribute("StrictMode", flag13)
					end)
				end
			end

			flag10 = false
			local playerGui = arg:FindFirstChild("PlayerGui")
			local v22

			if not playerGui then
				v22 = nil
			else
				v22 = playerGui:FindFirstChild(syncChildNames.gui)
			end

			if v22 then
				fn71(v22)
			end
		end

		onConfigApplied = fn72

		local function fn73(child)
			if child:IsA("Actor") and child.Name == v or child:IsA("ScreenGui") and child.Name == syncChildNames.gui then
				fn72()
			end
		end

		for _, v22 in { "PlayerScripts", "PlayerGui" } do
			local v23 = arg:FindFirstChild(v22)

			if v23 then
				v23.ChildAdded:Connect(fn73)
			end
		end

		local n133 = os.clock() + 15

		while #findActors(arg) == 0 and os.clock() < n133 do
			task.wait(0.25)
		end

		fn72()

		if v21 then
			local result

			while true do
				if flag11 or stopped or leaving then
					return
				else
					task.wait(0.5)
					local ok, result2

					ok, result2, result = pcall(function()
						return v21.sig, v21.code
					end)

					if not ok or result2 ~= 1 then
						continue
					end

					pcall(function()
						v21.sig = 0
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

	local function startRenderSyncWatch()
		task.spawn(function()
			local localPlayer = playersService.LocalPlayer

			if localPlayer then
				watchRenderSync(localPlayer)
			end
		end)
	end

	local injectionSignatures = {
		{
			setting = "GlobalInjections",
			report = "Potassium Injection",
			needed = 8,
			surest = "langiSmsP noitcennoCmsP",
			names = "langiSmsP noitcennoCmsP tekcaPteNkaR yxorPotorP neddihkcatstes daerhtruosi dekoohnoitcnufsi srotcadeteledteg srotca_deteled_teg sdaerhtrotcateg daerht_no_nur lennahc_mmoc_etaerc lennahc_mmoc_teg vnetteg tsildeppetsrednerteg ofnistnemugralangisteg tsiletihwlangisteg epytgalffteg noitarudtpmorpytimixorpteg noitarudtpmorpytimixorptes lavpsbteg dcpteg eltitteselosnocr kcabllac_toor_teg daerht_lanigiro_teg daerht_kooh_si kooh_dnes_dda kooh_dnes_evomer kooh_eviecer_dda kooh_eviecer_evomer edocetybpmud sdaerhtllateg",
		},
		{
			setting = "GlobalInjections",
			report = "Volcano Injection",
			needed = 8,
			surest = "onacloVsI dedaoL_onacloV noitcnufonaclovsi",
			names = "onacloVsI dedaoL_onacloV noitcnufonaclovsi rotucexetahw elbaytreporptes daerhtnwosi elbaetacilperlangissi tessamotsucnys xdidnifg tsixelif tsixeredlof vneftegd tpircseueuqdda tpircstropeletdda tpircseueuqraelc tpircstropeletraelc",
		},
		{
			setting = "GlobalInjections",
			report = "Velocity Injection",
			needed = 8,
			surest = "tuoyal_langis_ecrofeturb",
			names = "tuoyal_langis_ecrofeturb diepytytreporpteg tsiletihwlangisteg erusolccmotsucsi daerhtrotcateg sdaerhtrotcateg sdaerht_rotca_teg daerht_no_nur daerhtnonur langisrefed tsildeppetsrednerteg kcatsllacteg reniatnoclabolg noitcnufecalper erusolclwen lellarapni",
		},
		{
			setting = "GlobalInjections",
			report = "Madium Injection",
			needed = 8,
			surest = "langiSmuidaM noitcennoCmuidaM",
			names = "langiSmuidaM noitcennoCmuidaM rehctaWyrotceriD etaidemmIgniwarD ecruoSporDgarDnigeB daolyaPporDgarDtpeccA retliFtnuoCgrA retliFepyTatadresU retliFemaNecnatsnI retliFepyTecnatsnI llac_enilopmart dekoohotorpsi otorperotser otorpkooh noitcennoctpircsemagsi noitcennocgnitiawsi langiserifc ehcacecnatsniteg",
		},
		{
			setting = "GlobalInjections",
			report = "Xeno Injection",
			needed = 3,
			surest = "lno.onex//:sptth hsaHnoisreVtneilCemaGxolboR",
			names = "lno.onex//:sptth hsaHnoisreVtneilCemaGxolboR sserddaecnatsniteg snoitcnufecnatsniteg slangistpircsxbrteg yortsedelosnocr",
		},
		{
			setting = "GlobalInjections",
			report = "Exploit Injection",
			needed = 12,
			names = "dohtemllacemanteg dohtemllacemantes tpircsgnillacteg hsahtpircsteg langiserif langisetacilper etacilperlangisnac elbatpircstes elbatpircssi draobpilctes erusolccwensi tropeletnoeueuq tropelet_no_eueuq eueuqtropeletraelc ylnodaerekam etaercelosnocr renwokrowtensi pacspftes pacspfteg rotca_no_nur ytreporprednertes ytreporprednerteg ehcacwardraelc jborednersi ytreporpneddihteg ytreporpneddihtes iuhteg eulavkcabllacteg rotcetedkcilcerif tseretnihcuoterif tpmorpytimixorperif secnatsnierapmoc ytitnedidaerhtteg ytitnedidaerhttes daerhtmorftpircsteg erusolclsi erusolccsi vnesteg sserpmoc4zl sserpmoced4zl lerevomesuom kcilc1esuom evitcaxbrsi draobpilcxbrtes noitcnuferotser",
		},
		{
			setting = "InfiniteYield",
			report = "Infinite Yield in memory",
			needed = 8,
			names = "klawtropelet deepsylfemarfc ylfemarfcnu ylfelcihevon ylfelcihevnu deepsylfelcihev tropeletitnatneilc kcikitnatneilc tniopyawotklawdnifhtap stniopyawemagraelc stpmorpytimixorptnatsninu stimiltpmorpytimixorpon stimilrotcetedkcilcon lootropeletneewt rewoppmujpoolnu ecnaraepparahcraelc desuapyalpemagitnanu emanssalceteledrahc noitisopmaceerfyfiton noitisopmaceerfypoc iugdraobllibonpoolnu loottcificepsevomerraelc",
		},
	}

	local NAME_IN_MEMORY = 1
	local NAME_NEW = 2
	local PROBE_RETRY = 3
	local PROBE_UNCLEAR = 4
	local probeBuffer = buffer.create(64)

	local function probeName(arg)
		local heapKilobytes = gcinfo()
		local count = 0

		repeat
			buffer.create(8)
			count += 1
		until (gcinfo() ~= heapKilobytes) or (count > 90)

		local heapKilobytes_1 = gcinfo()
		if heapKilobytes_1 ~= (heapKilobytes + 1) then
			return PROBE_RETRY
		end
		buffer.create(1000)
		if gcinfo() ~= heapKilobytes_1 then
			return PROBE_RETRY
		end
		buffer.readstring(probeBuffer, 0, arg)
		local heapKilobytes = gcinfo()
		buffer.create(8)
		local heapKilobytes_2 = gcinfo()
		return if heapKilobytes == (heapKilobytes_1 + 1)
			then NAME_NEW
			else if (heapKilobytes == heapKilobytes_1) and (heapKilobytes_2 == (heapKilobytes_1 + 1))
				then NAME_IN_MEMORY
				else PROBE_UNCLEAR
	end

	local function probeNameWithRetry(arg)
		local n140 = 3

		for i = 1, 12 do
			n140 = probeName(arg)
			if n140 == 3 then
				continue
			end
			break
		end

		return n140
	end

	local function probeReversedName(arg)
		local n140 = #arg

		for i = 1, n140 do
			buffer.writeu8(probeBuffer, n140 - i, string.byte(arg, i))
		end

		return probeNameWithRetry(n140)
	end

	local function isProbeReliable()
		local n140 = 0

		for i = 1, 8 do
			for i2 = 0, 15 do
				buffer.writeu8(probeBuffer, i2, math.random(97, 122))
			end

			local v = probeNameWithRetry(16)
			if v == 1 then
				return false
			end

			if v == 2 then
				n140 += 1
			end

			continue
		end

		return n140 >= 4
	end

	local function findNamesInMemory(arg)
		if not isProbeReliable() then
			return nil
		end
		local tbl21 = {}

		for k, v in arg do
			if probeReversedName(v) == 1 then
				table.insert(tbl21, v)
			end

			if k % 12 == 0 then
				task.wait()
			end
		end

		local v

		if not isProbeReliable() then
			v = nil
		else
			v = tbl21
		end

		return v
	end

	local function newGcCanary()
		return (setmetatable({ {} }, { __mode = "v" }))
	end

	local function waitForGc()
		for i = 1, 2 do
			local v = newGcCanary()

			repeat
				task.wait(0.5)
			until v[1] == nil or stopped or leaving
		end
	end

	local function matchSignature(arg)
		local v = string.split(arg.names, " ")

		for i = 1, 3 do
			v = findNamesInMemory(v)
			if not v or #v < arg.needed then
				return 0
			end

			if i < 3 then
				waitForGc()
			end
		end

		local flag9

		if not arg.surest then
			flag9 = true
		else
			flag9 = false

			for _, v21 in string.split(arg.surest, " ") do
				flag9 = flag9 or table.find(v, v21) ~= nil
			end
		end

		if flag9 then
			return #v
		end
		return 0
	end

	local function scanMemoryForInjections()
		task.spawn(function()
			waitForConfig(3)
			local tbl21 = {}

			while not (stopped or leaving) do
				for _, v in injectionSignatures do
					if not tbl21[v.setting] and isCheckEnabled(v.setting) then
						local v21 = matchSignature(v)

						if v21 > 0 then
							tbl21[v.setting] = true
							report(string.format("%s (%d names)", v.report, v21))
						end
					end
				end

				waitForGc()
				task.wait(30)
			end
		end)
	end

	local function checkDebugInfo(arg, arg2)
		local v = debug.info(arg, "s")
		local v21 = debug.info(arg, "l")
		local v22 = debug.info(arg, "n")
		local v23 = debug.info(arg, "f")
		local v24 = debug.info(arg, "s\000z")
		local v25 = debug.info(arg, "l\000z")
		local v26 = debug.info(arg, "n\000z")
		local v27 = debug.info(arg, "f\000slna")
		local v28, v29, v30, _, _, v31 = debug.info(arg, "slnaf")
		if ((v ~= "[C]") or (v24 ~= "[C]")) or (v28 ~= "[C]") then
			return false, arg2 .. " src tamper"
		end
		if ((v21 ~= -1) or (v25 ~= -1)) or (v29 ~= -1) then
			return false, string.format("%s l=%s/%s/%s", arg2, tostring(v21), tostring(v25), (tostring(v29)))
		end
		if (v22 ~= v26) or (v22 ~= v30) then
			return false, string.format("%s name mismatch (%s|%s|%s)", arg2, tostring(v22), tostring(v26), (tostring(v30)))
		end
		if (not rawequal(v23, arg) or not rawequal(v27, arg)) or not rawequal(v31, arg) then
			return false, arg2 .. " closure ref mismatch"
		end
		return true
	end

	local function getErrorHandlerDepth(arg)
		local function v(callback)
			local n144 = 0
			xpcall(callback, function()
				for index = 1, 20 do
					if pcall(getfenv, index) then
						n144 = index
					end
				end
			end)
			return n144
		end
		local subtrahend = v(function()
			error("zref")
		end)
		return v(arg) - subtrahend
	end

	local function getGameMetamethods()
		local function G(callback)
			local v
			xpcall(callback, function()
				v = debug.info(2, "f")
			end)
			return v
		end
		return G(function()
			return game:QwzNc()
		end),
			G(function()
				return game.QwzIdx
			end),
			(G(function()
				game.QwzIdx = 1
			end))
	end

	local function fireServerAcceptsBadArgs(list)
		local RemoteEvent = Instance.new("RemoteEvent")
		local Success = pcall(function()
			RemoteEvent:FireServer(1, table.unpack(list))
		end)
		local Success_1 = pcall(function()
			RemoteEvent:FireServer(table.unpack(list))
		end)
		RemoteEvent:Destroy()
		return Success or Success_1
	end

	local function checkGcInfo()
		if type(collectgarbage) == "function" then
			local count = 0
			local n144 = 0
			local n145 = 0
			for _ = 1, 3 do
				local heapKilobytes = gcinfo()
				local Success, Result = pcall(collectgarbage, "count")
				if (Success and (type(Result) == "number")) and (math.abs(Result - heapKilobytes) > 256) then
					count += 1
					n144 = heapKilobytes
					n145 = Result
				end
			end
			if count >= 3 then
				return false, string.format("gcinfo/collectgarbage desync (g=%d cg=%d)", n144, n145)
			end
		end
		local flag9 = false
		if type(buffer) == "table" then
			flag9 = false
			if type(buffer.create) == "function" then
				flag9 = type(buffer.len) == "function"
			end
		end
		local function v()
			local heapKilobytes = gcinfo()
			if flag9 then
				local buf = buffer.create(524288)
				local heapKilobytes_1 = gcinfo()
				return if buffer.len(buf) > 0 then heapKilobytes_1 - heapKilobytes else nil
			end
			local array = table.create(32768, 1)
			local heapKilobytes_1 = gcinfo()
			return if #array > 0 then heapKilobytes_1 - heapKilobytes else nil
		end
		local n144 = 0
		for _ = 1, 3 do
			local Success, Result = pcall(v)
			if (not Success or (Result == nil)) or (math.abs(Result) >= 64) then
				return true
			end
			n144 = Result
		end
		return false, string.format("clamped/frozen gcinfo delta (last=%dKB)", n144)
	end

	local function watchProxyHooks()
		local tbl21 = {}

		local function fn84(arg, arg2)
			if not tbl21[arg] then
				tbl21[arg] = true
				report("[Proxy-Hook] ProxyHookGuard: " .. arg2)
			end
		end

		local function fn85()
			local ok, result, result2, result3 = pcall(getGameMetamethods)

			if not ok then
				fn84("DebugInfo", "debug.info Tampering (runtime error: " .. tostring(result) .. ")")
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
					{ label = "mt.namecall", fn = result },
					{ label = "mt.index", fn = result2 },
					{ label = "mt.newindex", fn = result3 },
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
					fn84("DebugInfo", "debug.info Tampering (" .. tostring(result5) .. ")")
					return
				end

				fn84("DebugInfo", "debug.info Tampering (runtime error: " .. tostring(result4) .. ")")
				return
			end
		end

		local function fn86()
			return game:IsA()
		end
		local function fn87()
			return game.QwzProbe
		end

		task.spawn(function()
			while not (configReceived or stopped or leaving) do
				task.wait(0.2)
			end

			if stopped or leaving or not isCheckEnabled("ProxyHookGuard") then
				return
			end
			local v = getErrorHandlerDepth(fn86)
			local v21 = getErrorHandlerDepth(fn87)
			local v22 = table.create(7995, 1)
			table.insert(v22, { [{}] = 1 })
			task.wait(2.5)
			local n149 = 0
			local n150 = 0

			while not (stopped or leaving) do
				n149 += 1
				fn85()
				local v23 = getErrorHandlerDepth(fn86)
				local v24 = getErrorHandlerDepth(fn87)

				if v23 ~= v or v24 ~= v21 then
					fn84("StackDepth", string.format("xpcall StackDepth Tampering (nc=%d/%d idx=%d/%d)", v23, v, v24, v21))
				end

				if n149 >= 2 then
					if fireServerAcceptsBadArgs(v22) then
						fn84("Bridge", "FireServer C++ Bridge Hook")
					end

					local v25, v26 = checkGcInfo()

					if not v25 then
						n150 += 1

						if n150 >= 4 then
							fn84("GcInfo", "Frozen/Hooked gcinfo() (" .. tostring(v26) .. ")")
						end
					else
						n150 = 0
					end
				end

				task.wait(10)
			end
		end)
	end

	local function newTrapProxy()
		local flag9 = false

		local function index()
			flag9 = true
		end

		local proxy = newproxy(true)
		local v = getmetatable(proxy)
		v.__index = index
		v.__newindex = index
		v.__namecall = index
		v.__call = index

		v.__tostring = function()
			flag9 = true
			return "TrapProxy"
		end

		local function fn85()
			return flag9
		end

		return proxy, fn85
	end

	local function callWithEnvCheck(callback, arg)
		local env = getfenv(1)
		local v
		return xpcall(callback, function()
			local env_1 = getfenv(1)
			for index = 2, 5 do
				local Success, Result = pcall(getfenv, index)
				if not Success then
					return
				end
				if
					(((type(Result) == "table") and not rawequal(Result, env)) and not rawequal(Result, env_1))
					and ((rawget(Result, "hookfunction") ~= nil) or (rawget(Result, "getgenv") ~= nil))
				then
					v = index
					return
				end
			end
		end, arg),
			v
	end

	local function watchRemoteAndKickHooks()
		local localPlayer = playersService.LocalPlayer or playersService.PlayerAdded:Wait()
		local remoteEvent = Instance.new("RemoteEvent")
		remoteEvent.Name = "ProxyDecoy"
		local n144 = 2
		local tbl21 = { dbg = 0, fs = 0, kick = 0, ncBlock = 0 }
		local tbl22 = {}

		local function fn87(arg, arg2, arg3)
			if arg2 then
				tbl21[arg] = tbl21[arg] + 1

				if n144 <= tbl21[arg] and not tbl22[arg] then
					tbl22[arg] = true
					pcall(report, "[Proxy-Hook] ProxyHookGuard: " .. arg3)
				end

				return
			end

			tbl21[arg] = 0
		end

		local function fn88()
			return debug.info(1, "f")
		end

		local function fn89()
			local ok, result = pcall(fn88)
			local flag9 = not ok or not rawequal(result, fn88)
			local str3

			if not ok then
				str3 = " err=" .. tostring(result)
			else
				str3 = ""
			end

			local ok2, result2, result3 = pcall(callWithEnvCheck, function()
				return debug.info(1, "Z")
			end)
			if not ok2 then
				str3 ..= " chkErr=" .. tostring(result2)
				result2 = true
				result3 = true
			end

			fn87(
				"dbg",
				flag9 or result3 or result2,
				string.format("debug.info tamper (shift=%s env=%s supp=%s%s)", tostring(flag9), tostring(result3), tostring(result2), str3)
			)
		end

		local function fn90(arg, arg2, arg3)
			local v, v21 = newTrapProxy()
			local v22, v23 = callWithEnvCheck(arg3, v)
			local v24 = v21()
			local v25 = fn87
			local v26 = arg
			local v27 = v24 or v22 or v23
			local tostring_ = tostring
			v25(v26, v27, string.format("%s hook (tripped=%s supp=%s env=%s)", arg2, tostring(v24), tostring(v22), tostring_(v23)))
		end

		local function fn91()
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
			local v = fn87
			local str3 = "ncBlock"
			local v21 = ok or ok2 or connected
			local tostring_ = tostring
			v(
				str3,
				v21,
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
			local n153 = tonumber(ProxyHookGuard.ScanInterval) or 10
			n144 = tonumber(ProxyHookGuard.ConfirmationRounds) or 2

			while not stopped do
				fn89()

				fn90("fs", "FireServer", function(arg)
					return remoteEvent.FireServer(arg)
				end)

				fn90("kick", "LocalPlayer.Kick", function(arg)
					return localPlayer.Kick(arg)
				end)

				fn91()
				task.wait(math.max(1.5, n153))
			end
		end)
	end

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
			local tbl23 = {}

			for i = 1, 300 do
				tbl23 = { tbl23 }
			end

			while true do
				task.wait(5)

				if isCheckEnabled("RemoteSpy") then
					local v = gcinfo()

					pcall(function()
						remoteEvent:FireServer(tbl23)
					end)
					local n151 = gcinfo() - v
					if not (n151 > 64) then
						continue
					end
					report(string.format("[Sys] Universal RemoteSpy Detected via GC Spike (+%d KB)", n151))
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
					localScript.Name = "FrameworkWorker" .. math.random(1000, 9999)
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

		local tbl23 = {
			[Enum.KeyCode.RightShift] = true,
			[Enum.KeyCode.Insert] = true,
			[Enum.KeyCode.Delete] = true,
			[Enum.KeyCode.End] = true,
		}

		local n147 = 0
		local n148 = 0
		local flag9 = false

		local function fn93()
			local localPlayer = initialLocalPlayer or playersService.LocalPlayer

			if localPlayer then
				local playerGui = localPlayer:FindFirstChildOfClass("PlayerGui") or localPlayer:WaitForChild("PlayerGui", 5)

				if playerGui then
					local function fn94()
						n147 = os.clock()
					end

					playerGui.DescendantAdded:Connect(fn94)
					playerGui.DescendantRemoving:Connect(fn94)
					return
				end

				return
			end
		end

		local function fn94()
			local flag10 = pcall(function()
				return UserInputService:GetFocusedTextBox() ~= nil
			end) and UserInputService:GetFocusedTextBox() ~= nil
			return flag10
		end

		local function fn95()
			return Stats.UI2DTriangleCount
		end

		local function fn96(input, gameProcessed)
			if gameProcessed or not tbl23[input.KeyCode] or fn94() then
				return
			end
			local ok, result = pcall(fn95)
			if not ok or type(result) ~= "number" or result <= 0 then
				return
			end
			task.wait()
			task.wait()

			if not (os.clock() - n147 < 0.15) then
				local ok2, result2 = pcall(fn95)
				if not ok2 or type(result2) ~= "number" then
					return
				end
				local UI2DTriangles = getCheck("UI2DTriangles")
				local n157 = tonumber(UI2DTriangles.MinDelta) or 1200
				local n158 = tonumber(UI2DTriangles.MaxDelta) or 4500
				local n159 = tonumber(UI2DTriangles.RequiredViolations) or 3
				local n160 = result2 - result

				if not (n157 <= n160) or not (n160 <= n158) then
					if not flag9 then
						flag9 = true
					else
						n148 = 0
					end
				else
					n148 += 1
					flag9 = false

					if n159 <= n148 then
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
			pcall(fn93)
			UserInputService.InputBegan:Connect(fn96)
		end)
	end

	local function getThrowingFunction(arg)
		local v = nil

		xpcall(arg, function()
			v = debug.info(2, "f")
		end)

		return v
	end

	local restrictedCalls = {
		{ service = "MarketplaceService", method = "GetRobuxBalance" },
		{ service = "HttpRbxApiService", method = "GetAsyncFullUrl" },
		{ service = "HttpService", method = "RequestInternal" },
	}

	local expectedErrors = {
		"lacking capability",
		"lacking permission",
		"cannot call",
		"cannot access",
		"not a valid",
		"missing or nil",
		"missing argument",
		"unable to cast",
		"not creatable",
		"not available",
		"invalid argument",
		"is disabled",
	}

	local function checkRestrictedCalls()
		for _, v in restrictedCalls do
			local ok, result = pcall(function()
				return game:GetService(v.service)[v.method]((game:GetService(v.service)))
			end)

			if not ok then
				if not containsAny(string.lower(tostring(result)), expectedErrors) then
					report("0x5002 " .. v.method .. ": " .. tostring(result):sub(1, 100))
				end
			else
				report("0x5001 " .. v.method)
			end
		end
	end

	local function overflowsCStack(callback)
		for _ = 1, 198 do
			callback = coroutine.wrap(callback)
		end
		local Success, Result = pcall(callback)
		return not Success and (string.find(tostring(Result), "C stack overflow", 1, true) ~= nil)
	end

	local nativeFireServer = Instance.new("RemoteEvent").FireServer
	local fireServerBaselineOk = false

	local function checkFireServerHook()
		if not overflowsCStack(math.abs) then
			if overflowsCStack(nativeFireServer) then
				if fireServerBaselineOk then
					report("0x5003")
				end
			else
				fireServerBaselineOk = true
			end

			return
		end
	end

	local probeEvent = Instance.new("BindableEvent")

	local function checkBindableEnvLeak()
		local proxy = newproxy(true)

		getmetatable(proxy).__tostring = function()
			for index = 1, 20 do
				local Success, Result = pcall(getfenv, index)
				if (Success and (type(Result) == "table")) and Result.getgenv then
					report("0x5004")
					break
				end
			end

			return ""
		end

		probeEvent:Fire({ [proxy] = {} })
	end

	local function checkSignalIndexHook()
		local v = getThrowingFunction(function()
			return workspace.ChildAdded.Qwz
		end)

		if v and pcall(v) then
			report("0x5005")
		end
	end

	local function checkPropertySpoof()
		local humanoid = Instance.new("Humanoid")
		local walkSpeed = math.random(20, 90) + 0.25
		local jumpPower = math.random(20, 90) + 0.5
		humanoid.UseJumpPower = true
		humanoid.WalkSpeed = walkSpeed
		humanoid.JumpPower = jumpPower

		if humanoid.WalkSpeed ~= walkSpeed or humanoid.JumpPower ~= jumpPower then
			report("0x5006")
		end

		humanoid:Destroy()
	end

	local function checkRemoteArgumentSpy()
		local flag10 = false
		local proxy = newproxy(true)

		getmetatable(proxy).__tostring = function()
			flag10 = true
			return ""
		end

		local remoteEvent = Instance.new("RemoteEvent")

		pcall(function()
			remoteEvent:FireServer(proxy)
		end)

		remoteEvent:Destroy()

		if flag10 then
			report("0x5007")
		end
	end

	local function runIntegrityChecks()
		local tbl25 = {
			{ setting = "RestrictedCalls", run = checkRestrictedCalls },
			{ setting = "SignalHook", run = checkFireServerHook },
			{ setting = "ClosureIntegrity", run = checkBindableEnvLeak },
			{ setting = "SignalHook", run = checkSignalIndexHook },
			{ setting = "PropertySpoof", run = checkPropertySpoof },
			{ setting = "RemoteSpy", run = checkRemoteArgumentSpy },
		}

		task.spawn(function()
			waitForConfig(4)

			while not (stopped or leaving) do
				for _, v in tbl25 do
					if isCheckEnabled(v.setting) then
						pcall(v.run)
					end

					task.wait(0.5)
				end

				task.wait(5)
			end
		end)
	end

	local function watchSaveInstance()
		local tbl25 = { "MaterialService", "SoundService", "StarterPack", "LocalizationService", "ReplicatedFirst" }
		local tbl26 = { "TestService", "ProximityPromptService" }
		local tbl27 = {}

		local function fn103()
			for _, val in { tbl25, tbl26 } do
				for _, val in val do
					local BoolValue = Instance.new("BoolValue")
					BoolValue.Name = "Rbx" .. math.random(100000, 999999)
					BoolValue.Parent = game:GetService(val)
					tbl27[val] = BoolValue.Name
				end
			end
		end

		local function fn104(arg)
			for _, val in { tbl25, tbl26 } do
				for _, val in val do
					arg[val] = game:GetService(val):FindFirstChild(tbl27[val])
				end
			end
		end

		local function fn105(arg, arg2)
			return arg[arg2] ~= nil
		end

		local function fn106()
			return (setmetatable({ {} }, { __mode = "v" }))
		end

		local function fn107()
			local obj = setmetatable({}, { __mode = "v" })
			fn104(obj)

			for i = 1, 2 do
				local v = fn106()

				repeat
					task.wait(0.25)
				until v[1] == nil or stopped or leaving
			end

			for _, v in tbl25 do
				if fn105(obj, v) then
					continue
				end
				return false
			end

			return not fn105(obj, tbl26[1]) and not fn105(obj, tbl26[2])
		end

		task.spawn(function()
			waitForConfig(6)

			if isCheckEnabled("SaveInstance") then
				fn103()
				local n160 = 0

				while not (stopped or leaving) do
					if not fn107() then
						n160 = 0
					else
						n160 += 1
					end

					if n160 == 2 then
						report("0x5009")
					end

					task.wait(1)
				end

				return
			end
		end)
	end

	local function startCheck(arg, arg2)
		task.spawn(function()
			while not configReceived do
				task.wait(0.2)
			end

			if isCheckEnabled(arg) then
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

	if playersService then
		watchGetgenvWrites()
		plantSerializerTrap()
		plantDecoyConfigs()
		plantEnvironmentTraps()
		startRetentionAndCoreWatch()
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
			watchProxyHooks()
			watchRemoteAndKickHooks()
		end)

		startCheck("DexV2", watchDexReferences)
		startCheck("TimingExplorer", watchExplorerTiming)
		watchRemoteSpyGcSpike()
		watchGcViewerGlobals()
		watchSandboxedProperty()
		watchSimpleSpyGlobals()
		watchCriticalInstances()
		watchMenuKeyTriangles()
		runIntegrityChecks()
		watchSaveInstance()
		reconnectWhenSilent()
		return
	end

	return
end

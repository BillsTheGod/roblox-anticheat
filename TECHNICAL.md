# How it works

`A:123` and `B:123` are line numbers in [`A.luau`](A.luau) and [`B.luau`](B.luau). Snippets are shortened, with some variables renamed. Names in the code may not be the original ones.

1. [Start-up and heartbeat](#1-start-up-and-heartbeat)
2. [Executor detection](#2-executor-detection)
3. [Hubs, UI libraries and tools](#3-hubs-ui-libraries-and-tools)
4. [Other checks](#4-other-checks)
5. [Reporting](#5-reporting)

## 1. Start-up and heartbeat

The script sets its own parent to nil and leaves a decoy script in its place (A:47, B:62). It then asks the server for its settings, so each game can choose which checks are on.

| | A | B |
|---|---|---|
| Shared folder | `SharedCore` | `RigShared` |
| Remotes folder | `NetworkCore` | `RigSignals` |
| Reports and handshake | `ZA` | `StateChanged` |
| Heartbeat | `ZH` | `PoseUpdated` |

A heartbeat is sent every 2 seconds, with a counter and answers to a server challenge (A:2131, B:1806):

```lua
op = config.Opcodes.Heartbeat,
Step = heartbeatStep,
StepSig = bit32.bxor(heartbeatStep, 520522) * 13,
ServerTimeToken = bit32.bxor(math.floor(workspace:GetServerTimeNow()), 99405397) * 31 + 17,
ChallengeResponse = computeChallengeResponse(challenge),
TierSignature = computeTierSignature(challenge),
TrapPayload = makeRemoteSpyTrap(), -- reports if a remote spy tries to read it
```

This lets the server notice when the script stops running.

In version A, the client and server exchange keys and then encrypt everything with a modified RC4 (A:1397). Each packet also has a `proof` value calculated from the previous one, so a missing packet can be noticed. In version B this code is in `RigCodec` and `RigChannel`.

## 2. Executor detection

Luau keeps one copy of each short string, so creating one that already exists uses no extra memory. The script fills memory until it is one small table away from the next KB, creates the names it is looking for, and checks if `gcinfo()` moved. It never touches the executor itself.

Version B tests four names at a time (B:4239):

```lua
local function probeNames(names, tablesPerKb)
    local keep, n, start = {}, 0, gcinfo()
    while gcinfo() == start and n < 96 do -- fill up to the next KB
        n += 1
        keep[n] = { n }
    end
    local full = gcinfo()
    for i = 1, tablesPerKb - 1 do -- now one table away from another KB
        n += 1
        keep[n] = { n }
    end

    for i = 1, #names do
        string.char(table.unpack(names[i])) -- create the names
    end
    local after = gcinfo()
    keep[n + 1] = { n + 1 } -- the last table

    if after ~= full then
        return "new" -- memory went up, nobody was using these names
    end
    return gcinfo() == full + 1 and "known" or "unclear" -- "known" = they already existed
end
```

Version A does the same with one name at a time (A:3951). Both use random names as a control, to know when a result can't be trusted.

The names are stored backwards, otherwise the script would put them in memory itself:

```lua
reversedBytes("dedaol_muissatop"),         -- potassium_loaded
reversedBytes("onacloVsI"),                -- IsVolcano
reversedBytes("tuoyal_langis_ecrofeturb"), -- bruteforce_signal_layout (Velocity)
reversedBytes("langiSmuidaM"),             -- MadiumSignal
reversedBytes("rotucexEaraloS"),           -- SolaraExecutor
```

| | A (A:3895) | B (B:4296) |
|---|---|---|
| By name | Potassium, Volcano, Velocity, Madium, Xeno | Real, Madium, Volcano, Velocity, Potassium, Wave, Volt, Solara, Seliware |
| Needed for a match | 8 names (Xeno: 3), at least one of them unique to that executor | 2 groups of 4 names, after 3 of 7 common groups were found |
| Generic match | 12 common executor functions | 4 common groups |

A generic match is reported as "Exploit Injection". Version A also uses this method for Infinite Yield, with names such as `teleportwalk` and `cframeflyspeed` (A:3937).

### ShadowProbe (B only)

A second scan looks for 11 groups of executor functions, twice, with garbage collection in between (B:4467). It ignores matches made up only of names that the Adonis admin system also uses. The result goes straight to the server:

```lua
network:FireServer(stateChanged, {
    Type = "ShadowProbe",
    matchedExecutor = matched[1] or "Unknown",
    matchedRings = matched,
    confirmedCount = #hitClusters,
    hitClusters = hitClusters,
    ...
})
```

It doesn't kick, is sent once per session, and has no setting to turn it off in this file.

## 3. Hubs, UI libraries and tools

Both versions use the same list (A:2950, B:2675):

- **Hubs and scripts:** Vape V4, Owl Hub, Talisko Hub, Pendulum Hub, Sirius
- **Admin scripts:** Infinite Yield, CMD-X, Reviz Admin, Fates Admin
- **UI libraries:** Rayfield, Orion, WindUI, Obsidian, Kavo, Luna, MacLib, Redz, Solaris, Venyx, Wizard, Atlas, Comet, Elerium, Material Lua, Zypher, Azure, Bracket, Vape UI
- **Explorers and spies:** Dex, Dark Dex V5, Vex Explorer, SimpleSpy, Hydroxide, TurtleSpy, DexSpy, RemoteSpy, ScriptDumper
- **Executor GUI:** Delta

They are found by GUI name. Some names are enough on their own, others need 2 or 3 matches from the same tool:

```lua
{ tool = "PendulumHub", names = { "Pendulum Hub" } },
{ tool = "VapeV4", needed = 2, names = { "ScaledGui", "ClickGui", "HudGui" } },
```

A LocalScript can't look inside CoreGui directly, so it uses CollectionService with a selector (A:3049, B:2785):

```lua
local found = CollectionService:CreateCollection("CoreGui >> GuiBase2d#Rayfield, ...", game)
found.OnAdded = function()
    -- works out which tool it was and reports 0x1025
end
```

Two more checks look for menus:

- **Images:** preloads the GUIs and reports links such as `customasset://`, `wave://` or `xeno://`, or ones that contain words like "dex" or "yield" (A:1050, B:1132).
- **UI2DTriangles:** pressing RightShift, Insert, Delete or End 3 times, with 1200 to 4500 new UI triangles each time (A:4654, B:5318).

## 4. Other checks

| Check | Code | A | B |
|---|---|---|---|
| MetamethodHook | `0x2003` to `0x2006` | 2347 | 2031 |
| DeepStackGuard | `0x2007` to `0x2009` | 3439 | 3176 |
| WeakTableGuard | `0x3003`, `0x3004` | 2270 | 1954 |
| ClosureIntegrity | `0x3001`, `0x3002`, `0x3010` | 2254, 2417 | 1938, 2101 |
| ProxyHookGuard | `[Proxy-Hook]` | 4243, 4397 | 4892, 5052 |
| NativeHookGuards | `[NativeHookGuard]` | 2589 | 2273 |
| Infinite Yield and GcViewer | "Unauthorized Exploit Environment" | 1272 | 1408 |
| Memory traps | `[Runtime]` | 345 | 606 |
| DexV2 | `0x6001` | 2846 | 2559 |
| TimingExplorer | `0x6002` | 2775 | 2465 |
| RemoteSpy | "Universal RemoteSpy" | 4551 | 5214 |
| SaveInstance | `0x125603` | 3400 | 3130 |
| RenderSync | `0x3032` | 3679 | 3423 |
| RestrictedCalls | `0x5001`, `0x5002` | 4785 | - |
| SignalHook | `0x5003`, `0x5005` | 4812, 4846 | - |
| PropertySpoof | `0x5006` | 4856 | - |

**MetamethodHook** causes an error on purpose and looks at which function threw it. It does this for `__index`, `__newindex` and `__namecall`:

```lua
xpcall(function()
    return game.______ -- doesn't exist, so __index errors
end, function()
    local thrower = debug.info(2, "f")
    if thrower ~= originalThrower or debug.info(thrower, "s") ~= "[C]" then
        report("0x2004")
    end
end)
```

**DeepStackGuard** calls itself until the stack overflows and counts the depth. It then repeats that while calling `game:FindFirstChild("")` or changing a `Name`. A hook adds extra calls, so a difference of more than 50 is reported.

**WeakTableGuard** keeps an object alive while it is also in a weak table. If it disappears from there, something is interfering with weak tables.

**ClosureIntegrity** checks that `setmetatable` is still a C function, that `debug` has no extra functions such as `getupvalue`, and that the environment of built-in functions has no executor globals.

**ProxyHookGuard** looks for hooks on `debug.info`, `FireServer` and `Kick`. `Kick` only exists on players, so this call must always error. If it doesn't, something is blocking kicks:

```lua
local ok = pcall(function()
    return workspace:Kick()
end)
```

It also creates a 512 KB buffer and checks that `gcinfo()` goes up, to detect a faked value.

**NativeHookGuards** calls functions the wrong way and checks that the error message is the original one. It also checks that nothing was added to strings.

**Infinite Yield and GcViewer** are searched for every second in `_G`, `shared` and PlayerGui names.

**Memory traps** are fake tables with names like `BypassState` and `SecurityKey`. Indexing, printing or looping over one is reported:

```lua
__index = function(self, key)
    report(string.format("[Runtime] Internal Pointer Index (Key: %s, Depth: %d)", tostring(key), depth))
    return makeDecoyPointer(depth + 1) -- another trap
end,
```

Another trap tries to replace `getgc`, `getnilinstances`, `getscriptbytecode`, `decompile` and similar functions with ones that return nothing (A:468, B:735).

**DexV2** creates a remote, destroys it and waits for garbage collection. If it is still in memory while everything else is gone, something is holding it.

**TimingExplorer** flips `Archivable` 300 times on 5 services. Explorers listen to property changes, which makes this slower. More than 18 ms, 3 rounds in a row, is reported.

**RemoteSpy** fires a remote with 300 nested tables. If memory grows by more than 64 KB, something copied the arguments. It also looks for SimpleSpy globals.

**SaveInstance** looks every 2 seconds for services that normally only exist in Studio, such as `UGCValidationService`.

**RenderSync** watches a second script that runs in an Actor. Its name is picked from a list of 12, based on the PlaceId and JobId, so it can change in every server. Removing or disabling it is reported.

**RestrictedCalls** (A only) calls functions a game script can't use, such as `GetRobuxBalance`. **SignalHook** (A only) checks that `FireServer` and signals are the originals. **PropertySpoof** (A only) sets a random `WalkSpeed` and `JumpPower` on a new Humanoid and reads them back.

## 5. Reporting

**Version A** sends each detection to the server and does nothing else (A:205).

**Version B** looks up an action for each check: the check's own setting, then the game's default, then `Kick` (B:434). Unless the action is `None`, it sends a report. If it is `Kick`, the client also kicks the player after 1 second (B:448), by default with this message:

```
[Connection Error]
Lost connection to the game server, please reconnect.
(Error Code: 277)
```

Both versions repeat detections in later heartbeats.

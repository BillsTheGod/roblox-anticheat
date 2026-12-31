# How it works

This describes the client side of both versions, as read from [`Zenith_Original.luau`](Zenith_Original.luau) and [`Zenith_Modified.luau`](Zenith_Modified.luau). Links such as `A:123` go to that line in the source. Snippets are shortened, with some variables renamed, and names in the code may not be the original ones. What the server does is not in these files.

## Contents

1. [Overview](#1-overview)
2. [Start-up](#2-start-up)
3. [Configuration](#3-configuration)
4. [Network protocol](#4-network-protocol)
5. [Executor detection](#5-executor-detection)
6. [GUI and asset detection](#6-gui-and-asset-detection)
7. [Hook detection](#7-hook-detection)
8. [Explorer, spy and dumper detection](#8-explorer-spy-and-dumper-detection)
9. [Traps and bait](#9-traps-and-bait)
10. [Self-protection](#10-self-protection)
11. [Reporting](#11-reporting)
12. [Report codes](#12-report-codes)
13. [Building the server side](#13-building-the-server-side)

## 1. Overview

```
start ─ hide ─ plant traps ─ connect ─ receive config ─ handshake
                                                │
          ┌─────────────────────────────────────┤
          │                                     │
   heartbeat every 2 s              checks, each on its own loop
          │                                     │
          └──────────────► server ◄──── report()
```

| | A | B |
|---|---|---|
| Shared folder in ReplicatedStorage | `SharedCore` | `RigShared` |
| Remotes folder | `NetworkCore` | `RigSignals` |
| Reports and handshake | `ZA` | `StateChanged` |
| Heartbeat | `ZH` | `PoseUpdated` |
| Guarded helper module | `NetworkClientSync` | `RigSync` |
| Crypto and packets | in the script | `RigCodec`, `RigChannel` |

## 2. Start-up

Entry point: [A:5030](Zenith_Original.luau#L5030), [B:5454](Zenith_Modified.luau#L5454).

### Hiding

The script reads its own name and parent, clears the `script` global, then sets its parent to nil ([A:47](Zenith_Original.luau#L47), [B:62](Zenith_Modified.luau#L62)). A disabled `LocalScript` with the same name is created and placed in `script` as a decoy, so code that looks for it finds an empty one.

Version B also renames and unparents anything called `CameraModule` or `ControlModule` ([B:177](Zenith_Modified.luau#L177)).

### Early hook detection

Before anything else, a few property reads run inside a new coroutine:

```lua
local function callNoYield(fn, ...)
    local co = coroutine.create(fn)
    local ok, a, b = coroutine.resume(co, ...)
    if coroutine.status(co) == "suspended" then -- something yielded
        pcall(coroutine.close, co)
        return false, YIELDED
    end
    return ok, a, b
end
```

A plain property read should never error or yield. If it does, a `(Startup)` violation is queued and sent once the connection is up.

### Order

Traps are planted, asset and GUI watchers start, the script connects, and then the remaining checks start. Version B returns immediately in Studio.

## 3. Configuration

The server sends the settings in `InitConfig` ([A:1372](Zenith_Original.luau#L1372), [B:1542](Zenith_Modified.luau#L1542)). The table is deep-frozen on arrival.

| Field | Meaning |
|---|---|
| `Checks` | per-check settings |
| `General` | `DebugMode`; in B also `DefaultAction` and `KickMessage` |
| `Opcodes` | numbers used for `Report` and `Heartbeat` |
| `Notifications` | shows in-game notifications sent by the server |
| `AllowedAssets` | asset IDs that are never reported |
| `ExploitAssets` | asset IDs of known exploit images |

A check is on unless it has `Enabled = false`. In B, `Action` can be set per check. Some checks start before the config arrives or never read it.

| Check | Setting | Default |
|---|---|---|
| `GcViewer` | `DecoyCount` | 150 |
| `GetCustomAsset` | `ScanMode` | off; `Adaptive` scans every 30 s, other modes every 15 s |
| `GetCustomAsset` | `SpikeThreshold` | 800 hidden instances |
| `DeepStackGuard` | `ScanInterval` | 15 s |
| `DexV2` | `ScanInterval`, `ConfirmationRounds` | 4 s, 2 |
| `TimingExplorer` | `MinFps`, `ThresholdMs`, `ConfirmationRounds` | 15, 18 ms, 3 |
| `NativeHookGuards` | `ScanInterval` | 3 s |
| `NativeHookGuards` | `CheckStackCaller`, `CheckStringMetatable`, `CheckContentProviderSyntax`, `CheckErrorSyntax`, `CheckDexProxyTrap` | on |
| `ProxyHookGuard` | `ScanInterval`, `ConfirmationRounds` | 10 s, 2 |
| `UI2DTriangles` | `MinDelta`, `MaxDelta`, `RequiredViolations` | 1200, 4500, 3 |
| `RenderSync` | `ConsoleMessage` | off in A, on in B |

In B, a `DebugMode` attribute on `RigSignals` also controls debug mode until the config arrives. Debug mode prints what each check is doing, warns about slow frames and about checks that are on but never started, and makes every report log-only.

## 4. Network protocol

Version B keeps this code in `RigCodec` and `RigChannel`, which are not included. The details below are from version A.

### Messages

| Direction | Message | Content |
|---|---|---|
| client → server | `InitRequest` | asks for the config; repeated until it arrives |
| server → client | `InitConfig` | settings, `ServerDHPub`, session token, challenge |
| client → server | `HandshakeConfirm` | `ClientDHPub` |
| server → client | `NewChallenge` | `Challenge`, `ChallengeSeq` |
| server → client | `InGameNotification` | a message to show |
| client → server | report | `op`, `d` (text), `t`; B adds `IsLogOnly` |
| client → server | heartbeat | see below |

A challenge is only accepted if its `ChallengeSeq` is higher than the last one. If nothing arrives for 50 s, the client sends `InitRequest` again. Once the session key is set, messages that don't decrypt with it are ignored.

### Two layers

**Before the session key:** JSON, XOR with a fixed 32-byte key, then Base64 ([A:1727](Zenith_Original.luau#L1727)).

**After the handshake:** a modified RC4 ([A:1584](Zenith_Original.luau#L1584)):

- normal RC4 key setup and output
- after each byte, the ciphertext byte is mixed back into the state, so each byte depends on all the ones before it
- 16 more keystream bytes are appended as a tag, and decryption fails if they don't match

### Key exchange

Four Diffie-Hellman exchanges run side by side ([A:1397](Zenith_Original.luau#L1397)):

| Modulus | Generator |
|---|---|
| 4503599627370449 | 5 |
| 3377699720527861 | 7 |
| 2251799813685269 | 11 |
| 1125899906842679 | 13 |

A public key is sent as four numbers joined with commas. Six bytes of each shared value go into a 32-byte session key; the last 8 bytes stay zero.

### Packet chain

```lua
packet = { payload = message, ts = math.floor(os.clock() * 1000), nonce = math.random(1000, 9999) }
local ms = math.floor((packet.ts / 1000) * 1000) -- can be 1 lower than packet.ts, see below

local function mix(a, b)
    return bit32.band(bit32.bxor(a, b) * 16777619, 0xFFFFFFFF)
end
proof = mix(mix(mix(mix(proof, bit32.band(ms, 0xFFFF)), bit32.rshift(ms, 16)), packet.nonce), key[1])
message.proof, message.ts, message.nonce = proof, packet.ts, packet.nonce
```

When the session key is set, the first `proof` is this formula applied to the FNV offset `2166136261`, with a time of 0 and a nonce of 1001. Because each `proof` depends on the previous one, the server can notice a missing or reordered packet.

To recompute it exactly:

- **Rounding:** the time is divided by 1000 and multiplied again before use. For about 1% of values this gives 1 less than `ts` (1001 becomes 1000), so repeat the same steps.
- **Precision:** the multiplication usually goes above 2^53 and loses digits. Use the same Luau numbers, because exact integer maths gives a different result.
- **Scope:** both remotes share one chain. Packets sent before the session key is set, including `HandshakeConfirm`, are not part of it.

### Heartbeat

Sent every 2 s on its own remote ([A:2131](Zenith_Original.luau#L2131), [B:1806](Zenith_Modified.luau#L1806)):

| Field | Value |
|---|---|
| `Step` | counter |
| `StepSig` | `bxor(Step, 520522) * 13` |
| `ServerTimeToken` | `bxor(floor(server time), 99405397) * 31 + 17` |
| `ChallengeResponse` | `bxor(challenge, 99405397) * 13 + 37`, as text |
| `TierSignature` | `bxor(challenge, 1347571551) * 31 + 101`, as text |
| `token` (A) / `_sKey` (B) | session token |
| `TrapPayload` | a trap for remote spies, see [section 8](#8-explorer-spy-and-dumper-detection) |
| `dc` | device: 1 desktop, 2 phone, 3 tablet, 4 console, 5 VR (first 3 heartbeats) |
| `cf` | FPS, every 12 s, or after 6 s if it changed by 5 or more |
| `Details`, `Flagged` | earlier detections; `Flagged` is B only |

## 5. Executor detection

### The idea

Luau keeps one copy of each short string. Creating a string that already exists uses no memory; creating a new one does. So the script can ask "has anything in this client already made the string `getnamecallmethod`?" using only `gcinfo()`, without touching the executor.

`gcinfo()` counts in KB, so the script first lines memory up just before the next step.

**Version B** first measures how many small tables fit in 1 KB ([B:4203](Zenith_Modified.luau#L4203)), then tests four names at once ([B:4239](Zenith_Modified.luau#L4239)):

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
    keep[n + 1] = { n + 1 }

    if after ~= full then
        return "new" -- the names used memory, so they didn't exist
    end
    return gcinfo() == full + 1 and "known" or "unclear"
end
```

**Version A** tests one name at a time, creating it with `buffer.readstring` ([A:3951](Zenith_Original.luau#L3951)).

### Controls

- Random names are probed too. They must come out as new, or the result is thrown away.
- A requires 8 random names to give no false match and at least 4 clean results, both before and after a scan.
- B's random names start with `zn_nc_`.
- Names are stored reversed, so the script doesn't create them itself.
- Garbage collection is waited for between rounds, so strings that are no longer used disappear.

### Version A signatures

A name must be found in 3 passes in a row ([A:3895](Zenith_Original.luau#L3895)).

<details>
<summary>Potassium Injection (8 of 32)</summary>

**Potassium Injection**: 8 of 32 names, including at least one of `PsmSignal`, `PsmConnection`

`PsmSignal`, `PsmConnection`, `RakNetPacket`, `ProtoProxy`, `setstackhidden`, `isourthread`, `isfunctionhooked`, `getdeletedactors`, `get_deleted_actors`, `getactorthreads`, `run_on_thread`, `create_comm_channel`, `get_comm_channel`, `gettenv`, `getrendersteppedlist`, `getsignalargumentsinfo`, `getsignalwhitelist`, `getfflagtype`, `getproximitypromptduration`, `setproximitypromptduration`, `getbspval`, `getpcd`, `rconsolesettitle`, `get_root_callback`, `get_original_thread`, `is_hook_thread`, `add_send_hook`, `remove_send_hook`, `add_receive_hook`, `remove_receive_hook`, `dumpbytecode`, `getallthreads`

</details>

<details>
<summary>Volcano Injection (8 of 16)</summary>

**Volcano Injection**: 8 of 16 names, including at least one of `IsVolcano`, `Volcano_Loaded`, `isvolcanofunction`

`IsVolcano`, `Volcano_Loaded`, `isvolcanofunction`, `whatexecutor`, `setpropertyable`, `isownthread`, `issignalreplicateable`, `syncustomasset`, `gfindidx`, `filexist`, `folderexist`, `dgetfenv`, `addqueuescript`, `addteleportscript`, `clearqueuescript`, `clearteleportscript`

</details>

<details>
<summary>Velocity Injection (8 of 16)</summary>

**Velocity Injection**: 8 of 16 names, including at least one of `bruteforce_signal_layout`

`bruteforce_signal_layout`, `getpropertytypeid`, `getsignalwhitelist`, `iscustomcclosure`, `getactorthread`, `getactorthreads`, `get_actor_threads`, `run_on_thread`, `runonthread`, `defersignal`, `getrendersteppedlist`, `getcallstack`, `globalcontainer`, `replacefunction`, `newlclosure`, `inparallel`

</details>

<details>
<summary>Madium Injection (8 of 18)</summary>

**Madium Injection**: 8 of 18 names, including at least one of `MadiumSignal`, `MadiumConnection`

`MadiumSignal`, `MadiumConnection`, `DirectoryWatcher`, `DrawingImmediate`, `BeginDragDropSource`, `AcceptDragDropPayload`, `ArgCountFilter`, `UserdataTypeFilter`, `InstanceNameFilter`, `InstanceTypeFilter`, `trampoline_call`, `isprotohooked`, `restoreproto`, `hookproto`, `isgamescriptconnection`, `iswaitingconnection`, `cfiresignal`, `getinstancecache`

</details>

<details>
<summary>Xeno Injection (3 of 6)</summary>

**Xeno Injection**: 3 of 6 names, including at least one of `https://xeno.onl`, `RobloxGameClientVersionHash`

`https://xeno.onl`, `RobloxGameClientVersionHash`, `getinstanceaddress`, `getinstancefunctions`, `getrbxscriptsignals`, `rconsoledestroy`

</details>

<details>
<summary>Exploit Injection (12 of 45)</summary>

**Exploit Injection**: 12 of 45 names

`getnamecallmethod`, `setnamecallmethod`, `getcallingscript`, `getscripthash`, `firesignal`, `replicatesignal`, `cansignalreplicate`, `setscriptable`, `isscriptable`, `setclipboard`, `isnewcclosure`, `queueonteleport`, `queue_on_teleport`, `clearteleportqueue`, `makereadonly`, `rconsolecreate`, `isnetworkowner`, `setfpscap`, `getfpscap`, `run_on_actor`, `setrenderproperty`, `getrenderproperty`, `cleardrawcache`, `isrenderobj`, `gethiddenproperty`, `sethiddenproperty`, `gethui`, `getcallbackvalue`, `fireclickdetector`, `firetouchinterest`, `fireproximityprompt`, `compareinstances`, `getthreadidentity`, `setthreadidentity`, `getscriptfromthread`, `islclosure`, `iscclosure`, `getsenv`, `lz4compress`, `lz4decompress`, `mousemoverel`, `mouse1click`, `isrbxactive`, `setrbxclipboard`, `restorefunction`

</details>

<details>
<summary>Infinite Yield in memory (8 of 22)</summary>

**Infinite Yield in memory**: 8 of 22 names

`teleportwalk`, `cframeflyspeed`, `uncframefly`, `novehiclefly`, `unvehiclefly`, `vehicleflyspeed`, `clientantiteleport`, `clientantikick`, `pathfindwalktowaypoint`, `cleargamewaypoints`, `uninstantproximityprompts`, `noproximitypromptlimits`, `noclickdetectorlimits`, `tweenteleportool`, `unloopjumppower`, `clearcharappearance`, `unantigameplaypaused`, `chardeleteclassname`, `notifyfreecamposition`, `copyfreecamposition`, `unloopnobillboardgui`, `clearremovespecificttool`

</details>

### Version B signatures

Each executor has groups of four names, and 2 of its groups must match ([B:3718](Zenith_Modified.luau#L3718)). Executor groups are only probed after 3 of the common groups below were found. If no executor matches after several rounds, 4 common groups give a generic `Exploit Injection` report.

| Executor | Reported | Names probed |
|---|---|---|
| Real | `Real Injection` | `cleartpqueue`, `clear_tp_queue`, `detourfunction`, `firetouchtransmitter`, `DecompilerFormatter`, `DecompilerOptions`, `CFrameRotationType`, `LineDynamic`, `Point2D`, `Point3D`, `PointInstance`, `PointMouse`, `PointOffset`, `get_actor_from_state`, `get_actor_from_thread`, `get_executor_version`, `get_gc_objects`, `HttpGetAsync`, `HttpPostAsync`, `dofileasync`, `compare_function`, `compare_functions`, `comparefunction`, `comparefunctions` |
| Madium | `Madium Injection` | `MadiumSignal`, `MadiumConnection`, `DirectoryWatcher`, `DrawingImmediate`, `ImGuiWindowFlags_NoResize`, `ImGuiWindowFlags_NoCollapse`, `BeginDragDropSource`, `AcceptDragDropPayload`, `AllFilter`, `AnyFilter`, `ArgCountFilter`, `UserdataTypeFilter`, `InstanceNameFilter`, `InstanceTypeFilter`, `NamecallFilter`, `CallerFilter`, `trampoline_call`, `isprotohooked`, `restoreproto`, `hookproto`, `isgamescriptconnection`, `iswaitingconnection`, `cfiresignal`, `getinstancecache` |
| Volcano | `Volcano Injection` | `IsVolcano`, `Volcano_Loaded`, `isvolcanofunction`, `whatexecutor`, `setpropertyable`, `isownthread`, `issignalreplicateable`, `syncustomasset`, `gfindidx`, `filexist`, `folderexist`, `dgetfenv`, `addqueuescript`, `addteleportscript`, `clearqueuescript`, `clearteleportscript` |
| Velocity | `Velocity Injection` | `bruteforce_signal_layout`, `getpropertytypeid`, `getsignalwhitelist`, `iscustomcclosure`, `getactorthread`, `getactorthreads`, `get_actor_threads`, `run_on_thread`, `runonthread`, `defersignal`, `getrendersteppedlist`, `getcallstack`, `globalcontainer`, `replacefunction`, `newlclosure`, `inparallel` |
| Potassium | `Potassium Injection` | `potassium_loaded`, `is_potassium_closure`, `potassium_env`, `PotassiumEnv`, `get_potassium_env`, `potassium_version`, `PotassiumInternal`, `potassium_bridge`, `PotassiumExecutor`, `is_p_closure`, `potassium_init`, `PotassiumCore` |
| Wave | `Wave Injection` | `wave_loaded`, `WaveExecutor`, `WaveInternal`, `wave_env`, `WaveEnv`, `get_wave_env`, `WaveBridge`, `WaveInit` |
| Volt | `Volt Injection` | `volt_loaded`, `VoltExecutor`, `VoltInternal`, `volt_env`, `is_volt_closure`, `VoltBridge`, `get_volt_env`, `VoltInit` |
| Solara | `Solara Injection` | `solara_loaded`, `SolaraExecutor`, `SolaraBridge`, `solara_env`, `SolaraInternal`, `is_solara_closure`, `get_solara_env`, `SolaraInit` |
| Seliware | `Seliware Injection` | `seliware_loaded`, `SeliwareExecutor`, `SeliwareInternal`, `seliware_env`, `is_seliware_closure`, `SeliwareBridge`, `get_seliware_env`, `SeliwareInit` |
| Xeno | ShadowProbe only | `Project Xeno`, `https://xeno.onl`, `RobloxGameClientVersionHash`, `DO NOT DELETE: BELONGS TO XENO`, `getinstanceaddress`, `getinstancefunctions`, `getrbxscriptsignals`, `rconsoledestroy` |
| Orion | ShadowProbe only | `__orion_set_shared`, `ShitaroDrawing`, `LuaStateProxy`, `getsignalargumentsinfo`, `ishiddenstack`, `sethiddenstack`, `setuntouched`, `isuntouched` |

Common groups:

1. `getnamecallmethod`, `setnamecallmethod`, `getcallingscript`, `getscripthash`
2. `getmenv`, `firesignal`, `replicatesignal`, `cansignalreplicate`
3. `setscriptable`, `isscriptable`, `setclipboard`, `isnewcclosure`
4. `getidentity`, `setidentity`, `queueonteleport`, `clearqueueonteleport`
5. `queue_on_teleport`, `clear_teleport_queue`, `makereadonly`, `clearteleportqueue`
6. `rconsolecreate`, `rconsolename`, `toclipboard`, `isnetworkowner`
7. `setfpscap`, `run_on_actor`, `setrenderproperty`, `get_actors`

### ShadowProbe (B only)

A separate scan over API names ([B:4467](Zenith_Modified.luau#L4467)):

1. Probe all 11 clusters.
2. Wait for garbage collection.
3. Probe them again. A cluster counts only if it was found both times.
4. If nothing was found, or only clusters that Adonis also uses, wait at least 20 s and start again.
5. Otherwise send the result once.

| Cluster | Tier | Also used by Adonis | Names |
|---|---|---|---|
| `U1_FS_RW` | 0 | yes | `writefile`, `readfile`, `appendfile`, `delfile` |
| `U2_FS_DIR` | 0 | yes | `isfolder`, `makefolder`, `listfiles`, `delfolder` |
| `U3_CORE` | 0 | no | `iscclosure`, `islclosure`, `getsenv`, `getexecutorname` |
| `U4_INST` | 0 | yes | `getinstances`, `getconnections`, `gethiddenproperty`, `sethiddenproperty` |
| `U5_WORLD` | 0 | no | `fireclickdetector`, `firetouchinterest`, `fireproximityprompt`, `getthreadidentity` |
| `U6_THREAD` | 0 | no | `setthreadidentity`, `compareinstances`, `getrenderproperty`, `isrbxactive` |
| `U7_LZ4_DRAW` | 0 | no | `lz4compress`, `lz4decompress`, `cleardrawcache`, `isrenderobj` |
| `U8_INPUT` | 0 | no | `mouse1click`, `mouse1press`, `mouse1release`, `mousemoveabs` |
| `U9_ADV` | 1 | no | `setrawmetatable`, `restorefunction`, `getcallbackvalue`, `getfpscap` |
| `U10_SNAKE_A` | 2 | no | `fire_touch_interest`, `get_raw_metatable`, `hook_metamethod`, `write_file` |
| `U11_SNAKE_B` | 2 | no | `is_executor_closure`, `get_connections`, `get_custom_asset`, `set_readonly` |

The message goes straight to the server and doesn't use `report()`:

| Field | Meaning |
|---|---|
| `phase` | `JOIN` for the first attempt, `LATE` for later ones |
| `elapsedSec` | time since the scans started |
| `matchedExecutor`, `matchedRings` | executors whose signature groups were found |
| `hitClusters`, `confirmedCount`, `totalClusters` | which clusters were found |
| `tier0Count`, `tier1Count`, `tier2Count` | hits per tier |
| `noiseCount`, `ctrlFailCount`, `tablesPerKb` | how reliable the measurement was |
| `existingGI` | whether the normal scan already reported |
| `probeVersion` | `v2` |

## 6. GUI and asset detection

### CoreGui through CollectionService

A LocalScript can't list CoreGui. This asks `CollectionService` to watch for a selector instead, and `OnAdded` fires if anything matches ([A:3049](Zenith_Original.luau#L3049), [B:2785](Zenith_Modified.luau#L2785)):

```lua
local found = CollectionService:CreateCollection(
    "CoreGui >> GuiBase2d#Rayfield, CoreGui >> Folder#Rayfield", game)
found.OnAdded = function()
    -- works out which tool it was
end
```

- All names are watched with as few collections as possible.
- On a match, the list is split in half again and again until the tool is identified.
- Common names such as `MainFrame` only count together with other names from the same tool.
- It first tries to search from CoreGui itself. If that isn't allowed, it searches from `game` with the `CoreGui >>` selector, as above.

**One name is enough**

| Tool | GUI names |
|---|---|
| InfiniteYield | `InfiniteYield`, `Cmdbar`, `CMDs`, `PrefixBox` |
| DeltaExec | `DeltaExec`, `LOADERLoadingScreen` |
| VexExplorer | `VexExplorer` |
| SimpleSpy | `SimpleSpy2`, `SimpleSpy3`, `RemoteTemplate`, `FunctionTemplate` |
| Rayfield | `Rayfield`, `Rayfield-Old`, `KeyUI-Old`, `SearchTitle-fsefsefesfsefesfesfThanks` |
| Orion | `Orion` |
| Hydroxide | `Hydroxide` |
| TurtleSpy | `TurtleSpyGUI` |
| DexSpy | `DexSpyGUI` |
| RemoteSpy | `RemoteSpy` |
| DarkDexV5 | `Dex` |
| Dex | `ExplorerSelections` |
| ScriptDumper | `ScriptDumperGui` |
| CMD-X | `HoldTab`, `opxholder`, `opxScrolling`, `logsholding`, `logsholding2`, `cmdsholder`, `ManageHolderEnter` |
| RevizAdmin | `CMDSFRAME` |
| FatesAdmin | `GlobalChatLogs`, `GlobalChatLogMessage`, `HttpLogs` |
| WindUI | `WindUI` |
| Obsidian | `Obsidian` |
| Solaris | `dosage's solaris gui`, `cens6r's solaris gui`, `notiHolder` |
| RedzLib | `redz library V4`, `redz Library V5` |
| Wizard | `CoastifiedLibrary` |
| Luna | `Luna-Old`, `Luna UI`, `Luno` |
| MacLib | `MacLib`, `MacUi` |
| Venyx | `Pages_Container` |
| Sirius | `Sirius`, `SiriusESP` |
| Atlas | `Atlas` |
| Comet | `CometUI` |
| Elerium | `imgui` |
| MaterialLua | `MaterialLua` |
| Zypher | `Motherframe` |
| TaliskoHub | `TaliskoHubGUI` |
| PendulumHub | `Pendulum Hub` |

**Several names from the same tool are needed**

| Tool | Needed | GUI names |
|---|---|---|
| InfiniteYield | 2 | `SettingsButton`, `ReferenceButton`, `LoadingModule` |
| KavoUI | 2 | `MainHeader`, `tabFrames`, `blurFrame` |
| DarkDexV5 | 2 | `ContentFrameR`, `ContentFrameL`, `WelcomeFrame` |
| Dex | 3 | `MainMenu`, `Intro`, `OpenButton`, `MainFrame`, `AppsFrame` |
| CMD-X | 2 | `LoadingFrame`, `ConfirmationFrame` |
| MaterialLua | 3 | `MainFrame`, `TitleBar`, `Hidden` |
| Zypher | 2 | `Upline`, `Sidebar`, `Categories` |
| Azure | 2 | `window_toggle`, `dropdown_lbl`, `section_lbl` |
| Bracket | 2 | `outlinecore`, `tabbar`, `groupboxoutline` |
| Sirius | 2 | `CustomScriptPrompt`, `SecurityPrompt`, `ModeratorDetectionPrompt` |
| VapeV4 | 2 | `ScaledGui`, `ClickGui`, `HudGui` |
| VapeUILib | 2 | `ui`, `TabHold`, `DragFrame`, `TabFolder` |
| OwlHub | 2 | `topBarFrame`, `tabsFrame`, `BodyFrame` |

### Assets

([A:1050](Zenith_Original.luau#L1050), [B:1132](Zenith_Modified.luau#L1132))

- GUIs are preloaded and every asset URL is checked.
- Flagged prefixes: `customasset://`, `rbxcustom://`, `file://`, `volt://`, `wave://`, `xeno://`, `solara://`, `mac://`.
- Flagged words: `gcview`, `regui`, `awakenkn`, `/dex`, `dexexplorer`, `dex+`, `infinite`, `yield`.
- `rbxasset://` paths outside Roblox's own content folders are flagged.
- Known exploit image IDs from the config are watched for being loaded.

### Hidden instance spikes

`Stats.InstanceCount` counts every instance, while `game.DescendantAdded` only sees those in the tree. The difference is the number of hidden instances. A sudden rise of 800 or more triggers an asset scan, since that is what loading a menu looks like.

### UI triangles

When RightShift, Insert, Delete or End is pressed, `Stats.UI2DTriangleCount` is read before and two frames after. A jump of 1200 to 4500, 3 times, is reported. It is skipped while typing, or if PlayerGui changed at the same moment.

## 7. Hook detection

### MetamethodHook

([A:2347](Zenith_Original.luau#L2347), [B:2031](Zenith_Modified.luau#L2031))

At start it records the raw `__index`, `__newindex` and `__namecall`, and which function throws when each is misused. Then, about every 5 s:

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

It also reports if a property read or method call on `game` yields. If executor functions such as `getrawmetatable` are visible to the script, it checks as well whether the metatable is writable, whether an entry changed, and whether `isexecutorclosure` is true for one.

### DeepStackGuard

A function calls itself until the stack overflows and counts the depth. It then repeats this, one variant per scan:

| Code | Variant |
|---|---|
| `0x2007` | the same plain recursion |
| `0x2008` | sets the `Name` of a Folder near the limit (`__newindex`) |
| `0x2009` | calls `game:FindFirstChild("")` near the limit (`__namecall`) |

A hook adds frames, so the depth changes. A difference over 50 is reported.

### ProxyHookGuard

| Test | What should happen |
|---|---|
| `debug.info` on `debug.info`, `gcinfo`, `pcall`, `xpcall` and the metamethods | source `[C]`, line -1, same function however it is asked |
| Stack depth inside an `xpcall` handler | the same as at start |
| `FireServer` with about 8000 bad arguments | must error |
| `FireServer` and `Kick` called on a proxy instead of the real object | the proxy's metamethods never run |
| `workspace:Kick()`, `workspace:Disconnect()` | must error |
| `connection:Disconnect()` | must disconnect |
| 512 KB buffer | `gcinfo()` must go up |
| `gcinfo()` against `collectgarbage("count")` | within 256 KB of each other |

### NativeHookGuards

- Calls functions wrongly and checks that the error message still includes a source position.
- Calls `ContentProvider` methods with `.` and expects `Expected ':' not '.'`.
- Checks that `pcall` and `xpcall` are still C functions, including as callers.
- Checks that strings have no extra members, such as `("test").getgenv`.
- Looks for the environment of a Dex script in the call stack (`CheckDexProxyTrap`).

### AntiPreloadTamper

Preloads a built-in Roblox image and expects the `PreloadAsync` callback to run within 0.8 s.

### ClosureIntegrity and WeakTableGuard

- `setmetatable` must still be a C function.
- `debug` must not have `getupvalue`, `getconstants`, `getproto` and similar.
- The environment of `print`, `pcall`, `task.wait` and others must not hold executor globals.
- An object that is still referenced must not disappear from a weak table.

### A only

| Check | How |
|---|---|
| `RestrictedCalls` | `GetRobuxBalance`, `GetAsyncFullUrl` and `RequestInternal` must fail with one of the expected errors, such as a missing permission |
| `SignalHook` | `FireServer` must behave the same as at start when nested 198 coroutines deep, and a signal's error function must not be callable |
| `PropertySpoof` | a random `WalkSpeed` and `JumpPower` set on a new Humanoid must read back unchanged |

## 8. Explorer, spy and dumper detection

### DexV2

([A:2846](Zenith_Original.luau#L2846), [B:2559](Zenith_Modified.luau#L2559))

A weak table gets a bait remote (parented to ReplicatedStorage with a random name) and several controls that were never parented. The remotes are destroyed and the script waits about 5 s for garbage collection. If all the controls are gone but the bait is still there, something that saw it is holding it. The check is repeated straight away to be sure, and by default it takes 2 confirmed rounds to report.

### TimingExplorer

`Archivable` is flipped 300 times on ReplicatedFirst, ReplicatedStorage, Lighting, SoundService and Workspace. Explorers listen to property changes, which makes it slower. More than 18 ms, 3 rounds in a row, is reported. It pauses while the window is unfocused or FPS is low.

### RemoteSpy

- A remote is fired with 300 nested tables. If memory grows by more than 64 KB, something copied the argument.
- Every heartbeat carries a `TrapPayload`, a table that reports if it is turned into text or asked for `Name`, `ClassName` or `Parent`, which is what an argument formatter does.
- SimpleSpy globals are searched for.
- A only: a `__tostring` on a remote argument must not run, and the call stack at send time is checked for spy and explorer names.

### SaveInstance

Services that normally exist only in Studio, such as `UGCValidationService`, `StudioService` and `ReflectionService`, are looked for every 2 s. A also puts bait objects in several services and checks whether something is holding on to them.

### Environment scan

Every second, `_G`, `shared` and `getgenv()` are searched for Infinite Yield and GcViewer flags, and PlayerGui for names starting with `yieldgui`, `infinite yield`, `iy_`, `gcview` or `regui`. Writes to `getgenv()` with keys containing `gcview`, `awakenkn` or `regui` are watched too.

## 9. Traps and bait

These look useful to someone poking around. Using them is the detection.

### Decoy tables

([A:345](Zenith_Original.luau#L345), [B:606](Zenith_Modified.luau#L606))

```lua
__index = function(self, key)
    report(string.format("[Runtime] Internal Pointer Index (Key: %s, Depth: %d)", tostring(key), depth))
    return makeDecoyPointer(depth + 1) -- another trap, up to 100 deep
end,
```

Indexing, printing or iterating one reports. By default 150 are stored under names like `CacheNode0x0001` (B: `Cache_Node_0x0001`), plus a few with names like `AnticheatConfig` or `BypassTable` (B: `Core_Config`, `Bypass_Table`).

### Environment trap

Some decoy functions are given a fake environment. If anything reads from it, the script walks up the call stack and, where it finds executor functions, tries to replace them:

| Replaced | With a function that returns |
|---|---|
| `getgc`, `filtergc`, `getscripts`, `getrunningscripts`, `getloadedmodules`, `getnilinstances`, `getactors`, `getactorstates` | an empty table |
| `getscriptclosure`, `getscriptthread` | nothing |
| `getscriptbytecode`, `getfunctionbytecode`, `getfunctionhash` | an empty string |
| `decompile` | `-- Protected Chunk` |

### Serializer trap

A `BindableFunction` named `UpdateTracker` returns a table holding a proxy. A dumper that serialises the table touches the proxy, which reports `Serializer Desync`.

### Held objects (A)

([A:679](Zenith_Original.luau#L679)) A bait `LocalScript` with a believable name, a closure and a token are created, then replaced by a new set and released. If the closure or token is still alive after garbage collection has run twice, something is holding it. This repeats until 3 detections. A global `_G.AuthSessionSync` is also planted, which reports if it is called with anything but the expected number.

## 10. Self-protection

### Watched instances

The remotes, their folders and the helper module are watched for being destroyed or moved.

### RenderSync

A second script runs in an Actor ([A:3679](Zenith_Original.luau#L3679), [B:3423](Zenith_Modified.luau#L3423)). It is found by a name picked from 12, such as `CameraInputHost` or `TouchInputHost`:

```lua
local seed = game.PlaceId .. "|" .. game.JobId -- A treats an all-zero JobId as empty
local actorName = hostNames[fnv1a(seed .. "|a") % 12 + 1]
local tableKey = string.format("RbxCore%08x", fnv1a(seed .. "|k")) -- B: "RbxCore_%08x"
```

`fnv1a` here is 32-bit FNV-1a with its upper half XORed into the lower half.

The two scripts talk through a `SharedTable` under that key. The Actor script is not included, so its side is inferred:

| Key | Meaning |
|---|---|
| `init` | the table is ready |
| `e` | the check is on |
| `d` | console message on |
| `sig` | set to 1 when the Actor has something to report |
| `code` | what to report |

The main script reads it every 0.5 s. It also reports if the Actor or its script is removed or disabled.

### Honeypot

If PlayerGui contains a ScreenGui named `RenderHost` (B: `_RenderHost`) with an Actor named `RenderSync`, it is treated as a decoy. Moving or destroying it, adding or removing its children, changing its attributes, disabling its script or firing its event reports `0x4021`. These files watch the decoy but don't create it.

## 11. Reporting

### Version A

([A:205](Zenith_Original.luau#L205))

- Text is cut to 1000 characters.
- A message is only sent once, as long as it is among the first 40 different ones.
- Before the config arrives, up to 40 are queued.
- Heartbeats cycle through earlier reports in `Details`.
- The client takes no action of its own.

### Version B

([B:448](Zenith_Modified.luau#L448)) The message is matched to a check by its text, and the action is the check's `Action`, then `General.DefaultAction`, then `Kick`.

| Action | Sends report | Flags heartbeat | Kicks |
|---|---|---|---|
| `None` | no | no | no |
| `LogOnly` | yes | no | no |
| other | yes | yes | no |
| `Kick` | yes | yes | after 1 s |

The default kick message is:

```
[Connection Error]
Lost connection to the game server, please reconnect.
(Error Code: 277)
```

## 12. Report codes

| Code | Check | Meaning |
|---|---|---|
| `0x1002` | AntiPreloadTamper | `PreloadAsync` callback never ran |
| `0x1025` | InternalDetection | exploit GUI found |
| `0x1026` | InternalDetection | group of GUI names found (A) |
| `0x2003` | MetamethodHook | game metatable is writable |
| `0x2004` | MetamethodHook | `__index` |
| `0x2005` | MetamethodHook | `__newindex` |
| `0x2006` | MetamethodHook | `__namecall` |
| `0x2007` to `0x2009` | DeepStackGuard | stack depth changed |
| `0x3001`, `0x3002` | ClosureIntegrity | `setmetatable` replaced |
| `0x3003`, `0x3004` | WeakTableGuard | weak tables interfered with |
| `0x3010` | ClosureIntegrity | extra `debug` functions |
| `0x3021` | Held objects | bait function called (A) |
| `0x3030`, `0x3031` | Held objects | closure or token kept alive (A) |
| `0x3032` | RenderSync | Actor tampered with |
| `0x4002` | Environment | leaked config globals |
| `0x4021` | Honeypot | decoy Actor touched |
| `0x5001`, `0x5002` | RestrictedCalls | restricted call worked or failed oddly (A) |
| `0x5003`, `0x5005` | SignalHook | signal or remote hooked (A) |
| `0x5004` | ClosureIntegrity | executor environment visible through a BindableEvent (A) |
| `0x5006` | PropertySpoof | spoofed property (A) |
| `0x5007` | RemoteSpy | remote argument turned into text (A) |
| `0x5009` | SaveInstance | bait object held (A) |
| `0x6001` | DexV2 | destroyed remote still held |
| `0x6002` | TimingExplorer | property changes too slow |
| `0x125603:<n>` | SaveInstance | Studio service present |

Other reports are plain text, such as `[NativeHookGuard] ...`, `[Proxy-Hook] ...`, `[Runtime] ...`, `[Engine] ...` and `<name> Injection`.

## 13. Building the server side

Nothing here is from a server. This is what the client expects one to do.

| Job | Notes |
|---|---|
| Answer `InitRequest` | send `InitConfig` with settings, opcodes, a token, a challenge and a public key |
| Finish the handshake | read `HandshakeConfirm` and derive the same session key |
| Rotate challenges | `NewChallenge` with a higher `ChallengeSeq` |
| Keep talking | the client asks again after 50 s of silence |
| Check heartbeats | every field in [the table](#heartbeat), a rising `Step`, a believable server time |
| Treat silence as a signal | no heartbeat means the script stopped |
| Check the chain | recompute `proof` for every packet sent with the session key, [exactly as the client does](#packet-chain) |
| Handle reports | log, flag or kick, per check |
| Handle other messages | `ShadowProbe` and `ExploitDetected` use `Type` instead of an opcode |

The client can always be changed by whoever runs it, so the server should treat every value as a claim and check movement, damage and purchases itself.

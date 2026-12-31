# How it works

This describes the client side of Vanguard, as read from [`Vanguard.lua`](Vanguard.lua) and [`Actor.lua`](Actor.lua). Links such as `V:123` go to that line in `Vanguard.lua`, and `A:123` to that line in `Actor.lua`. Snippets are shortened, with some variables renamed. What the server does is not in these files.

## Contents

1. [Overview](#1-overview)
2. [Start-up](#2-start-up)
3. [Settings and exceptions](#3-settings-and-exceptions)
4. [Network protocol](#4-network-protocol)
5. [Executor detection](#5-executor-detection)
6. [GUI and asset detection](#6-gui-and-asset-detection)
7. [Hook detection](#7-hook-detection)
8. [Player and game checks](#8-player-and-game-checks)
9. [Traps and bait](#9-traps-and-bait)
10. [Self-protection](#10-self-protection)
11. [Reporting](#11-reporting)
12. [Report codes](#12-report-codes)
13. [Building the server side](#13-building-the-server-side)
14. [Oddities in this copy](#14-oddities-in-this-copy)

## 1. Overview

```
Vanguard.lua   start ─ hide ─ find remote ─ start checks ─ key exchange
                                                 │
                                        reports wait in a queue
                                                 │
server ── asks for reports ("codes") ──► reply: queue + proof that checks still run

Actor.lua      own Luau VM ─ own remote ─ compares its readings with Vanguard.lua
                                                 │
                                                 └──► reports straight to the server
```

| | `Vanguard.lua` | `Actor.lua` |
|---|---|---|
| Runs in | the normal client VM | an Actor, which has its own VM |
| Remote | a `RemoteFunction` | a `RemoteEvent` |
| Reports | kept until the server asks | sent immediately |
| Checks | nearly all of them | cross-checks, cursor and focus, MicroProfiler |

The client only reports. Nothing in either file kicks the player.

## 2. Start-up

### Hiding

- The script's folder is parented to nil and `Archivable` is turned off ([V:38](Vanguard.lua#L38)).
- The script is renamed to 6 to 16 random characters every 1 to 4 seconds ([V:54](Vanguard.lua#L54)).
- At the end, the `script` global is cleared and the remote is destroyed on the client ([V:10757](Vanguard.lua#L10757)). The code still holds a reference to it.

### Finding its parts

The remote and the Actor are not looked up by name. `ObjectValue`s inside the script's folder point to them, and the class is checked ([V:21](Vanguard.lua#L21)). If there is no remote there, `ReplicatedStorage.Handshake` is used.

### Order

The script tells the server how far it got, so a client that gets stuck can be noticed:

| Stage | Meaning |
|---|---|
| `start` | the remote was found |
| `time-wait`, `time-ok` | waiting for the server clock, up to 30 s |
| `part-1` to `part-4` | groups of checks started |
| `checks` | waiting for at least 29 checks to be running, up to 30 s |
| `checks-stuck-N-of-29` | only N started |
| `ready` | everything is set up |

## 3. Settings and exceptions

There is no configuration from the server. Limits are written into the code, and most checks wait for several detections in a row.

### When checks pause

- Character checks wait until the player has been alive for 10 s.
- Camera and movement checks are skipped in states the game sets as attributes, such as `Seated`, `Ragdolled`, `OnCourt`, `HasBall`, `IsDunking`, `InCarMenu` or `StormUntil`.
- Loading screens, character creation and picture mode are skipped too ([V:5735](Vanguard.lua#L5735)).
- Codes 2301 to 2329 and 2361 are dropped if the player is within 80 studs of `(1500, 30, -1500)`, or has a ping above 2.5 s ([V:643](Vanguard.lua#L643)).

## 4. Network protocol

### Messages

On the `RemoteFunction`:

| Direction | Message | Content |
|---|---|---|
| client → server | `"s"` | start-up stage |
| client → server | `"k"` | asks for a table of masked numbers |
| client → server | `"r"` | client public key, and `L` or `P` for a normal or partial start |
| server → client | a number | challenge, answered with the [proof values](#proof-that-checks-still-run) |
| server → client | `"codes"` | asks for the queued reports |

On the Actor's `RemoteEvent`:

| Direction | Message | Content |
|---|---|---|
| client → server | `"c"` | a report, at most 60 characters for its own checks |
| client → server | `"a"` | still alive, every 20 s |
| server → client | `"q"` | a nonce |
| client → server | `"r"` | the nonce, a hash of it with a fixed key and the user ID, and whether the device is a console |

### Key exchange

([V:5246](Vanguard.lua#L5246), [V:5281](Vanguard.lua#L5281))

1. The client makes a private key from a GUID, clocks, random numbers and a table address, mixed with HMAC-SHA256.
2. The public keys are exchanged with X25519.
3. The session key is HMAC-SHA256 over the shared value and both public keys, using a secret written into the script.

An all-zero shared value is rejected. SHA-256, X25519 and ChaCha are all written in Luau inside the script. The curve code calls `task.wait()` every few steps, so it doesn't freeze the game.

### Asking for reports

([V:5301](Vanguard.lua#L5301)) The server sends `"codes"`, a nonce and an encrypted packet. Each message gets its own key:

```lua
key  = hmac(sessionKey, direction .. "|" .. nonce) -- "q" for requests, "a" for answers
data = chacha8(key, data)                          -- ChaCha with 8 rounds
```

The request can hold:

| Field | Use |
|---|---|
| nonce | must match the one sent outside the packet |
| canary | see [section 9](#9-traps-and-bait) |
| text | the name of an unknown GUI that may be reported again |
| token | makes the client add a fake report, see [section 9](#9-traps-and-bait) |

The answer holds the nonce, up to 200 of the newest reports, the platform, ten loop counters and two signatures:

- **Fixed:** HMAC with the session key over the nonce and reports.
- **Rotating:** HMAC over the nonce, reports and counters. Its key is replaced after every answer, so a skipped or repeated answer breaks the chain.

If there is no session key, the same values are returned without encryption.

### Proof that checks still run

26 checks each save the server time, scaled by their own number, every time they finish a round:

```lua
proof1 = serverTime() * 9224 -- in the check's loop

-- in the answer to a challenge
proof1 / 9224 + (challenge * 5.235 + challenge / 0.832 - 3121)
```

The server knows the numbers, so it can work out when each check last ran. If a check was stopped, its time gets old. The ten loop counters do the same for ten loops ([V:5331](Vanguard.lua#L5331)).

## 5. Executor detection

### Visible functions

Every 2 s the script looks for executor functions in its own environment, and tries things a normal script can't do: calling `loadstring`, or reading `game.HttpGet` and `game.HttpPost` ([V:1677](Vanguard.lua#L1677)). The environments of callers up the stack are searched for the same names ([V:699](Vanguard.lua#L699), [V:838](Vanguard.lua#L838)).

### Memory

([V:1904](Vanguard.lua#L1904)) Every 0.25 s:

- `collectgarbage("count")`, the same call with a null byte and random text added, and `gcinfo()` must all agree. 14 differences in a row are reported, since a hook usually changes only one of them.
- `collectgarbage` must fail with no argument or a bad one.
- Memory must not jump by about 15 MB, 3 times in a row.

Another check compares total memory with the sum of all memory tags, and looks for a known pattern of steps ([V:6157](Vanguard.lua#L6157)). A third looks for freezes over 2.5 s where many instances and a lot of memory appear at once ([V:4245](Vanguard.lua#L4245)).

### Services and names

- `VirtualInputManager` and `VirtualUser` must not exist.
- Studio-only services are looked up with a null byte after the name, such as `"UGCValidationService\0"`. They must not be found, while `"HttpService\0"` must be ([V:2420](Vanguard.lua#L2420)).

### Console

Everything written to the console is read ([V:3665](Vanguard.lua#L3665), [V:9360](Vanguard.lua#L9360)):

- over 50 words such as `hookfunction`, `rayfield` or `remote spy`, with a list of normal messages that are ignored
- exact messages printed by known hubs
- errors with `[string "` in them, which come from `loadstring`
- errors from a script path that doesn't exist in the game
- a message that is only a six-digit number

### MicroProfiler

([A:863](Actor.lua#L863)) The Actor sends raw commands to `MicroProfilerService`, takes a capture and searches it for `Script_Unknown`. Two or more in two captures in a row are reported. It only runs on desktop, about every 15 s.

## 6. GUI and asset detection

### Unknown GUIs

Every new child of PlayerGui is compared with a list of the game's own names. An unknown one is reported with its class, how many objects are inside, and its first few texts ([V:7687](Vanguard.lua#L7687)).

### Menus the script can't see

A menu in CoreGui can't be listed, but it still uses up input. If the game says a click was handled by a GUI, and none of the game's own GUIs are there, something else took it ([V:7943](Vanguard.lua#L7943)):

| Input | Needed |
|---|---|
| Clicks | 3 near each other within 15 s |
| Scrolling | 2 bursts of 4 within 120 s |
| Letters typed | 5 within 8 s, with no text box of the game focused |

Areas used by Roblox itself, such as the top bar, chat and purchase prompts, are ignored.

### Cursor and focus

([A:528](Actor.lua#L528)) For 10 s after a common menu key (Insert, Delete, Home, End, Page Up, Page Down or right Shift), the Actor watches for:

- the window losing focus with no sign of the player switching away
- the cursor jumping 80 pixels or more in one frame, then staying there

### Assets

About 240 image IDs and `rbxasset://` paths used by executors and hubs are watched for being loaded ([V:6379](Vanguard.lua#L6379)). The list is split into 55 groups, and the group number is added to 4600 for the report code.

A shorter list is checked in a constant loop, where the list itself is also counted to see if entries were removed ([V:4194](Vanguard.lua#L4194)).

## 7. Hook detection

### Who throws the error

([V:9141](Vanguard.lua#L9141))

```lua
xpcall(function()
    return game._ -- doesn't exist, so __index errors
end, function()
    if debug.info(2, "s") ~= "[C]" or debug.info(3, "f") ~= caller then
        hooked = true
    end
end)
```

The same is done for `__namecall` and `__newindex`. A separate script, `ReplicatedFirst.LoadCheck`, seems to do this earlier and leave its result in an attribute. It is not included.

### Nested coroutines

([V:1844](Vanguard.lua#L1844)) `xpcall`, `task.spawn`, `getfenv`, `debug.info` and `type` are wrapped in 197 coroutines and called wrongly. This is close to the engine's limit, so a hook that adds a call fails with a different error message.

### Other checks

| Check | What should happen |
|---|---|
| `rawset`, `rawget`, `next`, `select` and others | source `[C]`, line -1, correct name |
| Functions the script watches | same source, line, arguments and environment as before |
| A stack trace from a known error | identical every time, with no unknown script in it |
| `RemoteEvent.FireServer()` with `.` | `Expected ':' not '.'` |
| `workspace:Kick("")`, `workspace:FireServer(1)` | must error |
| `FireServer` with a table that contains itself | must error |
| `game.PlaceId = game.PlaceId` | must say the property is read only |
| Weak tables | their metatable must stay the same |
| CoreGui in a weak table | must disappear, or something is holding it |

## 8. Player and game checks

This is the largest part of the script, and the part most tied to the game.

### Movement

| Check | Limit |
|---|---|
| Walk speed | above 25, and more than 2 above the starting value |
| Jump | more than 10 power or 1.3 height above the starting value |
| Hip height | changed by more than 1.5 |
| Teleport | more than 12 studs, faster than 250 studs/s ([V:8504](Vanguard.lua#L8504)) |
| Noclip | torso parts with collision off, 3 s in a row |
| Body movers | any on the root part that the game doesn't use itself |
| Velocity | set by a script too many times in a few seconds |
| Walking without input | about 25 studs with no key, stick or touch ([V:9663](Vanguard.lua#L9663)) |
| `Humanoid:MoveTo` | walk target changed 3 times within 120 s |

### Combat

- **Aim** ([V:10194](Vanguard.lua#L10194)): asks the gun module where it aims and compares that with rays from the camera and mouse. It must be 4 studs and 1.5 degrees off, next to another player, 6 times within 90 s. The aim has to have been normal 20 times first.
- **Recoil** ([V:7201](Vanguard.lua#L7201)): measures the camera just before and after the game moves it. If most of the kick is gone by the next frame, something is undoing it.
- **Weapon values** ([V:6915](Vanguard.lua#L6915)): recoil, spread, fire rate, reload time and others are saved at the start and compared before every answer. Functions in the gun modules are checked for being replaced.
- **Hitboxes** ([V:3227](Vanguard.lua#L3227)): other players' root part, head and torso must not be larger than normal, allowing for body scale.

### Input

| Check | Needed |
|---|---|
| Keys or clicks while the window is unfocused | 5 within 30 s |
| Keys pressed and released in the same frame | 8 within 60 s |
| Clicks over 40 pixels from the last mouse position | 6 within 60 s |
| One key repeated with near-perfect timing | 20 presses, gaps within 40 ms of each other |
| Prompts used with no input | 4 within 120 s |
| Mouse and keyboard on a console | 300 movements and 40 keys |

### Visuals

Fog, brightness, ambient light, exposure, shadows, atmosphere, sky and clock time are compared with the game's normal ranges ([V:2887](Vanguard.lua#L2887), [V:5627](Vanguard.lua#L5627)). Field of view must be between 5 and 110.

### Values the server mirrors

The server keeps copies of some player attributes in a `DCVGr` configuration, and of name tags in a `DCVGText` attribute. If what the client shows is different after a few seconds, it is reported ([V:8745](Vanguard.lua#L8745), [V:8600](Vanguard.lua#L8600)). Cash, bank and hat labels are compared with the real data in the same way.

### Comparing two VMs

([A:317](Actor.lua#L317)) Every 5 s the main script sends the Actor its speed, jump, gravity, position, camera position and event counts. The Actor reads the same things itself:

- A value that differs 3 times in a row is reported.
- If the Actor sees at least 8 input, GUI, log or attribute events and the main script sees none, twice in a row, its events are being blocked.
- If the main script sends nothing for 30 s, it has stopped.
- The console history must not shrink by half, or stay the same while messages arrive.

A cheat that fakes a value in only one VM no longer matches.

## 9. Traps and bait

### Bait settings

([V:6802](Vanguard.lua#L6802)) A table that looks like anti-cheat settings:

```lua
{ AntiCheat = true, KickEnabled = true, MaxWalkSpeed = 21, Kick = ..., Detected = ..., Report = ... }
```

Nothing uses it. It is reported if a value changes, or if one of its functions is replaced or gives the wrong answer. A bait thread is watched for being closed or frozen.

### Guarded tables

- Six tables of random text report when a missing entry is read, which happens when a tool goes through everything in memory ([V:4551](Vanguard.lua#L4551)).
- The game's gun modules are emptied and replaced with a proxy. Reading or writing them from an executor's environment is reported ([V:1111](Vanguard.lua#L1111)).

### Bait names

`RunService` prints a warning when two functions are bound under the same name. The script binds `Aimbot`, `ESP`, `Noclip` and others itself, so a cheat that uses one of those names causes the warning ([V:9417](Vanguard.lua#L9417)).

### Canary

The server sends a short text. A separate check has to pick it up and hand it back, which shows up in a later answer as `4510:<text>`. If it never comes back, that check isn't running.

### Fake reports

([V:166](Vanguard.lua#L166)) With the right token, the client adds a report that looks real, such as `4593:12:480`, after 1 to 5 seconds. The server knows which one to expect. Someone who filters out reports would likely remove it as well, and that gives them away.

## 10. Self-protection

- **Report queue** ([V:524](Vanguard.lua#L524)): reports are encoded and kept twice, as a list and as one long string. If the list is cleared, it is rebuilt from the string and `4578:list` is added.
- **Watched tables** ([V:216](Vanguard.lua#L216)): important tables are reported if they lose entries.
- **Lost connections** ([V:3350](Vanguard.lua#L3350)): key events are checked every 3 to 7 s and connected again if something disconnected them.
- **Actor backup:** the Actor also leaves its reports in attributes `q1` to `q12`, where the main script picks them up. Blocking the Actor's remote is not enough to hide them.
- **Moving target:** the variable that holds the last detection is filled with random numbers every 5 s, and a guarded copy shows whether it was really changed.

## 11. Reporting

- A report is text: a code, sometimes followed by details, such as `4101` or `4552:ws:16.00:80.00`.
- Most are only sent once per session, and many checks have a limit on how many they add.
- In memory, each report is XORed with a changing key and has a checksum.
- They are decoded and sent when the server asks.

## 12. Report codes

### Executor and environment

| Code | Meaning |
|---|---|
| `1281`, `8722`, `4107`, `4405` | `HttpPost` or `HttpGet` can be read |
| `6563` | `loadstring` works |
| `2001` to `2024` | executor function visible, one code each |
| `2100`, `2132` to `2134` | executor environment in the call stack |
| `2210` to `2213` | Studio-only service present |
| `2214` | `HttpService` not found |
| `4108` | `RobloxLocked` can be written |
| `4109` | known memory pattern |
| `4301` to `4304` | executor asset folder found |
| `4561`, `8965` | `VirtualUser` or `VirtualInputManager` present |
| `4588` | unknown scripts in a MicroProfiler capture |
| `4601` to `4655`, `5212`, `5213` | known asset loaded |
| `7720` to `7723` | memory functions disagree, accept bad arguments, or memory jumps |

### Hooks

| Code | Meaning |
|---|---|
| `1235`, `1463`, `4570`, `5345`, `7422` | wrong error through nested coroutines |
| `2050`, `2080`, `2090`, `2150` | wrong or missing error |
| `2110`, `2111` | environment changed |
| `2140` | weak table changed |
| `4401` to `4404` | bad call was accepted |
| `4513` | built-in function replaced |
| `4575` to `4577` | metamethod hooked, or `LoadCheck` missing or stalled |
| `5427` to `5429` | stack trace, function or environment changed |
| `6767` | CoreGui is being held |

### Console and GUI

| Code | Meaning |
|---|---|
| `2030` to `2032` | error from an unknown script |
| `3000` to `3003` | suspicious message or error |
| `3031` to `3033` | six-digit message, script path that doesn't exist, `[string "` |
| `4560` | message from a known hub |
| `4564` | known ESP or hitbox object |
| `4583` | known action name bound |
| `4586`, `4587` | focus lost or cursor jumped after a menu key |
| `4701` | unknown GUI in PlayerGui |
| `4702` to `4705` | clicks, scrolling, typing, or both, used by an unknown GUI |
| `5214` | text box named `Input` focused outside PlayerGui |

### Player

| Code | Meaning |
|---|---|
| `2320` | noclip |
| `2340` | body mover |
| `2361` | negative ping |
| `4101` to `4103` | walk speed, jump, hip height |
| `4104`, `4106` | several Humanoids, sitting without a seat |
| `4541` | weapon value or function changed, or recoil undone |
| `4563` | velocity set too often |
| `4572` | mouse and keyboard on a console |
| `4590` | `MoveTo` used |
| `4593`, `4594` | walking or using prompts without input |
| `4801` | teleport, with a counter |
| `4955` | aim doesn't match the camera or mouse |
| `4956` | auto-jump turned off on the Humanoid only |
| `8966` to `8969` | input while unfocused, same-frame taps, wrong click position, perfect timing |

### World and visuals

| Code | Meaning |
|---|---|
| `1387` | `ReachOutlineEdge` in Workspace |
| `2300` | gravity |
| `2301` to `2318`, `2323` to `2325` | lighting, sky, atmosphere, clock |
| `2322` | ForceField material on the held weapon |
| `2330`, `2331` | field of view too high or low |
| `2400` to `2403` | enlarged hitbox |
| `3101` | long freeze with many new instances |
| `4110`, `4111` | name tag changed or text added |
| `4112`, `4113` | attribute or stat label doesn't match the server |

### Tampering

| Code | Meaning |
|---|---|
| `3010` to `3014`, `4219` | connection was cut |
| `3020`, `4558` | something added to ReplicatedFirst |
| `3030` | Studio selection changed |
| `4510`, `4518` | answer to a canary or fake report token, not a detection |
| `4511`, `4512`, `4514` | internal values changed |
| `4520` to `4522` | bait settings or thread changed |
| `4550`, `4551` | main script's events blocked, console history changed |
| `4552` | the two VMs disagree |
| `4556` | main script stopped |
| `4557` | message passed on through the Actor |
| `4562` | bait name used |
| `4578` | report queue or watched table changed |
| `4596` | stack overflow count |
| `4598` | console check gives two different answers |
| `5123`, `5124`, `5421`, `5424` to `5426` | guarded gun module accessed |
| `5211` | asset list changed |
| `5222`, `5223` | trap table read or changed |

## 13. Building the server side

Nothing here is from a server. This is what the client expects one to do.

| Job | Notes |
|---|---|
| Provide the links | `ObjectValue`s to the remote and the Actor, and one in the Actor to its `RemoteEvent` |
| Answer `"r"` | with a public key as 64 hex characters, then derive the same session key |
| Record stages | a client that never reaches `ready` is stuck or was stopped |
| Ask regularly | reports only leave the main script when the server asks |
| Check both signatures | and move the rotating key forward after every answer |
| Send challenges | and check that all 26 times and ten counters keep moving |
| Use canaries and tokens | and treat a missing one as a signal |
| Listen to the Actor | no `"a"` for a while means it stopped |
| Keep the mirrors updated | `DCVGr` and `DCVGText`, or normal players will be reported |

The client can always be changed by whoever runs it, so the server should treat every value as a claim and check movement, damage and purchases itself.

## 14. Oddities in this copy

- **Console history** ([V:4083](Vanguard.lua#L4083)): the condition appears inverted, so new messages are skipped and `3003` almost never happens. It isn't known whether the original does the same. New messages are still checked by `3000`.
- **Guarded gun modules** ([V:1192](Vanguard.lua#L1192)): converting one to text calls a number as a function, so it errors before `5426` is reported.
- **Unused variable** ([V:1292](Vanguard.lua#L1292)): `p100 = 0` sets a global that nothing reads.
- **Unused values:** the numbers received through `"k"` are decoded, but nothing in this copy uses them.
- **Proof 9** is set once at the start and never updated.

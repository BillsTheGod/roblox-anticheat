# Roblox Anti-Cheat

A client-side anti-cheat for Roblox, in two versions. It detects executors, hooks, explorers, remote spies, UI libraries and script hubs, and reports them to the server.

- [`Zenith/Zenith_Original.luau`](Zenith/Zenith_Original.luau): version A
- [`Zenith/Zenith_Modified.luau`](Zenith/Zenith_Modified.luau): version B

For how it works in depth, see [TECHNICAL.md](Zenith/TECHNICAL.md).

> [!NOTE]
> This is public and was posted for learning purposes. Do not expect support or a copy-and-paste version: the server side is not included, so develop your own, along with your own improvements.

## Differences

| | A | B |
|---|---|---|
| On detection | Reports to the server | Reports to the server and, by default, kicks the player after 1 second |
| Action per check | No, the server decides | Yes: kick, log only or none |
| Executors found by name | Potassium, Volcano, Velocity, Madium, Xeno | Potassium, Volcano, Velocity, Madium, Wave, Volt, Solara, Seliware, Real |
| Infinite Yield memory scan | Yes | No |
| ShadowProbe (separate executor report) | No | Yes |
| Restricted call, signal and property spoofing checks | Yes | Not in this file |
| Encryption and network code | Inside the script | In separate modules |

## Not included

- The server side
- The modules `NetworkClientSync` (A), `RigSync`, `RigCodec` and `RigChannel` (B)
- The separate Actor scripts

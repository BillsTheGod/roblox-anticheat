# Roblox Anti-Cheats

A collection of client-side anti-cheats for Roblox. Each one has its own folder, with a `TECHNICAL.md` that explains in depth how it works.

> [!NOTE]
> Use this as a learning source. Server-side scripts and the ModuleScripts that the code mentions are not included, so nothing here works as a copy-and-paste anti-cheat.

## Anti-cheats

- **[Zenith](Zenith/TECHNICAL.md)**

  Zenith looks for the tools used to cheat. It checks whether an executor, explorer, remote spy or script hub is present, even if the player hasn't done anything with it yet. It is not tied to one game.

  - Finds executors by checking whether their function names already exist in memory, using only `gcinfo()`
  - Watches CoreGui for known exploit menus through `CollectionService`
  - Detects hooks on `__index`, `__newindex` and `__namecall`
  - Plants bait tables, functions and objects that report when something touches them
  - Detects Dex and other explorers by checking what keeps a destroyed object alive
  - Sends an encrypted heartbeat every 2 seconds, so the server can tell if the script stops

- **[Vanguard](Vanguard/TECHNICAL.md)**

  It checks for executors and hooks, but most of it looks at what the player does and whether the game has been changed.

  - **Movement:** walk speed, jump power, noclip, physics movers, teleports and walking without any input
  - **Combat:** compares where the gun aims with the camera and mouse, and watches for changed weapon values and removed recoil
  - **Input:** clicks while the window is unfocused, key presses that start and end in the same frame, and clicks repeated with near-perfect timing
  - **Hidden menus:** notices clicks, scrolling and typing that go to an interface the game doesn't own
  - **Console:** reads the log for messages left by known scripts and hubs
  - **Visuals:** lighting, field of view and enlarged hitboxes
  - **Self-protection:** uses bait values and fake reports to catch anyone changing the script or filtering what it sends

## What is not included

- Any server-side script
- The ModuleScripts that the code mentions
- Actor scripts

## Using this to learn

- Start with the `TECHNICAL.md` in a folder, then open the source next to it.
- Pick one check and work out what it expects on a normal client before looking at what sets it off.
- Think about false positives. Many checks wait for several detections in a row, or skip moments such as loading, respawning or low FPS.
- Build your own version instead of copying one. Known checks are the first ones people bypass.
- Never trust the client on its own. Anyone running these scripts can change them, so the server should check movement, damage and purchases itself.

# CJS Mod Diagnostics

Bounded runtime diagnostics for supported Project Zomboid mods. Adapters observe
high-risk boundaries and report compact context to the normal Project Zomboid log
without changing the wrapped mod's behavior.

## Supported adapters

- Wandering Zombies WIP path requests

The Wandering Zombies adapter records startup configuration, the active native or
Java pathfinding backend, sampled normal path requests, throttled warnings for
suspicious requests, and a five-second heartbeat.
Warnings include unloaded target candidates, forced pathfinding, long paths,
bursts, and paths near the physics-overflow coordinates seen in the affected save.

Diagnostics are written to the normal Project Zomboid console log. The adapter does
not cancel requests, alter sandbox settings, retain game objects, or catch errors
from the wrapped mod.

## Temporary melee targeting trace

To diagnose a zombie dropping out of the melee outline after a hit, run in the
in-game Lua console:

```lua
require("CJSModDiagnostics/MeleeProbe").start()
```

The trace is dormant until explicitly started. For 90 seconds it observes only
the last zombie struck with a melee weapon, for five seconds after each hit,
sampling at most ten times per second. It logs state changes and at most two
steady-state samples per second, with a hard cap of 180 records. Output in
`console.txt` starts with `[CJSMeleeProbe]`. It records targeting-list membership,
health, AI state, reaction, standing/ground targeting flags, Real Limbs ownership,
shootability, distance and weapon range. It changes no combat or save data.
Stop early with `require("CJSModDiagnostics/MeleeProbe").stop()`.

This is diagnostic instrumentation; the upright-stagger targeting failure still
requires an in-game trace before choosing a repair.

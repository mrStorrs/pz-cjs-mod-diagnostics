# Upright melee target investigation

No confirmed gameplay cause yet. The disappearance of the outline is consistent
with removal from the engine's melee hit list: CombatManager.highlightMeleeTargets
uses calculateAttackVars/calculateHitInfoList and highlights only that list.
The same engine gates feed weapon collision selection. Inspected active 42.22.2
CombatManager/IsoZombie/IsoMovingObject/IsoGameCharacter bytecode/source, installed
Real Limbs 0.5.0, Viewpoint CrosshairAim/CombatHooks and candidate handling, CJS melee
damage patches, Vorpal stagger handling and installed Lua writes to shootability,
reactions and damage immunity. No causal exception or proven immunity timer found.

Steam Real Limbs jar differs from live despite identical 0.5.0 metadata. Source
diff includes finite skeleton validation and a zero-length hit-direction guard;
these are not proof of this user's symptom. Neither payload changed.

Probe review: dormant module; explicit activation; local melee hitter only;
one referenced victim, released after five seconds; 100 ms sample interval;
steady records at 500 ms; 90 second lifetime; 180 record hard cap; both event
listeners removed on stop. No world/zombie scans, setters, reflection, sandbox
changes or persistent modData. Lua uses no package/next or dynamic Java probes.
Current native signatures verified for getTimestampMs, getHitInfoList,
getCurrentStateName, getDotWithForwardDirection and targeting flags; Real Limbs
Lua provides active getVariableBoolean usage. Existing generic 42 payload remains
selected; added lowercase common companion, valid existing poster and live direct
project symlink. No load-list change needed: cjsModDiagnostics already enabled.

Validation: Lua 5.1 syntax, dormant/rejection/recovery/throttle/expiry/cap tests with
package=nil and next=nil, existing Wandering Zombies test, diff whitespace check.
Read-only runtime reproduction remains required. User must activate the probe in
the existing game and reproduce, then console.txt can identify failed state gates.
No claim of gameplay repair or in-game validation. No automatic save backup;
SHA-verified configuration/module rollback copies at
.runtime/melee-target-probe/rollback-20261117-165811 in the workspace.

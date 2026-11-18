local now, messages = 0, {}
local function event()
    local callbacks = {}
    return {
        Add = function(fn) assert(not callbacks[fn]); callbacks[fn] = true end,
        Remove = function(fn) callbacks[fn] = nil end,
        fire = function(...) for fn in pairs(callbacks) do fn(...) end end,
        count = function() local n = 0; for _ in pairs(callbacks) do n = n + 1 end; return n end,
    }
end
Events = {OnTick = event(), OnHitZombie = event()}
getTimestampMs = function() return now end
local listed, prone, shootable, health = true, false, true, 1
local zombie = {
    getID = function() return 12 end, getX = function() return 0.8 end,
    getY = function() return 0 end, getZ = function() return 0 end,
    getCurrentStateName = function() return "reallimbs" end,
    getHitReaction = function() return "" end,
    isShootable = function() return shootable end,
    isProne = function() return prone end, isOnFloor = function() return false end,
    isDead = function() return false end, getCurrentSquare = function() return {} end,
    getVariableBoolean = function() return true end, getHealth = function() return health end,
}
local player = {
    getX = function() return 0 end, getY = function() return 0 end, getZ = function() return 0 end,
    getDotWithForwardDirection = function() return 1 end,
    isAiming = function() return true end, isAimAtFloor = function() return false end,
    getHitInfoList = function() return {
        size = function() return listed and 1 or 0 end,
        get = function() return {getObject = function() return zombie end} end,
    } end,
}
getPlayer = function() return player end
local weapon = {
    isRanged = function() return false end, getFullType = function() return "Base.Hammer" end,
    getMaxRange = function() return 1 end, getRangeMod = function() return 1 end,
}
local originalPrint = print
print = function(message) messages[#messages + 1] = message end
package, next = nil, nil
local probe = dofile("42/media/lua/client/CJSModDiagnostics/MeleeProbe.lua")
assert(Events.OnTick.count() == 0, "probe must be dormant until requested")
probe.start(); probe.start()
assert(Events.OnHitZombie.count() == 1 and Events.OnTick.count() == 1)
Events.OnHitZombie.fire(zombie, {}, nil, weapon)
assert(#messages == 2, "other players must not be monitored")
Events.OnHitZombie.fire(zombie, player, nil, weapon)
assert(messages[#messages]:find("listed=true", 1, true))
listed, shootable = false, false
now = 100; Events.OnTick.fire()
assert(messages[#messages]:find("shootable=false", 1, true))
assert(messages[#messages]:find("listed=false", 1, true))
listed, shootable = true, true
now = 200; Events.OnTick.fire()
assert(messages[#messages]:find("listed=true", 1, true))
local count = #messages
now = 250; Events.OnTick.fire()
assert(#messages == count, "sampling must be throttled")
now = 5200; Events.OnTick.fire()
assert(#messages == count, "victim must be released after five seconds")
now = 90000; Events.OnTick.fire()
assert(Events.OnTick.count() == 0 and Events.OnHitZombie.count() == 0)
probe.start()
for i = 1, 180 do Events.OnHitZombie.fire(zombie, player, nil, weapon) end
assert(Events.OnTick.count() == 0 and Events.OnHitZombie.count() == 0, "record limit must stop tracing")
assert(health == 1, "probe must not alter health")
originalPrint("PASS: dormant probe records rejection/recovery, throttles samples, releases victim, expires and enforces record cap")

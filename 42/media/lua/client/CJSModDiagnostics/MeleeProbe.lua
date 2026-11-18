local Probe = {}
local player, victim, weapon
local expires, watchUntil, sampleAt, reportAt, previous, lines
local tick, hit

function Probe.stop()
    Events.OnTick.Remove(tick)
    Events.OnHitZombie.Remove(hit)
    player, victim, weapon = nil, nil, nil
end

local function sample(now, event)
    if not victim or not weapon then return end
    local listed = false
    local hits = player:getHitInfoList()
    for i = 0, hits:size() - 1 do
        if hits:get(i):getObject() == victim then listed = true; break end
    end
    local flags = table.concat({
        "state=" .. tostring(victim:getCurrentStateName()),
        "reaction=" .. tostring(victim:getHitReaction()),
        "shootable=" .. tostring(victim:isShootable()),
        "prone=" .. tostring(victim:isProne()),
        "floor=" .. tostring(victim:isOnFloor()),
        "dead=" .. tostring(victim:isDead()),
        "square=" .. tostring(victim:getCurrentSquare() ~= nil),
        "rl=" .. tostring(victim:getVariableBoolean("rlActive")),
        "aimFloor=" .. tostring(player:isAimAtFloor()),
        "aiming=" .. tostring(player:isAiming()),
        "listed=" .. tostring(listed),
    }, " ")
    if event or flags ~= previous or now >= reportAt then
        local dx, dy = victim:getX() - player:getX(), victim:getY() - player:getY()
        print(string.format("[CJSMeleeProbe] event=%s zombie=%s weapon=%s hp=%.3f distance=%.3f range=%.3f dot=%.3f dz=%.3f %s",
            event or "sample", tostring(victim:getID()), weapon:getFullType(), victim:getHealth(),
            math.sqrt(dx * dx + dy * dy), weapon:getMaxRange(player) * weapon:getRangeMod(player),
            player:getDotWithForwardDirection(victim:getX(), victim:getY()), victim:getZ() - player:getZ(), flags))
        previous, reportAt, lines = flags, now + 500, lines + 1
    end
    if lines >= 180 then Probe.stop() end
end

tick = function()
    local now = getTimestampMs()
    if now >= expires or getPlayer() ~= player then
        Probe.stop()
    elseif victim and now >= watchUntil then
        victim, weapon = nil, nil
    elseif victim and now >= sampleAt then
        sampleAt = now + 100
        sample(now)
    end
end

hit = function(zombie, wielder, bodyPart, usedWeapon)
    if wielder ~= player or not usedWeapon or usedWeapon:isRanged() then return end
    local now = getTimestampMs()
    victim, weapon = zombie, usedWeapon
    watchUntil, sampleAt, reportAt = now + 5000, now + 100, now
    previous = nil
    sample(now, "hit")
end

function Probe.start()
    Probe.stop()
    player = getPlayer()
    if not player then return end
    expires, lines = getTimestampMs() + 90000, 0
    Events.OnTick.Add(tick)
    Events.OnHitZombie.Add(hit)
    print("[CJSMeleeProbe] started: 90 seconds, last struck zombie only, at most 180 records")
end

return Probe

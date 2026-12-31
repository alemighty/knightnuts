--- The Knight cuts the box into three slabs that slip past each other like a broken photograph.
--- Swords run through two of the slabs; the third one is safe.
local FaultLine, super = Class(KnightWave)

local HALF, SLAB = 84, 56       -- half the width of the box, height of one slab

function FaultLine:init()
    super.init(self)
    self:setBox(HALF * 2, SLAB * 3)
    self.slip = { 0, 0, 0 }
end

function FaultLine:slabOf(y)
    return MathUtils.clamp(math.floor((y - self.box:top()) / SLAB) + 1, 1, 3)
end

--- The outline of the three slabs, without the corners that disappear when two of them line up.
function FaultLine:outline()
    local right, left = {}, {}
    for i = 1, 3 do
        local s, y = self.slip[i], (i - 1) * SLAB - SLAB * 1.5
        if i == 1 or math.abs(s - self.slip[i - 1]) > 0.5 then
            if i > 1 then
                table.insert(right, { self.slip[i - 1] + HALF, y })
                table.insert(left, 1, { self.slip[i - 1] - HALF, y })
            end
            table.insert(right, { s + HALF, y })
            table.insert(left, 1, { s - HALF, y })
        end
    end
    table.insert(right, { self.slip[3] + HALF, SLAB * 1.5 })
    table.insert(left, 1, { self.slip[3] - HALF, SLAB * 1.5 })
    for _, p in ipairs(left) do table.insert(right, p) end
    return right
end

function FaultLine:update()
    if self.sliding then
        local soul = Game.battle.soul
        local slab = soul and self:slabOf(soul.y)
        if soul and not soul.transitioning then     -- the slab takes the SOUL with it
            local x, y = soul:getExactPosition()
            soul:setExactPosition(x + self.slip[slab] - (self.old_slip[slab] or self.slip[slab]), y)
        end
        self.old_slip = { unpack(self.slip) }
        self.box:setPoints(self:outline())
    end
    super.update(self)
end

function FaultLine:slide(slip, warn)
    local box = self.box
    for i = 1, 2 do
        if math.abs(slip[i] - slip[i + 1] - (self.slip[i] - self.slip[i + 1])) > 1 then
            self:cut(box.bx, box:top() + i * SLAB, i == 1 and math.pi or 0, { warn = warn, width = 12, hold = 0.1, damage = 45 })
        end
    end
    self:pose("attackready")
    self.timer:after(warn, function()
        self:pose("attack", 1 / 24)
        self:sound("bigcut", 0.6, 1.1)
        self:quake(5)
        self:hitstop(0.05)
        self.old_slip, self.sliding = { unpack(self.slip) }, true
        self.timer:tween(0.2, self.slip, slip, "out-back", function() self.sliding = false box:setPoints(self:outline()) end)
        self:sound("screenshake", 0.6, 0.8)
    end)
end

--- Swords line up outside a slab and run through it.
function FaultLine:pierce(slab, from, warn)
    local box = self.box
    local y, x = box:top() + (slab - 0.5) * SLAB, box.bx + self.target[slab] + from * (HALF + 26)
    for i = -1, 1 do
        self:blade("sharp", x + from * math.abs(i) * 10, y + i * 17, { trail = true, damage = 45 }):appear(0.12)
            :windUp(warn, from > 0 and math.pi or 0, 9, 1.6, 19, 22)
    end
end

function FaultLine:attack(wait)
    self:darken(0.55)
    wait(0.35)
    local swing, warn, aim = 1, 0.6, 0.72
    for round = 1, 6 do
        local far = 26 + round * 4
        self.target = { far * swing, 0, -far * swing }
        if round % 3 == 0 then self.target = { far * swing, -far * swing, far * swing } end
        self:slide(self.target, warn)
        wait(warn + 0.1)
        -- the safe slab is always a neighbour of the one the SOUL is in, so it can be reached
        local _, sy = self:soulPos()
        local here = self:slabOf(sy)
        local safe = here == 2 and (love.math.random(2) == 1 and 1 or 3) or 2
        for slab = 1, 3 do
            if slab ~= safe then self:pierce(slab, slab % 2 == 0 and swing or -swing, aim) end
        end
        wait(aim + 0.12)
        swing, warn, aim = -swing, warn - 0.03, aim - 0.02
    end
    -- everything slams back into one piece
    self.target = { 0, 0, 0 }
    self:slide(self.target, 0.5)
    wait(0.72)
    self:sound("snd_closet_impact", 0.8)
    self:flash(0.4)
    self.box:knock(0, 9)
    self:punch(0.05)
    wait(0.15)
    self:cut(self.box.bx, self.box.by, math.pi / 2, { warn = 0.5, width = 20, hold = 0.12 })
    self:dash(self.box.bx, self.box.by, math.pi / 2)
    wait(0.85)
end

return FaultLine

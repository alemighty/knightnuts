--[[
    Moves and reshapes the engine's own battle box during an attack, so the SOUL's collision stays the engine's.
    Tween these with :to(time, {...}):  bx, by (centre), bw, bh (size).
    `points` replaces the rectangle with any outline: { {x, y}, ... } measured from the centre, clockwise.
    It carries the SOUL along when the box moves, and puts it back inside if a fast wall ever passes it.
]]
local KnightBox, super = Class(Object)

function KnightBox:init()
    super.init(self)
    local arena = Game.battle.arena
    self.arena, self.debug_select = arena, false
    self.bx, self.by, self.bw, self.bh = arena.x, arena.y, arena.width, arena.height
    self.kx, self.ky, self.kvx, self.kvy = 0, 0, 0, 0       -- knocks spring back by themselves
    self.points, self.changed = nil, false
end

function KnightBox:left() return self.bx - self.bw / 2 end
function KnightBox:right() return self.bx + self.bw / 2 end
function KnightBox:top() return self.by - self.bh / 2 end
function KnightBox:bottom() return self.by + self.bh / 2 end

function KnightBox:to(time, target, ease, after)
    return self.wave.timer:tween(time, self, target, ease or "in-out-quad", after)
end

function KnightBox:knock(x, y)
    self.kvx, self.kvy = self.kvx + x, self.kvy + y
end

function KnightBox:setPoints(points)
    self.points, self.changed = points, true
end

function KnightBox:update()
    super.update(self)
    if self.arena:isRemoved() then return end
    self.kvx = (self.kvx - self.kx * 0.22 * DTMULT) * 0.80 ^ DTMULT
    self.kvy = (self.kvy - self.ky * 0.22 * DTMULT) * 0.80 ^ DTMULT
    self.kx, self.ky = self.kx + self.kvx * DTMULT, self.ky + self.kvy * DTMULT
    if math.abs(self.kx) + math.abs(self.ky) + math.abs(self.kvx) + math.abs(self.kvy) < 0.05 then
        self.kx, self.ky, self.kvx, self.kvy = 0, 0, 0, 0
    end
    self:apply()
end

function KnightBox:apply()
    local arena, soul = self.arena, Game.battle.soul
    local x, y = self.bx + self.kx, self.by + self.ky
    local dx, dy = x - (self.was_x or x), y - (self.was_y or y)
    self.was_x, self.was_y = x, y

    local w, h = self.bw / 2, self.bh / 2
    local points = self.points or { { -w, -h }, { w, -h }, { w, h }, { -w, h } }
    local x1, y1, x2, y2 = math.huge, math.huge, -math.huge, -math.huge
    for _, p in ipairs(points) do
        x1, y1, x2, y2 = math.min(x1, p[1]), math.min(y1, p[2]), math.max(x2, p[1]), math.max(y2, p[2])
    end
    if self.changed or self.bw ~= self.done_w or self.bh ~= self.done_h then
        self.changed, self.done_w, self.done_h = false, self.bw, self.bh
        local shape = {}        -- the engine measures an outline from its top left corner
        for i, p in ipairs(points) do shape[i] = { p[1] - x1, p[2] - y1 } end
        arena:setShape(shape)
    end
    arena:setPosition(x + (x1 + x2) / 2, y + (y1 + y2) / 2)

    if soul and not soul.transitioning then
        if dx ~= 0 or dy ~= 0 then
            local sx, sy = soul:getExactPosition()
            soul:setExactPosition(sx + dx, sy + dy)
        end
        self:containSoul(soul)
    end
end

--- The box pushes the SOUL off a wall it touches, but the engine can't bring it back from outside.
function KnightBox:containSoul(soul)
    local arena = self.arena
    local lx, ly = arena:getTransform():inverseTransformPoint(soul.x, soul.y)
    local shape, inside, best, bx, by, nx, ny = arena.shape, false, math.huge, 0, 0, 0, 0
    for i = 1, #shape do
        local p, q = shape[i], shape[i % #shape + 1]
        if (p[2] > ly) ~= (q[2] > ly) and lx < (q[1] - p[1]) * (ly - p[2]) / (q[2] - p[2]) + p[1] then inside = not inside end
        local ex, ey = q[1] - p[1], q[2] - p[2]
        local length = math.sqrt(ex * ex + ey * ey)
        local t = MathUtils.clamp(((lx - p[1]) * ex + (ly - p[2]) * ey) / (length * length), 0, 1)
        local cx, cy = p[1] + ex * t, p[2] + ey * t
        local d = MathUtils.dist(lx, ly, cx, cy)
        if d < best then best, bx, by, nx, ny = d, cx, cy, -ey / length, ex / length end     -- (nx, ny) points inwards
    end
    if inside then return end
    local wx, wy = arena:getTransform():transformPoint(bx + nx * 10, by + ny * 10)
    soul:setExactPosition(wx, wy)
end

return KnightBox

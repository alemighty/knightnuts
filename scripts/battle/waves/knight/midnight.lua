--- The box becomes a clock face with two swords for hands. The long one sweeps the whole face, the short one can be
--- walked around. The hours fire at the SOUL, a bell turns time around, and at midnight all twelve strike.
local Midnight, super = Class(KnightWave)

local RADIUS = 92

function Midnight:init()
    super.init(self)
    self:setBox(RADIUS * 2, RADIUS * 2, 320, 170)
    self:setSoulOffset(0, 54)
    self.way = TableUtils.pick({ 1, -1 })       -- clockwise or not
    self.long, self.short, self.turn = -math.pi / 2, -math.pi / 2 - 0.5 * self.way, 0
    self.hours = {}
end

function Midnight:update()
    super.update(self)
    self.long = self.long + self.turn * DT
    self.short = self.short + self.turn * 0.3 * DT
end

function Midnight:paint(stage)
    local x, y = self.box.bx, self.box.by
    Draw.setColor(1, 1, 1, stage.dark)
    love.graphics.setLineWidth(2)
    love.graphics.circle("line", x, y, 142, 48)
    for i = 0, 59 do
        local a, r = i / 60 * math.pi * 2, i % 5 == 0 and 130 or 137
        love.graphics.line(x + math.cos(a) * r, y + math.sin(a) * r, x + math.cos(a) * 142, y + math.sin(a) * 142)
    end
    love.graphics.setLineWidth(1)
end

--- size 2 reaches from the middle to the rim, size 1 only halfway.
function Midnight:hand(name, size, speed)
    local hand = self:blade("sword", self.box.bx, self.box.by, { size = size, damage = 45, tag = name })
    hand.route = function(ahead)
        local angle = self[name] + self.turn * speed * ahead
        local out = 21 * size
        return self.box.bx + math.cos(angle) * out, self.box.by + math.sin(angle) * out, angle
    end
    hand:appear(0.5)
    return hand
end

function Midnight:hour(i)
    local a = i / 12 * math.pi * 2 - math.pi / 2
    local star = self:blade("star", self.box.bx + math.cos(a) * 116, self.box.by + math.sin(a) * 116, { size = 1, damage = 38, tag = "hour" })
    star:appear(0.3)
    self.hours[i] = star
end

function Midnight:strike(i, warn, speed)
    local star = self.hours[i]
    if not star or star:isRemoved() or star.wind then return end
    star.trail = true
    star:windUp(warn, self:soulAngle(star.x, star.y), speed, 0, nil, 14)
    self:fx("burst", star.x, star.y, { size = 26, time = 0.25 })
    self.hours[i] = nil
end

function Midnight:chime(pitch)
    self:sound("bell", 0.9, pitch)
    self:fx("ring", self.box.bx, self.box.by, { size = 210, time = 0.5 })
    self:quake(4)
    self:punch(0.03)
end

function Midnight:attack(wait)
    local ring = {}
    for i = 0, 15 do
        local a = (i + 0.5) / 16 * math.pi * 2
        ring[i + 1] = { math.cos(a) * RADIUS, math.sin(a) * RADIUS }
    end
    self.box:setPoints(ring)
    self.backdrop.paint = function(stage) self:paint(stage) end
    self:chime(0.7)
    self:darken(0.85, 0.5)
    self:pose("spellready")
    self:hand("long", 2, 1)
    self:hand("short", 1, 0.3)
    for i = 1, 12 do self:hour(i) end
    wait(0.8)

    local tick, order = 0, TableUtils.shuffle({ 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12 })
    self.timer:tween(0.8, self, { turn = 1.3 * self.way })
    self.timer:every(0.5, function()
        if self.over then return false end
        if self.holding then return end
        tick = tick + 1
        local i = order[(tick - 1) % 12 + 1]
        self:sound("locker", 0.35, tick % 2 == 0 and 1.6 or 1.9)     -- tick, tock
        self:strike(i, 0.45, 4.4)
        self.timer:after(1, function() if not self.over then self:hour(i) end end)
    end)
    for i = 1, 2 do
        wait(2.5)
        -- the bell: everything stops, then runs the other way
        self.holding = true
        self:chime(0.8 + i * 0.1)
        self.timer:tween(0.3, self, { turn = 0 }, "out-quad")
        wait(0.6)
        self.holding = false
        self.timer:tween(0.6, self, { turn = (i % 2 == 1 and -1.45 or 1.5) * self.way })
    end
    wait(2.1)
    self.over = true
    self.timer:tween(0.3, self, { turn = 0 }, "out-quad")
    for _, b in ipairs(self.bullets) do if b.tag == "long" or b.tag == "short" then b:vanish(0.3) end end
    wait(0.5)
    self:pose("attackreadyalt")
    for i = 1, 12 do if not self.hours[i] then self:hour(i) end end
    wait(0.4)
    self:chime(0.6)
    for i = 1, 12 do
        self:strike(i, 0.5, 5)
        self:sound("bell_bounce_short", 0.5, 0.8 + i * 0.03)
        wait(0.13)
    end
    wait(1.3)
end

return Midnight

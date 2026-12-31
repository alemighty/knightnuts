--- Swords rain down until an enormous eye opens around the box. While it looks, the music is gone, everything hangs
--- in the air, and whoever moves gets cut. The first slip is only a warning.
local TheStare, super = Class(KnightWave)

function TheStare:init()
    super.init(self)
    self:setBox(196, 150)
    self.open, self.flow, self.rain, self.slips, self.rest = 0, 1, 0, 0, 0
end

local function lid(x, height) return height * (1 - math.abs(x) ^ 2.2) end

function TheStare:paint(stage)
    if self.open <= 0.01 then return end
    local cx, cy, wide, height = self.box.bx, self.box.by, 292, 158 * self.open
    local upper, lower = {}, {}
    for i = 0, 28 do
        local x = i / 14 - 1
        table.insert(upper, cx + x * wide)
        table.insert(upper, cy - lid(x, height))
        table.insert(lower, cx + x * wide)
        table.insert(lower, cy + lid(x, height) * 0.92)
    end
    Draw.setColor(1, 1, 1, 1)
    love.graphics.setLineWidth(4)
    love.graphics.line(upper)
    love.graphics.line(lower)
    love.graphics.setLineWidth(2)
    -- the iris: spokes around the box, only where the lids leave room
    for i = 0, 71 do
        local a = i / 72 * math.pi * 2
        local from, to = 132, i % 2 == 0 and 158 or 147
        local x, y = math.cos(a) * to, math.sin(a) * to
        if math.abs(y) < lid(x / wide, height) - 5 then
            love.graphics.line(cx + math.cos(a) * from, cy + math.sin(a) * from, cx + x, cy + y)
        end
    end
    for i = -3, 3 do        -- lashes
        local x = i * 0.24
        local y = lid(x, height)
        love.graphics.line(cx + x * wide, cy - y - 5, cx + x * wide * 1.12, cy - y - 5 - 22 * self.open)
    end
    love.graphics.setLineWidth(1)
end

function TheStare:drop()
    local sx = self:soulPos()
    local x = love.math.random(3) == 1 and sx or MathUtils.random(self.box:left() + 6, self.box:right() - 6)
    local sword = self:blade("small", MathUtils.clamp(x, self.box:left() + 6, self.box:right() - 6), -20, { angle = math.pi / 2, trail = true, tag = "rain" })
    sword.route = function(ahead) return sword.x, sword.y + 6 * self.flow * ahead * 30 end
    sword.mover = function(b)
        b.y = b.y + 6 * self.flow * DTMULT
        b.collidable = self.flow > 0.9
        if b.y > self.box:bottom() + 24 and not b.leaving then b:vanish(0.12) end
    end
end

function TheStare:update()
    super.update(self)
    if self.raining then
        self.rain = self.rain + DT * self.flow
        if self.rain > 0.15 then
            self.rain = 0
            self:drop()
        end
    end
    self.rest = self.rest - DT
    local soul = Game.battle.soul
    if self.watching and soul and self.rest <= 0 and (soul.moving_x ~= 0 or soul.moving_y ~= 0) then
        self.rest, self.slips = 0.6, self.slips + 1
        local angle, miss = MathUtils.random(-0.5, 0.5), self.slips == 1 and 30 or 0
        self:cut(soul.x, soul.y - miss, angle, { warn = 0, hold = 0.12, width = 18, damage = 52, tag = "slip" })
        self:quake(5)
        self:flash(0.3, 0.2)
    end
end

function TheStare:stare(wait, opening, hold, last)
    self:music(false)
    self:sound("him_quick", 0.8)
    self.timer:tween(opening, self, { open = 1 }, "out-cubic")
    self.timer:tween(opening * 0.8, self, { flow = 0 }, "out-quad")
    self:pose("lift_head", opening / 5)
    wait(opening + 0.28)        -- time to let go of the keys
    self.watching = true
    wait(hold)
    self.watching = false
    self:close(0.14, last)
end

--- Whatever hangs right above the SOUL breaks, so nothing hits before it can be seen moving. With `all`, everything does.
function TheStare:close(time, all)
    local sx, sy = self:soulPos()
    for _, b in ipairs(self.bullets) do
        if b.tag == "rain" and not b.leaving and (all or math.abs(b.x - sx) < 20 and b.y < sy + 20 and b.y > sy - 80) then
            self:fx("burst", b.x, b.y, { size = 24, time = 0.25 })
            b:vanish(0.1)
        end
    end
    self.timer:tween(time, self, { open = 0 }, "in-quad")
    self.timer:tween(0.25, self, { flow = 1 }, "in-quad")
    self:music(true)
end

function TheStare:attack(wait)
    self.backdrop.paint = function(stage) self:paint(stage) end
    self:darken(0.75)
    self:pose("spellready")
    self.raining = true
    wait(1.9)
    self:stare(wait, 0.55, 0.9)
    wait(1.5)
    self:stare(wait, 0.4, 1.3)
    wait(1.2)
    -- it only blinks...
    self:music(false)
    self:sound("him_quick", 0.6, 1.2)
    self.timer:tween(0.2, self, { open = 0.4, flow = 0.3 }, "out-quad")
    wait(0.3)
    self:close(0.12)
    wait(0.55)
    -- ...and then it means it
    self.raining = false
    self:stare(wait, 0.35, 1.5, true)
    self:slam((self:soulPos()), 0.62, { width = 60, chips = 4 })
    wait(1.7)
end

return TheStare

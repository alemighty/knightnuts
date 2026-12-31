--- The Knight folds into a black orb in the middle of the box and swallows everything: stars, light and the SOUL.
--- Then it holds its breath, and throws it all back out.
local EventHorizon, super = Class(KnightWave)

function EventHorizon:init()
    super.init(self)
    self:setBox(236, 196, 320, 168)
    self:setSoulOffset(0, 66)
    self.pull, self.rings = 0, {}
end

function EventHorizon:update()
    super.update(self)
    local soul = Game.battle.soul
    if soul and self.pull ~= 0 and not soul.transitioning then      -- the SOUL's own movement, so walls still hold
        local a = MathUtils.angle(soul.x, soul.y, self.box.bx, self.box.by)
        soul:move(math.cos(a) * self.pull, math.sin(a) * self.pull, DTMULT)
    end
end

--- Dashed rings that get sucked in, drawn on the dark behind the box and seen around it.
function EventHorizon:paint(stage)
    local x, y, flow = self.box.bx, self.box.by, self.pull >= 0 and 1 or -1
    if self.quiet then return end
    love.graphics.setLineWidth(2)
    for i = 0, 6 do
        local r = 330 - ((stage.age * 90 * flow + i * 330 / 7) % 330)
        Draw.setColor(1, 1, 1, MathUtils.clamp(r / 330, 0, 1) * 0.55 * math.min(self.backdrop.dark, 1))
        for j = 0, 8 do
            local a = j / 9 * math.pi * 2 + stage.age * 0.7 * (i % 2 == 0 and 1 or -1) + i
            love.graphics.arc("line", "open", x, y, r, a, a + 0.3, 6)
        end
    end
    love.graphics.setLineWidth(1)
end

--- One star on its way down the drain.
function EventHorizon:debris(angle, dir, speed)
    local x, y, r, turn = self.box.bx, self.box.by, 250, 0.017 * dir
    local star = self:blade(love.math.random(3) == 1 and "dark" or "star", x + math.cos(angle) * r, y + math.sin(angle) * r, { damage = 38 })
    star.graphics.spin = 0.2 * dir
    star.mover = function(b)
        r = r - (speed + (250 - r) * 0.006) * DTMULT
        angle = angle + (turn + (250 - r) * 0.00012 * dir) * DTMULT
        b:setPosition(x + math.cos(angle) * r, y + math.sin(angle) * r)
        if r < 40 then b:setScale(math.max(r / 40, 0.1)) end
        if r < 14 then b:remove() end
    end
end

function EventHorizon:swallow(wait, seconds, arms, dir, every)
    self.timer:tween(0.6, self, { pull = 1.5 })
    self:sound("dtrans_drone", 0.5, 0.8)
    local a, time = MathUtils.random(0, 6), 0
    while time < seconds do
        for i = 1, arms do self:debris(a + i / arms * math.pi * 2, dir, 2.5) end
        a = a + 0.05 * dir
        wait(every)
        time = time + every
    end
end

function EventHorizon:release(wait, rings)
    local orb, x, y = self.orb, self.box.bx, self.box.by
    self.timer:tween(0.25, self, { pull = 0 })
    wait(0.85)      -- the last stars go in
    self.quiet = true
    self:sound("ominous_cancel", 0.6, 0.7)
    self.timer:tween(0.45, orb, { size = 1 }, "in-back")
    self:cut(x, y, 0, { length = 92, width = 92, warn = 0.6, hold = 0.12, silent = true, tag = "blast", look = function(c, state, t)
        if state == "WARN" then
            love.graphics.setLineWidth(2)
            love.graphics.circle("line", 0, 0, 46 + 60 * (1 - t) ^ 2, 32)
            love.graphics.setLineWidth(1)
        end
    end })
    wait(0.6)
    self.quiet = false
    self:sound("snd_knight_star_explosion_close", 0.8)
    self:flash(0.5)
    self:fx("ring", x, y, { size = 300, time = 0.5 })
    self:fx("burst", x, y, { size = 130 })
    self:quake(8)
    self:punch(0.06)
    self:hitstop(0.08)
    self.timer:tween(0.15, orb, { size = 3 }, "out-back")
    self.pull = -1.4
    local turn = MathUtils.random(0, 6)
    for i = 1, rings do
        for j = 1, 9 do
            local angle = turn + j / 9 * math.pi * 2
            self:blade("small", x + math.cos(angle) * 22, y + math.sin(angle) * 22, { trail = true }):launch(angle, 3.6, 0.1, 7)
        end
        turn = turn + math.pi / 9 + 0.12
        self:sound("snd_knight_cut2", 0.4, 0.8 + i * 0.1)
        wait(0.44)
    end
    self.timer:tween(0.3, self, { pull = 0 })
end

function EventHorizon:attack(wait)
    local x, y = self.box.bx, self.box.by
    self.backdrop.paint = function(stage) self:paint(stage) end
    self:darken(0.85, 0.6)
    self:pose("spellready")
    wait(0.35)
    self:blink()
    -- the Knight curls up in the middle; the hole in the box is what's left
    local orb = self:figure("ball_alt", 1, x, y, { size = 0.2, layer = BATTLE_LAYERS["below_soul"] + 5 })
    orb:play("ball_alt", 0.08, true)
    self.orb = orb
    self.core = self:cut(x, y, 0, { length = 34, width = 34, warn = 0.6, hold = 60, silent = true, look = function() end, tag = "orb" })
    self:fx("ring", x, y, { size = 70, time = 0.4 })
    self.timer:tween(0.6, orb, { size = 2 }, "out-back")
    wait(0.5)
    self:swallow(wait, 2.1, 2, 1, 0.15)
    self:release(wait, 3)
    wait(0.35)
    self.timer:tween(0.3, orb, { size = 2 })
    self:swallow(wait, 2, 3, -1, 0.17)
    self:release(wait, 3)
    wait(0.6)
    self.core:remove()
    orb:remove()
    self:fx("burst", x, y, { size = 60 })
end

return EventHorizon

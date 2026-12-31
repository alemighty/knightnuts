--- The floor gives way. The box falls through the dark while the Knight dives past it, leaving stars behind that
--- drift up as everything else goes down. It ends when they land.
local Skyfall, super = Class(KnightWave)

function Skyfall:init()
    super.init(self)
    self:setBox(154, 150)
    self.fall, self.sway = 0, 0
end

--- Speed lines, the faster the longer.
function Skyfall:paint(stage)
    if self.fall <= 0 then return end
    self.way = (self.way or 0) + self.fall * 26 * DTMULT
    for i = 1, 46 do
        local n, m = KnightDraw.noise(i), KnightDraw.noise(i * 7.7)
        local long = (24 + 120 * m) * self.fall
        local y = 420 - (self.way * (0.45 + 0.75 * m) + n * 900) % 760
        Draw.setColor(1, 1, 1, stage.dark * (0.18 + 0.5 * m))
        love.graphics.rectangle("fill", math.floor(n * 660 - 10), y, m > 0.7 and 3 or 2, long)
    end
end

function Skyfall:update()
    super.update(self)
    if self.box and self.fall > 0 then
        self.sway = self.sway + DT
        self.box.bx = 320 + math.sin(self.sway * 1.3) * 34 * math.min(self.fall, 1)
    end
end

--- The Knight dives along a thread, and what's left of the dive hangs in the air for a moment.
function Skyfall:dive(angle, warn, stars)
    local x, y = self:soulPos()
    self:cut(x, y, angle, { warn = warn, width = 20, hold = 0.12, damage = 48, on_cut = function()
        self:dash(x, y, angle, { time = 0.14 })
        self:quake(4)
        self.box:knock(math.cos(angle) * 6, 5)
        for i = 1, stars do
            local d = (i - (stars + 1) / 2) * 46
            local star = self:blade(i % 2 == 0 and "dark" or "star", x + math.cos(angle) * d, y + math.sin(angle) * d, { damage = 38, trail = true })
            star:appear(0.32)
            star:launch(-math.pi / 2 + (i % 2 == 0 and 0.12 or -0.12), 0.3, 0.17, 5.5)
        end
    end })
end

--- Broken floor, falling slower than the box.
function Skyfall:rubble()
    local x = MathUtils.random(self.box:left() - 6, self.box:right() + 6)
    local chip = self:blade("chip", x, self.box:bottom() + 66, { damage = 38, face = false })
    chip:appear(0.12)
    chip:launch(-math.pi / 2, MathUtils.random(4.6, 6.6))
    chip.graphics.spin = MathUtils.random(-0.2, 0.2)
end

function Skyfall:attack(wait)
    local box = self.box
    self.backdrop.paint = function(stage) self:paint(stage) end
    self:pose("down_slash", 1 / 14)
    wait(0.35)
    self:sound("snd_closet_impact", 0.8, 0.8)
    self:sound("snd_glassbreak", 0.6, 0.7)
    self:quake(9)
    self:flash(0.4)
    box:knock(0, 14)
    self:darken(0.92, 0.35)
    self.timer:tween(1.2, self, { fall = 1 }, "in-quad")
    wait(0.3)
    self:blink()
    wait(0.45)
    self.timer:every(0.46, function()
        if self.landed then return false end
        self:rubble()
    end)
    local lean = 1
    for i = 1, 7 do
        self:dive(math.pi / 2 + lean * MathUtils.random(0.25, 0.75), 0.62 - i * 0.02, 7)
        lean = -lean
        wait(1.16 - i * 0.04)
    end
    -- the ground
    self.landed = true
    self.timer:tween(0.6, self, { fall = 1.6 })
    self:sound("whip_throw_only", 0.7, 0.6)
    wait(0.55)
    self:cut(box.bx, box:bottom() - 13, 0, { length = 1000, width = 26, warn = 0.62, hold = 0.14, silent = true, damage = 56, tag = "landing", look = KnightDraw.lane })
    wait(0.62)
    self.fall = 0
    self:sound("badexplosion", 0.6, 0.9)
    self:sound("snd_closet_impact", 0.9, 0.7)
    self:flash(0.8, 0.45)
    self:quake(16)
    self:punch(0.1)
    self:hitstop(0.1)
    box:knock(0, 18)
    self.timer:tween(0.3, box, { bx = 320 }, "out-quad")
    for i = 1, 8 do
        self:splinter(box:left() + (i - 0.5) * box.bw / 8, box:bottom() - 4, (i - 4.5) * 0.35, -MathUtils.random(4.4, 7), 0.27)
    end
    wait(1.7)
end

return Skyfall

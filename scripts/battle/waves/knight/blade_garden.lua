--- Swords grow out of the floor and the ceiling like grass. Then the Knight mows them, and the splinters rain down.
local BladeGarden, super = Class(KnightWave)

local STEP, TALL = 32, 72       -- distance between two swords, and how far they come out

function BladeGarden:init()
    super.init(self)
    self:setBox(STEP * 8, 132)
    self.planted = {}
end

--- They peek out first, then shoot up. side is "floor" or "ceiling".
function BladeGarden:plant(columns, side, tall, warn, hold)
    local box, floor = self.box, side == "floor"
    self:pose("down_slash", 1 / 16)
    self:sound("wing", 0.4, 0.6)
    for _, c in ipairs(columns) do
        local x, edge, dir = (c - 0.5) * STEP, floor and box.bh or 0, floor and -1 or 1
        -- drawn inside the box, so the part that's still in the ground stays hidden
        local sword = self:spawnBulletTo(Game.battle.arena.mask, KnightBlade("sword", x, edge - dir * 70, { size = 2, angle = dir * math.pi / 2, armed = false, tag = "garden" }))
        local born = self.clock
        sword.mover = function(b)
            local t = self.clock - born
            local out = 11 * math.min(t / 0.1, 1) + (t > warn * 0.45 and math.floor(t * 30) % 2 * 2 or 0)
            if t > warn then out = MathUtils.lerp(11, tall, math.min((t - warn) / 0.07, 1)) end
            if t > warn + hold then out = tall * (1 - math.min((t - warn - hold) / 0.14, 1)) end
            b:setPosition(x, edge + dir * (out - 52))        -- 52 is from the middle of the picture to the tip
            if out <= 0 then b:remove() end
        end
        local gx = box:left() + x
        local y1, y2 = box:top() + edge, box:top() + edge + dir * (tall - 5)
        local area = self:area(gx - 8, math.min(y1, y2), gx + 8, math.max(y1, y2), { warn = warn, hold = hold, silent = true, damage = 45, tag = "garden", look = function() end })
        table.insert(self.planted, { sword = sword, area = area, x = gx, y = box:top() + edge + dir * tall * 0.55, dir = dir })
    end
    self.timer:after(warn, function()
        self:sound("snd_knight_cut2", 0.6, 0.9)
        self:quake(3)
        box:knock(0, floor and -3 or 3)
    end)
end

--- One long cut through everything that's standing.
function BladeGarden:mow(y, from, warn)
    self:pose("attackready")
    local angle = from > 0 and math.pi or 0
    self:cut(self.box.bx, y, angle, { warn = warn, width = 16, hold = 0.12, damage = 48, on_cut = function()
        self:dash(self.box.bx, y, angle, { time = 0.1 })
        self:pose("attack", 1 / 24)
        self:sound("bigcut", 0.6, 1.2)
        self:quake(5)
        self:hitstop(0.05)
        for i, p in ipairs(self.planted) do
            if not p.sword:isRemoved() then
                p.sword:remove()
                p.area:remove()
                -- the top slides off with the swing, a splinter jumps up
                local top = self:blade("top", p.x, p.y, { size = 2, angle = p.dir * math.pi / 2, armed = false, face = false })
                top:launch(angle, 9 + i % 3 * 2)
                top.graphics.spin = 0.25
                top:fadeOutSpeedAndRemove(0.07)
                self:splinter(p.x, p.y, (i % 3 - 1) * 0.9 - from * 0.5, p.dir < 0 and -MathUtils.random(3.6, 6.4) or MathUtils.random(-1.5, 0.5), 0.24)
            end
        end
        self.planted = {}
    end })
end

function BladeGarden:attack(wait)
    local box, all = self.box, { 1, 2, 3, 4, 5, 6, 7, 8 }
    self:darken(0.6)
    wait(0.35)
    self:plant(all, "floor", TALL, 0.65, 3)
    wait(0.95)
    self:mow(box:bottom() - TALL * 0.55, 1, 0.45)
    wait(1.35)
    self:plant(all, "ceiling", TALL, 0.6, 3)
    wait(0.85)
    self:mow(box:top() + TALL * 0.55, -1, 0.42)
    wait(1.15)
    self.planted = {}
    -- every other one from each side, swapping over
    for i = 1, 5 do
        local odd, even = { 1, 3, 5, 7 }, { 2, 4, 6, 8 }
        self:plant(i % 2 == 1 and odd or even, "floor", 94, 0.52, 0.2)
        self:plant(i % 2 == 1 and even or odd, "ceiling", 94, 0.52, 0.2)
        wait(0.68)
    end
    wait(0.35)
    self.planted = {}
    self:plant(all, "floor", 50, 0.6, 3)
    self:plant(all, "ceiling", 38, 0.6, 3)
    wait(0.9)
    self:mow(box:bottom() - 30, 1, 0.4)
    wait(1.3)
end

return BladeGarden

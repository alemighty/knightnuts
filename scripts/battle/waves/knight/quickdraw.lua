--- The Knight vanishes and crosses the box over and over, leaving threads that do nothing. Then the sword
--- clicks back into place and every thread cuts at once. One pocket always stays clear.
local Quickdraw, super = Class(KnightWave)

function Quickdraw:init()
    super.init(self)
    self:setBox(196, 156)
end

local function gap(px, py, x, y, angle)
    return math.abs((px - x) * math.sin(angle) - (py - y) * math.cos(angle))
end

function Quickdraw:round(wait, count, rhythm, pause)
    local box = self.box
    local sx, sy = self:soulPos()
    local px, py
    repeat      -- the pocket: near enough to reach, but not where the SOUL already is
        px, py = MathUtils.random(box:left() + 34, box:right() - 34), MathUtils.random(box:top() + 34, box:bottom() - 34)
        local d = MathUtils.dist(px, py, sx, sy)
    until d > 38 and d < 100

    self:blink()
    wait(0.18)
    local cuts, last = {}, -10
    for i = 1, count do
        local x, y, angle
        for _ = 1, 200 do
            x, y = MathUtils.random(box:left(), box:right()), MathUtils.random(box:top(), box:bottom())
            if i == 1 then x, y = sx, sy end
            angle = MathUtils.random(0, math.pi * 2)
            if gap(px, py, x, y, angle) > 31 and math.abs(MathUtils.angleDiff(angle, last)) > 0.5 then break end
        end
        last = angle
        if gap(px, py, x, y, angle) > 31 then
            table.insert(cuts, self:cut(x, y, angle, { warn = 9, width = 16, hold = 0.12, silent = true, damage = 48 }))
            self:dash(x, y, angle)
            self:sound("snd_knight_cut2", 0.5, 1 + i * 0.05)
        end
        wait(rhythm)
    end

    self.knight.visible = true
    self.knight:setPosition(self.home_x, self.home_y)
    self:pose("turnaround", 0.03)
    for _, c in ipairs(cuts) do c.warn, c.warn_time = pause, pause end
    wait(pause - 0.07)
    self:sound("locker", 0.9, 1.5)      -- click
    wait(0.07)
    self:sound("snd_scytheburst", 0.8)
    self:sound("snd_closet_impact", 0.7, 1.2)
    self:flash(0.55, 0.3)
    self:quake(4 + count)
    self:punch(0.03 + count * 0.004)
    self:hitstop(0.07)
    box:knock(0, 5)
end

function Quickdraw:attack(wait)
    self:darken(0.8, 0.5)
    self:pose("attackready")
    self:sound("weaponpull_fast", 0.7, 0.8)
    wait(0.55)
    self:round(wait, 3, 0.2, 0.62)
    wait(0.5)
    self:round(wait, 5, 0.13, 0.62)
    wait(0.5)
    self:round(wait, 8, 0.085, 0.72)
    wait(0.7)
end

return Quickdraw

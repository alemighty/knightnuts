--- The room becomes a night sky. Stars appear and join up into a sword, an eye and a crown; once a picture is
--- finished, its lines catch light. Stay in one of the cells between them.
local Constellation, super = Class(KnightWave)

-- points from -1 to 1 across the box, and the order they're joined in
local PICTURES = {
    { points = { { -1.12, 1.1 }, { -0.5, 0.42 }, { 0.75, -0.95 }, { 1.12, -1.35 }, { -0.95, -0.15 }, { 0.12, 1.12 } }, lines = { { 1, 2 }, { 2, 3 }, { 3, 4 }, { 5, 2 }, { 2, 6 } } },
    { points = { { -1.15, 0 }, { 0, -0.86 }, { 1.15, 0 }, { 0, 0.86 } }, lines = { { 1, 2 }, { 2, 3 }, { 3, 4 }, { 4, 1 }, { 2, 4 } } },
    { points = { { -1.15, 0.72 }, { -1.05, -0.85 }, { -0.42, 0.08 }, { 0, -1.12 }, { 0.42, 0.08 }, { 1.05, -0.85 }, { 1.15, 0.72 } }, lines = { { 1, 2 }, { 2, 3 }, { 3, 4 }, { 4, 5 }, { 5, 6 }, { 6, 7 }, { 7, 1 } } },
}

function Constellation:init()
    super.init(self)
    self:setBox(232, 176, 320, 170)
end

function Constellation:paint(stage)
    for i = 1, 90 do
        local n = KnightDraw.noise(i)
        local x, y, on = KnightDraw.noise(i * 2.3) * 660 - 10, KnightDraw.noise(i * 5.1) * 330, (stage.age * (0.6 + n) + n * 9) % 2.4 > 0.25
        if on then
            Draw.setColor(1, 1, 1, stage.dark * (0.25 + 0.6 * n))
            local s = n > 0.85 and 3 or 2
            love.graphics.rectangle("fill", math.floor(x), math.floor(y), s, s)
        end
    end
end

--- A shooting star aimed near the SOUL.
function Constellation:meteor(speed)
    local sx, sy = self:soulPos()
    local angle = math.rad(MathUtils.random(118, 142))
    sx, sy = sx + MathUtils.random(-46, 46), sy + MathUtils.random(-30, 30)
    self:blade("star", sx - math.cos(angle) * 300, sy - math.sin(angle) * 300, { trail = true, damage = 38 }):launch(angle, speed)
end

function Constellation:draw_picture(wait, picture, mirror, rhythm, hold)
    local box, stars, cuts = self.box, {}, {}
    local function at(i)
        local p = picture.points[i]
        return box.bx + p[1] * mirror * box.bw / 2, box.by + p[2] * box.bh / 2
    end
    for i = 1, #picture.points do
        local x, y = at(i)
        local star = self:blade("star", x, y, { size = 1, damage = 38, tag = "joint" })
        star.collidable, star.can_graze = false, false
        star.graphics.spin = 0.03
        stars[i] = star
        self:fx("burst", x, y, { size = 26, time = 0.3, layer = BATTLE_LAYERS["bullets"] })
        self:sound("sparkle_glock", 0.5, 0.8 + i * 0.12)
        wait(rhythm)
    end
    for i, line in ipairs(picture.lines) do
        local x1, y1 = at(line[1])
        local x2, y2 = at(line[2])
        local length, angle = MathUtils.dist(x1, y1, x2, y2), MathUtils.angle(x1, y1, x2, y2)
        table.insert(cuts, self:cut((x1 + x2) / 2, (y1 + y2) / 2, angle, { length = length, width = 14, warn = 9, hold = 0.3, silent = true, damage = 48,
            look = function(c, state, t)
                if state == "WARN" then     -- a dotted line, joined up star by star
                    local reach = math.min(c.age / 0.12, 1) * length
                    for d = 0, reach, 9 do love.graphics.rectangle("fill", d - length / 2, -1, 4, 2) end
                elseif state == "CUT" then
                    love.graphics.rectangle("fill", -length / 2, -7, length, 14)
                    Draw.setColor(0, 0, 0, 1)
                    love.graphics.rectangle("fill", -length / 2, -2, length, 4)
                else
                    local w = 14 * (1 - t)
                    love.graphics.rectangle("fill", -length / 2, -w / 2, length, w)
                end
            end }))
        self:sound("sparkle_gem", 0.35, 0.8 + i * 0.08)
        wait(rhythm * 0.6)
    end
    for _, c in ipairs(cuts) do c.warn, c.warn_time = hold, hold end
    wait(hold)
    self:sound("snd_scytheburst", 0.8, 0.9)
    self:sound("dtrans_twinkle", 0.5, 1.2)
    self:flash(0.4)
    self:quake(6)
    self:punch(0.03)
    wait(0.3)
    -- the picture falls out of the sky
    for i, star in ipairs(stars) do
        star.can_graze, star.trail = true, true
        star:launch(math.pi / 2 + (i - #stars / 2) * 0.12, 1.5, 0.45, 12)
        self.timer:after(0.05, function() if not star:isRemoved() then star:arm() end end)
    end
end

function Constellation:attack(wait)
    self.backdrop.paint = function(stage) self:paint(stage) end
    self:darken(1, 0.8)
    self:pose("spellready")
    self:sound("dtrans_twinkle", 0.6, 0.9)
    wait(0.7)
    self:draw_picture(wait, PICTURES[1], love.math.random(2) == 1 and 1 or -1, 0.13, 0.55)
    wait(0.35)
    self.timer:every(0.42, function() if self.falling then self:meteor(6.5) end return not self.over end)
    self.falling = true
    wait(0.5)
    self:draw_picture(wait, PICTURES[2], 1, 0.16, 0.6)
    wait(0.5)
    self:pose("lift_head", 0.08)
    self:draw_picture(wait, PICTURES[3], 1, 0.12, 0.65)
    self.falling, self.over = false, true
    wait(0.9)
end

return Constellation

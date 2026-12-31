--- A sword shatters in the middle of the box. Every splinter stops... and flies back exactly the way it came.
local Rewind, super = Class(KnightWave)

function Rewind:init()
    super.init(self)
    self:setBox(236, 168)
end

local function outQuad(t) return 1 - (1 - t) ^ 2 end
local function back(t) return t ^ 1.5 end

--- Where the tape is after `t` seconds: 0 is the sword in one piece, 1 is where the splinters stop.
local function tape(film, t)
    for _, part in ipairs(film) do
        if t < part[1] then return part[2] + (part[3] - part[2]) * part[4](math.max(t, 0) / part[1]) end
        t = t - part[1]
    end
    return film[#film][3], true
end

--- Old video lines, and the button that was pressed.
function Rewind:paint(stage)
    if not self.button then return end
    Draw.setColor(1, 1, 1, 1)
    local x, y, frame = self.box.bx, self.box:top() - 40, math.floor(self.clock * 15)
    if self.button == "pause" then
        love.graphics.rectangle("fill", x - 14, y - 12, 9, 24)
        love.graphics.rectangle("fill", x + 5, y - 12, 9, 24)
        return
    end
    local d = self.button == "back" and -1 or 1
    love.graphics.polygon("fill", x + 22 * d, y, x, y - 12, x, y + 12)
    love.graphics.polygon("fill", x, y, x - 22 * d, y - 12, x - 22 * d, y + 12)
    for i = 1, 9 do
        local n = KnightDraw.noise(frame + i * 3.1)
        Draw.setColor(1, 1, 1, 0.3 + 0.4 * KnightDraw.noise(i + frame))
        love.graphics.rectangle("fill", KnightDraw.noise(frame * 2 + i) * 300 - 80, math.floor(n * 320), 420, i % 3 == 0 and 4 or 2)
    end
end

--- The sword flies in, breaks, and its pieces follow the film.
function Rewind:shatter(x, y, warn, count, film)
    local angle = MathUtils.angle(self.knight.x, self.knight.y, x, y)
    local sword = self:blade("sword", self.knight.x, self.knight.y, { size = 2, angle = angle, armed = false, trail = true })
    self.timer:tween(warn * 0.6, sword, { x = self.knight.x - math.cos(angle) * 26, y = self.knight.y - math.sin(angle) * 26 }, "out-quad", function()
        self.timer:tween(warn * 0.4, sword, { x = x, y = y }, "in-quad")
    end)
    self:cut(x, y, 0, { length = 54, width = 54, warn = warn, hold = 0.1, silent = true, tag = "impact", look = function(c, state, t)
        if state ~= "WARN" then return end
        love.graphics.setLineWidth(2)
        love.graphics.circle("line", 0, 0, 27 + 40 * (1 - t) ^ 2, 24)
        love.graphics.setLineWidth(1)
        for i = 0, 3 do     -- a cross hair on the point of impact
            local a = i * math.pi / 2
            love.graphics.line(math.cos(a) * 6, math.sin(a) * 6, math.cos(a) * 16, math.sin(a) * 16)
        end
    end, on_cut = function()
        sword:remove()
        self:sound("snd_glassbreak", 0.7)
        self:quake(6)
        self:hitstop(0.05)
        self:fx("burst", x, y, { size = 80 })
        local start, turn = self.clock, MathUtils.random(0, 6)
        for i = 1, count do
            local a, far, bend = turn + i / count * math.pi * 2, i % 2 == 0 and MathUtils.random(90, 130) or MathUtils.random(150, 215), i % 2 == 0 and 0.7 or -0.5
            local chip = self:blade(i % 3 == 0 and "small" or "chip", x, y, { trail = true, damage = 40, tag = "piece" })
            chip.route = function(ahead)
                local u = tape(film, self.clock - start + ahead)
                local now = a + bend * u
                return x + math.cos(now) * far * u, y + math.sin(now) * far * u, now + bend * u
            end
            chip.mover = function(b)
                local _, done = tape(film, self.clock - start)
                if done then b:remove() end
            end
        end
    end })
end

--- The sword is whole again and goes back to the Knight, hilt first.
function Rewind:restore(x, y)
    local angle = MathUtils.angle(self.home_x, self.home_y, x, y)
    local sword = self:blade("sword", x, y, { size = 2, angle = angle, armed = false, trail = true })
    self:fx("burst", x, y, { size = 60 })
    self:sound("snd_glassbreak", 0.5, 1.6)
    self.timer:tween(0.28, sword, { x = self.home_x, y = self.home_y }, "in-quad", function() sword:remove() end)
end

function Rewind:press(button)
    self.button = button
    if button == "pause" then self:sound("locker", 0.8, 0.8) end
    if button == "back" then self:sound("dtrans_drone", 0.6, 1.6) end
end

function Rewind:attack(wait)
    local x, y = self.box.bx, self.box.by
    self.backdrop.paint = function(stage) self:paint(stage) end
    self:darken(0.7)
    self:pose("attackreadyalt")
    wait(0.3)
    local once = { { 1.3, 0, 1, outQuad }, { 0.45, 1, 1, back }, { 1.05, 1, 0, back } }

    self:shatter(x, y, 0.75, 16, once)
    wait(0.75)
    self:pose("attack", 1 / 20)
    wait(1.3)
    self:press("pause")
    wait(0.45)
    self:press("back")
    wait(1.05)
    self:press(nil)
    self:restore(x, y)
    self:pose("attackreadyalt")
    wait(0.45)

    -- two at once
    self:shatter(x - 62, y + 18, 0.7, 11, once)
    self:shatter(x + 62, y - 18, 0.7, 11, once)
    wait(0.7)
    self:pose("attack", 1 / 20)
    wait(1.3)
    self:press("pause")
    wait(0.45)
    self:press("back")
    wait(1.05)
    self:press(nil)
    self:restore(x - 62, y + 18)
    self:restore(x + 62, y - 18)
    self:pose("attackreadyalt")
    wait(0.45)

    -- out, back, and out again at double speed
    self:shatter(x, y, 0.7, 17, { { 1.2, 0, 1, outQuad }, { 0.35, 1, 1, back }, { 0.9, 1, 0.04, back }, { 0.35, 0.04, 0.04, back }, { 1.3, 0.04, 2.3, function(t) return t end } })
    wait(0.7)
    self:pose("attack", 1 / 20)
    wait(1.2)
    self:press("pause")
    wait(0.35)
    self:press("back")
    wait(0.9)
    self:press("pause")
    wait(0.35)
    self:press("forward")
    self:flash(0.4)
    self:quake(8)
    self:punch(0.05)
    self:sound("snd_knight_star_explosion_close", 0.6, 1.2)
    wait(1.2)
    self:press(nil)
    wait(0.15)
end

return Rewind

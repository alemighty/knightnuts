--- Black hearts that do everything the SOUL did a moment ago. Every path taken becomes a danger, while rows of
--- swords force the player to keep moving.
local Echoes, super = Class(KnightWave)

local LANE = 30

function Echoes:init()
    super.init(self)
    self:setBox(210, 150)
    self.path, self.hearts = {}, {}
end

function Echoes:update()
    super.update(self)
    local soul = Game.battle.soul
    if soul and not soul.transitioning then
        table.insert(self.path, { self.clock, soul.x, soul.y })
        if #self.path > 600 then table.remove(self.path, 1) end
    end
end

--- Where the SOUL was at that time.
function Echoes:at(time)
    local path = self.path
    for i = #path, 2, -1 do
        local a, b = path[i - 1], path[i]
        if a[1] <= time then
            local t = MathUtils.clamp((time - a[1]) / math.max(b[1] - a[1], 0.001), 0, 1)
            return a[2] + (b[2] - a[2]) * t, a[3] + (b[3] - a[3]) * t
        end
    end
    return path[1][2], path[1][3]
end

function Echoes:echo(delay)
    local x, y = self:at(self.clock - delay)
    local heart = self:blade("heart", x, y, { trail = true, armed = false, damage = 45, tag = "echo" })
    heart.alpha = 0
    heart.route = function(ahead) return self:at(self.clock - delay + ahead) end
    heart.mover = function(b)       -- only shows itself once it isn't on top of the SOUL
        local sx, sy = self:soulPos()
        if not b.awake and MathUtils.dist(b.x, b.y, sx, sy) > 36 then
            b.awake = true
            b:appear(0.25)
            self:sound("ghostappear", 0.5, 1.3 - #self.hearts * 0.12)
            self:fx("ring", b.x, b.y, { size = 34, time = 0.35 })
        end
    end
    table.insert(self.hearts, heart)
end

--- A wall of swords with one opening, always somewhere the SOUL isn't. side: -1 from the left, 1 from the right,
--- 0 from above.
function Echoes:row(side, warn)
    local box = self.box
    local count = side == 0 and 7 or 5
    local sx, sy = self:soulPos()
    local here = side == 0 and sx - box:left() or sy - box:top()
    local choices = {}
    for i = 1, count - 1 do     -- the opening is lanes i and i + 1
        local away = math.abs(i * LANE - here)
        if away > 38 and away < 100 then table.insert(choices, i) end
    end
    local open = TableUtils.pick(choices) or 1
    for i = 1, count do
        if i ~= open and i ~= open + 1 then
            local x, y, angle
            if side == 0 then
                x, y, angle = box:left() + (i - 0.5) * LANE, box:top() - 26, math.pi / 2
            else
                x, y, angle = box.bx + side * (box.bw / 2 + 28), box:top() + (i - 0.5) * LANE, side > 0 and math.pi or 0
            end
            self:blade("small", x, y, { trail = true }):appear(0.12):windUp(warn, angle, 5, 0.5, 10, 18)
        end
    end
end

function Echoes:attack(wait)
    self:darken(0.7)
    self:pose("turnaround")
    self:sound("dtrans_drone", 0.5, 0.7)
    wait(0.5)
    self:echo(0.8)
    wait(0.3)
    local sides = { 1, 0, -1, 0, 1, -1, 0, 1 }
    for i, side in ipairs(sides) do
        if i == 4 then self:echo(1.6) end
        if i == 6 then self:echo(2.4) end
        if i % 3 == 1 then self:pose("down_beckon") end
        self:row(side, 0.7)
        wait(1.05)
    end
    wait(0.3)
    -- the hearts stop, swell, and break
    self:pose("attackreadyalt")
    for _, heart in ipairs(self.hearts) do
        local x, y = heart.x, heart.y
        heart.route, heart.mover = nil, nil
        if heart.awake then
            heart:arm(false)
            self.timer:tween(0.6, heart, { scale_x = 1.8, scale_y = 1.8 }, "in-quad")
            self:cut(x, y, 0, { length = 46, width = 46, warn = 0.62, hold = 0.1, silent = true, tag = "burst", look = function(c, state, t)
                if state ~= "WARN" then return end
                love.graphics.setLineWidth(2)
                love.graphics.circle("line", 0, 0, 24 + 30 * (1 - t) ^ 2, 24)
                love.graphics.setLineWidth(1)
            end, on_cut = function()
                heart:remove()
                self:sound("break2", 0.7)
                self:quake(6)
                self:fx("burst", x, y, { size = 70 })
                local turn = MathUtils.random(0, 6)
                for i = 1, 7 do
                    self:blade("star", x, y, { trail = true, damage = 38 }):launch(turn + i / 7 * math.pi * 2, 2, 0.14, 6)
                end
            end })
        else
            heart:remove()
        end
    end
    wait(2)
end

return Echoes

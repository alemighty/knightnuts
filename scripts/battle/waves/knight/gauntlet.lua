--- The Knight beckons, and a corridor of swords comes to the player. Then it stops, starts to shake,
--- and slams shut from behind: run for the far end.
local Gauntlet, super = Class(KnightWave)

local STEP = 34

function Gauntlet:init()
    super.init(self)
    self:setBox(300, 126)
    self:setSoulOffset(-90, 0)
    self.columns, self.speed = {}, 0
end

function Gauntlet:column(x, y, gap)
    local c = { x = x, y = y, gap = gap }
    c.top = self:blade("sword", x, 0, { size = 2, angle = math.pi / 2, damage = 45, tag = "corridor" })
    c.low = self:blade("sword", x, 0, { size = 2, angle = -math.pi / 2, damage = 45, tag = "corridor" })
    self:place(c)
    table.insert(self.columns, c)
end

function Gauntlet:place(c)
    local shake = c.shake and MathUtils.random(-2, 2) or 0
    c.top:setPosition(c.x + shake, c.y - c.gap / 2 - 50)
    c.low:setPosition(c.x - shake, c.y + c.gap / 2 + 50)
end

function Gauntlet:update()
    super.update(self)
    for i = #self.columns, 1, -1 do
        local c = self.columns[i]
        c.x = c.x - self.speed * DTMULT
        self:place(c)
        if c.x < -40 then
            c.top:remove()
            c.low:remove()
            table.remove(self.columns, i)
        end
    end
end

function Gauntlet:attack(wait)
    local box = self.box
    self:darken(0.55)
    self:pose("down_beckon", 0.09, true)
    wait(0.5)
    self:sound("wing", 0.6, 0.7)
    self.speed = 5.4
    local y, drift, x = box.by, 1, SCREEN_WIDTH + 50
    for i = 1, 27 do
        local phase = i * 0.36
        y = box.by + math.sin(phase) * MathUtils.clamp(i * 5, 0, 27) + math.sin(phase * 2.3) * 5
        self:column(x + (i - 1) * STEP, y, MathUtils.clamp(76 - i * 1.5, 50, 76))
    end
    self.timer:tween(4, self, { speed = 6.6 }, "linear")
    repeat wait(1 / 30) until self.columns[#self.columns].x < box:right() + 4

    -- it stops dead
    self.timer:tween(0.25, self, { speed = 0 }, "out-quad")
    self:pose("attackready")
    self:sound("snd_closet_impact", 0.5, 0.8)
    self:quake(4)
    wait(0.35)
    self:sound("rumble", 0.8)
    local inside = {}
    for _, c in ipairs(self.columns) do
        c.shake = true
        if c.x > box:left() - 12 then table.insert(inside, c) end
    end
    wait(0.5)
    self:pose("attack", 1 / 15)
    local rhythm = 0.31
    for i = 1, #inside - 2 do
        local c = inside[i]
        self:area(c.x - 13, box:top(), c.x + 13, box:bottom(), { warn = i * rhythm, hold = 9, silent = true, look = function() end, tag = "shut" })
        self.timer:after(i * rhythm - 0.08, function()
            c.shake = false
            self.timer:tween(0.08, c, { gap = 0 }, "in-quad", function()
                self:sound("impact", 0.5, 1 + i * 0.05)
                self:fx("burst", c.x, c.y, { size = 34, time = 0.25 })
                box:knock(0, i % 2 == 0 and 2 or -2)
            end)
        end)
    end
    wait((#inside - 2) * rhythm)
    wait(0.35)
    -- and flies apart
    self:sound("snd_scytheburst", 0.7)
    self:flash(0.35)
    self:quake(6)
    for _, object in ipairs(self.bullets) do object.collidable = false end
    for _, c in ipairs(self.columns) do
        c.shake = false
        self.timer:tween(0.35, c, { gap = 700 }, "in-quad")
    end
    wait(0.5)
end

return Gauntlet

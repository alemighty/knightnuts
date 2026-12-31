--- Black busters that bounce off the walls of the box. Dots show where the next stretch goes, and every bounce
--- knocks diamonds loose.
local Ricochet, super = Class(KnightWave)

local SPEED = 7.4       -- pixels per frame

function Ricochet:init()
    super.init(self)
    self:setBox(236, 172)
    self.shots = {}
end

--- Works the whole flight out in advance: corners = { x, y, how far along it is, wall normal }
function Ricochet:plan(x, y, through_x, through_y, bounces, size)
    local box, EDGE = self.box, 4 + size * 7       -- how far from a wall it turns
    local l, r, t, b = box:left() + EDGE, box:right() - EDGE, box:top() + EDGE, box:bottom() - EDGE
    local angle = MathUtils.angle(x, y, through_x, through_y)
    local dx, dy = math.cos(angle), math.sin(angle)
    local path, far = { { x, y, 0 } }, 0
    local cx, cy = through_x, through_y
    for i = 1, bounces do
        local tx = dx > 0 and (r - cx) / dx or dx < 0 and (l - cx) / dx or math.huge
        local ty = dy > 0 and (b - cy) / dy or dy < 0 and (t - cy) / dy or math.huge
        local go, nx, ny = math.min(tx, ty), 0, 0
        cx, cy = cx + dx * go, cy + dy * go
        if tx < ty then nx, dx = -MathUtils.sign(dx), -dx else ny, dy = -MathUtils.sign(dy), -dy end
        local last = path[#path]
        far = far + MathUtils.dist(last[1], last[2], cx, cy)
        table.insert(path, { cx, cy, far, nx, ny })
    end
    table.insert(path, { cx + dx * 700, cy + dy * 700, far + 700 })
    return path
end

local function along(path, d)
    for i = 2, #path do
        local a, b = path[i - 1], path[i]
        if d <= b[3] or i == #path then
            local t = (d - a[3]) / (b[3] - a[3])
            return a[1] + (b[1] - a[1]) * t, a[2] + (b[2] - a[2]) * t, MathUtils.angle(a[1], a[2], b[1], b[2]), i
        end
    end
end

function Ricochet:paintDots()
    Draw.setColor(1, 1, 1, 1)
    for _, shot in ipairs(self.shots) do
        local blade = shot.blade
        if not blade:isRemoved() then
            local final = shot.path[#shot.path - 1][3] + 60
            for d = math.ceil((shot.done + 26) / 13) * 13, math.min(shot.done + 250, final), 13 do
                local x, y = along(shot.path, d)
                love.graphics.rectangle("fill", math.floor(x) - 1, math.floor(y) - 1, 3, 3)
            end
        end
    end
end

--- It flies through a point near `tx, ty` (measured from the middle of the box) and bounces from there.
function Ricochet:shoot(x, y, tx, ty, bounces, warn, size)
    local box = self.box
    local path = self:plan(x, y, box.bx + tx + MathUtils.random(-16, 16), box.by + ty + MathUtils.random(-12, 12), bounces, size)
    local blade = self:blade("buster", x, y, { size = size, trail = true, damage = 48 })
    local shot = { blade = blade, path = path, done = 0, leg = 2, wait = warn }
    table.insert(self.shots, shot)
    blade:appear(0.15)
    blade.route = function(ahead)
        local d = shot.done + math.max(ahead - math.max(shot.wait, 0), 0) * SPEED * 30
        local px, py, angle = along(path, d)
        if shot.wait > 0 then       -- held back like a drawn bow
            local pull = 16 * (1 - (shot.wait / warn) ^ 2) * (ahead < shot.wait and 1 or 0)
            px, py = px - math.cos(angle) * pull, py - math.sin(angle) * pull
        end
        return px, py, angle
    end
    blade.mover = function(b)
        if shot.wait > 0 then
            shot.wait = shot.wait - DT
            if shot.wait <= 0 then self:sound("rudebuster_swing", 0.6, 0.9) end
            return
        end
        shot.done = shot.done + SPEED * DTMULT
        local corner = path[shot.leg]
        if corner and corner[4] and shot.done >= corner[3] then
            shot.leg = shot.leg + 1
            self:bounce(corner)
        elseif not corner or not corner[4] then
            if shot.done > path[#path][3] - 60 then b:remove() end
        end
    end
end

function Ricochet:bounce(c)
    self:sound("impact", 0.7, 1.1)
    self:quake(3)
    self.box:knock(-c[4] * 5, -c[5] * 5)
    self:fx("burst", c[1] - c[4] * 12, c[2] - c[5] * 12, { size = 54, time = 0.3 })
    local normal = math.atan2(c[5], c[4])
    for side = -1, 1, 2 do
        self:blade("diamond", c[1], c[2], { damage = 38 }):launch(normal + side * 0.95, 0.6, 0.15, 5.5)
    end
end

function Ricochet:attack(wait)
    local dots = self:spawnObject(KnightStage())
    dots.layer = BATTLE_LAYERS["bullets"] - 3
    dots.paint = function() self:paintDots() end
    self:darken(0.6)
    self:pose("spellready")
    wait(0.35)
    local k = self.knight
    self:shoot(k.x - 40, 60, 60, -10, 4, 0.65, 2)
    self:pose("spell", 0.1)
    wait(1.9)
    self:blink(236, 40)
    k.flip = true
    self:pose("spell", 0.1)
    self:shoot(236, 56, -20, 0, 4, 0.6, 2)
    wait(1.9)
    self:blink(96, 130)
    k.flip = true
    self:pose("spell", 0.1)
    self:shoot(140, 62, -52, 0, 4, 0.6, 1)
    self:shoot(140, 282, -52, 0, 4, 0.85, 1)
    wait(2.2)
    self:blink(self.home_x, self.home_y)
    k.flip = false
    self:sound("chargeshot_charge", 0.6)
    for i = 1, 3 do
        self:pose("spell", 0.07)
        local sx, sy = self:soulPos()       -- these go straight for the SOUL first
        self:shoot(k.x - 40, i % 2 == 0 and 290 or 50 + i * 8, sx - self.box.bx, sy - self.box.by, 5, 0.6, 1)
        wait(0.55)
    end
    wait(2.7)
end

return Ricochet

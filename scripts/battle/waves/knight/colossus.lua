--- The Knight grows until it towers over the box, and attacks it with a sword as big as the room.
local Colossus, super = Class(KnightWave)

function Colossus:init()
    super.init(self)
    self:setBox(216, 132, 320, 180)
end

--- The same sword, but swung sideways through one half of the box.
function Colossus:sweep(upper, from, warn)
    local box, size = self.box, 7
    local y, angle = box.by + (upper and -1 or 1) * box.bh / 4, from > 0 and math.pi or 0
    local sword = self:blade("sword", box.bx + from * 640, y, { size = size, angle = angle, armed = false, tag = "giant" })
    self.timer:tween(0.2, sword, { x = box.bx + from * (box.bw / 2 + 26 * size + 14) }, "out-back")
    self:sound("weaponpull_fast", 0.5, 0.6)
    self.timer:after(warn - 0.04, function()
        self.timer:tween(0.22, sword, { x = box.bx - from * 640 }, "in-quad", function() sword:remove() end)
    end)
    self:cut(box.bx, y, angle, { length = box.bw, width = box.bh / 2 - 4, warn = warn, hold = 0.2, damage = 56, silent = true, tag = "sweep", look = KnightDraw.lane, on_cut = function()
        self:sound("snd_scytheburst", 0.7, 0.8)
        self:quake(7)
        self:hitstop(0.04)
        box:knock(-from * 8, 0)
        self:fx("streak", box.bx, y, { size = 1100, time = 0.25 })
    end })
end

function Colossus:column(x)
    return MathUtils.clamp(x, self.box:left() + 30, self.box:right() - 30)
end

function Colossus:attack(wait)
    local box = self.box
    self:darken(0.75, 0.6)
    self:pose("droop")
    wait(0.35)
    self:blink()
    local giant = self:figure("lift_head", 1, 320, 460, { size = 6, layer = BATTLE_LAYERS["above_battlers"] + 3 })
    self.timer:tween(1, giant, { y = 128 }, "out-cubic")
    self:sound("rumble", 0.9, 0.7)
    self.timer:everyInstant(0.12, function() self:quake(2) end, 8)
    wait(0.9)
    giant:play("lift_head", 0.09)
    self:sound("deep_noise", 0.7)
    wait(0.35)

    for i = 1, 4 do         -- chases the SOUL, quicker every time
        local x = self:soulPos()
        self:slam(self:column(x), 0.72 - i * 0.05, { chips = 2 })
        wait(0.72 - i * 0.04)
    end
    wait(0.35)
    self:sweep(false, 1, 0.62)
    wait(0.75)
    self:sweep(true, -1, 0.58)
    wait(0.85)
    -- both sides, then the middle
    self:slam(box:left() + 34, 0.62, { width = 62 })
    self:slam(box:right() - 34, 0.62, { width = 62 })
    wait(0.72)
    self:slam(box.bx, 0.6, { width = 74, chips = 2 })
    wait(0.95)
    local _, y = self:soulPos()
    self:sweep(y < box.by, 1, 0.55)
    wait(0.62)
    self:sweep(y >= box.by, 1, 0.55)
    wait(0.85)
    -- and one with everything it has
    giant:play("lift_head", 0.05)
    self:sound("chargeshot_charge", 0.6, 0.7)
    self:slam(self:column((self:soulPos())), 0.8, { size = 10, width = 84, chips = 8, hold = 0.3 })
    wait(0.8)
    self:flash(0.6, 0.4)
    self:quake(14)
    self:punch(0.08)
    box:knock(0, 12)
    wait(1.5)
    self.timer:tween(0.4, giant, { y = 520 }, "in-quad", function() giant:remove() end)
    wait(0.35)
end

return Colossus

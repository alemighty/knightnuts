--- Swords crossed with the Knight. The SOUL turns cyan, and every cyan line can be thrown back with a parry
--- (confirm). Dodging works too, until the last one.
local Duel, super = Class(KnightWave)

local CYAN = KnightDraw.CYAN

function Duel:init()
    super.init(self)
    self:setBox(150, 146)
end

--- The key to press, written next to the SOUL.
function Duel:hint(time)
    local x, y = self:soulPos()
    local text = self:spawnObject(Text(Input.getText("confirm"), x + 16, y - 34, { font = "main", font_size = 32 }))
    text:setColor(CYAN)
    text.layer, text.debug_select = BATTLE_LAYERS["above_bullets"] + 5, false
    self.timer:during(time, function()
        local sx, sy = self:soulPos()
        text:setPosition(sx + 16, sy - 34)
        text.visible = math.floor(text.age_ or 0) % 6 < 4
        text.age_ = (text.age_ or 0) + DTMULT
    end, function() text:remove() end)
end

--- Steel on steel.
function Duel:clash(x, y, angle, big)
    self:sound("reflect", 0.9, big and 0.8 or 1.1)
    self:sound("impact", 0.8, big and 0.8 or 1.3)
    self:fx("burst", x, y, { size = big and 170 or 80, color = CYAN, layer = BATTLE_LAYERS["bullets"] })
    self:fx("ring", x, y, { size = big and 260 or 90, color = CYAN, time = big and 0.6 or 0.35 })
    self:hitstop(big and 0.14 or 0.08)
    self:punch(big and 0.14 or 0.06)
    self:quake(big and 10 or 5)
    self.box:knock(math.cos(angle) * 5, math.sin(angle) * 5)
    Game:giveTension(big and 16 or 5)
    self.parries = (self.parries or 0) + 1
end

--- The Knight appears at one side, aims, and comes straight through.
function Duel:charge(wait, from, aim, lock, hint)
    local sx, sy = self:soulPos()
    local k, reach = self.knight, 178
    local function place()
        local x, y = self:soulPos()
        local kx, ky = x + math.cos(from) * reach, y + math.sin(from) * reach
        return kx, MathUtils.clamp(ky, 30, 300)
    end
    local kx, ky = place()
    self:blink(kx, ky)
    k.layer = BATTLE_LAYERS["bullets"] + 5
    self:pose("attackready")
    k.flip = kx < sx
    self:fx("burst", kx, ky, { size = 40, color = CYAN, layer = k.layer + 1 })
    if hint then self:hint(aim + lock) end
    -- the thread follows the SOUL while the Knight aims, then stays put
    local line = self:cut(sx, sy, from + math.pi, { warn = aim + lock, width = 22, hold = 0.12, color = CYAN, damage = 45, silent = true, tag = "charge", parry = function(cut)
        local x, y = self:soulPos()
        self:clash(x, y, self.heading, false)
        self.parried = true
    end })
    self.parried = false
    self.timer:during(aim, function()
        local x, y = self:soulPos()
        local nx, ny = place()
        k:setPosition(nx, ny)
        self.heading = MathUtils.angle(nx, ny, x, y)
        line:setPosition(x, y)
        line.rotation = self.heading
    end)
    wait(aim + lock)
    self:pose("attack")
    k.frame = 5
    self:sound("snd_knight_cut2", 0.7, 1.1)
    local h = self.heading
    local dx, dy = math.cos(h), math.sin(h)
    k.rotation = dx < 0 and h - math.pi or h
    local back = self.parried and -1 or 1       -- a parry throws the Knight back the same way
    self.timer:tween(0.16, k, { x = k.x + dx * reach * 2.4 * back, y = k.y + dy * reach * 2.4 * back }, "out-quad")
    self.timer:everyInstant(0.025, function() k:ghost(0.5, 0.08) end, 6)
    wait(0.2)
    k.visible, k.rotation = false, 0
end

function Duel:attack(wait)
    self:darken(0.8, 0.5)
    self:pose("attackreadyalt")
    wait(0.2)
    self:cyanSoul()
    self:sound("bell", 0.7)
    wait(0.45)
    self:charge(wait, 0, 0.75, 0.24, true)
    wait(0.3)
    self:charge(wait, math.pi, 0.55, 0.24)
    wait(0.25)
    self:charge(wait, -math.pi * 0.3, 0.5, 0.23)
    wait(0.2)
    wait(0.1)
    for i = 1, 5 do     -- a flurry
        self:charge(wait, math.pi * (i % 2) + (i - 3) * 0.28, 0.17, 0.23)
        wait(0.04)
    end
    wait(0.45)

    -- the last one is as wide as the box: this one has to be parried
    local box, k = self.box, self.knight
    self:blink(box.bx + 170, box.by)
    k.layer, k.flip, k.size = BATTLE_LAYERS["bullets"] + 5, false, 3
    self:pose("attackreadyalt")
    self:sound("chargeshot_charge", 0.7, 0.9)
    self:hint(1.25)
    local won = false
    self:area(-60, box:top() - 6, SCREEN_WIDTH + 60, box:bottom() + 6, { warn = 1.25, hold = 0.14, color = CYAN, damage = 62, silent = true, tag = "last", parry = function()
        won = true
        local x, y = self:soulPos()
        self.heading = math.pi
        self:clash(x, y, math.pi, true)
        self:sound("snd_glassbreak", 0.7, 0.8)
    end, look = function(c, state, t)
        if state == "WARN" then         -- two threads close in on the box
            local gap = c.height / 2 + 40 * (1 - t) ^ 2
            if c.warn > 0.2 or math.floor(c.warn * 30) % 4 < 2 then
                love.graphics.rectangle("fill", -c.width / 2, -gap, c.width, 2)
                love.graphics.rectangle("fill", -c.width / 2, gap, c.width, 2)
            end
        elseif state == "CUT" then
            KnightDraw.slash(c.width * 1.5, c.height, COLORS.white)
        elseif not won then
            KnightDraw.slash(c.width * 1.5, c.height * (1 - t), COLORS.white)
        end
    end })
    wait(1.25)
    self:pose("attack")
    k.frame = 5
    k.flip = true
    if won then
        self.timer:tween(0.5, k, { x = box.bx + 260 }, "out-cubic")
        self.timer:everyInstant(0.05, function() k:ghost(0.5, 0.05) end, 8)
    else
        self:sound("snd_scytheburst", 0.8)
        self:flash(0.6)
        self:quake(9)
        self.timer:tween(0.14, k, { x = -160 }, "linear")
        self.timer:everyInstant(0.02, function() k:ghost(0.5, 0.08) end, 7)
    end
    wait(0.8)
    k.visible = false
end

return Duel

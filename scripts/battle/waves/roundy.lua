local Aiming, super = Class(Wave)

local RING_RADIUS     = 190
local SWORD_INTERVAL  = 0.4
local HOMING_TIME     = 0.45
local SWORD_SPEED     = 11

local WAVE_TIME       = 7
local WARNING_START   = 3.2
local FINALE_START    = 1.1

local LINE_SPACING    = 16

-- flying_sword lane pattern (blue lines)
local FLYING_SWORD_INTERVAL = 1.4
local FLYING_SWORD_SCALE    = 0.7

function Aiming:onStart()
    self.time = WAVE_TIME
    self.firing = true
    self.shake_active = false

    local attackers = self:getAttackers()
    self.enemy = attackers and attackers[1]

    -------------------------------------------------
    -- Switch to Cyan Soul
    -------------------------------------------------
    Game.battle:swapSoul(CyanSoul())

    -------------------------------------------------
    -- Rapid cycle: only battle/spell
    -------------------------------------------------
    if self.enemy then
        self.timer:every(0.08, function()
            if not self.enemy or self.enemy.removed then return false end
            if self.firing then
                self.enemy:setAnimation("battle/spell")
            end
        end)
    end

    -------------------------------------------------
    -- Continuous small_sword ring fire (NOT deflectable)
    -------------------------------------------------
    local current_sword = 1

    local function fireNextSword()
        if not self.firing then return end

        Assets.playSound("snd_knight_cut2")
        local soul = Game.battle.soul
        if not soul then return end

        local ring_angle = (current_sword - 1) * (math.pi * 2 / 12)
        local x = soul.x + math.cos(ring_angle) * RING_RADIUS
        local y = soul.y + math.sin(ring_angle) * RING_RADIUS
        local angle = MathUtils.angle(x, y, soul.x, soul.y)

        local bullet = self:spawnBullet("small_sword", x, y, angle, SWORD_SPEED)
        bullet.homing_time = HOMING_TIME

        local old_update = bullet.update
        bullet.update = function(self)
            if self.homing_time and self.homing_time > 0 then
                self.homing_time = self.homing_time - DT
                local s = Game.battle.soul
                if s then
                    self.physics.direction = MathUtils.angle(self.x, self.y, s.x, s.y)
                end
            end
            old_update(self)
        end

        current_sword = current_sword + 1
        self.timer:after(SWORD_INTERVAL, fireNextSword)
    end

    fireNextSword()

    -------------------------------------------------
    -- flying_sword in 3 horizontal lanes (deflectable, pure white)
    -------------------------------------------------
    local function spawnFlyingSwordLanes()
        if not self.firing then return false end

        local arena = Game.battle.arena
        if not arena then return end

        local lane_ys = {
            arena.top + arena.height * 0.25,
            arena.top + arena.height * 0.50,
            arena.top + arena.height * 0.75,
        }

        local start_x = SCREEN_WIDTH + 40

        for _, lane_y in ipairs(lane_ys) do
            local bullet = self:spawnBullet("flying_sword", start_x, lane_y, math.rad(180), 8)
            bullet.remove_offscreen = false

            -- Smaller flying swords
            bullet.scale_x = FLYING_SWORD_SCALE
            bullet.scale_y = FLYING_SWORD_SCALE
            if bullet.setScale then
                bullet:setScale(FLYING_SWORD_SCALE)
            end

            -- Pure white
            bullet.color = {1, 1, 1}

            -- Lock path to this lane
            bullet.start_x = start_x
            bullet.start_y = lane_y
            bullet.left_x  = SCREEN_WIDTH / 2 - 260
            bullet.left_y  = lane_y

            -- Parry: bounce away further (don't despawn)
            bullet.onCyanReflect = function(self)

                self.start_x, self.left_x = self.left_x, self.start_x
                self.start_y, self.left_y = self.left_y, self.start_y

                local dx = self.left_x - self.start_x
                local dy = self.left_y - self.start_y
                self.left_x = self.start_x + dx * 1.6
                self.left_y = self.start_y + dy * 1.6

                self.move_elapsed = 0
                if self.state then
                    self.state = "move"
                end

                return true
            end
        end
    end

    self.timer:after(0.35, spawnFlyingSwordLanes)
    self.timer:every(FLYING_SWORD_INTERVAL, spawnFlyingSwordLanes)

    -------------------------------------------------
    -- Warning phase
    -------------------------------------------------
    self.timer:after(WAVE_TIME - WARNING_START, function()
        self.firing = false
        self:createWarningLines()

        Assets.playSound("snd_knight_star_explosion_close")

        self.shake_active = true
        local shake_intensity = 0.5

        self.timer:every(0.12, function()
            if not self.shake_active then
                return false
            end

            shake_intensity = math.min(shake_intensity + 1.8, 12)
            if Game.battle.camera then
                Game.battle.camera:shake(shake_intensity, shake_intensity, 0.04)
            else
                Game.battle:shake(shake_intensity, 0.14)
            end
        end)
    end)

    -------------------------------------------------
    -- Final slash
    -------------------------------------------------
    self.timer:after(WAVE_TIME - FINALE_START, function()
        self:spawnLineFinale()
    end)
end

function Aiming:createWarningLines()
    local arena = Game.battle.arena
    if not arena then return end

    local thickness = 3

    local vert_xs = {
        arena.left + arena.width * 0.33,
        arena.left + arena.width * 0.67
    }
    local horiz_ys = {
        arena.top  + arena.height * 0.33,
        arena.top  + arena.height * 0.67
    }

    self.warning_lines = {}

    -- Red grid
    for _, vx in ipairs(vert_xs) do
        local line = Rectangle(vx - thickness/2, arena.top - 30, thickness, arena.height + 60)
        line.color = {1, 0, 0}
        line.alpha = 0
        line.layer = BATTLE_LAYERS["below_bullets"]
        Game.battle:addChild(line)
        table.insert(self.warning_lines, line)
    end

    for _, hy in ipairs(horiz_ys) do
        local line = Rectangle(arena.left - 30, hy - thickness/2, arena.width + 60, thickness)
        line.color = {1, 0, 0}
        line.alpha = 0
        line.layer = BATTLE_LAYERS["below_bullets"]
        Game.battle:addChild(line)
        table.insert(self.warning_lines, line)
    end

    local fade_duration = WARNING_START - FINALE_START - 0.15
    for _, line in ipairs(self.warning_lines) do
        self.timer:tween(fade_duration, line, {alpha = 0.55}, "out-cubic")
    end
end

function Aiming:spawnLineFinale()
    local arena = Game.battle.arena
    if not arena then return end

    self.shake_active = false
    self.firing = false

    Assets.playSound("snd_scytheburst")
    Assets.playSound("snd_closet_impact")

    if self.enemy and not self.enemy.removed then
        self.enemy:setAnimation("battle/attack")
        if self.enemy.sprite then
            self.enemy.sprite.offset_x = 0
            self.enemy.sprite.offset_y = 0
        end
    end

    if Game.battle.camera then
        Game.battle.camera:shake(12, 12, 0.9)
    else
        Game.battle:shake(12, 0.9)
    end

    local flash = Rectangle(0, 0, SCREEN_WIDTH, SCREEN_HEIGHT)
    flash.color = {1, 1, 1}
    flash.alpha = 1.0
    flash.layer = 9999
    Game.battle:addChild(flash)

    self.timer:tween(0.45, flash, {alpha = 0}, "out-cubic", function()
        flash:remove()
    end)

    if self.warning_lines then
        for _, line in ipairs(self.warning_lines) do
            line:remove()
        end
        self.warning_lines = nil
    end

    local left   = arena.left  - 50
    local right  = arena.right + 50
    local top    = arena.top   - 50
    local bottom = arena.bottom + 50

    local vert_xs = {
        arena.left + arena.width * 0.33,
        arena.left + arena.width * 0.67
    }
    local horiz_ys = {
        arena.top  + arena.height * 0.33,
        arena.top  + arena.height * 0.67
    }

    local function placeLine(start_x, start_y, end_x, end_y, direction)
        local dist  = MathUtils.dist(start_x, start_y, end_x, end_y)
        local count = math.floor(dist / LINE_SPACING) + 1

        for i = 0, count do
            local t = i / count
            local x = start_x + (end_x - start_x) * t
            local y = start_y + (end_y - start_y) * t

            local bullet = self:spawnBullet("small_sword", x, y, direction, 0)
            bullet.physics.speed = 0
            bullet.physics.direction = direction
            bullet.homing_time = 0
            bullet.remove_offscreen = false
        end
    end

    for _, vx in ipairs(vert_xs) do
        placeLine(vx, top,    vx, bottom, math.rad(90))
        placeLine(vx, bottom, vx, top,    math.rad(-90))
    end

    for _, hy in ipairs(horiz_ys) do
        placeLine(left,  hy, right, hy, 0)
        placeLine(right, hy, left,  hy, math.rad(180))
    end
end

function Aiming:update()
    super.update(self)
end

function Aiming:onEnd()
    self.firing = false
    self.shake_active = false

    Game.battle:swapSoul(Soul())

    if self.enemy and not self.enemy.removed then
        self.enemy:setAnimation("battle/idle")
    end

    if self.warning_lines then
        for _, line in ipairs(self.warning_lines) do
            if not line.removed then
                line:remove()
            end
        end
    end
    super.onEnd(self)
end

return Aiming
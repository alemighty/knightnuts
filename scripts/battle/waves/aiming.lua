local Aiming, super = Class(Wave)

local WAVE_TIME              = 8
local LINE_INTERVAL          = 0.40
local BLINK_COUNT            = 2
local BLINK_INTERVAL         = 0.1   -- time between blinks
local STAR_SPEED             = 20     -- almost instant
local STAR_STREAM_COUNT      = 40
local STAR_STREAM_GAP        = 0.005

local FLYING_SWORD_SCALE     = 4.8
local FLYING_SWORD_TIME      = 4

function Aiming:onStart()
    self.time = WAVE_TIME
    self.warning_lines = {}

    -------------------------------------------------
    -- Defer cyan soul until defending is ready
    -------------------------------------------------
    self.timer:after(0, function()
        if Game.battle and Game.battle.soul then
            Game.battle:swapSoul(CyanSoul())
        end
    end)

    -------------------------------------------------
    -- Random white lines → fast star streams
    -------------------------------------------------
    self.timer:every(LINE_INTERVAL, function()
        self:spawnLineAndStars()
    end)

    self.timer:after(0.08, function()
        self:spawnLineAndStars()
    end)

    -------------------------------------------------
    -- ONE super huge flying_sword to parry
    -------------------------------------------------
    self.timer:after(FLYING_SWORD_TIME, function()
        self:spawnParrySword()
    end)
end

function Aiming:spawnLineAndStars()
    local arena = Game.battle.arena
    if not arena then return end

    local angle = MathUtils.random(0, math.pi * 2)

    local px = MathUtils.random(arena.left + 10, arena.right - 10)
    local py = MathUtils.random(arena.top + 10, arena.bottom - 10)

    local length = 500
    local dx = math.cos(angle)
    local dy = math.sin(angle)

    local x1 = px - dx * length / 2
    local y1 = py - dy * length / 2

    -------------------------------------------------
    -- White warning line (blinks, does not fade)
    -------------------------------------------------
    local thickness = 3
    local line = Rectangle(0, 0, length, thickness)
    line:setOrigin(0, 0.5)
    line.x = x1
    line.y = y1
    line.rotation = angle
    line.color = {1, 1, 1}
    line.alpha = 1
    line.layer = BATTLE_LAYERS["below_bullets"]
    Game.battle:addChild(line)
    table.insert(self.warning_lines, line)

    -- Blink: on/off with squeak each time it turns on
    local blinks_done = 0
    local visible = true

    local function doBlink()
        if not line or line.removed then return end

        visible = not visible
        line.alpha = visible and 1 or 0

        if visible then
            Assets.playSound("squeak")
            blinks_done = blinks_done + 1
        end

        if blinks_done < BLINK_COUNT then
            self.timer:after(BLINK_INTERVAL, doBlink)
        else
            -- Final brief off, then stars + remove line
            self.timer:after(BLINK_INTERVAL, function()
                if line and not line.removed then
                    line:remove()
                end
                -- Remove from tracking list
                for i = #self.warning_lines, 1, -1 do
                    if self.warning_lines[i] == line then
                        table.remove(self.warning_lines, i)
                        break
                    end
                end

                -- Stars fire immediately
                Assets.playSound("snd_scytheburst")
                for i = 0, STAR_STREAM_COUNT - 1 do
                    self.timer:after(i * STAR_STREAM_GAP, function()
                        if not Game.battle or not Game.battle.arena then return end
                        self:spawnBullet("star", x1, y1, angle, STAR_SPEED)
                    end)
                end
            end)
        end
    end

    -- Start blinking (first frame visible + squeak)
    Assets.playSound("squeak")
    self.timer:after(BLINK_INTERVAL, doBlink)
end

function Aiming:spawnParrySword()
    local arena = Game.battle.arena
    if not arena then return end

    local soul = Game.battle.soul
    local lane_y = soul and soul.y or (arena.top + arena.height / 2)
    lane_y = MathUtils.clamp(lane_y, arena.top + 20, arena.bottom - 20)

    local start_x = SCREEN_WIDTH + 60

    local bullet = self:spawnBullet("flying_sword", start_x, lane_y, math.rad(180), 8)
    bullet.remove_offscreen = false

    bullet.scale_x = FLYING_SWORD_SCALE
    bullet.scale_y = FLYING_SWORD_SCALE
    if bullet.setScale then
        bullet:setScale(FLYING_SWORD_SCALE)
    end

    bullet.start_x = start_x
    bullet.start_y = lane_y
    bullet.left_x  = SCREEN_WIDTH / 2 - 260
    bullet.left_y  = lane_y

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

function Aiming:update()
    super.update(self)
end

function Aiming:onEnd()
    -- Clear any leftover warning lines
    if self.warning_lines then
        for _, line in ipairs(self.warning_lines) do
            if line and not line.removed then
                line:remove()
            end
        end
        self.warning_lines = {}
    end

    if Game.battle and Game.battle.soul then
        local x, y = Game.battle.soul.x, Game.battle.soul.y
        Game.battle:swapSoul(Soul(x, y))
    end
    super.onEnd(self)
end

return Aiming
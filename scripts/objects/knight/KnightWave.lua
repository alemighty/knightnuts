--[[
    Base class for the Knight's attacks. An attack only writes its choreography:

        local MyAttack, super = Class(KnightWave)
        function MyAttack:init()
            super.init(self)
            self:setBox(200, 150)
        end
        function MyAttack:attack(wait)
            self:cut(320, 172, 0, { warn = 0.6 })
            wait(1)
        end

    attack() runs as a timer script. When it returns, whatever is left fades out, the Knight goes back to standing
    and the turn ends. The camera, the speed and the music are given back in onEnd, so that also happens if
    the party goes down halfway through.
]]
local KnightWave, super = Class(Wave)

function KnightWave:init()
    super.init(self)
    self.time = -1      -- the choreography decides when the turn ends
    self.stop, self.applied, self.zoom = 0, 1, 0
    self.clock = 0      -- seconds since the attack started
end

function KnightWave:setBox(width, height, x, y)
    self:setArenaSize(width, height)
    self:setArenaPosition(x or 320, y or 172)
end

function KnightWave:enemy()
    return self:getAttackers()[1] or Game.battle.enemies[1]
end

function KnightWave:onStart()
    self.box = self:spawnObject(KnightBox())
    self.backdrop = self:spawnObject(KnightStage())
    local enemy = self:enemy()
    enemy.visible = false       -- the figure stands in for the enemy while it attacks
    self.home_x, self.home_y = enemy.x + 14, enemy.y - 80
    self.knight = self:figure("idle_sword", 1, self.home_x, self.home_y)
    self.knight.drift = true
    self.timer:script(function(wait)
        self:attack(wait)
        self:finish(wait)
    end)
end

--- *(Override)* The choreography.
function KnightWave:attack(wait) end

function KnightWave:finish(wait)
    for _, object in ipairs(self.objects) do
        if not object:isRemoved() and object:includes(Bullet) then
            object.collidable = false
            object:fadeTo(0, 0.2)
        end
    end
    self:darken(0, 0.3)
    self:standBy()
    wait(0.3)
    -- This can't wait for onEnd: by then the engine has already sent the SOUL back to its owner, and a new one
    -- would stay behind on the battlefield.
    if self.is_cyan then Game.battle:swapSoul(Soul(self:soulPos())) end
    wait(0.05)
    self:setFinished()
end

function KnightWave:update()
    super.update(self)
    if not self.box then return end
    self.clock = self.clock + DT
    local real = DT / self.applied
    if self.stop > 0 or self.applied ~= 1 then
        self.stop = self.stop - real
        self.applied = self.stop > 0 and 0.04 or 1
        Game.battle.timescale = self.applied
    end
    if self.zoom > 0 then
        self.zoom = self.zoom * math.exp(-9 * real)
        if self.zoom < 0.002 then self.zoom = 0 end
        Game.battle.camera:setZoom(1 + self.zoom)
    end
end

function KnightWave:onEnd(death)
    Game.battle.timescale = 1
    Game.battle.camera:setZoom(1)
    if self.music_stopped then self:music(true) end
    local enemy = self:enemy()
    if enemy then enemy.visible = true end
    return super.onEnd(self, death)
end

------------------------------------------------------------------ things to spawn

--- A sword, star, chip... See KnightBlade for the kinds and options.
function KnightWave:blade(art, x, y, options)
    return self:spawnBullet(KnightBlade(art, x, y, options))
end

--- A slash that shows a thread first. See KnightCut for options.
function KnightWave:cut(x, y, angle, options)
    return self:spawnBullet(KnightCut(x, y, angle, options))
end

--- A straight area that shows itself first, given by its corners.
function KnightWave:area(x1, y1, x2, y2, options)
    options.length, options.width = x2 - x1, y2 - y1
    return self:cut((x1 + x2) / 2, (y1 + y2) / 2, 0, options)
end

function KnightWave:figure(pose, frame, x, y, options)
    return self:spawnObject(KnightFigure(pose, frame, x, y, options))
end

--- "burst", "ring", "streak" or "flash". See KnightFX.
function KnightWave:fx(kind, x, y, options)
    return self:spawnObject(KnightFX(kind, x, y, options))
end

function KnightWave:flash(strength, time, color)
    return self:fx("flash", 0, 0, { size = strength or 0.6, time = time or 0.3, color = color, layer = BATTLE_LAYERS["below_soul"] + 20 })
end

--- A splinter that flies up and falls back down. Speeds are in pixels per frame at 30 FPS.
function KnightWave:splinter(x, y, vx, vy, gravity)
    local chip, start, spin = self:blade("chip", x, y, { damage = 38 }), self.clock, MathUtils.random(0, 6)
    gravity = gravity or 0.3
    chip.route = function(ahead)
        local t = (self.clock - start + ahead) * 30
        return x + vx * t, y + vy * t + gravity * t * t / 2, spin + t * 0.16 * MathUtils.sign(vx)
    end
    chip.mover = function(b) if b.y > SCREEN_HEIGHT + 40 then b:remove() end end
    return chip
end

--- A colossal sword that hovers over the box, trembles, and comes down on it.
--- options = { size, width, chips (how many splinters fly off), hold, damage }
function KnightWave:slam(x, warn, options)
    options = options or {}
    local box, size, width = self.box, options.size or 7, options.width or 56
    local reach, hold = 26 * size, options.hold or 0.2       -- reach: from the middle of the picture to the tip
    local sword = self:blade("sword", x, box:top() - 260 - reach, { size = size, angle = math.pi / 2, armed = false, tag = "giant" })
    self.timer:tween(0.2, sword, { y = box:top() - 14 - reach }, "out-back")
    self:sound("weaponpull_fast", 0.5, 0.6)
    self.timer:during(warn - 0.08, function() sword.x = x + (self.clock * 30 % 2 < 1 and 1 or -1) end, function()
        sword.x = x
        self.timer:tween(0.08, sword, { y = box:bottom() + 4 - reach }, "in-quad")
    end)
    self:cut(x, box.by, math.pi / 2, { length = box.bh, width = width, warn = warn, hold = hold, damage = options.damage or 56, silent = true, tag = "slam", look = KnightDraw.lane, on_cut = function()
        self:sound("snd_closet_impact", 0.8, 0.9)
        self:quake(8)
        self:punch(0.04)
        self:hitstop(0.05)
        box:knock(0, 9)
        self:fx("burst", x, box:bottom(), { size = 90, layer = BATTLE_LAYERS["bullets"] + 2 })
        for i = 1, options.chips or 0 do
            local side = i % 2 == 0 and 1 or -1
            self:splinter(x + side * width * 0.4, box:bottom() - 4, side * (0.9 + i * 0.55), -MathUtils.random(4.6, 6.4))
        end
        self.timer:after(hold + 0.12, function()
            self.timer:tween(0.22, sword, { y = -reach - 120 }, "in-quad", function() sword:remove() end)
        end)
    end })
    return sword
end

------------------------------------------------------------------ the Knight

--- Changes pose. Give a delay to play all of its frames.
function KnightWave:pose(name, delay, loop)
    self.knight.drift = false
    if delay then self.knight:play(name, delay, loop) else self.knight:set(name) end
end

--- Back to standing in the usual spot.
function KnightWave:standBy()
    local k = self.knight
    if k.x ~= self.home_x or k.y ~= self.home_y or not k.visible then self:blink(self.home_x, self.home_y) end
    k:set("idle_sword")
    k.drift, k.flip, k.rotation, k.white, k.size, k.alpha = true, false, 0, 0, 2, 1
    k.layer = BATTLE_LAYERS["above_battlers"] + 10
end

--- Gone in a flicker, and there in another. Without x, y the Knight is simply gone.
function KnightWave:blink(x, y)
    local k = self.knight
    if k.visible then
        k:ghost(0.8, 0.12)
        self:fx("streak", k.x, k.y, { size = 220, time = 0.2 })
    end
    k.visible = x ~= nil
    if x then
        k:setPosition(x, y)
        self:fx("streak", x, y, { size = 220, time = 0.2 })
    end
    self:sound("snd_knight_cut2", 0.35, 1.7)
end

--- The Knight tears along a line, leaving outlines behind. Only the picture: the line itself is a cut().
function KnightWave:dash(x, y, angle, options)
    options = options or {}
    local dx, dy, reach, time = math.cos(angle), math.sin(angle), options.reach or 380, options.time or 0.12
    local left = dx < 0
    local body = self:figure("attack", 5, x - dx * reach, y - dy * reach, { flip = left, size = options.size, layer = BATTLE_LAYERS["below_soul"] + 10 })
    body.rotation = left and angle - math.pi or angle
    self.timer:tween(time, body, { x = x + dx * reach, y = y + dy * reach }, "linear", function() body:remove() end)
    self.timer:everyInstant(time / 7, function() if not body:isRemoved() then body:ghost(0.55, 0.07) end end, 7)
    return body
end

------------------------------------------------------------------ camera, sound and light

function KnightWave:sound(name, volume, pitch)
    Assets.stopAndPlaySound(name, volume or 0.7, pitch or 1)
end

function KnightWave:quake(amount)
    Game.battle:shakeCamera(amount or 5)
end

--- Freezes everything for a moment to give a hit some weight.
function KnightWave:hitstop(time)
    self.stop = math.max(self.stop, time)
end

--- A quick push of the camera that settles by itself.
function KnightWave:punch(amount)
    self.zoom = math.max(self.zoom, amount)
end

--- How dark the room and the party get, from 0 to 1.
function KnightWave:darken(amount, time)
    self.timer:tween(time or 0.4, self.backdrop, { dark = amount }, "out-quad")
end

--- Cuts the music out, or brings it back where it stopped.
function KnightWave:music(on)
    self.music_stopped = not on
    if on then Game.battle.music:resume() else Game.battle.music:pause() end
end

function KnightWave:soulPos()
    local soul = Game.battle.soul
    if soul then return soul.x, soul.y end
    return self.box.bx, self.box.by
end

function KnightWave:soulAngle(x, y)
    local sx, sy = self:soulPos()
    return MathUtils.angle(x, y, sx, sy)
end

--- Gives the player the parrying SOUL until the attack ends (finish() swaps it back).
function KnightWave:cyanSoul()
    self.is_cyan = true
    Game.battle:swapSoul(CyanSoul(self:soulPos()))
end

return KnightWave

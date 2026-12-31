--[[
    Every thrown thing in the Knight's attacks: swords, stars, chips, busters, hearts.

        self:blade("small", x, y):aim(angle):launch(angle, 6)

    options = { size, damage, angle, face (turns to where it flies, on by default), trail, armed, tag, layer }
    `mover` can take over: a function(blade) called every frame that sets x, y itself.
    `route` is for paths known in advance: a function(ahead) giving x, y, angle that many seconds from now.
]]
local KnightBlade, super = Class(Bullet)

-- picture, hitbox inside the picture, and whether it has a tip (tips all point up in the pictures)
KnightBlade.ART = {
    small   = { "bullets/small_sword", { 8, 5, 8, 18 }, true },
    sharp   = { "bullets/small_sword_sharp", { 6, 5, 7, 22 }, true },
    sword   = { "bullets/flying_sword/normal", { 26, 5, 8, 52 }, true },
    top     = { "bullets/flying_sword/half_up", { 25, 5, 10, 24 }, true },
    hilt    = { "bullets/flying_sword/half_down", { 25, 30, 10, 27 }, true },
    chip    = { "bullets/flying_sword/chip", { 5, 6, 8, 12 }, true },
    rain    = { "bullets/finisher_rain/rain", { 7, 8, 8, 14 }, true },
    buster  = { "bullets/buster/bullet", { 9, 9, 16, 20 }, true },
    diamond = { "bullets/buster/diamond", { 7, 9, 8, 18 }, true },
    star    = { "bullets/star", { 5, 5, 8, 8 }, false },
    dark    = { "bullets/star_invert", { 5, 5, 8, 8 }, false },
    heart   = { "bullets/soul/soul_0", { 4, 4, 12, 12 }, false },
}

function KnightBlade:init(art, x, y, options)
    local info = KnightBlade.ART[art]
    super.init(self, x, y, info[1])
    options = options or {}
    self.art, self.pointed, self.tag = art, info[3], options.tag or art
    self:setScale(options.size or 1)
    self:setHitbox(unpack(info[2]))
    self.damage, self.destroy_on_hit = options.damage or 42, false
    self.face = options.face ~= false and self.pointed
    self.accel, self.top_speed = 0, nil
    self.trail, self.past, self.past_timer = options.trail, {}, 0
    self.margin = 90
    self.remove_offscreen = false       -- done here, so a blade can wait outside the picture first
    if options.layer then self.layer = options.layer end
    if options.angle then self:aim(options.angle) end
    if options.armed == false then self.collidable = false end
end

--- Points the tip along `angle` without moving.
function KnightBlade:aim(angle)
    self.heading = angle
    if self.pointed then self.rotation = angle + math.pi / 2 end
    return self
end

--- speed is in pixels per frame at 30 FPS, accel is added to it every frame up to (or down to) `top`.
function KnightBlade:launch(angle, speed, accel, top)
    self.physics.direction, self.physics.speed = angle, speed
    self.accel, self.top_speed, self.launched = accel or 0, top, true
    if self.face then self:aim(angle) end
    return self
end

--- Pulls back like a drawn bow, trembles, and only then launches. `back` is how far it pulls.
function KnightBlade:windUp(time, angle, speed, accel, top, back)
    self.wind = { time = time, left = time, x = self.x, y = self.y, angle = angle, speed = speed, accel = accel, top = top, back = back or 24 }
    return self:aim(angle)
end

function KnightBlade:updateWind()
    local w = self.wind
    w.left = w.left - DT
    if w.left <= 0 then
        self.wind = nil
        self:launch(w.angle, w.speed, w.accel, w.top)
        Assets.stopAndPlaySound("snd_knight_cut2", 0.45, 1.25)
        return
    end
    local t = 1 - w.left / w.time
    local pull = w.back * (1 - (1 - t) ^ 3)
    local tremble = t > 0.55 and math.floor(t * w.time * 30) % 2 * 2 - 1 or 0
    self.x = w.x - math.cos(w.angle) * pull - math.sin(w.angle) * tremble
    self.y = w.y - math.sin(w.angle) * pull + math.cos(w.angle) * tremble
end

function KnightBlade:arm(on)
    self.collidable = on ~= false
    return self
end

--- Fades in while it can't hurt yet.
function KnightBlade:appear(time)
    self.alpha, self.collidable = 0, false
    self.wave.timer:tween(time, self, { alpha = 1 }, "linear", function() self.collidable = true end)
    return self
end

--- Stops hurting and shrinks away.
function KnightBlade:vanish(time)
    self.collidable, self.leaving = false, true
    self.wave.timer:tween(time or 0.2, self, { scale_x = 0, scale_y = 0 }, "in-quad", function() self:remove() end)
    return self
end

function KnightBlade:update()
    if self.wind then self:updateWind() end
    if self.accel ~= 0 then
        local s = self.physics.speed + self.accel * DTMULT
        if self.top_speed then s = self.accel > 0 and math.min(s, self.top_speed) or math.max(s, self.top_speed) end
        self.physics.speed = s
    end
    if self.trail then
        self.past_timer = self.past_timer + DTMULT
        if self.past_timer >= 1 then
            self.past_timer = 0
            table.insert(self.past, 1, { self.x, self.y })
            self.past[5] = nil
        end
    end
    super.update(self)
    if self.route then
        local x, y, angle = self.route(0)
        self:setPosition(x, y)
        if angle then self:aim(angle) end
    end
    if self.mover then self.mover(self) end
    if self.launched and self.parent == Game.battle then
        local m = self.margin + self.width * self.scale_x
        if self.x < -m or self.y < -m or self.x > SCREEN_WIDTH + m or self.y > SCREEN_HEIGHT + m then self:remove() end
    end
end

function KnightBlade:draw()
    if self.trail and self.sprite and self.scale_x ~= 0 then
        local texture, c, s = self.sprite:getTexture(), math.cos(-self.rotation), math.sin(-self.rotation)
        for i = #self.past, 1, -1 do
            local dx, dy = self.past[i][1] - self.x, self.past[i][2] - self.y
            Draw.setColor(1, 1, 1, self.alpha * (0.42 - 0.09 * i))
            Draw.draw(texture, (dx * c - dy * s) / self.scale_x, (dx * s + dy * c) / self.scale_y)
        end
    end
    super.draw(self)
end

return KnightBlade

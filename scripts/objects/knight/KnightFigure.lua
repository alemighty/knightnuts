--- The Knight as a figure that attacks can move around, centred on the chest. The mod's pictures all have different
--- sizes, so each pose lists where the chest is; that way changing pose never makes the Knight jump.
--- options = { size, flip, white (0 to 1, blends into a white silhouette), layer }
local KnightFigure, super = Class(Object)

KnightFigure.CHEST = {
    idle_sword = { { 33, 25 } }, attackready = { { 60, 55 } }, attackreadyalt = { { 54, 55 } }, spellready = { { 73, 50 } },
    attack = { { 58, 55 }, { 57, 57 }, { 57, 57 }, { 73, 60 }, { 74, 62 } },
    down_slash = { { 54, 55 }, { 54, 55 }, { 56, 60 }, { 58, 59 }, { 56, 60 } },
    spell = { { 54, 18 }, { 55, 23 }, { 60, 18 } },
    down_beckon = { { 26, 24 } }, lift_head = { { 26, 24 } }, defend = { { 29, 25 } }, droop = { { 25, 23 } },
    turnaround = { { 29, 25 } }, faceaway_turning = { { 25, 25 } }, ball_alt = { { 12, 11 } },
}

function KnightFigure:init(pose, frame, x, y, options)
    super.init(self, x, y)
    options = options or {}
    self.size, self.flip, self.white = options.size or 2, options.flip or false, options.white or 0
    self.layer = options.layer or BATTLE_LAYERS["above_battlers"] + 10
    self.drift = false          -- leaves outlines drifting off to the right, like the Knight does when standing
    self.drift_timer, self.age = 0, 0
    self.debug_select = false
    self:set(pose, frame)
end

function KnightFigure:set(pose, frame)
    self.pose, self.frame, self.anim = pose, frame or 1, nil
    local path = (pose == "ball_alt" and "party/knight/dark/" or "party/knight/dark/battle/") .. pose
    self.frames = Assets.getFramesOrTexture(path)
    return self
end

--- Plays a pose's frames once, or over and over with `loop`.
function KnightFigure:play(pose, delay, loop, first, last)
    self:set(pose, first)
    self.anim = { delay = delay, time = 0, loop = loop, first = first or 1, last = last or #self.frames }
    return self
end

--- Leaves a fading copy behind.
function KnightFigure:ghost(alpha, fade, layer)
    local copy = KnightFigure(self.pose, self.frame, self.x, self.y, { size = self.size, flip = self.flip, white = self.white, layer = layer or self.layer - 0.5 })
    copy.rotation, copy.alpha = self.rotation, alpha or 0.6
    copy:fadeOutSpeedAndRemove(fade or 0.08)
    self.parent:addChild(copy)
    return copy
end

function KnightFigure:update()
    super.update(self)
    self.age = self.age + DT
    local a = self.anim
    if a then
        a.time = a.time + DT
        local n, count = math.floor(a.time / a.delay), a.last - a.first + 1
        if n >= count and not a.loop then
            self.frame, self.anim = a.last, nil
        else
            self.frame = a.first + n % count
        end
    end
    if self.drift and self.visible then
        self.drift_timer = self.drift_timer + DTMULT
        if self.drift_timer >= 7 then
            self.drift_timer = 0
            self:ghost(0.5, 0.012).physics.speed_x = 1
        end
    end
end

function KnightFigure:draw()
    super.draw(self)
    local texture, chest = self.frames[self.frame] or self.frames[1], KnightFigure.CHEST[self.pose]
    chest = chest[self.frame] or chest[1]
    local shader, last = Kristal.Shaders["AddColor"], love.graphics.getShader()
    if self.white > 0 then
        shader:send("inputcolor", { 1, 1, 1 })
        shader:send("amount", self.white)
        love.graphics.setShader(shader)
    end
    Draw.setColor(self:getDrawColor())
    Draw.draw(texture, 0, self.drift and math.sin(self.age * 3) * 4 or 0, 0, self.flip and -self.size or self.size, self.size, chest[1], chest[2])
    love.graphics.setShader(last)
end

return KnightFigure

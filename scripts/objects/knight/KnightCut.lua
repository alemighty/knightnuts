--[[
    A danger that announces itself first. For `warn` seconds it only shows where it will be, then it hurts for `hold`
    seconds. By default it's a thin white thread that turns into a slash, but `look` can draw anything else.
    x, y is the middle; length runs along `angle`, width across it.

    options = { warn, hold, damage, width, length, color, parry (function: the cyan SOUL can parry it), on_cut,
                look = function(cut, state, t) (t runs 0 to 1 within WARN, CUT and OVER), silent, tag }
]]
local KnightCut, super = Class(Bullet)

function KnightCut:init(x, y, angle, options)
    super.init(self, x, y)
    self.width, self.height = options.length or 900, options.width or 16
    self:setOrigin(0.5, 0.5)
    self:setScale(1)
    self.rotation = angle
    self.collider = Hitbox(self, 0, 0, self.width, self.height)
    self.state, self.warn, self.hold, self.age = "WARN", options.warn or 0.5, options.hold or 0.12, 0
    self.warn_time, self.hold_time, self.fade_left = self.warn, self.hold, 0.14
    self.damage, self.paint, self.look, self.on_cut = options.damage or 48, options.color or { 1, 1, 1 }, options.look, options.on_cut
    self.parry, self.silent, self.tag = options.parry, options.silent, options.tag or "cut"
    self.collidable, self.destroy_on_hit, self.remove_offscreen = false, false, false
    self.layer = options.layer or BATTLE_LAYERS["bullets"] - 5
    if self.parry then self.onCyanReflect = function(cut) return cut:parried() end end
end

function KnightCut:parried()
    if self.state == "OVER" then return end
    self.state, self.collidable = "OVER", false
    self.parry(self)
    return true
end

function KnightCut:cut()
    self.warn, self.state = 0, "CUT"
    -- A parry that's already out when the blade arrives counts, whichever of the two updates first.
    local reflect = self.parry and Game.battle.soul and Game.battle.soul.reflect
    if reflect and not reflect:isRemoved() then return self:parried() end
    self.collidable = true
    if self.on_cut then self.on_cut(self) end
    if not self.silent then Assets.stopAndPlaySound("snd_knight_cut2", 0.6) end
end

function KnightCut:update()
    super.update(self)
    self.age = self.age + DT
    if self.state == "WARN" then
        self.warn = self.warn - DT
        if self.warn <= 0 then self:cut() end
    elseif self.state == "CUT" then
        self.hold = self.hold - DT
        if self.hold <= 0 then self.state, self.collidable = "OVER", false end
    else
        self.fade_left = self.fade_left - DT
        if self.fade_left <= 0 then self:remove() end
    end
end

function KnightCut:progress()
    if self.state == "WARN" then return self.warn_time > 0 and 1 - self.warn / self.warn_time or 1 end
    if self.state == "CUT" then return self.hold_time > 0 and 1 - self.hold / self.hold_time or 1 end
    return 1 - self.fade_left / 0.14
end

function KnightCut:draw()
    super.draw(self)
    local t = MathUtils.clamp(self:progress(), 0, 1)
    love.graphics.push()
    love.graphics.translate(self.width / 2, self.height / 2)
    if self.look then
        self.look(self, self.state, t)
    elseif self.state == "WARN" then
        -- shoots across, then waits; it blinks right before the cut
        local reach = math.min(self.age / 0.09, 1) * self.width
        if self.warn > 0.16 or math.floor(self.warn * 30) % 4 < 2 then
            Draw.setColor(self.paint)
            love.graphics.rectangle("fill", -self.width / 2, -1, reach, 2)
        end
    elseif self.state == "CUT" then
        KnightDraw.slash(self.width, self.height * 1.5, self.paint)
    else
        KnightDraw.slash(self.width, self.height * 1.5 * (1 - t), self.paint)
    end
    love.graphics.pop()
    Draw.setColor(1, 1, 1, 1)
end

return KnightCut

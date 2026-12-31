--- A short effect that never hurts. kind is "burst" (spikes), "flash" (whole screen), "ring" (one hard-edged circle)
--- or "streak" (a line that thins out). options = { size, color, time, angle, layer }
local KnightFX, super = Class(Object)

function KnightFX:init(kind, x, y, options)
    super.init(self, x, y)
    options = options or {}
    self.kind, self.size, self.paint, self.length = kind, options.size or 60, options.color or { 1, 1, 1 }, options.time or 0.35
    self.rotation, self.age, self.seed, self.debug_select = options.angle or 0, 0, MathUtils.random(0, 100), false
    self.layer = options.layer or BATTLE_LAYERS["below_bullets"] - 2
end

function KnightFX:update()
    super.update(self)
    self.age = self.age + DT
    if self.age >= self.length then self:remove() end
end

function KnightFX:draw()
    super.draw(self)
    local t = math.min(self.age / self.length, 1)
    if self.kind == "burst" then
        KnightDraw.burst(0, 0, self.size, t, self.paint, self.seed)
    elseif self.kind == "flash" then
        Draw.setColor(self.paint[1], self.paint[2], self.paint[3], self.size * (1 - t))
        love.graphics.rectangle("fill", -60, -60, SCREEN_WIDTH + 120, SCREEN_HEIGHT + 120)
    elseif self.kind == "ring" then
        Draw.setColor(self.paint)
        love.graphics.setLineWidth(math.max(1, 7 * (1 - t)))
        love.graphics.circle("line", 0, 0, self.size * (1 - (1 - t) ^ 3), 40)
        love.graphics.setLineWidth(1)
    elseif self.kind == "streak" then
        KnightDraw.slash(self.size, 7 * (1 - t), self.paint)
    end
    Draw.setColor(1, 1, 1, 1)
end

return KnightFX

--- The dark behind an attack: covers the room and the party, but never the battle box, the bullets or the menu.
--- `paint` can draw something on it (stars, speed lines, a giant eye).
local KnightStage, super = Class(Object)

function KnightStage:init()
    super.init(self, 0, 0, SCREEN_WIDTH, SCREEN_HEIGHT)
    self.layer = BATTLE_LAYERS["above_battlers"] + 1
    self.dark, self.age, self.paint, self.debug_select = 0, 0, nil, false
end

function KnightStage:update()
    super.update(self)
    self.age = self.age + DT
end

function KnightStage:draw()
    super.draw(self)
    if self.dark > 0 then
        Draw.setColor(0, 0, 0, self.dark)
        love.graphics.rectangle("fill", -60, -60, SCREEN_WIDTH + 120, SCREEN_HEIGHT + 120)
    end
    if self.paint then self.paint(self) end
    Draw.setColor(1, 1, 1, 1)
end

return KnightStage

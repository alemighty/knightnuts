---@class SwoonBurst : Sprite
---@overload fun(...) : SwoonBurst
local SwoonBurst, super = Class(Sprite, "SwoonBurst")

function SwoonBurst:init(x, y)
    super.init(self, "effects/swoon_slash", x, y)

    self:setOrigin(0.5, 0.5)
    self:setScale(1.5)
    self:play(1/4, false, function ()
        self:remove()
    end)
end


function SwoonBurst:update()

    super.update(self)
end

return SwoonBurst
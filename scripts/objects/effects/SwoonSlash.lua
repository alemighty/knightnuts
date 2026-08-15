---@class SwoonSlash : Sprite
---@overload fun(...) : SwoonSlash
local SwoonSlash, super = Class(Sprite, "SwoonSlash")

function SwoonSlash:init(x, y)
    super.init(self, "effects/swoon_slash_alt", x, y)

    self:setOrigin(1, 0.5)
    self:setScale(2)
end


function SwoonSlash:update()

    super.update(self)
end

return SwoonSlash
---@class BattlerShadow : Sprite
---@overload fun(...) : BattlerShadow
local BattlerShadow, super = Class(Object, "BattlerShadow")

function BattlerShadow:init(x, y, actor)
    super.init(self, x, y)

    
end


function BattlerShadow:update()
    super.update(self)
end

return BattlerShadow
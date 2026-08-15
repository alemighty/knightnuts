local Reflect, super = Class(Object)

function Reflect:init(x, y)
    super.init(self, x, y)
    self.layer = BATTLE_LAYERS["above_bullets"]
    self:setOrigin(0.5, 0.5)
    self:setSprite("cyansoul/reflect")
    self:setHitbox(0, 0, 18, 19)

    self.hit_bullets = {}

    self.despawntime = 20
end

function Reflect:update()
    super.update(self)
    if self.despawntime > 0 then
        self.despawntime = self.despawntime - 1
    end
    if self.despawntime <= 0 then
        if Game.battle.soul then Game.battle.soul.reflect = nil end
        self:remove()
    end
    self:setScale(self.despawntime / 10 + 1)

    local bullets = Utils.filter(Game.stage:getObjects(Bullet), function(v)
        if self.hit_bullets[v] then return false end
        return v.onCyanReflect
    end)
    for _, bullet in ipairs(bullets) do
        if self:collidesWith(bullet) then
            self.hit_bullets[bullet] = true
            local result = bullet:onCyanReflect()
            local real_result
            real_result = result
        end
    end
end

function Reflect:draw()
    super.draw(self)
    if DEBUG_RENDER then
        self.collider:draw(1, 0, 0)
    end
end

function Reflect:setSprite(sprite)
    if self.sprite then
        self.sprite:remove()
    end
    self.sprite = Sprite(sprite, 0, 0)
    self:addChild(self.sprite)
    self:setSize(self.sprite:getSize())
end

return Reflect
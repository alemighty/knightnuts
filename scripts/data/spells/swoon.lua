local spell, super = Class(Spell, "swoon")

function spell:init()
    super.init(self)

    -- Display name
    self.name = "Swoon"
    -- Name displayed when cast (optional)
    self.cast_name = nil

    -- Battle description
    self.effect = "Fatal to\nDarkners"
    -- Menu description
    self.description = "SWOON one enemy.\nFatal to Darkners."

    -- TP cost
    self.cost = 100

    -- Target mode (ally, party, enemy, enemies, or none)
    self.target = "enemy"

    self.tags = {"fatal", "damage"}
end

function spell:getTPCost(chara)
    local cost = super.getTPCost(self, chara)
    return cost
end

function spell:onLightCast(user, target)
    self:onCast(user, target)
end

function spell:onCast(user, target)
    user.delay_turn_end = true
    local tx, ty = target:getRelativePos(target.width/2, target.height/2, Game.battle)
    local damage = self:getDamage(user, target)

    -- local slash = SwoonBurst(tx, ty)
    local slash = SwoonSlash(tx, ty + 20)
    slash.layer = 99999
    Game.stage:addChild(slash)
    Game.battle.music:pause()
    Game.fader:fadeOut(nil, {speed = 0})
    Assets.playSound("swoon")

    Game.battle.timer:after(2.5, function ()
        Game.fader:fadeIn(nil, {speed = 0})
        slash:remove()
        local initialx = target.x
        target:slideTo(initialx + 60, target.y, 0.5, "outExpo")
        Assets.playSound("impact")
        Assets.playSound("snd_closet_impact", 1, 1)
        Assets.playSound("snd_closet_impact", 1, 0.5)
        Assets.playSound("snd_glassbreak", 0.8, 0.4)
        Assets.playSound("snd_glassbreak", 0.6, 0.3)
        -- target:statusMessage("damage", damage, {1, 0, 0}, true)
        target:statusMessage("msg", "swoon", nil, false)
        target:onDefeatFatal(damage, user)
        Game.battle:finishAction()
        Game.battle.music:resume()
    end)

    
    return false
end

function spell:getDamage(user, target)
    local damage = math.ceil((user.chara:getStat("magic") * 20) + (user.chara:getStat("attack") * 10))
    return damage
end

return spell
local CyanSoul, super = Class(Soul)

function CyanSoul:init(x, y, angle)
    super.init(self, x, y)

    self.color = {66/255, 252/255, 1}
    self.reflect = nil

    self.can_reflect = true
    self.frozen = false

    -- Patience slow-mo
    self.patience_active = false
    self.patience_time = 0
    self.patience_duration = 1.5
    self.patience_scale = 0.35   -- world runs at 35% speed
    self.patience_cooldown = false

    self.vignette = nil
    self.counter = nil
    self._patience_hooked = false
end

function CyanSoul:update()
    super.update(self)

    if self.patience_active then
        -- Counter uses real time feel: compensate so it counts real seconds
        self.patience_time = self.patience_time - (DT / self.patience_scale)
        if self.counter then
            self.counter:setText(string.format("%.1f", math.max(self.patience_time, 0)))
        end
        if self.patience_time <= 0 then
            self:endPatience()
        end
    end
end

function CyanSoul:doMovement()
    local speed = self.speed
    if Input.down("cancel") then speed = speed / 2 end

    -- Keep player at normal speed while world is slowed
    if self.patience_active then
        speed = speed / self.patience_scale
    end

    local move_x, move_y = 0, 0
    if Input.down("left")  then move_x = move_x - 1 end
    if Input.down("right") then move_x = move_x + 1 end
    if Input.down("up")    then move_y = move_y - 1 end
    if Input.down("down")  then move_y = move_y + 1 end

    if Input.pressed("confirm") and not self.reflect then
        self:reflectBullets()
        if not self.patience_active and not self.patience_cooldown then
            self:startPatience()
        end
    end

    if not self.frozen then
        self.color = {66/255, 252/255, 1}
        self:move(move_x * speed, move_y * speed, DTMULT)
    else
        self.color = {0, 166/255, 197/255}
    end

    self.moving_x = move_x
    self.moving_y = move_y
end

function CyanSoul:startPatience()
    self.patience_active = true
    self.patience_time = self.patience_duration
    self.patience_cooldown = true

    Assets.playSound("bell")

    if not self._patience_hooked then
        self._patience_hooked = true
        local soul = self
        Utils.hook(Game.battle, "update", function(orig, battle, ...)
            if soul.patience_active then
                DT = DT * soul.patience_scale
                DTMULT = DTMULT * soul.patience_scale
            end
            orig(battle, ...)
        end)
    end

    self.vignette = Rectangle(0, 0, SCREEN_WIDTH, SCREEN_HEIGHT)
    self.vignette.color = {0, 0, 0}
    self.vignette.alpha = 0
    self.vignette.layer = 9990
    Game.battle:addChild(self.vignette)
    Game.battle.timer:tween(0.25, self.vignette, {alpha = 0.35}, "out-cubic")

    self.counter = Text("1.5", 0, 0, {font = "main", size = 32})
    self.counter:setColor(0.3, 0.95, 1)
    self.counter.x = SCREEN_WIDTH - 80
    self.counter.y = 20
    self.counter.layer = 9991
    Game.battle:addChild(self.counter)
end

function CyanSoul:endPatience()
    self.patience_active = false
    self.patience_time = 0

    if self.vignette and not self.vignette.removed then
        local vig = self.vignette
        Game.battle.timer:tween(0.25, vig, {alpha = 0}, "out-cubic", function()
            vig:remove()
        end)
        self.vignette = nil
    end

    if self.counter and not self.counter.removed then
        self.counter:remove()
        self.counter = nil
    end

    Game.battle.timer:after(0.5, function()
        if self and not self.removed then
            self.patience_cooldown = false
        end
    end)
end

function CyanSoul:draw()
    local r, g, b, a = self:getDrawColor()
    super.draw(self)
    self.color = {r, g, b}
end

function CyanSoul:reflectBullets()
    if self.can_reflect then
        Assets.playSound("reflect")
        self.reflect = Game.battle:addChild(CyanSoulReflect(self.x, self.y))
    end
end

function CyanSoul:freeze()
    Assets.playSound("bell")
    self.frozen = not self.frozen
end

function CyanSoul:onRemove()
    if self.patience_active then
        self:endPatience()
    end
    if super.onRemove then
        super.onRemove(self)
    end
end

return CyanSoul
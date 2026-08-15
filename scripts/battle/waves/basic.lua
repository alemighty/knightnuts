local Basic, super = Class(Wave)

function Basic:onStart()
    self.timer:every(1 / 2, function()
        local x = SCREEN_WIDTH + 20
        local y = MathUtils.random(Game.battle.arena.top, Game.battle.arena.bottom)

        local bullet = self:spawnBullet("flying_sword", x, y, math.rad(180), 8)
        bullet.remove_offscreen = false

        -- Force the left apex into the lower half of the arena
        -- (this is the position the sword travels to and then returns from)
        local arena = Game.battle.arena
        local mid = (arena.top + arena.bottom) / 2
        local lower_y = MathUtils.random(mid + 15, arena.bottom - 20)

        -- These two lines are what actually make it go down
        bullet.start_y = y          -- keep original spawn height if you want
        bullet.left_y  = lower_y    -- ← the important one

        -- Optional: also make the final return target lower
        -- bullet.start_y = lower_y
    end)
end

function Basic:update()
    super.update(self)
end

return Basic
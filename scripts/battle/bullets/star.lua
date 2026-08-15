---@class Star : Bullet
local Star, super = Class(Bullet)

function Star:init(x, y, dir, min_speed, max_speed, accel_duration)
	super.init(self, x, y, "bullets/star_invert")

	-- Default values in case they're not supplied when spawning the bullet
	min_speed = min_speed or 0
	max_speed = max_speed or min_speed
	accel_duration = accel_duration or 0

	self:setScale(0.8, 0.8)
	self.damage = 38
	self.inv_timer = Game:getConfig("defaultInvulnTime") / 30
	self.destroy_on_hit = false
	self.alpha = 0

	self.min_speed = min_speed
	self.max_speed = max_speed
	self.accel_duration = accel_duration
	self.elapsed = 0

	self.initial_dir = dir + math.pi / 2
	self.final_dir = dir
	self.physics.direction = self.initial_dir
	self.physics.speed = 0

	self.wait_time = 5 / 30
	self.transition_time = 15 / 30

	self.ghost = Sprite("bullets/star_invert", 0, 0)
	self.ghost:setColor(1, 1, 1, 1.0)
	self.ghost.layer = -0.001
	self:addChild(self.ghost)

	self.spin = 0
	self.osc_time = 0
end

function Star:getDamage()
	if self.scale_x <= 0.5 and self.scale_y <= 0.5 then
		return 0
	end

	return super.getDamage(self)
end

function Star:onWaveSpawn(wave)
	super.onWaveSpawn(self, wave)

	local ghost_ref = self.ghost

	-- Create the afterimages at a controlled interval
	local handle = wave.timer:every(0.04, function()
		if not ghost_ref or ghost_ref:isRemoved() then
			return false
		end

		local img = LightAfterImage(ghost_ref, 0.4, 0.08)
		ghost_ref:addChild(img)
	end)

	-- Gradually stop creating afterimages
	wave.timer:tween(1.0, handle, {limit = 0.2})
end

function Star:update()
	self.elapsed = self.elapsed + DT

	local lt = self.wait_time + self.transition_time

	-- Initial delay
	if self.elapsed < self.wait_time then

	-- Fade in and rotate toward the final direction
	elseif self.elapsed < lt then
		local raw = (self.elapsed - self.wait_time) / self.transition_time

		-- Cubic ease-out
		local t = 1 - (1 - raw) * (1 - raw) * (1 - raw)

		self.alpha = t
		self.physics.direction =
			self.initial_dir +
			(self.final_dir - self.initial_dir) * t

	-- Begin acceleration
	else
		self.alpha = 1
		self.physics.direction = self.final_dir

		local t

		if self.accel_duration > 0 then
			t = math.min(
				(self.elapsed - lt) / self.accel_duration,
				1.0
			)
		else
			t = 1.0
		end

		-- Cubic acceleration
		self.physics.speed =
			self.min_speed +
			(self.max_speed - self.min_speed) * t * t * t
	end

	super.update(self)

	-- Spin: 273 degrees / 1.5 seconds = 182 degrees/sec
	self.spin = self.spin + math.rad(182) * DT
	self.rotation =
		self.physics.direction +
		math.pi / 2 +
		self.spin

	-- Scale oscillation:
	-- 3.5 sine cycles per 1.17 seconds
	-- X: approximately 22.4 -> 46.5 px
	-- Y: approximately 27.8 -> 44.5 px
	self.osc_time = self.osc_time + DT

	local t = math.sin(
		self.osc_time * 2 * math.pi * 3.5 / 1.17
	)

	local sx = (34.45 + 12.05 * t) / 18
	local sy = (36.15 + 8.35 * t) / 18

	self:setScale(
		sx * 0.5 * 0.8,
		sy * 0.5 * 0.8
	)
end

return Star
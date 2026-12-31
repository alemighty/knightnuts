--- The Knight drives the sword into the ground the way it opens a Dark World, and darkness erupts through the box.
local DarkFountain, super = Class(KnightWave)

local COUNT, STEP = 6, 42

function DarkFountain:init()
    super.init(self)
    self:setBox(COUNT * STEP, 150, 320, 176)
end

--- Black water with a white edge. First it only bubbles, then it shoots up past the top of the box.
local function look(cut, state, t)
    local w, h, seed = cut.width / 2, cut.height, cut.x
    local floor = h / 2
    if state == "WARN" then
        love.graphics.setLineWidth(2)
        Draw.setColor(1, 1, 1, 1)
        if cut.warn > 0.18 or math.floor(cut.warn * 30) % 4 < 2 then
            love.graphics.line(-w * t, floor - 3, w * t, floor - 3)
        end
        for i = 1, 4 do
            local n = KnightDraw.noise(seed + i)
            local p = (cut.age * (1.1 + n) + n) % 1
            local x, y, r = (n * 2 - 1) * (w - 5), floor - 4 - p * (12 + 34 * t), 2.5 + 4.5 * n * t
            love.graphics.circle("line", x, y, r, 8)
        end
        love.graphics.setLineWidth(1)
        return
    end
    local up = state == "CUT" and math.min(t / 0.25, 1) or 1
    local thick = state == "CUT" and w or w * (1 - t)
    if thick < 1.5 then return end
    local top, points, right = floor - h * up, {}, {}
    for i = 0, 9 do
        local y = MathUtils.lerp(floor, top, i / 9)
        local wave = math.sin(i * 1.5 - cut.age * 34 + seed) * 3
        table.insert(points, -thick + wave)
        table.insert(points, y)
        table.insert(right, 1, y)
        table.insert(right, 1, thick + math.sin(i * 1.5 - cut.age * 34 + seed + 2) * 3)
    end
    for _, v in ipairs(right) do table.insert(points, v) end
    KnightDraw.shape(points, COLORS.black, COLORS.white, 3)
    for i = 1, 5 do         -- streaks of light being carried up
        local n = KnightDraw.noise(seed * 1.3 + i)
        local y = floor - ((cut.age * 700 * (0.7 + n) + n * h) % h) * up
        love.graphics.rectangle("fill", (n * 2 - 1) * thick * 0.6, y, 2, math.min(26, floor - y))
    end
end

function DarkFountain:erupt(columns, warn, hold, big)
    local box = self.box
    for _, c in ipairs(columns) do
        local x = box:left() + (c - 0.5) * STEP
        self:area(x - STEP / 2 + 2, -40, x + STEP / 2 - 2, box:bottom(), { warn = warn, hold = hold, silent = true, damage = big and 62 or 48, tag = "geyser", look = look })
    end
    self.timer:after(warn, function()
        self:sound("explosion", big and 0.8 or 0.45, big and 0.7 or 1.2)
        self:quake(big and 12 or 4)
        box:knock(0, big and -10 or -3)
    end)
end

--- Drops falling back down.
function DarkFountain:rain(count, spread)
    for i = 1, count do
        self.timer:after(i * spread, function()
            local x = MathUtils.random(self.box:left() + 6, self.box:right() - 6)
            self:blade("rain", x, -20, { damage = 38 }):launch(math.pi / 2, 2.5, 0.16, 6)
        end)
    end
end

function DarkFountain:columnOf(x)
    return MathUtils.clamp(math.floor((x - self.box:left()) / STEP) + 1, 1, COUNT)
end

function DarkFountain:attack(wait)
    self:darken(0.8, 0.5)
    self:pose("attackreadyalt")
    self:sound("ominous", 0.6)
    wait(0.5)
    self:pose("down_slash", 1 / 16)
    wait(0.25)
    self:sound("snd_closet_impact", 0.9, 0.7)
    self:quake(9)
    self:flash(0.4)
    self:fx("burst", self.knight.x - 20, self.knight.y + 80, { size = 90 })
    wait(0.15)
    -- follows the SOUL
    for i = 1, 5 do
        local x = self:soulPos()
        self:erupt({ self:columnOf(x) }, 0.56, 0.22)
        wait(0.36)
    end
    wait(0.45)
    self:rain(5, 0.18)
    -- every other column
    for i = 1, 3 do
        self:erupt(i % 2 == 1 and { 1, 3, 5 } or { 2, 4, 6 }, 0.62, 0.2)
        wait(0.74)
    end
    wait(0.25)
    -- a wave rolls across: slip through behind a column
    local back = self:soulPos() < self.box.bx
    for i = 1, COUNT do self:erupt({ back and COUNT + 1 - i or i }, 0.5 + i * 0.3, 0.12) end
    wait(0.5 + COUNT * 0.3 + 0.3)
    self:rain(6, 0.16)
    -- closing in from both sides, then the middle
    self:erupt({ 1, 6 }, 0.6, 0.18)
    self:erupt({ 2, 5 }, 1, 0.18)
    self:erupt({ 3, 4 }, 1.45, 0.18)
    wait(1.95)
    -- the real thing: one column stays dry
    self:pose("attackreadyalt")
    self:sound("ominous", 0.7, 0.8)
    local here = self:columnOf((self:soulPos()))
    local dry = here > 3 and here - 2 or here + 2
    local all = {}
    for c = 1, COUNT do if c ~= dry then table.insert(all, c) end end
    self:erupt(all, 1.1, 0.7, true)
    wait(0.9)
    self:pose("down_slash", 1 / 16)
    wait(0.2)
    self:flash(0.6)
    self:punch(0.07)
    wait(0.9)
end

return DarkFountain

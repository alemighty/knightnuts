--- Small drawing helpers for the Knight's attacks. Everything is flat black and white with hard edges.
local KnightDraw = {}

KnightDraw.CYAN = { 66 / 255, 252 / 255, 1 }     -- the parrying SOUL's colour: "this one can be parried"

--- The same "random" number for the same input every time (0 to 1).
function KnightDraw.noise(n)
    return (math.sin(n * 12.9898) * 43758.5453) % 1
end

--- A closed shape filled with `fill` and outlined with `line`. points = { x1, y1, x2, y2, ... }
function KnightDraw.shape(points, fill, line, width)
    if fill then
        Draw.setColor(fill)
        for _, t in ipairs(love.math.triangulate(points)) do love.graphics.polygon("fill", t) end
    end
    Draw.setColor(line or COLORS.white)
    love.graphics.setLineWidth(width or 2)
    love.graphics.polygon("line", points)
    love.graphics.setLineWidth(1)
end

--- A slash: a long blade shape around 0, 0 pointing right. `thick` is its width in the middle.
function KnightDraw.slash(length, thick, color, core)
    local l, w = length / 2, thick / 2
    Draw.setColor(color)
    love.graphics.polygon("fill", -l, 0, -l * 0.3, -w, l * 0.45, -w * 0.8, l, 0, l * 0.45, w * 0.8, -l * 0.3, w)
    if core and w > 5 then
        w = w - 3
        Draw.setColor(core)
        love.graphics.polygon("fill", -l * 0.86, 0, -l * 0.3, -w, l * 0.45, -w * 0.8, l * 0.9, 0, l * 0.45, w * 0.8, -l * 0.3, w)
    end
end

--- The `look` of a cut that only marks the edges of a lane, with dashes running the way the hit will come.
function KnightDraw.lane(cut, state)
    if state ~= "WARN" or (cut.warn < 0.18 and math.floor(cut.warn * 30) % 4 >= 2) then return end
    Draw.setColor(1, 1, 1, 1)
    local l, w = cut.width / 2, cut.height / 2
    for d = -l + cut.age * 90 % 14, l - 7, 14 do
        love.graphics.rectangle("fill", d, -w, 7, 2)
        love.graphics.rectangle("fill", d, w - 2, 7, 2)
    end
end

--- Spikes flying out from a hit. t goes from 0 to 1; they get thinner instead of fading.
function KnightDraw.burst(x, y, size, t, color, seed)
    if t >= 1 then return end
    local out, left, count = 1 - (1 - t) ^ 3, 1 - t, size > 110 and 20 or size > 50 and 13 or 8
    Draw.setColor(color)
    for i = 1, count do
        local n, m = KnightDraw.noise(i + seed), KnightDraw.noise(i * 3.7 + seed)
        local angle = (i + n * 0.7) / count * math.pi * 2
        local dx, dy = math.cos(angle), math.sin(angle)
        local from, long, wide = size * out * (0.55 + 0.45 * m), size * (0.2 + 0.4 * n) * left, (2 + size * 0.03) * (0.5 + m) * left
        love.graphics.polygon("fill", x + dx * (from + long), y + dy * (from + long), x + dx * from - dy * wide, y + dy * from + dx * wide,
            x + dx * (from - long * 0.6), y + dy * (from - long * 0.6), x + dx * from + dy * wide, y + dy * from - dx * wide)
    end
end

return KnightDraw

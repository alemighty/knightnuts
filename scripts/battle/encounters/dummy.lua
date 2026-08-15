local Dummy, super = Class(Encounter)

function Dummy:init()
    super.init(self)

    -- Text displayed at the bottom of the screen at the start of the encounter
    self.text = "* Your final encounter."

    -- Battle music ("battle" is rude buster)
    self.music = "knightbattle1demo"
    -- Enables the purple grid battle background
    self.background = false

    -- Add the dummy enemy to the encounter
    self:addEnemy("knight")

    --- Uncomment this line to add another!
    --self:addEnemy("dummy")
end

return Dummy

local Dummy, super = Class(EnemyBattler)

function Dummy:init()
    super.init(self)




    
    -- Enemy name
    self.name = "The Roaring Knight"
    -- Sets the actor, which handles the enemy's sprites (see scripts/data/actors/dummy.lua)
    self:setActor("knight")

    -- Enemy health
    self.max_health = 1350
    self.health = 1350
    -- Enemy attack (determines bullet damage)
    self.attack = 40
    -- Enemy defense (usually 0)
    self.defense = 30
    -- Enemy reward
    self.money = 100

    -- Mercy given when sparing this enemy before its spareable (20% for basic enemies)
    self.spare_points = 0

    -- The Knight's attacks (scripts/battle/waves/knight). See getNextWaves below for the order.
    self.waves = {
        "knight/quickdraw",
        "knight/fault_line",
        "knight/gauntlet",
        "knight/event_horizon",
        "knight/constellation",
        "knight/duel",
        "knight/blade_garden",
        "knight/midnight",
        "knight/colossus",
        "knight/the_stare",
        "knight/skyfall",
        "knight/rewind",
        "knight/ricochet",
        "knight/echoes",
        "knight/dark_fountain"
    }
    self.wave_queue = {}

    -- Dialogue randomly displayed in the enemy's speech bubble
    self.dialogue = {
        "..."
    }

    -- Check text (automatically has "ENEMY NAME - " at the start)
    self.check = {
        " You tried to check the enemy.",
        "* But you couldn't learn anything.",
    }

    -- Text randomly displayed at the bottom of the screen each turn
    self.text = {
        "* The Knight stares at you with an intent you've never seen before.",
        "* Your hands tremble lightly in fear, your mind spirals slightly at the situation in hand.",
        "* Your chest feels tight.",
        "* Your heartbeat becomes twisted.",
        "* You're able to make out that this is the definitive end.",
        "* It's now or never."
    }
    -- Text displayed at the bottom of the screen when the enemy has low health
    self.low_health_text = "* The dummy looks like it's\nabout to fall over."

    -- Register act called "Smile"
    self:registerAct("Smile")
    -- Register party act with Ralsei called "Tell Story"
    -- (second argument is description, usually empty)
    self:registerAct("Tell Story", "", {"ralsei"})
end

--- Shuffles the attacks like a deck of cards: every one of them comes up before any of them comes back.
function Dummy:getNextWaves()
    if self.wave_override then
        return super.getNextWaves(self)
    end
    if #self.wave_queue == 0 then
        self.wave_queue = TableUtils.shuffle(TableUtils.copy(self.waves))
        -- the last one of the old deck shouldn't open the new one (attacks are taken from the end)
        if self.wave_queue[#self.wave_queue] == self.last_wave then
            table.insert(self.wave_queue, 1, table.remove(self.wave_queue))
        end
    end
    self.last_wave = table.remove(self.wave_queue)
    return { self.last_wave }
end

function Dummy:onAct(battler, name)
    if name == "Smile" then
        -- Give the enemy 100% mercy
        self:addMercy(100)
        -- Change this enemy's dialogue for 1 turn
        self.dialogue_override = "... ^^"
        -- Act text (since it's a list, multiple textboxes)
        return {
            "* You smile.[wait:5]\n* The dummy smiles back.",
            "* It seems the dummy just wanted\nto see you happy."
        }

    elseif name == "Tell Story" then
        -- Loop through all enemies
        for _, enemy in ipairs(Game.battle.enemies) do
            -- Make the enemy tired
            enemy:setTired(true)
        end
        return "* You and Ralsei told the dummy\na bedtime story.\n* The enemies became [color:blue]TIRED[color:reset]..."

    elseif name == "Standard" then --X-Action
        -- Give the enemy 50% mercy
        self:addMercy(50)
        if battler.chara.id == "ralsei" then
            -- R-Action text
            return "* Ralsei bowed politely.\n* The dummy spiritually bowed\nin return."
        elseif battler.chara.id == "susie" then
            -- S-Action: start a cutscene (see scripts/battle/cutscenes/dummy.lua)
            Game.battle:startActCutscene("dummy", "susie_punch")
            return
        else
            -- Text for any other character (like Noelle)
            return "* "..battler.chara:getName().." straightened the\ndummy's hat."
        end
    end

    -- If the act is none of the above, run the base onAct function
    -- (this handles the Check act)
    return super.onAct(self, battler, name)
end

return Dummy
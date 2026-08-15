local actor, super = Class(Actor, "knight")

function actor:init()
    super.init(self)

    -- Display name (optional)
    self.name = "Knight"

    -- Width and height for this actor, used to determine its center
    self.width = 52
    self.height = 65

    -- Hitbox for this actor in the overworld (optional, uses width and height by default)
    self.hitbox = {15, 55, 25, 18}

    self.soul_offset = {self.width/2, self.height/2}
    self.monster_soul = true

    -- Color for this actor used in outline areas (optional, defaults to red)
    self.color = {1, 1, 1}

    -- Whether this actor flips horizontally (optional, values are "right" or "left", indicating the flip direction)
    self.flip = nil

    -- Path to this actor's sprites (defaults to "")
    self.path = "party/knight/dark"
    -- This actor's default sprite or animation, relative to the path (defaults to "")
    self.default = "walk"

    -- Sound to play when this actor speaks (optional)
    self.voice = "knight"
    -- Path to this actor's portrait for dialogue (optional)
    self.portrait_path = nil
    -- Offset position for this actor's portrait (optional)
    self.portrait_offset = nil

    -- Whether this actor as a follower will blush when close to the player
    self.can_blush = false

    -- Table of talk sprites and their talk speeds (default 0.25)
    self.talk_sprites = {}

    -- Table of sprite animations
    self.animations = {
        -- Looping animation with 0.25 seconds between each frame
        -- (even though there's only 1 idle frame)
        ["idle"] = {"idle_sword", 0.25, true},
        ["down_beckon"] = {"down_beckon", 0.25, true},
        ["down_slash"] = {"down_slash", 0.15, false, next="down_slash_5"},
        ["faceaway_turning"] = {"faceaway_turning", 0.15, false, next="droop"},
        ["faceaway_turning_high"] = {"faceaway_turning_high", 0.15, false, next="droop_high"},
        ["lift_head"] = {"lift_head", 0.25, false},
        ["droop"] = {"droop", 0.25, true},
        ["droop_high"] = {"droop_high", 0.25, true},

        ["battle/idle"]         = {"battle/idle_sword", 0.2, true},

        ["battle/attack"]       = {"battle/attack", 1/15, false},
        ["battle/act"]          = {"battle/act", 1/15, false},
        ["battle/spell"]        = {"battle/spell", 1/60, false},
        ["battle/item"]         = {"battle/item", 1/12, false, next="battle/idle"},
        ["battle/spare"]        = {"battle/act", 1/15, false, next="battle/idle"},

        ["battle/attack_ready"] = {"battle/attackready", 0.2, false},
        ["battle/act_ready"]    = {"battle/actready", 0.05, false},
        ["battle/spell_ready"]  = {"battle/spellready", 0.2, false},
        ["battle/item_ready"]   = {"battle/itemready", 0.05, false},
        ["battle/defend_ready"] = {"battle/defend", 1/15, false},

        ["battle/act_end"]      = {"battle/actend", 1/15, false, next="battle/idle"},

        ["battle/hurt"]         = {"battle/hurt", 1/15, true, temp=true, duration=0.5},
        ["battle/defeat"]       = {"battle/defeat", 1/8, false},

        ["battle/transition"]   = {"walk/right_1", 1/15, false},
        ["battle/intro"]        = {"battle/down_slash", 1/15, false},
        ["battle/victory"]      = {"battle/turnaround", 1/10, false},
    }

    -- Table of sprite offsets (indexed by sprite name)
    self.offsets = {
        -- Since the width and height is the idle sprite size, the offset is 0,0
        ["walk/down"] = {2, 0},
        ["walk/up"] = {5, 0},
        ["walk/left"] = {0, 0},
        ["walk/right"] = {0, 0},
        ["idle"] = {0, 0},
        ["idle_sword"] = {-14, 0},
        ["faceaway_turning"] = {-6, -6},
        ["down_beckon"] = {0, -6},

        -- Battle offsets (forced to 0,0 so they stay correct)
        ["battle/idle_sword"] = {0, 0},
        ["battle/defend"] = {0, 0},
        ["battle/item"] = {0, 0},
        ["battle/itemready"] = {0, 0},
        ["battle/down_slash"] = {0, 0},
        ["battle/spellready"] = {0, 0},
        ["battle/spell"] = {0, 0},
        ["battle/act"] = {0, 0},
        ["battle/actready"] = {0, 0},
        ["battle/actend"] = {0, 0},
        ["battle/turnaround"] = {0, 0},
        ["battle/attackready"] = {0, 0},
        ["battle/attack"] = {0, 0},
        ["battle/hurt"] = {0, 0},
        ["battle/defeat"] = {0, 0},
    }
end

function actor:onSpriteUpdate(sprite)
    local character = sprite.parent

    sprite.img_timer = (sprite.img_timer or 0) + DTMULT
    sprite.y = math.sin(Kristal.getTime() * 3 + 1) * 2
    
    if sprite.img_timer < 7 then return end
    sprite.img_timer = 0

    if sprite and not (character.is_down or character.sleeping) then
        if sprite.visible then
            local img = AfterImage(sprite, 0.8, 0.009)
            img.alpha = 0.6
            img.physics.direction = (character:includes(Character) and character.facing == "left") and 0 or math.rad(180)
            img.physics.speed = 1
            sprite.parent:addChild(img)
            img.debug_select = false
        end
    end
end

return actor
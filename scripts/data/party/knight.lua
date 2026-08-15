local character, super = Class(PartyMember, "knight")

function character:init()
    super.init(self)

    -- Display name
    self.name = "Knight"

    -- Actor (handles overworld/battle sprites)
    self:setActor("knight")

    self.level = Game.chapter
    self.title = "Lost Girl\nBeing of\npure darkness."

    self.soul_priority = 1
    self.soul_color = {1, 1, 1}

    self.has_act = false
    self.has_spells = true

    self:addSpell("swoon")

    self.has_xact = true
    self.xact_name = "K-Action"

    if Game.chapter == 1 then
        self.health = 750
    else
        self.health = 750
    end

    -- Base stats (saved to the save file)
    if Game.chapter == 1 then
        self.stats = {
            health = 750,
            attack = 35,
            defense = 60,
            magic = 25
        }
    else
        self.stats = {
            health = 750,
            attack = 35,
            defense = 60,
            magic = 25
        }
    end
    -- Max stats from level-ups
    if Game.chapter == 1 then
        self.max_stats = {
            health = 750
        }
    else
        self.max_stats = {
            health = 750
        }
    end

    self.weapon_icon = "ui/menu/equip/katana"

    -- Equipment (saved to the save file)
    -- self:setWeapon("wood_rapier")
    if Game.chapter >= 2 then
        -- self:setArmor(1, "amber_card")
        -- self:setArmor(2, "amber_card")
    end

    self:setWeapon("black_blade")

    self.lw_weapon_default = "light/pencil"
    self.lw_armor_default = "light/bandage"





    -- Character color (for action box outline and hp bar)
    self.color = {1, 1, 1}
    -- Damage color (for the number when attacking enemies) (defaults to the main color)
    self.dmg_color = {1, 1, 1}
    -- Attack bar color (for the target bar used in attack mode) (defaults to the main color)
    self.attack_bar_color = {0.7, 0.7, 0.7}
    -- Attack box color (for the attack area in attack mode) (defaults to darkened main color)
    self.attack_box_color = {1, 1, 1}
    self.xact_color = {1, 1, 1}

    self.menu_icon = "party/knight/head"
    self.head_icons = "party/knight/icon"
    self.name_sprite = "party/knight/name"

    self.attack_sprite = "effects/attack/cut"
    self.attack_sound = "laz_c"
    self.attack_pitch = 1

    self.battle_offset = {-2, -1}
    self.head_icon_offset = nil
    self.menu_icon_offset = nil

    self.gameover_message = nil
end

function character:onPowerSelect(menu)
    if Utils.random() < ((Game.chapter == 1) and 0.02 or 0.04) then
        menu.kris_dog = true
    else
        menu.kris_dog = false
    end
end

function character:drawPowerStat(index, x, y, menu)
    if index == 1 and menu.kris_dog then
        local frames = Assets.getFrames("misc/dog_sleep")
        local frame = math.floor(Kristal.getTime()) % #frames + 1
        love.graphics.print("Dog:", x, y)
        love.graphics.draw(frames[frame], x+120, y+5, 0, 2, 2)
        return true
    elseif index == 3 then
        local icon = Assets.getTexture("ui/menu/icon/fire")
        love.graphics.draw(icon, x-26, y+6, 0, 2, 2)
        love.graphics.print("Guts:", x, y)

        love.graphics.draw(icon, x+90, y+6, 0, 2, 2)
        if Game.chapter >= 2 then
            love.graphics.draw(icon, x+110, y+6, 0, 2, 2)
        end
        return true
    end
end



return character
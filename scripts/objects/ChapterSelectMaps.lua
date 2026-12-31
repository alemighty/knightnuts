--- The chapter select library opens chapters that are separate projects (the "mod" value of a chapter).
--- This lets a chapter in mod.json also open a room of this project: give it "map", and optionally "marker".
--- (It's in objects/ and not hooks/ because hooks load before the library's own classes exist.)
---@class ChapterSelect : ChapterSelect
local ChapterSelect, super = HookSystem.hookScript("ChapterSelect")

function ChapterSelect:handleChapter(position)
    if not self.chapters[position].map then
        return super.handleChapter(self, position)
    end
    Assets.playSound("ui_select")
    self.state = "CHAPTER"      -- the library's own Play / Do Not question
end

function ChapterSelect:startEnterChapter(chapter)
    if not chapter.map then
        return super.startEnterChapter(self, chapter)
    end
    Assets.playSound("ui_spooky_action")
    Game.world:closeMenu()
    Game.world.can_open_menu = true     -- the menu's own room had turned this off
    Game.world:mapTransition(chapter.map, chapter.marker or "spawn")
end

return ChapterSelect

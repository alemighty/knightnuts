--- The cyan SOUL library slows the whole battle down whenever the player parries, with a countdown and a dark
--- screen. This switches that off everywhere; parrying itself works as before.
local CyanSoulNoSlowMotion, super = HookSystem.hookScript("CyanSoul")

function CyanSoulNoSlowMotion:startPatience() end

return CyanSoulNoSlowMotion

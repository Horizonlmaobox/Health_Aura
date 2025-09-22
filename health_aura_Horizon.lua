-- health_aura_neon.lua
-- Neon glowing health aura around crosshair

local useHpColor = true
local baseColor = {255, 50, 50}
local pulseSpeed = 6
local pulseAmp = 8
local maxRadius = 120
local minRadius = 40
local baseAlpha = 180
local outlineThickness = 3  -- how many layered outlines to draw

local function clamp(v,a,b) return math.max(a, math.min(b,v)) end

local function hpColor(hpRatio)
    -- green -> yellow -> red
    if hpRatio >= 0.5 then
        -- 50%..100% : green (50,255,50) to yellow (255,255,50)
        local t = (hpRatio - 0.5) * 2
        local r = math.floor(50 + (205 * (1 - t)) + 0.5)
        local g = 255
        return r, g, 50
    else
        -- 0%..50% : yellow (255,255,50) to red (255,50,50)
        local t = hpRatio * 2
        local r = 255
        local g = math.floor(50 + (205 * t) + 0.5)
        return r, g, 50
    end
end

local function drawHealthAura()
    local me = entities.GetLocalPlayer()
    if not me or not me:IsAlive() then return end

    local health = me:GetHealth() or 0
    local maxHealth = me:GetMaxHealth() or 100
    if maxHealth <= 0 then return end

    local sw, sh = draw.GetScreenSize()
    local cx, cy = math.floor(sw/2), math.floor(sh/2)

    local hpRatio = clamp(health/maxHealth, 0, 1)
    local baseRadius = minRadius + (maxRadius - minRadius) * hpRatio
    local pulse = math.sin(globals.RealTime() * pulseSpeed) * pulseAmp
    local radius = math.floor(baseRadius + pulse + 0.5)

    local alpha = math.floor(baseAlpha * (0.6 + 0.4 * hpRatio) + 0.5)
    alpha = clamp(alpha, 20, 255)

    local r,g,b
    if useHpColor then
        r,g,b = hpColor(hpRatio)
    else
        r,g,b = baseColor[1], baseColor[2], baseColor[3]
    end

    -- Neon glow effect: multiple outlined circles
    for i=1, outlineThickness do
        local rad = radius + i
        draw.OutlinedCircle(cx, cy, rad, 64)  -- 64 segments = smooth circle
        draw.Color(r, g, b, alpha - (i*20))   -- fade glow outward
    end

    -- Main core aura
    draw.ColoredCircle(cx, cy, radius, r, g, b, alpha)
end

callbacks.Register("Draw", "DrawHealthAura_Neon", drawHealthAura)

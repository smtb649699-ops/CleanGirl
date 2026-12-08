--==================================================
-- FPS BOOSTER | EXTREME POTATO MODE
-- EXECUTOR SIDE
--==================================================

local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")

local ENV = (getgenv and getgenv()) or _G

-- CLEANUP PREVIOUS INSTANCE
if ENV.FPS_BOOSTER_CONNECTION then
    ENV.FPS_BOOSTER_CONNECTION:Disconnect()
    ENV.FPS_BOOSTER_CONNECTION = nil
end

ENV.FPS_BOOSTER_ENABLED = true

local CONFIG = {
    GraySky = true,
    AntiShaders = true,
    RemoveParticles = true,
    RemoveTextures = true,
    SimplifyMaterials = true,
    RemoveGrass = true,
    DisableShadows = true,
}

--==================================================
-- LIGHTING
--==================================================

Lighting.GlobalShadows = false
Lighting.Brightness = 1
Lighting.ExposureCompensation = 0
Lighting.EnvironmentDiffuseScale = 0
Lighting.EnvironmentSpecularScale = 0

Lighting.Ambient = Color3.fromRGB(145, 145, 145)
Lighting.OutdoorAmbient = Color3.fromRGB(145, 145, 145)

if CONFIG.GraySky then
    Lighting.FogColor = Color3.fromRGB(145, 145, 145)
    Lighting.FogStart = 0
    Lighting.FogEnd = 100000
end

--==================================================
-- ANTI SHADERS
--==================================================

if CONFIG.AntiShaders then
    for _, obj in ipairs(Lighting:GetChildren()) do
        if obj:IsA("PostEffect") then
            obj.Enabled = false
        end
    end
end

--==================================================
-- GRAY SKY
--==================================================

if CONFIG.GraySky then
    for _, obj in ipairs(Lighting:GetChildren()) do
        if obj:IsA("Sky") then
            obj:Destroy()
        end
    end

    Instance.new("Sky", Lighting)
end

--==================================================
-- TERRAIN
--==================================================

local Terrain = Workspace:FindFirstChildOfClass("Terrain")

if Terrain then
    Terrain.Decoration = false
    Terrain.WaterWaveSize = 0
    Terrain.WaterWaveSpeed = 0
    Terrain.WaterReflectance = 0
end

--==================================================
-- VISUAL OPTIMIZATION
--==================================================

local REMOVE_CLASSES = {
    ParticleEmitter = true,
    Trail = true,
    Beam = true,
    Smoke = true,
    Fire = true,
    Sparkles = true,
}

local optimized = 0

local function optimize(obj)
    if not ENV.FPS_BOOSTER_ENABLED then
        return
    end

    if CONFIG.RemoveParticles and REMOVE_CLASSES[obj.ClassName] then
        obj:Destroy()
        optimized += 1
        return
    end

    if obj:IsA("BasePart") then
        obj.CastShadow = false
        obj.Reflectance = 0

        if CONFIG.SimplifyMaterials then
            obj.Material = Enum.Material.SmoothPlastic
        end

        if obj:IsA("MeshPart") and CONFIG.RemoveTextures then
            obj.TextureID = ""
        end

        optimized += 1
        return
    end

    if CONFIG.RemoveTextures then
        if obj:IsA("Decal")
        or obj:IsA("Texture")
        or obj:IsA("SurfaceAppearance") then
            obj:Destroy()
            optimized += 1
        end
    end
end

--==================================================
-- EXISTING OBJECTS
--==================================================

for _, obj in ipairs(Workspace:GetDescendants()) do
    pcall(optimize, obj)
end

--==================================================
-- NEW OBJECTS
--==================================================

ENV.FPS_BOOSTER_CONNECTION = Workspace.DescendantAdded:Connect(function(obj)
    task.defer(function()
        if obj.Parent and ENV.FPS_BOOSTER_ENABLED then
            pcall(optimize, obj)
        end
    end)
end)

--==================================================
-- GARBAGE COLLECTOR
--==================================================

pcall(function()
    collectgarbage("collect")
end)

--==================================================
-- STATUS
--==================================================

print("================================")
print("[FPS BOOSTER] EXTREME MODE")
print("[FPS BOOSTER] Gray sky: ON")
print("[FPS BOOSTER] Anti shaders: ON")
print("[FPS BOOSTER] Grass decoration: OFF")
print("[FPS BOOSTER] Garbage collection: DONE")
print("[FPS BOOSTER] Optimized: " .. optimized)
print("================================")
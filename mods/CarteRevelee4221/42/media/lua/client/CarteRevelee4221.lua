require "ISUI/Maps/ISWorldMap"
require "ISUI/Maps/ISMiniMap"

local function shouldRevealMap()
    local mapSettings = SandboxVars and SandboxVars.Map
    return isClient() and mapSettings and mapSettings.MapAllKnown == true
end

local showWorldMap = ISWorldMap.ShowWorldMap

function ISWorldMap.ShowWorldMap(...)
    showWorldMap(...)

    local worldMap = ISWorldMap_instance
    if shouldRevealMap() and worldMap and worldMap:isVisible() then
        worldMap:setHideUnvisitedAreas(false)
    end
end

local initMiniMap = ISMiniMap.InitPlayer

function ISMiniMap.InitPlayer(...)
    local miniMap = initMiniMap(...)
    if shouldRevealMap() and miniMap then
        miniMap.inner.mapAPI:setBoolean("HideUnvisited", false)
    end
    return miniMap
end

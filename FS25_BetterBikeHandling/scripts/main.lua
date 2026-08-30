-- Installs BetterBikeHandling only on vehicle types using GIANTS' Motorbike specialization.

local BetterBikeHandlingInstaller = {}
local MOD_NAME = g_currentModName or "FS25_BetterBikeHandling"
local MOD_VERSION = "0.1.0.16"
local SPECIALIZATION_NAME = MOD_NAME .. ".betterBikeHandling"

local function logInfo(message, ...)
    Logging.info("[BetterBikeHandling] " .. string.format(message, ...))
end

function BetterBikeHandlingInstaller.install(typeManager)
    if typeManager == nil or typeManager.typeName ~= "vehicle" then
        return
    end

    if g_specializationManager == nil then
        logInfo("Specialization manager unavailable; installation skipped")
        return
    end

    local specialization = g_specializationManager:getSpecializationObjectByName(SPECIALIZATION_NAME)
    if specialization == nil then
        logInfo("Specialization '%s' unavailable during validation", SPECIALIZATION_NAME)
        return
    end

    local added = 0
    local failed = 0

    for typeName, typeDef in pairs(typeManager.types) do
        local specializations = typeDef.specializations
        local isMotorbike = SpecializationUtil.hasSpecialization(Motorbike, specializations)
        local isDrivable = SpecializationUtil.hasSpecialization(Drivable, specializations)
        local isMotorized = SpecializationUtil.hasSpecialization(Motorized, specializations)
        local hasWheels = SpecializationUtil.hasSpecialization(Wheels, specializations)
        local alreadyAdded = typeDef.specializationsByName ~= nil
            and typeDef.specializationsByName[SPECIALIZATION_NAME] ~= nil

        if isMotorbike and isDrivable and isMotorized and hasWheels and not alreadyAdded then
            if typeManager:addSpecialization(typeName, SPECIALIZATION_NAME) then
                added = added + 1
                logInfo("Enabled for vehicle type '%s'", typeName)
            else
                failed = failed + 1
            end
        end
    end

    logInfo("Version %s installed on %d motorbike vehicle types (%d failed)", MOD_VERSION, added, failed)
end

TypeManager.validateTypes = Utils.prependedFunction(
    TypeManager.validateTypes,
    BetterBikeHandlingInstaller.install
)

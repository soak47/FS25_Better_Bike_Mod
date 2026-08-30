--[[
    FS25 Better Bike Handling v0.1.0.16

    Phase 1 is deliberately conservative:
      * It attaches only to GIANTS Motorbike vehicle types.
      * Physics torque is applied only by the server to a player-controlled bike.
      * Air control and wheelie/slide assists are capped and easy to tune.
      * Crash severity is diagnostics-only; no rider ejection occurs yet.
]]

BetterBikeHandling = {}

BetterBikeHandling.VERSION = "0.1.0.16"
BetterBikeHandling.MOD_NAME = g_currentModName or "FS25_BetterBikeHandling"
BetterBikeHandling.SPEC_NAME = "spec_" .. BetterBikeHandling.MOD_NAME .. ".betterBikeHandling"

-- The Aprilia reports about 0.36 tonnes while mounted in-game. Use the live
-- mounted mass as the baseline so rider/vehicle aggregation does not multiply
-- every assist by nearly three.
BetterBikeHandling.REFERENCE_MASS_T = 0.360
BetterBikeHandling.MIN_MASS_SCALE = 0.70
BetterBikeHandling.MAX_MASS_SCALE = 1.80
BetterBikeHandling.AIRBORNE_DELAY_MS = 90
BetterBikeHandling.AIR_PITCH_TORQUE = 0.022
BetterBikeHandling.AIR_ROLL_TORQUE = 0.030
BetterBikeHandling.AIR_ROLL_MAX_TORQUE = 0.080
BetterBikeHandling.AIR_INPUT_TAP_DURATION_MS = 180
BetterBikeHandling.AIR_PITCH_TAP_EXTRA_TORQUE = 0.008
BetterBikeHandling.AIR_ROLL_TAP_EXTRA_TORQUE = 0.010
BetterBikeHandling.AIR_PITCH_DAMPING = 0.0035
BetterBikeHandling.AIR_ROLL_DAMPING = 0.005
BetterBikeHandling.AIR_YAW_DAMPING = 0.002
BetterBikeHandling.BACKFLIP_RAMP_START_MS = 120
BetterBikeHandling.BACKFLIP_RAMP_FULL_MS = 700
BetterBikeHandling.BACKFLIP_EXTRA_TORQUE = 0.060
BetterBikeHandling.BACKFLIP_MAX_TORQUE = 0.080
BetterBikeHandling.AIR_ROLL_RECOVERY_START_ANGLE = math.rad(55)
BetterBikeHandling.AIR_ROLL_RECOVERY_FULL_ANGLE = math.rad(100)
BetterBikeHandling.AIR_ROLL_RECOVERY_STIFFNESS = 0.030
BetterBikeHandling.GROUND_LEAN_START_SPEED_KMH = 4
BetterBikeHandling.GROUND_LEAN_FULL_SPEED_KMH = 45
BetterBikeHandling.GROUND_LEAN_MAX_ANGLE = math.rad(34)
BetterBikeHandling.GROUND_LEAN_STIFFNESS = 0.105
BetterBikeHandling.GROUND_LEAN_DAMPING = 0.018
BetterBikeHandling.GROUND_LEAN_MAX_TORQUE = 0.052
BetterBikeHandling.STEERING_REDUCTION_START_KMH = 20
BetterBikeHandling.STEERING_REDUCTION_FULL_KMH = 70
BetterBikeHandling.STEERING_MIN_SCALE = 0.48
BetterBikeHandling.LANDING_ASSIST_HEIGHT_M = 2.4
BetterBikeHandling.LANDING_ASSIST_DURATION_MS = 900
BetterBikeHandling.LANDING_ROLL_STIFFNESS = 0.008
BetterBikeHandling.LANDING_GROUND_STIFFNESS_FACTOR = 0.10
BetterBikeHandling.LANDING_PITCH_DAMPING = 0.0025
BetterBikeHandling.LANDING_ROLL_DAMPING = 0.016
BetterBikeHandling.LANDING_YAW_DAMPING = 0.001
BetterBikeHandling.LANDING_MAX_TORQUE = 0.050
BetterBikeHandling.LANDING_MOMENTUM_DURATION_MS = 500
BetterBikeHandling.LANDING_MOMENTUM_INITIAL_FACTOR = 0.72
BetterBikeHandling.LANDING_MOMENTUM_TARGET_FACTOR = 0.88
BetterBikeHandling.LANDING_MOMENTUM_MAX_PITCH = math.rad(35)
BetterBikeHandling.LANDING_MOMENTUM_MAX_ROLL = math.rad(40)
BetterBikeHandling.VISUAL_LEAN_MAX_ANGLE = math.rad(38)
BetterBikeHandling.VISUAL_LEAN_RATE_PER_MS = math.rad(105) * 0.001
BetterBikeHandling.WHEELIE_TORQUE = 0.650
BetterBikeHandling.WHEELIE_INIT_PULSE_MS = 1100
BetterBikeHandling.WHEELIE_BALANCE_PULSE_MS = 240
BetterBikeHandling.WHEELIE_PULSE_ATTACK_MS = 70
BetterBikeHandling.WHEELIE_PULSE_RELEASE_MS = 80
BetterBikeHandling.WHEELIE_MODE_TIMEOUT_MS = 1500
BetterBikeHandling.WHEELIE_RPM_MIN_FACTOR = 0.55
BetterBikeHandling.WHEELIE_RPM_BAND_RISE_START = 0.25
BetterBikeHandling.WHEELIE_RPM_BAND_PEAK_START = 0.45
BetterBikeHandling.WHEELIE_RPM_BAND_PEAK_END = 0.72
BetterBikeHandling.WHEELIE_RPM_BAND_FADE_END = 0.98
BetterBikeHandling.WHEELIE_RPM_BAND_MIN_FACTOR = 0.08
BetterBikeHandling.WHEELIE_KICK_MIN_COMMAND = 0.90
BetterBikeHandling.WHEELIE_KICK_END_ANGLE = math.rad(25)
BetterBikeHandling.WHEELIE_TOP_SPEED_KMH = 100
BetterBikeHandling.WHEELIE_TOP_SPEED_HOLD_MS = 2000
BetterBikeHandling.WHEELIE_TOP_SPEED_FADE_MS = 2200
BetterBikeHandling.WHEELIE_LIMIT_START_ANGLE = math.rad(25)
BetterBikeHandling.WHEELIE_MAX_ANGLE = math.rad(42)
BetterBikeHandling.WHEELIE_BALANCE_START_ANGLE = math.rad(24)
BetterBikeHandling.WHEELIE_BALANCE_TARGET_ANGLE = math.rad(34)
BetterBikeHandling.WHEELIE_BALANCE_SETTLE_ANGLE = math.rad(12)
BetterBikeHandling.WHEELIE_BALANCE_DAMPING = 0.280
BetterBikeHandling.WHEELIE_BALANCE_STIFFNESS = 0.280
BetterBikeHandling.WHEELIE_RELEASE_SUPPORT_MS = 450
BetterBikeHandling.WHEELIE_FRONT_DOWN_ANGLE = math.rad(8)
BetterBikeHandling.WHEELIE_FRONT_DOWN_EXIT_MS = 900
BetterBikeHandling.WHEELIE_STABILIZE_START_ANGLE = math.rad(29)
BetterBikeHandling.WHEELIE_STABILIZE_FULL_ANGLE = math.rad(34)
BetterBikeHandling.WHEELIE_STABILIZE_TARGET_ANGLE = math.rad(36)
BetterBikeHandling.WHEELIE_STABILIZE_DAMPING = 0.120
BetterBikeHandling.WHEELIE_STABILIZE_STIFFNESS = 0.500
BetterBikeHandling.WHEELIE_LIMIT_DAMPING = 0.140
BetterBikeHandling.WHEELIE_LIMIT_STIFFNESS = 0.450
BetterBikeHandling.WHEELIE_MIN_SPEED_KMH = 0
BetterBikeHandling.WHEELIE_FULL_SPEED_KMH = 8
BetterBikeHandling.WHEELIE_MAX_SPEED_KMH = 108
BetterBikeHandling.SLIDE_YAW_TORQUE = 0.032
BetterBikeHandling.SLIDE_MIN_SPEED_KMH = 8
BetterBikeHandling.SLIDE_FULL_SPEED_KMH = 35
BetterBikeHandling.CRASH_DELTA_V_START = 2.5
BetterBikeHandling.CRASH_DELTA_V_FULL = 11.0
BetterBikeHandling.CRASH_SCORE_DECAY_PER_SEC = 30
BetterBikeHandling.DEBUG_LOG_INTERVAL_MS = 5000

local abs = math.abs
local max = math.max
local min = math.min
local sqrt = math.sqrt

local function clamp(value, low, high)
    return max(low, min(high, value))
end

local function getMassTonnes(vehicle)
    if vehicle.getTotalMass ~= nil then
        local ok, mass = pcall(vehicle.getTotalMass, vehicle, true)
        if ok and type(mass) == "number" and mass > 0 then
            return mass
        end
    end

    if vehicle.components ~= nil and vehicle.components[1] ~= nil then
        local mass = getMass(vehicle.components[1].node)
        if type(mass) == "number" and mass > 0 then
            return mass
        end
    end

    return BetterBikeHandling.REFERENCE_MASS_T
end

local function getPhysicsNode(vehicle)
    if vehicle.components ~= nil and vehicle.components[1] ~= nil then
        return vehicle.components[1].node
    end
    return vehicle.rootNode
end

local function getContactCount(vehicle)
    local wheelsSpec = vehicle.spec_wheels
    if wheelsSpec == nil or wheelsSpec.wheels == nil then
        return 0, 0
    end

    local contacts = 0
    for _, wheel in ipairs(wheelsSpec.wheels) do
        if wheel.physics ~= nil and wheel.physics.hasGroundContact then
            contacts = contacts + 1
        end
    end

    return contacts, #wheelsSpec.wheels
end

local function getLocalAngularVelocity(node)
    local worldX, worldY, worldZ = getAngularVelocity(node)
    if worldDirectionToLocal ~= nil then
        return worldDirectionToLocal(node, worldX, worldY, worldZ)
    end
    return worldX, worldY, worldZ
end

local function applyLocalTorque(node, localX, localY, localZ)
    local worldX, worldY, worldZ = localDirectionToWorld(node, localX, localY, localZ)
    addTorque(node, worldX, worldY, worldZ)
end

function BetterBikeHandling.prerequisitesPresent(specializations)
    return SpecializationUtil.hasSpecialization(Motorbike, specializations)
        and SpecializationUtil.hasSpecialization(Drivable, specializations)
        and SpecializationUtil.hasSpecialization(Motorized, specializations)
        and SpecializationUtil.hasSpecialization(Wheels, specializations)
end

function BetterBikeHandling.initSpecialization()
end

function BetterBikeHandling.registerFunctions(vehicleType)
end

function BetterBikeHandling.registerOverwrittenFunctions(vehicleType)
    SpecializationUtil.registerOverwrittenFunction(
        vehicleType,
        "updateVehiclePhysics",
        BetterBikeHandling.updateVehiclePhysics
    )
end

function BetterBikeHandling.registerEventListeners(vehicleType)
    SpecializationUtil.registerEventListener(vehicleType, "onLoad", BetterBikeHandling)
    SpecializationUtil.registerEventListener(vehicleType, "onDelete", BetterBikeHandling)
    SpecializationUtil.registerEventListener(vehicleType, "onLeaveVehicle", BetterBikeHandling)
    SpecializationUtil.registerEventListener(vehicleType, "onReadUpdateStream", BetterBikeHandling)
    SpecializationUtil.registerEventListener(vehicleType, "onWriteUpdateStream", BetterBikeHandling)
    SpecializationUtil.registerEventListener(vehicleType, "onUpdate", BetterBikeHandling)
    SpecializationUtil.registerEventListener(vehicleType, "onDraw", BetterBikeHandling)
    SpecializationUtil.registerEventListener(vehicleType, "onRegisterActionEvents", BetterBikeHandling)
end

function BetterBikeHandling:onLoad(savegame)
    local spec = self[BetterBikeHandling.SPEC_NAME]
    spec.inputDirtyFlag = self:getNextDirtyFlag()
    spec.actionEvents = {}
    spec.rearBrakeHeld = false
    spec.wheelieHeld = false
    spec.diagnosticsEnabled = true
    spec.airborneTimerMs = 0
    spec.isAirborne = false
    spec.wasAirborne = false
    spec.landingTimerMs = 0
    spec.landingRollAngle = 0
    spec.airborneForwardSpeed = 0
    spec.landingMomentumTargetSpeed = 0
    spec.landingMomentumTimerMs = 0
    spec.contactCount = 0
    spec.wheelCount = 0
    spec.massTonnes = getMassTonnes(self)
    spec.massScale = clamp(
        spec.massTonnes / BetterBikeHandling.REFERENCE_MASS_T,
        BetterBikeHandling.MIN_MASS_SCALE,
        BetterBikeHandling.MAX_MASS_SCALE
    )
    spec.localAngularX = 0
    spec.localAngularY = 0
    spec.localAngularZ = 0
    spec.rollAngle = 0
    spec.pitchAngle = 0
    spec.targetRollAngle = 0
    spec.rollRecoveryBlend = 0
    spec.backflipHoldMs = 0
    spec.backflipBlend = 0
    spec.airPitchInputDirection = 0
    spec.airRollInputDirection = 0
    spec.airPitchTapMs = 0
    spec.airRollTapMs = 0
    spec.wheelieHoldMs = 0
    spec.wheelieBlend = 0
    spec.wheelieLimitBlend = 0
    spec.wheelieBalanceBlend = 0
    spec.wheelieStabilizeBlend = 0
    spec.wheelieFrontDownLatched = false
    spec.wheelieFrontDownTimerMs = 0
    spec.wheelieWasHeld = false
    spec.throttleWasPressed = false
    spec.wheelieMode = false
    spec.wheelieModeTimerMs = 0
    spec.wheeliePulseMs = 0
    spec.wheeliePulseDurationMs = 0
    spec.wheeliePulseAgeMs = 0
    spec.wheelieRpmPercentage = 0
    spec.wheelieRpmBand = 0
    spec.wheelieThrottleHoldMs = 0
    spec.wheelieTopSpeedHoldMs = 0
    spec.wheelieTopSpeedFactor = 1
    spec.wheelieContinuousBlend = 0
    spec.wheelieLiftCommand = 0
    spec.visualLeanAngle = 0
    spec.requestedSteering = 0
    spec.steeringScale = 1
    spec.velocityY = 0
    spec.groundClearance = 1000
    spec.appliedPitchTorque = 0
    spec.appliedYawTorque = 0
    spec.appliedRollTorque = 0
    spec.previousVelocity = nil
    spec.deltaVelocity = 0
    spec.crashScore = 0
    spec.logTimerMs = 0

    Logging.info(
        "[BetterBikeHandling] Loaded %s: mass %.3f t, %d configured physics wheels",
        self:getFullName(),
        spec.massTonnes,
        self.spec_wheels ~= nil and #self.spec_wheels.wheels or 0
    )

    if DDPbodyRoll ~= nil and not BetterBikeHandling.DDP_WARNING_LOGGED then
        BetterBikeHandling.DDP_WARNING_LOGGED = true
        Logging.warning(
            "[BetterBikeHandling] DynamicDrive Pro body roll is active and rewrites vehicle root rotation; disable it for the first controlled bike test"
        )
    end
end

function BetterBikeHandling:onDelete()
    local spec = self[BetterBikeHandling.SPEC_NAME]
    if spec ~= nil and spec.actionEvents ~= nil then
        self:clearActionEventsTable(spec.actionEvents)
    end
end

function BetterBikeHandling:onLeaveVehicle(wasEntered)
    local spec = self[BetterBikeHandling.SPEC_NAME]
    if spec == nil then
        return
    end

    if spec.rearBrakeHeld or spec.wheelieHeld then
        spec.rearBrakeHeld = false
        spec.wheelieHeld = false
        self:raiseDirtyFlags(spec.inputDirtyFlag)
    end
    spec.airborneTimerMs = 0
    spec.isAirborne = false
    spec.wasAirborne = false
    spec.landingTimerMs = 0
    spec.landingRollAngle = 0
    spec.airborneForwardSpeed = 0
    spec.landingMomentumTargetSpeed = 0
    spec.landingMomentumTimerMs = 0
    spec.backflipHoldMs = 0
    spec.backflipBlend = 0
    spec.airPitchInputDirection = 0
    spec.airRollInputDirection = 0
    spec.airPitchTapMs = 0
    spec.airRollTapMs = 0
    spec.wheelieHoldMs = 0
    spec.wheelieBlend = 0
    spec.wheelieLimitBlend = 0
    spec.wheelieBalanceBlend = 0
    spec.wheelieStabilizeBlend = 0
    spec.wheelieFrontDownLatched = false
    spec.wheelieFrontDownTimerMs = 0
    spec.wheelieWasHeld = false
    spec.throttleWasPressed = false
    spec.wheelieMode = false
    spec.wheelieModeTimerMs = 0
    spec.wheeliePulseMs = 0
    spec.wheeliePulseDurationMs = 0
    spec.wheeliePulseAgeMs = 0
    spec.wheelieRpmPercentage = 0
    spec.wheelieRpmBand = 0
    spec.wheelieThrottleHoldMs = 0
    spec.wheelieTopSpeedHoldMs = 0
    spec.wheelieTopSpeedFactor = 1
    spec.wheelieContinuousBlend = 0
    spec.wheelieLiftCommand = 0
end

function BetterBikeHandling:onReadUpdateStream(streamId, timestamp, connection)
    local spec = self[BetterBikeHandling.SPEC_NAME]
    if streamReadBool(streamId) then
        spec.rearBrakeHeld = streamReadBool(streamId)
        spec.wheelieHeld = streamReadBool(streamId)
    end
end

function BetterBikeHandling:onWriteUpdateStream(streamId, connection, dirtyMask)
    local spec = self[BetterBikeHandling.SPEC_NAME]
    if streamWriteBool(streamId, bit32.band(dirtyMask, spec.inputDirtyFlag) ~= 0) then
        streamWriteBool(streamId, spec.rearBrakeHeld)
        streamWriteBool(streamId, spec.wheelieHeld)
    end
end

function BetterBikeHandling:setHeldInput(fieldName, isHeld)
    local spec = self[BetterBikeHandling.SPEC_NAME]
    if spec[fieldName] ~= isHeld then
        spec[fieldName] = isHeld
        self:raiseDirtyFlags(spec.inputDirtyFlag)
    end
end

function BetterBikeHandling.actionEventRearBrake(self, actionName, inputValue, callbackState, isAnalog)
    BetterBikeHandling.setHeldInput(self, "rearBrakeHeld", inputValue > 0.5)
end

function BetterBikeHandling.actionEventWheelie(self, actionName, inputValue, callbackState, isAnalog)
    BetterBikeHandling.setHeldInput(self, "wheelieHeld", inputValue > 0.5)
end

function BetterBikeHandling.actionEventToggleDiagnostics(self, actionName, inputValue, callbackState, isAnalog)
    local spec = self[BetterBikeHandling.SPEC_NAME]
    spec.diagnosticsEnabled = not spec.diagnosticsEnabled

    if g_currentMission ~= nil and g_currentMission.addIngameNotification ~= nil then
        g_currentMission:addIngameNotification(
            FSBaseMission.INGAME_NOTIFICATION_OK,
            string.format("Better Bike diagnostics: %s", spec.diagnosticsEnabled and "ON" or "OFF")
        )
    end
end

function BetterBikeHandling:onRegisterActionEvents(isActiveForInput, isActiveForInputIgnoreSelection)
    if not self.isClient then
        return
    end

    local spec = self[BetterBikeHandling.SPEC_NAME]
    self:clearActionEventsTable(spec.actionEvents)

    if not isActiveForInputIgnoreSelection or not self:getIsEntered() or self:getIsAIActive() then
        return
    end

    local _, actionEventId
    _, actionEventId = self:addActionEvent(
        spec.actionEvents,
        InputAction.BBH_REAR_BRAKE,
        self,
        BetterBikeHandling.actionEventRearBrake,
        false,
        false,
        true,
        true,
        nil
    )
    g_inputBinding:setActionEventTextVisibility(actionEventId, false)

    _, actionEventId = self:addActionEvent(
        spec.actionEvents,
        InputAction.BBH_WHEELIE,
        self,
        BetterBikeHandling.actionEventWheelie,
        false,
        false,
        true,
        true,
        nil
    )
    g_inputBinding:setActionEventTextVisibility(actionEventId, false)

    _, actionEventId = self:addActionEvent(
        spec.actionEvents,
        InputAction.BBH_TOGGLE_DIAGNOSTICS,
        self,
        BetterBikeHandling.actionEventToggleDiagnostics,
        false,
        true,
        false,
        true,
        nil
    )
    g_inputBinding:setActionEventTextPriority(actionEventId, GS_PRIO_LOW)
end

-- Route the custom Space input through FS25's existing wheel-brake calculation.
-- The stock Aprilia already configures its front brakeFactor at 0.5, leaving the
-- overlapping rear wheel shapes with stronger braking.
function BetterBikeHandling:updateVehiclePhysics(superFunc, axisForward, axisSide, doHandbrake, dt)
    local spec = self[BetterBikeHandling.SPEC_NAME]
    if spec ~= nil and self:getIsControlled() and not self:getIsAIActive() then
        spec.requestedSteering = axisSide

        local speedFactor = clamp(
            (abs(self:getLastSpeed()) - BetterBikeHandling.STEERING_REDUCTION_START_KMH)
                / (BetterBikeHandling.STEERING_REDUCTION_FULL_KMH - BetterBikeHandling.STEERING_REDUCTION_START_KMH),
            0,
            1
        )
        spec.steeringScale = 1 + (BetterBikeHandling.STEERING_MIN_SCALE - 1) * speedFactor
        axisSide = axisSide * spec.steeringScale

        if spec.rearBrakeHeld then
            -- GIANTS only applies doHandbrake while its automatic-brake path
            -- is active. Zero this physics-call throttle request so Space can
            -- engage the stock rear-heavy 1.0/0.5 rear/front brake split even
            -- when the player was still holding W.
            axisForward = 0
            doHandbrake = true
        end
    end
    return superFunc(self, axisForward, axisSide, doHandbrake, dt)
end

function BetterBikeHandling:updateCrashTelemetry(dt, physicsNode)
    local spec = self[BetterBikeHandling.SPEC_NAME]
    local velocityX, velocityY, velocityZ = getLinearVelocity(physicsNode)
    spec.velocityY = velocityY

    if spec.isAirborne then
        local forwardX, _, forwardZ = localDirectionToWorld(physicsNode, 0, 0, 1)
        local horizontalLength = sqrt(forwardX * forwardX + forwardZ * forwardZ)
        if horizontalLength > 0.001 then
            forwardX = forwardX / horizontalLength
            forwardZ = forwardZ / horizontalLength
            spec.airborneForwardSpeed = max(0, velocityX * forwardX + velocityZ * forwardZ)
        end
    end

    if spec.previousVelocity ~= nil then
        local deltaX = velocityX - spec.previousVelocity[1]
        local deltaY = velocityY - spec.previousVelocity[2]
        local deltaZ = velocityZ - spec.previousVelocity[3]
        spec.deltaVelocity = sqrt(deltaX * deltaX + deltaY * deltaY + deltaZ * deltaZ)

        local rawScore = clamp(
            (spec.deltaVelocity - BetterBikeHandling.CRASH_DELTA_V_START)
                / (BetterBikeHandling.CRASH_DELTA_V_FULL - BetterBikeHandling.CRASH_DELTA_V_START),
            0,
            1
        ) * 100
        spec.crashScore = max(
            rawScore,
            spec.crashScore - BetterBikeHandling.CRASH_SCORE_DECAY_PER_SEC * dt * 0.001
        )
    end

    spec.previousVelocity = {velocityX, velocityY, velocityZ}
end

function BetterBikeHandling:updateContactState(dt)
    local spec = self[BetterBikeHandling.SPEC_NAME]
    local wasAirborne = spec.isAirborne
    spec.contactCount, spec.wheelCount = getContactCount(self)

    if spec.contactCount == 0 then
        spec.airborneTimerMs = min(spec.airborneTimerMs + dt, 5000)
        spec.isAirborne = spec.airborneTimerMs >= BetterBikeHandling.AIRBORNE_DELAY_MS
    else
        spec.airborneTimerMs = 0
        spec.isAirborne = false
        if wasAirborne then
            spec.landingTimerMs = BetterBikeHandling.LANDING_ASSIST_DURATION_MS
            spec.landingRollAngle = clamp(spec.rollAngle, -math.rad(45), math.rad(45))
            spec.landingMomentumTargetSpeed = spec.airborneForwardSpeed
            spec.landingMomentumTimerMs = BetterBikeHandling.LANDING_MOMENTUM_DURATION_MS
        end
    end
    spec.wasAirborne = wasAirborne
end

function BetterBikeHandling:updateOrientation(physicsNode)
    local spec = self[BetterBikeHandling.SPEC_NAME]
    local forwardX, forwardY, forwardZ = localDirectionToWorld(physicsNode, 0, 0, 1)
    local _, rightY, _ = localDirectionToWorld(physicsNode, 1, 0, 0)
    local _, upY, _ = localDirectionToWorld(physicsNode, 0, 1, 0)
    spec.pitchAngle = math.atan2(forwardY, sqrt(forwardX * forwardX + forwardZ * forwardZ))
    spec.rollAngle = math.atan2(rightY, upY)

    local x, y, z = getWorldTranslation(physicsNode)
    if g_currentMission ~= nil
        and g_currentMission.terrainRootNode ~= nil
        and getTerrainHeightAtWorldPos ~= nil then
        local terrainY = getTerrainHeightAtWorldPos(g_currentMission.terrainRootNode, x, y, z)
        spec.groundClearance = max(0, y - terrainY)
    else
        spec.groundClearance = 1000
    end
end

function BetterBikeHandling:applyLandingMomentum(physicsNode, dt)
    local spec = self[BetterBikeHandling.SPEC_NAME]
    if spec.rearBrakeHeld then
        spec.landingMomentumTimerMs = 0
        spec.landingMomentumTargetSpeed = 0
        return
    end
    if spec.landingMomentumTimerMs <= 0
        or spec.landingMomentumTargetSpeed <= 0 then
        return
    end

    if abs(spec.pitchAngle) > BetterBikeHandling.LANDING_MOMENTUM_MAX_PITCH
        or abs(spec.rollAngle) > BetterBikeHandling.LANDING_MOMENTUM_MAX_ROLL then
        spec.landingMomentumTimerMs = 0
        spec.landingMomentumTargetSpeed = 0
        return
    end

    local progress = 1 - spec.landingMomentumTimerMs
        / BetterBikeHandling.LANDING_MOMENTUM_DURATION_MS
    local targetFactor = BetterBikeHandling.LANDING_MOMENTUM_INITIAL_FACTOR
        + (BetterBikeHandling.LANDING_MOMENTUM_TARGET_FACTOR
            - BetterBikeHandling.LANDING_MOMENTUM_INITIAL_FACTOR) * progress
    local minimumForwardSpeed = spec.landingMomentumTargetSpeed * targetFactor

    local velocityX, velocityY, velocityZ = getLinearVelocity(physicsNode)
    local forwardX, _, forwardZ = localDirectionToWorld(physicsNode, 0, 0, 1)
    local horizontalLength = sqrt(forwardX * forwardX + forwardZ * forwardZ)
    if horizontalLength > 0.001 then
        forwardX = forwardX / horizontalLength
        forwardZ = forwardZ / horizontalLength
        local currentForwardSpeed = velocityX * forwardX + velocityZ * forwardZ
        if currentForwardSpeed >= 0 and currentForwardSpeed < minimumForwardSpeed then
            local restoredSpeed = minimumForwardSpeed - currentForwardSpeed
            setLinearVelocity(
                physicsNode,
                velocityX + forwardX * restoredSpeed,
                velocityY,
                velocityZ + forwardZ * restoredSpeed
            )
        end
    end

    spec.landingMomentumTimerMs = max(0, spec.landingMomentumTimerMs - dt)
    if spec.landingMomentumTimerMs <= 0 then
        spec.landingMomentumTargetSpeed = 0
    end
end

function BetterBikeHandling:updateVisualLean(dt)
    local spec = self[BetterBikeHandling.SPEC_NAME]
    local motorbikeSpec = self.spec_motorbike
    if motorbikeSpec == nil or motorbikeSpec.tilt == nil or motorbikeSpec.tilt.node == nil then
        return
    end

    local speedKmh = abs(self:getLastSpeed())
    local targetAngle
    if speedKmh < 0.5 then
        targetAngle = motorbikeSpec.tilt.idleTilt or 0
    else
        local speedFactor = clamp(
            (speedKmh - BetterBikeHandling.GROUND_LEAN_START_SPEED_KMH)
                / (BetterBikeHandling.GROUND_LEAN_FULL_SPEED_KMH
                    - BetterBikeHandling.GROUND_LEAN_START_SPEED_KMH),
            0,
            1
        )
        targetAngle = clamp(spec.requestedSteering, -1, 1)
            * BetterBikeHandling.VISUAL_LEAN_MAX_ANGLE
            * speedFactor
    end

    local maxStep = BetterBikeHandling.VISUAL_LEAN_RATE_PER_MS * dt
    spec.visualLeanAngle = spec.visualLeanAngle
        + clamp(targetAngle - spec.visualLeanAngle, -maxStep, maxStep)
end

local function getWheelieRpmBand(rpmPercentage)
    if rpmPercentage < BetterBikeHandling.WHEELIE_RPM_BAND_PEAK_START then
        return clamp(
            (rpmPercentage - BetterBikeHandling.WHEELIE_RPM_BAND_RISE_START)
                / (BetterBikeHandling.WHEELIE_RPM_BAND_PEAK_START
                    - BetterBikeHandling.WHEELIE_RPM_BAND_RISE_START),
            BetterBikeHandling.WHEELIE_RPM_BAND_MIN_FACTOR,
            1
        )
    end

    if rpmPercentage <= BetterBikeHandling.WHEELIE_RPM_BAND_PEAK_END then
        return 1
    end

    local fade = clamp(
        (rpmPercentage - BetterBikeHandling.WHEELIE_RPM_BAND_PEAK_END)
            / (BetterBikeHandling.WHEELIE_RPM_BAND_FADE_END
                - BetterBikeHandling.WHEELIE_RPM_BAND_PEAK_END),
        0,
        1
    )
    return 1 + (BetterBikeHandling.WHEELIE_RPM_BAND_MIN_FACTOR - 1) * fade
end

function BetterBikeHandling:applyAirControl(physicsNode, dt)
    local spec = self[BetterBikeHandling.SPEC_NAME]
    spec.wheelieHoldMs = 0
    spec.wheelieBlend = 0
    spec.wheelieLimitBlend = 0
    spec.wheelieBalanceBlend = 0
    spec.wheelieStabilizeBlend = 0
    spec.wheeliePulseMs = 0
    spec.wheeliePulseDurationMs = 0
    spec.wheeliePulseAgeMs = 0
    spec.wheelieThrottleHoldMs = 0
    spec.wheelieTopSpeedFactor = 1
    spec.wheelieContinuousBlend = 0
    spec.wheelieLiftCommand = 0
    if spec.wheelieMode then
        spec.wheelieModeTimerMs = max(0, spec.wheelieModeTimerMs - dt)
        if spec.wheelieModeTimerMs <= 0 then
            spec.wheelieMode = false
        end
    end
    local drivable = self.spec_drivable
    -- Positive local-X torque pitches the nose down. W therefore leans the
    -- rider/bike forward, while S and Shift request nose-up rotation.
    local pitchInput = clamp(drivable.axisForward - (spec.wheelieHeld and 0.25 or 0), -1, 1)
    local rollInput = clamp(spec.requestedSteering, -1, 1)
    local pitchInputDirection = pitchInput > 0.20 and 1 or (pitchInput < -0.20 and -1 or 0)
    local rollInputDirection = rollInput > 0.20 and 1 or (rollInput < -0.20 and -1 or 0)
    if pitchInputDirection ~= 0 and pitchInputDirection ~= spec.airPitchInputDirection then
        spec.airPitchTapMs = BetterBikeHandling.AIR_INPUT_TAP_DURATION_MS
    end
    if rollInputDirection ~= 0 and rollInputDirection ~= spec.airRollInputDirection then
        spec.airRollTapMs = BetterBikeHandling.AIR_INPUT_TAP_DURATION_MS
    end
    spec.airPitchInputDirection = pitchInputDirection
    spec.airRollInputDirection = rollInputDirection
    local pitchTapBlend = spec.airPitchTapMs / BetterBikeHandling.AIR_INPUT_TAP_DURATION_MS
    local rollTapBlend = spec.airRollTapMs / BetterBikeHandling.AIR_INPUT_TAP_DURATION_MS
    spec.airPitchTapMs = max(0, spec.airPitchTapMs - dt)
    spec.airRollTapMs = max(0, spec.airRollTapMs - dt)
    spec.targetRollAngle = rollInput * BetterBikeHandling.GROUND_LEAN_MAX_ANGLE
    local landingBlend = 0
    if spec.velocityY < -0.5 and spec.groundClearance < BetterBikeHandling.LANDING_ASSIST_HEIGHT_M then
        landingBlend = clamp(
            1 - spec.groundClearance / BetterBikeHandling.LANDING_ASSIST_HEIGHT_M,
            0,
            1
        )
    end

    local pitchTorque = pitchInput * BetterBikeHandling.AIR_PITCH_TORQUE * spec.massScale
        - spec.localAngularX * BetterBikeHandling.AIR_PITCH_DAMPING * spec.massScale
        + pitchInputDirection * BetterBikeHandling.AIR_PITCH_TAP_EXTRA_TORQUE
            * pitchTapBlend * spec.massScale
    local yawTorque = -spec.localAngularY * BetterBikeHandling.AIR_YAW_DAMPING * spec.massScale
    local rollTorque = rollInput * BetterBikeHandling.AIR_ROLL_TORQUE * spec.massScale
        - spec.localAngularZ * BetterBikeHandling.AIR_ROLL_DAMPING * spec.massScale
        + rollInputDirection * BetterBikeHandling.AIR_ROLL_TAP_EXTRA_TORQUE
            * rollTapBlend * spec.massScale

    -- Normal steering remains deliberately light. Once the bike passes a
    -- recoverable lean angle, add a progressively stronger reserve that acts
    -- toward upright. Opposite steering adds to it instead of being trapped by
    -- the normal near-upright torque cap.
    spec.rollRecoveryBlend = clamp(
        (abs(spec.rollAngle) - BetterBikeHandling.AIR_ROLL_RECOVERY_START_ANGLE)
            / (BetterBikeHandling.AIR_ROLL_RECOVERY_FULL_ANGLE
                - BetterBikeHandling.AIR_ROLL_RECOVERY_START_ANGLE),
        0,
        1
    )
    rollTorque = rollTorque
        - spec.rollAngle
            * BetterBikeHandling.AIR_ROLL_RECOVERY_STIFFNESS
            * spec.rollRecoveryBlend
            * spec.massScale

    -- Full S already saturates the ordinary pitch input, so Shift cannot be an
    -- additive input there. Treat Shift+S as an explicit stunt command and
    -- ramp in extra nose-up torque only after it is deliberately held.
    if spec.wheelieHeld and drivable.axisForward < -0.50 then
        spec.backflipHoldMs = min(spec.backflipHoldMs + dt, BetterBikeHandling.BACKFLIP_RAMP_FULL_MS)
    else
        spec.backflipHoldMs = max(0, spec.backflipHoldMs - dt * 3)
    end
    spec.backflipBlend = clamp(
        (spec.backflipHoldMs - BetterBikeHandling.BACKFLIP_RAMP_START_MS)
            / (BetterBikeHandling.BACKFLIP_RAMP_FULL_MS - BetterBikeHandling.BACKFLIP_RAMP_START_MS),
        0,
        1
    )
    pitchTorque = pitchTorque
        - BetterBikeHandling.BACKFLIP_EXTRA_TORQUE * spec.backflipBlend * spec.massScale

    -- A forceful wheelie can momentarily unload all three wheel shapes. Keep
    -- the angle limiter alive through that transition, but never continue the
    -- grounded lift pulse while fully airborne.
    if spec.wheelieMode then
        spec.wheelieLimitBlend = clamp(
            (spec.pitchAngle - BetterBikeHandling.WHEELIE_LIMIT_START_ANGLE)
                / (BetterBikeHandling.WHEELIE_MAX_ANGLE
                    - BetterBikeHandling.WHEELIE_LIMIT_START_ANGLE),
            0,
            1
        )
        -- Brake only upward rotation at the emergency ceiling. Symmetric
        -- damping also pushed the nose back up while it was already descending,
        -- which created the observed rebound.
        pitchTorque = pitchTorque
            + max(0, -spec.localAngularX)
                * BetterBikeHandling.WHEELIE_LIMIT_DAMPING
                * spec.wheelieLimitBlend
                * spec.massScale

        if spec.pitchAngle > BetterBikeHandling.WHEELIE_MAX_ANGLE then
            pitchTorque = pitchTorque
                + (spec.pitchAngle - BetterBikeHandling.WHEELIE_MAX_ANGLE)
                    * BetterBikeHandling.WHEELIE_LIMIT_STIFFNESS
                    * spec.massScale
        end
    end

    -- As the bike descends toward terrain, progressively bleed angular rates
    -- and favour an upright roll. This is damping, not an attitude snap.
    if landingBlend > 0 then
        pitchTorque = pitchTorque
            - spec.localAngularX * BetterBikeHandling.LANDING_PITCH_DAMPING * landingBlend * spec.massScale
        yawTorque = yawTorque
            - spec.localAngularY * BetterBikeHandling.LANDING_YAW_DAMPING * landingBlend * spec.massScale
        rollTorque = rollTorque
            + (-spec.rollAngle * BetterBikeHandling.LANDING_ROLL_STIFFNESS
                - spec.localAngularZ * BetterBikeHandling.LANDING_ROLL_DAMPING)
                * landingBlend
                * spec.massScale
    end

    local pitchTorqueLimit = (BetterBikeHandling.AIR_PITCH_TORQUE
        + BetterBikeHandling.AIR_PITCH_TAP_EXTRA_TORQUE * pitchTapBlend) * spec.massScale
    if spec.backflipBlend > 0 then
        pitchTorqueLimit = BetterBikeHandling.BACKFLIP_MAX_TORQUE * spec.massScale
    end
    if spec.wheelieMode and spec.wheelieLimitBlend > 0 then
        pitchTorqueLimit = BetterBikeHandling.WHEELIE_TORQUE * spec.massScale
    end
    pitchTorque = clamp(pitchTorque, -pitchTorqueLimit, pitchTorqueLimit)
    yawTorque = clamp(
        yawTorque,
        -BetterBikeHandling.AIR_YAW_DAMPING * 4 * spec.massScale,
        BetterBikeHandling.AIR_YAW_DAMPING * 4 * spec.massScale
    )
    rollTorque = clamp(
        rollTorque,
        -BetterBikeHandling.AIR_ROLL_MAX_TORQUE * spec.massScale,
        BetterBikeHandling.AIR_ROLL_MAX_TORQUE * spec.massScale
    )

    spec.appliedPitchTorque = pitchTorque
    spec.appliedYawTorque = yawTorque
    spec.appliedRollTorque = rollTorque
    applyLocalTorque(physicsNode, pitchTorque, yawTorque, rollTorque)
end

function BetterBikeHandling:applyGroundAssists(physicsNode, dt)
    local spec = self[BetterBikeHandling.SPEC_NAME]
    spec.rollRecoveryBlend = 0
    spec.backflipHoldMs = 0
    spec.backflipBlend = 0
    spec.airPitchInputDirection = 0
    spec.airRollInputDirection = 0
    spec.airPitchTapMs = 0
    spec.airRollTapMs = 0
    local drivable = self.spec_drivable
    local speedKmh = abs(self:getLastSpeed())
    local pitchTorque = 0
    local yawTorque = 0
    local pitchTorqueLimit = BetterBikeHandling.LANDING_MAX_TORQUE * spec.massScale
    local steeringMagnitude = abs(spec.requestedSteering)
    local leanFactor = clamp(
        (speedKmh - BetterBikeHandling.GROUND_LEAN_START_SPEED_KMH)
            / (BetterBikeHandling.GROUND_LEAN_FULL_SPEED_KMH - BetterBikeHandling.GROUND_LEAN_START_SPEED_KMH),
        0,
        1
    )
    spec.targetRollAngle = clamp(spec.requestedSteering, -1, 1)
        * BetterBikeHandling.GROUND_LEAN_MAX_ANGLE
        * leanFactor
    local rollStiffness = BetterBikeHandling.GROUND_LEAN_STIFFNESS
    local rollDamping = BetterBikeHandling.GROUND_LEAN_DAMPING

    -- With steering released, do not spring the physical body back to zero.
    -- Let the wheel solver settle the chassis and only bleed roll rate. This
    -- avoids tyre scrub and the abrupt upright pause after a fast corner.
    if steeringMagnitude < 0.05 then
        spec.targetRollAngle = spec.rollAngle
        rollStiffness = 0
    end

    if spec.landingTimerMs > 0 then
        local landingBlend = spec.landingTimerMs / BetterBikeHandling.LANDING_ASSIST_DURATION_MS
        -- Preserve the touchdown attitude initially, then blend back to the
        -- rider's requested lean. Keep both the spring and added rate damping
        -- light so suspension contact is not reflected as alternating
        -- left/right corrections.
        if steeringMagnitude >= 0.05 then
            spec.targetRollAngle = spec.landingRollAngle * landingBlend
                + spec.targetRollAngle * (1 - landingBlend)
            rollStiffness = rollStiffness
                * (1 + (BetterBikeHandling.LANDING_GROUND_STIFFNESS_FACTOR - 1) * landingBlend)
        else
            spec.targetRollAngle = spec.rollAngle
            rollStiffness = 0
        end
        rollDamping = rollDamping + BetterBikeHandling.LANDING_ROLL_DAMPING * landingBlend
        -- Once tyres touch, let the stock suspension absorb pitch and yaw.
        -- Adding corrective torque here was fighting tyre contact and creating
        -- the visible touchdown jolt.
    end

    local rollTorque = ((spec.targetRollAngle - spec.rollAngle) * rollStiffness
        - spec.localAngularZ * rollDamping) * spec.massScale
    rollTorque = clamp(
        rollTorque,
        -BetterBikeHandling.GROUND_LEAN_MAX_TORQUE * spec.massScale,
        BetterBikeHandling.GROUND_LEAN_MAX_TORQUE * spec.massScale
    )

    local throttlePressed = drivable.axisForward > 0.50
    local throttleRising = throttlePressed and not spec.throttleWasPressed
    local wheelieRising = spec.wheelieHeld and not spec.wheelieWasHeld
    local wheelieEligible = speedKmh <= BetterBikeHandling.WHEELIE_MAX_SPEED_KMH

    local wheelieInitiated = throttlePressed
        and spec.wheelieHeld
        and (wheelieRising or throttleRising)

    if wheelieInitiated and wheelieEligible then
        spec.wheelieMode = true
        spec.wheelieModeTimerMs = BetterBikeHandling.WHEELIE_MODE_TIMEOUT_MS
        spec.wheeliePulseDurationMs = BetterBikeHandling.WHEELIE_INIT_PULSE_MS
        spec.wheeliePulseMs = spec.wheeliePulseDurationMs
        spec.wheeliePulseAgeMs = 0
    elseif spec.wheelieMode and throttleRising and wheelieEligible then
        spec.wheelieModeTimerMs = BetterBikeHandling.WHEELIE_MODE_TIMEOUT_MS
        spec.wheeliePulseDurationMs = BetterBikeHandling.WHEELIE_BALANCE_PULSE_MS
        spec.wheeliePulseMs = spec.wheeliePulseDurationMs
        spec.wheeliePulseAgeMs = 0
        spec.wheelieThrottleHoldMs = 0
        if spec.wheelieFrontDownLatched then
            spec.wheelieFrontDownTimerMs = 0
        end
    end

    spec.wheelieWasHeld = spec.wheelieHeld
    spec.throttleWasPressed = throttlePressed

    if throttlePressed then
        spec.wheelieThrottleHoldMs = spec.wheelieThrottleHoldMs + dt
    else
        spec.wheelieThrottleHoldMs = 0
        -- Feathering W deliberately buys another full top-speed balance window.
        spec.wheelieTopSpeedHoldMs = 0
    end

    if spec.wheelieMode then
        local frontIsDown = spec.wheelCount > 0
            and spec.contactCount >= spec.wheelCount
            and spec.pitchAngle <= BetterBikeHandling.WHEELIE_FRONT_DOWN_ANGLE
        if frontIsDown then
            spec.wheelieFrontDownLatched = true
            spec.wheelieFrontDownTimerMs = spec.wheelieFrontDownTimerMs + dt
        else
            spec.wheelieFrontDownLatched = false
            spec.wheelieFrontDownTimerMs = 0
        end

        -- This is a grace timer for a released throttle, not a lifetime limit.
        -- Holding W must never silently cancel an otherwise stable wheelie.
        if throttlePressed then
            spec.wheelieModeTimerMs = BetterBikeHandling.WHEELIE_MODE_TIMEOUT_MS
        else
            spec.wheelieModeTimerMs = max(0, spec.wheelieModeTimerMs - dt)
        end
        if spec.wheeliePulseMs > 0 then
            spec.wheeliePulseMs = max(0, spec.wheeliePulseMs - dt)
            spec.wheeliePulseAgeMs = spec.wheeliePulseAgeMs + dt
        end

        if drivable.axisForward < -0.10
            or spec.rearBrakeHeld
            or not wheelieEligible
            or spec.wheelieModeTimerMs <= 0
            or spec.wheelieFrontDownTimerMs >= BetterBikeHandling.WHEELIE_FRONT_DOWN_EXIT_MS then
            spec.wheelieMode = false
            spec.wheeliePulseMs = 0
        end
    end

    if self.getMotorRpmPercentage ~= nil then
        spec.wheelieRpmPercentage = clamp(self:getMotorRpmPercentage(), 0, 1)
    else
        spec.wheelieRpmPercentage = 0
    end
    spec.wheelieRpmBand = getWheelieRpmBand(spec.wheelieRpmPercentage)

    if spec.wheelieMode then
        local speedFactor = clamp(
            (speedKmh - BetterBikeHandling.WHEELIE_MIN_SPEED_KMH)
                / (BetterBikeHandling.WHEELIE_FULL_SPEED_KMH - BetterBikeHandling.WHEELIE_MIN_SPEED_KMH),
            0,
            1
        )
        local attackFactor = clamp(
            spec.wheeliePulseAgeMs / BetterBikeHandling.WHEELIE_PULSE_ATTACK_MS,
            0,
            1
        )
        local releaseFactor = clamp(
            spec.wheeliePulseMs / BetterBikeHandling.WHEELIE_PULSE_RELEASE_MS,
            0,
            1
        )
        spec.wheelieBlend = min(attackFactor, releaseFactor)
        local rpmFactor = BetterBikeHandling.WHEELIE_RPM_MIN_FACTOR
            + (1 - BetterBikeHandling.WHEELIE_RPM_MIN_FACTOR) * spec.wheelieRpmPercentage
        local kickActive = throttlePressed
            and spec.pitchAngle < BetterBikeHandling.WHEELIE_KICK_END_ANGLE
            and (spec.wheelieHeld
                or spec.wheeliePulseDurationMs == BetterBikeHandling.WHEELIE_INIT_PULSE_MS)

        if throttlePressed and speedKmh >= BetterBikeHandling.WHEELIE_TOP_SPEED_KMH then
            spec.wheelieTopSpeedHoldMs = spec.wheelieTopSpeedHoldMs + dt
        end
        local topSpeedFade = clamp(
            (spec.wheelieTopSpeedHoldMs - BetterBikeHandling.WHEELIE_TOP_SPEED_HOLD_MS)
                / BetterBikeHandling.WHEELIE_TOP_SPEED_FADE_MS,
            0,
            1
        )
        spec.wheelieTopSpeedFactor = 1 - topSpeedFade

        -- RPM still shapes the balance point, but a gear change or redline can
        -- no longer collapse lift to eight percent in a single frame.
        spec.wheelieContinuousBlend = throttlePressed
            and not spec.wheelieFrontDownLatched
            and (BetterBikeHandling.WHEELIE_RPM_MIN_FACTOR
                + (1 - BetterBikeHandling.WHEELIE_RPM_MIN_FACTOR) * spec.wheelieRpmBand)
                * spec.wheelieTopSpeedFactor
            or 0
        local pulseCommand = spec.wheelieBlend
            * (kickActive and BetterBikeHandling.WHEELIE_KICK_MIN_COMMAND
                or (0.55 + 0.45 * spec.wheelieRpmBand))
        spec.wheelieLiftCommand = max(spec.wheelieContinuousBlend, pulseCommand)
        spec.wheelieLimitBlend = clamp(
            (spec.pitchAngle - BetterBikeHandling.WHEELIE_LIMIT_START_ANGLE)
                / (BetterBikeHandling.WHEELIE_MAX_ANGLE
                    - BetterBikeHandling.WHEELIE_LIMIT_START_ANGLE),
            0,
            1
        )
        local releasedThrottleMs = BetterBikeHandling.WHEELIE_MODE_TIMEOUT_MS
            - spec.wheelieModeTimerMs
        local releaseSupport = throttlePressed and 1 or clamp(
            1 - releasedThrottleMs / BetterBikeHandling.WHEELIE_RELEASE_SUPPORT_MS,
            0,
            1
        )
        local balanceTargetAngle = BetterBikeHandling.WHEELIE_BALANCE_SETTLE_ANGLE
            + (BetterBikeHandling.WHEELIE_BALANCE_TARGET_ANGLE
                - BetterBikeHandling.WHEELIE_BALANCE_SETTLE_ANGLE)
                * spec.wheelieTopSpeedFactor
        spec.wheelieBalanceBlend = not spec.wheelieFrontDownLatched and clamp(
            (spec.pitchAngle - BetterBikeHandling.WHEELIE_BALANCE_START_ANGLE)
                / (BetterBikeHandling.WHEELIE_BALANCE_TARGET_ANGLE
                    - BetterBikeHandling.WHEELIE_BALANCE_START_ANGLE),
            0,
            1
        ) * releaseSupport or 0
        spec.wheelieStabilizeBlend = spec.wheelieHeld and clamp(
            (spec.pitchAngle - BetterBikeHandling.WHEELIE_STABILIZE_START_ANGLE)
                / (BetterBikeHandling.WHEELIE_STABILIZE_FULL_ANGLE
                    - BetterBikeHandling.WHEELIE_STABILIZE_START_ANGLE),
            0,
            1
        ) * spec.wheelieTopSpeedFactor or 0
        local liftFactor = (1 - spec.wheelieLimitBlend)
            * (1 - spec.wheelieBalanceBlend)
            * (1 - spec.wheelieStabilizeBlend)
        local appliedSpeedFactor = kickActive and max(speedFactor, 0.90) or speedFactor
        local appliedRpmFactor = kickActive and 1 or rpmFactor
        pitchTorque = pitchTorque - BetterBikeHandling.WHEELIE_TORQUE
            * spec.massScale
            * appliedSpeedFactor
            * spec.wheelieLiftCommand
            * appliedRpmFactor
            * liftFactor

        -- Held W is a damped balance request, not an angle switch. Start
        -- bleeding upward momentum at 24 degrees and settle near 34 degrees,
        -- well below the emergency tail-clearance limiter.
        if spec.wheelieBalanceBlend > 0 then
            pitchTorque = pitchTorque
                + ((spec.pitchAngle - balanceTargetAngle)
                    * BetterBikeHandling.WHEELIE_BALANCE_STIFFNESS
                    - spec.localAngularX * BetterBikeHandling.WHEELIE_BALANCE_DAMPING)
                    * spec.wheelieBalanceBlend
                    * spec.massScale
        end

        -- Keeping Shift held changes from launch mode to a damped balance
        -- target before the hard tail-clearance ceiling. It brakes upward
        -- rotation early and holds near 36 degrees instead of rebounding from
        -- the 42-degree emergency stop.
        if spec.wheelieStabilizeBlend > 0 then
            pitchTorque = pitchTorque
                + ((spec.pitchAngle - BetterBikeHandling.WHEELIE_STABILIZE_TARGET_ANGLE)
                    * BetterBikeHandling.WHEELIE_STABILIZE_STIFFNESS
                    - spec.localAngularX * BetterBikeHandling.WHEELIE_STABILIZE_DAMPING)
                    * spec.wheelieStabilizeBlend
                    * spec.massScale
        end

        pitchTorque = pitchTorque
            + max(0, -spec.localAngularX)
                * BetterBikeHandling.WHEELIE_LIMIT_DAMPING
                * spec.wheelieLimitBlend
                * spec.massScale

        if spec.pitchAngle > BetterBikeHandling.WHEELIE_MAX_ANGLE then
            pitchTorque = pitchTorque
                + (spec.pitchAngle - BetterBikeHandling.WHEELIE_MAX_ANGLE)
                    * BetterBikeHandling.WHEELIE_LIMIT_STIFFNESS
                    * spec.massScale
        end
        pitchTorqueLimit = BetterBikeHandling.WHEELIE_TORQUE * spec.massScale
    else
        spec.wheelieHoldMs = 0
        spec.wheelieBlend = 0
        spec.wheelieLimitBlend = 0
        spec.wheelieBalanceBlend = 0
        spec.wheelieStabilizeBlend = 0
        spec.wheelieFrontDownLatched = false
        spec.wheelieFrontDownTimerMs = 0
        spec.wheelieModeTimerMs = 0
        spec.wheeliePulseMs = 0
        spec.wheeliePulseDurationMs = 0
        spec.wheeliePulseAgeMs = 0
        spec.wheelieThrottleHoldMs = 0
        spec.wheelieTopSpeedHoldMs = 0
        spec.wheelieTopSpeedFactor = 1
        spec.wheelieContinuousBlend = 0
        spec.wheelieLiftCommand = 0
    end

    if spec.rearBrakeHeld
        and speedKmh >= BetterBikeHandling.SLIDE_MIN_SPEED_KMH
        and abs(drivable.axisSide) > 0.10 then
        local slideSpeedFactor = clamp(
            (speedKmh - BetterBikeHandling.SLIDE_MIN_SPEED_KMH)
                / (BetterBikeHandling.SLIDE_FULL_SPEED_KMH
                    - BetterBikeHandling.SLIDE_MIN_SPEED_KMH),
            0.25,
            1
        )
        yawTorque = yawTorque
            - spec.requestedSteering
                * BetterBikeHandling.SLIDE_YAW_TORQUE
                * slideSpeedFactor
                * spec.massScale
    end

    pitchTorque = clamp(
        pitchTorque,
        -pitchTorqueLimit,
        pitchTorqueLimit
    )
    yawTorque = clamp(
        yawTorque,
        -BetterBikeHandling.LANDING_MAX_TORQUE * spec.massScale,
        BetterBikeHandling.LANDING_MAX_TORQUE * spec.massScale
    )

    spec.appliedPitchTorque = pitchTorque
    spec.appliedYawTorque = yawTorque
    spec.appliedRollTorque = rollTorque

    if pitchTorque ~= 0 or yawTorque ~= 0 or rollTorque ~= 0 then
        applyLocalTorque(physicsNode, pitchTorque, yawTorque, rollTorque)
    end
end

function BetterBikeHandling:onUpdate(dt, isActiveForInput, isActiveForInputIgnoreSelection, isSelected)
    local spec = self[BetterBikeHandling.SPEC_NAME]
    local physicsNode = getPhysicsNode(self)
    if spec == nil or physicsNode == nil or not self.isAddedToPhysics then
        return
    end

    BetterBikeHandling.updateContactState(self, dt)
    BetterBikeHandling.updateCrashTelemetry(self, dt, physicsNode)
    spec.localAngularX, spec.localAngularY, spec.localAngularZ = getLocalAngularVelocity(physicsNode)
    BetterBikeHandling.updateOrientation(self, physicsNode)
    BetterBikeHandling.updateVisualLean(self, dt)

    spec.appliedPitchTorque = 0
    spec.appliedYawTorque = 0
    spec.appliedRollTorque = 0

    if self.isServer
        and self:getIsControlled()
        and not self:getIsAIActive()
        and self:getIsVehicleControlledByPlayer() then
        if spec.isAirborne then
            BetterBikeHandling.applyAirControl(self, physicsNode, dt)
        else
            BetterBikeHandling.applyGroundAssists(self, physicsNode, dt)
            BetterBikeHandling.applyLandingMomentum(self, physicsNode, dt)
        end
    end

    if spec.landingTimerMs > 0 then
        spec.landingTimerMs = max(0, spec.landingTimerMs - dt)
    end

    -- The physical root provides handling. Drive the stock bike/rider visual
    -- hierarchy from our own requested lean so GIANTS' smaller stock tilt does
    -- not hide the cornering attitude.
    local motorbikeSpec = self.spec_motorbike
    if motorbikeSpec ~= nil and motorbikeSpec.tilt ~= nil and motorbikeSpec.tilt.node ~= nil then
        setRotation(motorbikeSpec.tilt.node, 0, 0, spec.visualLeanAngle)
    end

    spec.logTimerMs = spec.logTimerMs + dt
    if self.isServer and self:getIsControlled() and spec.logTimerMs >= BetterBikeHandling.DEBUG_LOG_INTERVAL_MS then
        spec.logTimerMs = 0
        Logging.info(
            "[BetterBikeHandling] %s | %s | contact %d/%d | speed %.1f km/h | brake %s | input F %.2f S %.2f | steer %.2f | pitch %.1f deg | lean %.1f/%.1f deg | wheelie %s down %s lift %.0f%% pulse %.0f%% band %.0f%% top %.0f%% balance %.0f%% hold %.0f%% cap %.0f%% rpm %.0f%% | flip %.0f%% | torque P %.4f Y %.4f R %.4f | landing %d ms flow %d ms | crash %.0f",
            self:getFullName(),
            spec.isAirborne and "AIR" or "GROUND",
            spec.contactCount,
            spec.wheelCount,
            self:getLastSpeed(),
            spec.rearBrakeHeld and "ON" or "off",
            self.spec_drivable.axisForward,
            self.spec_drivable.axisSide,
            spec.steeringScale,
            math.deg(spec.pitchAngle),
            math.deg(spec.rollAngle),
            math.deg(spec.targetRollAngle),
            spec.wheelieMode and "BALANCE" or "off",
            spec.wheelieFrontDownLatched and "LATCH" or "off",
            spec.wheelieLiftCommand * 100,
            spec.wheelieBlend * 100,
            spec.wheelieRpmBand * 100,
            spec.wheelieTopSpeedFactor * 100,
            spec.wheelieBalanceBlend * 100,
            spec.wheelieStabilizeBlend * 100,
            spec.wheelieLimitBlend * 100,
            spec.wheelieRpmPercentage * 100,
            spec.backflipBlend * 100,
            spec.appliedPitchTorque,
            spec.appliedYawTorque,
            spec.appliedRollTorque,
            spec.landingTimerMs,
            spec.landingMomentumTimerMs,
            spec.crashScore
        )
    end
end

function BetterBikeHandling:onDraw()
    local spec = self[BetterBikeHandling.SPEC_NAME]
    if spec == nil then
        return
    end

    -- Reassert visual lean at draw time. Some specialization orderings update
    -- the stock tilt node after our physics update, which otherwise hides the
    -- amplified bike/rider lean for the rendered frame.
    local motorbikeSpec = self.spec_motorbike
    if motorbikeSpec ~= nil and motorbikeSpec.tilt ~= nil and motorbikeSpec.tilt.node ~= nil then
        setRotation(motorbikeSpec.tilt.node, 0, 0, spec.visualLeanAngle)
    end

    if not spec.diagnosticsEnabled
        or not self:getIsEntered()
        or not self:getIsActiveForInput(true, true) then
        return
    end

    local _, upY, _ = localDirectionToWorld(getPhysicsNode(self), 0, 1, 0)
    setTextAlignment(RenderText.ALIGN_LEFT)
    setTextColor(1, 1, 1, 1)
    setTextBold(false)
    renderText(
        0.018,
        0.895,
        0.011,
        string.format(
            "Better Bike %s | %s | wheels %d/%d | %.1f km/h",
            BetterBikeHandling.VERSION,
            spec.isAirborne and "AIR" or "GROUND",
            spec.contactCount,
            spec.wheelCount,
            self:getLastSpeed()
        )
    )
    renderText(
        0.018,
        0.878,
        0.011,
        string.format(
            "Space brake %s | Shift initiate %s | wheelie %s lift %.0f%% pulse %.0f%% band %.0f%% top %.0f%% balance %.0f%% hold %.0f%% cap %.0f%% rpm %.0f%% | input F %.2f S %.2f | steer x%.2f | up %.2f",
            spec.rearBrakeHeld and "ON" or "off",
            spec.wheelieHeld and "ON" or "off",
            spec.wheelieMode and "BALANCE" or "off",
            spec.wheelieLiftCommand * 100,
            spec.wheelieBlend * 100,
            spec.wheelieRpmBand * 100,
            spec.wheelieTopSpeedFactor * 100,
            spec.wheelieBalanceBlend * 100,
            spec.wheelieStabilizeBlend * 100,
            spec.wheelieLimitBlend * 100,
            spec.wheelieRpmPercentage * 100,
            self.spec_drivable.axisForward,
            self.spec_drivable.axisSide,
            spec.steeringScale,
            upY
        )
    )
    renderText(
        0.018,
        0.861,
        0.011,
        string.format(
            "lean %.1f/%.1f deg | visual %.1f | roll recover %.0f%% | flip %.0f%% | angular P %.2f Y %.2f R %.2f | torque P %.4f Y %.4f R %.4f | land %d flow %d | crash %.0f",
            math.deg(spec.rollAngle),
            math.deg(spec.targetRollAngle),
            math.deg(spec.visualLeanAngle),
            spec.rollRecoveryBlend * 100,
            spec.backflipBlend * 100,
            spec.localAngularX,
            spec.localAngularY,
            spec.localAngularZ,
            spec.appliedPitchTorque,
            spec.appliedYawTorque,
            spec.appliedRollTorque,
            spec.landingTimerMs,
            spec.landingMomentumTimerMs,
            spec.crashScore
        )
    )
end

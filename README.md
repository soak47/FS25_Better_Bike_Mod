# FS25 Better Bike Handling

Diagnostic-first handling prototype for Farming Simulator 25 motorbikes. The first target is the base-game Aprilia RX 125.

## Why this exists

FS25's `Motorbike` specialization animates a visual tilt node, rider feet and high-speed steering scale. The RX 125 still uses the ordinary motorized wheel solver, including one front physics wheel and two overlapping rear physics wheels. This project adds a bike-specific control layer without modifying base-game files.

## Phase 1 beta: 0.1.0.16

- Installs only on vehicle types that already use GIANTS' `Motorbike` specialization.
- Applies all handling torque on the authoritative server.
- Uses `W` for airborne nose-down pitch, `S` for nose-up pitch, and steering for airborne roll. A fresh tap gets 180 ms of extra response before returning to the existing weighted held-input torque.
- Normalizes assistance against the RX 125's observed mounted mass rather than its bare XML component mass.
- Physically leans the bike toward the requested turn as speed increases.
- Further reduces steering authority from 20 to 70 km/h to suppress abrupt high-speed yaw turns.
- Progressively damps roll/pitch near terrain on descent and for 550 ms after wheel contact.
- Preserves light airborne steering near upright, with gentle automatic recovery beginning only beyond 55 degrees of roll.
- Directly drives the stock bike/rider visual hierarchy toward as much as 38 degrees of visible lean.
- Maps grounded visual/physical lean and manual airborne roll to the rider's natural steering direction.
- Holding `Left Shift+S` airborne ramps from normal pitch control into dedicated backflip torque.
- Pressing `Left Shift` while holding `W` initiates the wheelie with a clutch-kick-style torque command that does not wait for road speed or engine RPM. Held W transitions into a damped 34-degree balance target beginning at 24 degrees instead of repeatedly switching full lift on and off. Releasing W retains 450 ms of decaying balance support so feathering does not dump the front. If the front stays planted for 900 ms, continuous lift is latched off and wheelie mode exits; a deliberate fresh W tap gets one recovery pulse during that window. Keeping Shift held raises the assisted target to 36 degrees. Above 100 km/h, pegged throttle receives a two-second balance window followed by a 2.2-second controlled descent; feathering W resets that window.
- Records forward speed immediately before touchdown. On safe wheel-first landings only, a 500 ms flow window prevents the stock collision response from dropping below 72% of that speed immediately and eases toward at most 88%, without changing vertical velocity or exceeding pre-landing speed. Steep or heavily rolled impacts receive no momentum assistance.
- Releasing steering removes physical roll-centering torque; roll-rate damping remains so the tyres can settle without an upright speed-scrub event.
- Uses `Space` for a functional rear footbrake: it enters FS25's braking path even if W was held, uses the Aprilia's stock rear-heavy brake split, and adds speed-scaled steering rotation for a controlled dirt-bike slide.
- Uses `Left Shift` for conservative wheelie assistance.
- Displays wheel contact, input, angular velocity, applied torque and crash-severity diagnostics.
- Measures crash severity without ejecting the rider.

Generic car and trophy-truck air control, clutch/downshift logic and crash ejection remain deferred until the bike-specific control and landing behaviour are validated in game.

## Controls

| Control | Phase 1 behaviour |
| --- | --- |
| `Space` | Rear footbrake using the stock rear-heavy brake split; steer while braking to initiate a controlled slide |
| `Left Shift` | Initiate an immediate grounded clutch-kick-style lift; keep held for assisted stabilization near 36 degrees |
| Hold `W` in wheelie balance mode | Maintain RPM-shaped lift; above 100 km/h it holds for two seconds before fading |
| Feather `W` in wheelie balance mode | Add short balance pulses with 450 ms of support between taps; reset the top-speed fade window |
| Tap `W` / `S` | Airborne nose down / nose up with a brief extra initial response |
| Hold `W` / `S` | Return to the softer weighted airborne pitch control |
| Tap steering | Airborne roll with a brief extra initial response; holding returns to weighted roll control |
| `Left Alt+B` | Toggle diagnostics |

Bindings remain configurable through FS25's normal controls menu.

## Build and install

```powershell
& .\tools\build.ps1 -Install
```

The package is built as `FS25_BetterBikeHandlingBeta.zip`, with `modDesc.xml` at the ZIP root.

## First controlled test

1. Disable DynamicDrive Pro for this save. Its current body-roll script rewrites every drivable vehicle's root rotation each frame and would invalidate attitude-control results.
2. Use a disposable save with only this mod and the base-game Aprilia RX 125.
3. Confirm the mod is selectable and the log reports installation on the `motorbike` vehicle type.
4. Confirm the HUD reports `3/3` wheel contacts while stationary and `0/3` after a clean jump.
5. Test one input at a time: `W` airborne, `S` airborne, left/right airborne, gradual road turns at 30/60/90 km/h, Shift on flat ground, and Space while turning above 15 km/h.
6. Make one clean jump with no airborne input, then repeat with a deliberately poor take-off angle to compare touchdown damping.
7. Stop immediately if torque acts on the wrong axis, oscillates, or snaps the bike.
8. Exit the game and retain the relevant `log.txt` excerpt plus observed HUD values.

## Test history

- `0.1.0.1`: Loaded cleanly on the base-game RX 125. The test recording showed excessive airborne torque, reversed pitch input, insufficient physical cornering lean, abrupt high-speed yaw, and unstable touchdown.
- `0.1.0.2`: First corrective tuning pass for those observations; runtime validation pending.
- `0.1.0.2` runtime: Ground handling improved substantially, but the reduced visual tilt made the rider appear upright and a bike beyond 90 degrees of airborne roll could not recover with the normal torque cap.
- `0.1.0.3`: Restores visible lean, adds progressive extreme-angle roll recovery, and slightly softens airborne pitch; runtime validation pending.
- `0.1.0.3` runtime: Shift made no noticeable difference to a full-S backflip attempt because the ordinary pitch input and torque clamp were already saturated.
- `0.1.0.4`: Adds a distinct time-ramped Shift+S backflip path and reapplies visible lean at draw time; runtime validation pending.
- `0.1.0.4` was installed while FS25 was already running, so that session continued executing `0.1.0.3`; FS25 does not hot-reload a replaced mod ZIP.
- `0.1.0.5`: Replaces dependence on the stock tilt value with direct steering-driven visual lean and raises only the extreme-angle roll-recovery reserve after `0.1.0.3` logged maximum torque at 118 degrees without recovering; runtime validation pending.
- `0.1.0.5` runtime: Lean magnitude was correct but its direction was reversed; airborne manual roll used the same reversed sign. Shift+W was visible in diagnostics but its logged `0.0379` torque was not enough to lift the front.
- `0.1.0.6`: Corrects both roll-input signs and gives grounded Shift+W a dedicated `0.105` wheelie torque limit without changing W/S pitch, automatic upright recovery, or backflip tuning; runtime validation pending.
- `0.1.0.6` was packaged but not loaded before the next tuning note; its roll-direction and wheelie corrections are carried into `0.1.0.7`.
- `0.1.0.7`: Replaces the stiff touchdown centering spring with a 750 ms attitude-preserving transition, 80% lower initial centering stiffness, and stronger roll-rate damping. Airborne auto-upright assistance now starts later and has a much lower ceiling; runtime validation pending.
- `0.1.0.7` runtime: Landings became more believable, but physical recentering still interrupted forward flow. Logged wheelie torque reached its full `0.1047` at 62.5 km/h without visible front-wheel lift.
- `0.1.0.8`: Removes ground centering springs whenever steering is released, reduces landing pitch/yaw correction, and replaces fixed wheelie torque with a visible 500 ms ramp up to `1.250`; runtime validation pending.
- `0.1.0.8` runtime: The wheelie finally lifted the front, but logged torque between roughly `0.80` and `1.25` was violent enough to behave more like an airborne flip command.
- `0.1.0.9`: Lowers grounded wheelie torque to `0.350`, reduces its initial hit, and stretches the ramp to 700 ms. Stunt-level torque is deferred to the airborne backflip pass; runtime validation pending.
- `0.1.0.9` runtime: The reduced `0.350` ceiling again produced no visible front lift, confirming that a useful controller needs sufficient launch authority plus an angle limit rather than a universally low torque.
- `0.1.0.10`: Uses `0.800` peak lift, tapers it between 55 and 75 degrees, then adds pitch-rate damping and proportional nose-down correction at the 75-degree ceiling; runtime validation pending.
- `0.1.0.11`: Converts wheelie control into two stages: one Shift+throttle initiation, followed by short W-tap balance pulses scaled by live motor RPM. The 55-to-75-degree limiter remains active, S exits balance mode, and repeated Shift tapping is unnecessary; runtime validation pending.
- `0.1.0.12`: Adds continuous held-throttle lift after initiation, shaped by live RPM and a sustained-hold fade. Holding W eventually lowers the front; feathering W refreshes the balance state and pulse, allowing a skilled rider to maintain the wheelie while steering lean remains active; runtime validation pending.
- `0.1.0.12` runtime: A strong lift unloaded every wheel and switched to airborne control at 80.4 degrees, which discarded wheelie mode before the old 75-degree ground-only limiter engaged.
- `0.1.0.13`: Lowers peak lift to `0.650`, begins tapering at 25 degrees, targets a 42-degree ceiling to protect the stock rear plate/tail clearance, and carries damping/nose-down correction through brief zero-wheel-contact transitions while disabling further lift in the air; runtime validation pending.
- `0.1.0.13` runtime: With the plate-safe ceiling loaded, telemetry exposed three artificial wheelie cutoffs: weak low-speed/RPM scaling, an eight-percent sustained-throttle floor, and unconditional cancellation above 90 km/h or after 4.5 seconds.
- `0.1.0.14`: Makes Shift initiation a fast, RPM-independent torque kick from zero speed, keeps held-W balance mode alive through gear changes, removes the early sustained-throttle collapse, and replaces the 90 km/h cutoff with a two-second balance window beginning at 100 km/h followed by a controlled fade. Feathering W resets the high-speed timer; the 42-degree plate-safe ceiling remains unchanged. Runtime validation pending.
- `0.1.0.14` runtime: Wheelie initiation and maintenance improved substantially, but the bike overshot to 47.9 degrees and rebounded against the limiter. Airborne landings still showed an unwanted post-contact chassis jolt.
- `0.1.0.15`: Keeping Shift held now blends into a damped 36-degree wheelie target before the emergency ceiling. The 42-degree limiter brakes upward motion only, avoiding the old nose-up rebound while descending. Fresh airborne W/S/A/D taps receive 180 ms of extra torque before reverting to weighted held-input control. Touchdown no longer adds pitch/yaw correction, and landing roll correction is softer and spread over 900 ms. Runtime validation pending.
- `0.1.0.15` runtime: Holding W without Shift still cycled full lift as the bike crossed the angle taper, reaching 56.8 degrees before the emergency limiter pushed it down. Clean-looking jumps also lost roughly half their forward speed at tyre contact despite the softer attitude correction.
- `0.1.0.16`: Replaces the held-W angle switch with a damped 24-to-34-degree balance controller while retaining the 36-degree Shift target and 42-degree emergency limit. W release now retains 450 ms of decaying support; when the front remains down, continuous lift is suppressed and the mode exits after 900 ms unless a fresh recovery tap succeeds. Adds a safe-attitude landing-flow window that preserves a capped portion of measured pre-touchdown forward momentum without modifying vertical velocity or assisting steep/sideways crashes. Space now reliably invokes the stock rear-heavy brake split even when W was held and adds stronger speed-scaled slide rotation. Runtime validation pending.
- `0.1.0.16` runtime: Overall riding and ground handling now clearly feel like better bike handling. Wheelie initiation and balance are improved but still not fluent. Jump landings still bounce and wipe excessive speed when the touchdown attitude is not close to ideal, so both systems remain active tuning work rather than finished behaviour.

Static validation and a successful package build do not prove FS25 runtime behaviour. In-game validation is required before enabling multiplayer or increasing the assistance values.

# IronForge Implementation Checklist

Last updated: 2026-02-20

## Requested Adjustments Traceability

- [x] R1. Remove required initial experience input from onboarding.
- [x] R2. Keep goal and use in workout analysis/planning; goal remains editable later.
- [x] R3. Keep existing 4 split options and use split-aware planning/rotation.
- [x] R4. Keep number-of-days and preferred-days setup as configured.
- [x] R5. Keep duration setup and allow editing during/after workout.
- [x] R6. Keep equipment list and apply equipment constraints in auto-planning.
- [x] R7. Add exercise library with muscle/equipment filtering and add-to-workout flow.
- [x] R8. Add on-demand workout library with browse/filter/load.
- [x] R9. Add body diagram with recent muscle-usage color gradient.
- [x] R10. Persist per-exercise load progression, including max weight, e1RM, and volume trend.

## Phase A - In Progress

- [x] A1. Add tracked implementation checklist in repository.
- [x] A2. Remove required onboarding experience input (keep defaults and post-edit capability).
- [x] A3. Surface goal-driven workout analysis ("why this workout") in Workout screen.
- [x] A4. Add editable workout duration during active workout.
- [x] A5. Add editable duration after workout completion.
- [x] A6. Add baseline persisted exercise progression snapshots (max weight, estimated 1RM, volume trend).

## Phase B - Planned

- [x] B1. Unify planning paths behind one `WorkoutPlanningService`.
- [x] B2. Centralize `TrainingPlan`/`UserPreferences`/`EquipmentProfile` fetch and upsert.
- [x] B3. Replace silent persistence failures with explicit error handling.
- [x] B4. Ensure split rotation uses actual workout history across all generation paths.
- [x] B5. Enforce equipment constraints for auto-planning with deterministic substitution rules.

## Phase C - Planned

- [x] C1. Formal exercise library module with muscle/equipment filtering and add-to-workout flow.
- [x] C2. Formal on-demand workout library module (browse/filter/load).
- [x] C3. Make all Saved Workout load modes fully functional (`exact`, `regenerateSetsReps`, `regenerateWeightOnly`).

## Phase D - Planned

- [x] D1. Add body diagram visualization (front/back) in Body tab.
- [x] D2. Add muscle usage gradient mapped to recent load/usage.

## Phase E - Planned

- [x] E1. Persist per-exercise progression snapshots.
- [x] E2. Compute and display max weight, estimated 1RM, and volume trend.
- [x] E3. Add progression analytics cards/charts in Results.

## Phase F - Planned

- [x] F1. Backend auth hardening (token-based auth boundary).
- [x] F2. Backend shared Prisma client and performance hardening.
- [x] F3. CORS allowlist and production security defaults.

## Phase G - Planned

- [x] G1. Add release-gating tests for all approved requirements.
- [x] G2. Add failure-path test suite for persistence, migrations, and auth.
- [x] G3. Add perf baselines and CI quality gates.

# Structured cycling workouts for the Edge 1060

How the coach writes workouts into Garmin Connect so they show up on the Edge 1060
(and the Fenix 8). This uses `upload_workout` and `schedule_workout` from garmin_mcp.

## Flow

1. Agree the week's plan with the athlete in chat.
2. `upload_workout` for each structured session. It returns a `workout_id`.
3. `schedule_workout(workout_id, "YYYY-MM-DD")` puts it on the Garmin calendar.
4. The Edge 1060 syncs the calendar via the Garmin Connect phone app or Wi-Fi. On the
   Edge, go to **Training → Training Calendar** (or **Workouts**) and start the session.
   Don't use `push_workout_to_device` for scheduled workouts, because it makes duplicates.
5. Moving a ride (rain, fatigue): `reschedule_workout`. Dropping one: `unschedule_workout`.

Easy Z2 rides don't need a structured workout. Put them in the plan with an HR cap and a
power range, and optionally upload a single-step workout so the Edge alerts on power.

## IDs that matter

- Sport type for workouts: `{"sportTypeId": 2, "sportTypeKey": "cycling"}`
- Step types: 1 warmup, 2 cooldown, 3 interval, 4 recovery, 5 rest, 6 repeat
- End conditions: 1 `lap.button`, 2 `time` (seconds), 3 `distance` (meters), 7 `iterations`
- Targets:
  - `% FTP` range: `{"workoutTargetTypeId": 2, "workoutTargetTypeKey": "power.zone"}` with
    `targetValueOne`/`targetValueTwo` as percentages and
    `"targetValueUnit": {"unitKey": "percent"}`. **This is the default for intervals**, so
    workouts stay correct when FTP changes.
  - Garmin power zone 1–7: same target type with `"zoneNumber": N`.
  - Absolute watts: `{"workoutTargetTypeId": 6, "workoutTargetTypeKey": "power.between"}`
    with low/high watts. Never use ID 2 with `power.between`.
  - HR range: `{"workoutTargetTypeId": 4, "workoutTargetTypeKey": "heart.rate.zone"}` with
    bpm in `targetValueOne`/`targetValueTwo`, or `zoneNumber`. Wrist HR lags, so use HR
    targets only for steady rides.
  - Put target values **on the step**, not inside `targetType`.

## Example: sweet spot 3×12 min

```json
{
  "workoutName": "CC W09 Tue - Sweet spot 3x12",
  "description": "Sweet spot 88-94% FTP. Cadence 85-95. Fuel 1 bottle + 30 g carbs.",
  "sportType": {"sportTypeId": 2, "sportTypeKey": "cycling"},
  "workoutSegments": [{
    "segmentOrder": 1,
    "sportType": {"sportTypeId": 2, "sportTypeKey": "cycling"},
    "workoutSteps": [
      {
        "type": "ExecutableStepDTO", "stepOrder": 1,
        "stepType": {"stepTypeId": 1, "stepTypeKey": "warmup"},
        "description": "Easy, build to Z2",
        "endCondition": {"conditionTypeId": 2, "conditionTypeKey": "time"},
        "endConditionValue": 900.0,
        "targetType": {"workoutTargetTypeId": 2, "workoutTargetTypeKey": "power.zone"},
        "targetValueOne": 50, "targetValueTwo": 70,
        "targetValueUnit": {"unitKey": "percent"}
      },
      {
        "type": "RepeatGroupDTO", "stepOrder": 2,
        "stepType": {"stepTypeId": 6, "stepTypeKey": "repeat"},
        "numberOfIterations": 3, "smartRepeat": false,
        "endCondition": {"conditionTypeId": 7, "conditionTypeKey": "iterations"},
        "endConditionValue": 3.0,
        "workoutSteps": [
          {
            "type": "ExecutableStepDTO", "stepOrder": 3,
            "stepType": {"stepTypeId": 3, "stepTypeKey": "interval"},
            "description": "Sweet spot, steady, seated",
            "endCondition": {"conditionTypeId": 2, "conditionTypeKey": "time"},
            "endConditionValue": 720.0,
            "targetType": {"workoutTargetTypeId": 2, "workoutTargetTypeKey": "power.zone"},
            "targetValueOne": 88, "targetValueTwo": 94,
            "targetValueUnit": {"unitKey": "percent"}
          },
          {
            "type": "ExecutableStepDTO", "stepOrder": 4,
            "stepType": {"stepTypeId": 4, "stepTypeKey": "recovery"},
            "description": "Easy spin",
            "endCondition": {"conditionTypeId": 2, "conditionTypeKey": "time"},
            "endConditionValue": 300.0,
            "targetType": {"workoutTargetTypeId": 2, "workoutTargetTypeKey": "power.zone"},
            "targetValueOne": 40, "targetValueTwo": 55,
            "targetValueUnit": {"unitKey": "percent"}
          }
        ]
      },
      {
        "type": "ExecutableStepDTO", "stepOrder": 5,
        "stepType": {"stepTypeId": 2, "stepTypeKey": "cooldown"},
        "description": "Easy spin home",
        "endCondition": {"conditionTypeId": 1, "conditionTypeKey": "lap.button"},
        "targetType": {"workoutTargetTypeId": 1, "workoutTargetTypeKey": "no.target"}
      }
    ]
  }]
}
```

## Outdoor tips

- Outdoor intervals: pick a road or climb where the effort can stay steady. Long climbs suit
  tempo and sweet spot. Use `lap.button` steps for "ride to the start of the climb".
- Edge 1060 settings worth checking: power smoothing **3 s** for the workout screen,
  **Physio TrueUp** on (so Edge and Fenix share training load), and auto-pause off for
  intervals.
- If Garmin Coach or Edge **daily suggested workouts** are on, turn them off so they don't
  clash with this plan.

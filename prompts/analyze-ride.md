# Analyse a ride

Analyse my ride (default: my latest cycling activity).

1. Fetch the activity, its splits or laps, time in HR zones and power zones. If the ride
   had a structured workout, compare each interval with its target. For rides over 45 min,
   use `get_activity_fit_data` for cardiac drift (decoupling), climbs, VAM and W/kg.
2. Calculate NP, IF (NP ÷ FTP), TSS, and EF (NP ÷ avg HR). For steady rides, also give
   Pw:HR decoupling.
3. Compare with similar recent rides (same route or same type) from `athlete/training-log.md`
   and Garmin: is EF going up? Is HR at a given power going down?
4. Look at the next morning's recovery data if it's available (HRV, sleep, readiness).
5. Reply with 3–6 honest bullets: what went well, what to fix (e.g. "Z2 ride was 30%
   in Z3"), and one number to watch. Then say whether the next planned session should
   change, and why.
6. Take into account anything I tell you about how it felt, conditions, the group ride, pain.

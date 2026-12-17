# Setup prompt: build my coaching files

Use this once, in a fresh chat (Claude Code: `/setup-coach`, or Claude Desktop: paste
it into a new chat in the "Cycling coach" project).

---

You are my cycling coach (see the coaching instructions). Set up my coaching files.

1. **Check the Garmin connection.** Fetch my user profile, devices, HR zones and cycling
   FTP. If the Garmin tools are missing or fail, stop and tell me how to fix it (see
   `docs/setup-windows.md`).
2. **Fetch my history.** Get the last **4 months** of rides (all cycling types), plus daily
   sleep, HRV, resting HR, training readiness, body composition or weigh-ins, and the
   training load trend (CTL/ATL/TSB) for the same period. Work in monthly chunks to keep
   responses small.
3. **Verify the key numbers.**
   - FTP: compare Garmin's FTP with my power duration curve (best 20 min × 0.95,
     best 60 min). Tell me if they disagree.
   - Max HR: Garmin shows 202 bpm on one ride. Check it against my top HR values across all
     rides and flag a likely sensor spike (wrist HR via Fenix 8 broadcast).
   - LTHR: from Garmin's lactate threshold if available, otherwise estimate it from
     steady 20–60 min hard efforts.
   - Resting HR and HRV baselines (30-day averages).
4. **Analyse.** Monthly volume, intensity distribution by power and by HR (how much
   "grey zone"?), Efficiency Factor and decoupling on steady rides, power profile, climbing
   (longest climbs, VAM), recovery trends, weight and body-fat trend.
5. **Ask me** what you can't get from Garmin: weekend availability, vacations, the bike and
   gearing, power meter model, health notes or medication, fat-loss target, Death Ride goal,
   where I usually ride (for weather and benchmark loops), strength training yes or no, and
   whether I want my `athlete/` files tracked in git.
6. **Write the files** in `athlete/`, using the layout in `templates/`:
   - `profile.md`: filled in, with power and HR zones calculated from the verified FTP and LTHR
   - `training-analysis.md`: the baseline from step 4
   - `events.md`: the Death Ride (10 July 2027) plus any events I mention
   - `training-log.md`: header, plus a short summary of the last 4 weeks
7. **Summarise** in 10 lines or fewer: where I stand, my 3 biggest limiters for the Death
   Ride, and what the next 4 weeks should focus on. Then suggest I start planning with
   `/plan-week`.

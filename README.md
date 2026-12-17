# 🚴 cycling-coach: an AI cycling coach in Claude, using your Garmin data

A personal cycling coach that runs in **Claude Code** (or the Claude Desktop app). It reads
your rides, power, heart rate, sleep, HRV and body composition from **Garmin Connect**,
plans your week, sends structured workouts to your **Edge**, and reviews every week
honestly.

Built for a recreational road cyclist with a **power meter**, a **Garmin Edge 1060** (bike
computer) and a **Fenix 8** (24/7 watch, broadcasting wrist HR to the Edge), training for the
[Death Ride](https://www.deathride.com/) (10 July 2027: 103 mi, about 15,000 ft, five passes). The goals
are feeling better, losing body fat, and riding **faster at a lower heart rate**.

Inspired by Rick Janssen's
[AI running coach in Claude](https://rickjanssen.com/updates/2026-12-04-eigen-ai-hardloopcoach-in-claude/),
adapted for cycling. Garmin access comes from the open-source
[Taxuspt/garmin_mcp](https://github.com/Taxuspt/garmin_mcp) MCP server, which runs locally on
your PC. It's not an official Garmin integration.

## What it does

| You ask | The coach |
|---|---|
| `/setup-coach` | Pulls 4 months of history, checks FTP, max HR and LTHR, calculates power and HR zones, measures your aerobic efficiency, and writes your profile and baseline |
| `/today` | Checks last night's sleep, HRV and readiness: ride as planned, ride easier, or rest |
| `/analyze-ride` | NP, IF, TSS, time in zones, interval targets hit or missed, **EF (NP ÷ HR)** and **aerobic decoupling**, climbs and VAM, compared with earlier rides |
| `/plan-week` | Builds next week from the season plan, your load (CTL/ATL/TSB), recovery, vacations and the **rain forecast**, then uploads and schedules the workouts to your Edge 1060 after you confirm |
| `/weekly-review` | Sunday review: planned vs done, totals, efficiency trend, recovery, weight trend, an honest assessment, and the next week |

You can also just talk to it, in Russian or English: «устал после вчерашнего, что делать сегодня?» ("I'm tired after yesterday, what should I do today?")

## How "faster at a lower HR" is measured

On steady Z2 rides (≥ 45 min), the coach tracks:

- **Efficiency Factor (EF)** = normalized power ÷ average HR. When it goes up, you
  produce more watts per heartbeat.
- **Aerobic decoupling (Pw:HR)**, meaning how much HR drifts up at the same power. Under 5% means
  your aerobic base holds up for that duration.
- A **benchmark loop** every 6–8 weeks: the same route at a fixed Z2 power, to compare HR.

## Repo layout

```
CLAUDE.md                    coach instructions (Claude Code loads these automatically)
.mcp.json                    Garmin MCP server config for Claude Code (Windows path)
.claude/commands/            slash commands: /setup-coach /today /analyze-ride /plan-week /weekly-review
prompts/                     the same prompts as plain text (for Claude Desktop)
templates/                   layouts for your personal files
athlete/                     YOUR files: profile, training-analysis, events, training-log (git-ignored)
docs/
  death-ride-plan.md         season plan: base → build → specific → taper, plus benchmarks
  garmin-workouts.md         how workouts are built for the Edge 1060 (% FTP targets, JSON)
  glossary-ru-en.md          Russian ↔ English training terms
  claude-desktop-project.md  Project instructions if you use Claude Desktop
  setup-windows.md           step-by-step setup and troubleshooting
scripts/setup-windows.ps1    installs garmin_mcp, signs in to Garmin, prepares athlete/
```

## Quick start (Windows)

```powershell
winget install -e --id Python.Python.3.12
winget install -e --id Git.Git
git clone https://github.com/VladimirGumenny/cycling-coach.git
cd cycling-coach
powershell -ExecutionPolicy Bypass -File .\scripts\setup-windows.ps1   # add -ConfigureClaudeDesktop for the Desktop app
claude                                                                  # approve the "garmin" MCP server
/setup-coach
```

Full instructions are in [docs/setup-windows.md](docs/setup-windows.md).

### Claude Code or Claude Desktop?

**Claude Code** is recommended. The coach edits `athlete/training-log.md` and
`profile.md` itself, has slash commands, and can run the Sunday review on a schedule.
**Claude Desktop** works too (see [docs/claude-desktop-project.md](docs/claude-desktop-project.md)),
but Project files are read-only, so you paste the weekly log update in yourself.

## Your data and privacy

- Your Garmin password is never stored. The sign-in saves a token in
  `%USERPROFILE%\.garminconnect` (valid for about 6 months).
- Everything in `athlete/` (weight, HR, logs) is **git-ignored**, so this repo can be
  public. To keep your training history in git, make your copy **private** and remove the
  `athlete/*` lines from `.gitignore`.
- Garmin data goes to Claude when the coach fetches it, like any connector.

## Using it with other devices or goals

Nothing is hard-wired except the defaults in `CLAUDE.md`. Change the devices, goals and A-event in
`athlete/profile.md` and `athlete/events.md`, and replace `docs/death-ride-plan.md` with a plan for your event.
On macOS or Linux, change the `command` in `.mcp.json` to your venv's `bin/python`.

## Disclaimer

This is not medical advice. Check with a doctor before starting hard training, especially if
you're over 40 or have a heart condition. Stop and get checked if you have chest pain,
dizziness or unusual breathlessness.

## Credits

- [Rick Janssen](https://rickjanssen.com/updates/2026-12-04-eigen-ai-hardloopcoach-in-claude/) for the idea and the running version
- [Taxuspt/garmin_mcp](https://github.com/Taxuspt/garmin_mcp) and [python-garminconnect](https://github.com/cyberjunky/python-garminconnect)

MIT licensed.

# Windows setup, step by step

Takes about 15 minutes. You need: Windows 10/11, Git, a Garmin Connect account, and either
**Claude Code** or the **Claude Desktop** app.

## 1. Install Python 3.12 and Git

```powershell
winget install -e --id Python.Python.3.12
winget install -e --id Git.Git
```

Open a **new** PowerShell window afterwards.

## 2. Clone this repo

```powershell
cd $HOME\PycharmProjects     # or anywhere you like
git clone https://github.com/VladimirGumenny/cycling-coach.git
cd cycling-coach
```

## 3. Run the setup script

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\setup-windows.ps1 -ConfigureClaudeDesktop
```

It creates `%USERPROFILE%\garmin-mcp` (a Python venv), installs
[garmin_mcp](https://github.com/Taxuspt/garmin_mcp) and signs you in to Garmin Connect.
It asks for your email, password and, if you use it, the MFA code. The password is not
stored. A token goes into `%USERPROFILE%\.garminconnect` and is valid for about
6 months. Then it creates the `athlete\` files and, with `-ConfigureClaudeDesktop`, adds
the `garmin` server to Claude Desktop's config (with a backup).

Leave out `-ConfigureClaudeDesktop` if you only use Claude Code. The repo's `.mcp.json`
already points Claude Code at `%USERPROFILE%\garmin-mcp\Scripts\python.exe`.

> If sign-in prints `429 IP rate limited` and then `Authentication successful`, it worked.

## 4a. Claude Code (recommended)

```powershell
cd $HOME\PycharmProjects\cycling-coach
claude
```

Approve the project MCP server **garmin** when asked. Check it with `/mcp`. Then:

```
/setup-coach
```

Daily use: `/today`, `/analyze-ride`, `/plan-week`, `/weekly-review`. Or just talk to it.

## 4b. Claude Desktop

Restart Claude Desktop fully (tray icon → Quit). Ask "Show my latest Garmin ride" to test.
Then follow `docs/claude-desktop-project.md`.

## Maintenance

- **Update garmin_mcp:** `.\scripts\setup-windows.ps1 -SkipAuth`
- **Token expired (about every 6 months):** re-run the script without `-SkipAuth`. It verifies the token
  and signs in again if needed.
- **Logs (Desktop):** `%APPDATA%\Claude\logs\mcp-server-garmin.log`

## Troubleshooting

| Problem | Fix |
|---|---|
| `py` not found | Reinstall Python 3.12 with the launcher, then open a new terminal |
| Smart App Control blocks something | This setup uses `python.exe` from a venv, not `uvx`, to avoid this. If it still blocks, see the [garmin_mcp README](https://github.com/Taxuspt/garmin_mcp#troubleshooting) |
| Claude Code doesn't list `garmin` | Run `claude` from the repo folder, then check `/mcp`. Check the path in `.mcp.json` exists |
| Claude Desktop doesn't see it | Microsoft Store install? The config is in `%LOCALAPPDATA%\Packages\Claude_*\LocalCache\Roaming\Claude\`. The script handles this; restart Claude after editing |
| Workouts don't appear on the Edge | Sync the Edge (Connect app or Wi-Fi), then look in Training → Training Calendar |
| Garmin auto-FTP or zones look wrong | Ask the coach to verify them from your power curve, then update `athlete/profile.md` |

## Optional: automatic Sunday review

Claude Code can run headless from Windows Task Scheduler, e.g. every Sunday at 19:00:

```powershell
cd $HOME\PycharmProjects\cycling-coach
claude -p "/weekly-review" --allowedTools "mcp__garmin" "Read" "Edit" "Write"
```

The planning step only proposes workouts. Uploading still waits for your OK in an
interactive session. Your computer must be on (and awake) at that time.

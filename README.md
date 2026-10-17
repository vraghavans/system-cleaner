# System Cleaner

Automated Windows system cleanup scripts to free disk space on C: drive without removing installed applications.

## Scripts

| Script | Purpose |
|--------|---------|
| `status.ps1` | Check C: drive usage, WinSxS size, Camtasia status |
| `cleanup.ps1` | Run safe temp/cache cleanup |
| `scripts/clean-all.ps1` | Master script with all cleanup options |

## Usage

```powershell
# Check current status
.\status.ps1

# Run basic cleanup
.\cleanup.ps1

# Full cleanup with target
.\scripts\clean-all.ps1 -TargetFreeGB 50

# Deep analysis to find large folders
.\scripts\clean-all.ps1 -DeepClean

# Status only
.\scripts\clean-all.ps1 -StatusOnly
```

## What Gets Cleaned

- User temp files (`$env:TEMP`)
- Windows temp files
- Browser caches (Chrome, Edge)
- System caches (Prefetch, Thumbnails, D3D, CrashDumps)
- Windows Update download cache
- WinSxS component store (via DISM)
- CBS/System logs
- npm/yarn/pip caches
- Recycle bin

## What is Protected

- Camtasia 2026 (all locations)
- Installed applications
- Personal documents and media
- CrossDevice cloud files

## Requirements

- Windows PowerShell 5.1+
- Administrator privileges recommended (for WinSxS cleanup)

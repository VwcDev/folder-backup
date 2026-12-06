# folder-backup

Incremental folder backup with robocopy: only copies what changed, keeps a log, optional mirror mode.

A sane wrapper around robocopy for backing up a folder to another drive or a NAS. Only changed files are copied, so running it daily is fast. Every run leaves a log in `<destination>\_logs`.

## Usage

```
folder-backup "C:\Users\me\Documents" "E:\Backup"
folder-backup "D:\Projects" "\\nas\backup" mirror
```

## Notes

- `mirror` also deletes files from the backup that you deleted from the source. Leave it off if you want an archive that only grows.
- Skips node_modules, .git objects, Thumbs.db, desktop.ini and temp files.
- Exit code is 1 if robocopy reports a real failure, so you can use it in Task Scheduler.

## Install

Download `folder-backup.cmd` (or clone the repo) and run it from a terminal. Put it in a folder that is on your PATH to call it from anywhere. Windows 10 and 11, nothing else to install.

---

Part of a set of small Windows tools. More on [my profile](https://github.com/VwcDev). MIT licensed.

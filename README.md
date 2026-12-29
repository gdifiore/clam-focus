# clam-focus

Run a targeted, report-only ClamAV scan on Linux. Preview the targets first, scan them all, or check just the executable files behind running processes.

## Requirements

**ClamAV is required for scans.** `clam-focus` runs `clamscan` and uses its local signature database. It does not bundle ClamAV or update the database itself.

- **To scan** you need Linux with `/proc`, Bash 4+, GNU coreutils and `clamscan` in `/usr/bin` or `/bin`. The `clamd` daemon is optional.
- **To keep signatures current** we recommend [FreshClam](https://docs.clamav.net/manual/Usage/SignatureManagement.html), ClamAV’s database updater.
- **To install from GitHub** you need Git and GNU Make. Install `man` to read the manual.

## Set up ClamAV on Debian or Ubuntu

```sh
sudo apt update
sudo apt install clamav clamav-freshclam bash coreutils git make man-db
```

### Enable automatic signature updates

On systems using systemd, start FreshClam now and enable it at boot. Skip this step if another updater already manages your signatures. This service updates the database only. It does not schedule scans.

```sh
sudo systemctl enable --now clamav-freshclam.service
systemctl is-enabled clamav-freshclam.service
systemctl is-active clamav-freshclam.service
```

Look for `enabled` and `active`. Allow time for the first download, then run `clamscan --version`. Check that the output includes a database version and date alongside the engine version. If the database is missing or stale, check `sudo journalctl -u clamav-freshclam.service -n 50 --no-pager` and `/var/log/clamav/freshclam.log` if present.

Other distributions may use different package or service names. Use your distribution’s updater or run `sudo freshclam` manually when no updater is running. Keep signatures current after the first download.

## Install clam-focus

```sh
git clone https://github.com/gdifiore/clam-focus.git
cd clam-focus
make install
```

This installs the command in `~/.local/bin` and its manual in `~/.local/share/man/man1`. If needed, add `export PATH="$HOME/.local/bin:$PATH"` to your shell profile. For a system-wide installation, use `sudo make install PREFIX=/usr/local`.

## Usage

Run as your regular user.

```sh
clam-focus --list            # Preview targets without scanning
clam-focus                   # Scan all selected targets
clam-focus --processes-only  # Scan running executable files only
man clam-focus               # Read the manual
```

The default scan includes Downloads, Desktop, local commands, shell startup files, autostart entries, systemd units, cron jobs, temporary directories, shared memory files in `/dev/shm`, and readable process executables. See [the script](clam-focus.sh) for the exact paths.

## Reading the results

ClamAV prints detections and a summary. The script never requests deletion or quarantine. Exit codes are 0 for no reported detections or a successful preview, 1 for a detection, and 2 for an error.

The process check opens `/proc/PID/exe` once per distinct executable file. It cannot inspect live RAM, injected code, or scripts running inside an interpreter through this link. A process may exit before ClamAV opens the file. Permissions, size limits, and signature coverage also affect results. A clean report does not establish that the machine is malware-free.

## Test and uninstall

Run `make check` to test installation, command lookup, target listing, invalid options, and removal in a temporary directory without scanning your files.

Run `make uninstall` from the checkout to remove the commands and manual. For a system-wide installation, use `sudo make uninstall PREFIX=/usr/local`.

## License

[MIT](LICENSE)

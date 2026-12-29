# clam-focus

Run a targeted, report-only ClamAV scan on Linux. Preview the targets first, scan them all, or check just the executable files behind running processes.

## Install

You need Bash 4 or newer, GNU coreutils, GNU Make, and ClamAV with a current signature database. The script looks for `clamscan` in `/usr/bin` or `/bin`. Install `man` to read the manual.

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

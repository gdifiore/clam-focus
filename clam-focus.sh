#!/bin/bash
# Run as your normal user. No deletion, quarantine, or service changes.
set -eu
PATH=/usr/bin:/bin
case ${1:-} in
  ""|--list|--processes-only) ;;
  *) echo "Usage: $0 [--list | --processes-only]" >&2; exit 2 ;;
esac
targets=()
if [[ ${1:-} != --processes-only ]]; then
  for path in "$HOME"/{Downloads,Desktop,Applications,bin,.local/bin,.config/autostart,.config/systemd/user,.local/share/systemd/user,.local/share/applications,.bashrc,.bash_profile,.profile,.zshrc,.ssh/rc} \
    /tmp /var/tmp /dev/shm "/run/user/$UID" /usr/local/{bin,sbin} \
    /etc/{crontab,cron.*,systemd/system,init.d,xdg/autostart,profile,profile.d,ld.so.preload,rc.local} /var/spool/cron; do
    if [[ -e $path && ! -L $path ]]; then targets+=("$path"); fi
  done
fi
# /proc/PID/exe opens the executable file, even for some unlinked files.
# Deduplicate by device and inode. Processes may exit before scanning.
declare -A seen=()
skipped=0
for exe in /proc/[0-9]*/exe; do
  if [[ ! -r $exe ]] || ! key=$(stat -Lc '%d:%i' "$exe" 2>/dev/null); then
    ((skipped+=1))
    continue
  fi
  if [[ -z ${seen[$key]+yes} ]]; then
    seen[$key]=1
    targets+=("$exe")
  fi
done
echo "$skipped process entries inaccessible, gone, or without an executable." >&2
(( ${#targets[@]} )) || exit 2
if [[ ${1:-} == --list ]]; then printf '%q\n' "${targets[@]}"; exit 0; fi
# Only follow explicitly supplied file links. Never descend through directory links.
exec clamscan --recursive --infected --cross-fs=no --follow-dir-symlinks=0 \
  --follow-file-symlinks=1 "${targets[@]}"

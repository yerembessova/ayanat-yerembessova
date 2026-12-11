#!/usr/bin/env bash
# backup-share.sh - nightly backup of the file share on srv-tau01
#
# Purpose : archive /srv/share to /srv/backup (a separate disk) as tar.gz,
#           test the archive, keep the newest 7, log to /var/log/tau-backup.log.
# Usage   : sudo /usr/local/sbin/backup-share.sh    (normally run by the timer)
# Restore : sudo tar -xzf /srv/backup/share-YYYY-MM-DD_HHMM.tar.gz -C /tmp/restore
#
# Schedule: systemd timer (chosen over cron: output goes to the journal, and
# Persistent=true runs a missed backup after the server was switched off).
#   /etc/systemd/system/tau-backup.service
#     [Unit]
#     Description=Tau Coffee nightly share backup
#     [Service]
#     Type=oneshot
#     ExecStart=/usr/local/sbin/backup-share.sh
#   /etc/systemd/system/tau-backup.timer
#     [Unit]
#     Description=Run tau-backup every night at 02:30
#     [Timer]
#     OnCalendar=*-*-* 02:30:00
#     Persistent=true
#     [Install]
#     WantedBy=timers.target
#   Enable: sudo systemctl daemon-reload && sudo systemctl enable --now tau-backup.timer
#   Cron alternative, one line in /etc/cron.d/tau-backup:
#     30 2 * * * root /usr/local/sbin/backup-share.sh
#
# Why bash: tar, gzip, df, find and flock already do the real work on Ubuntu;
# bash only glues them together and needs no extra runtime on the server.
#
# Variables can be overridden for testing, e.g.
#   SRC=/tmp/s DEST=/tmp/b LOG_FILE=/tmp/b.log LOCK_FILE=/tmp/b.lock REQUIRE_MOUNT=no ./backup-share.sh
set -euo pipefail

SRC="${SRC:-/srv/share}"
DEST="${DEST:-/srv/backup}"
KEEP="${KEEP:-7}"
LOG_FILE="${LOG_FILE:-/var/log/tau-backup.log}"
LOCK_FILE="${LOCK_FILE:-/run/tau-backup.lock}"
REQUIRE_MOUNT="${REQUIRE_MOUNT:-yes}"

log() {
    local line
    line="$(date '+%F %T') [$1] $2"
    echo "$line"
    echo "$line" >> "$LOG_FILE"
}

fail() {
    log ERROR "$1"
    exit 1
}

# Only one backup at a time (a slow run must not overlap the next one)
exec 9> "$LOCK_FILE"
flock -n 9 || fail "another backup is still running"

[[ -d "$SRC" ]] || fail "source $SRC not found"
[[ -d "$DEST" ]] || fail "destination $DEST not found"
# If the backup disk is not mounted, writing to $DEST would fill the system disk
if [[ "$REQUIRE_MOUNT" == "yes" ]] && ! mountpoint -q "$DEST"; then
    fail "$DEST is not a mounted disk - refusing to fill the system disk"
fi

# Free space check: uncompressed size of the share is a safe upper bound
need=$(du -sb "$SRC" | cut -f1)
avail=$(df --output=avail -B1 "$DEST" | tail -n 1 | tr -d ' ')
((avail > need)) || fail "not enough space on $DEST: need $need bytes, have $avail"

stamp="$(date '+%Y-%m-%d_%H%M')"
archive="$DEST/share-$stamp.tar.gz"
tmp="$archive.part"
trap 'rm -f "$tmp"' EXIT

log INFO "start: $SRC -> $archive"
rc=0
tar --create --gzip --file "$tmp" \
    --directory "$(dirname "$SRC")" "$(basename "$SRC")" || rc=$?
# tar exit code 1 = a file changed while being read (someone was working): keep it
if ((rc > 1)); then
    fail "tar failed with exit code $rc"
elif ((rc == 1)); then
    log WARN "some files changed during backup; archive kept"
fi

tar --list --gzip --file "$tmp" > /dev/null || fail "archive test failed"
mv "$tmp" "$archive"
chmod 600 "$archive"
log INFO "archive ok: $(basename "$archive") ($(du -h "$archive" | cut -f1))"

# Rotation: keep the newest $KEEP archives by count, not by age, so a few
# failed nights never delete the last good backups.
mapfile -t archives < <(find "$DEST" -maxdepth 1 -type f -name 'share-*.tar.gz' | sort)
excess=$((${#archives[@]} - KEEP))
for ((i = 0; i < excess; i++)); do
    rm -f -- "${archives[i]}"
    log INFO "rotated out $(basename "${archives[i]}")"
done

log INFO "done: $(find "$DEST" -maxdepth 1 -type f -name 'share-*.tar.gz' | wc -l) archives kept"

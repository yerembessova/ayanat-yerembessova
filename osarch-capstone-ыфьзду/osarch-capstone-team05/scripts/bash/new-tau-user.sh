#!/usr/bin/env bash
# new-tau-user.sh - onboard a Tau Coffee employee on srv-tau01 (Ubuntu 24.04)
#
# Purpose : create a Linux account used only for file-share access, add it to
#           tau-staff and to its department group, make sure the department
#           folder and a personal folder exist on the share, log every action.
# Usage   : sudo ./new-tau-user.sh <username> <office|design|management|floor>
#   e.g.  : sudo ./new-tau-user.sh aigerimn office
#           then set the share password once: sudo smbpasswd -a aigerimn
# Idempotent: safe to run again. Existing users, groups and folders are kept;
#           only missing pieces are added and permissions are re-applied.
# Why bash: the server runs Ubuntu. useradd, groupadd and install are the
#           native tools, bash is on every install, and nothing extra (such as
#           PowerShell) has to be installed and patched on the server.
set -euo pipefail

readonly SHARE_ROOT="/srv/share"
readonly STAFF_GROUP="tau-staff"
readonly LOG_FILE="/var/log/tau-onboarding.log"

log() {
    local line
    line="$(date '+%F %T') [$1] $2"
    echo "$line"
    echo "$line" >> "$LOG_FILE"
}

die() {
    log ERROR "$1"
    exit 1
}

if [[ $# -ne 2 ]]; then
    echo "Usage: sudo $0 <username> <office|design|management|floor>" >&2
    exit 2
fi
if [[ $EUID -ne 0 ]]; then
    echo "Run as root (sudo)." >&2
    exit 1
fi

user="$1"
dept="$2"

[[ "$user" =~ ^[a-z][a-z0-9]{1,19}$ ]] \
    || die "bad username '$user' (lowercase letters and digits, 2-20 chars)"
case "$dept" in
    office | design | management | floor) ;;
    *) die "unknown department '$dept'" ;;
esac
[[ -d "$SHARE_ROOT" ]] || die "$SHARE_ROOT does not exist - set up the share first"

dept_group="tau-$dept"
log INFO "onboarding '$user' into '$dept' (run by ${SUDO_USER:-root})"

# 1. Groups
for g in "$STAFF_GROUP" "$dept_group"; do
    if getent group "$g" > /dev/null; then
        log INFO "group $g exists"
    else
        groupadd "$g"
        log INFO "created group $g"
    fi
done

# 2. User (no home directory, no shell: this account is only for the share)
if id "$user" &> /dev/null; then
    log INFO "user $user exists - not recreated"
else
    useradd --no-create-home --shell /usr/sbin/nologin \
        --comment "Tau Coffee $dept" "$user"
    log INFO "created user $user"
fi

# 3. Group membership
for g in "$STAFF_GROUP" "$dept_group"; do
    if [[ " $(id -nG "$user") " == *" $g "* ]]; then
        log INFO "$user already in $g"
    else
        usermod -aG "$g" "$user"
        log INFO "added $user to $g"
    fi
done

# 4. Folders on the share (install -d creates if missing and resets owner/mode)
install -d -o root -g "$STAFF_GROUP" -m 0750 "$SHARE_ROOT/users"
install -d -o root -g "$dept_group" -m 2770 "$SHARE_ROOT/$dept"
install -d -o "$user" -g "$STAFF_GROUP" -m 0700 "$SHARE_ROOT/users/$user"
log INFO "folders ok: $SHARE_ROOT/$dept (2770) and $SHARE_ROOT/users/$user (0700)"

# 5. Samba password is interactive, so only report whether it is still needed
if command -v pdbedit > /dev/null \
    && pdbedit -L 2> /dev/null | awk -F: -v u="$user" '$1 == u {f = 1} END {exit !f}'; then
    log INFO "samba account for $user exists"
else
    log WARN "next step: sudo smbpasswd -a $user"
fi

log INFO "done: $user"

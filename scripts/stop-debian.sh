#!/data/data/com.termux/files/usr/bin/bash

# ============================================================
#  AKIROU · DEBIAN XFCE STOPPER
# ============================================================

RESET='\033[0m'
BOLD='\033[1m'
DIM='\033[2m'

LAVENDER='\033[38;2;196;181;253m'
LAVENDER2='\033[38;2;167;139;250m'
WHITE='\033[38;2;245;245;245m'
GREEN='\033[38;2;134;239;172m'
YELLOW='\033[38;2;253;224;71m'
GRAY='\033[38;2;148;163;184m'
RED='\033[38;2;248;113;113m'

line() {
    printf "${LAVENDER2}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${RESET}\n"
}

step() {
    printf "${LAVENDER}◆${RESET} ${BOLD}${WHITE}%s${RESET}\n" "$1"
}

ok() {
    printf "  ${GREEN}✓${RESET} ${GRAY}%s${RESET}\n" "$1"
}

warn() {
    printf "  ${YELLOW}⚠${RESET} ${GRAY}%s${RESET}\n" "$1"
}

fail() {
    printf "  ${RED}✕${RESET} ${GRAY}%s${RESET}\n" "$1"
}

dots() {
    local text="$1"

    printf "  ${GRAY}%s" "$text"

    for _ in 1 2 3; do
        printf "${LAVENDER} •${RESET}"
        sleep 0.16
    done

    printf "\r\033[K"
}

clear

echo ""
line
echo ""
printf "  ${LAVENDER}${BOLD}✦  AKIROU · SESSION SHUTDOWN${RESET}\n"
printf "  ${GRAY}Debian XFCE · Termux:X11${RESET}\n"
echo ""
line
echo ""

# ============================================================
# 🖥️ Termux:X11
# ============================================================

step "Disconnecting display server"

PIDS=$(pgrep -f '^termux-x11 com\.termux\.x11 :1')

if [ -n "$PIDS" ]; then

    for pid in $PIDS; do
        printf "  ${GRAY}Stopping Termux:X11 ${LAVENDER2}·${RESET} "
        printf "${LAVENDER}PID ${WHITE}%s${RESET}\n" "$pid"

        kill -9 "$pid" 2>/dev/null
    done

    dots "Waiting for display server"

    sleep 0.5

else
    warn "Termux:X11 already stopped"
fi

echo ""

# ============================================================
# 🧹 X11 socket cleanup
# ============================================================

step "Cleaning display sockets"

if ! pgrep -f '^termux-x11 com\.termux\.x11 :1' >/dev/null 2>&1; then

    rm -f "$TMPDIR/.X11-unix/X1"
    rm -f "$TMPDIR/.X1-lock"

    ok "Removed X11 socket · X1"
    ok "Removed display lock · .X1-lock"

    echo ""

    printf "  ${LAVENDER}╭──────────────────────────────────────╮${RESET}\n"
    printf "  ${LAVENDER}│${RESET}                                      ${LAVENDER}│${RESET}\n"
    printf "  ${LAVENDER}│${RESET}   ${GREEN}✓${RESET} ${BOLD}${WHITE}SESSION DISCONNECTED${RESET}             ${LAVENDER}│${RESET}\n"
    printf "  ${LAVENDER}│${RESET}                                      ${LAVENDER}│${RESET}\n"
    printf "  ${LAVENDER}│${RESET}   ${GRAY}Display${RESET}     ${LAVENDER2}›${RESET}  ${WHITE}:1${RESET} ${GRAY}offline${RESET}            ${LAVENDER}│${RESET}\n"
    printf "  ${LAVENDER}│${RESET}   ${GRAY}Sockets${RESET}     ${LAVENDER2}›${RESET}  ${GREEN}clean${RESET}                 ${LAVENDER}│${RESET}\n"
    printf "  ${LAVENDER}│${RESET}                                      ${LAVENDER}│${RESET}\n"
    printf "  ${LAVENDER}╰──────────────────────────────────────╯${RESET}\n"

else

    fail "Termux:X11 is still alive"

    echo ""
    printf "  ${GRAY}Remaining processes:${RESET}\n"
    printf "${LAVENDER2}"
    pgrep -af termux-x11
    printf "${RESET}"

fi

echo ""
line
echo ""

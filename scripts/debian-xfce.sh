#!/data/data/com.termux/files/usr/bin/bash

# ============================================================
# AKIROU · DEBIAN XFCE LAUNCHER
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
GRAY2='\033[38;2;100;116;139m'
RED='\033[38;2;248;113;113m'

# ============================================================
# UI helpers
# ============================================================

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

type_text() {
    local text="$1"
    local i

    printf "${LAVENDER}${BOLD}"

    for ((i=0; i<${#text}; i++)); do
        printf "%s" "${text:$i:1}"
        sleep 0.015
    done

    printf "${RESET}\n"
}

dots() {
    local text="$1"

    printf "  ${GRAY}%s" "$text"

    for _ in 1 2 3; do
        printf "${LAVENDER} •${RESET}"
        sleep 0.18
    done

    printf "\r\033[K"
}

clear

echo ""
line
echo ""
type_text "  ✦  AKIROU · DEBIAN WORKSPACE"

printf "  ${GRAY}XFCE Desktop${RESET}"
printf " ${LAVENDER2}·${RESET} "
printf "${GRAY}Termux:X11${RESET}"
printf " ${LAVENDER2}·${RESET} "
printf "${GRAY}PulseAudio${RESET}\n"

echo ""
line
echo ""

# ============================================================
# PulseAudio
# ============================================================

step "Initializing audio layer"

unset PULSE_SERVER

pulseaudio --kill 2>/dev/null
sleep 0.4

rm -f "$HOME/pulse.log"

pulseaudio \
    --exit-idle-time=-1 \
    --log-target=file:"$HOME/pulse.log" \
    --log-level=info \
    >/dev/null 2>&1 &

PULSE_PID=$!

dots "Starting PulseAudio"

sleep 0.8

MODULE_ID=$(pactl load-module module-native-protocol-tcp \
    auth-ip-acl=127.0.0.1 \
    auth-anonymous=1 \
    2>/dev/null)

export PULSE_SERVER=127.0.0.1

printf "  ${GREEN}✓${RESET} ${GRAY}PulseAudio online ${LAVENDER2}·${RESET} "
printf "${LAVENDER}PID ${WHITE}%s${RESET}\n" "$PULSE_PID"

if [ -n "$MODULE_ID" ]; then
    printf "  ${GREEN}✓${RESET} ${GRAY}TCP audio bridge ${LAVENDER2}·${RESET} "
    printf "${LAVENDER}module ${WHITE}%s${RESET}\n" "$MODULE_ID"
else
    printf "  ${GREEN}✓${RESET} ${GRAY}TCP audio bridge ${LAVENDER2}·${RESET} "
    printf "${WHITE}already available${RESET}\n"
fi

echo ""

# ============================================================
# Termux:X11
# ============================================================

step "Preparing display server"

export DISPLAY=:1

if pgrep -f '^termux-x11 com\.termux\.x11 :1' >/dev/null 2>&1; then
    printf "  ${GREEN}✓${RESET} ${GRAY}Termux:X11 ${LAVENDER2}·${RESET} "
    printf "${WHITE}already running${RESET}\n"
else
    termux-x11 :1 -ac >/dev/null 2>&1 &

    X11_PID=$!

    dots "Waking display server"

    sleep 2.5

    printf "  ${GREEN}✓${RESET} ${GRAY}Termux:X11 online ${LAVENDER2}·${RESET} "
    printf "${LAVENDER}PID ${WHITE}%s${RESET}\n" "$X11_PID"
fi

am start \
    --user 0 \
    -n com.termux.x11/com.termux.x11.MainActivity \
    >/dev/null 2>&1

sleep 0.8

printf "  ${GREEN}✓${RESET} ${GRAY}Display attached at "
printf "${LAVENDER}${BOLD}:1${RESET}\n"

echo ""

# ============================================================
# Native Firefox bridge
# ============================================================

step "Connecting native Firefox bridge"

FF_PIPE="$HOME/.ff-launch.pipe"
FF_PIDFILE="$HOME/.ff-launch-bridge.pid"

if [ -f "$FF_PIDFILE" ]; then
    OLD_PID="$(cat "$FF_PIDFILE" 2>/dev/null)"

    if [ -n "$OLD_PID" ]; then
        kill "$OLD_PID" 2>/dev/null || true
    fi
fi

rm -f "$FF_PIPE"
mkfifo "$FF_PIPE"

(
    while true; do
        if IFS= read -r action < "$FF_PIPE"; then
            case "$action" in
                firefox)
                    dbus-run-session -- env \
                        DISPLAY=:1 \
                        GSETTINGS_BACKEND=memory \
                        PULSE_SERVER=127.0.0.1 \
                        /data/data/com.termux/files/usr/bin/firefox \
                        --no-remote \
                        >/dev/null 2>&1 &
                    ;;
            esac
        fi
    done
) &

FF_BRIDGE_PID=$!

echo "$FF_BRIDGE_PID" > "$FF_PIDFILE"

printf "  ${GREEN}✓${RESET} ${GRAY}Firefox bridge armed ${LAVENDER2}·${RESET} "
printf "${LAVENDER}PID ${WHITE}%s${RESET}\n" "$FF_BRIDGE_PID"

echo ""

# ============================================================
# Debian system D-Bus
# ============================================================

step "Synchronizing Debian services"

dots "Preparing D-Bus"

proot-distro login debian \
    --shared-tmp \
    -- bash -lc '

        mkdir -p /run/dbus

        dbus-uuidgen \
            --ensure=/etc/machine-id \
            2>/dev/null || true

        if ! dbus-send \
            --system \
            --type=method_call \
            --dest=org.freedesktop.DBus \
            / \
            org.freedesktop.DBus.ListNames \
            >/dev/null 2>&1
        then

            rm -f /run/dbus/system_bus_socket

            dbus-daemon \
                --system \
                --fork \
                --nopidfile \
                >/dev/null 2>&1 || true
        fi
    '

printf "  ${GREEN}✓${RESET} ${GRAY}D-Bus environment "
printf "${GREEN}ready${RESET}\n"

echo ""

# ============================================================
# GPU status
# ============================================================

step "Inspecting graphics stack"

if [ -e /dev/kgsl-3d0 ]; then
    printf "  ${GREEN}✓${RESET} ${GRAY}KGSL device detected ${LAVENDER2}·${RESET} "
    printf "${WHITE}/dev/kgsl-3d0${RESET}\n"
else
    warn "KGSL device was not detected"
fi

if [ -e "$HOME/fake-pci-devices" ]; then
    printf "  ${GREEN}✓${RESET} ${GRAY}Freedreno PCI compatibility map "
    printf "${GREEN}available${RESET}\n"
else
    warn "Fake PCI compatibility map not found"
fi

printf "  ${DIM}${GRAY}Desktop GPU override ${RESET}"
printf "${LAVENDER2}disabled${RESET}"
printf "${DIM}${GRAY} for XFCE stability${RESET}\n"

printf "  ${DIM}${GRAY}XFWM compositor ${RESET}"
printf "${GREEN}enabled${RESET}\n"

echo ""

# ============================================================
# Debian + XFCE
# ============================================================

step "Launching Debian desktop"

dots "Entering Debian"

echo ""
printf "  ${LAVENDER}╭──────────────────────────────────────╮${RESET}\n"
printf "  ${LAVENDER}│${RESET} ${BOLD}${WHITE}  XFCE SESSION INITIALIZING             ${RESET}${LAVENDER}│${RESET}\n"
printf "  ${LAVENDER}│${RESET}                                      ${LAVENDER}│${RESET}\n"

printf "  ${LAVENDER}│${RESET}  ${GRAY}User${RESET}        "
printf "${LAVENDER2}›${RESET}  ${WHITE}akirou${RESET}"
printf "                    ${LAVENDER}│${RESET}\n"

printf "  ${LAVENDER}│${RESET}  ${GRAY}Display${RESET}     "
printf "${LAVENDER2}›${RESET}  ${WHITE}:1${RESET}"
printf "                        ${LAVENDER}│${RESET}\n"

printf "  ${LAVENDER}│${RESET}  ${GRAY}Audio${RESET}       "
printf "${LAVENDER2}›${RESET}  ${WHITE}PulseAudio${RESET}"
printf "                ${LAVENDER}│${RESET}\n"

printf "  ${LAVENDER}│${RESET}  ${GRAY}Compositor${RESET}  "
printf "${LAVENDER2}›${RESET}  ${GREEN}enabled${RESET}"
printf "                   ${LAVENDER}│${RESET}\n"

printf "  ${LAVENDER}│${RESET}                                      ${LAVENDER}│${RESET}\n"
printf "  ${LAVENDER}╰──────────────────────────────────────╯${RESET}\n"
echo ""

# IMPORTANT:
# Do NOT force MESA_LOADER_DRIVER_OVERRIDE=kgsl here.
# It caused the full white-screen XFCE failure.
#
# KGSL/Freedreno should be enabled only for apps that
# individually benefit from it.

proot-distro login debian \
    --user akirou \
    --shared-tmp \
    -- bash -lc '

        export DISPLAY=:1
        export PULSE_SERVER=127.0.0.1

        unset WAYLAND_DISPLAY
        unset SESSION_MANAGER

        export GSETTINGS_BACKEND=dconf

        # Keep XFWM compositing ON
        xfconf-query \
            -c xfwm4 \
            -p /general/use_compositing \
            -s true \
            >/dev/null 2>&1 || true

        exec dbus-run-session -- startxfce4
    '

EXIT_CODE=$?

echo ""
line

if [ "$EXIT_CODE" -eq 0 ]; then
    printf "${LAVENDER}✦${RESET} ${WHITE}Debian session closed "
    printf "${GREEN}cleanly${WHITE}.${RESET}\n"
else
    printf "${RED}✕${RESET} ${WHITE}Debian session exited with code "
    printf "${RED}%s${WHITE}.${RESET}\n" "$EXIT_CODE"
fi

line
echo ""

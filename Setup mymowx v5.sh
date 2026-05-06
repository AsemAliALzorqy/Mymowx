#!/data/data/com.termux/files/usr/bin/bash

# ══════════════════════════════════════════
#   MyMowx Complete Setup v5.0
#   Author  : Asem Alzuoraqy
#   License : MIT
#   Smart Android Version Detection
# ══════════════════════════════════════════

FAILED=()

# ══════════════════════════════════════════
#   DETECT ANDROID — Full Profile
# ══════════════════════════════════════════

ANDROID_VER=$(getprop ro.build.version.release 2>/dev/null | cut -d. -f1)
ANDROID_API=$(getprop ro.build.version.sdk    2>/dev/null)
DEVICE_MODEL=$(getprop ro.product.model       2>/dev/null)
DEVICE_BRAND=$(getprop ro.product.brand       2>/dev/null)
ARCH=$(uname -m 2>/dev/null)

ANDROID_VER=${ANDROID_VER:-0}
ANDROID_API=${ANDROID_API:-0}
DEVICE_MODEL=${DEVICE_MODEL:-Unknown}
DEVICE_BRAND=${DEVICE_BRAND:-Unknown}
ARCH=${ARCH:-unknown}

# ── Tier Classification ─────────────────
# TIER A : Android 10–13+  (API 29-33+)  → Full support
# TIER B : Android 8–9     (API 26-28)   → Partial support
# TIER C : Android 7       (API 24-25)   → Limited support
# TIER D : Android ≤6      (API ≤23)     → Minimal / unsupported

if   [ "$ANDROID_API" -ge 29 ] 2>/dev/null; then TIER="A"
elif [ "$ANDROID_API" -ge 26 ] 2>/dev/null; then TIER="B"
elif [ "$ANDROID_API" -ge 24 ] 2>/dev/null; then TIER="C"
else                                              TIER="D"; fi

# ── Colors ────────────────────────────────
R='\033[0m'; B='\033[1m'; DIM='\033[2m'
GR='\033[38;5;82m';  RD='\033[38;5;196m'
CY='\033[38;5;39m';  YL='\033[38;5;220m'
GY='\033[38;5;238m'; WH='\033[38;5;255m'
PU='\033[38;5;135m'; TL='\033[38;5;43m'
BL='\033[38;5;75m'

ok()    { printf "  ${GR}[OK]${R} %s\n"   "$1"; }
fail()  { printf "  ${RD}[!!]${R} %s\n"   "$1"; }
info()  { printf "  ${CY}[..]${R} %s\n"   "$1"; }
warn()  { printf "  ${YL}[**]${R} %s\n"   "$1"; }
skip()  { printf "  ${GY}[--]${R} %s\n"   "$1"; }
tier_ok(){ printf "  ${PU}[T${TIER}]${R} %s\n" "$1"; }

step() {
    echo
    printf "${GY}──────────────────────────────${R}\n"
    printf "  ${B}${WH}%s${R}\n" "$1"
    printf "${GY}──────────────────────────────${R}\n"
}

retry() {
    local attempts=$1 delay=$2; shift 2
    for i in $(seq 1 $attempts); do
        "$@" && return 0
        [ $i -lt $attempts ] && warn "Retry $i/$attempts..." && sleep $delay
    done
    return 1
}

# ══════════════════════════════════════════
#   BANNER
# ══════════════════════════════════════════
clear; echo
printf "${GY}"; printf '%*s' 36 '' | tr ' ' '='; printf "${R}\n"
printf "${GY}|${R}${CY}${B}  MyMowx Setup v5.0                ${R}${GY}|${R}\n"
printf "${GY}|${R}${DIM}  Smart Android Detection          ${R}${GY}|${R}\n"
printf "${GY}|${R}${DIM}  Author: Asem Alzuoraqy          ${R}${GY}|${R}\n"
printf "${GY}|${R}${DIM}  (c) 2025 All rights reserved    ${R}${GY}|${R}\n"
printf "${GY}"; printf '%*s' 36 '' | tr ' ' '='; printf "${R}\n"
echo

# ── Device Info Block ──────────────────
printf "${GY}┌──────────────────────────────────┐${R}\n"
printf "${GY}│${R}  ${B}${WH}Device Information${R}%*s${GY}│${R}\n" 16 ''
printf "${GY}├──────────────────────────────────┤${R}\n"
printf "${GY}│${R}  Brand   : ${WH}%-24s${R}${GY}│${R}\n" "$DEVICE_BRAND"
printf "${GY}│${R}  Model   : ${WH}%-24s${R}${GY}│${R}\n" "${DEVICE_MODEL:0:24}"
printf "${GY}│${R}  Android : ${CY}%-5s${R}  API: ${CY}%-14s${R}${GY}│${R}\n" "$ANDROID_VER" "$ANDROID_API"
printf "${GY}│${R}  Arch    : ${TL}%-24s${R}${GY}│${R}\n" "$ARCH"

case "$TIER" in
    A) printf "${GY}│${R}  Tier    : ${GR}${B}A — Full Support${R}%*s${GY}│${R}\n" 10 '' ;;
    B) printf "${GY}│${R}  Tier    : ${YL}${B}B — Partial Support${R}%*s${GY}│${R}\n" 7 '' ;;
    C) printf "${GY}│${R}  Tier    : ${RD}${B}C — Limited Support${R}%*s${GY}│${R}\n" 7 '' ;;
    D) printf "${GY}│${R}  Tier    : ${RD}${B}D — Unsupported${R}%*s${GY}│${R}\n" 11 '' ;;
esac

printf "${GY}└──────────────────────────────────┘${R}\n\n"

# ── Tier D: Hard stop ─────────────────
if [ "$TIER" = "D" ]; then
    printf "  ${RD}${B}Android $ANDROID_VER (API $ANDROID_API) is not supported.${R}\n"
    printf "  ${YL}Minimum requirement: Android 7 (API 24)${R}\n\n"
    exit 1
fi

# ── Tier C: Warning ───────────────────
if [ "$TIER" = "C" ]; then
    warn "Android $ANDROID_VER detected — limited features"
    warn "yt-dlp & FFmpeg may not install fully"
    printf "  ${YL}Continue anyway? [y/N]:${R} "
    read -r ans
    [[ "$ans" =~ ^[Yy]$ ]] || exit 0
    echo
fi

# ══════════════════════════════════════════
#   STEP 0 — Internet Check
# ══════════════════════════════════════════
step "0/6  Internet Connection"

check_internet() {
    ping -c 1 -W 3 8.8.8.8 >/dev/null 2>&1 && return 0
    ping -c 1 -W 3 1.1.1.1 >/dev/null 2>&1 && return 0
    curl -s --max-time 5 https://google.com >/dev/null 2>&1 && return 0
    return 1
}

if check_internet; then
    ok "Internet connected"
else
    fail "No internet — cannot continue"
    printf "\n  ${RD}Connect to WiFi or mobile data first.${R}\n\n"
    exit 1
fi

# ══════════════════════════════════════════
#   STEP 1 — Storage Permission
#   Strategy differs by Android tier
# ══════════════════════════════════════════
step "1/6  Storage Permission"

storage_ok() {
    [ -d "/sdcard/Download" ] && [ -w "/sdcard/Download" ]
}

# ── Tier A: Android 10-12 (API 29-31) ────
# ── Tier A: Android 13+  (API 33+)  ──────
#    Android 13 changed storage model → needs longer wait

if storage_ok; then
    ok "Storage already granted"
else
    case "$TIER" in
        A)
            if [ "$ANDROID_API" -ge 33 ] 2>/dev/null; then
                info "Android 13+ detected — using scoped storage method..."
                printf "y\n" | termux-setup-storage 2>/dev/null
                info "Waiting for permission dialog (Android 13 needs more time)..."
                sleep 8
            else
                info "Android 10-12 — requesting storage..."
                printf "y\n" | termux-setup-storage 2>/dev/null
                sleep 4
            fi
            ;;
        B)
            info "Android 8/9 — legacy storage request..."
            termux-setup-storage 2>/dev/null
            sleep 5
            ;;
        C)
            info "Android 7 — manual permission required"
            warn "Go to: Settings > Apps > Termux > Permissions > Storage"
            termux-setup-storage 2>/dev/null
            sleep 6
            ;;
    esac

    if storage_ok; then
        ok "Storage granted"
    else
        warn "Please tap ALLOW in the popup, then press Enter..."
        read -r _
        if storage_ok; then
            ok "Storage granted after manual tap"
        else
            fail "Storage permission failed"
            FAILED+=("Storage — Settings > Apps > Termux > Permissions > Storage")
        fi
    fi
fi

# ══════════════════════════════════════════
#   STEP 2 — Package System
#   Mirror & pkg behavior varies by tier
# ══════════════════════════════════════════
step "2/6  Package System"

info "Fixing broken packages..."
dpkg --configure -a 2>/dev/null
apt-get -f install -y 2>/dev/null
ok "Package state clean"

# Tier C may need a specific mirror
if [ "$TIER" = "C" ]; then
    info "Android 7: switching to stable mirror..."
    sed -i 's|https://packages.termux.dev/apt/termux-main|https://grimler.se/termux/termux-packages-24|g' \
        "$PREFIX/etc/apt/sources.list" 2>/dev/null || true
fi

info "Updating package lists..."
retry 3 2 pkg update -y 2>/dev/null
ok "Package lists updated"

info "Full system upgrade..."
pkg upgrade -y -o Dpkg::Options::="--force-confnew" 2>/dev/null
ok "System upgraded"

# ── Python ────────────────────────────────
install_python() {
    python3 --version &>/dev/null && return 0
    pkg install -y python 2>/dev/null
    python3 --version &>/dev/null
}

if retry 3 2 install_python; then
    ok "Python: $(python3 --version 2>&1)"
else
    fail "Python install failed"
    FAILED+=("Python — run: pkg install python")
fi

# ── FFmpeg ────────────────────────────────
# Tier C: FFmpeg may fail — mark as optional
ffmpeg_works() { ffmpeg -version &>/dev/null; }

install_ffmpeg() {
    ffmpeg_works && return 0
    pkg upgrade -y ffmpeg 2>/dev/null
    pkg install -y ffmpeg 2>/dev/null
    ffmpeg_works && return 0

    if [ "$TIER" != "C" ]; then
        pkg install -y libplacebo 2>/dev/null
        dpkg --configure -a 2>/dev/null
        pkg reinstall -y ffmpeg 2>/dev/null
        ffmpeg_works && return 0
        pkg uninstall -y ffmpeg libplacebo 2>/dev/null
        pkg install -y ffmpeg 2>/dev/null
        ffmpeg_works && return 0
    fi
    return 1
}

if retry 3 3 install_ffmpeg; then
    ok "FFmpeg: $(ffmpeg -version 2>&1 | head -1 | cut -c1-38)"
else
    if [ "$TIER" = "C" ]; then
        warn "FFmpeg unavailable on Android 7 — MP3 disabled"
        FAILED+=("FFmpeg — not supported on Android 7 (video only)")
    else
        fail "FFmpeg failed — MP3 unavailable"
        FAILED+=("FFmpeg — run: pkg upgrade && pkg install ffmpeg")
    fi
fi

# ── Termux:API ────────────────────────────
# Tier B/C: notifications may not work fully
install_api() {
    command -v termux-notification &>/dev/null && return 0
    pkg install -y termux-api 2>/dev/null
    command -v termux-notification &>/dev/null
}

if [ "$TIER" = "A" ]; then
    if retry 3 2 install_api; then
        if termux-toast "MyMowx OK" 2>/dev/null; then
            ok "Termux:API linked and working"
        else
            warn "Termux:API installed — open the app once to activate"
            FAILED+=("Termux:API — open Termux:API app manually once")
        fi
    else
        warn "Termux:API failed — notifications disabled"
        FAILED+=("Termux:API — install from F-Droid")
    fi
else
    # Tier B/C: try but don't fail hard
    install_api 2>/dev/null
    if command -v termux-notification &>/dev/null; then
        ok "Termux:API installed (limited on Android $ANDROID_VER)"
    else
        skip "Termux:API skipped — Android $ANDROID_VER has limited support"
    fi
fi

# ── yt-dlp ────────────────────────────────
ytdlp_works() { yt-dlp --version &>/dev/null; }

install_ytdlp() {
    if ytdlp_works; then
        yt-dlp -U -q 2>/dev/null; return 0
    fi

    # Tier A/B: try pip first
    if [ "$TIER" != "C" ]; then
        pip install -q --upgrade yt-dlp 2>/dev/null
        ytdlp_works && return 0
        pip3 install -q --upgrade yt-dlp 2>/dev/null
        ytdlp_works && return 0
    fi

    # All tiers: binary fallback (works on all architectures)
    local BIN_URL="https://github.com/yt-dlp/yt-dlp/releases/latest/download/yt-dlp"
    if [ "$ARCH" = "aarch64" ] || [ "$ARCH" = "arm64" ]; then
        BIN_URL="https://github.com/yt-dlp/yt-dlp/releases/latest/download/yt-dlp_linux_aarch64"
    elif [[ "$ARCH" == arm* ]]; then
        BIN_URL="https://github.com/yt-dlp/yt-dlp/releases/latest/download/yt-dlp_linux_armv7l"
    fi

    info "Downloading yt-dlp binary for $ARCH..."
    curl -L --retry 3 --retry-delay 2 "$BIN_URL" \
        -o "$PREFIX/bin/yt-dlp" 2>/dev/null
    chmod +x "$PREFIX/bin/yt-dlp" 2>/dev/null
    ytdlp_works && return 0

    # Last resort: nightly
    curl -L --retry 3 \
        "https://yt-dlp.github.io/yt-dlp-nightly-builds/yt-dlp" \
        -o "$PREFIX/bin/yt-dlp" 2>/dev/null
    chmod +x "$PREFIX/bin/yt-dlp" 2>/dev/null
    ytdlp_works && return 0
    return 1
}

if retry 3 2 install_ytdlp; then
    ok "yt-dlp: $(yt-dlp --version 2>/dev/null)"
else
    fail "yt-dlp install failed"
    FAILED+=("yt-dlp — check internet and retry")
fi

# ══════════════════════════════════════════
#   STEP 3 — Create Folders
# ══════════════════════════════════════════
step "3/6  Creating Folders"

mkdir -p "$HOME/.mymowx/logs"
mkdir -p "$HOME/bin"
mkdir -p "/sdcard/Download/MyMowx/Videos"
mkdir -p "/sdcard/Download/MyMowx/Audio"
ok "~/.mymowx/logs/"
ok "/sdcard/Download/MyMowx/Videos/"
ok "/sdcard/Download/MyMowx/Audio/"

# Save device profile for main script
cat > "$HOME/.mymowx/device_profile" << EOF
ANDROID_VER=$ANDROID_VER
ANDROID_API=$ANDROID_API
DEVICE_BRAND=$DEVICE_BRAND
DEVICE_MODEL=$DEVICE_MODEL
ARCH=$ARCH
TIER=$TIER
FFMPEG_OK=$(ffmpeg -version &>/dev/null && echo 1 || echo 0)
TERMUX_API_OK=$(command -v termux-notification &>/dev/null && echo 1 || echo 0)
EOF
ok "Device profile saved (~/.mymowx/device_profile)"

# ══════════════════════════════════════════
#   STEP 4 — Write mymowx.sh
#   Adapts UI and features based on TIER
# ══════════════════════════════════════════
step "4/6  Writing Main Script"

cat > "$HOME/.mymowx/mymowx.sh" << 'MYMOWX'
#!/data/data/com.termux/files/usr/bin/bash
# ──────────────────────────────────────────
#  MyMowx v5.0 — Main Script
#  Author  : Asem Alzuoraqy
#  License : MIT
#  (c) 2025 All rights reserved
# ──────────────────────────────────────────

# ── Load device profile ──────────────────
PROFILE="$HOME/.mymowx/device_profile"
[ -f "$PROFILE" ] && source "$PROFILE"
TIER=${TIER:-A}
FFMPEG_OK=${FFMPEG_OK:-1}
TERMUX_API_OK=${TERMUX_API_OK:-1}

DOWNLOAD_DIR="/sdcard/Download/MyMowx"
VIDEO_DIR="$DOWNLOAD_DIR/Videos"
AUDIO_DIR="$DOWNLOAD_DIR/Audio"
LOG_FILE="$HOME/.mymowx/logs/mymowx.log"
HISTORY_FILE="$HOME/.mymowx/history"
TIMESTAMP=$(date '+%Y-%m-%d %H:%M:%S')
NOTIF_ID=9911

mkdir -p "$VIDEO_DIR" "$AUDIO_DIR" "$(dirname $LOG_FILE)"

TW=$(tput cols 2>/dev/null || echo 40)
[ "$TW" -lt 32 ] && TW=32
[ "$TW" -gt 60 ] && TW=60
IW=$((TW-4))

R='\033[0m'; B='\033[1m'; DIM='\033[2m'
CY='\033[38;5;39m';  GR='\033[38;5;82m';  YL='\033[38;5;220m'
RD='\033[38;5;196m'; PU='\033[38;5;135m'; WH='\033[38;5;255m'
GY='\033[38;5;238m'; TL='\033[38;5;43m';  BL='\033[38;5;75m'

log()   { echo "[$TIMESTAMP] $1" >> "$LOG_FILE"; }
line()  { printf "${GY}"; printf '%*s' "$TW" '' | tr ' ' '-'; printf "${R}\n"; }
dline() { printf "${GY}"; printf '%*s' "$TW" '' | tr ' ' '='; printf "${R}\n"; }

BLOCK=$(printf '\xe2\x96\x88')
EMPTY=$(printf '\xe2\x96\x91')

# ── Notifications (Tier A only) ───────────
notif_progress() {
    [ "$TERMUX_API_OK" = "1" ] || return
    termux-notification --id $NOTIF_ID \
        --title "MyMowx $1%" \
        --content "Speed: $2  ETA: $3" \
        --icon download --ongoing 2>/dev/null &
}

notif_done() {
    [ "$TERMUX_API_OK" = "1" ] || return
    command -v termux-notification-remove &>/dev/null && \
        termux-notification-remove $NOTIF_ID 2>/dev/null
    termux-notification --id $((NOTIF_ID+1)) \
        --title "MyMowx: $1" --content "$2" --icon download \
        --button1 "Open File" --button1-action "termux-open \"$3\"" \
        --button2 "Share"     --button2-action "termux-share \"$3\"" 2>/dev/null &
}

notif_dismiss() {
    [ "$TERMUX_API_OK" = "1" ] || return
    command -v termux-notification-remove &>/dev/null && \
        termux-notification-remove $NOTIF_ID 2>/dev/null
}

# ── Banner ────────────────────────────────
banner() {
    clear; echo
    printf "${GY}"; printf '%*s' "$TW" '' | tr ' ' '*'; printf "${R}\n"
    printf "${GY}*${R}%*s${GY}*${R}\n" $((TW-2)) ''
    local p=$(( (TW-2-12)/2 ))
    printf "${GY}*${R}%*s${B}${CY}MY${PU}MO${CY}WX${R}  ${DIM}${WH}v5.0${R}%*s${GY}*${R}\n" $p '' $p ''
    local q=$(( (TW-2-13)/2 ))
    printf "${GY}*${R}%*s${DIM}yt-dlp engine${R}%*s${GY}*${R}\n" $q '' $q ''

    # Show tier badge
    local tier_label="Tier ${TIER} | Android ${ANDROID_VER:-?}"
    local tp=$(( (TW-2-${#tier_label})/2 ))
    case "$TIER" in
        A) printf "${GY}*${R}%*s${GR}${DIM}%s${R}%*s${GY}*${R}\n" $tp '' "$tier_label" $tp '' ;;
        B) printf "${GY}*${R}%*s${YL}${DIM}%s${R}%*s${GY}*${R}\n" $tp '' "$tier_label" $tp '' ;;
        C) printf "${GY}*${R}%*s${RD}${DIM}%s${R}%*s${GY}*${R}\n" $tp '' "$tier_label" $tp '' ;;
    esac

    printf "${GY}*${R}%*s${GY}*${R}\n" $((TW-2)) ''
    printf "${GY}"; printf '%*s' "$TW" '' | tr ' ' '*'; printf "${R}\n"
    echo
}

# ── Fetch video info ──────────────────────
fetch_info() {
    printf " ${DIM}Fetching info...${R}\n"
    local raw
    raw=$(yt-dlp --dump-json --no-playlist "$1" 2>/dev/null)
    if [ -z "$raw" ]; then
        printf " ${YL}! Could not fetch info${R}\n\n"
        INFO_TITLE="Unknown"; INFO_DURATION="N/A"; INFO_SIZE="N/A"; return
    fi
    INFO_TITLE=$(echo "$raw" | python3 -c \
        "import sys,json;t=json.load(sys.stdin).get('title','');print(t[:${IW}])" 2>/dev/null)
    INFO_DURATION=$(echo "$raw" | python3 -c "
import sys,json
d=json.load(sys.stdin);s=d.get('duration',0)
print(f'{int(s)//60}:{int(s)%60:02d}' if s else 'N/A')" 2>/dev/null)
    INFO_SIZE=$(echo "$raw" | python3 -c "
import sys,json
d=json.load(sys.stdin)
b=d.get('filesize') or d.get('filesize_approx',0)
print(f'{b/1024/1024:.1f}MB' if b else 'N/A')" 2>/dev/null)
    echo; line
    printf " ${DIM}Title:${R} ${B}${WH}%s${R}\n" "${INFO_TITLE:0:$IW}"
    printf " ${DIM}Dur  :${R} ${TL}%s${R}   ${DIM}Size:${R} ${BL}%s${R}\n" \
        "$INFO_DURATION" "$INFO_SIZE"
    line; echo
}

# ── Progress bar ──────────────────────────
draw_bar() {
    local pct="$1" spd="$2" eta="$3" got="$4"
    local bw=$((TW-8)); [ $bw -lt 16 ] && bw=16
    local f=$((pct*bw/100)) e=$((bw-pct*bw/100))
    local bar_f="" bar_e="" i=0
    while [ $i -lt $f ]; do bar_f="${bar_f}${BLOCK}"; i=$((i+1)); done
    i=0
    while [ $i -lt $e ]; do bar_e="${bar_e}${EMPTY}"; i=$((i+1)); done
    printf "\r ${PU}[${R}${PU}%s${GY}%s${PU}]${R} ${B}${CY}%3d%%${R}\n" \
        "$bar_f" "$bar_e" "$pct"
    printf " ${GY}spd${R} ${GR}${B}%-9s${R} ${GY}eta${R} ${YL}${B}%-7s${R} ${GY}got${R} ${BL}%s${R}\n" \
        "${spd:-N/A}" "${eta:-N/A}" "${got:-N/A}"
    printf '\033[2A'
}

# ── Choose type (adapts to tier) ──────────
choose_type() {
    # Tier A with termux-dialog: native popup
    if [ "$TIER" = "A" ] && command -v termux-dialog &>/dev/null; then
        local opts="Video MP4"
        [ "$FFMPEG_OK" = "1" ] && opts="$opts,Audio MP3" || opts="$opts,Audio MP3 (unavailable)"
        local r idx
        r=$(termux-dialog radio -v "$opts" -t "MyMowx" -d "Select type" 2>/dev/null)
        idx=$(echo "$r" | python3 -c \
            "import sys,json;print(json.load(sys.stdin).get('index',-1))" 2>/dev/null)
        case "$idx" in
            0) TYPE="video" ;;
            1)
                if [ "$FFMPEG_OK" = "1" ]; then TYPE="audio"
                else printf " ${RD}MP3 unavailable — FFmpeg missing${R}\n"; TYPE="video"; fi
                ;;
            *) printf " ${WH}1${R} Video  ${WH}2${R} Audio\n > "; read -r c
               case "$c" in 1) TYPE="video" ;; 2)
                   if [ "$FFMPEG_OK" = "1" ]; then TYPE="audio"
                   else printf " ${RD}MP3 needs FFmpeg${R}\n"; TYPE="video"; fi
                   ;; *) exit 1 ;; esac ;;
        esac
    else
        # Tier B/C: simple text menu
        printf " ${WH}[1]${R} Video MP4\n"
        if [ "$FFMPEG_OK" = "1" ]; then
            printf " ${WH}[2]${R} Audio MP3\n\n > "
        else
            printf " ${GY}[2]${R} ${DIM}Audio MP3 (FFmpeg not available)${R}\n\n > "
        fi
        read -r c
        case "$c" in
            1) TYPE="video" ;;
            2) if [ "$FFMPEG_OK" = "1" ]; then TYPE="audio"
               else printf " ${RD}FFmpeg missing — choosing video${R}\n"; TYPE="video"; fi ;;
            *) exit 1 ;;
        esac
    fi
    echo
}

# ── Choose quality (adapts to tier) ───────
choose_quality() {
    if [ "$TIER" = "A" ] && command -v termux-dialog &>/dev/null; then
        local r idx
        r=$(termux-dialog radio -v "720p,480p,360p" \
            -t "Quality" -d "Video quality" 2>/dev/null)
        idx=$(echo "$r" | python3 -c \
            "import sys,json;print(json.load(sys.stdin).get('index',0))" 2>/dev/null)
        case "$idx" in 0) Q=720 ;; 1) Q=480 ;; 2) Q=360 ;; *) Q=720 ;; esac
    elif [ "$TIER" = "B" ]; then
        # Tier B: text menu, default 480p for safety
        printf " ${WH}1${R} 720p  ${WH}2${R} 480p ${DIM}(recommended)${R}  ${WH}3${R} 360p\n > "
        read -r q; case "$q" in 1) Q=720 ;; 3) Q=360 ;; *) Q=480 ;; esac
    else
        # Tier C: cap at 480p (older devices struggle with 720p)
        printf " ${WH}1${R} 480p ${DIM}(max recommended)${R}  ${WH}2${R} 360p\n > "
        read -r q; case "$q" in 2) Q=360 ;; *) Q=480 ;; esac
        [ "$Q" -gt 480 ] && Q=480
    fi
    printf " ${PU}${B}Quality: ${Q}p${R}\n"
}

# ── Duplicate check ───────────────────────
check_dup() {
    ls "$1"/*.mp4 "$1"/*.mp3 2>/dev/null | \
        grep -qi "$(echo "$2" | cut -c1-15)" || return 0
    printf " ${YL}! File may already exist. Continue? [y/N]:${R} "
    read -r a; [[ "$a" =~ ^[Yy]$ ]] || { printf " ${GR}Skipped.${R}\n"; exit 0; }
}

# ── Download (adapts format per tier) ────
run_download() {
    local type="$1" url="$2"
    LAST_FILE=""
    echo; line
    printf " ${CY}${B}Downloading...${R}\n"
    line; printf "\n\n"

    local OPTS="--no-playlist --add-metadata --retries 5 \
--fragment-retries 5 --retry-sleep 3 --continue --newline"
    local TMPL='PROG:%(progress._percent_str)s|%(progress._speed_str)s|%(progress._eta_str)s|%(progress._downloaded_bytes_str)s'

    # Tier-specific format selection
    local FMT_VIDEO
    case "$TIER" in
        A) FMT_VIDEO="bestvideo[height<=${Q:-720}][ext=mp4]+bestaudio[ext=m4a]/best[height<=${Q:-720}]/best" ;;
        B) FMT_VIDEO="bestvideo[height<=${Q:-480}][ext=mp4]+bestaudio/best[height<=${Q:-480}]/best" ;;
        C) FMT_VIDEO="best[height<=480]/worst" ;;  # single-stream only, no merge needed
    esac

    if [ "$type" = "video" ]; then
        if [ "$TIER" = "C" ]; then
            # Tier C: no merge, single stream to reduce FFmpeg dependency
            yt-dlp \
                --format "$FMT_VIDEO" \
                --output "$VIDEO_DIR/%(title)s.%(ext)s" \
                --progress-template "$TMPL" $OPTS "$url" 2>&1
        else
            yt-dlp \
                --format "$FMT_VIDEO" \
                --merge-output-format mp4 \
                --output "$VIDEO_DIR/%(title)s.%(ext)s" \
                --progress-template "$TMPL" $OPTS "$url" 2>&1
        fi
    else
        yt-dlp --extract-audio --audio-format mp3 --audio-quality 192K \
            --output "$AUDIO_DIR/%(title)s.%(ext)s" \
            --embed-thumbnail --progress-template "$TMPL" $OPTS "$url" 2>&1
    fi | while IFS= read -r ln; do
        if [[ "$ln" == PROG:* ]]; then
            local d="${ln#PROG:}" pct spd eta got
            IFS='|' read -r pct spd eta got <<< "$d"
            pct="${pct//%/}"; pct="${pct// /}"
            pct=$(printf '%.0f' "${pct:-0}" 2>/dev/null || echo 0)
            [ "$pct" -gt 100 ] && pct=100
            draw_bar "$pct" "${spd:-N/A}" "${eta:-N/A}" "${got:-N/A}"
            notif_progress "$pct" "${spd:-N/A}" "${eta:-N/A}"
        fi
    done

    local rc=${PIPESTATUS[0]}
    printf '\033[2B\n'
    notif_dismiss

    if [ "$type" = "video" ]; then
        LAST_FILE=$(ls -t "$VIDEO_DIR"/*.mp4 "$VIDEO_DIR"/*.webm \
            "$VIDEO_DIR"/*.mkv 2>/dev/null | head -1)
    else
        LAST_FILE=$(ls -t "$AUDIO_DIR"/*.mp3 2>/dev/null | head -1)
    fi

    echo "[$TIMESTAMP] $type | ${INFO_TITLE:-$url}" >> "$HISTORY_FILE"
    return $rc
}

# ── Result display ────────────────────────
show_result() {
    local rc=$1; echo; dline
    if [ "$rc" -eq 0 ]; then
        local sz fn
        sz=$(du -h "$LAST_FILE" 2>/dev/null | cut -f1)
        fn=$(basename "$LAST_FILE" | cut -c1-$IW)
        printf "\n ${GR}${B}[DONE]${R}\n"
        printf " ${DIM}File :${R} ${WH}%s${R}\n" "$fn"
        printf " ${DIM}Size :${R} ${BL}%s${R}\n\n" "$sz"
        log "SUCCESS: $URL"
        notif_done "Done" "${fn:0:40}" "$LAST_FILE"

        # Tier A: offer to open/share
        if [ "$TIER" = "A" ] && command -v termux-open &>/dev/null; then
            printf " ${CY}Open file? [y/N]:${R} "
            read -r op
            [[ "$op" =~ ^[Yy]$ ]] && termux-open "$LAST_FILE" 2>/dev/null
        fi
    else
        printf "\n ${RD}${B}[FAILED]${R}\n"
        printf " ${DIM}Log  :${R} %s\n\n" "$LOG_FILE"
        log "FAILED: $URL"; notif_dismiss
    fi
    dline; echo
}

# ── History ───────────────────────────────
show_history() {
    banner; line
    printf " ${B}${WH}Recent Downloads${R}\n"; line; echo
    [ -f "$HISTORY_FILE" ] && \
        tail -15 "$HISTORY_FILE" | while IFS= read -r e
            do printf " ${GY}-${R} %s\n" "${e:0:$IW}"; done || \
        printf " ${GY}No history.${R}\n"
    echo; exit 0
}

[ "$1" = "--history" ] && show_history

# ══════════════════════════════════════════
#   MAIN
# ══════════════════════════════════════════
banner

if [ -n "$1" ]; then
    URL="$1"; printf " ${DIM}URL:${R} ${GY}%s${R}\n\n" "${URL:0:$IW}"
else
    printf " ${GY}Enter URL:${R} "; read -r URL; echo
fi

[[ ! "$URL" =~ ^https?:// ]] && { printf " ${RD}! Invalid URL${R}\n"; exit 1; }

fetch_info "$URL"
choose_type
line
[ "$TYPE" = "video" ] && { echo; choose_quality; echo; line; }
check_dup "$([ "$TYPE" = "video" ] && echo "$VIDEO_DIR" || echo "$AUDIO_DIR")" "${INFO_TITLE:-}"
log "START $TYPE ${Q:-}p: $URL"
run_download "$TYPE" "$URL"
show_result $?
MYMOWX

chmod +x "$HOME/.mymowx/mymowx.sh"
ok "mymowx.sh written (Tier $TIER adaptive)"

# ══════════════════════════════════════════
#   STEP 5 — url-opener.sh
# ══════════════════════════════════════════
step "5/6  Writing url-opener"

cat > "$HOME/.mymowx/url-opener.sh" << 'OPENER'
#!/data/data/com.termux/files/usr/bin/bash
# MyMowx url-opener — Asem Alzuoraqy
bash "$HOME/.mymowx/mymowx.sh" "$1"
OPENER

chmod +x "$HOME/.mymowx/url-opener.sh"
ok "url-opener.sh written"

# ══════════════════════════════════════════
#   STEP 6 — Link & Configure
# ══════════════════════════════════════════
step "6/6  Linking & Configuring"

ln -sf "$HOME/.mymowx/url-opener.sh" "$HOME/bin/termux-url-opener"
chmod +x "$HOME/bin/termux-url-opener"
ok "Share integration linked"

ln -sf "$HOME/.mymowx/mymowx.sh" "$PREFIX/bin/mymowx"
ok "Global command 'mymowx' ready"

mkdir -p "$HOME/.termux"
P="$HOME/.termux/termux.properties"
grep -v "allow-external-apps" "$P" 2>/dev/null > /tmp/tp_tmp
mv /tmp/tp_tmp "$P" 2>/dev/null || true
echo "allow-external-apps = true" >> "$P"
ok "termux.properties configured"

# ── Verification ───────────────────────────
echo
printf "${GY}──────────────────────────────${R}\n"
printf "  ${B}${WH}Verification${R}\n"
printf "${GY}──────────────────────────────${R}\n"

yt-dlp --version &>/dev/null \
    && ok "yt-dlp     $(yt-dlp --version)" \
    || { fail "yt-dlp missing"; FAILED+=("yt-dlp"); }

python3 --version &>/dev/null \
    && ok "python3    $(python3 --version 2>&1)" \
    || { fail "python3 missing"; FAILED+=("Python"); }

ffmpeg -version &>/dev/null \
    && ok "ffmpeg     OK" \
    || { [ "$TIER" = "C" ] && warn "ffmpeg     N/A (Android 7 - expected)" \
                            || warn "ffmpeg     not working (MP3 affected)"; }

command -v termux-notification &>/dev/null \
    && ok "termux-api OK" \
    || { [ "$TIER" = "A" ] && warn "termux-api not linked" \
                            || skip "termux-api skipped (Tier $TIER)"; }

[ -x "$HOME/.mymowx/mymowx.sh" ] \
    && ok "mymowx.sh  OK" \
    || fail "mymowx.sh missing"

[ -x "$HOME/bin/termux-url-opener" ] \
    && ok "url-opener OK" \
    || fail "url-opener missing"

[ -f "$HOME/.mymowx/device_profile" ] \
    && ok "device profile saved" \
    || warn "device profile missing"

# ══════════════════════════════════════════
#   FINAL REPORT
# ══════════════════════════════════════════
echo
printf "${GY}"; printf '%*s' 36 '' | tr ' ' '='; printf "${R}\n"

if [ ${#FAILED[@]} -eq 0 ]; then
    printf "${GR}${B}\n  MyMowx v5.0 is ready!\n${R}\n"
    printf "  ${CY}Device:${R} %s %s (Android %s, Tier %s)\n\n" \
        "$DEVICE_BRAND" "$DEVICE_MODEL" "$ANDROID_VER" "$TIER"

    case "$TIER" in
        A)
            printf "  ${GR}Full features enabled:${R}\n"
            printf "  ✓ HD Video + MP3 Audio\n"
            printf "  ✓ Push notifications\n"
            printf "  ✓ Native dialogs (termux-dialog)\n"
            printf "  ✓ Open / Share after download\n\n"
            ;;
        B)
            printf "  ${YL}Partial features:${R}\n"
            printf "  ✓ Video + Audio\n"
            printf "  ~ Notifications (limited)\n"
            printf "  ~ Text menus (no native dialogs)\n"
            printf "  - Default quality: 480p\n\n"
            ;;
        C)
            printf "  ${RD}Limited features:${R}\n"
            printf "  ✓ Video (single-stream, up to 480p)\n"
            printf "  - MP3 may not work (no FFmpeg)\n"
            printf "  - No notifications\n"
            printf "  - No native dialogs\n\n"
            ;;
    esac

    printf "  ${CY}1.${R} Close Termux fully\n"
    printf "  ${CY}2.${R} Reopen Termux\n"
    printf "  ${CY}3.${R} Settings > Apps > Termux\n"
    printf "     Battery > Unrestricted\n"
    printf "  ${CY}4.${R} Share any YouTube link\n"
    printf "     and select Termux\n\n"
    printf "  ${CY}Test   :${R} mymowx https://youtu.be/...\n"
    printf "  ${CY}History:${R} mymowx --history\n"
else
    printf "${YL}${B}\n  Done with issues:\n${R}\n"
    for s in "${FAILED[@]}"; do
        printf "  ${RD}[!]${R} %s\n" "$s"
    done
    echo
    printf "  ${CY}Fix issues then run again.${R}\n"
fi

echo
printf "${GY}  Tier %s | Android %s | API %s | %s${R}\n" \
    "$TIER" "$ANDROID_VER" "$ANDROID_API" "$ARCH"
printf "${GY}  (c) 2025 Asem Alzuoraqy${R}\n"
printf "${GY}"; printf '%*s' 36 '' | tr ' ' '='; printf "${R}\n\n"

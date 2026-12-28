#!/bin/sh

# Usage: sh miku-alsa.sh [clip.wav]   (default: jingle.wav next to this script)
# Needs alsa-utils. DESTDIR=/some/dir stages it for testing.

set -eu
D=${DESTDIR:-}
SRC=${1:-$(dirname "$0")/jingle.wav}
DST=$D/etc/miku-concert/jingle.wav

mkdir -p "$D/etc/miku-concert" "$D/etc/initcpio/hooks" "$D/etc/initcpio/install"
if [ -f "$SRC" ]; then
  [ "$SRC" -ef "$DST" ] || install -m 644 "$SRC" "$DST"
elif [ ! -f "$DST" ]; then
  echo "miku: can't find $SRC" >&2
  exit 1
fi

cat >"$D/etc/initcpio/install/miku" <<'EOF'
#!/bin/bash
build() {
    add_checked_modules '/sound/'
    add_binary aplay
    add_binary amixer
    add_full_dir /usr/share/alsa
    add_file /etc/miku-concert/jingle.wav
    add_runscript
}
help() {
    echo "Plays a tiny jingle through ALSA at boot."
}
EOF

cat >"$D/etc/initcpio/hooks/miku" <<'EOF'
#!/usr/bin/ash
run_hook() {
    modprobe -q snd_hda_intel
    for try in 1 2 3 4 5; do
        for card in /proc/asound/card[0-9]*; do
            n=${card##*card}
            amixer -q -c "$n" sset Master 45% unmute 2>/dev/null || continue
            amixer -q -c "$n" sset Speaker 60% unmute 2>/dev/null
            amixer -q -c "$n" sset PCM 80% 2>/dev/null
            aplay -q -D "plughw:$n,0" /etc/miku-concert/jingle.wav
            return 0
        done
        sleep 1
    done
    echo "miku: no sound card found"
    return 0
}
EOF
echo "Done! Add 'miku' after 'modconf' in HOOKS, then run: mkinitcpio -P"

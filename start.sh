#!/bin/bash
set -e

echo "Killing existing processes..."
kill $(lsof -t -i:8081) 2>/dev/null || true
kill $(lsof -t -i:8080) 2>/dev/null || true
kill $(pgrep -f xfwm4) 2>/dev/null || true
kill $(pgrep -f xfce4-terminal) 2>/dev/null || true
kill $(pgrep -f Xvfb) 2>/dev/null || true
sleep 2

rm -f /tmp/.X11-unix/X20 /tmp/.X20-lock 2>/dev/null || true

echo "Starting Xvfb on :20..."
Xvfb :20 -screen 0 1600x900x24 &
sleep 1

echo "Starting window manager and desktop..."
env -u WAYLAND_DISPLAY -u XDG_SESSION_TYPE DISPLAY=:20 xfwm4 &
sleep 1
env -u WAYLAND_DISPLAY -u XDG_SESSION_TYPE DISPLAY=:20 xfdesktop &
sleep 1

echo "Starting terminal..."
env -u WAYLAND_DISPLAY -u XDG_SESSION_TYPE GDK_BACKEND=x11 DISPLAY=:20 xfce4-terminal &
sleep 1

echo "Starting selkies backend on port 8081..."
env -u WAYLAND_DISPLAY -u XDG_SESSION_TYPE DISPLAY=:20 \
    selkies --mode websockets --port 8081 \
    --is-manual-resolution-mode true \
    --manual-width 1600 --manual-height 900 \
    --use-css-scaling true

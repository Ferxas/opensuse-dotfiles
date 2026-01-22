#!/bin/bash

PID_FILE="/tmp/wf-recorder.pid"
VIDEO_DIR="$HOME/Videos"
FILENAME="$(date +'%Y-%m-%d_%H-%M-%S').mkv"
FILEPATH="$VIDEO_DIR/$FILENAME"

if [ -f "$PID_FILE" ] && kill -0 $(cat "$PID_FILE") 2>/dev/null; then
    # Detener grabación
    kill $(cat "$PID_FILE")
    rm "$PID_FILE"
    echo ""
else
    # Iniciar grabación
    mkdir -p "$VIDEO_DIR"
    wf-recorder -f "$FILEPATH" &
    echo $! > "$PID_FILE"
    echo ""
fi


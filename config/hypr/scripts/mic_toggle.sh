#!/bin/bash

# Versión simplificada para PipeWire con pactl
mic_node=$(pactl get-default-source)

if [ -n "$mic_node" ]; then
    current_status=$(pactl get-source-mute "$mic_node" | awk '{print $2}')
    
    if [ "$current_status" = "yes" ]; then
        echo "Desmuteando micrófono..."
    else
        echo "Muteando micrófono..."
    fi
    
    pactl set-source-mute "$mic_node" toggle
    
    # Mostrar nuevo estado
    new_status=$(pactl get-source-mute "$mic_node" | awk '{print $2}')
    if [ "$new_status" = "yes" ]; then
        echo "Micrófono ahora está MUTEADO"
    else
        echo "Micrófono ahora está ACTIVO"
    fi
else
    echo "Error: No se pudo encontrar el micrófono por defecto"
fi
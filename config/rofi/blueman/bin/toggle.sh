#!/bin/bash

# Bluetooth Toggle Script
BLUETOOTH_CMD="bluetoothctl"

# Función para obtener estado
get_bluetooth_status() {
    $BLUETOOTH_CMD show | grep -q "Powered: yes" && echo "ON" || echo "OFF"
}

# Función para hacer toggle
toggle_bluetooth() {
    local status=$(get_bluetooth_status)
    
    if [[ "$status" == "ON" ]]; then
        # Apagar Bluetooth
        $BLUETOOTH_CMD power off
        notify-send "Bluetooth" "Bluetooth apagado" -i bluetooth-off
    else
        # Encender Bluetooth
        $BLUETOOTH_CMD power on
        notify-send "Bluetooth" "Bluetooth encendido" -i bluetooth
    fi
}

# Ejecutar toggle
toggle_bluetooth
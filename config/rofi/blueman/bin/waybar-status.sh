
#!/bin/bash

BLUETOOTH_CMD="bluetoothctl"

get_status() {
    if $BLUETOOTH_CMD show | grep -q "Powered: yes"; then
        echo ""  # Icono cuando está encendido
    else
        echo "󰂲"  # Icono cuando está apagado
    fi
}

get_tooltip() {
    if $BLUETOOTH_CMD show | grep -q "Powered: yes"; then
        connected_devices=$($BLUETOOTH_CMD devices Connected | wc -l)
        if [ $connected_devices -gt 0 ]; then
            device_names=$($BLUETOOTH_CMD devices Connected | cut -d' ' -f3- | tr '\n' ',' | sed 's/,$//')
            echo "Bluetooth: ENCENDIDO\nConectado a: $device_names"
        else
            echo "Bluetooth: ENCENDIDO\nSin dispositivos conectados"
        fi
    else
        echo "Bluetooth: APAGADO"
    fi
}

# Output en formato JSON para Waybar
echo "{\"text\": \"$(get_status)\", \"tooltip\": \"$(get_tooltip)\"}"
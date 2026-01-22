#!/usr/bin/env bash

## Author  : Tu Nombre
## Github  : @tugithub
#
## Applets : Bluetooth Connect

# Import Current Theme
source "$HOME"/.config/rofi/files/shared/theme.bash
theme="$type/$style"

# Theme Elements
prompt='Bluetooth'
mesg="Select device to connect"

if [[ ( "$theme" == *'type-1'* ) || ( "$theme" == *'type-3'* ) || ( "$theme" == *'type-5'* ) ]]; then
	list_col='1'
	list_row='10'
elif [[ ( "$theme" == *'type-2'* ) || ( "$theme" == *'type-4'* ) ]]; then
	list_col='10'
	list_row='1'
fi

if [[ ( "$theme" == *'type-1'* ) || ( "$theme" == *'type-5'* ) ]]; then
	efonts="JetBrains Mono Nerd Font 10"
else
	efonts="JetBrains Mono Nerd Font 28"
fi

# Bluetooth Config
BLUETOOTH_CMD="bluetoothctl"

# Functions
get_bluetooth_status() {
    $BLUETOOTH_CMD show | grep -q "Powered: yes" && echo "ON" || echo "OFF"
}

scan_devices() {
    echo "⏳ Scanning devices... (5 seconds)"
    $BLUETOOTH_CMD scan on >/dev/null 2>&1 &
    SCAN_PID=$!
    sleep 5
    kill $SCAN_PID 2>/dev/null
    $BLUETOOTH_CMD scan off >/dev/null 2>&1
}

list_available_devices() {
    $BLUETOOTH_CMD devices | while read -r _ mac device; do
        echo "󰂯 $device"
    done
}

# Obtener MAC address por nombre de dispositivo
get_mac_by_name() {
    local device_name="$1"
    $BLUETOOTH_CMD devices | while read -r _ mac device; do
        if [ "$device" = "$device_name" ]; then
            echo "$mac"
            return
        fi
    done
}

# Rofi CMD
rofi_cmd() {
	rofi -theme-str "listview {columns: $list_col; lines: $list_row;}" \
		-theme-str 'textbox-prompt-colon {str: "󰂯";}' \
		-theme-str "element-text {font: \"$efonts\";}" \
		-dmenu \
		-p "$prompt" \
		-mesg "$mesg" \
		-markup-rows \
		-theme ${theme}
}

# Main function - Directly show available devices menu
show_devices_menu() {
    # Check if Bluetooth is on - if off, just exit
    status=$(get_bluetooth_status)
    if [[ "$status" == "OFF" ]]; then
        notify-send "Bluetooth" "Bluetooth is turned off"
        return
    fi

    # Get available devices
    devices=$(list_available_devices)
    
    # If no devices found, offer to scan
    if [ -z "$devices" ]; then
        choice=$(echo -e "󰂲 No devices found\n󰂱 Scan for devices\n󰅙 Exit" | rofi_cmd)
    else
        choice=$(echo -e "$devices\n󰂱 Scan for more devices\n󰅙 Exit" | rofi_cmd)
    fi

    # Handle selection
    if [[ "$choice" == "󰂱 Scan for devices" ]] || [[ "$choice" == "󰂱 Scan for more devices" ]]; then
        scan_devices
        notify-send "Bluetooth" "Scan completed"
        # Vuelve al menú después de escanear
        show_devices_menu
    elif [[ "$choice" == "󰅙 Exit" ]] || [ -z "$choice" ]; then
        return
    elif [[ "$choice" == "󰂲 No devices found" ]]; then
        show_devices_menu
    else
        # El usuario seleccionó un dispositivo (sin MAC en el nombre)
        device_name=$(echo "$choice" | sed 's/^[^a-zA-Z0-9]*//')
        
        # Obtener la MAC address del dispositivo seleccionado
        mac=$(get_mac_by_name "$device_name")
        
        if [ -n "$mac" ]; then
            # Connect to device
            notify-send "Bluetooth" "Connecting to: $device_name"
            $BLUETOOTH_CMD connect "$mac"
        else
            notify-send "Bluetooth" "Error: Could not find device $device_name"
        fi
        # No vuelve al menú después de conectar
    fi
}

# Start directly with devices menu
show_devices_menu
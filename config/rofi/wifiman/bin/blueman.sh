#!/bin/bash

# Import Current Theme (si usas el mismo sistema)
source "$HOME"/.config/rofi/files/shared/theme.bash
theme="$type/$style"

# Theme Elements
prompt='WiFi'
mesg="Select network"

# Configuración de tema (igual que tu otro script)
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

# Rofi CMD
rofi_cmd() {
	rofi -theme-str "listview {columns: $list_col; lines: $list_row;}" \
		-theme-str 'textbox-prompt-colon {str: "󰖩";}' \
		-theme-str "element-text {font: \"$efonts\";}" \
		-dmenu \
		-p "$prompt" \
		-mesg "$mesg" \
		-markup-rows \
		-theme ${theme}
}

# Función para listar redes WiFi
list_networks() {
    nmcli -f SSID,SIGNAL,SECURITY dev wifi list | tail -n +2 | while read line; do
        ssid=$(echo "$line" | awk '{print $1}')
        signal=$(echo "$line" | awk '{print $2}')
        security=$(echo "$line" | awk '{for(i=3;i<=NF;i++) printf $i" "; print ""}')
        
        # Icono basado en intensidad de señal
        if [ "$signal" -gt 75 ]; then
            icon="󰤨"
        elif [ "$signal" -gt 50 ]; then
            icon="󰤥"
        elif [ "$signal" -gt 25 ]; then
            icon="󰤢"
        else
            icon="󰤟"
        fi
        
        echo "$icon $ssid ($signal%)|$ssid"
    done
}

# Menú principal
show_wifi_menu() {
    # Verificar si WiFi está apagado
    if nmcli radio wifi | grep -q "disabled"; then
        choice=$(echo -e "󰖫 WiFi is disabled\n󰛯 Turn WiFi ON|on\n󰅙 Exit|exit" | rofi_cmd)
        
        if [[ "$choice" == *"|on" ]]; then
            nmcli radio wifi on
            notify-send "WiFi" "WiFi encendido"
            sleep 2
            show_wifi_menu
        fi
        return
    fi

    # Obtener redes disponibles
    networks=$(list_networks)
    
    # Opciones adicionales
    current_connection=$(nmcli -t -f active,ssid dev wifi | grep yes: | cut -d: -f2)
    if [ -n "$current_connection" ]; then
        extra_options="󰖪 Disconnect from $current_connection|disconnect\n"
    else
        extra_options=""
    fi
    
    if [ -z "$networks" ]; then
        choice=$(echo -e "󰖪 No networks found\n󰛯 Rescan networks|rescan\n${extra_options}󰅙 Exit|exit" | rofi_cmd)
    else
        choice=$(echo -e "$networks\n󰛯 Rescan networks|rescan\n${extra_options}󰅙 Exit|exit" | rofi_cmd)
    fi

    # Manejar selección
    case "$choice" in
        *"|rescan")
            nmcli dev wifi rescan
            notify-send "WiFi" "Escaneando redes..."
            sleep 3
            show_wifi_menu
            ;;
        *"|disconnect")
            nmcli dev disconnect wlan0 2>/dev/null || nmcli dev disconnect wifi0
            notify-send "WiFi" "Desconectado"
            ;;
        *"|on")
            nmcli radio wifi on
            notify-send "WiFi" "WiFi encendido"
            show_wifi_menu
            ;;
        *"|exit")
            return
            ;;
        *"|"*)
            ssid=$(echo "$choice" | cut -d'|' -f2)
            notify-send "WiFi" "Conectando a: $ssid"
            nmcli dev wifi connect "$ssid"
            ;;
    esac
}

# Ejecutar menú
show_wifi_menu
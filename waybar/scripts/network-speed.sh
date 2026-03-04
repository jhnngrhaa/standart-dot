#!/usr/bin/env bash

cache_file="/tmp/waybar-network-speed.cache"

format_rate_compact() {
  local bytes="$1"

  if (( bytes < 1024 )); then
    printf "%dB" "$bytes"
  elif (( bytes < 1024 * 1024 )); then
    printf "%dK" "$(( (bytes + 512) / 1024 ))"
  elif (( bytes < 1024 * 1024 * 1024 )); then
    awk -v b="$bytes" 'BEGIN { printf "%.1fM", b / (1024 * 1024) }'
  else
    awk -v b="$bytes" 'BEGIN { printf "%.1fG", b / (1024 * 1024 * 1024) }'
  fi
}

active_iface=$(ip route get 1.1.1.1 2>/dev/null | awk '{for (i = 1; i <= NF; i++) if ($i == "dev") { print $(i + 1); exit }}')
if [[ -z "$active_iface" ]]; then
  active_iface=$(ip route show default 2>/dev/null | awk 'NR == 1 { print $5 }')
fi

if [[ -z "$active_iface" ]] || [[ ! -r "/sys/class/net/$active_iface/statistics/rx_bytes" ]] || [[ ! -r "/sys/class/net/$active_iface/statistics/tx_bytes" ]]; then
  printf '{"text":"NET\\n--/--","tooltip":"No active network interface","class":"disconnected"}\n'
  exit 0
fi

rx_now=$(<"/sys/class/net/$active_iface/statistics/rx_bytes")
tx_now=$(<"/sys/class/net/$active_iface/statistics/tx_bytes")
now=$(date +%s)

rx_rate=0
tx_rate=0

if [[ -r "$cache_file" ]]; then
  read -r old_time old_iface old_rx old_tx < "$cache_file"

  if [[ "$old_iface" == "$active_iface" ]] && (( now > old_time )) && (( rx_now >= old_rx )) && (( tx_now >= old_tx )); then
    dt=$(( now - old_time ))
    rx_rate=$(( (rx_now - old_rx) / dt ))
    tx_rate=$(( (tx_now - old_tx) / dt ))
  fi
fi

printf '%s %s %s %s\n' "$now" "$active_iface" "$rx_now" "$tx_now" > "$cache_file"

down=$(format_rate_compact "$rx_rate")
up=$(format_rate_compact "$tx_rate")

printf '{"text":"NET\\nD%s U%s","tooltip":"Interface: %s\\nDownload: %s/s\\nUpload: %s/s"}\n' "$down" "$up" "$active_iface" "$down" "$up"

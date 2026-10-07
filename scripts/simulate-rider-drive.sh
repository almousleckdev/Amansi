#!/usr/bin/env bash
# Development only: makes an iOS simulator drive along the real road between two points, so the rider marker
# moves on the customer map. A simulator's location is otherwise fixed, which looks like "nothing moves".
#
# Usage: scripts/simulate-rider-drive.sh <simulator-udid|booted> <fromLat,fromLon> <toLat,toLon> [metres-per-second]
# Example (restaurant to customer in Bamako, about 30 km/h):
#   scripts/simulate-rider-drive.sh booted 12.6347,-8.0169 12.6450,-8.0300 8
# Stop with: xcrun simctl location <simulator> clear
set -euo pipefail

if [ "$#" -lt 3 ]; then
  sed -n '2,10p' "$0"
  exit 1
fi

device="$1"
from="$2"
to="$3"
speed="${4:-8}"

route_url="https://router.project-osrm.org/route/v1/driving/${from#*,},${from%,*};${to#*,},${to%,*}?overview=full&geometries=geojson"

waypoints="$(curl -sf --max-time 20 "$route_url" | python3 -c '
import json, sys
body = json.load(sys.stdin)
if body.get("code") != "Ok":
    sys.exit("no road route found")
for lon, lat in body["routes"][0]["geometry"]["coordinates"]:
    print(f"{lat},{lon}")
')"

count="$(printf '%s\n' "$waypoints" | wc -l | tr -d ' ')"
echo "Driving ${count} waypoints at ${speed} m/s on ${device}. Stop with: xcrun simctl location ${device} clear"
printf '%s\n' "$waypoints" | xcrun simctl location "$device" start --speed="$speed" --interval=1 -

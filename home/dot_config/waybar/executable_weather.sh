#!/bin/sh
# Waybar module for the weather. Waybar runs this every minute, but it only
# goes online when the saved weather is over 30 minutes old. Prints empty
# text, which hides the module, when there is nothing recent to show.
# Weather: open-meteo.com. Location: looked up from the IP by ipinfo.io.

# Set this to skip the lookup, e.g. pin="40.71,-74.01,New York"
pin=""

dir=${XDG_CACHE_HOME:-$HOME/.cache}/waybar-weather
out=$dir/out.json
mkdir -p "$dir"

if [ -n "$(find "$out" -mmin -30 2>/dev/null)" ]; then
    cat "$out"
    exit
fi

hide() { echo '{"text": ""}'; exit; }

# Location as "lat,lon,city"; falls back to the last one that worked
if [ -n "$pin" ]; then
    place=$pin
else
    place=$(curl -sf -m 8 https://ipinfo.io/json |
        jq -er 'select(.loc | test("^[-0-9.]+,[-0-9.]+$")) | "\(.loc),\(.city)"' 2>/dev/null)
    if [ -n "$place" ]; then
        echo "$place" >"$dir/place"
    else
        place=$(cat "$dir/place" 2>/dev/null) || hide
    fi
fi
lat=${place%%,*}
rest=${place#*,}
lon=${rest%%,*}
city=${rest#*,}

curl -sf -m 8 "https://api.open-meteo.com/v1/forecast?latitude=$lat&longitude=$lon&current=temperature_2m,apparent_temperature,weather_code,is_day&daily=weather_code,temperature_2m_max,temperature_2m_min,precipitation_probability_max&temperature_unit=fahrenheit&timezone=auto&forecast_days=2" |
    jq -ce --arg city "$city" '
    # WMO weather codes
    def name:
        if . == 0 then "Clear" elif . == 1 then "Mostly clear"
        elif . == 2 then "Partly cloudy" elif . == 3 then "Cloudy"
        elif . <= 48 then "Fog" elif . <= 57 then "Drizzle"
        elif . <= 67 then "Rain" elif . <= 77 then "Snow"
        elif . <= 82 then "Showers" elif . <= 86 then "Snow showers"
        else "Thunderstorms" end;
    def icon($day):
        if . <= 1 then (if $day == 1 then "󰖙" else "󰖔" end)
        elif . == 2 then (if $day == 1 then "󰖕" else "󰼱" end)
        elif . == 3 then "󰖐" elif . <= 48 then "󰖑"
        elif . <= 67 then "󰖗" elif . <= 77 then "󰖘"
        elif . <= 82 then "󰖗" elif . <= 86 then "󰖘"
        else "󰖓" end;
    def deg: "\(round)°";
    def day($i; $label): .daily |
        "\($label): \(.weather_code[$i] | name), \(.temperature_2m_max[$i] | deg) / \(.temperature_2m_min[$i] | deg), \(.precipitation_probability_max[$i] // 0)% chance of rain or snow";
    . as $root |
    {
        text: "<span color=\"#dbbc7f\">\(.current.weather_code | icon($root.current.is_day))</span> \(.current.temperature_2m | deg)",
        tooltip: ([
            ($city | @html),
            "\(.current.weather_code | name), feels like \(.current.apparent_temperature | deg)",
            day(0; "Today"),
            day(1; "Tomorrow")
        ] | join("\n"))
    }' >"$out.new" 2>/dev/null && mv "$out.new" "$out" && cat "$out" || hide

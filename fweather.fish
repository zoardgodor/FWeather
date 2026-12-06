#!/usr/bin/env fish

if not type -q curl
    echo "curl is not installed"
    exit
end
if not type -q jq
    echo "jq is not installed"
    exit
end

set wmo '{
    "0": "Clear sky",
    "1": "Mainly clear",
    "2": "Partly cloudy",
    "3": "Overcast",
    "45": "Fog",
    "48": "Depositing rime fog",
    "51": "Drizzle: Light",
    "53": "Drizzle: Moderate",
    "55": "Drizzle: Dense intensity",
    "56": "Freezing Drizzle: Light",
    "57": "Freezing Drizzle: Dense intensity",
    "61": "Rain: Slight",
    "63": "Rain: Moderate",
    "65": "Rain: Heavy intensity",
    "66": "Freezing Rain: Light",
    "67": "Freezing Rain: Heavy intensity",
    "71": "Snow fall: Slight",
    "73": "Snow fall: Moderate",
    "75": "Snow fall: Heavy intensity",
    "77": "Snow grains",
    "80": "Rain showers: Slight",
    "81": "Rain showers: Moderate",
    "82": "Rain showers: Violent",
    "85": "Snow showers slight",
    "86": "Snow showers heavy",
    "95": 	"Thunderstorm: Slight or moderate",
    "96": 	"Thunderstorm with slight hail",
    "99": 	"Thunderstorm with heavy hail"
}'

while true
clear
    echo "FWeather"
    echo "-------"
    read -P "Search for a city: (enter q to exit) " city
    if test "$city" = "q"
    clear
    exit
    end

    if test -z "$city"
        echo "Please enter a city name."
        read -P "Press enter to continue..."
        continue
    end
    
    set cities (curl -s --get --data-urlencode "name=$city" --data-urlencode "count=12" "https://geocoding-api.open-meteo.com/v1/search" | jq -r '.results[]? | [.name, (.admin1 // ""), .country, .latitude, .longitude] | @tsv')
    if test -z "$cities"
        echo "No results."
        read -P "Press enter to continue..."
        continue
    end
    printf '%s\n' $cities | nl
    read -P "Enter a number: (Enter nothing to cancel) " city2
    if test -z "$city2"
        continue
    end
        if not string match -qr '^[0-9]+$' "$city2"
        echo "Invalid input. Please enter a number."
        read -P "Press enter to continue..."
        continue
    end
    if test "$city2" -lt 1
    echo "Invalid number."
    read -P "Press enter to continue..."
    continue
    end
    if test "$city2" -gt (count $cities)
    echo "Invalid number."
    read -P "Press enter to continue..."
    continue
    end
            set city3 (printf '%s\n' $cities | sed -n "$city2"p)
        set -l a (string split \t $cities[$city2])
        # $a[1] name, $a[2] admin1, $a[3] country, $a[4] latitude, $a[5] longitude  
        # echo "$a[1], $a[2], $a[3], $a[4], $a[5]"
        #             read -P "ddsa"
        clear
        echo "City: $a[1]"
        echo "---------"
        echo "Do you want to see the 7 day forecast? (y/n)"
        read -P "Enter your choice: " fyn
        if test "$fyn" = "y"
            set f true
        else
            set f false
        end
        read -P "Do you want to see the current weather? (y/n) " cyn
            if test "$cyn" = "y"
            set c true
        else
            set c false
        end
        if test "$f" = "false" -a "$c" = "false"
        clear
            echo "Why did you even use this script???"
            read -P "Press enter to continue..."
            continue
        end
        if test "$f" = "true" -a "$c" = "true"
            set forecast (curl -s --get --data-urlencode "latitude=$a[4]" --data-urlencode "longitude=$a[5]" --data-urlencode "daily=temperature_2m_max,temperature_2m_min,precipitation_sum" --data-urlencode "timezone=auto" "https://api.open-meteo.com/v1/forecast" | jq -r '.daily | ["Date", "Max Temp (°C)", "Min Temp (°C)", "Precipitation (mm)"], ([.time, .temperature_2m_max, .temperature_2m_min, .precipitation_sum] | transpose[]) | @tsv' | column -t -s \t)
            set current (curl -s --get --data-urlencode "latitude=$a[4]" --data-urlencode "longitude=$a[5]" --data-urlencode "current_weather=true" --data-urlencode "timezone=auto" "https://api.open-meteo.com/v1/forecast" | jq -r --argjson wmo "$wmo" '.current_weather | ["Temperature (°C)", "Wind Speed (km/h)", "Wind Direction (°)", "Weather"], [.temperature, .windspeed, .winddirection, ($wmo[(.weathercode|tostring)] // "Unknown")] | @tsv' | column -t -s \t)
            clear
            echo "Current Weather:"
            echo ""
            printf '%s\n' $current
            echo ""
            echo ""
            echo "7 Day Forecast:"
            echo ""
            printf '%s\n' $forecast
            echo ""
            read -P "Press enter to continue..."
        end
        if test "$f" = "false" -a "$c" = "true"
            set current (curl -s --get --data-urlencode "latitude=$a[4]" --data-urlencode "longitude=$a[5]" --data-urlencode "current_weather=true" --data-urlencode "timezone=auto" "https://api.open-meteo.com/v1/forecast" | jq -r --argjson wmo "$wmo" '.current_weather | ["Temperature (°C)", "Wind Speed (km/h)", "Wind Direction (°)", "Weather"], [.temperature, .windspeed, .winddirection, ($wmo[(.weathercode|tostring)] // "Unknown")] | @tsv' | column -t -s \t)
            clear
            echo "Current Weather:"
            echo ""
            printf '%s\n' $current
            echo ""
            read -P "Press enter to continue..."
        end
        if test "$f" = "true" -a "$c" = "false"
            set forecast (curl -s --get --data-urlencode "latitude=$a[4]" --data-urlencode "longitude=$a[5]" --data-urlencode "daily=temperature_2m_max,temperature_2m_min,precipitation_sum" --data-urlencode "timezone=auto" "https://api.open-meteo.com/v1/forecast" | jq -r '.daily | ["Date", "Max Temp (°C)", "Min Temp (°C)", "Precipitation (mm)"], ([.time, .temperature_2m_max, .temperature_2m_min, .precipitation_sum] | transpose[]) | @tsv' | column -t -s \t)
            clear
            echo "7 Day Forecast:"
            echo ""
            printf '%s\n' $forecast
            echo ""
            read -P "Press enter to continue..."
        end
end
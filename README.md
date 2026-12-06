# FWeather
Terminal weather written in fish shell, powered by Open-Meteo.

## You need to install these:
Debian:
```bash
sudo apt install curl jq
```

Fedora:
```bash
sudo dnf install curl jq
```

## Usage:

Make it executable:
```bash
chmod +x fweather.fish
```

Execute:
```bash
./fweather.fish
```

First, search for a city. If you type "q", the program will quit.

After this, it will display a list. You need to enter the number of a city. If you want to go back to the search, do not type anything here. Just press enter.

Then it asks what you would like to see: a 7-day forecast, the current weather, or both?

For the current weather, it displays the temperature (°C), wind speed (km/h), wind direction (°), and weather conditions.

For the 7-day forecast, it shows the maximum and minimum temperatures, and precipitation in mm.

## About

This script is written by Zoárd Gódor
The script is powered by Open-Meteo.
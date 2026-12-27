"""city.py NAME : looks a city up with Open-Meteo and prints ["City",latitude,longitude]."""
import json, sys, urllib.parse, urllib.request
try:
    with urllib.request.urlopen("https://geocoding-api.open-meteo.com/v1/search?count=1&name=" + urllib.parse.quote(sys.argv[1]), timeout=20) as r: d = json.load(r)["results"][0]
    print(json.dumps([d["name"], round(d["latitude"], 2), round(d["longitude"], 2)]))
except Exception: sys.exit("  That city could not be looked up.")

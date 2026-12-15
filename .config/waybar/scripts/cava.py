import subprocess
import os

bars = "▁▂▃▄▅▆▇█  "

p = subprocess.Popen(
    ["cava", "-p", os.path.expanduser("~/.config/cava/waybar")],
    stdout=subprocess.PIPE,
    text=True
)

try:
    for line in p.stdout:
        values = line.strip().strip(";").split(";")
        if all(v.isdigit() for v in values):
            print("".join(bars[min(int(v), 7)] for v in values), flush=True)
finally:
    p.terminate()


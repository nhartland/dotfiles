import json
import subprocess

KEYS = ("window_gap", "top_padding", "bottom_padding", "left_padding", "right_padding")


def yabai(*args):
    return subprocess.run(
        ["yabai", "-m", *args], capture_output=True, text=True
    ).stdout.strip()


displays = json.loads(yabai("query", "--displays"))
spaces = json.loads(yabai("query", "--spaces"))

for display in displays:
    # Set padding based on screen width
    if display["frame"]["w"] >= 1920:
        padding, gap = 128, 128
    else:
        padding, gap = 20, 5
    wanted = {k: (gap if k == "window_gap" else padding) for k in KEYS}

    for space in spaces:
        if space["display"] != display["index"]:
            continue
        idx = str(space["index"])
        # Only set values that differ: every config change triggers a relayout
        for key, value in wanted.items():
            current = yabai("config", "--space", idx, key)
            try:
                if int(float(current)) == value:
                    continue
            except ValueError:
                pass
            yabai("config", "--space", idx, key, str(value))

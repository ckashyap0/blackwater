"""Reject incomplete exports before computing any results."""
from collections import Counter

AREAS = ("HallRack", "BigPlant.PlantPipes", "Entry.Services", "HallFill2.LanePipes")


def validate(data):
    for key in ("pipes", "groups", "sharedNormal"):
        if len(data[key]) != data["expected"][key]:
            raise ValueError("Snapshot count mismatch: " + key)
    visible, measured = Counter(), Counter()
    for group in data["groups"]:
        visible[group["area"]] += group["count"]
    for pipe in data["pipes"]:
        area = next(a for a in AREAS if pipe["path"].startswith(a + "."))
        measured[area] += 1
    for area in AREAS:
        count = data["areas"].get(area, -1)
        if count < 0:
            raise ValueError("Missing area: " + area)
        if count != visible[area] or count != measured[area] + data["skipped"][area]["total"]:
            raise ValueError("Snapshot count mismatch: " + area)

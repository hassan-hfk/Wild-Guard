"""Download the Roboflow datasets used to train the WildGuard YOLOv8 detector.

Set your own key first:  export ROBOFLOW_API_KEY=...
"""
import os

from roboflow import Roboflow

rf = Roboflow(api_key=os.environ["ROBOFLOW_API_KEY"])

DATASETS = [
    ("myprojects-9nogh", "fox_snake_monkey_porcupine", 1),
    ("hvssvn-kazby", "updated-dcsvv", 2),
]

for workspace, project, version in DATASETS:
    rf.workspace(workspace).project(project).version(version).download("yolov8")

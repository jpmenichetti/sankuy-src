class_name DebugConfig
extends Resource
## Tunable values for developer tools. Edit config/debug.tres.

## Frames to wait before taking a screenshot, so the scene has settled and
## shaders have compiled.
@export var screenshot_wait_frames: int = 30

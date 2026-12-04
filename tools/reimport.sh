#!/bin/bash
# refresh global class cache + imports
/opt/gd/godot --headless --path /home/user/Marbleworks --import 2>&1 | grep -E "SCRIPT ERROR|Parse Error|error:" | head -20

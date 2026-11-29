---
name: fishing-loop
description: Build or debug casting, bite timing, hooking, misses and recasting.
---

# Fishing loop

1. Start with a fixed Clownfish result and one valid water zone. Bind the same contextual Cast or Hook action to touch, keyboard and gamepad.
2. Track one server-owned cast ID per player. Define Ready, Waiting, Bite, Landing and Reset transitions. On cancel, respawn or unequip, clear the current session and ignore callbacks for the old cast.
3. Finish when two Studio clients can fish independently, miss a bite, cancel, and recast. Repeating a hook for the same cast should credit one catch.

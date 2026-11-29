---
name: inventory-journal
description: Design catch ownership, locks, journal discoveries, selling and rod progression.
---

# Inventory and journal

1. Store individual catches by stable ID. Keep species discoveries and best weight in the journal so they survive a sale. Record a favourite lock on the catch the player owns.
2. Validate lock and ownership on the server at sale time. Update inventory and coins together. Show the server-confirmed count and balance.
3. Verify a locked fish survives bulk sell, a repeated sale applies once, and discoveries remain visible on rejoin.

---
name: catch-balancing
description: Tune starter fish weights, rarity, sizes, mutation chances and sale prices.
---

# Catch balancing

1. Use the design table as a baseline and run Tools/simulate_catches.py with a fixed seed for each rod. Compare expected and sampled rates, average sale price and the size of the early upgrade grind.
2. Roll the species first and keep mutation and relative size separate. Define Giant relative to the species weight range and keep the raw value for records.
3. Recheck the starter table total and sample again when odds change. Record the tuning decision in the handoff.

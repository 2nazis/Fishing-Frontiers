---
name: player-saves
description: Plan profile saves, schema versions, migrations and retry behaviour.
---

# Player saves

1. Define a versioned profile containing coins, inventory, journal, equipment and settings. Give each migration a before and after fixture, including missing optional keys.
2. Make the load state explicit. Safely stop progression writes when the profile load fails. Serialize changes for each profile and keep retries idempotent.
3. Verify a clean join, older profile load, failed load, disconnect and successful rejoin in an isolated test environment.

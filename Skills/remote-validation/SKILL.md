---
name: remote-validation
description: Review the project's Roblox network boundaries and reward validation.
---

# Remote validation

1. List each client message and the server authority it touches. Validate shape, player state, zone, ownership, expiry and a sensible request rate before reward changes.
2. Keep odds and award logic on the server. Return enough data to render the catch and confirm UI state. Make each server-owned cast ID usable for one outcome.
3. Use controlled two-client tests to check isolation and repeated inputs. Record the server state and observed result for any rejected request.

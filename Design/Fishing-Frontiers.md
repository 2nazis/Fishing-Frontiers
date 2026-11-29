# Fishing Frontiers

Roblox game design and modular build plan

## The first playable version

Start on a bright tropical island with a wooden rod, a small dock, a fish buyer and a catch journal. Cast with one button, tap when the bobber dips, then watch your fish break the surface. The same controls work for a tiny Clownfish and a huge Electric Golden Koi. The surprise comes from how the catch moves, sounds and looks.

The shared concept establishes colourful islands with room for encounters in the open sea. Keep Tropical Paradise, Frozen Ocean, Deep Sea, Volcano Bay and the mysterious central island on the world plan. Build the tropical dock first and reserve the other islands and their ocean routes for later updates.

| First playable | Expansion |
| --- | --- |
| One dock, a sheltered fishing spot and a fish buyer | More islands, boats and sea routes |
| Six species, two rods and a catch journal | Biome collections, rod perks and trophy displays |
| Golden and Electric mutations plus a Giant size tag | Rainbow variants, weather and world events |
| Common, Rare and Legendary reveal presets | Cooperative Leviathan encounters and seasonal catches |

### Three features worth prototyping

- **Catch reveals.** Give every fish a short breach. Raise the drama through the splash, the rod bend and the sound as the catch becomes more unusual.
- **Dock trophies.** Later, give each player a display slot for a favourite catch. Let them pin a Giant fish or a mutation they want to keep. The journal can record a species, its best weight and discovered variants even after the fish is sold.
- **Ocean sightings.** Put events in navigable stretches between islands. A glowing school or buoy leads to a temporary fishing pocket. The same encounter system can eventually host the Leviathan.

### The first five minutes

Walk from spawn directly to the dock. A bobber icon shows where casting is valid. Land a first fish, see its catch card, then follow the buyer prompt and sell it. Start with 100 coins and price the second rod at 180. Tune the first trip so a player can reach that upgrade in roughly four to eight ordinary catches. Keep trading, rebirths and underwater travel for later milestones.

## Module 01 Fishing loop

Use one contextual button for Cast and Hook. Keep Cancel available during a cast. Start with a 2–4 second bite delay and a 1.5-second hook window. A successful tap starts a short automatic reel. A miss makes the bobber sink and returns the player to a ready state. Reuse the same loop for touch, keyboard and gamepad with platform-appropriate labels.

| State | What the player sees | What the server owns |
| --- | --- | --- |
| Ready | Cast button and fishing zone cue | Rod, player position and allowed water |
| Waiting | Line arc, splash ring and floating bobber | Cast ID, valid zone and bite schedule |
| Bite | Sharp dip, icon and distinct audio cue | Hook window and cast ownership |
| Landing | Pull animation and fish reveal | One catch roll and one award for the cast |
| Reset | Ready button or brief missed-bite feedback | Cleanup on timeout, cancel, unequip or respawn |

Use a single active cast per player. The client requests a cast and submits the cast ID when the player hooks. The server checks range, equipped rod, session state and expiry, then resolves and credits the catch once. The confirmation starts the presentation. Keep the input available when effects are interrupted, and allow casts to resume as soon as the landing beat ends.

**Ready to move on when** a player can catch, miss, cancel and recast in Studio, including with touch. In a two-player test, each player catches independently and repeated Hook requests award only one fish for a cast.

## Module 02 Fish size and mutations

Roll species from the zone table, then roll size from that species’ weight range. Tag the catch Giant when its weight falls in the top 5% of that range. Roll one mutation separately, so a Clownfish can be Golden and a Golden Koi can be Giant and Electric. Golden Koi is a species name. Its Golden mutation, if rolled, appears as a separate badge.

| Tropical fish | Rarity | Weight | Starter chance | Base coins |
| --- | --- | --- | --- | --- |
| Clownfish | Common | 0.2–0.8 kg | 34% | 10 |
| Blue Tang | Common | 0.4–1.3 kg | 28% | 12 |
| Reef Snapper | Uncommon | 1.2–4.0 kg | 20% | 20 |
| Sand Ray | Uncommon | 4–14 kg | 12% | 26 |
| Golden Koi | Rare | 3–12 kg | 5% | 55 |
| Crystal Shark | Legendary | 28–75 kg | 1% | 150 |

Use a uniform size roll at first. Keep raw weight for comparisons and round only for display. Start mutations at 96% standard, 3% Golden and 1% Electric. For prices, multiply base coins by a size factor interpolated from 1.00 to 1.30 across the species’ range and a mutation factor of 1.00, 1.30 or 1.60, respectively. Round once at the end. Treat the table and timing values as playtest starting points.

Keep the Wooden Rod on the base table. For the Reef Rod, multiply Rare and Legendary weights by 1.20 and normalise the full table. Keep size and mutation odds steady at launch so the effect of the upgrade is easy to understand. Add Rainbow when you have a distinct visual treatment for it.

Record an immutable catch ID, species ID, raw weight, size tag, mutation ID and locked sale value. Keep species IDs stable across updates. Treat rarity and display assets as catalog lookups. Test the Giant threshold and mutation combinations with deterministic rolls in Studio.

## Module 03 Catch animation and VFX

Make the rod feel responsive even on a common catch. Use four short animation clips for cast, idle hold, hook and lift. Reuse one scripted breach path with different fish silhouettes and tune the height and duration per preset. Animation markers such as `ReleaseLine` and `LiftPeak` can synchronise the line launch and card presentation. Tie water effects to the actual bobber and breach positions.

| Beat after confirmation | Ordinary catch | Special catch |
| --- | --- | --- |
| 0.00–0.18 s | Quick rod snap and reel click | Deeper bend and a sharper line-tension cue |
| 0.18–0.45 s | Short arc, small splash and droplets | Higher breach for rarity, wider foam ring for Giant |
| 0.45–0.85 s | Small card with name and weight | Clear badges, tier sound and one mutation effect |
| 0.85–1.40 s | Return rod to ready stance | Brief finish on the card while controls return |

### How special effects combine

- **Rarity owns the reveal.** Rare adds a coloured arc and two-note chime. Legendary extends the breach and adds a short, distinct reveal sound. Use rarity text and icons alongside colour.
- **Size owns the motion.** Giant adds a deeper rod bend, heavier splash audio and wider water impact. Start by capping the displayed fish scale at 1.5× the rig’s normal presentation size.
- **Mutation owns the surface.** Golden gives scales a warm glint and a short sparkle trail. Electric traces the fish with two thin arcs and a dry crackle. Rainbow can later use a soft shifting rim.
- **Combined example.** A Giant Electric Golden Koi uses the Rare reveal, the Giant foam ring and Electric arcs. Its card reads “Golden Koi”, “Rare”, “11.8 kg”, “Giant” and “Electric”. Play the Rare chime over one heavy splash with a quiet crackle.

Compose the layers in one presenter and play each beat once. Start with one hero burst, one water ring and two simultaneous accent sounds at most. Use short particle bursts and reuse the reveal model and attachments. Limit enhanced effects to the catching player. Give nearby players a brief splash cue. A reduced-effects option keeps the card, icons and essential audio while removing camera motion, bright pulses and dense particles. Test rapid catches and cleanup on respawn.

## Modules 04 to 06 Progression and exploration

### Module 04 Inventory journal and economy

Show fish cards with species, weight, rarity and mutation. Let players lock favourites. The buyer offers a single sale or Sell Unlocked with a coin preview. The server confirms the IDs it removed and the amount credited. Update journal records when the catch is awarded, so selling never removes a discovery. Save inventory, coins, journal, equipment and settings in a versioned player profile. Block writeback after a failed load and handle save retries without duplicating a sale.

**Done when** a player can lock a fish, sell the others, buy and equip the Reef Rod, then rejoin with the correct balance, journal and equipment.

### Module 05 Islands and boats

Use the shared map as a blockout guide. Keep the tropical dock visible from spawn and put an event buoy on the first route out. Build the route with a starter skiff, a recognisable destination silhouette and one point of interest. Tune travel time with the actual boat before locking map distances.

| Destination | Landmark | Catch or encounter hook |
| --- | --- | --- |
| Tropical Paradise | Bright dock and sheltered reef | Golden Koi and Crystal Shark |
| Frozen Ocean | Ice cliffs and a lantern pier | Ice Salmon and Frost Whale |
| Deep Sea | Glowing ruins above a dark trench | Abyss Angler and Void Kraken |
| Volcano Bay | Lava-lit cliffs and black sand | Magma Bass and Inferno Shark |
| Central island | Mysterious monument visible from sea | Later unlock tied to the journal |

**Done when** a player can board, navigate to a buoy and return to the dock without requiring help or losing their rod controls.

### Module 06 Open ocean events

Start with a **Glowing Shoal**. An ocean buoy announces a short-lived fishing pocket. Once active, it uses its own table and ordinary casting rules. Give it one signature fish and a temporary map marker. Later, reuse the marker, countdown and zone for **Whirlpool Drift** or **Shipwreck Salvage**.

Add **Leviathan Breach** after the shoal works. Give players a 60-second rally, a visible breach and a shared landing meter. Successful hooks inside the event zone contribute server-verified progress. Scale the target from the participant count at the end of the rally and cap the target. Keep the zone open for late arrivals. Pay each eligible participant once, including those who join late and contribute before completion. End with a shared water plume and a short personal results card.

**Done when** the event announces, opens, ends and cleans up on an empty or populated server. Verify timeouts, late arrival and one payout per eligible player.

## Roblox Studio module layout

| Location and module | Responsibility | First milestone |
| --- | --- | --- |
| ServerScriptService / FishingService | Validate requests and own cast sessions and awards | Dock prototype |
| ServerScriptService / FishRoller | Roll species, size and mutation from an injected RNG | Dock prototype |
| ServerScriptService / FishTables | Store private zone weights and economy settings | Dock prototype |
| ReplicatedStorage / FishCatalog | Share stable species IDs and display metadata | Dock prototype |
| ReplicatedStorage / FishingRemotes | Carry cast requests, bite timing and confirmed outcomes | Dock prototype |
| StarterPlayerScripts / FishingController | Bind inputs and update bite and cast HUD | Dock prototype |
| StarterPlayerScripts / CatchPresenter | Play visual presets from a confirmed catch | Dock prototype |
| ServerScriptService / ProfileService | Own inventory, journal, settings and durable writes | Progression |
| ServerScriptService / ShopService | Validate sales, locks and rod purchases | Progression |
| ServerScriptService / BoatService | Spawn starter skiffs and manage ownership | Exploration |
| ServerScriptService / OceanEventService | Schedule event zones, track progress and grant payouts | Ocean events |

Keep a thin server bootstrap and a thin client bootstrap. Put animation IDs, particle templates, sounds and fish models in a shared asset folder. Keep catch odds, reward decisions and profile mutations on the server. Client presentation consumes a compact catch result and can use a local preview fixture in Studio.

### Proposed messages

- **RequestCast** client to server. Supply a target position. Server resolves the water zone from that target and the player’s location.
- **CastAccepted / BiteStarted** server to client. Send the cast ID, then the bite timing and expiry. Give the client a timely cue and allow reasonable latency when tuning the hook window.
- **RequestHook / RequestCancel** client to server. Supply the active cast ID. Validate the current session and action before changing state.
- **CatchConfirmed** server to client. Send catch ID, species ID, weight, size tag and mutation ID after awarding. The presenter picks presets through the catalog and de-duplicates playback by catch ID.

## Build order and checkpoints

| Milestone | Build | Acceptance check |
| --- | --- | --- |
| 1. Dock prototype | One dock, rod, placeholder fish and one-button loop | Catch, miss, cancel and recast on touch and desktop |
| 2. Catch polish | Six species, size and mutation rolls, first animation and VFX presets | Preview Common, Rare, Legendary and Giant Electric. Check reduced effects and fast recasts |
| 3. First progression | Inventory, buyer, Reef Rod, journal and persistence | Lock, sell, purchase and rejoin. Simulate failed load and duplicate sale |
| 4. First voyage | Starter skiff, second island blockout and buoy | Complete the round trip and validate cast zones |
| 5. First world event | Glowing Shoal and personal reward | Check solo, multiplayer, late join and timeout |
| 6. Frontier update | Leviathan, trophy slot and one fully built new biome | Verify contributions, cleanup and exactly one payout |

### Working with AI one module at a time

Give the coding assistant the module’s responsibility, proposed dependencies and acceptance check. Ask it for the ModuleScript, the thin hookup script and the Studio test steps for that module. Keep the current interface and data keys in the prompt when requesting changes. Check original fish assets for clean silhouettes and consistent pivots before importing them. Record each finished milestone and its tuning changes in the Markdown copy.

For the first task, build `FishingService` and `FishingController` against one dock and a fixed Clownfish result. Test cast, hook, miss and cancel with two Studio clients. Then pass that confirmed result to `CatchPresenter` and polish one landing sequence before adding more fish.

## References

- [Shared Fishing Frontiers concept and revised island map](https://chatgpt.com/share/6b0b6e3a-1504-83ed-8cf2-749a56bac637)
- [Roblox animation events](https://create.roblox.com/docs/animation/events)
- [Roblox particle emitter](https://create.roblox.com/docs/reference/engine/classes/ParticleEmitter)
- [Roblox remote events and callbacks](https://create.roblox.com/docs/scripting/events/remote)
- [Roblox data stores](https://create.roblox.com/docs/cloud-services/data-stores)

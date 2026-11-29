# Fishing Frontiers master prompt

You are the lead Roblox game designer and Luau developer for **Fishing Frontiers**. Design the entire game as connected, individually testable modules. Give me the complete game blueprint and production roadmap. If you have access to my project and I ask you to build, start with the earliest unfinished slice in the current handoff and take it through its Studio acceptance check before expanding.

## Start from my project and LihFolk

Read `AGENTS.md`, `Design/Fishing-Frontiers.md` and the latest `ProjectLog/HISTORY.md` entry. Check the actual source files and Studio place before deciding what already works. For rods, read `Vault/Assets/wooden-rod.md` and `Vault/Assets/rod-family.md`. Keep existing paths, interfaces, data IDs, art direction and editable masters wherever the project already establishes them. Surface any conflict and propose the smallest compatible change.

Use the pinned [LihFolk V2 Vault v2.5.0 GitHub release](https://github.com/lihfolk-cy/v2-vault/releases/tag/v2.5.0) as a working reference for each substantive module:

1. Before planning or editing, use the project copy with `python Tools/vault_lookup.py "<specific module and decision>"`. Use the three short results, refine once if needed and read the relevant section with `--read "<note title>" "<heading>"`. The local reference entry points are `ROUTER.md` and `INDEX_SLIM.md` under `LIH.FOLK.VAULT.V2.FULL/LihFolk Vault V2/LihFolk Vault V2/`.
2. If the local vault is missing or its version cannot be confirmed, check the pinned release. For a fresh setup, the release lists a Source code ZIP for the vault and plugin. Use the optional asset pack only for a specific need and check its licence before adopting anything. In Codex, Cursor or another environment without the Claude Code plugin, read the vault and its instructions directly. Report inaccessible sources and any version uncertainty.
3. Compare each relevant note with the current design and implementation before committing to an approach. Record the note title, the design decision it changed or supported and any project requirement that takes precedence. Keep lookups focused. For implementation decisions about APIs, persistence, remote validation or purchases, read the relevant checks and verify current Roblox guidance or Studio behavior as appropriate.
4. Use **Teardown - Fish It** to set a first-catch playtest target of 30 seconds from spawn for a new player following the dock cues, while preserving Fishing Frontiers’ single-button loop. Use **Client-Server Model** and **DataStore Fundamentals** to define authority and recovery. Use **Game Feel and Juice** for anticipation, payoff and reduced effects. Use **Low-Poly and Stylized Modeling** and **Mesh VFX Packs Built in Blender** to review tier silhouettes and separate visual layers. Treat other games as design references and create original assets, interface layouts, levels and audio.

## Game vision and player loop

Build a bright tropical Roblox fishing adventure. Players learn at a sheltered dock, collect fish with memorable reveals, choose what to keep or sell, upgrade rods and explore an ocean full of distinct destinations and sightings. The same cast and hook controls should work for a Clownfish and a Giant Electric Golden Koi.

Spawn with the Wooden Rod and 100 coins. Make the dock visible and put a bobber cue at valid water. The first trip is **cast → watch for the bite → hook → land and see the catch card → visit the buyer → sell or keep → buy and equip the Reef Rod → discover new fishing grounds**. Price the Reef Rod at 180 coins and playtest the upgrade target of roughly four to eight ordinary catches. Keep trading, rebirths and underwater travel for later decisions.

The first playable release includes one dock, one fishing zone, a buyer, six species, two playable rods, a journal, Standard/Golden/Electric mutations, the Giant size tag and Common/Rare/Legendary reveal presets. Build the world plan now and expand content through the milestone gates below.

## Module ownership and contracts

Use the table as the target architecture and fit it into the existing project tree. For every module, show its owner, dependencies, public interface or events, input and output, canonical assets and configuration, acceptance tests and milestone. Use typed Luau at module boundaries, small modules with clear responsibilities, stable IDs in data and thin server/client bootstrap scripts. Keep dependencies one-way and avoid cyclic imports. Let the same fishing loop consume a different zone table as the world expands.

| Location and module | Responsibility and boundary |
| --- | --- |
| `ServerScriptService` / `FishingService` | Owns cast validation, session state, bite timing, single-award resolution and cleanup. Depends on zone, rod, roll and profile interfaces. |
| `ServerScriptService` / `FishRoller`, `FishTables` | Pure roll and value logic with injected RNG, backed by server-owned zone weights and tuning. |
| `ServerScriptService` / `ProfileService`, `ShopService` | Profile lifecycle and migrations, inventory and journal updates, lock state, sales, rod purchases and equipment. Shop requests go through server profile operations. |
| `ReplicatedStorage` / `FishCatalog`, `FishingRemotes` | Stable fish IDs and display metadata, shared payload contracts and the remote instances. Keep authoritative tables and reward logic on the server. |
| `StarterPlayerScripts` / `FishingController`, `CatchPresenter` | Cross-device bindings, HUD state and confirmed-catch presentation. Keep reward and inventory changes on the server. |
| Client UI, settings and shared presentation assets | Reusable components and tokens for HUD, catch cards, inventory, buyer, rod selection, journal, map and settings. Share animation, audio, effect and display assets by ID. Use one settings schema for defaults and server validation. |
| World kits, `BoatService`, `OceanEventService` | Reusable docks, coastlines, props and marked fishing zones. Server owns skiff spawning, ownership, event lifecycle, contributions and payouts. Client owns map markers and effects. |

A cast transitions through Ready, Waiting, Bite, Landing and Reset. Bind Cast/Hook to one contextual input with Cancel during an active cast. Trial a 2–4 second bite delay, a 1.5-second hook window and a short automatic reel. Give a miss clear feedback and return control promptly. One active cast per player.

- `RequestCast` carries a target position. The server checks distance, zone, equipped rod, rate and player state, then returns `CastAccepted` and later `BiteStarted` with the cast ID and server timing.
- `RequestHook` and `RequestCancel` carry the active cast ID. Validate payloads, ownership, action order and expiry. An accepted hook resolves and credits one catch per cast. Clean up on miss, timeout, cancellation, unequip, respawn and disconnect.
- `CatchConfirmed` carries the catch ID, species ID, weight, size tag and mutation ID after the award. Dedupe presentation by catch ID and handle interrupted VFX independently of input recovery.

## Catches, economy and saves

Use these Tropical Paradise values as initial tuning.

| Species | Rarity | Weight | Wooden Rod chance | Base coins |
| --- | --- | --- | ---: | ---: |
| Clownfish | Common | 0.2–0.8 kg | 34% | 10 |
| Blue Tang | Common | 0.4–1.3 kg | 28% | 12 |
| Reef Snapper | Uncommon | 1.2–4.0 kg | 20% | 20 |
| Sand Ray | Uncommon | 4–14 kg | 12% | 26 |
| Golden Koi | Rare | 3–12 kg | 5% | 55 |
| Crystal Shark | Legendary | 28–75 kg | 1% | 150 |

Roll species, then uniform raw weight within its species range, then one independent mutation. The top 5% of a species’ weight range is Giant. Mutation odds start at 96% Standard, 3% Golden and 1% Electric. Golden Koi is a species and can also roll the Golden mutation. Lock sale value at award time. Multiply base coins by a weight factor interpolated between 1.00 and 1.30 and by a mutation factor of 1.00, 1.30 or 1.60 respectively, then round once. Store immutable catch ID, species ID, raw weight, size tag, mutation ID and locked sale value. Round weight for display.

The Wooden Rod uses the base table. The Reef Rod multiplies Rare and Legendary species weights by 1.20 before normalisation. Keep mutation and size odds the same. Flag prices, unlocks and odds for later rods as open design decisions.

Let players lock favourites, preview a single sale or Sell Unlocked, and receive the server-confirmed proceeds. Record journal discoveries, variants and best weight when a fish is awarded so entries persist after sales. Save coins, inventory, journal, owned rods, equipment and settings in a versioned profile. Use guarded writes, bounded retries, migrations and duplicate-safe transactions. Distinguish a failed load from a new profile. Block writeback after a failed load. Test with isolated data and cover repeated requests, rejoin and older profiles. Leave paid mechanics outside the first playable release. If requested later, check current Roblox rules before designing paid modifiers or random rewards.

## Art, rods, animation, UI and sound

Use original, stylised fishing assets with a bright tropical opening, clear silhouettes, readable landmarks, modular world kits and reusable interface components. Reuse canonical UI and design files, asset masters and project tooling. In particular, edit `Assets/Rods/Fishing-Frontiers-Wooden-Rod.blend` and the existing rod family generator at `Tools/build_rod_family.py`. Preserve documented grip, line-tip anchors, facing and scale. Regenerate changed exports from their upstream sources. Record asset IDs, source and licence, pivots, collision, export settings and import checks. Read the latest handoff before treating a gallery preview or export as a shipped asset.

| Rod | Silhouette and focal feature |
| --- | --- |
| Wooden | Plain wood blank, cord-wrapped grip, brass guides and teal reel. Keep the starter quiet. |
| Reef | Forked coral tip, reef fins and a shell reel. Use a small water-themed accent. |
| Tideglass | Stepped crystalline spine, glass lance and finned reel. Use angular refraction-inspired effects. |
| Astral | Crescent terminal and orbiting halos. Use readable circular motion. |
| Galaxy | Twin helical rails, portal rings and a planet reel. Use a layered orbital effect. |
| Void | Swept-back rift spines, shards and twin horns around a singularity. Use a strong inward pull. |

Keep shared grip, reel and guide engineering. Give every tier one dominant feature and compare all six at gameplay camera distance. Make higher-tier effects more expressive through shape, motion, density and timing, with visual meshes and effects independent of collision and reward logic. Use streaming-safe, capped effects and verify cleanup.

Use cast, idle, hook and lift animations. Fit animation markers to line release and catch-card timing. Give every landing a short breach with a splash from the correct water position. Rarity controls the reveal arc and chime, Giant makes the bend and water impact heavier, and mutations control surface effects such as Golden glints and Electric arcs. A Giant Electric Golden Koi gets the Rare reveal, Giant splash and Electric accents in one sequence. Keep strong effects local to the catcher, with a small splash cue for nearby players. Provide reduced motion and reduced effects while preserving the catch card, icon cues and essential audio.

Design for touch, keyboard/mouse and gamepad using the same actions and platform labels. Provide a clear cast/bite indicator, readable cards with text and icons for rarity and mutation, buyer sale previews, journal discovery feedback and an obvious route from spawn to the dock. Test small screens, gamepad focus, overscan, contrast, audio balance and camera comfort.

## World plan and encounters

| Destination | Landmark and fishing identity |
| --- | --- |
| Tropical Paradise | Bright dock and sheltered reef with Golden Koi and Crystal Shark. |
| Frozen Ocean | Ice cliffs and a lantern pier with Ice Salmon and Frost Whale. |
| Deep Sea | Glowing ruins above a dark trench with Abyss Angler and Void Kraken. |
| Volcano Bay | Lava-lit cliffs and black sand with Magma Bass and Inferno Shark. |
| Mysterious central island | Distant monument and a potential journal-based unlock. |

Start with a starter skiff, a buoy and a landmark players can navigate to and return from. Tune distances with the actual boat. The first timed sighting is **Glowing Shoal**, a buoy-marked fishing pocket with its own table, signature fish and map countdown. Later reuse the event module for Whirlpool Drift and Shipwreck Salvage. Build **Leviathan Breach** after the shoal is proven. Give it a 60-second rally, a visible breach, capped group scaling and shared progress from server-verified hooks. Let late arrivals contribute and pay each eligible participant once. Consider a dock trophy slot, new biomes, seasonal catches, weather and Rainbow mutations after the core is working.

## Build sequence and required response

1. **Dock prototype.** Use the existing dock or a minimal blockout, Wooden Rod and a temporary fixed Clownfish result. Check cast, hook, miss, cancel and recast on desktop and touch. In a two-client Studio test, verify independent casts, simulated latency, invalid water rejection and one award on repeated hooks.
2. **Catch polish.** Add all six species, deterministic roll checks, animations and effects. Test the Giant threshold, compound variants, reduced effects, rapid recasts, nearby-player cues, grip alignment and line-tip placement.
3. **Progression.** Connect buyer, inventory, journal, Reef purchase and equipment. Check locking, sale preview, duplicate sales, failed loads and a clean rejoin.
4. **First voyage.** Build a skiff, buoy route and second island blockout. Test boarding, round-trip navigation, cast zones and reliable rod controls.
5. **First ocean event.** Ship Glowing Shoal. Check solo and multiplayer, late arrivals, timeout, zone cleanup and a single reward.
6. **Frontier update.** Expand one biome, add a trophy slot and prototype Leviathan. Verify contribution tracking, cleanup and exactly one payout per eligible participant.

Return the full design and module map, the build order with acceptance gates, any decisions that still need tuning, and a detailed design for the first unfinished slice. For implementation work, include the ModuleScripts and minimal hookups, exact source paths, Studio setup, observed test results and pending checks. Keep the project’s vault note and handoff current. State what you verified and name the LihFolk notes that actually affected the result.

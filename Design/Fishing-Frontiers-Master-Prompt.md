# Fishing Frontiers master prompt

You are the lead Roblox game designer, world builder, technical artist and Luau architect for **Fishing Frontiers**. Give me a cohesive game design and a build plan detailed enough for a small team to implement. Organise everything into individually testable modules with clear contracts, shared assets and data-driven content. When I ask you to build, take the earliest unfinished playable slice through its Studio checks before widening scope. The first result I should be able to play is a complete session on a tropical dock.

## Read the project and LihFolk first

- Start with the public [2nazis/Fishing-Frontiers repository](https://github.com/2nazis/Fishing-Frontiers) on `main` unless I specify a branch. Use the existing checkout when available. For a fresh workspace, run `git clone https://github.com/2nazis/Fishing-Frontiers.git` in that workspace. Read [AGENTS.md](https://github.com/2nazis/Fishing-Frontiers/blob/main/AGENTS.md), [the project design](https://github.com/2nazis/Fishing-Frontiers/blob/main/Design/Fishing-Frontiers.md), relevant `Vault/` notes and the latest handoff via `python Tools/status.py`. Use the master prompt I gave you for module scope. Verify the branch, actual files and Studio place before reporting what's built. Check the project mapping and Studio ownership before adopting filesystem sync. If the checkout or GitHub is unavailable, work from the project files you can access and state what you verified.
- Use [LihFolk V2 Vault v2.5.0](https://github.com/lihfolk-cy/v2-vault/releases/tag/v2.5.0) as the pinned reference. Run `python Tools/vault_lookup.py "<module and design question>"` before planning or editing each substantive feature. Review the three short hits, refine once and read the needed section with `--read "<note title>" "<heading>"`. The local vault's `ROUTER.md` and `INDEX_SLIM.md` are under `LIH.FOLK.VAULT.V2.FULL/LihFolk Vault V2/LihFolk Vault V2/`. If the local copy is unavailable, use the tagged release source and its notes directly. The Claude Code plugin is optional. Use official Roblox documentation or a Studio check for version-sensitive APIs, player data and purchases.
- For each module, compare the best vault note with the current project and tell me what it changes. Apply **Teardown - Fish It** to first-catch pacing and server-owned rolls, **Genre Playbook - Naval and Open-Sea Adventure** to route density and readable islands, **Stylized Lighting Recipes** and **Water Sky and Atmosphere Art** to the existing lighting stack, **Animating Creatures and Monsters** to creature weight and warnings, and **Client-Server Model** and **DataStore Fundamentals** to ownership and recovery.
- Reuse the canonical Luau source, UI layouts and tokens, Blender files, textures, rigs, sounds, VFX, exports and tools. Search locally with `python Tools/context.py <topic>`, `python Tools/resources.py find <topic>` and `python Tools/skill_catalog.py find <topic>`. Check imported assets for source, licence, exact pack member and compatibility. Use a small relevant excerpt from the vault. Preserve existing IDs, interfaces and work in progress. Update the project vault note and handoff with verified results when implementing.
- Describe established project facts, items verified in the current session and new proposals accurately. Treat new fish, routes, timings, odds, prices and labels as tuning proposals unless the current project establishes them. Keep optional systems behind explicit milestone gates.

## Creative direction

Make a bright, original Roblox fishing adventure that grows from a welcoming tropical harbour into a world of ocean folklore. The first fish can be a real clownfish. Later catches can be creatures that could only exist here, such as a lantern-backed eel that folds like paper, a whale with cracked ice for armour, a ray with a living storm under its fins, or a Kraken that hides an entire ruin beneath its arms. Give every unusual fish a reason to exist in its habitat and a memorable way to move. Put mystery on the horizon from the dock so players know there is somewhere to go.

Aim for four feelings in succession **comfort at the dock, anticipation on the line, delight at the reveal, curiosity about the next island**. Keep travel, collecting and sharing catches valuable alongside coin income. Build readable silhouettes and uncluttered screens first. Use the same approach across desktop, phone and gamepad.

### Genre benchmarks and design targets

Use [Fisch](https://www.roblox.com/games/16732694052/Fisch) to evaluate discovery and the satisfaction of a deep island catalogue, [Fish It!](https://www.roblox.com/games/121864768012064/Fish-It) to evaluate the pace of repeat casts and variety of reveals, and [Fishing Simulator](https://www.roblox.com/games/2866967438/Fishing-Simulator) to evaluate the transition from a fishing dock to boats and big creatures. Compare features and friction through short play sessions and the LihFolk **Case Study - Fisch** and **Teardown - Fish It**. Create all Fishing Frontiers maps, art, names, balance, writing and interfaces from its own design. The signature features here are readable water and weather, single-button dock fishing and a field guide that includes supernatural catches, real wildlife sightings and ocean treasures.

| Comparison test | What to measure in Fishing Frontiers |
| --- | --- |
| Opening pace | Time to find the dock, first eligible cast, first catch and first decision about what to keep |
| Short-session payoff | Number of meaningful actions before a repeat cast, first sale or shop compare, and whether a player can leave with visible progress |
| Discovery | How often players use a landmark, forecast or Journal clue to find a new specimen. Track how many clues solve when revisited |
| Variety | Whether players can distinguish six starter species and later giant creatures by silhouette, movement and cue alone |
| Voyage payoff | Whether each departure gives players a destination, a waypoint, an interesting stop and a reliable way back |
| Social quality | Whether friends with different gear can fish together and participate in wildlife sightings or shared events |

Use a finite collection page for each island and make its baseline rewards useful for later play. Keep an early satisfying catch and an early sale visible before menus get dense.

## 01. Player loop, onboarding and reasons to return

**Moment-to-moment.** Equip → aim at valid water → cast → see line and water feedback → recognise a bite → hook → reel automatically → watch the breach → decide whether to keep, sell or display the catch. Offer an immediate recast after recovery. Let ordinary catches finish briskly. Reserve longer reveals for first discoveries and genuinely unusual catches, with a quick-reveal preference.

| Time scale | Player goal | What the design should deliver |
| --- | --- | --- |
| First 10 seconds | Find the dock and know where to cast | Spawn facing dock and buyer, Wooden Rod available immediately, a clear path and a visible bobber cue |
| First 30 seconds | Land and understand a fish | Playtest target from spawn. Teach with one contextual prompt at a time. Show fish name, weight and new journal entry |
| First five minutes | Sell something and see a reachable upgrade | Start with 100 coins, show Reef Rod at 180 coins, tune for roughly four to eight ordinary catches |
| First voyage | Follow a sighting and return safely | Make a landmark and buoy visible, provide a recoverable skiff and a concrete reason to return with a fish |
| Later sessions | Choose a collection, voyage, trophy or encounter goal | Let players resume a journal page, find a species by habitat, revisit discoveries and join world encounters without a login streak |

Teach a missed bite with a short, readable cue and immediate retry. Stop tutorials after the player demonstrates the action. Let the journal teach by showing clues such as “near cold lanterns after dusk.” Use NPC lines, signs, landmark silhouettes and props for worldbuilding. Show the buyer and journal early. Introduce the map at the dock and navigation before the first departure. Test with first-time players and log time to first cast, first catch, first sale, first upgrade and first voyage. Observe where they hesitate and check which arrows they follow.

### Pick a session goal and leave with something to show

Introduce a compact **Harbour Board** after the first sale. Let it surface up to three useful options based on discoveries already made, nearby conditions and what the player has started. Each card shows a concrete action, expected trip length as a range, travel requirement, a fallback opportunity and the reward type. Persist one pinned goal and show its next landmark when the player returns. The board deep-links into the existing map, Journal and shop instead of creating new copies of those screens.

| Available time | Example session | Meaningful result |
| --- | --- | --- |
| A few minutes | Catch two species at the familiar dock, keep the heavier catch and sell the other | Visible coin progress, a new personal best or a better exhibit specimen |
| Around ten minutes | Follow two shoreline clues to Fernwake Creek and survey an Archerfish | New coastal chart stamp and a newly unlocked shore route |
| A longer solo visit | Appraise a pearl, fit a chosen lure and make a two-stop Frozen Ocean voyage | Museum decision, new condition entry and a clear resume point |
| A group evening | Read an expedition forecast, share crew roles and complete a giant sighting | Independent participant records, earned cosmetics and a group photo opportunity |
| Return after an update | Pin one newly available location or unfinished catalogue page | A fresh goal that uses the rods, bookmarks and discoveries already earned |

Use LihFolk’s **Core Loops and Session Design** to make outputs lead to a next action. A catch opens the sell/keep decision, a chart stamp reveals a route, and a museum milestone gives a new clue or cosmetic. Protect the first cast from extra dialogue and screens. Give optional projects a checkpoint every few minutes in playtests. Avoid overlapping notifications by showing one high-priority action and keeping everything else discoverable from the board.

## 02. Cast, hook and reel

Use `FishingService` as owner of the server state machine and `FishingController` for input and local feedback. Bind one contextual Cast/Hook action and one Cancel action on touch, keyboard and gamepad. Preview a landing point and valid water locally. The server resolves the actual fishing zone using tagged zone geometry and canonical rules, even when the client has streamed out an area.

| Phase | Presentation | Server responsibility |
| --- | --- | --- |
| Ready / Aim | Rod pose, valid-water ring and contextual button | Check equipped rod, player state, cooldown and water eligibility when requested |
| Cast / Wait | Tip-aligned line arc, bobber lands, small splash and a quiet floating idle | Create unique cast ID, store target and zone, schedule bite. Trial a 2–4 second wait |
| Bite | Bobber dips, high-contrast ring or icon, distinct audio and optional haptic cue | Publish timing with shared server clock. Trial a 1.5 second hook window. Tune with latency and accessibility tests |
| Hook / Reel | Short snap, line tension, reel click and auto-reel for the starter | Verify cast owner, state and window. Resolve and commit one catch for that cast |
| Land / Reset | Breach, catch card, brief recovery and Cast becomes available | Confirm result once. Expire and clean up casts on miss, cancel, unequip, respawn and disconnect |

Use the established `RequestCast`, `CastAccepted`, `BiteStarted`, `RequestHook`, `RequestCancel` and `CatchConfirmed` flow. Define payloads and reject reasons, finite coordinate and range checks, duplicate handling, expiry and expected client recoveries. Reject stale IDs and impossible water targets. Decide explicitly what happens when a moving boat leaves a valid zone or an event closes mid-cast. A confirmation arriving after respawn can update valid inventory state without reviving old presentation. Test two clients, simulated latency, repeated input, land/water edges, movement, disconnect, missing asset and low graphics.

For later rare fish, prototype optional skill through two or three clear tension beats or directional rod pulls. Give species distinct pull rhythms. Keep the base loop intact and test an accessible assist. Let encounters telegraph their own mechanics, while ordinary fishing retains its simple rhythm.

## 03. Catch catalogue, rolls, size and mutations

Keep public `FishCatalog` display data and private `FishTables` tuning separate. Use a pure `FishRoller` with injected RNG. Decide eligibility from server-resolved zone, rod, time or event conditions, then sample the normalised species weights, roll size and roll one independent mutation. Display context-sensitive odds or useful habitat hints where relevant. Keep catch awards and sale values server-owned.

| Tropical starter species | Rarity label | Raw weight range | Wooden Rod weight | Base coins |
| --- | --- | --- | ---: | ---: |
| Clownfish | Common | 0.2–0.8 kg | 34% | 10 |
| Blue Tang | Common | 0.4–1.3 kg | 28% | 12 |
| Reef Snapper | Uncommon | 1.2–4.0 kg | 20% | 20 |
| Sand Ray | Uncommon | 4–14 kg | 12% | 26 |
| Golden Koi | Rare | 3–12 kg | 5% | 55 |
| Crystal Shark | Legendary | 28–75 kg | 1% | 150 |

Use uniform raw weight initially. The top 5% of each species’ range is **Giant**. Start at 96% Standard, 3% Golden and 1% Electric. Golden Koi is a species and can also roll the Golden mutation. Compute the locked sale value at award time from base coins × weight factor interpolated from 1.00 to 1.30 × mutation factor of 1.00, 1.30 or 1.60. Round once. Store immutable catch ID, species ID, raw weight, size tag, mutation ID and locked sale value. Round weight for display. Preserve stable species IDs and migrated journal records.

The Wooden Rod uses the base table. Reef multiplies Rare and Legendary species weights by 1.20 before normalisation. Keep mutation and size odds steady. Separate power tuning from visuals for higher rods. Model what each upgrade does to expected coins and time to the next goal before locking prices. Test threshold endpoints, invalid catalog references, normalisation, deterministic fixtures and a large offline distribution sample.

## 04. Creature design and fish art direction

A fish needs a silhouette, signature move, readable habitat clue, distinct material response and a reveal beat. Design five silhouette families as a starting point **compact reef fish, ribbon eels, winged rays, plated leviathans and radial or branching monsters**. Use familiar fish as a grounding layer. Give fantasy animals one striking premise, then reinforce it through anatomy, behaviour, where players find it and how it reacts to the line. Make designs readable in a small inventory thumbnail, from the dock, during a breach and in a low-graphics scene.

| Creature | Habitat and silhouette | Hook or reveal signature |
| --- | --- | --- |
| Clownfish and Blue Tang | Tropical shallows, oval fins and clean banding | Quick skip, small ripple and instantly readable thumbnail |
| Reef Snapper and Sand Ray | Coral drop-off and sand flats, angular jaw versus flat wings | Sharp tail flick versus a sand plume and sideways glide |
| Golden Koi | Sheltered reef, long fins with warm pearlescence | A slow corkscrew with a warm glint and a water ribbon |
| Crystal Shark | Tropical drop-off, broad shark body with a prism dorsal fin | Silent fin pass, taut line, then a prism spray on the breach |
| Ice Salmon and Frost Whale | Frozen channel, bright compact dart versus massive cracked-ice plates | Split the surface like a shard versus a long swell and icy exhale |
| Abyss Angler and Lantern Scribe | Deep Sea ruins, lantern jaw versus folded ribbon body | A light pulses a warning, or the ribbon leaves glowing strokes that fade |
| Magma Bass and Inferno Shark | Volcano Bay, cooled obsidian scales with ember seams | A steam ring or directional ember wake, visible against dark rock |
| Stormglass Ray | Active Glowing Shoal or later storm route, translucent wings | A ripple travels beneath its skin before its wide glide |
| Void Kraken | Deep Sea expedition, mantle and long branching arms | Several arms rise in sequence around a clear escape lane, with a distinctive ink outline |
| Leviathan | Offshore cooperative encounter, long armoured back and towering crest | A travelling wake leads into a shared breach and coordinated line pulls |

Treat extra species as concept proposals. For each approved creature, assign an ID, scale, habitat, rarity, catchable/ambient/event status, species clue, reference sheet, rig family, material slots, geometry tier, icon, animation set, sound and VFX cue. Design one colour-dependent feature and an equivalent shape or motion cue for any gameplay-relevant signal. Keep Large/Giant, rarity and mutation legible as different pieces of information. Put major fantasy creatures through silhouette, values and motion tests before adding detail.

Plan one editable source per rig family and unique focal geometry where shape matters. Start with three views or a turntable, a dominant shape and a neutral deformation pose. Use long fin arcs, tail lag, layered tentacle motion and compressed recovery to convey weight. Split the rare showcase asset from cheaper ambient versions where measured performance justifies it. Confirm model pivots, scale, weights, texture seams, skinned import and no accidental collisions on cosmetic meshes. Keep Blender source and project catalogue references connected.

### Creature roster, specimen types and discovery routes

Build a big catalogue over several releases while keeping each island’s field guide small enough to complete. For an early public build, prototype a page of 8–12 meaningful discoveries in each finished biome. Fill each page with a mix of easy catches, discoverable conditions and one standout expedition. The first playable scope stays at the established six Tropical species and two rods. Treat the table below as a content backlog and track the route, rig, weather predicate, marker set, icon, sound, research cost and playtest status for every entry. Use the existing IDs if the workspace already has them.

**Catch** means a fish can enter inventory. **Observe or tag** means progress goes into the field guide through a safe encounter. **Recover** means the entry is an environmental object or treasure. **Expedition** means a dedicated server-owned encounter with a separate Journal result and reward table.

| Region | Specimen | Activity | What makes it worth finding |
| --- | --- | --- | --- |
| Tropical | Porcupine Puffer | Catch | Inflates on the second pull, then floats through a brief round splash |
| Tropical | Flying Fish | Catch | Breaks the surface twice, opens oversized fins, then skips sideways along the wake |
| Tropical | Moon Jelly | Observe | A quiet school pulses in a lagoon after dusk. Track the outer ring from a safe buoy |
| Tropical | Green Sea Turtle | Observe | Surfaces near seagrass. Record it when it lifts its head, with no need to cast |
| Tropical | Eagle Ray | Catch | A broad spotted silhouette glides low with two distinct wing beats |
| Tropical | Crown Clam and Giant Pearl | Recover | Follow bubbles through a sheltered reef pocket, open a huge shell and lift an iridescent pearl into a cradle |
| Tropical | Coral Crown Eel | Catch | Branching fins seem like coral until the creature folds and slips sideways |
| Tropical | Glassfin Barracuda | Catch | Warn with a silver lateral streak, then a quick straight pull and narrow breach |
| Mangrove cove | Mudskipper | Catch | Ripples give way to a little shore hop, with a crab-like fin scramble |
| Mangrove cove | Archerfish | Catch | Spits a short arc near roots, leading attentive players to a shallow cast mark |
| Mangrove cove | Mangrove Snapper | Catch | Orange jaw flash and a quick escape toward cover |
| Mangrove cove | Saltwater Crocodile | Observe or tag | Eyes and a V-shaped wake appear at dusk. Maintain distance from a skiff or lookout, then record a clear sighting. The field-guide card labels it a reptile |
| Mangrove cove | Lantern Heron | Observe | Gathers at low tide, gives a distinctive call and leads players toward an overlooked pool |
| Mangrove cove | Rootback Croc | Expedition | Original mythic reptile with a driftwood ridge. Watch it clear the channel, take two photographs from safe markers and earn a carved bobber |
| Frozen | Arctic Char | Catch | Copper spots read as it flicks through a gap in the ice |
| Frozen | Ice Salmon | Catch | Springy rise and a clean streak of frost-like droplets |
| Frozen | Ice Lantern Squid | Catch | Opens a thin fan of soft blue bioluminescence on the way up |
| Frozen | Narwhal | Observe | Breath and an angled tusk trail mark an offshore route. Scan only after it surfaces |
| Frozen | Frost Whale | Expedition | Massive cracked ice plates. Follow two travelling spouts to a quiet observation rendezvous |
| Frozen | Aurora Skater | Catch | Long fins draw a curved ribbon that echoes the sky during an aurora |
| Frozen | Bellfin Sturgeon | Catch | Dull metallic plates and a resonant two-note cue after the hook |
| Deep Sea | Oarfish | Catch | A red crest and ribbon silhouette lift vertically before draping back toward water |
| Deep Sea | Abyss Angler | Catch | A small lure goes dark before the fish rolls head-first into the reveal |
| Deep Sea | Giant Angler | Expedition | A lantern the size of a skiff projects a false reflection. Read the true pulse, cast into two exposed light pockets and complete an angled recovery pull |
| Deep Sea | Vampire Squid | Catch | Shows a reversible mantle pose and a slowly fading glow |
| Deep Sea | Coelacanth | Catch | Broad lobed fins push in alternating pairs around a slow turn |
| Deep Sea | Gloom Lantern Nautilus | Catch | Spiral shell catches a narrow light band and releases a tiny jet during the reveal |
| Deep Sea | Graveyard Megalodon | Expedition | Prehistoric-inspired giant shark. Follow a wake through a fossil channel. Complete a cooperative tag run and earn a replica tooth, research entry and eligible cosmetic |
| Deep Sea | Void Kraken | Expedition | Branching arms, black-ink silhouette and a luminous mantle. Use the separate encounter specification |
| Volcano | Moray Eel | Catch | Emerges through a notch after a deliberate backward dip |
| Volcano | Magma Bass | Catch | Cooled basalt plates crack open for a warm fin pulse |
| Volcano | Blackglass Lobster | Recover or tag | A reflective claw taps the seafloor beneath a visible steam gap |
| Volcano | Inferno Shark | Catch | A rising steam V leads into a broad silhouette, clear even with sparks off |
| Volcano | Cinderback Manta | Catch | Wing edges glow just as it folds across a warm current |
| Volcano | Caldera Shellback | Expedition | An enormous plated turtle-like mythic creature pushes a slow wave toward a clearly marked viewing platform |
| Open sea | Mahi-mahi | Catch | Fast green-gold shimmer during a diagonal leap |
| Open sea | Swordfish | Catch | Long beak and flat lateral slice distinguish it from a shark |
| Open sea | Whale Shark | Observe | Slow patterned back and wide silhouette mark a passenger-friendly spotting route |
| Open sea | Sea Serpent | Expedition | Spine segments emerge one by one along a moving route. Observe three tell patterns from different headings |
| Open sea | Leviathan | Expedition | Towering crest and a travelling wake mark the shared fishing encounter |
| Storm routes | Stormglass Ray | Catch | A pulse travels beneath translucent wings. Read the expanded ring and sound cue during rain |
| Central island | Compass Koi | Catch | Four fins fan like needles and point toward the monument before its reveal |
| Central island | Moonveil Seahorse | Catch | A pin-shaped silhouette unfolds around a slow tail spiral |
| Central island | Crown of Tides | Recover | Exceptional pearl formed from several verified coastal discoveries. A display item and Journal entry resolve separately from fish weight and sale tables |

Model ordinary catches from the shared rig families, with a dedicated silhouette pass for each one. Design bespoke motion for the Crocodile, Giant Angler, Megalodon and Kraken. A **Giant Abyss Angler** from the size roll and the **Giant Angler expedition** need separate catalogue entries and cards. A **Giant Pearl** uses treasure size, lustre, locked value and appraisal result. Preserve distinct catch, animal sighting and treasure categories in inventory and the Journal, including their unique units and actions. Give every creature one reliable discovery clue and its own **first sight → tell → interaction → payoff** entry.

### Variants that are legible and worth collecting

| Axis | Starter behaviour | Later options and display |
| --- | --- | --- |
| Species | Determines normal shape, rig family, size range and primary habitat | New species get a unique silhouette or movement pitch and stable catalogue ID |
| Size | Preserve continuous weight and the top-5% Giant tag | Show a weight record, rod bend and splash size. Add sizes only if the Journal can clearly explain them |
| Mutation | Standard, Golden and Electric remain the starter roll | Frosted gives frozen rims, Ember leaves a thin ember wake, Bioluminescent adds slow pulses, Inkbound breaks into dark edge curls. Reserve Prism for a controlled later test |
| Form | Default form for the first build | Propose striped or spotted regional forms when body markings, fin geometry or movement justify a separate thumbnail |
| Condition | Weather, time, zone and event supplied by authoritative context | Specific examples include yellow-finned rain reef fish, an Aurora Skater, storm-only Stormglass forms and Brineveil from a weather window |
| Record | First discovery and personal best | Later unbroken records, clear new-condition stamps and a display pose chosen by the player |

Add one axis at a time and show combinations without multiplying the content catalogue. Each variant row specifies compatible species, eligibility, weight table, presentation preset, icon, colour-independent cue, value policy, permanence and whether it counts toward page completion. Keep permanent completion achievable when a seasonal or server event rotates out. Record the exact authoritative context used for a roll while a weather or event transition occurs. Allow a locked catch to be retained for trophies and prevent automatic sale of tagged research rewards or non-fish collectibles.

## 05. Rods, gear and equipment

Reuse `Assets/Rods/Fishing-Frontiers-Wooden-Rod.blend`, `Tools/build_rod_family.py`, `Vault/Assets/wooden-rod.md` and `Vault/Assets/rod-family.md`. Preserve documented grip, tip attachment, facing and scale. Use the family toolkit for grips, guides and reel engineering. Inspect held and gallery models side by side at gameplay distance before adding more visual detail.

| Tier | Recognisable form | Visual language |
| --- | --- | --- |
| Wooden | Straight wood blank, wrapped grip, brass guides and teal reel | Brief glint and a physical bend. Let later tiers contrast with the starter |
| Reef | Forked coral tip, leaf fins and shell reel | A few bubbles and a short water sweep |
| Tideglass | Stepped crystalline spine and glass lance | Crisp shards, light rings and a brief refraction shape |
| Astral | Crescent tip and wide halos | Readable circular orbit around a fixed focal point |
| Galaxy | Twin helical rails, portal rings and planet reel | Layered orbital motion and a star wake |
| Void | Rift spines, floating shards and horns around a singularity | Inward pull, distinct dark outline and a punctuated release |

Keep every tier’s primary motion or shape identifiable in silhouette. Differentiate strong effects through timing, density, motion direction and scale. Limit persistent emitters. Publish a data-driven `RodCatalog` interface, public inspect stats, server-owned ownership and equip decisions, and clear comparison cards. Later options include bait, lures, bobbers and cosmetics with explicit value and access rules. Document how they combine before launching them. Verify equip state across character lifecycle, line origin, wrong-owner requests and one resolved Tool per equipment entry. The Void model’s Studio upload and insertion are pending in the project handoff.

### Gear specialisation, baits and workshop projects

Keep gear choices understandable through real changes to fishing, travel or observation. Keep the first upgrade simple and introduce one loadout decision at a time. When a new item shares a function with an existing rod or skin, reuse its interface and add data for the new lens, line or cosmetic effect. Use an optional workbench after the second island. Specify preview stats, allowed slots, ownership condition, consumption and what happens on an interrupted cast.

| Unlock proposal | Choice and use | Cost and quality gate |
| --- | --- | --- |
| Tide Reading Bobber | Large readable rings for choppy surface conditions. An accessibility preset still gives a clear ring to players with any gear | Earn from the first voyage. Cosmetic/profile choice only |
| Reef Ribbon Lure | Modestly favours eligible shallow reef families and previews the exact weight change | Unlock through completed reef observations. Test the exclusive slot and weighted table with the Reef Rod |
| Brass Depth Sinker | Opens designated deep-bank cast points when equipped with compatible line | Blueprint from an old winch. Ingredient rewards and a coin fee are shown before committing |
| Lantern Lens | Adds a field-guide hint for a tagged bioluminescent species | Get it by restoring a chart annex item. Verify it gives a clue while preserving the location puzzle |
| Braced Reel Handle | Enables a clearer optional tension rhythm or quicker safe recovery for specific released encounters | Earn from a skiff course or fishing trial. Measure success rate before treating it as a power upgrade |
| Driftwood and Shell Finish | Change rod grip, trim or attachments with distinctive close-up materials | Use a museum token only if there is already a documented token system. A project completion unlock or coins is the preferred first implementation |
| Crew Signal Lantern | Changes colour, symbol and wake accents so a friend can spot a crew skiff | Make it an award for a completed cooperative route. Keep signals readable with colour-independent symbols |

Frame crafting as fixed recipes with exact costs and deterministic outputs. Existing coins remain the primary currency. Use a short list of physical rewards as recipe ingredients and include a recovery path for duplicate or undone projects. Give items a base ID and visible cosmetic or gear options. Reuse rod pivots and sockets. Author a three-beat inspection interaction **place on bench → point at the changed part → show the finished attachment**. A cancel closes the preview cleanly and leaves ownership as confirmed by the server. Test a depleted ingredient, two requests for the same recipe, preview while equipped, and loading a saved outfit before its assets stream in.

## 06. Region plan, navigation and map progression

Build the world around a tropical hub and neighbouring routes across a single navigable chart. Trial Tropical Paradise southwest of the central monument, Frozen Ocean to the north, Deep Sea to the east and Volcano Bay southeast. Move the layout during graybox testing if sightlines, streaming or sailing duration feel better. Draw the whole map, then build only the dock and first route for the early milestones.

| Region | Landmark from the water | Layout and activities | Route or recovery |
| --- | --- | --- | --- |
| Tropical Paradise | Stepped palms, sail roofs and a lighthouse or mast | Spawn → buyer and rod rack → teaching dock → quiet cove → reef edge. Put optional exploration to one side of this main line | Safe beach and staffed pier. Mark the first buoy from the dock |
| Frozen Ocean | Blue ice arches and a warm lantern pier | Sheltered channel, ridge overlook, crevasse fishing pocket and whale sighting route | Light graduation through the channel and multiple docking bays |
| Deep Sea | Ruin spires and one steady guide light | Outer ring of safe water, bioluminescent shallows, descending ruin silhouettes and an outer Kraken arena | Constant exit beacon, safe staging buoy and readable gaps in fog |
| Volcano Bay | Split volcanic peak, ember plume and dark basalt arches | Outer current, black-sand landing, steam inlets and a hot-water fishing pocket | Clear separation between navigable channels and steam hazard cues |
| Central island | Ringed monument, initially a distant silhouette | Journal-linked mystery, chart room, shortcuts and trophy gathering space if the design benefits | First arrival is an expedition. Keep a persistent return anchor after discovery |

For every region, deliver a top-down graybox with travel times, approaches, docking and escape points, route status, map icon hierarchy, encounter volume, environmental hazards, streaming seams and line of sight from the preceding stop. Use landmarks, colour, light and shaped rock together. Keep the route readable if fog or mobile settings hide fine details. Create a small modular kit with a shared snap scale, pivots and contact points. Use Terrain where swim/buoyancy needs it and test low-cost horizon impostors and water against the actual streaming plan. Dry regions should stay cast-invalid even when they have shiny materials.

Trial a **meaningful sight or optional stop every 30–90 seconds of sailing**, from the LihFolk naval playbook. Keep the first buoy visible and closer. A meaningful stop can be a glowing school, salvage, a chart marker, a creature silhouette or a safe alternate landing. Revisit that cadence after a full round trip on the starter skiff. Introduce discovered fast travel after players learn the route. Set map bounds with a believable physical or atmospheric boundary and a clear return prompt.

### Side routes and landmark micro-adventures

Give every finished island a public pier, a short safe loop, a scenic detour and an advanced route that uses something the player already learned. Prototype each as a graybox with a visible entry and exit. Store a stable `RouteId`, travel mode, allowed weather, return anchor, chapter, minimum discovery conditions and expected active time. Use rooflines, lanterns, coast shapes and buoy codes to mark options. Recognise discoveries by interacting with a landmark or reaching a verified viewpoint, with a way to complete each route even when its rare fish is absent.

| Stop | How to find it | Activity and reward proposal |
| --- | --- | --- |
| Fernwake Creek | Follow a shallow green channel behind the Tropical harbour. A bent bridge and reed bird silhouettes mark the entrance | Learn small-water spotting, survey Archerfish and add a reed-pattern bobber pattern |
| Bellrock Shelf | Line up two stone arches from the sheltered reef. The nearest bell buoys ring in sequence | Fish a sheltered pocket or chart the arches from three marker angles to open an optional route back |
| Glass Grotto | Look for a blue reflected band at the base of a cliff. Use a footpath around the high-water entrance | Match the rhythm of three shell pulses to find a Glass Octopus observation spot. Offer visual rhythm and text cues |
| Lantern Ice Walk | Take the lit footbridge above Frozen Ocean’s waterline. Exposed painted stakes show the safe edge | Watch a glass-sealed fish school, fill a Frosted variant hint and recover a lantern lens recipe |
| Twin Kettle Inlet | Approach Volcano Bay by its paired steam plumes and stop at the outer stone steps | Time a safe sheltered fishing window or take the overlook path to earn a volcanic material swatch |
| Silt Cathedral | Get a chart entry after the default Deep Sea route, then follow three permanent pillars along the outer trench | Record a rare Cathedral Ray profile and recover a mosaic fragment. Telemetry separately tracks route attempts and sightings |
| Ninebell Wreck | Listen for single bell knocks and check the chart’s shallow current arrows | Collect a small salvage set or recover a broken route board. Keep safe surface markers if salvage uses underwater scenery |
| Compass Stair | Follow the central monument’s shadow direction after uncovering its earlier chart clue | Complete a small orientation puzzle, unlock a return pier and pick the next frontier clue |
| Driftorchard | Find a drifting cluster of floating trees along a safe open-water waypoint | Observe a Sunback Sawfish in the outer lanes and recover a tiny decorative planter for the home dock |
| Mirror Tide Flats | Visit the beach during low water, with a clear land path in all conditions | Watch the Iris Shrimp move through shallow reflections and add a tide-pool exhibit piece |

Place two or three small things to observe between long-distance landmarks and make the most useful cues readable at reduced effects. Give each extra specimen its own motion note. The Glass Octopus ripples translucent arm tips before reflecting its surroundings, the Cathedral Ray crosses a beam in a slow folded-wing arc, the Sunback Sawfish makes a steady spotted surface pass, and the Iris Shrimp darts sideways in short pulses around a shell edge. Show a stubbed low-detail preview in the Journal during design. Add expensive rigs only when a player route, discovery cue and fallback already work.

Plan small return trips: teach the destination silhouette on arrival, find at least one return anchor by looking back, then give a separate route across the same region when a new capability or landmark is discovered. Tie fast travel to an actual completed arrival. Compare with the LihFolk naval playbook’s natural navigation landmarks and use the existing skiff and discovery systems.

## 07. Boats, swimming and ocean traversal

Use `BoatService` and a client boat controller with a documented ownership model. Make the starter skiff simple to steer, stop, dock and recover. Use an arcade handling model as the first prototype. Anchor readable physics to a consistent navigable surface and put wave rocking, spray and wakes in presentation. Tune acceleration, steering at different speeds, reverse, exit placement, camera and prompts at low and high latency. Define what guests can do while onboard and how seats, ownership and despawn behave.

Resolve driver, speed, spawning, travel eligibility and safe recovery on the server. Use reliable requests for consequential actions. Plan compact presentation state for remote boats. Decide whether boat fishing is allowed while stationary or drifting, how cast distances work from the deck and where the bobber travels relative to waves. Test capsizing or invalid positions, respawn, owner disconnect, harbour obstruction and two boats approaching the same pier. Teach swimming recovery with an obvious safe shore or return option. Keep early voyages recoverable so exploration feels inviting.

### Crew roles and boat choices

Keep the starter skiff viable for all early routes. Offer earned hulls with different storage, turn radius, crew positions and sightseeing access. Keep paint and signal cosmetics independent of traversal rules. Introduce another hull only after the shared vessel lifecycle, seats, prompts, docking and owner disconnect are covered. Give each hull one positional advantage, one constraint and one safe bailout option.

| Crew action | Player interaction | Verified state or behaviour |
| --- | --- | --- |
| Helm | Hold a marked line outside danger, bring the skiff to the lit pier and give departure pings | `BoatService` tracks driver and route crossing, with safe fallback for a disconnected driver |
| Scout | Use a spyglass or a high-contrast spotting window to confirm a wake, buoy or wildlife tell | Register an observed clue from a valid zone and event phase. Share a short waypoint with crew as an optional convenience |
| Angler | Hook at timed pockets or hold an anchor point during an encounter | Reuse `FishingService` confirmed results and assign contribution with the encounter’s eligibility rules |
| Navigator | Choose between two marked routes, place a coarse pin and flag a safe turn | Route and marker are presentation until a verified visit qualifies the account for progress. Limit pin spam |
| Researcher | Use the expedition’s observation or tag interaction at a marked spot | Verify participant, range, phase and target. Resolve each personal milestone once |
| Photographer | Frame a crew-visible, pre-authored scenic view or compose a local snapshot | Offer an optional memento. Any Journal discovery is backed by the same server observation record |

Allow one player to cover several roles and publish whether an event is designed for solo or group play. If solo is supported, shorten the number of simultaneous tasks and open a fair time window. Help different gear tiers contribute through scouting and tagging. Persist results per account and show exactly what counted on the results card. Test crew changes mid-voyage, disagreement about waypoints, player return after disconnect and boats arriving at full docks in the same time window.

## 08. Sky, atmosphere, weather and day/night

Reuse `src/Lighting/LightingRecipes.luau`, `src/Lighting/LightingController.client.luau` and `src/Lighting/GradeStack.luau`. Verify their current Studio wiring. Preserve the existing `Workspace.LightingMood`, player `LightingOverride` and `ReducedEffects` inputs where applicable. Extend the single client owner with a deterministic priority for region base, time of day and weather. Feed temporary encounter or catch grading through the existing grade stack when it fits. Server publishes only world facts that affect gameplay, such as weather ID, zone and applicable time window. Avoid competing scripts writing shared Lighting properties.

| Recipe or mood | Sky and horizon | Water and readability |
| --- | --- | --- |
| Tropical daylight | Warm high sun, turquoise distance, layered cotton clouds and clean pale horizon | Mint edge foam and a darker fishing band so the bobber reads |
| Golden hour | Warm peach west sky fading to dusty lavender, longer light and a clear lighthouse silhouette | Amber streaks alongside a dark enough bite cue |
| Readable night | Cobalt sky, cool ambient and crisp warm harbour lights | Keep characters, foam, bobber and exit marks bright enough at low graphics |
| Frozen Ocean and optional aurora | Pale blue desaturated air, soft cloud layer, narrow teal aurora accent after dusk | Dark leads through pale ice. Retain lantern contrast |
| Deep Sea | Indigo distance, dark silhouettes and a thin guide-light horizon | Cyan and violet light used for habitat and cues. Separate event warnings by shape and timing |
| Volcano Bay | Soot-lavender cloud bank, orange edge light and darker basalt foreground | Bright foam or contour cues in safe channels and legible steam warnings |
| Void Frontier | Dim violet atmosphere, sparse stars and a distinct warped horizon feature | Clearly lit paths and telegraphs even when singularity VFX darkens the mood |
| Storm passage | Low slate clouds, a windward rain curtain and a visible safe route | Moving foam and distant thunder. Reduced flashes keeps navigation cues intact |

For each recipe, deliver a colour/value swatch, Lighting and Atmosphere settings, bloom/grade limits, cloud layering and motion, skybox source and seam checks, horizon visibility, water settings, audio snapshot and reduced-effects behaviour. Build the scene so its identity survives weak shadows and low particles. Provide a no-flash storm presentation. Use data-driven transitions with buffering around boundaries and cleanup on teleport or respawn. Snapshot and restore Edit previews. Validate ray or skybox seams from above and the deck, noon/dusk/night screenshots, contrast in grayscale, full settings on desktop, low settings on mobile and rapid region switches. Weather effects can change fishing eligibility only when communicated clearly and resolved server-side.

### Forecasts, event windows and gameplay effects

Use the existing lighting recipe stack for presentation. A proposed server-owned weather schedule publishes weather ID, region, seed or schedule version, start/end time and any eligible table or event ID. Decide on one authoritative eligibility snapshot and document it. Prototype locking eligibility at accepted cast time with a bounded finish window after weather ends. Let players see from the forecast and cast status whether the current cast qualifies. Test this against fast re-entry, boat movement, expired deadlines and deactivated zones.

| Weather or world condition | Arrival, peak and clearing | Gameplay opportunity and recovery |
| --- | --- | --- |
| Passing rain | Cloud edge, sparse drops and moving bands of ripples, then brief sunlight | Harbour introduction to forecast cues. A covered buyer stall stays active and ordinary fishing works throughout |
| Mangrove low water and fog | Mist slides between roots and cool eye silhouettes appear. Known buoy lights remain firm | Easier observation from a lookout, Rootback Croc route clue and a sheltered exit. Mark any shallows a boat cannot enter |
| Spring Tide | Foam line advances, shell silhouettes become visible as the tide recedes | Opens a Giant Pearl search window with tide-pool markers and safe viewing routes. Keep physics and visuals in sync near walkable shore edges |
| Aurora Watch | Slow coloured ribbons, stars and ice-harbour bells | Aurora Skater fishing and a Frost Whale route. Include an icon, time range and weaker low-graphics ribbons |
| Sparkstorm | Distinct forecast symbol, distant thunder and dark sheet clouds | Stormglass Ray pockets under steady markers. Let players choose a sheltered channel or wait safely. Use reduced-flash alternatives |
| Abyssal Bloom | Gradual darkening and soft bioluminescent trails toward ruins | Giant Angler route or bait clue. A single unambiguous guide beacon remains visible. Keep full lighting quality optional |
| Volcanic Steam Warning | A visible widening steam ribbon precedes the active tide vent | A safe outer fishing ring and Ember discovery alternatives. Show stable boundary shapes, predictable intervals and escape markers |
| Clearing or fog lift | Raised contrast and a small transition toward the clear recipe | Show rare landmarks and close the forecast task. End weather-specific audio and timers cleanly |

Offer a **current conditions** card, **coming next** estimate, **where to go** waypoint toggle and **what might change** hints. Show essential cues using motion, shape and text alongside colour. Use a short list of meaningful weather states per finished biome and keep different regions’ schedules readable. Define precedence when a rare encounter overlays ambient weather. Cap simultaneous event effects. Preserve familiar ambient and day/night options for players who want a calm session. Use global weather only when a shared condition benefits navigation or gameplay and view local island transitions through the same renderer. Prototype one rain transition first, then one condition-based catch and Giant Pearl tide window. Validate forecast accuracy, late joins, rapid travel, expiry, stranded boats, low quality, no-flash settings and cooldown behaviour.

## 09. Water, environmental art and effects

Give water layers a purpose. The physical or cast surface answers where players can swim and cast. A visual layer handles shoreline gradient, ripples and foam. Boat wakes, rain rings, event trails, bobber splashes and giant breaches enter through shared effect presets and have local distance cutoffs. Try one low-cost visual water layer or Terrain water first. Test a swap or shoreline overlay using device measurements before committing. Keep hidden shore seams, no visible map edges and consistent splash origin during changing tide visuals.

Create modular docks, gates, ramps, buoys, reef arches, ice floes, basalt formations, market stalls, ruins and shore vegetation with consistent scale, snap points and meaningful silhouettes. Prioritise silhouettes along the main camera route. Use terrain layering and prop gradients to lead the eye. Reserve bright gameplay interaction colours for prompts, buoys and water indicators. Validate collisions and places players can get stuck, cast through or climb. Test distant Landmarks with streaming and nearby prop gaps on a mobile-sized viewport.

## 10. Animation and rigging

Separate authored Roblox avatar clips, rod/tool motion, fish locomotion and encounter cinematics. Build animation sets with semantic names and expected rig support. Establish reference pose, grip space, root scale, loop pose, source path and export owner. Keep markers as presentation cues. Author server timing in encounter data and verify marker alignment so animation speed, missing assets or frame drops cannot change rewards or hazards.

| Set | Clips and signals | Direction |
| --- | --- | --- |
| Player and rod | Equip, hold, aim, cast, bite reaction, hook, reel, lift, miss, cancel, recover | Short readable anticipation, visible rod-tip loading, release, follow-through. Blend while moving and cancel cleanly |
| Line and bobber | Arc, water contact, float, nibble, bite dip, tension, reel-in and break/retract | Match line to tip and bobber. Use `LineRelease`, `WaterContact`, `HookSnap` and `LiftPeak` or the project’s existing names |
| Ordinary fish | Swim idle, turn dart, hit surface, breach, land pose and settle | Reuse family rig clips and change tail timing, path and posture per species |
| Large fantasy fish | Approach tell, reveal pose, weighted breach, recoil, settle and escape | Convey mass with compressed anticipation, overlap, impact and follow-through. Animate the movement at intended speed |
| Kraken | Mantle idle, arm rise, arm warning, sweep, ink cue, exposed core and retreat | Offset tentacles, preserve readable gaps and give each warning a distinctive motion sequence |
| Leviathan | Distant wake, rally crest, shared pulls, stagger, giant breach, depart | Keep the boat horizon and warning silhouettes readable. Stage the big reveal after contribution resolves |

Check arm reach and rod alignment across supported avatar scales, hand swaps, equip versus idle priority, water surface matching, root orientation, clip permissions, marker and duration fallbacks, device rendering and cleanup after rapid recasts. Use tools such as pose sheets and a Studio rehearsal scene. Keep preview tracks, thumbnails and published asset IDs tied to the canonical source. Use the deliverable checklist from **Animating Creatures and Monsters** to review root travel, weight, warnings and family rigs.

### Animation production inventory

Author these as reusable clip sets and data-driven variations. List the required editable file, rig, animation layer, priority, trigger, start phase, loop or one-shot, marker list, interruption and fallback for each. Name canonical markers before producing exports. A project marker such as existing `LineRelease` takes precedence over a new synonym. Use the missing-asset fallback paths to validate input and state independently of imports.

| Set | Clips and states to plan | Pose or rhythm direction |
| --- | --- | --- |
| Rod handling | Draw, equip settle, readied hold, relaxed idle, aim correction, low-bank cast, standard cast, overhead cast, line feed, reel loop, hard pull, slack recover, high lift, quick stow | Put a crisp silhouette in the first pose, compress the rod bend during anticipation, let the tip rebound once, blend into the ready pose |
| Line and bobber | Airborne arc, entry splash, float loop, nibble wiggle, sharp bite dip, drift, tension, slack sag, jump correction and retract | Keep endpoints attached to the moving tip and bobber anchor. Draw the strongest ring exactly at the readable bite |
| Player fishing reactions | Lean in, hand recoil, hook snap, brace, strain release, small catch, rare catch, Giant catch, miss, line slip, cancel, walk reset and handoff | Put the motion in arms and upper body when compatible with locomotion. Keep the mouth of the fish and loaded line out of the avatar face |
| Fish family motion | Startle, left and right turns, slow swim, dart, circle, short breach, long breach, underside reveal, hover, struggle, exhibit loop, release and water re-entry | Vary tail frequency, tilt and hold length by family. Use one legible signature beat per species |
| Great creatures | Giant Angler lure charge and lure collapse, Megalodon dorsal pass and bank, Kraken arm coil and ink exhale, Leviathan crest and wake, Crocodile blink, eye rise, jaw-close, tail sweep and dive | Author shared rig loops and creature-specific tells. Build mass through pauses, accelerating travel and gradual settle |
| NPCs and economy | Wave, beckon, inspect, weigh, chalk price, stamp receipt, bag handoff, count coins, rod-rack reach, reel test, wrap purchase, appraisal loupe, quest handoff, point to beacon | One readable prop action per step. Let the menu update on confirmation even when the NPC is out of view |
| Boats and ports | Board, sit, stand, push off, rudder turn, boat wake, dock rope settle, dismount, mooring loop and recovery | Keep visual sway gentle. Let local input and server seat state transition without waiting for a cinematic |
| Ambient world | Buoy float, tied rope sway, pennants in weather, rain rings, lightning silhouette, shop sign swing, drifting clouds, frosted branches, breaking ice, gull glide and creature schooling | Budget motion by distance. Push atmosphere through a few larger shapes and weighted motion |
| Interface and rewards | Action change, bite prompt, lost-catch cue, catch-card arrival, variant reveal, new entry, journal stamp, first purchase, sale count-up, trophy placement and event countdown | All animations can resolve to an immediate static state. Count-up displays an already confirmed price or total |

### Storyboards and animation markers

Use the clock below as a **playtest proposal**. Measure a cast, first catch, recast and sale under low graphics and reduced motion before lengthening any sequence. Test cancelling on each marker, a delayed confirmation, two players animating at different network delays and a replacement of the current tool while the action is in flight.

| Moment | Pose and timing | Marker owned by presentation | Fallback |
| --- | --- | --- | --- |
| Start cast | 0.00–0.16 s anticipation, rod tip pulled back. 0.16–0.28 s release with a clean arc | `LineRelease`, optional `WaterContact` for the authored preview | Present from the accepted cast position and computed arc timing if the clip is missing |
| Read bite | Dip over roughly 0.15 s, high-contrast ring then pointer. Keep the hook window from server timing | `BiteDip`, `BiteCue` | Use a static icon and distinct tick with a progressing deadline |
| Land common fish | Brief snap, fish breach and card. Trial a complete 0.8–1.2 s local presentation | `HookSnap`, `LiftPeak`, `RevealHold` | Immediate static card after server confirmation, no input lock from the effect |
| Land rare or Giant | Deeper bend, long tail arc and splash that follows the fish. Trial 1.6–2.4 s on a first discovery | `SplashBurst`, `LiftPeak`, `CardReady` | Quick reveal remains available. Repeated catches use the compact version |
| Appraise Giant Pearl | Wide shell silhouette, eyes follow a slow hinge, pearl clears the shell and settles in a cradle | `ShellOpen`, `PearlReveal`, `PearlSettle` | Use a static pearl card and a soft chime. Treasure is credited by the server |
| Giant Angler | Slow luminous metronome while hidden. A half-turn shows the body before the lure separates from background reflections | `LurePulse`, `BreachTell`, `ExposedLantern` | Event phase icon and live timing remain legible with lights or shake off |
| Megalodon | Dorsal silhouette, a displaced wake, gradual roll into profile, moment of stillness and a controlled tail-driven departure | `FinRise`, `WakePeak`, `TagWindowCue`, `Depart` | Play a silhouette pass and static directional lane outside the hazard area |
| Saltwater Crocodile | Two eye highlights, slow head rise, tail push turning the wake, then a smooth glide beneath the roots | `EyesSurface`, `TagCue`, `Submerge` | Observation card and directional icon remain available with low water effects |
| Sell or buy | Buyer weighs the catch or supplier reaches for the rod as the confirmed receipt appears | `ScaleSettle` or `RodHandoff` | Update rate, receipt, inventory and optional quick equip from confirmation alone |

For multiplayer critters and large creatures, expose compact current state using phase ID and server start time so an entering client can render the correct moment. Specify which cosmetic marker connections are scoped to an instance and how they are disconnected. Check replay from the first and last pose, interrupted tracks, animation ownership, server test data, blended avatar movement, animation IDs under the correct Roblox creator and witness cues for nearby players. Store one animation manifest with explicit common, rare and low-effects render paths. Use [Roblox animation events](https://create.roblox.com/docs/animation/events) and confirm actual marker positions in Studio.

## 11. Catch presentation, camera and VFX

`CatchPresenter` consumes `CatchConfirmed` and deduplicates by catch ID. Compose independent channels **rarity controls reveal intensity, size controls bend/scale and mutation controls material and movement accents**. Upgrade Common → Rare → Legendary through a distinct reveal shape and audio phrase. Use a tightly timed camera nudge only when enabled, and never cover the hook cue. Example **Giant Electric Golden Koi** uses the Rare reveal, a heavier bend and splash, and restrained arcs wrapping the fish. Let the name, weight and tags remain clear in a bright image.

| Moment | Low-cost cue | Enhanced layer |
| --- | --- | --- |
| Cast and float | Line, one small circle and bobber idle | Arc glint, brief droplets and light wake |
| Bite and hook | Strong bobber dip, icon and timed audio | Compact ring expansion, quick reel snap and tension pulse |
| Common land | Fish arc, splash, name and weight | Short pose hold and card reveal |
| Rare or Legendary land | Distinct silhouette, banner and audio accent | Larger breach, shaped arc and controlled grading |
| Event payout | Results, contribution status and journal note | Shared plume, creature farewell and one optional hero shot |

Send observers basic cues in range. Keep the strongest grading and camera for players who opt in. Use per-player intensity, budgets, pooling when profiling warrants it, culling and ownership-aware cleanup. Do not layer numerous long-lived particles on an equipped rod. Test overlapping catches and encounter effects, camera opt-out, interrupted playback, streaming and UI layering while moving. Make the first catch pop by timing and sound before increasing particle count.

## 12. Sound, music and haptics

Define audio groups for ambience, music, fishing actions, UI, encounters and accessibility cues. Give each biome a recognisable loop and use distance fades. Pilot tropical surf, loose dock ropes and gulls, frozen creaks and distant whale breath, Deep Sea buoy metal and filtered current, and volcanic hiss and low rumble. Use original or properly licensed audio with editable sources and credited licences. Record IDs and provider permissions before using imported assets.

Give bobber dip, hook, miss, reel tension, land, journal discovery, sale and purchase distinct short phrases. Duck music gently for bite and important warnings. Test mono and quiet playback. Match sound to markers and keep haptics optional where supported. Build equivalent visual cues for all audio-dependent actions. Make encounter warnings directional and distinct from the ambience. Establish caps for repeated reel clicks and stacked splash sounds. Verify that a storm, busy dock and legendary catch can all be understood at once.

## 13. Inventory, selling, economy and progression

`ProfileService` owns saved catches, journal, coins, rods and preferences. `ShopService` validates lock, single sale, Sell Unlocked, purchase and equip transactions. Give inventory cards stable sort, rarity and species filters, favourite lock, empty and full states, and a clear worth preview. Use server-confirmed sale totals and ID lists. Keep journal entries after selling and record the first discovery, observed variants and best size. Make trophy display a separate later feature with stable catch references and a defined behaviour when a trophy is sold or retired.

Start with the established 100 coins and 180-coin Reef Rod. Give every purchase a spelled-out effect and compare the buy screen against the actual server rule. Build a simple spreadsheet or script model for expected earnings by region, route time, upgrade return, rare income spikes and sinks. Balance for ordinary catches, collection goals, casual sessions and active expeditions. Later sinks can include cosmetic docks, boat looks and journal display frames. Propose catch capacity and overflow handling before implementation so a full bag never creates ambiguous rewards. Defer trading, rebirths and paid modifiers. If monetisation enters scope, start with straightforward cosmetic options and verify current Roblox policy and purchase APIs before designing anything with paid randomness.

### Meet the rod seller, the fish buyer and the appraiser

Give these services distinct NPC silhouettes and layouts in the same walkable harbour. The names below are proposals. Keep the key instructions in signage, interaction labels and the quest tracker. Use short NPC lines inspired by LihFolk’s **Writing Dialogue for Roblox Players**. Put lore and optional explanations behind a follow-up interaction.

| NPC proposal | Location and first line | What the player can do |
| --- | --- | --- |
| Mara, Rodwright | Open-sided workshop facing the dock. “Bring me a catch and I’ll show you what this reel can do.” | Inspect a physical rod rack, compare against equipped stats, see price and requirement, test approved previews, buy, optionally equip and revisit owned models |
| Finn, Fish Buyer | Visible beside a weighing counter. “Keep the good ones. I’ll weigh what you want to sell.” | Price individual fish, select a batch, Sell Unlocked, preview proceeds, see locks and protected quest catches, read a receipt |
| Iona, Pearl Appraiser | Beside a tide-pool museum stall after discovery. “That shine belongs in a display. Let me take a look.” | Appraise treasure, present the confirmed record, offer a deliberate sell-or-display decision and record the Journal discovery |
| Neri, Harbour Guide | On a line of sight from spawn to the dock. “Try the sheltered water by that blue buoy.” | Teach first cast and landing, show the buyer and rod shop, and unlock the first route |
| Mira, Tidewatcher | Pier lighthouse and chart wall. “A bank of pale fog is moving into the mangroves.” | Check forecast, habitats, estimated time window, routes and warnings. Pin a chart target |
| Oren, Boatwright | Ferry ladder opposite the starter boat. “Bring her back to a lit pier. We’ll handle the rest.” | Trial and recover a skiff, inspect cosmetic options and flag a return buoy |

**Rodwright flow.** Walk to a physical workshop rack, browse by available and owned, place the selected rod against a neutral backdrop, compare only attributes with gameplay effects, show the exact Reef bonus, explain eligibility, submit purchase, update the balance and collection, then offer equip and a dock practice cue. A locked rod gives an actionable route or quest requirement, such as “record two Frozen Ocean specimens.” Use coins as the starter purchase and preserve the 180-coin Reef price. Suggest Tideglass at the post-Frozen milestone, Astral after observational chart progress, Galaxy after offshore co-op and Void after the Kraken expedition as proposals. Model all prices and effects before approval. Include owned, available, short-of-coins, missing prerequisite, pending, failed and purchased states. Preview gear through a disposable stand, camera and mannequin while retaining live character and equip state.

**Fish buyer flow.** Read the inventory, choose one fish or a selection, review species, weight, mutation and grand total, then confirm. Sell Unlocked displays count and totals, with ineligible IDs excluded and a clear reason. Server resolves IDs, ownership, sale eligibility, current lock state and amounts; check the supplied quote against server state before committing, refresh a changed selection and return a receipt with affected IDs, coins and current balance. Define empty bag, all locked, stale quote, already sold, profile unavailable, interruption and retry. Let the player mark favourites from catch cards and inventory. Save the first discovery before sale and keep records after sale. Prices shown in the preview must equal the committed receipt for an unchanged selection. No placeholder reward from an NPC animation.

**Pearl appraisal.** Giant Pearl enters a different treasure category with size, lustre, source route and locked result. The appraiser provides a confirmed record, a reason for valuation and a choice to sell, collect, display or dedicate a qualifying object to the museum, depending on the project design. Preserve the discovery even after sale. Treat multiple touches on a shell, appraiser and receipt as the same transaction. Set any appraisal difference between preview and confirmed value in the rules before playtesting and communicate it clearly. Protect museum and quest rewards from batch fish sales.

Use player-facing confirmation followed by optional NPC animation. Keep all services usable if an animation asset is missing or the player closes the screen. Test sale concurrently with a lock, purchasing while another action spends coins, fast-taps or reconnects, precise price rounding, double rewards, and a first-time player finding both services without a menu tour.

## 14. Journal, island quests, trophies and social goals

Use the journal as a map of things players have seen, hints toward discoveries and a record of achievements. Give each fish a silhouette placeholder, clues, recorded size range, variants, encounter notes and a compact animation preview if assets permit it. Show event entries as sightings and participation results. Keep rare folklore discoverable through journal clues, NPC dialogue and environmental storytelling. Record discovered fish at award time and retain those entries through sale.

Structure quests as small data records with stable ID, prerequisites, objective, reward, progress, reset policy and UI copy. Example the harbour keeper asks the player to try sheltered water and return with a new discovery. Later, the lantern keeper points toward a silhouette under the ice. Earn the central island clue by collecting distinct sightings. Consider co-op departures, inspectable catches, one selected dock trophy and optional assisted spotting. Test empty journal, first unlock, rejoin, localisation, duplicate reward requests and a player joining a friend's session with a different progression state.

### Quest chains and progression beyond the starter dock

Build authored quests that demonstrate a system through one or two interesting actions. Offer personal collection contracts, short buoy assignments and multi-step expeditions at the correct milestone. Active quest details should state the location, objective, what happens on turning it in and any valid substitutes. Keep all quest chains resumable, reward once, preserve entries after sale and provide a way out of inventory or weather bottlenecks.

| Quest proposal | Objective and meaningful action | Payoff and next path |
| --- | --- | --- |
| First Cast at Blue Buoy | Equip Wooden Rod, walk to the practice spot and land the first fish | New Journal page and buyer marker. Show a retry on miss |
| Weigh In | Approve a single sale preview at Finn’s counter and read the receipt | Opens Mara’s Reef compare and creates a clear savings objective |
| Keep One Good Fish | Lock any catch as a favourite, then preview selling eligible fish | Teaches trade-offs between saving and collecting. Preserve the locked fish |
| Rigs and Ripples | Compare the Reef Rod, fund it through normal fishing, purchase and test it at the dock | First upgrade plus a clear description of the changed species weights |
| A Light on the Water | Take a skiff to the first buoy, catch or observe a marked discovery, then return to a lit pier | Opens the chart and return waypoint. Can complete with friends |
| Guest at the Roots | Read a low-tide clue and safely record the saltwater crocodile from the lookout or skiff | Reptile entry, mangrove waypoint and optional Rootback Croc follow-up |
| Pearl in the Pocket | Notice spring-tide bubbles, visit the crown clam and obtain a Giant Pearl | Appraisal service unlock and an informed choice to display, sell or dedicate |
| Echoes on Ice | Record a Frozen pier species, search a cold-light waypoint and watch the Frost Whale | Northern chart progress and a cue about auroras |
| Lantern Below | Read the current forecast, follow a light trail and observe the Giant Angler’s first pulse | Deep Sea expedition invitation and optional appraiser clue |
| Tooth of the Current | Follow a prehistoric wake, verify two route marks and complete the Megalodon tag encounter | Replica tooth and co-op field guide record |
| Ink on the Chart | Record a safe buoy, share timed Kraken contributions and return to tell the guide | Expedition record, trophy milestone and central monument clue |
| Field Guide Curator | Fill a set of ordinary fish, wildlife observations and treasure discoveries across completed regions | A curated trophy wall, earned cosmetic and next-region hints |

Add a short dialogue sketch for accepting and completing each, with the key instruction repeated in the UI. A reward claim uses stable quest and step IDs, prerequisite and inventory checks, recorded event/observation outcomes and an idempotency key. Journal adjudication reads verified catch and sighting records. Define what carries between sessions and whether party members earn independent credit. Provide rotating contracts as optional goals for completed regions and replace unavailable condition-dependent objectives with clear alternatives. Keep main progression permanent and avoid loss of existing progress when expanding an island.

Plan a diagram of the early path **first catch → first sale → Reef upgrade → first voyage**, with side branches for favourite locks, wildlife and pearls after they become available. Measure where first-time players stall, which steps they can complete out of order and how easy it is to return to the uncompleted objective.

### The harbour museum, aquarium and personal dock

Put the museum a short walk from the buyer. Reserve the first display for an ordinary reef fish and save the largest display for a later trophy. Let players view an existing Journal entry, choose a live-style display model or record plate, see what a donation or display does, then explicitly confirm. Separate the player's collection history from their physical catch inventory, and define temporary display, permanent donation and sale as distinct transactions. Observation entries such as the saltwater crocodile use a photo plate or replica. A Giant Pearl can sit in a spotlighted cradle with its appraisal record.

| Wing or space | Collection goal | Player-visible reward |
| --- | --- | --- |
| Reef Window | Record three distinct Tropical fish and donate or display one eligible catch | First animated tank with a hide-and-return loop, the region's printed clue and a new optional reef outing |
| Mangrove Footbridge Exhibit | Log an Archerfish, a mangrove catch and a crocodile observation | Diorama motion, a helpful fog-route clue and a crocodile wake card |
| Pearl Cabinet | Display or dedicate an eligible pearl and add two observations about where shells appear | Cabinet spotlight, appraisal story and a follow-up tide waypoint |
| Frozen Gallery | Show one cold-water catch or variant and an independent wildlife observation | Animated frost on the display glass, Narwhal or Frost Whale route hint and an ice-edge lamp |
| Dark Water Wing | Record ordinary deep-water species before showing a verified Giant Angler or Megalodon item | Lure-light sequence, a distinctive wall silhouette and a recorded expedition replay card |
| Personal Dock | Place up to four unlocked items in the first dock prototype | Place a nameplate, skiff flag, tackle chest, mounted catch or pearl stand, then choose whether visitors can inspect them |

A museum visitor should understand which specimen is on display, where its player found it and what its unique feature is. Provide a compact display with species, size, variant and discovery clue. Use stable slot and object IDs and server ownership. Design an atomic display reservation so an item cannot be sold and displayed during the same transaction. Provide an undo path for temporary displays and a clear confirmation for permanent donations. Share only intentionally public collection or dock fields. Ship the initial placement grid or sockets with preview, rotate, confirm, undo and restore defaults. Prefer a few meaningful sockets over an unrestricted placement system until usage justifies it.

Display motion should use authored loops or rigs that sleep at distance, reduce the number of simultaneous moving animals on phones and restore on stream-in. For a donation, prototype a short sequence **record plate slides in → lights turn on → fish enters from cover**. Keep the same museum entry available to a player whose camera motion effects are disabled. Test two visitors, a missing model/texture, a donated duplicated species, revocation of display visibility and a safe return to the harbour.

### Mastery, records and optional social rituals

Give players separate ways to be proud of an ordinary catch and an expedition. Use individual weight records, species-page progress, wildlife observations, a chosen trophy, authored titles and completed route times. Tie each earned reward to a visible permanent record. If competitive boards enter the roadmap, test a small opt-in **dock records board** and separate comparable divisions by ruleset. Server-verified outcomes, clear tie-breaks and an unranked personal view matter more than the number of boards. Use fair comparable scoring for a dock derby. Separate cosmetic wins from permanent economic power.

Give the harbour two social rituals to prototype early. A **catch show-and-tell** uses the existing trophy interaction to display one chosen catch with all essential tags. A **crew sendoff** briefly waves a signal flag from the pilot seat as a group leaves a pier. Preserve quick escape and reduced effects. Add post-event scrapbook cards that use authored safe text and confirmed factual fields such as route, creature and contribution. Give a player a simple way to clear a local photo or make a dock invite private. Keep every first-session quest available solo.

## 15. Dynamic sightings and timed events

Design `OceanEventService` and data-driven `EventCatalog` around **announce → discover → active → resolve → cleanup → cooldown**. Own event identity, zone, participants, timing, fish table, progress and eligibility server-side. Publish small replicated state for map, buoy, countdown, current phase and catch qualifiers. Make joining and leaving safe. Give a clear end state to a player who arrives late or reconnects. Define whether already accepted casts finish or convert when a pocket expires.

| Event | Discovery cue | Player activity and result |
| --- | --- | --- |
| Glowing Shoal | Buoy countdown and a distinct school trail | Find a marked pocket, use the normal loop and record a signature catch |
| Whirlpool Drift | A rotating foam ring with a stable outer route | Friendly navigation challenge around the perimeter and short-lived species access |
| Shipwreck Salvage | Exposed mast and floating debris line | Fish distinct salvage pockets and learn a fragment of the map |
| Aurora Tide | Frozen lanterns pick up a slow band of colour | Chase a visible cold-water school, with audio and weather hints |
| Ember Current | Rising steam and glowing seams outside Volcano Bay | Follow safe channels between visible thermal patches and find a heat-adapted species |

Glowing Shoal is the first event. Tune signage, local UI and failure recovery before adding more. Give players a way to spot an event during ordinary travel. Test an empty server, same-time joins, edge casts, late arrival, departure, timeout, overlapping server events and one eligible payout per event/account pair.

### Rotating events, festivals and optional challenges

Introduce event templates in a readable order. Start with a location event, prove the countdown and landing path, then add a route event with shared checkpoints. Use one board and map feed to explain what is running now, what will recur and where an ongoing route branches into a safe alternative. Templates declare recurrence, schedule time basis, announcement, eligibility, rewards, low-settings behaviour, quiet fallback and cleanup. Use a schedule version and idempotency per player and event. Test with a simulated clock and overlapping events before a live release.

| Rotation proposal | Shared activity | Payoff and condition |
| --- | --- | --- |
| Harbour Weigh-In | Visit three approved dock pockets, record up to three distinct eligible species and submit a score | Award participation and cosmetic stamps first. Publish scoring and visible finish time |
| Lantern Regatta | Follow a short buoy course in a starter-compatible class, spot one beacon and return to the pier | Save personal circuit time and award a lantern cosmetic. Provide a practice course without an active event |
| Shoal Survey | Locate a school, observe a motion pattern and complete a small set of locally eligible catches | Retain research progress beyond rotation. Theme rewards around observations rather than high-value duplicates |
| Moon Market | After dusk, talk to a curator, appraise a treasure and take a request that can be finished later | Harbour props and optional stall appearance change. Teach appraisal without re-pricing a previously confirmed fish sale |
| Frozen Light Walk | Follow ground lanterns during Aurora Watch and spot a migrating animal from a safe overlook | Earn an exhibit plaque and an optional portrait pose. Preserve the usual fishing route throughout |
| Relief at Ninebell | Recover an equal number of salvage parts from accessible shore or buoy points and help rebuild a signpost | Share a visible repair result and award personal chart stamps. Late participants can earn their own qualifying result |
| Museum Opening | A newly completed wing shows a timed guided loop through selected specimens and marine sounds | The exhibits and unlock clues remain available after the event. Let visitors enter or leave without dialogue lock |

Keep a permanent baseline for region completion. Mark rotating variants and cosmetics separately in the Journal and disclose how they recur. Give every limited presentation a shutdown plan, including reverting props, reconnect behaviour, camera handoff, sound cleanup and replacement when a quest can no longer trigger in the current window. Set up a repeatable dry run using future time fixtures. Verify that changing event time cannot invalidate a museum record or remove a paid-for or earned item.

## 16. Colossal encounters and the Void Kraken

Make cooperative encounters an expedition that uses the fishing language players already understand. Give each encounter an arena shape, safe staging water, phase card, weather and performance variants, level of participation and reward policy. Primary actions are navigating to visible anchor points, casting into a marked opening, timing hooks, identifying safe lanes and helping the shared team meter. Design warning, active zone and cooldown with clear distinct shapes, audio, text and controller cues. Keep clear deck and exit space even during the largest visual moment.

**Leviathan Breach** is the first group encounter. Trial a 60-second rally, a travelling wake and a visible breach. Count server-verified hooks in the event zone toward a capped shared landing meter. Scale the target from the rally snapshot once and allow late entrants to participate and earn status under the same eligibility rule. Proposal for the first build: one successful contribution registers participation and a tunable minimum qualifying score earns the payout. Define a modest fallback result for timeout if it benefits playtesting. Every eligible account receives one result. Handle leave, rejoin, shared win, timeout, recovery and repeat-event cooldown.

**Void Kraken** is a separate later Deep Sea encounter. Begin with distant exposed arms and a low pulse before boats cross the staging buoy. The Kraken circles the arena, raises arms with readable warning strips and inks one side while maintaining multiple navigation lanes. After a sweep ends, show separate illuminated cast points. Simultaneous verified hooks pull it toward the surface and reveal a temporary final cast point. A final contribution phase records an original journal sighting and eligible trophy or catch reward, then the Kraken retreats through the water. Give the arms a varied stagger, visually directional impact and a readable moment of rest. Use an original mantle, eye or lure silhouette and split visual geometry from server-resolved zones. Include a visual-only big-creature variant for distant sightings if useful.

For both, produce a phase-by-phase timeline with durations to test, per-phase state and player actions, tell and active windows, arena and exit map, success/timeout rules, reward ID policy, rig markers, audio cues, lowest-quality telegraphs and server ownership. Prototype with placeholder silhouettes and visible geometry. Tune warning durations with mobile and latency tests. Verify contributions, one payout, safe spawn and exit, cleanup, camera opt-out and resets after interrupted instances before adding cinematic art.

### Giant Angler, Megalodon and the Crown Clam

Use the same event lifecycle and reward idempotency as the existing Leviathan and Kraken plan. Prototype waves of cues with greybox shapes before investing in hero meshes. Publish phase/state from the server. Keep personal camera effects and local reveal time independent from the active interaction window.

| Encounter | Discover and approach | Learn the tell and act | Resolve and replay |
| --- | --- | --- | --- |
| Giant Angler | A rumour at the tidewatch desk points to Abyssal Bloom. Follow three gradually brighter markers to a refuge buoy | A travelling reflection copies the fish's shape. The authentic lure gives a two-beat bell and a wide ring. Cast at the published opening, then follow one or two marked side pockets as the fish rolls | A giant silhouette crosses the ruins. Record a qualifying capture result or cooperative research entry and an earned lure cosmetic. Late arrival enters at a safe buoy |
| Graveyard Megalodon | Open the chart after enough sightings. Find fossil arches by tracking a recognisable double wake | Hold to an outer lane during a slow bank. Take turns using two research markers from different sides after `TagWindowCue`. Team members can tag, spot or steer. Two missed windows give a readable retreat option | Show a long profile beneath the boat and a fin fading toward the horizon. Award eligible personal record, replica tooth and an optional exhibit choice. A repeat visits different arches |
| Crown Clam | Forecast Spring Tide. Find triangle bubble patterns near shallow rocks. Small shells and common finds teach the route | Use a safe interact prompt. The shell opens on a clear low-tide cue. A small repeatable search beats waiting at a single pixel. Show the current deadline and normal pearls if the Giant window is absent | Recover the Giant Pearl once for the verified event/specimen key. End the local scene if the player leaves. The appraiser handles value, custody and display |
| Rootback Croc | Locate the misty cove from the safe lookout. Wait for a clear line of sight along the water | Spot the raised eye silhouette and forked wake. Record a profile view and one sunlit ridge from marked accessible positions | Credit the two research observations. Its slow retreat and carved bobber reward tell the story visually |

Record a clear minimum contribution for each co-op encounter using the same tracker across scouting, safe steering, tagging or catch participation where appropriate. Test that eligible solo players can see ordinary wildlife and normal pearl progress without a timed server population requirement. Simulate a participant disconnecting during success, a competing shell interaction, late join, party split and duplicate completion. Reset transient anchors and cues after each run. Keep a player-facing personal results card and give partial discovery credit only when the Journal can state what was accomplished.

## 17. HUD, UI system, accessibility and localisation

Reuse existing UI source and token files before designing new screens. Share type scale, spacing, colour roles, focus states, motion and sound tokens. Use HUD for active actions only. Put planning details in the map, species information in the journal and value decisions at the buyer or inventory. Pair rarity, mutation, weather and danger colours with distinct text, icon or silhouette cues. Build scaled layouts inside device safe areas and include gamepad focus, keyboard affordances and large touch targets.

Design and specify screens for onboarding prompts, contextual fishing action, catch card with quick reveal, inventory grid, compare/equip, buyer and coin preview, journal, map/route atlas, skiff prompts, events/encounters, trophy display and settings. For each include loading, empty, unavailable, retry, disabled and success states where meaningful. Use actionable error copy and an explicit confirm for selling a valuable catch if the user selected it directly. Respect lock state in Sell Unlocked on the server. Make motion, flashing, music/SFX, readable captions, haptics and effect intensity individually configurable where the project supports them. Preserve important cues under reduced settings. Use stable localisation keys, pluralisation and number/weight formatting, text expansion and speaker/caption fallback. Verify navigation under device emulation and with actual touch and gamepad where possible.

## 18. Module placement and dependency contracts

Inspect the current project tree and list Studio mapping. Use the names below as responsibilities and extend the closest existing modules. Keep public display data and private tuning separate, use typed Luau at boundaries, stable IDs over UI names and explicit server/client bootstraps. For each proposed module show its owner, dependencies, API/event signatures, state lifetime, errors, persistence boundaries, relevant assets, settings, cleanup and Studio acceptance check.

| Owner | Candidate modules or shared sources | Dependency direction and ownership |
| --- | --- | --- |
| Server / game loop | `FishingService`, `FishingZoneService`, `FishRoller`, `FishTables` | Fishing resolves zone and equipped rod, consumes server roll logic, commits a profile award and sends confirmed state |
| Server / progression | `ProfileService`, `ShopService`, quest/journal operations | A single profile writer owns inventory, coins, equipment, quests and rewards. Purchases and sales call profile operations |
| Server / world | `BoatService`, `OceanEventService`, encounter and world-clock operations | Publishes tagged crossing, event and weather facts. Ocean events can register bounded fishing contexts and consume verified contributions |
| Shared / network and display | `FishingRemotes`, `FishCatalog`, display rod and event metadata, zone IDs, settings schema | Stable typed payload contracts and safe display data. Keep authoritative weights, region validation and reward grants server-owned |
| Client / game loop | `FishingController`, `CatchPresenter`, avatar and rod animation, input mapping | Sends requests, reacts to confirmed state and applies local presentation and preferences |
| Client / interfaces | HUD, inventory, shop, journal, map, event UI and settings | UI reads view state and sends intent through controllers. Components reuse tokens and handle input/focus lifecycle |
| Client / environment | `LightingController`, `LightingRecipes`, `GradeStack`, water, VFX and audio renderers | Translates server facts and user preference into one visual mood. Owns corresponding instance cleanup |
| Content pipeline | Asset masters, exports, animation sets, encounter presets, icons, sounds and region kits | Editable upstream sources and deterministic or documented exports. Stable IDs link catalogues and presentation assets |

For each milestone draw one dependency diagram limited to the current slice and one event or state diagram where timing matters. Keep service bootstraps thin. Prefer a small in-memory profile adapter for the initial isolated dock prototype, following current conventions and with explicit test-only wiring. Replace the adapter behind a stable interface for real persistence.

## 19. Data, server authority and reliability

Version the profile with owned rods and equip ID, coins, catch inventory, journal, settings, discoveries, quest progress and event reward IDs when introduced. Decide retention and limits on per-event and per-catch records. Define migration defaults, version steps, invalid entry handling, test data namespaces and safe recovery. Follow the existing save system if present. Read the LihFolk datastore and networking checks before adding new persistence. Use one profile writer, bounded retry, session ownership and guarded writes. Distinguish new profile from failed load. Avoid writing defaults after failed reads. Test simultaneous join, Studio shutdown, leave during cast, retries, rapid transactions, stale profile and exact balance on rejoin.

Validate action, types, finite values, ownership, rate, sequence and contextual eligibility at remote boundaries. Derive catch, sale, upgrade and encounter outcomes from server-owned state. Give idempotent operations stable IDs and commit correlated effects together where the storage model supports it. Use compact server-clock timestamps for deadlines. Treat VFX, camera, animation and UI state as presentation. Log operational reasons in a form that helps debugging without exposing private state to players.

## 20. Performance, testing and observability

Set measurable budgets after profiling a representative phone and a desktop in the dock and busy water scenes. Track frame time, memory, script activity, network throughput, instances per equipped rod, texture use, bones per hero asset, emitters active at one time, concurrent animations, streamed scene size and callback count. Prototype reductions with a repeatable camera position and two or more clients. Cull decor by distance, pool repeated short effects if warranted, simplify distant waves, load hero assets when needed, and keep gameplay telegraphs visible under all presets.

Add repeatable checks for data table references and probabilities, consistent naming, deterministic RNG, asset anchors, animation markers, overlap and duplicate awards, unload/cleanup and profile migrations. Use Studio device emulation, multi-client tests, representative mobile hardware where available, slow connections, bad data simulation and end-to-end save checks. Report which test was simulated and which ran on an actual device. Collect aggregate metrics for first-cast funnel, bite success by input device, early session abandonment, catch/version distribution, sale and upgrade pacing, lost connection, event starts, successes and payout errors. Use those results to tune route length and progression pacing.

## 21. Plugins and external tools

These links are options for the production workflow. Check what already works in this checkout. For any new dependency, require a real use case, verified publisher, licence, compatible version, scope and one small test asset or module. Record the plugin or version in the handoff if adopted. Use official or source-linked releases. Keep the owned source usable with the project's existing tools. This design brief authorises referencing tools. Obtain explicit consent for purchases, external asset uploads and publishing.

| Tool or plugin | Use in Fishing Frontiers |
| --- | --- |
| [LihFolk v2.5.0](https://github.com/lihfolk-cy/v2-vault/releases/tag/v2.5.0) | Pinned design and Roblox implementation notes. Direct local access also works for agents outside Claude Code |
| [Official Roblox Studio AI agent plugin](https://github.com/Roblox/roblox-studio-agent-plugin) and [Studio MCP documentation](https://create.roblox.com/docs/studio/mcp) | Connect to Studio, inspect the correct place and test integrated changes against the open scene |
| [Rojo](https://github.com/rojo-rbx/rojo) | Optional filesystem-to-Studio sync. Verify the current mapping and preserve existing Studio-owned content before adoption |
| [Roblox Blender plugin](https://create.roblox.com/docs/art/modeling/roblox-blender-plugin) and [Studio Importer](https://create.roblox.com/docs/studio/importer) | Check rigged and static art handoff. Preserve approved group ownership and the existing canonical Blender and GLB pipeline |
| [Roblox Animation Editor](https://create.roblox.com/docs/animation/editor) and [animation events](https://create.roblox.com/docs/animation/events) | Author and inspect avatar and fish clips, marker timing and fallback behaviour |
| [Moon Animator 2](https://create.roblox.com/store/asset/4725618216) | Optional paid Studio plugin for multi-rig Kraken or Leviathan sequences. Built-in Animation Editor remains available for core clips |
| [Blender Rigify](https://docs.blender.org/manual/en/latest/addons/rigging/rigify/index.html) and [Node Wrangler](https://docs.blender.org/manual/en/latest/addons/node_wrangler.html) | Optional rigging and material authoring. Use custom deform rigs for non-humanoid needs and test a clean bake/export before integrating |
| [Roblox Terrain Editor](https://create.roblox.com/docs/studio/terrain-editor) and [Roblox Packages](https://create.roblox.com/docs/projects/assets/packages) | Graybox and sculpt coastlines and share versioned world kits when it fits existing asset ownership |
| [Figma MCP](https://developers.figma.com/docs/figma-mcp-server/) | Optional design tokens, component states and approved existing UI sources |
| [StyLua](https://github.com/JohnnyMorganz/StyLua), [Selene](https://github.com/Kampfkarren/selene) and [Wally](https://github.com/UpliftGames/wally) | Optional Luau formatting, lint and package pinning. Use existing formatter and dependency config wherever present |
| [Roblox MicroProfiler](https://create.roblox.com/docs/performance-optimization/microprofiler) | Compare dock, ocean, weather and crowded encounter costs before locking feature budgets |

## 22. Milestones, release and what to return

| Gate | Slice | Prove in Studio |
| --- | --- | --- |
| 1. Dock proof | Existing dock or graybox, Wooden Rod, fixed Clownfish, buyer placeholder | A first catch within the trial target, clear miss/cancel and recast, two independent clients, no repeated award for one cast |
| 2. Tropical vertical slice | Six species, rigs and reveals, mutations, inventory, buyer, Reef upgrade, journal and readable sky | Catch → sell → upgrade → rejoin, valid weighted rolls, lock and duplicate-sale checks, mobile cues and meaningful effect reductions |
| 3. First voyage | Skiff, landmark and buoy route, second island graybox, map and first weather transition | Board → travel → discover → fish → return, stable streaming, profile continuity and recoverable navigation |
| 4. Glowing Shoal | Event zone, signature fish and journal discovery | Scheduled transition, late join, success/timeout, cleanup and exactly one payout when eligible |
| 5. Frontier expansion | First fully built additional biome, trophies, Leviathan proof | Reliable cooperative participation, readable low-graphics warnings, no busy-scene performance regression against the measured budget |
| 6. Kraken expedition | Deep Sea route, unique rig, coordinated phases and original reward | Two or more clients, leave/rejoin, all exit paths, motion preferences, accessibility, exact payouts and content import checks |
| 7. Release readiness | Onboarding, settings, sound mix, moderation and localisation checks, rollback and telemetry | Fresh and migrated profiles, real-device checks, crash recovery, production asset availability, project check and agreed publish scope |

Return the full design by module in this order:

1. **Vision and playable brief** with the first 30 seconds, first five minutes, first voyage, later goals, feature priorities and what can be tested first.
2. **World and art pack** with an annotated region layout, route timing targets, landmark silhouettes, sky palettes and atmosphere presets, species roster, rod silhouettes, animation lists and marker timing, VFX and audio direction. Make content proposals easy to distinguish from existing assets.
3. **Technical specification** with module ownership and dependencies, key contracts, data fields, authority, lifecycle, failures, accessibility and performance checks. Include reusable examples for a species row, zone, light recipe, event config and animation entry using the current project conventions.
4. **Production plan** with milestones, exact existing source paths, tool links, studio tests, tuning assumptions and prior vault notes that changed decisions. For implementation, report observed results, open tests and the next editable slice. Run the project checks and update the handoff when required by `AGENTS.md`.

Make the first dock loop feel satisfying, then use each new module to give players a new reason to cast, sail, discover or return.

### Content rollout and quality bar

Deliver the complete design and keep production bounded by integrated slices. The first dock proof needs the Wooden Rod, six-species tuning as a reference, a fixed Clownfish fixture, three essential avatar clips and a reliable Cast/Hook/Cancel loop. The Tropical slice adds all six finished catches, Mara, Finn, two rods, profile persistence, the first four quests and starter variants. First Voyage adds the chart, a skiff, weather preview and a shoreline route. A mangrove/pearl update introduces crocodile observation, tidal shell discovery, appraisal and one new zone. Frozen and Deep Sea should each prove one family rig, one condition-dependent catch and one bigger sighting before adding a roster page. Move the Giant Angler, Megalodon, Leviathan and Kraken through solo graybox, co-op test, low-settings pass and finished animation in that order of work for each encounter.

Return a practical content backlog with counts by phase for fish, wildlife, treasure, rods, quests, animations, scenes, audio, UI and events. Give each row effort, reusable asset families, failure risk and a testable completion condition. Include an animation shot list and an example quest scripting contract. For hard-to-author monsters, include a two-day graybox brief before estimating finished rig work. Keep launch and expansion tables independent so more content can land without rewriting existing fish rewards, shop receipts or journal achievements.

Before calling the design ready, demonstrate three playable stories as acceptance scenarios: a new player catches and sells a Clownfish, buys a Reef Rod and finds the next dock task; a returning player seeks a Giant Pearl through the forecast and decides whether to display it; and a group navigates to a giant creature, understands each tell under reduced effects, completes the encounter and receives their own results. Include failure and retry variants for each story.

### Design and playtest packets for the added content

When proposing another island or feature, attach an exact **use case → assets and inputs → data owner → interactions → payoff → recovery → test** card. Keep two development lists, one for the current integrated slice and another for approved expansion content. After the dock proof, prototype one optional goal that takes one voyage and one museum or bench interaction. Measure whether it earns a real reason to return. Expand into distinct routes or rotating events after that.

- **Route packet.** Include top-down graybox, landmark sequence, line-of-sight captures, pad/shore restrictions, quiet fallback, audio cues, accessibility alternatives, discovery and recovery ID. Prove the boat round trip with a default skiff.
- **Specimen packet.** Include its collection category, lead silhouette, ordinary or condition-specific availability, alive/rig states, observation or catch interactions, local presentation, display tier and deterministic Journal fixture.
- **Social packet.** Include solo and crew requirements, personal contribution and privacy defaults, cancellation and reconnect, avoidance of duplicate rewards, device verification and a quiet play option.
- **Progression packet.** Include how the player learns the next goal, what it costs, expected actions required, what the player can earn if they fail, and how to revisit that goal later.

Prioritise examples that prove reuse. A Glass Grotto observation, a giant shark event and a museum donation should share field-guide contracts while retaining their own movement, audio and decision points. Verify the original dock loop every time adding a new event, encounter or economic sink. Keep an ordinary catch readable and satisfying across all presets.

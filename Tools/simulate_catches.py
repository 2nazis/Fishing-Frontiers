"""Sample the Fishing Frontiers starter catch table."""
import argparse
from collections import Counter
import csv
import random

from project_paths import ROOT

TABLE = ROOT / "Tools" / "Data" / "starter_fish.csv"
MUTATIONS = ("Standard", "Golden", "Electric")
MUTATION_WEIGHTS = (96, 3, 1)
MUTATION_VALUES = dict(zip(MUTATIONS, (1.0, 1.3, 1.6)))

def load_fish() -> list[dict]:
    with TABLE.open(encoding="utf-8", newline="") as handle:
        rows = list(csv.DictReader(handle))
    names = set()
    for row in rows:
        name = row["species"].strip()
        if not name or name.casefold() in names:
            raise ValueError("species names must be nonempty and unique")
        names.add(name.casefold())
        row["chance"] = int(row["chance"])
        row["base_coins"] = int(row["base_coins"])
        row["min_kg"], row["max_kg"] = float(row["min_kg"]), float(row["max_kg"])
        if not (0 < row["min_kg"] < row["max_kg"] < float("inf")):
            raise ValueError(f"invalid weight range for {name}")
        if row["chance"] <= 0 or row["base_coins"] <= 0:
            raise ValueError(f"chance and base coins must be positive for {name}")
        if row["rarity"] not in {"Common", "Uncommon", "Rare", "Legendary"}:
            raise ValueError(f"invalid rarity for {name}")
    if sum(fish["chance"] for fish in rows) != 100:
        raise ValueError("starter catch odds must sum to 100")
    return rows

def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--count", type=int, default=10000)
    parser.add_argument("--seed", type=int, default=42)
    parser.add_argument("--rod", choices=["wooden", "reef"], default="wooden")
    args = parser.parse_args()
    if args.count < 1:
        parser.error("--count must be positive")
    fish = load_fish()
    weights = [
        row["chance"] * (1.2 if args.rod == "reef" and row["rarity"] in {"Rare", "Legendary"} else 1)
        for row in fish
    ]
    rng = random.Random(args.seed)
    sightings, changes = Counter(), Counter()
    giant = coins = 0
    for _ in range(args.count):
        species = rng.choices(fish, weights)[0]
        size_fraction = rng.random()
        mutation = rng.choices(MUTATIONS, MUTATION_WEIGHTS)[0]
        sightings[species["species"]] += 1
        changes[mutation] += 1
        giant += size_fraction >= 0.95
        coins += int(species["base_coins"] * (1 + 0.3 * size_fraction) * MUTATION_VALUES[mutation] + 0.5)
    print(f"{args.rod.title()} Rod | {args.count:,} catches | seed {args.seed}")
    print("Species            Observed  Expected")
    for row, weight in zip(fish, weights):
        print(f"{row['species']:18} {sightings[row['species']] / args.count:8.2%}  {weight / sum(weights):8.2%}")
    print(f"Giant {giant / args.count:.2%} | mean sale {coins / args.count:.2f} coins")
    print(" | ".join(f"{m} {changes[m] / args.count:.2%}" for m in MUTATIONS))

if __name__ == "__main__":
    main()

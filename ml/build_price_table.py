import json
import pandas as pd

INPUT_FILE = "wfp_food_prices_global_2026.csv"
OUTPUT_FILE = "price_table.json"

def main():
    df = pd.read_csv(INPUT_FILE)

    required_cols = ["commodity", "usdprice"]
    missing = [c for c in required_cols if c not in df.columns]
    if missing:
        raise ValueError(f"Missing required columns: {missing}")

    df = df.copy()
    df["commodity"] = df["commodity"].astype(str).str.strip().str.lower()
    df["usdprice"] = pd.to_numeric(df["usdprice"], errors="coerce")
    df = df.dropna(subset=["commodity", "usdprice"])

    price_table = (
        df.groupby("commodity")["usdprice"]
        .mean()
        .round(2)
        .to_dict()
    )

    with open(OUTPUT_FILE, "w") as f:
        json.dump(price_table, f, indent=2)

    print(f"Saved {OUTPUT_FILE}")
    print(f"Total commodities: {len(price_table)}")

if __name__ == "__main__":
    main()
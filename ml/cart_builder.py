import json
from typing import Any

from ingredient_normalizer import normalize_ingredient

PRICE_TABLE_FILE = "price_table.json"

try:
    with open(PRICE_TABLE_FILE, "r") as f:
        PRICE_TABLE = json.load(f)
except FileNotFoundError:
    PRICE_TABLE = {}

FALLBACK_PRICES = {
    "rice": 1.20,
    "onions": 0.80,
    "tomatoes": 1.25,
    "chicken": 4.50,
    "garlic": 0.60,
    "oil": 3.50,
    "wheat flour": 0.75,
    "potatoes": 1.10,
    "limes": 0.90,
    "lemons": 0.95,
    "milk": 1.50,
    "yogurt": 2.00,
    "beef": 5.50,
    "eggs": 2.50,
}

DEFAULT_UNIT_BY_ITEM = {
    "rice": "kg",
    "onions": "kg",
    "tomatoes": "kg",
    "chicken": "kg",
    "garlic": "kg",
    "oil": "liter",
    "wheat flour": "kg",
    "potatoes": "kg",
    "limes": "kg",
    "lemons": "kg",
    "milk": "liter",
    "yogurt": "kg",
    "beef": "kg",
    "eggs": "dozen",
}

DEFAULT_QUANTITY_BY_ITEM = {
    "rice": 0.5,
    "onions": 0.5,
    "tomatoes": 0.5,
    "chicken": 0.75,
    "garlic": 0.1,
    "oil": 0.25,
    "wheat flour": 0.5,
    "potatoes": 0.75,
    "limes": 0.25,
    "lemons": 0.25,
    "milk": 1.0,
    "yogurt": 0.5,
    "beef": 0.75,
    "eggs": 1.0,
}

def get_price(item_name: str) -> float:
    normalized = normalize_ingredient(item_name)

    if normalized in PRICE_TABLE:
        return float(PRICE_TABLE[normalized])

    if normalized in FALLBACK_PRICES:
        return float(FALLBACK_PRICES[normalized])

    return 2.00

def get_default_unit(item_name: str) -> str:
    normalized = normalize_ingredient(item_name)
    return DEFAULT_UNIT_BY_ITEM.get(normalized, "unit")

def get_default_quantity(item_name: str) -> float:
    normalized = normalize_ingredient(item_name)
    return DEFAULT_QUANTITY_BY_ITEM.get(normalized, 1.0)

def ingredient_entry(raw_name: str) -> dict[str, Any]:
    normalized = normalize_ingredient(raw_name)
    return {
        "original_name": raw_name,
        "name": normalized,
        "quantity": get_default_quantity(normalized),
        "unit": get_default_unit(normalized),
    }

def merge_ingredients(meal_ingredient_lists: list[list[dict[str, Any]]]) -> list[dict[str, Any]]:
    merged: dict[tuple[str, str], dict[str, Any]] = {}

    for meal in meal_ingredient_lists:
        for item in meal:
            name = normalize_ingredient(item.get("name", ""))
            unit = item.get("unit") or get_default_unit(name)
            quantity = float(item.get("quantity", get_default_quantity(name)))

            key = (name, unit)
            if key not in merged:
                merged[key] = {
                    "name": name,
                    "quantity": 0.0,
                    "unit": unit,
                }

            merged[key]["quantity"] += quantity

    for item in merged.values():
        item["quantity"] = round(item["quantity"], 2)

    return list(merged.values())

def price_item(item: dict[str, Any]) -> dict[str, Any]:
    name = item["name"]
    quantity = float(item["quantity"])
    unit = item["unit"]

    unit_price = get_price(name)
    total_price = round(unit_price * quantity, 2)

    return {
        "name": name,
        "quantity": quantity,
        "unit": unit,
        "unit_price_usd": round(unit_price, 2),
        "total_price_usd": total_price,
    }

def build_cart_from_meals(meal_ingredient_lists: list[list[dict[str, Any]]]) -> dict[str, Any]:
    merged = merge_ingredients(meal_ingredient_lists)
    priced_items = [price_item(item) for item in merged]

    total = round(sum(item["total_price_usd"] for item in priced_items), 2)

    return {
        "items": priced_items,
        "total_usd": total,
    }
import ast
import re
import pandas as pd

RECIPES_FILE = "recipes_labeled.csv"

def parse_ingredient_parts(value):
    if pd.isna(value):
        return []

    text = str(value).strip()
    if not text:
        return []

    try:
        parsed = ast.literal_eval(text)
        if isinstance(parsed, list):
            return [str(x).strip().lower() for x in parsed if str(x).strip()]
    except Exception:
        pass

    if text.startswith("c(") and text.endswith(")"):
        inner = text[2:-1]
        matches = re.findall(r'"([^"]*)"', inner)
        return [m.strip().lower() for m in matches if m.strip()]

    return []

def load_recipe_ingredient_map() -> dict[str, list[str]]:
    df = pd.read_csv(RECIPES_FILE)

    if "Name" not in df.columns or "RecipeIngredientParts" not in df.columns:
        raise ValueError("recipes_labeled.csv must contain Name and RecipeIngredientParts")

    mapping = {}

    for _, row in df.iterrows():
        name = str(row["Name"]).strip()
        if not name:
            continue

        ingredients = parse_ingredient_parts(row["RecipeIngredientParts"])
        if ingredients:
            mapping[name] = ingredients

    return mapping
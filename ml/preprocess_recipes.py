import ast
import re
import pandas as pd

df = pd.read_csv("recipes.csv")

cols = [
    "Name",
    "RecipeIngredientParts",
    "Calories",
    "FatContent",
    "CarbohydrateContent",
    "ProteinContent",
]

df = df[cols].copy()


def parse_ingredients(x):
    if pd.isna(x):
        return []

    text = str(x).strip()
    if not text:
        return []

    try:
        parsed = ast.literal_eval(text)
        if isinstance(parsed, list):
            return [str(i).lower().strip() for i in parsed]
    except Exception:
        pass

    if text.startswith("c(") and text.endswith(")"):
        inner = text[2:-1]
        matches = re.findall(r'"([^"]*)"', inner)
        return [m.lower().strip() for m in matches]

    return []


df["ingredients"] = df["RecipeIngredientParts"].apply(parse_ingredients)
df = df[df["ingredients"].map(len) > 0].copy()

print("Rows after ingredient parse:", len(df))

cuisine_keywords = {
    "american": [
        "cheddar", "bacon", "ketchup", "barbecue sauce", "bbq sauce",
        "ranch", "mayonnaise", "cornbread", "macaroni", "hot dog",
        "burger", "mustard"
    ],
    "mexican": [
        "tortilla", "jalapeno", "cilantro", "black beans", "pinto beans",
        "avocado", "lime", "chipotle", "salsa", "queso", "cumin",
        "corn tortilla", "flour tortilla"
    ],
    "african": [
        "plantain", "cassava", "yam", "jollof", "berbere",
        "injera", "peanut stew", "harissa", "okra", "millet",
        "sorghum", "egusi"
    ],
    "middle_eastern": [
        "tahini", "sumac", "zaatar", "za'atar", "pomegranate molasses",
        "bulgur", "labneh", "halloumi", "chickpeas", "falafel",
        "shawarma", "baharat"
    ],
    "mediterranean": [
        "olive oil", "feta", "oregano", "parsley", "cucumber",
        "tomato", "lemon", "olives", "basil", "mozzarella",
        "parmesan", "balsamic"
    ],
    "indian": [
        "garam masala", "turmeric", "cardamom", "ghee", "paneer",
        "curry leaves", "basmati", "chickpea", "coriander", "mustard seeds",
        "fenugreek", "masala"
    ],
    "japanese": [
        "miso", "mirin", "dashi", "nori", "panko",
        "wasabi", "rice vinegar", "udon", "soba", "teriyaki",
        "ponzu", "shiitake"
    ],
    "south_east_asian": [
        "fish sauce", "lemongrass", "coconut milk", "thai basil",
        "galangal", "lime leaves", "sambal", "turmeric", "tamarind",
        "rice noodles", "curry paste", "shrimp paste"
    ],
}


def detect_cuisine(ingredients):
    scores = {c: 0 for c in cuisine_keywords}

    for ing in ingredients:
        ing = ing.lower()
        for cuisine, words in cuisine_keywords.items():
            for w in words:
                if w in ing:
                    scores[cuisine] += 1

    best = max(scores, key=scores.get)

    if scores[best] == 0:
        return "unknown"

    # require at least 2 matches for more confidence
    if scores[best] < 2:
        return "unknown"

    return best


df["cuisine"] = df["ingredients"].apply(detect_cuisine)
df = df[df["cuisine"] != "unknown"].copy()

print(df["cuisine"].value_counts())

df.to_csv("recipes_labeled.csv", index=False)
print("Saved recipes_labeled.csv")
from flask import Flask, request, jsonify
from flask_cors import CORS
import logging
import os
import random

from meal_ingredients import load_recipe_ingredient_map
from cart_builder import build_cart_from_meals, ingredient_entry
import pandas as pd

app = Flask(__name__)
CORS(app)

logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

RECIPES_DF = None
PORT = 5002
RECIPE_INGREDIENT_MAP = {}
def normalize_cuisine(value: str) -> str:
    if not value:
        return "unknown"

    raw = str(value).strip().lower()

    mapping = {
        "american": "american",
        "mexican": "mexican",
        "african": "african",
        "middle eastern": "middle_eastern",
        "middle_eastern": "middle_eastern",
        "mediterranean": "mediterranean",
        "indian": "indian",
        "japanese": "japanese",
        "south east asian": "south_east_asian",
        "south_east_asian": "south_east_asian",
        "southeast asian": "south_east_asian",
        "south asian": "south_east_asian",
        "other": "unknown",
        "unknown": "unknown",
    }

    return mapping.get(raw, raw.replace(" ", "_"))


def normalize_cuisine_list(values):
    if not values:
        return []

    normalized = [normalize_cuisine(v) for v in values]
    normalized = [v for v in normalized if v != "unknown"]
    return list(dict.fromkeys(normalized))


def load_recipes():
    global RECIPES_DF

    try:
        csv_file = "recipes_labeled.csv"

        if not os.path.exists(csv_file):
            logger.error(f"File not found: {csv_file}")
            logger.error(f"Current directory: {os.getcwd()}")
            logger.error(f"Files here: {os.listdir('.')}")
            return False

        logger.info(f"Loading recipes from {csv_file}")
        df = pd.read_csv(csv_file)

        required_cols = [
            "Name",
            "Calories",
            "ProteinContent",
            "FatContent",
            "CarbohydrateContent",
            "cuisine",
        ]
        missing = [col for col in required_cols if col not in df.columns]
        if missing:
            logger.error(f"Missing columns: {missing}")
            return False

        df["Name"] = df["Name"].astype(str).fillna("").str.strip()
        df["Calories"] = pd.to_numeric(df["Calories"], errors="coerce")
        df["ProteinContent"] = pd.to_numeric(df["ProteinContent"], errors="coerce")
        df["FatContent"] = pd.to_numeric(df["FatContent"], errors="coerce")
        df["CarbohydrateContent"] = pd.to_numeric(df["CarbohydrateContent"], errors="coerce")
        df["cuisine"] = df["cuisine"].astype(str).fillna("").apply(normalize_cuisine)

        df = df.dropna(
            subset=["Name", "Calories", "ProteinContent", "FatContent", "CarbohydrateContent"]
        ).copy()
        df = df[df["Name"] != ""].copy()
        df = df[df["cuisine"] != ""].copy()
        df = df[df["cuisine"] != "unknown"].copy()

        RECIPES_DF = df.reset_index(drop=True)

        global RECIPE_INGREDIENT_MAP
        RECIPE_INGREDIENT_MAP = load_recipe_ingredient_map()

        logger.info(f"Loaded {len(RECIPES_DF)} rows")
        logger.info(f"Cuisines: {sorted(RECIPES_DF['cuisine'].unique().tolist())}")
        return True

    except Exception as e:
        logger.exception(f"Error loading recipes: {e}")
        return False

@app.route("/api/cart/add-meal", methods=["POST"])
def add_single_meal_to_cart():
    try:
        data = request.get_json(silent=True) or {}
        meal_name = data.get("meal_name")

        if not meal_name:
            return jsonify({"success": False, "error": "meal_name is required"}), 400

        ingredients = RECIPE_INGREDIENT_MAP.get(meal_name)
        if not ingredients:
            return jsonify({
                "success": False,
                "error": f"No ingredient data found for '{meal_name}'"
            }), 404

        meal_ingredient_lists = [[ingredient_entry(item) for item in ingredients]]
        cart = build_cart_from_meals(meal_ingredient_lists)

        return jsonify({
            "success": True,
            "cart": cart,
            "meal_name": meal_name,
        }), 200

    except Exception as e:
        logger.exception(f"Single meal cart error: {e}")
        return jsonify({"success": False, "error": str(e)}), 500


@app.route("/api/cart", methods=["POST"])
def build_cart():
    try:
        data = request.get_json(silent=True) or {}
        meal_names = data.get("meal_names", [])

        if not isinstance(meal_names, list) or not meal_names:
            return jsonify({
                "success": False,
                "error": "meal_names must be a non-empty list"
            }), 400

        meal_ingredient_lists = []
        missing_meals = []

        for meal_name in meal_names:
            ingredients = RECIPE_INGREDIENT_MAP.get(meal_name)
            if not ingredients:
                missing_meals.append(meal_name)
                continue

            meal_ingredient_lists.append(
                [ingredient_entry(item) for item in ingredients]
            )

        cart = build_cart_from_meals(meal_ingredient_lists)

        return jsonify({
            "success": True,
            "cart": cart,
            "missing_meals": missing_meals,
        }), 200

    except Exception as e:
        logger.exception(f"Cart build error: {e}")
        return jsonify({"success": False, "error": str(e)}), 500

def calculate_bmr(age, weight, height, gender):
    gender = str(gender).strip().lower()

    if gender == "male":
        return 10 * weight + 6.25 * height - 5 * age + 5
    if gender == "female":
        return 10 * weight + 6.25 * height - 5 * age - 161

    male_bmr = 10 * weight + 6.25 * height - 5 * age + 5
    female_bmr = 10 * weight + 6.25 * height - 5 * age - 161
    return (male_bmr + female_bmr) / 2


def calculate_tdee(bmr, activity_level):
    activity = str(activity_level).strip().lower()
    multipliers = {
        "low": 1.2,
        "moderate": 1.55,
        "high": 1.725,
    }
    return bmr * multipliers.get(activity, 1.55)


def adjust_for_goal(tdee, goal):
    goal = str(goal).strip().lower()

    if goal == "lose weight":
        return tdee - 400
    if goal == "gain muscle":
        return tdee + 250
    return tdee


def calculate_protein_target(weight, goal):
    goal = str(goal).strip().lower()

    if goal == "gain muscle":
        return weight * 2.0
    if goal == "lose weight":
        return weight * 1.8
    return weight * 1.4


def calculate_nutrition(age, weight, height, gender, activity_level, goal):
    bmr = calculate_bmr(age, weight, height, gender)
    tdee = calculate_tdee(bmr, activity_level)
    target_calories = adjust_for_goal(tdee, goal)
    protein = calculate_protein_target(weight, goal)
    fat = (target_calories * 0.25) / 9
    carbs = (target_calories - (protein * 4) - (fat * 9)) / 4

    return {
        "bmr": round(bmr),
        "tdee": round(tdee),
        "target_calories": round(target_calories),
        "protein_g": round(protein),
        "fat_g": round(fat),
        "carbs_g": round(max(0, carbs)),
        "fiber_g": 28,
    }


def score_recipe(row, target_cal_per_meal, target_protein_per_meal):
    recipe_cal = float(row["Calories"])
    recipe_protein = float(row["ProteinContent"])
    recipe_fat = float(row["FatContent"])
    recipe_carbs = float(row["CarbohydrateContent"])

    score = 0.0

    score -= abs(recipe_cal - target_cal_per_meal) / 90
    score -= abs(recipe_protein - target_protein_per_meal) / 4

    if recipe_protein >= target_protein_per_meal * 0.85:
        score += 10

    if recipe_cal <= target_cal_per_meal * 1.35:
        score += 4

    if recipe_fat < target_cal_per_meal / 18:
        score += 1

    if recipe_carbs > 10:
        score += 1

    return score


def pick_diverse_top_recipes(candidates, top_k):
    if len(candidates) <= top_k:
        return candidates.copy()

    top_pool_size = min(max(top_k * 6, 18), len(candidates))
    top_pool = candidates.head(top_pool_size).copy()

    sampled_rows = []
    used_names = set()

    cuisines_in_pool = top_pool["cuisine"].dropna().unique().tolist()
    random.shuffle(cuisines_in_pool)

    # First pass: try to take the best random item from each cuisine
    for cuisine in cuisines_in_pool:
        if len(sampled_rows) >= top_k:
            break
        cuisine_rows = top_pool[top_pool["cuisine"] == cuisine]
        if cuisine_rows.empty:
            continue

        take_n = min(3, len(cuisine_rows))
        subset = cuisine_rows.head(take_n)
        chosen = subset.sample(n=1).iloc[0]

        if chosen["Name"] not in used_names:
            sampled_rows.append(chosen)
            used_names.add(chosen["Name"])

    # Fill remaining slots from the top pool, randomly biased toward strong items
    if len(sampled_rows) < top_k:
        remaining = top_pool[~top_pool["Name"].isin(used_names)].copy()
        if not remaining.empty:
            fill_n = min(top_k - len(sampled_rows), len(remaining))
            extra_pool = remaining.head(min(len(remaining), max(fill_n * 4, fill_n)))
            extra = extra_pool.sample(n=fill_n, replace=False)
            for _, row in extra.iterrows():
                sampled_rows.append(row)

    selected = pd.DataFrame(sampled_rows)
    if selected.empty:
        return candidates.head(top_k).copy()

    return selected.sort_values("score", ascending=False).head(top_k)


@app.route("/", methods=["GET"])
def home():
    return jsonify(
        {
            "success": True,
            "message": "Culture API is running",
            "endpoints": ["/health", "/api/cuisines", "/api/stats", "/api/recommend"],
        }
    ), 200


@app.route("/health", methods=["GET"])
def health_check():
    return jsonify(
        {
            "status": "healthy",
            "recipes_loaded": RECIPES_DF is not None,
            "total_recipes": len(RECIPES_DF) if RECIPES_DF is not None else 0,
        }
    ), 200


@app.route("/api/cuisines", methods=["GET"])
def get_cuisines():
    if RECIPES_DF is None or len(RECIPES_DF) == 0:
        return jsonify({"success": False, "error": "Recipes not loaded"}), 503

    cuisines = sorted(RECIPES_DF["cuisine"].unique().tolist())
    return jsonify({"success": True, "cuisines": cuisines}), 200


@app.route("/api/stats", methods=["GET"])
def get_stats():
    if RECIPES_DF is None or len(RECIPES_DF) == 0:
        return jsonify({"success": False, "error": "Recipes not loaded"}), 503

    stats = {
        "total_recipes": len(RECIPES_DF),
        "cuisines": len(RECIPES_DF["cuisine"].unique()),
        "avg_calories": round(RECIPES_DF["Calories"].mean()),
        "avg_protein": round(RECIPES_DF["ProteinContent"].mean(), 1),
    }
    return jsonify({"success": True, "stats": stats}), 200


@app.route("/api/recommend", methods=["POST"])
def get_recommendations():
    try:
        if RECIPES_DF is None or len(RECIPES_DF) == 0:
            return jsonify({"success": False, "error": "Recipes not loaded"}), 503

        data = request.get_json(silent=True) or {}

        required = ["age", "weight", "height", "gender", "goal"]
        missing = [k for k in required if k not in data]
        if missing:
            return jsonify({"success": False, "error": f"Missing fields: {missing}"}), 400

        age = int(data["age"])
        weight = float(data["weight"])
        height = float(data["height"])
        gender = str(data["gender"])
        goal = str(data["goal"])
        activity = data.get("activity_level", data.get("activityLevel", "Moderate"))
        top_k = int(data.get("top_k", 5))

        raw_cuisines = data.get("cuisines")
        if isinstance(raw_cuisines, list):
            selected_cuisines = normalize_cuisine_list(raw_cuisines)
        else:
            legacy_cuisine = data.get("cuisine")
            selected_cuisines = normalize_cuisine_list([legacy_cuisine] if legacy_cuisine else [])

        nutrition = calculate_nutrition(age, weight, height, gender, activity, goal)
        target_cal_meal = nutrition["target_calories"] / 3
        target_protein_meal = nutrition["protein_g"] / 3

        candidates = RECIPES_DF.copy()

        if selected_cuisines:
            candidates = candidates[
                candidates["cuisine"].astype(str).str.lower().isin(selected_cuisines)
            ].copy()

        logger.info(f"Requested cuisines: {selected_cuisines}")
        logger.info(f"Matching recipes before scoring: {len(candidates)}")

        if len(candidates) == 0:
            return jsonify(
                {
                    "success": True,
                    "message": "No recipes found for selected cuisines",
                    "nutrition": nutrition,
                    "recommendations": [],
                }
            ), 200

        candidates["score"] = candidates.apply(
            lambda row: score_recipe(row, target_cal_meal, target_protein_meal),
            axis=1,
        )

        candidates = candidates.sort_values("score", ascending=False).copy()
        chosen = pick_diverse_top_recipes(candidates, top_k)

        recommendations = []
        for _, row in chosen.iterrows():
            recommendations.append(
                {
                    "name": str(row["Name"]),
                    "calories": int(round(float(row["Calories"]))),
                    "protein": round(float(row["ProteinContent"]), 1),
                    "fat": round(float(row["FatContent"]), 1),
                    "carbs": round(float(row["CarbohydrateContent"]), 1),
                    "cuisine": str(row["cuisine"]),
                    "score": round(float(row["score"]), 2),
                }
            )

        return jsonify(
            {
                "success": True,
                "message": f"Found {len(recommendations)} meals from top-ranked matches",
                "nutrition": nutrition,
                "recommendations": recommendations,
            }
        ), 200

    except Exception as e:
        logger.exception(f"Recommendation error: {e}")
        return jsonify({"success": False, "error": str(e)}), 500


if __name__ == "__main__":
    print("\n" + "=" * 70)
    print("CULTURE APP - MEAL RECOMMENDATION API")
    print("=" * 70)

    if load_recipes():
        print(f"\nBackend ready at http://127.0.0.1:{PORT}")
        print("GET  /")
        print("GET  /health")
        print("GET  /api/cuisines")
        print("GET  /api/stats")
        print("POST /api/recommend\n")
        app.run(debug=True, host="0.0.0.0", port=PORT)
    else:
        print("\nFailed to load recipes")
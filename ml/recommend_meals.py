import pandas as pd
import json

def protein_target(weight_kg, goal):
    if goal == "Gain Muscle":
        return round(weight_kg * 2.0)
    if goal == "Lose Weight":
        return round(weight_kg * 1.8)
    return round(weight_kg * 1.4)

def activity_multiplier(activity):
    if activity == "Low":
        return 1.2
    if activity == "Moderate":
        return 1.55
    return 1.725

def estimate_calories(age, weight, height, gender, activity, goal):
    if gender == "Male":
        bmr = 10 * weight + 6.25 * height - 5 * age + 5
    elif gender == "Female":
        bmr = 10 * weight + 6.25 * height - 5 * age - 161
    else:
        bmr = 10 * weight + 6.25 * height - 5 * age - 78

    maintenance = bmr * activity_multiplier(activity)

    if goal == "Lose Weight":
        return round(maintenance - 400)
    if goal == "Gain Muscle":
        return round(maintenance + 300)
    return round(maintenance)

def score_recipe(row, target_calories, target_protein, culture, meal_type):
    score = 0

    recipe_calories = row.get("Calories", 0) or 0
    recipe_protein = row.get("ProteinContent", 0) or 0

    score -= abs(recipe_calories - target_calories / 3) / 20
    score -= abs(recipe_protein - target_protein / 3) / 2

    if str(row.get("cuisine", "")).lower() == culture.lower():
        score += 15

    if str(row.get("meal_type_label", "")).lower() == meal_type.lower():
        score += 10

    if str(row.get("diet_label", "")).lower() == "vegetarian":
        score += 2

    return score

def recommend(df, profile, meal_type="breakfast", top_k=5):
    target_calories = estimate_calories(
        age=profile["age"],
        weight=profile["weight"],
        height=profile["height"],
        gender=profile["gender"],
        activity=profile["activity_level"],
        goal=profile["goal"],
    )
    target_protein = protein_target(profile["weight"], profile["goal"])

    candidates = df.copy()

    culture = profile["culture"].lower()
    candidates = candidates[
        candidates["cuisine"].astype(str).str.lower().isin([culture, "unknown"])
    ]

    candidates = candidates[
        candidates["meal_type_label"].astype(str).str.lower() == meal_type.lower()
    ]

    if len(candidates) < top_k:
        candidates = df.copy()

    candidates["score"] = candidates.apply(
        lambda row: score_recipe(
            row,
            target_calories=target_calories,
            target_protein=target_protein,
            culture=profile["culture"],
            meal_type=meal_type,
        ),
        axis=1,
    )

    return candidates.sort_values("score", ascending=False).head(top_k)

if __name__ == "__main__":
    df = pd.read_csv("recipes_labeled.csv")

    user_profile = {
        "name": "Shaunak",
        "age": 17,
        "height": 175,
        "weight": 68,
        "gender": "Male",
        "goal": "Gain Muscle",
        "culture": "indian",
        "activity_level": "Moderate",
    }

    results = recommend(df, user_profile, meal_type="breakfast", top_k=5)

    cols = ["Name", "Calories", "ProteinContent", "cuisine", "meal_type_label", "score"]
    print(results[cols].to_string(index=False))



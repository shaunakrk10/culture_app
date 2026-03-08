NORMALIZE = {
    "yellow onion": "onions",
    "red onion": "onions",
    "white onion": "onions",
    "sweet onion": "onions",
    "onion": "onions",
    "roma tomato": "tomatoes",
    "cherry tomato": "tomatoes",
    "tomato": "tomatoes",
    "tomatoes": "tomatoes",
    "boneless skinless chicken breast": "chicken",
    "boneless chicken breast": "chicken",
    "chicken breast": "chicken",
    "chicken thighs": "chicken",
    "whole chicken": "chicken",
    "white rice": "rice",
    "brown rice": "rice",
    "basmati rice": "rice",
    "jasmine rice": "rice",
    "rice": "rice",
    "wheat flour": "wheat flour",
    "flour": "wheat flour",
    "olive oil": "oil",
    "vegetable oil": "oil",
    "canola oil": "oil",
    "cooking oil": "oil",
    "garlic cloves": "garlic",
    "garlic clove": "garlic",
    "garlic": "garlic",
    "potato": "potatoes",
    "potatoes": "potatoes",
    "lime": "limes",
    "limes": "limes",
    "lemon": "lemons",
    "lemons": "lemons",
    "milk": "milk",
    "whole milk": "milk",
    "yogurt": "yogurt",
    "greek yogurt": "yogurt",
    "beef": "beef",
    "ground beef": "beef",
    "eggs": "eggs",
    "egg": "eggs",
}

def normalize_ingredient(name: str) -> str:
    text = (name or "").strip().lower()
    if not text:
        return text

    if text in NORMALIZE:
        return NORMALIZE[text]

    # loose matching fallback
    for key, value in NORMALIZE.items():
        if key in text:
            return value

    return text
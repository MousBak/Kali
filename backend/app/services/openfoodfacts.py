import requests
from typing import List, Optional
import time

class OpenFoodFactsSource:
    def __init__(self):
        self.base_url = "https://world.openfoodfacts.org/cgi/search.pl"
        self.product_url = "https://world.openfoodfacts.org/api/v0/product"
        self.user_agent = "KaliApp/1.0 (kali.app) - Android/iOS"

    def search(self, query: str, locale: str = 'fr', limit: int = 20) -> List[dict]:
        params = {
            "search_terms": query,
            # "search_simple": 1, # Removed to allow broader search
            "action": "process",
            "json": 1,
            "page_size": limit,
            "fields": "code,product_name,nutriments,serving_size,image_url,brands,quantity",
            "lc": locale
        }
        headers = {"User-Agent": self.user_agent}
        
        try:
            # Increased timeout to 8 seconds
            resp = requests.get(self.base_url, params=params, headers=headers, timeout=8)
            if resp.status_code == 200:
                data = resp.json()
                return self._normalize_products(data.get('products', []))
        except Exception as e:
            print(f"OFF Search Error: {e}")
            # Fallback to local filtering if OFF fails
            return self._search_fallback(query)
            
        return self._search_fallback(query)

    def _search_fallback(self, query: str) -> List[dict]:
        q = query.lower()
        # Basic offline database for demo/fallback
        FALLBACK_DB = [
            {"id": "fb_1", "name": "Poulet rôti (100g)", "calories": 165, "protein": 31, "carbs": 0, "fat": 3.6},
            {"id": "fb_2", "name": "Riz basmati (100g)", "calories": 130, "protein": 2.7, "carbs": 28, "fat": 0.3},
            {"id": "fb_3", "name": "Pomme (150g)", "calories": 77, "protein": 0.4, "carbs": 20, "fat": 0.2},
            {"id": "fb_4", "name": "Nutella (15g)", "calories": 80, "protein": 1, "carbs": 8, "fat": 4.5},
            {"id": "fb_5", "name": "Coca-Cola (330ml)", "calories": 140, "protein": 0, "carbs": 35, "fat": 0},
            {"id": "fb_6", "name": "Oeuf dur (unité)", "calories": 70, "protein": 6, "carbs": 0.6, "fat": 5},
            {"id": "fb_7", "name": "Avocat", "calories": 160, "protein": 2, "carbs": 9, "fat": 15},
            {"id": "fb_8", "name": "Barilla Spaghetti (100g)", "calories": 359, "protein": 12.5, "carbs": 71.2, "fat": 2.0},
            {"id": "fb_9", "name": "Pain complet", "calories": 250, "protein": 10, "carbs": 45, "fat": 3},
            {"id": "fb_10", "name": "Banane", "calories": 90, "protein": 1, "carbs": 23, "fat": 0.3},
             {"id": "fb_11", "name": "Yaourt Nature", "calories": 60, "protein": 4, "carbs": 5, "fat": 3},
             {"id": "fb_12", "name": "Thon en boîte", "calories": 110, "protein": 25, "carbs": 0, "fat": 1},
        ]
        return [f for f in FALLBACK_DB if q in f["name"].lower()]
        
        return []

    def get_by_barcode(self, barcode: str) -> Optional[dict]:
        # 1. Try local fallback first (always works, no CORS)
        fallback = self._barcode_fallback(barcode)
        if fallback:
            return fallback
        
        # 2. Try Open Food Facts (works on mobile, fails on web due to CORS)
        url = f"{self.product_url}/{barcode}.json"
        headers = {"User-Agent": self.user_agent}
        try:
            resp = requests.get(url, headers=headers, timeout=5)
            if resp.status_code == 200:
                data = resp.json()
                if data.get("status") == 1:
                    return self._normalize_single_product(data["product"])
        except Exception as e:
            print(f"OFF Barcode Error: {e}")
        return None

    def _barcode_fallback(self, barcode: str) -> Optional[dict]:
        """Known barcodes — always works without network."""
        KNOWN_BARCODES = {
            "3017620422003": {"id": "3017620422003", "name": "Nutella", "brand": "Ferrero", "calories": 547.0, "protein": 6.3, "carbs": 57.5, "fat": 31.0, "portion_display": "15g", "source": "fallback"},
            "3017620425035": {"id": "3017620425035", "name": "Nutella B-ready", "brand": "Ferrero", "calories": 506.0, "protein": 9.4, "carbs": 59.2, "fat": 24.8, "portion_display": "22g", "source": "fallback"},
            "5449000000996": {"id": "5449000000996", "name": "Coca-Cola Classic 330ml", "brand": "Coca-Cola", "calories": 42.0, "protein": 0.0, "carbs": 10.6, "fat": 0.0, "portion_display": "330ml", "source": "fallback"},
            "3073781561456": {"id": "3073781561456", "name": "Danette Chocolat", "brand": "Danone", "calories": 107.0, "protein": 3.5, "carbs": 14.0, "fat": 4.0, "portion_display": "125g", "source": "fallback"},
            "3560071097318": {"id": "3560071097318", "name": "Yaourt Nature Bio", "brand": "Carrefour Bio", "calories": 59.0, "protein": 4.2, "carbs": 4.7, "fat": 2.4, "portion_display": "125g", "source": "fallback"},
            "3155251213312": {"id": "3155251213312", "name": "Skyr Nature 0%", "brand": "Lidl", "calories": 66.0, "protein": 11.0, "carbs": 4.2, "fat": 0.2, "portion_display": "150g", "source": "fallback"},
            "8000500310427": {"id": "8000500310427", "name": "Barilla Spaghetti n°5", "brand": "Barilla", "calories": 353.0, "protein": 13.0, "carbs": 70.2, "fat": 1.7, "portion_display": "80g", "source": "fallback"},
            "3281780874976": {"id": "3281780874976", "name": "Fleury Michon Jambon", "brand": "Fleury Michon", "calories": 105.0, "protein": 17.5, "carbs": 0.7, "fat": 3.5, "portion_display": "45g", "source": "fallback"},
        }
        return KNOWN_BARCODES.get(barcode)


    def _normalize_products(self, products: List[dict]) -> List[dict]:
        normalized = []
        for p in products:
            item = self._normalize_single_product(p)
            if item:
                normalized.append(item)
        return normalized

    def _normalize_single_product(self, p: dict) -> Optional[dict]:
        name = p.get("product_name")
        if not name:
            return None
            
        nutriments = p.get("nutriments", {})
        
        # Calories
        kcal = nutriments.get("energy-kcal_100g")
        if kcal is None: kcal = nutriments.get("energy-kcal")
        if kcal is None:
            # Fallback kj
            kj = nutriments.get("energy-kj_100g")
            if kj: kcal = kj / 4.184
        
        if kcal is None: return None # No macros, useless for tracking
        
        return {
            "id": p.get("code", f"off_{int(time.time())}"),
            "name": name,
            "brand": p.get("brands", ""),
            "calories": float(kcal),
            "protein": float(nutriments.get("proteins_100g", 0)),
            "carbs": float(nutriments.get("carbohydrates_100g", 0)),
            "fat": float(nutriments.get("fat_100g", 0)),
            "portion_display": p.get("serving_size", "100g"),
            "image_url": p.get("image_url"),
            "source": "off"
        }

from typing import Dict, List, Optional
import random, time, os

# Try importing Gemini — graceful fallback if not installed
try:
    import google.generativeai as genai
    _GEMINI_KEY = os.getenv("GEMINI_API_KEY", "")
    if _GEMINI_KEY:
        genai.configure(api_key=_GEMINI_KEY)
        _gemini_model = genai.GenerativeModel("gemini-1.5-flash")
    else:
        _gemini_model = None
except ImportError:
    _gemini_model = None


_SYSTEM_PROMPT = """Tu es KALI Coach, un assistant nutritionnel expert et bienveillant intégré dans l'app KALI.
Tu parles toujours en français. Tu es concis, précis et motivant.
Tu adaptes tes conseils au profil et aux objectifs de l'utilisateur.
Tu réponds en markdown léger (gras, listes à puces) pour structurer tes réponses.
Tu ne donnes jamais de conseils médicaux — tu renvoies vers un professionnel si nécessaire.
Limite ta réponse à 200 mots maximum sauf si l'utilisateur demande plus de détails."""


# ─── Fallback responses (when no Gemini key) ──────────────────────────────────
_FALLBACK_RESPONSES: Dict[str, List[str]] = {
    "default": [
        "Je suis KALI Coach ! Pour activer l'IA complète, configurez votre clé Gemini. En attendant, voici un conseil : **mangez 30g de protéines au petit-déjeuner** pour réduire les fringales de 40% dans la journée ! 💪",
        "Conseil du jour : **l'hydratation** est souvent négligée. Visez 35ml/kg de poids corporel par jour. Pour 75kg → **2,6L d'eau**. 💧",
        "**Astuce récupération** : consommez 20-40g de protéines dans les 30min après l'entraînement pour maximiser la synthèse musculaire. 🥩",
        "**Timing des glucides** : concentrez-les autour de l'entraînement (avant et après) pour optimiser performance et composition corporelle. ⚡",
        "Un bon repas équilibré = **25-30% protéines** · **40-45% glucides complexes** · **25-30% lipides sains**. Simple et efficace !",
    ],
    "recette": [
        "🍳 **Bowl Protéiné Express** (5 min)\n- 3 œufs brouillés (18g prot)\n- 150g cottage cheese (15g prot)\n- Tomates cerises + épinards\n- **Total : ~350 kcal · 33g protéines**",
        "🥗 **Salade Saumon-Avocat**\n- 120g saumon (25g prot, Oméga-3)\n- ½ avocat (bonnes graisses)\n- Roquette + quinoa 60g\n- Vinaigrette citron\n- **Total : ~480 kcal · 30g protéines**",
        "🍗 **Wrap Poulet Grillé**\n- 100g blanc de poulet\n- Tortilla complète\n- Guacamole, laitue, tomate\n- **Total : ~420 kcal · 32g protéines**",
    ],
}


def _pick_fallback(message: str) -> str:
    msg_lower = message.lower()
    if any(w in msg_lower for w in ["recette", "manger", "quoi", "idée", "repas", "plat"]):
        return random.choice(_FALLBACK_RESPONSES["recette"])
    return random.choice(_FALLBACK_RESPONSES["default"])


class CoachService:

    async def chat(
        self,
        message: str,
        history: List[Dict],
        profile_context: str = "",
        log_context: str = "",
    ) -> str:
        """Return AI reply — uses Gemini if available, otherwise smart fallback."""

        # Build contextual system prompt
        system = _SYSTEM_PROMPT
        if profile_context:
            system += f"\n\n{profile_context}"
        if log_context:
            system += f"\n{log_context}"

        if _gemini_model:
            return await self._call_gemini(message, history, system)
        else:
            # Smart fallback with slight delay to feel natural
            time.sleep(0.8)
            return _pick_fallback(message)

    async def _call_gemini(
        self,
        message: str,
        history: List[Dict],
        system: str,
    ) -> str:
        try:
            # Build Gemini chat history
            gemini_history = []
            for h in history[-10:]:  # Keep last 10 messages for context
                role = "user" if h["role"] == "user" else "model"
                gemini_history.append({"role": role, "parts": [h["content"]]})

            chat = _gemini_model.start_chat(history=gemini_history)
            # Prepend system context to user message on first or every turn
            full_message = f"[Contexte système: {system}]\n\n{message}" if not history else message
            response = chat.send_message(full_message)
            return response.text
        except Exception as e:
            return f"⚠️ Erreur IA temporaire. Conseil rapide : restez hydraté et mangez vos légumes ! ({e})"

    async def suggest_meal(
        self,
        remaining_calories: int,
        diet_type: str = "omnivore",
    ) -> Dict:
        """Legacy suggest endpoint — returns structured meal suggestion."""
        time.sleep(0.5)
        suggestions = [
            {
                "title": "Bowl Poulet Quinoa",
                "description": "Riche en protéines et fibres, parfait après une séance de sport.",
                "calories": 450,
                "macros": {"protein": 35, "carbs": 40, "fat": 12},
                "ingredients": ["100g blanc de poulet grillé", "80g quinoa cuit", "¼ avocat", "Tomates cerises", "Sauce citron"],
                "instructions": "Griller le poulet avec épices. Disposer quinoa, légumes et poulet dans un bol. Ajouter sauce.",
            },
            {
                "title": "Omelette aux Épinards",
                "description": "Léger et rapide, idéal pour un dîner faible en glucides.",
                "calories": 320,
                "macros": {"protein": 22, "carbs": 5, "fat": 24},
                "ingredients": ["3 œufs", "Épinards frais", "10g fromage râpé", "Champignons"],
                "instructions": "Battre les œufs. Faire revenir champignons et épinards. Verser œufs, cuire à feu doux, ajouter fromage.",
            },
            {
                "title": "Saumon & Patate Douce",
                "description": "Riche en Oméga-3 et glucides complexes pour l'énergie.",
                "calories": 550,
                "macros": {"protein": 30, "carbs": 50, "fat": 20},
                "ingredients": ["Pavé saumon 120g", "1 patate douce rôtie", "Brocolis vapeur", "Aneth + citron"],
                "instructions": "Four 180°C 12min pour le saumon. Servir avec la patate douce et brocolis.",
            },
        ]
        suitable = [s for s in suggestions if s["calories"] <= remaining_calories + 100]
        return random.choice(suitable if suitable else suggestions)


coach_service = CoachService()

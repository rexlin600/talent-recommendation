# The seven occupational dimensions of a portrait, in generation order.
DIMENSION_KEYS = (
    "position_function",
    "industry_company",
    "skill_method",
    "experience",
    "education",
    "credential_language",
    "intent",
)

PROFILE_GENERATOR_VERSION = "portrait-rules-26"
EXPERIENCE_CLASSIFICATION_VERSION = "experience-classification-5"
EXPERIENCE_CLASSIFICATION_MIN_CONFIDENCE = 0.4
EXPERIENCE_CLASSIFICATION_MAX_CANDIDATES = 5
CONFIDENCE_ONLY_EXPERIENCE_CATALOGS = frozenset({"industry", "position"})
RECALL_LABEL_SIGNAL = "recall_label"

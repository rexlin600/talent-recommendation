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

# Display order for the shared occupational dimensions. Risk is derived separately.
DIMENSION_LABELS = {
    "education": "教育经历",
    "intent": "求职意向",
    "industry_company": "行业与企业",
    "position_function": "岗位与职能",
    "experience": "经历与项目",
    "credential_language": "证书与语言",
    "skill_method": "技能与方法",
}

RISK_DIMENSION_LABEL = "风险提示"

PROFILE_GENERATOR_VERSION = "portrait-rules-32"
EXPERIENCE_CLASSIFICATION_VERSION = "experience-classification-5"
EXPERIENCE_CLASSIFICATION_MIN_CONFIDENCE = 0.4
EXPERIENCE_CLASSIFICATION_MAX_CANDIDATES = 5
CONFIDENCE_ONLY_EXPERIENCE_CATALOGS = frozenset({"industry", "position"})
RECALL_LABEL_SIGNAL = "recall_label"

"""Explicit searchable archive fields. Newly added SQL columns never flow into ES implicitly."""

from app.models import resume as tables


def _properties(**groups):
    mappings = {
        "integer": {"type": "integer"},
        "long": {"type": "long"},
        "date": {"type": "date"},
        "keyword": {"type": "keyword", "ignore_above": 512},
        "text": {"type": "text", "analyzer": "smartcn"},
        "name": {
            "type": "text",
            "analyzer": "smartcn",
            "fields": {"exact": {"type": "keyword", "ignore_above": 512}},
        },
        "money": {"type": "scaled_float", "scaling_factor": 100},
        "years": {"type": "scaled_float", "scaling_factor": 10},
    }
    return {
        field: mappings[kind]
        for kind, names in groups.items()
        for field in names.split()
    }


_ROW = _properties(long="id", integer="sort_no")
_DATED = _ROW | _properties(
    date="start_date end_date", integer="is_ongoing start_precision end_precision"
)
_EXPERIENCE = _DATED | _properties(
    long="company_id",
    name="company_name position_title role_name industry_name function_name",
    keyword="position_concept_code industry_concept_code function_concept_code",
    text="responsibilities",
)

# The archive has no independent semantic vectors. Only explicitly adopted evidence
# can enter the talent domain's semantic search.
SECTIONS = {
    "basic": (
        tables.resume_basic,
        _properties(
            long="id",
            name="name current_location current_location_raw",
            keyword="current_city_code",
            integer="gender_code birth_year birth_month birth_day work_start_year "
            "work_start_month work_start_year_inferred total_work_months",
            years="work_duration_years",
            text="self_evaluation",
        ),
    ),
    "educations": (
        tables.resume_education,
        _DATED
        | _properties(
            long="school_id",
            name="school_name major_name degree_name",
            keyword="major_concept_code",
            integer="education_level is_full_time is_unified_admission",
            text="coursework activity_description",
        ),
    ),
    "intents": (
        tables.resume_intent,
        _ROW
        | _properties(
            integer="is_primary expected_job_type salary_period salary_months notice_period_days "
            "night_shift_acceptance rotating_shift_acceptance travel_acceptance "
            "on_site_assignment_acceptance max_travel_days_per_month",
            name="expected_title expected_city expected_city_raw expected_industry expected_function",
            keyword="expected_city_code expected_position_concept_code expected_industry_concept_code "
            "expected_function_concept_code preference salary_currency",
            money="salary_min salary_max",
            text="work_arrangement preference_note salary_text",
            date="available_on reported_on",
        ),
    ),
    "work_experiences": (
        tables.resume_work_experience,
        _EXPERIENCE
        | _properties(
            name="department_name work_city",
            integer="employment_type",
            long="team_size",
            text="work_content work_achievements",
        ),
    ),
    "project_experiences": (
        tables.resume_project_experience,
        _EXPERIENCE
        | _properties(
            long="work_experience_id",
            name="project_name",
            text="project_content project_achievements tech_stack",
        ),
    ),
    "skills": (
        tables.resume_skill,
        _ROW
        | _properties(
            integer="skill_type proficiency_code source_proficiency_code",
            name="skill_name",
            keyword="concept_code",
            years="years_of_experience",
            date="last_used_date",
        ),
    ),
    "awards": (
        tables.resume_award,
        _ROW
        | _properties(
            integer="kind perpetual",
            name="award_name issuer_name",
            date="awarded_on valid_from valid_until",
            text="description credential_scope validity_note",
            long="certificate_id source_certificate_id",
        ),
    ),
    "languages": (
        tables.resume_language,
        _ROW
        | _properties(
            name="language_name ability_name",
            integer="proficiency_code",
            keyword="concept_code",
            text="proficiency_text",
            date="valid_until",
        ),
    ),
    # Never publish a URL, object key or source file name.
    "works": (
        tables.resume_link,
        _ROW | _properties(integer="link_type", text="title"),
    ),
}

RESUME_MAPPING = {
    "dynamic": "strict",
    "properties": {
        **_properties(
            long="tenant_id resume_id talent_id revision generation lexicon_version",
            integer="status channel_code platform_code ingest_method",
            date="confirmed_at updated_at",
            keyword="source_hash source_key",
        ),
        **{
            section: {
                "type": "object" if section == "basic" else "nested",
                "dynamic": "strict",
                "properties": properties,
            }
            for section, (_, properties) in SECTIONS.items()
            if section != "works"
        },
        "works": {"type": "object", "enabled": False},
        "evidence": {"type": "object", "enabled": False},
    },
}

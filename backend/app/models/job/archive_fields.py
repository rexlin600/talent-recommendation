from .job_basic import job_basic
from .job_compensation import job_compensation
from .job_duty import job_duty
from .job_qualification import job_qualification
from .job_work_content import job_work_content

# Only one-row archive chapters belong here. Ordered addresses are queried separately.
JOB_ARCHIVE_FIELD_TABLES = {
    "title": job_basic,
    "title_concept_code": job_basic,
    "source_job_no": job_basic,
    "company_name": job_basic,
    "industry_concept_code": job_basic,
    "employment_type": job_basic,
    "work_mode": job_basic,
    "position_coefficient": job_basic,
    "performance_coefficient": job_basic,
    "job_notes": job_duty,
    "industry_name": job_basic,
    "summary_text": job_duty,
    "responsibilities": job_duty,
    "work_context": job_duty,
    "salary_min": job_compensation,
    "salary_max": job_compensation,
    "salary_currency": job_compensation,
    "salary_period": job_compensation,
    "salary_notes": job_compensation,
    "benefit_notes": job_compensation,
    "benefits": job_compensation,
    "qualification_summary": job_qualification,
    "qualifications": job_qualification,
    "qualification_notes": job_qualification,
    "content_summary": job_work_content,
    "content_items": job_work_content,
    "content_notes": job_work_content,
    "planned_headcount": job_basic,
    "urgency": job_basic,
    "recruitment_purpose": job_basic,
    "expected_start_date": job_basic,
}

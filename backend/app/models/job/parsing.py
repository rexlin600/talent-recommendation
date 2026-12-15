"""Job-domain names for the common parsing tables."""

from app.models.parsing import domain_snapshot, parse_task

job_parse_task = parse_task
job_parse_snapshot = domain_snapshot("job_id")

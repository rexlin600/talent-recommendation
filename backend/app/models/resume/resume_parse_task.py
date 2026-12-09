from app.models.parsing import domain_snapshot

# The résumé API exposes execution attempts, not submission batches.
resume_parse_task = domain_snapshot("resume_id")

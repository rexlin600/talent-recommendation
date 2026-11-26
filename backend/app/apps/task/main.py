from pathlib import Path
from tempfile import TemporaryDirectory

from pyxxl.executor import JobHandler

from app.apps.task.jobs.smoke_job import smoke_job
from app.core.config import Settings
from app.core.task.xxl_job import run_executor
from app.exception.errors import MissingSetting


def main() -> None:
    handler = JobHandler()
    handler.register(name="talentRecommendationSmoke")(smoke_job)
    try:
        with TemporaryDirectory(prefix="talent-xxl-job-") as log_dir:
            run_executor(Settings(), Path(log_dir), handler=handler)
    except MissingSetting as error:
        raise SystemExit(str(error)) from None


if __name__ == "__main__":
    main()

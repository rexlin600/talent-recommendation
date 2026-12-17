"""Gate automatic dispatch of the local group without changing saved schedules."""

import sys
from pathlib import Path
from zipfile import ZipFile

PREFIX = "BOOT-INF/classes/mapper/"
INFO = "business/XxlJobInfoMapper.xml"

# XXL-JOB saves heartbeats and refreshes the routing list on different threads.
# The session lock also disappears on worker death, before stale rows expire.
READY = """
        <bind name="localApp" value="@java.lang.System@getenv('XXL_JOB_APP_NAME')" />
        AND EXISTS (
            SELECT 1 FROM xxl_job_group g
            WHERE g.id = t.job_group AND (
                g.app_name != #{localApp} OR g.address_type != 0 OR EXISTS (
                    SELECT 1 FROM xxl_job_registry r
                    WHERE r.registry_group = 'EXECUTOR'
                      AND r.registry_key = g.app_name
                      AND r.registry_value = g.address_list
                      AND r.update_time > UTC_TIMESTAMP() - INTERVAL 30 SECOND
                      AND IS_USED_LOCK(SHA2(CONCAT('tr:task:', g.app_name, ':', r.registry_value), 256)) IS NOT NULL
                )
            )
        )
"""


def filter_schedule(xml: str) -> str:
    start = xml.index('<select id="scheduleJobQuery"')
    end = xml.index("</select>", start)
    select = xml[start:end]
    anchor = "WHERE t.trigger_status = 1"
    if select.count(anchor) != 1:
        raise ValueError("Unexpected XXL-JOB schedule query")
    return xml[:start] + select.replace(anchor, anchor + READY) + xml[end:]


def prepare(source: Path, destination: Path) -> None:
    with ZipFile(source) as jar:
        # Keep all other upstream mappings intact, including the admin UI.
        schedule = filter_schedule(jar.read(PREFIX + INFO).decode())
        for name in jar.namelist():
            if name.startswith(PREFIX) and name.endswith("Mapper.xml"):
                relative = name.removeprefix(PREFIX)
                target = destination / relative
                target.parent.mkdir(parents=True, exist_ok=True)
                target.write_bytes(
                    schedule.encode() if relative == INFO else jar.read(name)
                )


if __name__ == "__main__":
    prepare(*map(Path, sys.argv[1:]))

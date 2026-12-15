"""Apply the local XXL-JOB login and session-expiry changes to upstream templates."""

import re
import sys
from pathlib import Path
from zipfile import ZipFile

archive_path, output_dir = map(Path, sys.argv[1:])

template = "framework/base/login.ftl"
common = "framework/common/common.macro.ftl"
with ZipFile(archive_path) as archive:
    original = archive.read(f"BOOT-INF/classes/templates/{template}").decode("utf-8")
    common_template = archive.read(f"BOOT-INF/classes/templates/{common}").decode("utf-8")

# The server accepts the full password. Remove the limits in the login input and validator.
input_limit = r'(<input\b[^>]*\bname="password"[^>]*?)\s+maxlength="20"(?=[^>]*>)'
validator_limit = (
    r'(\bpassword\s*:\s*\{\s*required\s*:\s*true\s*,\s*minlength\s*:\s*4)'
    r',\s*maxlength\s*:\s*20'
)
patched, input_count = re.subn(input_limit, r"\1", original)
patched, validator_count = re.subn(validator_limit, r"\1", patched)
if (input_count, validator_count) != (1, 1):
    raise RuntimeError("Expected the XXL-JOB login input and validator to each limit passwords to 20 characters")

anchor = "\tvar I18n = ${I18nUtil.getMultString()};\n"
if common_template.count(anchor) != 1:
    raise RuntimeError("Expected the common XXL-JOB script block")
session_expiry = """
$(document).ajaxComplete(function (_event, xhr, settings) {
    if (settings.crossDomain) return;

    const response = xhr.responseJSON;
    const prefix = 'com.xxl.sso.core.exception.XxlSsoException: not login for path:';
    if (response && response.code === 500 && typeof response.msg === 'string' && response.msg.startsWith(prefix)) {
        window.top.location.replace(base_url + '/auth/login');
    }
});
"""
common_template = common_template.replace(anchor, anchor + session_expiry, 1)

for name, content in ((template, patched), (common, common_template)):
    destination = output_dir / name
    destination.parent.mkdir(parents=True, exist_ok=True)
    destination.write_text(content, encoding="utf-8")

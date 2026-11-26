from pathlib import PurePosixPath


def upload_name(value):
    name = PurePosixPath((value or "").replace("\\", "/")).name
    return "".join(char for char in name if char.isprintable()).strip()[:256] or "未命名文件"

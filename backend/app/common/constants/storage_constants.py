from alibabacloud_oss_v2.exceptions import BaseError as OssError
from botocore.exceptions import BotoCoreError, ClientError

DOWNLOAD_CHUNK_SIZE = 256 * 1024
OBJECT_STORAGE_ERRORS = (OssError, BotoCoreError, ClientError, OSError)

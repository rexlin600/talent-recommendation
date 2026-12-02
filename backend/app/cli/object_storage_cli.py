from functools import cached_property

import alibabacloud_oss_v2 as oss
from alibabacloud_oss_v2.exceptions import (
    OperationError,
    ServiceError,
)
from botocore.exceptions import ClientError

from app.core.config import Settings
from app.core.storage.minio import create_minio
from app.core.storage.oss import create_oss
from app.exception.errors import MissingSetting


def _client(settings: Settings):
    if settings.object_store_bucket is None:
        raise MissingSetting("OBJECT_STORE_BUCKET")
    if settings.object_store_access_key_id is None:
        raise MissingSetting("OBJECT_STORE_ACCESS_KEY_ID")
    if settings.object_store_access_key_secret is None:
        raise MissingSetting("OBJECT_STORE_ACCESS_KEY_SECRET")

    access_key_id = settings.object_store_access_key_id.get_secret_value()
    access_key_secret = settings.object_store_access_key_secret.get_secret_value()
    token = settings.object_store_security_token
    security_token = token.get_secret_value() if token else None
    factory = create_oss if settings.object_store_provider == "oss" else create_minio
    return factory(settings, access_key_id, access_key_secret, security_token)


class ObjectStore:
    def __init__(self, settings: Settings):
        self.settings = settings
        self.bucket = settings.object_store_bucket
        self.oss = settings.object_store_provider == "oss"

    @cached_property
    def client(self):
        return _client(self.settings)

    def check(self):
        if self.oss:
            return self.client.head_bucket(oss.HeadBucketRequest(bucket=self.bucket))
        return self.client.head_bucket(Bucket=self.bucket)

    def put(self, key, body, size):
        if self.oss:
            self.client.put_object(
                oss.PutObjectRequest(
                    bucket=self.bucket, key=key, body=body, content_length=size
                )
            )
        else:
            self.client.put_object(
                Bucket=self.bucket, Key=key, Body=body, ContentLength=size
            )

    def read(self, key, limit):
        with self.open(key) as body:
            return body.read(limit)

    def open(self, key):
        if self.oss:
            try:
                return self.client.get_object(
                    oss.GetObjectRequest(bucket=self.bucket, key=key)
                ).body
            except OperationError as exc:
                cause = exc.unwrap()
                if isinstance(cause, ServiceError) and cause.status_code == 404:
                    raise FileNotFoundError from None
                raise
        try:
            return self.client.get_object(Bucket=self.bucket, Key=key)["Body"]
        except ClientError as exc:
            if exc.response.get("ResponseMetadata", {}).get("HTTPStatusCode") == 404:
                raise FileNotFoundError from None
            raise

    def put_stream(self, key, body, size):
        if self.oss:
            self.client.uploader().upload_from(
                oss.PutObjectRequest(bucket=self.bucket, key=key, content_length=size),
                body,
            )
        else:
            self.client.upload_fileobj(body, self.bucket, key)

    def exists(self, key) -> bool:
        try:
            if self.oss:
                self.client.head_object(
                    oss.HeadObjectRequest(bucket=self.bucket, key=key)
                )
            else:
                self.client.head_object(Bucket=self.bucket, Key=key)
        except OperationError as exc:
            cause = exc.unwrap()
            if isinstance(cause, ServiceError) and cause.status_code == 404:
                return False
            raise
        except ClientError as exc:
            if exc.response.get("ResponseMetadata", {}).get("HTTPStatusCode") == 404:
                return False
            raise
        return True

    def delete(self, key):
        if self.oss:
            self.client.delete_object(
                oss.DeleteObjectRequest(bucket=self.bucket, key=key)
            )
        else:
            self.client.delete_object(Bucket=self.bucket, Key=key)

    def list_resume_objects(self, prefix, *, after=None):
        if self.oss:
            paginator = self.client.list_objects_v2_paginator()
            pages = paginator.iter_page(
                oss.ListObjectsV2Request(
                    bucket=self.bucket, prefix=prefix, start_after=after
                )
            )
            for page in pages:
                for entry in page.contents or ():
                    yield entry.key, entry.last_modified
        else:
            options = {"StartAfter": after} if after else {}
            pages = self.client.get_paginator("list_objects_v2").paginate(
                Bucket=self.bucket, Prefix=prefix, **options
            )
            for page in pages:
                for entry in page.get("Contents", ()):
                    yield entry["Key"], entry["LastModified"]

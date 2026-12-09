"""Encrypted résumé contacts embedded in the corresponding primary archive row."""

from sqlalchemy import func, or_, select

from app.models.resume import resume_basic


def _entry(row, resume_id):
    return {
        **row,
        "id": int(row["id"]),
        "resume_id": resume_id,
        "value_cipher": bytes.fromhex(row["value_cipher"]),
        "value_hash": bytes.fromhex(row["value_hash"]),
    }


def unpack_resume_contacts(raw_entries, resume_id):
    return sorted(
        (_entry(item, resume_id) for item in (raw_entries or [])),
        key=lambda row: (row["sort_no"], row["id"]),
    )


def resume_contact_rows(connection, resume_id):
    basic = resume_basic.c
    entries = connection.scalar(
        select(basic.contact_entries).where(
            basic.resume_id == resume_id, basic.is_deleted == 0
        )
    )
    return unpack_resume_contacts(entries, resume_id)


def resume_contacts_by_id(connection, ids):
    keys = {int(entry) for entry in ids if entry is not None}
    if not keys:
        return {}
    basic = resume_basic.c
    matches = [
        func.json_contains(basic.contact_entries, func.json_object("id", str(key))) == 1
        for key in sorted(keys)
    ]
    rows = connection.execute(
        select(basic.resume_id, basic.contact_entries)
        .where(basic.is_deleted == 0, or_(*matches))
    )
    result = {}
    for owner, entries in rows:
        for item in unpack_resume_contacts(entries, owner):
            if item["id"] in keys:
                if item["id"] in result:
                    raise RuntimeError("Duplicate résumé contact reference")
                result[item["id"]] = item
    return result


def phone_hash_matches(column, value):
    return func.json_contains(
        column,
        func.json_object("contact_type", 1, "key_version", 1, "value_hash", value.hex().upper()),
    ) == 1


def pack_resume_contacts(old_rows, next_sequence, contacts, crypto, normalize, resume_id):
    """Preserve exact ciphertext, key version and prior reference for unchanged contacts."""
    existing = {
        (item["contact_type"], crypto.decrypt(item["value_cipher"], b"contact:").decode()): item
        for item in old_rows
    }
    entries = []
    for position, item in enumerate(contacts):
        previous = existing.pop((item.contact_type, item.value), None)
        if previous is not None:
            identifier = previous["id"]
            cipher = previous["value_cipher"]
            digest = previous["value_hash"]
            version = previous["key_version"]
        else:
            next_sequence += 1
            if not 0 < next_sequence < (1 << 20) or not 0 < resume_id < (1 << 43):
                raise OverflowError("Résumé contact identifier space exhausted")
            # The previous table used positive ids. A disjoint, per-résumé monotonic
            # range avoids collisions with legacy talent or identity references.
            identifier = -((resume_id << 20) | next_sequence)
            cipher = crypto.encrypt_contact(item.value)
            digest = crypto.contact_hash(item.contact_type, normalize(item) or item.value)
            version = 1
        entries.append(
            {
                "id": str(identifier),
                "sort_no": position,
                "contact_type": item.contact_type,
                "value_cipher": cipher.hex().upper(),
                "value_hash": digest.hex().upper(),
                "key_version": version,
            }
        )
    return entries, next_sequence

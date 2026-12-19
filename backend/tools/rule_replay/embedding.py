"""CPU-only ONNX encoder for an explicitly supplied local BGE Chinese snapshot."""

from collections import Counter
from hashlib import sha256
from itertools import batched

from app.core.vector.local_bge import Encoder as LocalEncoder
from app.core.vector.local_bge import query_input


class Encoder(LocalEncoder):
    def __init__(self, weights):
        super().__init__(weights)
        self.rows = {}
        self.stats = Counter()

    def fingerprint(self):
        """Only an aggregate hash leaves this process, never a résumé vector."""
        result = sha256(self.model.encode())
        for key in sorted(self.rows):
            result.update(key.encode())
            result.update(self.np.asarray(self.rows[key], dtype="<f4").tobytes())
        return result.hexdigest()

    def __call__(self, settings, domain, texts):
        source = [query_input(domain, s) for s in texts]
        keys = [sha256(s.encode()).hexdigest() for s in source]
        unseen = {k: s for k, s in zip(keys, source, strict=True) if k not in self.rows}
        self.stats["requested"] += len(keys)
        self.stats["unique_misses"] += len(unseen)
        for batch in batched(sorted(unseen, key=lambda k: (len(unseen[k]), k)), 12):
            values, truncated = self.batch([unseen[k] for k in batch])
            self.stats["token_limit"] += truncated
            self.rows.update(zip(batch, values, strict=True))
        return [self.rows[k].tolist() for k in keys]

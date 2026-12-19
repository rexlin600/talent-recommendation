"""Optional local BGE encoder shared by publication, D2 and local corpus diagnostics."""

from functools import lru_cache
from hashlib import file_digest
from itertools import batched
from threading import Lock

from .schema import VectorError

_WEIGHTS = "49277b15e898b5cd50f87f13f677609a9cdde71d24fa8817477ca50076bf13ef"
_TOKENIZER = "7dfbf1966ebf99d471c3796e9b457329d2b2182b817e144f1e904b957745c839"
_LOAD = Lock()


def query_input(domain, text):
    return ("为这个句子生成表示以用于检索相关文章：" if domain == "job" else "") + text


def _check(path, expected):
    with path.open("rb") as f:
        if file_digest(f, "sha256").hexdigest() != expected:
            raise VectorError("本地 BGE 权重或分词器版本不符，请核对文件摘要。")


class Encoder:
    def __init__(self, directory):
        import numpy as np
        import onnxruntime as ort
        from tokenizers import Tokenizer

        model = directory / "model_quantized.onnx"
        tokenizer = directory / "tokenizer.json"
        _check(model, _WEIGHTS)
        _check(tokenizer, _TOKENIZER)
        self.model = _WEIGHTS
        self.np = np
        self.tokenizer = Tokenizer.from_file(str(tokenizer))
        self.tokenizer.enable_truncation(max_length=512)
        self.tokenizer.enable_padding()
        options = ort.SessionOptions()
        options.intra_op_num_threads = 4
        options.inter_op_num_threads = 1
        self.engine = ort.InferenceSession(
            str(model), sess_options=options, providers=["CPUExecutionProvider"]
        )
        if self.engine.get_outputs()[0].shape[-1] != 1024:
            raise VectorError("本地 BGE 模型输出维度必须为 1024。")

    def batch(self, texts):
        np = self.np
        tokens = self.tokenizer.encode_batch(texts)
        inputs = {
            key: np.array([getattr(seq, field) for seq in tokens], dtype=np.int64)
            for key, field in (
                ("input_ids", "ids"),
                ("attention_mask", "attention_mask"),
                ("token_type_ids", "type_ids"),
            )
        }
        values = self.engine.run(["last_hidden_state"], inputs)[0][:, 0, :].copy()
        values /= np.linalg.norm(values, axis=1, keepdims=True)
        return values, sum(bool(r.overflowing) for r in tokens)


@lru_cache(maxsize=1)
def _encoder(directory):
    return Encoder(directory)


def encode(settings, domain, texts):
    if settings.dashscope_embedding_dimension != 1024:
        raise VectorError("启用本地 BGE 时向量维度必须为 1024。")
    try:
        # Avoid loading the same weights twice on concurrent cold requests.
        with _LOAD:
            encoder = _encoder(settings.vector_local_bge_dir)
        for group in batched(texts, 96):
            ordered = sorted(range(len(group)), key=lambda i: len(group[i]))
            result = [None] * len(group)
            for indices in batched(ordered, 12):
                values, _ = encoder.batch(
                    [query_input(domain, group[i]) for i in indices]
                )
                for i, row in zip(indices, values, strict=True):
                    result[i] = row.tolist()
            yield from result
    except (OSError, ImportError) as exc:
        raise VectorError("请检查本地 BGE 文件和 local-vector 可选依赖。") from exc

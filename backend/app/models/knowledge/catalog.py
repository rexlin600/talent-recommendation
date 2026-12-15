"""Knowledge catalog definitions and mapping subject types."""

from dataclasses import dataclass

from sqlalchemy import Table

from .kb_certificate import kb_certificate
from .kb_company import kb_company
from .kb_function import kb_function
from .kb_industry import kb_industry
from .kb_language import kb_language
from .kb_major import kb_major
from .kb_position import kb_position
from .kb_region import kb_region
from .kb_school import kb_school
from .kb_skill import kb_skill


@dataclass(frozen=True)
class Catalog:
    """标准词库映射。列名取自库表定义，限定字段用于区分同名词条。"""

    table: Table  # 词库实体，各类查询共用相同的列定义。
    reference: str  # 对外引用列，使用编码或内部 ID。
    label: str  # 词条展示名所在列。
    qualifier: str | None = None  # 区分同名词条的限定列。

    @property
    def name(self) -> str:
        return self.table.name


CATALOGS = {
    "region": Catalog(kb_region, "region_code", "region_name"),
    "school": Catalog(kb_school, "id", "school_name"),
    "major": Catalog(kb_major, "major_code", "major_name", "catalog_kind"),
    "company": Catalog(kb_company, "id", "company_name"),
    "position": Catalog(kb_position, "concept_code", "concept_name"),
    "industry": Catalog(kb_industry, "concept_code", "concept_name"),
    "function": Catalog(kb_function, "concept_code", "concept_name"),
    "skill": Catalog(kb_skill, "concept_code", "concept_name", "skill_kind"),
    "language": Catalog(kb_language, "concept_code", "concept_name"),
    "certificate": Catalog(kb_certificate, "id", "certificate_name", "issuer_name"),
}


RESUME_MAPPING_SUBJECT = "resume"
TALENT_MAPPING_SUBJECT = "talent"
JOB_MAPPING_SUBJECT = "job"

_SUBJECT_TYPE_COMMENT = "业务对象类型，resume 简历、talent 人才画像、job 岗位画像"
_CATALOG_COMMENT = (
    "词库类型，school 院校、major 专业、company 企业、position 职位、"
    "industry 行业、function 职能、skill 技能、language 语言、certificate 证书资质、"
    "region 地区"
)


HIERARCHIES = {
    "position",
    "skill",
    "industry",
    "region",
    "language",
    "major",
    "function",
}


# Foreign directories are explicit. Neither shared industry nor shared parent means
# that two roles are interchangeable.
def relation_fields(catalog: str) -> dict[str, tuple[str, str]]:
    columns = CATALOGS[catalog].table.c
    fields = {}
    if "standard_code" in columns:
        fields["standard_code"] = "EQUIVALENT", catalog
    if "related_json" in columns:
        fields["related_json"] = "RELATED", catalog
    if catalog in HIERARCHIES:
        fields["parent_code"] = "BROADER", catalog
    if catalog in ("position", "certificate", "company"):
        fields["industry_json"] = "INDUSTRY_OF", "industry"
    if catalog == "skill":
        fields["implies_json"] = "IMPLIES", "skill"
    return fields

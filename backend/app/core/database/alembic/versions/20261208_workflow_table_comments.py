"""Document the common export, operation log and knowledge mapping tables."""

import re

from alembic import op
from sqlalchemy import String, inspect

revision = "20261208_workflow_table_comments"
down_revision = "20261207_resume_simplify"
branch_labels = None
depends_on = None

_COMMENTS = {
    "sys_export": (
        "跨业务域异步导出任务",
        {
            "id": "主键",
            "domain": "业务域 resume 简历，预留 job 职位、talent 人才",
            "kind": "导出格式 xlsx Excel 表格、zip 原件压缩包",
            "status": "任务状态 pending 待执行、running 执行中、ready 已生成、failed 失败",
            "retry_of": "原导出任务 ID",
            "item_count": "导出条目数",
            "locked_by": "领取任务的租约令牌",
            "lease_expire_at": "租约到期时间",
            "file_id": "导出产物的对象存储键",
            "size_bytes": "导出产物字节数",
            "finished_at": "任务结束时间",
            "error_message": "失败说明",
            "created_by": "申请人",
            "created_at": "申请时间",
            "updated_at": "最近更新时间",
        },
    ),
    "sys_export_item": (
        "导出任务的有序输入清单",
        {
            "id": "主键",
            "export_id": "导出任务 ID",
            "ordinal": "导出顺序 从 1 开始",
            "subject_id": "所属业务域内的对象 ID",
            "payload_cipher": "受理时固定的结构化资料密文",
            "file_id": "原件文件 ID",
            "file_name": "原件名称",
        },
    ),
    "sys_operation_log": (
        "跨业务域操作日志",
        {
            "id": "主键",
            "domain": "业务域 resume 简历，预留 job 职位、talent 人才",
            "subject_id": "所属业务域内的对象 ID",
            "action": "操作动作名称，如修改简历资料、确认档案并归属人才",
            "reason": "操作原因",
            "created_by": "操作人",
            "created_at": "操作时间",
        },
    ),
    "kb_mapping_review": (
        "知识库词条映射审核决定及幂等回执",
        {
            "id": "主键",
            "subject_type": "业务对象类型，当前为 resume 简历，预留 job 职位与 talent 人才",
            "request_key": "按业务对象类型去重的请求 UUID",
            "request_hash": "审核请求参数的 SHA-256 摘要",
            "catalog": "词库类型，school 院校、major 专业、company 企业、position "
            "职位、industry 行业、function 职能、skill 技能、language "
            "语言、certificate 证书资质",
            "action": "审核动作，bind 绑定已有词条、create 新增并绑定、ignore 忽略、defer 暂缓",
            "reason": "脱敏审核理由",
            "result": "审核回执、所选出现项及别名发布选项",
            "created_by": "审核操作人",
            "created_at": "创建时间",
        },
    ),
    "kb_mapping_occurrence": (
        "知识库词条映射出现项及其来源和处理状态",
        {
            "id": "主键",
            "subject_type": "业务对象类型，当前为 resume 简历，预留 job 职位与 talent 人才",
            "subject_id": "所属业务对象 ID",
            "path": "标准引用字段路径，包含记录序号",
            "source_field": "原值字段路径，用于定位证据",
            "parse_task_id": "来源解析任务 ID",
            "catalog": "词库类型，school 院校、major 专业、company 企业、position "
            "职位、industry 行业、function 职能、skill 技能、language "
            "语言、certificate 证书资质",
            "original": "脱敏原词",
            "term_key": "原词规范化键，用于分组和检索",
            "qualifiers": "词条适用限定，如学历层次、技能类型或发证机构",
            "context": "来源字段的脱敏上下文",
            "status": "处理状态，pending 待审、deferred 暂缓、ignored 忽略、mapped "
            "已映射",
            "reference": "命中的词条编码或 ID",
            "candidate_name": "候选人显示名称，经脱敏处理",
            "review_id": "关联的人工审核决定 ID",
            "source_hash": "来源字段、词库、原词、限定和上下文的 SHA-256 摘要，旧数据可为空",
            "is_active": "记录有效标记，1 当前活动、0 历史记录",
            "active_key": "活动行取 1，历史行取 NULL，保证同一对象的同一路径最多一条活动记录",
            "created_at": "创建时间",
        },
    ),
}


_COLUMN_COMMENT = re.compile(r" COMMENT '(?:\\.|''|[^'\\])*'$")


def _set_comments(*, enabled: bool) -> None:
    connection = op.get_bind()
    inspector = inspect(connection)
    quote = connection.dialect.identifier_preparer.quote_identifier
    compiler = connection.dialect.statement_compiler(connection.dialect, None)
    statements = []

    def literal(value: str) -> str:
        return compiler.render_literal_value(value, String())

    for name, (table_comment, column_comments) in _COMMENTS.items():
        table_name = quote(name)
        existing = {
            col["name"]: col.get("comment") or "" for col in inspector.get_columns(name)
        }
        # 20261207 creates these tables from application metadata. A fresh build
        # can already contain the evidence pointer introduced by 20261220.
        if name == "kb_mapping_occurrence":
            existing.pop("source_resume_id", None)
        if set(existing) != set(column_comments):
            raise RuntimeError(f"Unexpected columns on {name} while updating comments")

        create_sql = connection.exec_driver_sql(
            f"SHOW CREATE TABLE {table_name}"
        ).one()[1]
        definitions = {
            line.split("`", 2)[1]: line.strip().removesuffix(",")
            for line in create_sql.splitlines()
            if line.startswith("  `")
        }
        changes = []
        for column, comment in column_comments.items():
            target = comment if enabled else ""
            if existing[column] == target:
                continue
            # MODIFY needs the complete definition, including generated expressions,
            # collation, defaults, ON UPDATE and AUTO_INCREMENT.
            definition = definitions[column]
            if existing[column]:
                definition, count = _COLUMN_COMMENT.subn("", definition)
                if count != 1:
                    raise RuntimeError(
                        f"Could not isolate the existing comment on {name}.{column}"
                    )
            if target:
                definition += f" COMMENT {literal(target)}"
            changes.append(f"MODIFY COLUMN {definition}")

        target_table_comment = table_comment if enabled else ""
        if (inspector.get_table_comment(name)["text"] or "") != target_table_comment:
            changes.append(f"COMMENT = {literal(target_table_comment)}")
        if changes:
            statements.append(f"ALTER TABLE {table_name} " + ", ".join(changes))

    for statement in statements:
        connection.exec_driver_sql(statement)


def upgrade() -> None:
    _set_comments(enabled=True)


def downgrade() -> None:
    _set_comments(enabled=False)

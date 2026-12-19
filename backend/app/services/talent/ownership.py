"""Talent ownership actions that share the current résumé archive transaction helpers."""

from app.common.enums.resume_enums import ResumeStatus
from app.common.enums.talent_enums import BindingMethod
from app.common.util.database_util import (
    database_now,
)
from app.common.util.resume_profile_util import (
    has_candidate_name,
    redact_resume_text,
)
from app.dao.resume.archive import ResumeDAO
from app.dao.talent import construction
from app.dao.talent.profile import (
    refresh_resume_portrait_knowledge,
)
from app.exception.error_codes import ErrorCode
from app.exception.errors import BusinessError
from app.exception.resume_errors import resume_conflict, resume_not_found
from app.schemas.resume.request import (
    CreateLinkedTalent,
    IdentityMatchPermission,
    LinkTalent,
    ResumeAction,
)
from app.schemas.resume.response import (
    ResumeDetail,
)
from app.services.talent.matching import (
    RULE_VERSION,
    lock_identity_changes,
)


class ResumeOwnershipActions:
    """Explicit talent operations composed into the résumé archive service."""

    def recheck_talent(self, resume_id: str, body: ResumeAction) -> ResumeDetail:
        """基于解析成功且未关联人才的简历重新计算人才候选。"""
        with construction.matching_transaction(self.engine) as connection:
            dao = ResumeDAO(connection)
            row = self._edit(dao, resume_id, body.expected_revision)
            if row["status"] != ResumeStatus.PARSED:
                raise resume_conflict("当前简历不能重新匹配人才")
            if not row["identity_match_allowed"]:
                raise resume_conflict("请先登记身份比对许可")
            if construction.current_binding(connection, row["id"]):
                raise resume_conflict("简历已有归属，请使用更改归属")
            profile = self.current_profile(dao, row)
            if profile is None or not has_candidate_name(profile):
                raise BusinessError(
                    ErrorCode.INVALID_REQUEST, "请先保存可供核对的简历资料和姓名"
                )
            if not self._rematch_unassigned(dao, row, profile, reason=body.reason):
                self._advance(connection, row)
            self._log(connection, row["id"], "复查人才归属", body.reason)
            return self._result(dao, row["id"])

    def _rematch_unassigned(
        self, dao, row, profile, *, reason, confirm_work=False, backfill_task_id=None
    ) -> bool:
        """The caller holds an unassigned résumé lock. Only a match writes the revision."""
        if not row["identity_match_allowed"]:
            return False
        connection = dao.connection
        verified, auto_eligible = self._current_identity_input(dao, row, profile)
        old = lock_identity_changes(connection, row, self.crypto, verified)
        decision, owners = self._locked_decision(
            connection, row, verified, auto_eligible=auto_eligible
        )
        if not decision.outcome:
            construction.refresh_candidates(
                connection, row["id"], decision.candidates, RULE_VERSION, self.actor
            )
            return False
        self._confirm_ownership(
            dao,
            row,
            verified,
            owners.get(decision.talent_id),
            old,
            method=BindingMethod.AUTOMATIC,
            reason=reason,
            now=database_now(connection),
            decision=decision,
            confirm_work=confirm_work,
            backfill_task_id=backfill_task_id,
        )
        return True

    def set_identity_match_permission(
        self, resume_id: str, body: IdentityMatchPermission
    ) -> ResumeDetail:
        """设置身份匹配许可，并在许可撤销后清理待审匹配。"""
        with construction.matching_transaction(self.engine) as connection:
            dao = ResumeDAO(connection)
            row = self._edit(dao, resume_id, body.expected_revision)
            if bool(row["identity_match_allowed"]) == body.allowed:
                return self._result(dao, row["id"])
            if row["status"] == ResumeStatus.PARSING and body.allowed:
                raise resume_conflict("解析完成后可变更身份比对许可")
            binding = construction.current_binding(connection, row["id"])
            profile = (
                self.current_profile(dao, row) if binding and body.allowed else None
            )
            old = lock_identity_changes(
                connection, row, self.crypto, profile, allowed=body.allowed
            )
            owner_id = (
                binding["talent_id"]
                if binding and row["confirmed_at"] is not None
                else None
            )
            if owner_id is not None:
                construction.lock_talents(connection, [owner_id])
            self._sync_source_identity(dao, row, owner_id, old, allowed=body.allowed)
            if not body.allowed:
                construction.expire_candidates(connection, row["id"], None, self.actor)
            self._advance(connection, row, identity_match_allowed=body.allowed)
            self._log(
                connection,
                row["id"],
                "登记身份比对许可" if body.allowed else "撤回身份比对许可",
                body.reason,
            )
            return self._result(dao, row["id"])

    def link_talent(
        self, resume_id: str, body: LinkTalent | CreateLinkedTalent
    ) -> ResumeDetail:
        """在同一事务中更新已确认简历的人才归属及派生事实。"""
        with construction.matching_transaction(self.engine) as connection:
            dao = ResumeDAO(connection)
            row = self._edit(dao, resume_id, body.expected_revision)
            if row["status"] != ResumeStatus.PARSED or row["confirmed_at"] is None:
                raise resume_conflict("简历入库后才可关联人才")
            binding = construction.current_binding(connection, row["id"])
            creating = isinstance(body, CreateLinkedTalent)
            if not creating and binding and binding["talent_id"] == int(body.talent_id):
                return self._result(dao, row["id"])
            profile = self.current_profile(dao, row)
            if creating and (profile is None or not has_candidate_name(profile)):
                raise BusinessError(ErrorCode.INVALID_REQUEST, "新建人才前请先填写姓名")
            old = lock_identity_changes(connection, row, self.crypto, profile)
            new_talent_id = (
                construction.create_talent(connection, self.actor)
                if creating
                else int(body.talent_id)
            )
            ids = [new_talent_id] + ([binding["talent_id"]] if binding else [])
            owners = construction.lock_talents(connection, ids)
            if new_talent_id not in owners or not owners[new_talent_id]["available"]:
                raise resume_not_found("人才不存在或已经停用")
            if binding:
                construction.close_binding(connection, binding["id"], self.actor)
            construction.add_binding(
                connection,
                row["id"],
                new_talent_id,
                BindingMethod.MANUAL,
                {
                    "outcome": "new" if creating else "existing",
                    "reason": redact_resume_text(body.reason),
                },
                self.actor,
            )
            self._sync_source_identity(
                dao, row, new_talent_id, old, allowed=row["identity_match_allowed"]
            )
            for owner in owners.values():
                self._refresh_owner(dao, owner)
            self._advance(connection, row)
            refresh_resume_portrait_knowledge(
                connection,
                row["id"],
                contacts=profile.contacts if profile else (),
                candidate_name=profile.basic.name if profile else None,
            )
            action = "新建人才并关联简历" if creating else "人工关联人才"
            self._log(connection, row["id"], action, body.reason)
            return self._result(dao, row["id"])

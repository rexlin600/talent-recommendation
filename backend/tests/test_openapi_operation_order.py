"""Route declarations and the API reference preserve domain CRUD order."""

from unittest import TestCase

from app.apps.web.api.job.routes import router as jobs
from app.apps.web.api.job_portrait.routes import router as job_portraits
from app.apps.web.api.knowledge.management.routes import router as knowledge_management
from app.apps.web.api.knowledge.operations.routes import router as knowledge_operations
from app.apps.web.api.parsing.routes import router as parsing
from app.apps.web.api.recommendation.routes import router as recommendations
from app.apps.web.api.resume.routes import router as resumes
from app.apps.web.api.talent.ownership import router as ownership
from app.apps.web.api.talent.routes import router as talents
from app.apps.web.api.talent_portrait.fact_review import router as talent_fact_reviews
from app.apps.web.api.talent_portrait.routes import router as talent_portraits
from app.apps.web.main import app
from app.core.openapi import documented_operation_ranks

EXPECTED = (
    (
        "简历管理",
        (resumes,),
        (
            "pasteResume",
            "searchResumes",
            "getResume",
            "saveResumeProfile",
        ),
    ),
    (
        "岗位管理",
        (jobs,),
        (
            "pasteJob",
            "searchJobs",
            "getJob",
            "saveJobProfile",
            "publishJobs",
        ),
    ),
    (
        "岗位画像",
        (job_portraits,),
        (
            "requestJobPortrait",
            "getJobPortrait",
            "calibrateJobPortrait",
            "saveJobScorePolicy",
            "deleteJobPortraitCondition",
        ),
    ),
    (
        "人才管理",
        (talents, ownership),
        (
            "listTalents",
            "getTalent",
            "listTalentResumes",
            "getTalentEvidence",
            "updateTalentDirectory",
            "setResumeIdentityMatchPermission",
            "linkResumeTalent",
            "recheckResumeTalent",
        ),
    ),
    (
        "人才画像",
        (talent_portraits, talent_fact_reviews),
        (
            "getTalentProfile",
            "listProfileSupplements",
            "reviewProfileSupplement",
            "rebuildTalentProfile",
            "listTalentFactReviews",
            "reviewTalentFact",
        ),
    ),
    (
        "人才推荐",
        (recommendations,),
        (
            "listRecommendationDeskProjects",
            "selectRecommendationProject",
            "getLiveRecommendations",
            "recordRecommendationFeedback",
            "refreshRecommendationDeskProjects",
            "listRecommendationReviewCandidates",
            "acknowledgeRecommendations",
            "refreshRecruitingRecommendations",
            "getRecommendationBatch",
        ),
    ),
    (
        "知识库管理",
        (knowledge_management,),
        (
            "createKnowledgeEntry",
            "knowledgeDirectory",
            "mappingTerms",
            "listRegions",
            "knowledgeEntry",
            "listKnowledgeTermHistory",
            "changeKnowledgeEntry",
            "previewKnowledgeCandidateBatch",
            "reviewKnowledgeCandidateBatch",
            "reviewManagedSkillCandidate",
            "reviewManagedSkillCandidateBatch",
        ),
    ),
    (
        "知识库运营",
        (knowledge_operations,),
        (
            "knowledgeOverview",
            "knowledgeSources",
            "knowledgePendingPairs",
            "mappingGroups",
            "mappingOccurrences",
            "skillCandidates",
            "resolveKnowledgePair",
            "decideMapping",
            "reviewSkillCandidate",
            "reviewSkillCandidateBatch",
        ),
    ),
    (
        "解析管理",
        (parsing,),
        (
            "listParseBatches",
            "getParseBatch",
            "getParseHistory",
            "getParseSource",
            "getParseEvidence",
            "getReparseReview",
            "resolveReparseReview",
            "retryParse",
            "cancelParse",
        ),
    ),
)


class OperationOrderTests(TestCase):
    def test_declarations_and_reference_order_match(self):
        ranks = documented_operation_ranks(app)
        operations = [
            (ranks[f"{method} {path}"], operation)
            for path, methods in app.openapi()["paths"].items()
            for method, operation in methods.items()
        ]
        operations.sort(key=lambda item: item[0])
        for tag, routers, expected in EXPECTED:
            with self.subTest(tag=tag):
                declared = tuple(
                    route.operation_id for router in routers for route in router.routes
                )
                reference = tuple(
                    op["operationId"]
                    for _, op in operations
                    if tag in op.get("tags", ())
                )
                self.assertEqual(declared, expected)
                self.assertEqual(reference, expected)

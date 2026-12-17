"""Retired 2026-12-15 projection migration.

The mapping storage migration in backend/tools now replaces this operation.
It must not be used to recreate a projection in a two-table database.
"""


def main():
    raise SystemExit("该迁移已归档；请使用知识库两表迁移和对账脚本。")


if __name__ == "__main__":
    main()

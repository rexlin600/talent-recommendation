from alembic import context
from sqlalchemy import pool

from app.core.config import Settings
from app.core.database.engine import database_engine

settings = Settings()

if context.is_offline_mode():
    context.configure(url=settings.require_database_url(), literal_binds=True)
    with context.begin_transaction():
        context.run_migrations()
else:
    engine = database_engine(settings, poolclass=pool.NullPool)
    try:
        with engine.connect() as connection:
            context.configure(connection=connection)
            with context.begin_transaction():
                context.run_migrations()
    finally:
        engine.dispose()

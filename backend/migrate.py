"""
Apply database migrations using DATABASE_URL.
alembic.ini points at localhost, which is not where the database lives in production.
"""
import os

from alembic import command
from alembic.config import Config

config = Config("alembic.ini")
# The app uses the async driver; Alembic needs the sync one
url = os.environ["DATABASE_URL"].replace("+asyncpg", "+psycopg2")
config.set_main_option("sqlalchemy.url", url.replace("%", "%%"))
command.upgrade(config, "head")

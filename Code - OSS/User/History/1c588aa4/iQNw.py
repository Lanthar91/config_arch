import os
from dotenv import load_dotenv

load_dotenv()

ANTHROPIC_API_KEY = os.getenv('ANTHROPIC_API_KEY')
SYNC_FOLDER = os.getenv('SYNC_FOLDER', '/home/user/NotesSync/raw')
PROCESSED_FOLDER = os.getenv('PROCESSED_FOLDER', '/home/user/NotesSync/processed')
DB_PATH = os.getenv('DB_PATH', '/home/user/notes.db')
MODEL = 'claude-sonnet-4-5-20250929'

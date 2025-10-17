import os
from dotenv import load_dotenv

# Load environment variables from a .env file
load_dotenv()

class Config:
    """Base configuration class."""
    # Secret key for signing JWTs and other security-related needs
    # IMPORTANT: Change this to a long, random, and secret string!
    SECRET_KEY = os.environ.get('SECRET_KEY', 'a-very-secret-key-that-you-should-change')

    # JWT Secret Key
    JWT_SECRET_KEY = os.environ.get('JWT_SECRET_KEY', 'another-very-secret-jwt-key')

    # MongoDB connection URI
    MONGO_URI = os.environ.get('MONGO_URI')

    if not MONGO_URI:
        raise ValueError("FATAL ERROR: MONGO_URI is not defined in the .env file")

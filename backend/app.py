from flask import Flask, jsonify
from flask_pymongo import PyMongo
from flask_bcrypt import Bcrypt
from flask_jwt_extended import JWTManager
from flask_cors import CORS
from config import Config
from bson.objectid import ObjectId
import json

# Custom JSON encoder to handle MongoDB ObjectId
class JSONEncoder(json.JSONEncoder):
    def default(self, o):
        if isinstance(o, ObjectId):
            return str(o)
        return json.JSONEncoder.default(self, o)

# Initialize Flask extensions
mongo = PyMongo()
bcrypt = Bcrypt()
jwt = JWTManager()

def create_app():
    """
    Create and configure an instance of the Flask application.
    """
    app = Flask(__name__)

    # Load configuration from the Config class
    app.config.from_object(Config)

    # Use the custom JSON encoder
    app.json_encoder = JSONEncoder

    # Initialize extensions with the app instance
    mongo.init_app(app)
    bcrypt.init_app(app)
    jwt.init_app(app)

    # Enable CORS for all domains on all routes
    CORS(app)

    # --- Register Blueprints (Routes) ---
    from routes import auth_bp
    app.register_blueprint(auth_bp, url_prefix='/api/auth')

    # --- Base Route ---
    @app.route('/')
    def index():
        return jsonify({"message": "Welcome to the secure Flask authentication API."})

    return app

# --- Main execution block ---
if __name__ == '__main__':
    app = create_app()
    # It's recommended to use a production-ready WSGI server like Gunicorn or uWSGI
    # For development, the Flask server is sufficient.
    app.run(debug=True, host='0.0.0.0', port=5000)

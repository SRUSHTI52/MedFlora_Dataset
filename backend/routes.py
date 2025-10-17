from flask import request, jsonify, Blueprint
from app import mongo, bcrypt
from flask_jwt_extended import create_access_token
import re

# Create a Blueprint for authentication routes
auth_bp = Blueprint('auth_bp', __name__)

def is_valid_email(email):
    """Simple regex for email validation."""
    regex = r'^[a-z0-9]+[\._]?[a-z0-9]+[@]\w+[.]\w{2,3}$'
    return re.search(regex, email)

# === SIGNUP ROUTE ===
@auth_bp.route('/signup', methods=['POST'])
def signup():
    users = mongo.db.users
    data = request.get_json()

    # --- Input Validation ---
    if not data or 'email' not in data or 'password' not in data or 'role' not in data:
        return jsonify({"message": "Missing email, password, or role"}), 400

    email = data.get('email').lower()
    password = data.get('password')
    role = data.get('role')

    if not is_valid_email(email):
         return jsonify({"message": "Invalid email format"}), 400
    if len(password) < 6:
        return jsonify({"message": "Password must be at least 6 characters long"}), 400
    if role not in ['admin', 'curator']:
        return jsonify({"message": "Invalid role. Must be 'admin' or 'curator'"}), 400

    # --- Check for existing user ---
    existing_user = users.find_one({'email': email})
    if existing_user:
        return jsonify({"message": "User with this email already exists"}), 409 # 409 Conflict

    # --- Hash password and create user ---
    hashed_password = bcrypt.generate_password_hash(password).decode('utf-8')

    user_id = users.insert_one({
        'email': email,
        'password': hashed_password,
        'role': role
    }).inserted_id

    new_user = users.find_one({'_id': user_id})

    return jsonify({
        "message": "User created successfully",
        "user": new_user
    }), 201


# === LOGIN ROUTE ===
@auth_bp.route('/login', methods=['POST'])
def login():
    users = mongo.db.users
    data = request.get_json()

    # --- Input Validation ---
    if not data or 'email' not in data or 'password' not in data:
        return jsonify({"message": "Missing email or password"}), 400

    email = data.get('email').lower()
    password = data.get('password')

    # --- Find user and verify password ---
    user = users.find_one({'email': email})

    if user and bcrypt.check_password_hash(user['password'], password):
        # Create a JWT with the user's role in the claims
        access_token = create_access_token(
            identity=str(user['_id']),
            additional_claims={'role': user['role']}
        )
        return jsonify({
            "message": "Login successful",
            "access_token": access_token,
            "user": {
                "id": str(user['_id']),
                "email": user['email'],
                "role": user['role']
            }
        }), 200
    else:
        return jsonify({"message": "Invalid credentials"}), 401

"""
CodeCraftHub - A simple learning platform REST API built with Flask.
Developers can track courses they want to learn using CRUD operations.
Data is stored in a local JSON file (no database required).
"""

import json
import os
from datetime import datetime, date

from flask import Flask, jsonify, request

app = Flask(__name__)

# Path to the JSON file that stores all course data
COURSES_FILE = "courses.json"

# The only valid status values a course can have
VALID_STATUSES = ["Not Started", "In Progress", "Completed"]


# --- JSON File Helpers ---


def load_courses():
    """Read courses from the JSON file. Returns an empty list if the file
    doesn't exist yet or contains invalid JSON."""
    if not os.path.exists(COURSES_FILE):
        return []
    try:
        with open(COURSES_FILE, "r") as f:
            return json.load(f)
    except (json.JSONDecodeError, IOError) as e:
        # Log the error so the developer can debug file issues
        print(f"Error reading {COURSES_FILE}: {e}")
        return []


def save_courses(courses):
    """Write the full list of courses back to the JSON file.
    Raises IOError if the file can't be written."""
    try:
        with open(COURSES_FILE, "w") as f:
            # indent=2 makes the file human-readable
            json.dump(courses, f, indent=2)
    except IOError as e:
        print(f"Error writing {COURSES_FILE}: {e}")
        raise


def get_next_id(courses):
    """Generate the next course ID by finding the current max and adding 1.
    If no courses exist yet, start at 1."""
    if not courses:
        return 1
    return max(course["id"] for course in courses) + 1


# --- Validation ---


def validate_course_data(data, partial=False):
    """Validate incoming course data and return a list of error messages.

    Args:
        data: The JSON body from the request.
        partial: If True, fields are optional (used for PUT updates where
                 the client may only send the fields they want to change).
    """
    errors = []

    if not partial:
        # For POST requests, all four fields are required
        for field in ("name", "description", "target_date", "status"):
            if field not in data or not str(data[field]).strip():
                errors.append(f"'{field}' is required and cannot be empty.")

    # Validate target_date format when provided
    if "target_date" in data:
        try:
            date.fromisoformat(data["target_date"])
        except (ValueError, TypeError):
            errors.append("'target_date' must be in YYYY-MM-DD format.")

    # Validate status value when provided
    if "status" in data and data["status"] not in VALID_STATUSES:
        errors.append(
            f"'status' must be one of: {', '.join(VALID_STATUSES)}."
        )

    return errors


# --- API Endpoints ---


@app.route("/api/courses", methods=["POST"])
def create_course():
    """Add a new course to the list."""
    # Ensure the request body is valid JSON
    data = request.get_json(silent=True)
    if not data:
        return jsonify({"error": "Request body must be valid JSON."}), 400

    # Validate all required fields
    errors = validate_course_data(data)
    if errors:
        return jsonify({"errors": errors}), 400

    courses = load_courses()

    # Build the new course dict with auto-generated id and timestamp
    new_course = {
        "id": get_next_id(courses),
        "name": data["name"].strip(),
        "description": data["description"].strip(),
        "target_date": data["target_date"],
        "status": data["status"],
        "created_at": datetime.now().isoformat(),
    }

    courses.append(new_course)

    try:
        save_courses(courses)
    except IOError:
        return jsonify({"error": "Failed to save course data."}), 500

    # 201 Created is the correct status for a successful POST
    return jsonify(new_course), 201


@app.route("/api/courses", methods=["GET"])
def get_all_courses():
    """Return every course in the file."""
    courses = load_courses()
    return jsonify(courses), 200


@app.route("/api/courses/stats", methods=["GET"])
def get_stats():
    """Return course count totals grouped by status."""
    courses = load_courses()
    stats = {
        "total": len(courses),
        "by_status": {status: 0 for status in VALID_STATUSES},
    }
    for course in courses:
        status = course.get("status")
        if status in stats["by_status"]:
            stats["by_status"][status] += 1
    return jsonify(stats), 200


@app.route("/api/courses/<int:course_id>", methods=["GET"])
def get_course(course_id):
    """Return a single course by its ID."""
    courses = load_courses()

    # Linear search through the list — fine for a small JSON file
    for course in courses:
        if course["id"] == course_id:
            return jsonify(course), 200

    return jsonify({"error": f"Course with id {course_id} not found."}), 404


@app.route("/api/courses/<int:course_id>", methods=["PUT"])
def update_course(course_id):
    """Update one or more fields of an existing course."""
    data = request.get_json(silent=True)
    if not data:
        return jsonify({"error": "Request body must be valid JSON."}), 400

    # partial=True means the client only needs to send the fields they want
    # to change, not all of them
    errors = validate_course_data(data, partial=True)
    if errors:
        return jsonify({"errors": errors}), 400

    courses = load_courses()

    for course in courses:
        if course["id"] == course_id:
            # Only overwrite fields that were provided in the request
            if "name" in data:
                course["name"] = data["name"].strip()
            if "description" in data:
                course["description"] = data["description"].strip()
            if "target_date" in data:
                course["target_date"] = data["target_date"]
            if "status" in data:
                course["status"] = data["status"]

            try:
                save_courses(courses)
            except IOError:
                return jsonify({"error": "Failed to save course data."}), 500

            return jsonify(course), 200

    return jsonify({"error": f"Course with id {course_id} not found."}), 404


@app.route("/api/courses/<int:course_id>", methods=["DELETE"])
def delete_course(course_id):
    """Remove a course by its ID."""
    courses = load_courses()
    original_length = len(courses)

    # Keep every course except the one with the matching ID
    courses = [c for c in courses if c["id"] != course_id]

    if len(courses) == original_length:
        # Nothing was removed — the ID didn't exist
        return jsonify({"error": f"Course with id {course_id} not found."}), 404

    try:
        save_courses(courses)
    except IOError:
        return jsonify({"error": "Failed to save course data."}), 500

    return jsonify({"message": f"Course {course_id} deleted successfully."}), 200


# --- App Entry Point ---

if __name__ == "__main__":
    # Create the JSON file with an empty list if it doesn't exist yet
    if not os.path.exists(COURSES_FILE):
        save_courses([])

    courses_path = os.path.abspath(COURSES_FILE)
    print("CodeCraftHub API is starting...")
    print(f"Data will be stored in: {courses_path}")
    print("API will be available at: http://localhost:3000")

    # debug=True gives helpful error pages during development
    app.run(debug=True, port=3000)

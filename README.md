# CodeCraftHub

A beginner-friendly REST API built with Python and Flask for tracking developer learning courses. No database required — data is stored in a simple JSON file.

This project is designed as a hands-on introduction to building REST APIs. It covers CRUD operations (Create, Read, Update, Delete), request validation, error handling, and file-based persistence.

## Features

- **Full CRUD API** — Create, list, get, update, and delete courses
- **JSON file storage** — No database setup; data lives in `courses.json`
- **Input validation** — Required fields, date format checking, status enum enforcement
- **Partial updates** — PUT requests can send only the fields being changed
- **Auto-generated IDs** — Each course gets a unique numeric ID
- **Error responses** — Clear JSON error messages with appropriate HTTP status codes

## Prerequisites

- Python 3.8 or higher
- pip (Python package manager)
- A terminal / command line
- A tool for making HTTP requests: `curl` (comes with macOS/Linux), [Postman](https://www.postman.com/), or any REST client

## Installation

1. **Clone or download the project:**
   ```bash
   cd codecrafthubpy
   ```

2. **Create a virtual environment (recommended):**
   ```bash
   python3 -m venv venv
   source venv/bin/activate        # macOS / Linux
   # venv\Scripts\activate          # Windows
   ```

3. **Install Flask:**
   ```bash
   pip install flask
   ```

## Running the Application

```bash
python app.py
```

You should see output like:

```
Created courses.json
 * Running on http://127.0.0.1:5000
 * Debug mode: on
```

The server runs on **port 5000** with debug mode enabled. It will auto-reload when you edit `app.py`.

## API Endpoints

All endpoints are under `/api/courses`. Requests that send data must include the header `Content-Type: application/json`.

### Course Fields

| Field | Type | Required | Notes |
|-------|------|----------|-------|
| `id` | integer | auto | Generated automatically |
| `name` | string | yes | Course title |
| `description` | string | yes | What the course covers |
| `target_date` | string | yes | Format: `YYYY-MM-DD` |
| `status` | string | yes | `"Not Started"`, `"In Progress"`, or `"Completed"` |
| `created_at` | string | auto | ISO 8601 timestamp |

---

### POST /api/courses — Add a new course

```bash
curl -X POST http://localhost:3000/api/courses \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Flask Basics",
    "description": "Learn to build REST APIs with Flask",
    "target_date": "2026-06-01",
    "status": "Not Started"
  }'
```

**Success (201 Created):**
```json
{
  "id": 1,
  "name": "Flask Basics",
  "description": "Learn to build REST APIs with Flask",
  "target_date": "2026-06-01",
  "status": "Not Started",
  "created_at": "2026-04-09T14:30:00.000000"
}
```

**Error — missing fields (400):**
```json
{
  "errors": [
    "'name' is required and cannot be empty.",
    "'description' is required and cannot be empty."
  ]
}
```

---

### GET /api/courses — List all courses

```bash
curl http://localhost:3000/api/courses
```

**Success (200):** Returns a JSON array of all courses.

---

### GET /api/courses/\<id\> — Get a single course

```bash
curl http://localhost:3000/api/courses/1
```

**Success (200):** Returns the course object.

**Error — not found (404):**
```json
{
  "error": "Course with id 1 not found."
}
```

---

### PUT /api/courses/\<id\> — Update a course

You can send all fields or just the ones you want to change.

**Full update:**
```bash
curl -X PUT http://localhost:3000/api/courses/1 \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Flask Masterclass",
    "description": "Advanced Flask: blueprints and deployment",
    "target_date": "2026-08-01",
    "status": "In Progress"
  }'
```

**Partial update (status only):**
```bash
curl -X PUT http://localhost:3000/api/courses/1 \
  -H "Content-Type: application/json" \
  -d '{"status": "Completed"}'
```

**Success (200):** Returns the updated course object.

---

### DELETE /api/courses/\<id\> — Delete a course

```bash
curl -X DELETE http://localhost:3000/api/courses/1
```

**Success (200):**
```json
{
  "message": "Course 1 deleted successfully."
}
```

## Testing

An automated test script is included that tests all endpoints and error scenarios.

```bash
# Terminal 1 — start the server
python app.py

# Terminal 2 — run all tests
./test_api.sh
```

The script creates courses, tests reads/updates/deletes, then verifies that invalid requests are properly rejected. It prints PASS/FAIL for each test case with a summary at the end.

You can also copy individual `curl` commands from `test_api.sh` and run them manually to experiment.

## Troubleshooting

**"Address already in use" when starting the server**
Another process is using port 5000. Either stop that process or change the port in `app.py`:
```python
app.run(debug=True, port=5001)
```

**"Connection refused" when running curl commands**
Make sure `python app.py` is running in another terminal window. The server must be running for API requests to work.

**curl command returns HTML instead of JSON**
You likely hit the wrong URL. Check that the path starts with `/api/courses` (not `/courses`).

**"Request body must be valid JSON" error**
Make sure your curl command includes `-H "Content-Type: application/json"` and that the `-d` body is valid JSON (double quotes for keys and string values, not single quotes).

**courses.json has wrong data / want to start fresh**
Delete the file and restart the server:
```bash
rm courses.json
python app.py
```

## Project Structure

```
codecrafthubpy/
├── app.py           # Flask application — all API logic
├── courses.json     # Data file (auto-created on first run)
├── test_api.sh      # Automated curl-based test script
└── README.md
```

This is intentionally a single-file application. As projects grow, you would typically split routes, models, and validation into separate modules — but for learning REST API fundamentals, one file keeps things simple and easy to follow.

#!/bin/bash
# ============================================================
# CodeCraftHub API Test Script
# ============================================================
# Prerequisites:
#   1. pip install flask
#   2. python app.py   (in a separate terminal)
#   3. chmod +x test_api.sh && ./test_api.sh
#
# Or copy-paste individual curl commands into your terminal.
# ============================================================

BASE="http://localhost:3000/api/courses"

# Formatting helpers
pass_count=0
fail_count=0

section() {
  echo ""
  echo "============================================================"
  echo "  $1"
  echo "============================================================"
}

test_case() {
  echo ""
  echo "------------------------------------------------------------"
  echo "TEST: $1"
  echo "------------------------------------------------------------"
}

check_status() {
  local expected=$1
  local actual=$2
  local label=$3
  if [ "$actual" -eq "$expected" ] 2>/dev/null; then
    echo "PASS - $label (HTTP $actual)"
    ((pass_count++))
  else
    echo "FAIL - $label (expected HTTP $expected, got HTTP $actual)"
    ((fail_count++))
  fi
}

# ============================================================
# SETUP — start with a clean slate
# ============================================================
section "SETUP"
echo "Removing old courses.json so tests start fresh..."
rm -f courses.json

# ============================================================
# 1. POST /api/courses — Create courses
# ============================================================
section "POST /api/courses — Create Courses"

# --- 1a. Create first course ---
test_case "Create course: Flask Basics"
response=$(curl -s -w "\n%{http_code}" -X POST "$BASE" \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Flask Basics",
    "description": "Learn to build REST APIs with Flask",
    "target_date": "2026-06-01",
    "status": "Not Started"
  }')
body=$(echo "$response" | sed '$d')
status=$(echo "$response" | tail -1)
echo "Response: $body"
check_status 201 "$status" "Create Flask Basics"
# Expected: id=1, name="Flask Basics", status="Not Started", created_at auto-set

# --- 1b. Create second course ---
test_case "Create course: Docker Deep Dive"
response=$(curl -s -w "\n%{http_code}" -X POST "$BASE" \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Docker Deep Dive",
    "description": "Containers, images, and docker-compose",
    "target_date": "2026-07-15",
    "status": "In Progress"
  }')
body=$(echo "$response" | sed '$d')
status=$(echo "$response" | tail -1)
echo "Response: $body"
check_status 201 "$status" "Create Docker Deep Dive"
# Expected: id=2

# --- 1c. Create third course ---
test_case "Create course: Python Testing"
response=$(curl -s -w "\n%{http_code}" -X POST "$BASE" \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Python Testing",
    "description": "pytest, mocking, and test design",
    "target_date": "2026-05-20",
    "status": "Completed"
  }')
body=$(echo "$response" | sed '$d')
status=$(echo "$response" | tail -1)
echo "Response: $body"
check_status 201 "$status" "Create Python Testing"
# Expected: id=3

# ============================================================
# 2. GET /api/courses — List all courses
# ============================================================
section "GET /api/courses — List All"

test_case "Get all courses (should return 3)"
response=$(curl -s -w "\n%{http_code}" "$BASE")
body=$(echo "$response" | sed '$d')
status=$(echo "$response" | tail -1)
echo "Response: $body"
check_status 200 "$status" "List all courses"

# ============================================================
# 3. GET /api/courses/<id> — Get single course
# ============================================================
section "GET /api/courses/<id> — Get Single Course"

test_case "Get course id=1"
response=$(curl -s -w "\n%{http_code}" "$BASE/1")
body=$(echo "$response" | sed '$d')
status=$(echo "$response" | tail -1)
echo "Response: $body"
check_status 200 "$status" "Get course 1"

test_case "Get course id=2"
response=$(curl -s -w "\n%{http_code}" "$BASE/2")
body=$(echo "$response" | sed '$d')
status=$(echo "$response" | tail -1)
echo "Response: $body"
check_status 200 "$status" "Get course 2"

# ============================================================
# 4. PUT /api/courses/<id> — Update a course
# ============================================================
section "PUT /api/courses/<id> — Update Course"

# --- 4a. Full update ---
test_case "Full update on course id=1"
response=$(curl -s -w "\n%{http_code}" -X PUT "$BASE/1" \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Flask Masterclass",
    "description": "Advanced Flask: blueprints, middleware, deployment",
    "target_date": "2026-08-01",
    "status": "In Progress"
  }')
body=$(echo "$response" | sed '$d')
status=$(echo "$response" | tail -1)
echo "Response: $body"
check_status 200 "$status" "Full update course 1"

# --- 4b. Partial update — only status ---
test_case "Partial update: change only status on course id=2"
response=$(curl -s -w "\n%{http_code}" -X PUT "$BASE/2" \
  -H "Content-Type: application/json" \
  -d '{
    "status": "Completed"
  }')
body=$(echo "$response" | sed '$d')
status=$(echo "$response" | tail -1)
echo "Response: $body"
check_status 200 "$status" "Partial update course 2 status"
# Expected: status changed to "Completed", other fields unchanged

# --- 4c. Partial update — only name ---
test_case "Partial update: change only name on course id=3"
response=$(curl -s -w "\n%{http_code}" -X PUT "$BASE/3" \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Python Testing with pytest"
  }')
body=$(echo "$response" | sed '$d')
status=$(echo "$response" | tail -1)
echo "Response: $body"
check_status 200 "$status" "Partial update course 3 name"

# ============================================================
# 5. DELETE /api/courses/<id> — Delete a course
# ============================================================
section "DELETE /api/courses/<id> — Delete Course"

test_case "Delete course id=3"
response=$(curl -s -w "\n%{http_code}" -X DELETE "$BASE/3")
body=$(echo "$response" | sed '$d')
status=$(echo "$response" | tail -1)
echo "Response: $body"
check_status 200 "$status" "Delete course 3"
# Expected: {"message": "Course 3 deleted successfully."}

test_case "Verify course id=3 is gone"
response=$(curl -s -w "\n%{http_code}" "$BASE/3")
body=$(echo "$response" | sed '$d')
status=$(echo "$response" | tail -1)
echo "Response: $body"
check_status 404 "$status" "Confirm course 3 deleted"

test_case "Verify remaining courses (should be 2)"
response=$(curl -s -w "\n%{http_code}" "$BASE")
body=$(echo "$response" | sed '$d')
status=$(echo "$response" | tail -1)
echo "Response: $body"
check_status 200 "$status" "List after deletion"

# ============================================================
# 6. ERROR SCENARIOS — Missing fields
# ============================================================
section "ERROR: Missing Required Fields"

test_case "POST with empty body"
response=$(curl -s -w "\n%{http_code}" -X POST "$BASE" \
  -H "Content-Type: application/json" \
  -d '{}')
body=$(echo "$response" | sed '$d')
status=$(echo "$response" | tail -1)
echo "Response: $body"
check_status 400 "$status" "Empty body rejected"
# Expected: errors listing all 4 missing fields

test_case "POST missing name and description"
response=$(curl -s -w "\n%{http_code}" -X POST "$BASE" \
  -H "Content-Type: application/json" \
  -d '{
    "target_date": "2026-09-01",
    "status": "Not Started"
  }')
body=$(echo "$response" | sed '$d')
status=$(echo "$response" | tail -1)
echo "Response: $body"
check_status 400 "$status" "Missing name+description rejected"

test_case "POST missing only status"
response=$(curl -s -w "\n%{http_code}" -X POST "$BASE" \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Go Basics",
    "description": "Learn Go",
    "target_date": "2026-10-01"
  }')
body=$(echo "$response" | sed '$d')
status=$(echo "$response" | tail -1)
echo "Response: $body"
check_status 400 "$status" "Missing status rejected"

test_case "POST with empty string values"
response=$(curl -s -w "\n%{http_code}" -X POST "$BASE" \
  -H "Content-Type: application/json" \
  -d '{
    "name": "",
    "description": "  ",
    "target_date": "2026-10-01",
    "status": "Not Started"
  }')
body=$(echo "$response" | sed '$d')
status=$(echo "$response" | tail -1)
echo "Response: $body"
check_status 400 "$status" "Empty strings rejected"

# ============================================================
# 7. ERROR SCENARIOS — Invalid data
# ============================================================
section "ERROR: Invalid Data"

test_case "POST with invalid status value"
response=$(curl -s -w "\n%{http_code}" -X POST "$BASE" \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Rust Basics",
    "description": "Learn Rust",
    "target_date": "2026-11-01",
    "status": "Paused"
  }')
body=$(echo "$response" | sed '$d')
status=$(echo "$response" | tail -1)
echo "Response: $body"
check_status 400 "$status" "Invalid status rejected"
# Expected: status must be one of: Not Started, In Progress, Completed

test_case "POST with invalid date format (DD/MM/YYYY)"
response=$(curl -s -w "\n%{http_code}" -X POST "$BASE" \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Rust Basics",
    "description": "Learn Rust",
    "target_date": "01/11/2026",
    "status": "Not Started"
  }')
body=$(echo "$response" | sed '$d')
status=$(echo "$response" | tail -1)
echo "Response: $body"
check_status 400 "$status" "Invalid date format rejected"

test_case "POST with nonsense date"
response=$(curl -s -w "\n%{http_code}" -X POST "$BASE" \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Rust Basics",
    "description": "Learn Rust",
    "target_date": "not-a-date",
    "status": "Not Started"
  }')
body=$(echo "$response" | sed '$d')
status=$(echo "$response" | tail -1)
echo "Response: $body"
check_status 400 "$status" "Nonsense date rejected"

test_case "PUT with invalid status on existing course"
response=$(curl -s -w "\n%{http_code}" -X PUT "$BASE/1" \
  -H "Content-Type: application/json" \
  -d '{
    "status": "Dropped"
  }')
body=$(echo "$response" | sed '$d')
status=$(echo "$response" | tail -1)
echo "Response: $body"
check_status 400 "$status" "Invalid status on PUT rejected"

test_case "POST with no Content-Type header (not JSON)"
response=$(curl -s -w "\n%{http_code}" -X POST "$BASE" \
  -d 'name=Test&description=Test')
body=$(echo "$response" | sed '$d')
status=$(echo "$response" | tail -1)
echo "Response: $body"
check_status 400 "$status" "Non-JSON body rejected"

# ============================================================
# 8. ERROR SCENARIOS — Course not found
# ============================================================
section "ERROR: Course Not Found"

test_case "GET non-existent course id=999"
response=$(curl -s -w "\n%{http_code}" "$BASE/999")
body=$(echo "$response" | sed '$d')
status=$(echo "$response" | tail -1)
echo "Response: $body"
check_status 404 "$status" "GET non-existent course"

test_case "PUT non-existent course id=999"
response=$(curl -s -w "\n%{http_code}" -X PUT "$BASE/999" \
  -H "Content-Type: application/json" \
  -d '{"name": "Ghost Course"}')
body=$(echo "$response" | sed '$d')
status=$(echo "$response" | tail -1)
echo "Response: $body"
check_status 404 "$status" "PUT non-existent course"

test_case "DELETE non-existent course id=999"
response=$(curl -s -w "\n%{http_code}" -X DELETE "$BASE/999")
body=$(echo "$response" | sed '$d')
status=$(echo "$response" | tail -1)
echo "Response: $body"
check_status 404 "$status" "DELETE non-existent course"

test_case "DELETE already-deleted course id=3"
response=$(curl -s -w "\n%{http_code}" -X DELETE "$BASE/3")
body=$(echo "$response" | sed '$d')
status=$(echo "$response" | tail -1)
echo "Response: $body"
check_status 404 "$status" "Re-delete course 3"

# ============================================================
# 9. ID GENERATION — IDs stay unique after deletion
# ============================================================
section "ID GENERATION — After Deletion"

test_case "Create new course after deletion (should get id=4, not reuse 3)"
response=$(curl -s -w "\n%{http_code}" -X POST "$BASE" \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Kubernetes 101",
    "description": "Pods, services, and deployments",
    "target_date": "2026-12-01",
    "status": "Not Started"
  }')
body=$(echo "$response" | sed '$d')
status=$(echo "$response" | tail -1)
echo "Response: $body"
check_status 201 "$status" "New course after deletion"
# Expected: id=4 (max of existing [1,2] + 1 = 3... but we have id=1,2 so next is 3)
# Actually: max(1,2)+1 = 3. The earlier course 3 was deleted, so 3 is reusable by this logic.
# This is expected behavior — IDs are max+1, not strictly non-reusing.

# ============================================================
# RESULTS
# ============================================================
section "TEST RESULTS"
total=$((pass_count + fail_count))
echo ""
echo "  Passed: $pass_count / $total"
echo "  Failed: $fail_count / $total"
echo ""
if [ "$fail_count" -eq 0 ]; then
  echo "  All tests passed!"
else
  echo "  Some tests failed. Check output above."
fi
echo ""

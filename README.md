# University Management REST API

A Python/Flask backend with PostgreSQL for university administration: people, student/staff/instructor roles, degree programmes, course editions, activities, grades and reports. It was built as a university databases project and covers relational modelling, parameterized SQL, role-based access control and JWT authentication. There is no frontend; use Postman or curl.

## How it works

`src/api-projeto.py` is a single-file Flask app. Each route checks the caller's role, opens a psycopg2 connection, runs parameterized SQL, commits or rolls back writes, and returns JSON. Passwords are stored as Werkzeug hashes. `/login` returns a signed JWT that expires after 2 hours, and a decorator validates it and looks up the user's current role in the database on every request. Enrolment in a course edition locks the edition row (`SELECT ... FOR UPDATE`) so concurrent requests cannot exceed its capacity.

The schema separates `person` from `student` and `employee`, with `instructor` and `admstaff` as employee specializations. A `course` is a subject, a `degreeprogram` is a programme such as Engenharia Informática, and a `courseedition` is one offering of a course. Junction tables link programmes and courses, instructors and courses, students and editions, and students and activities. `subject_grade` stores grades per student, course and evaluation period.

More detail, including diagrams, is in [docs/architecture.md](docs/architecture.md).

## Endpoints

| Endpoint | Who can call it |
|---|---|
| `PUT /login` | Anyone |
| `POST /logout` | Anyone (stateless: the client discards the token) |
| `GET /activities` | Anyone |
| `GET /person`, `/students`, `/staff` | Staff |
| `POST /register/student`, `/register/staff`, `/register/instructor` | Staff |
| `DELETE /delete_student/<id>` | Staff |
| `POST /enroll_degree/<programme>` (body: `student_id`) | Staff |
| `GET /degree_details/<programme>`, `/top3`, `/report` | Staff |
| `GET /list_areas`, `/list_courses` | Student |
| `POST /enroll_course_edition/<id>`, `/enroll_activity/<id>` | Student |
| `POST /submit_grades` (body: `course_id`, `period`, `grades`: `[[student_id, grade], ...]`) | Instructor |

Responses are JSON with a `status` field. The HTTP code is always 200, so check `status` instead. Most routes use numeric values (200, 400, 401, 404, 500); some use strings (`success`, `api_error`, `unauthorized`, `internal_error`).

## Demo

Postman requests against a local instance with synthetic data. Edition 1 has a capacity of 2.

**Login.** `PUT /login` returns a JWT (token hidden).

![Login](docs/screenshots/01-login.png)

**Enrolment.** A student enrols in course edition 1.

![Enrolment](docs/screenshots/02-enroll-success.png)

**Capacity limit.** With two students already enrolled, a third enrolment is rejected.

![Edition full](docs/screenshots/03-edition-full.png)

**Role check.** A student calling a staff-only endpoint gets 401.

![Role denied](docs/screenshots/04-role-denied.png)

**No token.** A request without a token is rejected.

![No token](docs/screenshots/05-no-token.png)

**Tests.** The regression tests that run without a database.

![Tests](docs/screenshots/06-tests.png)

## Assignment

This project was built for a university databases course. The original assignment is included as `BD_2024_2025_project_LEI_v1.2.pdf` for context. This implementation does not follow it exactly: the routes have no `/dbproj` prefix, login uses email instead of username, `/submit_grades` takes `course_id` in the request body, and the database-side triggers and PL/pgSQL procedures it asks for are not implemented.

## Known limitations

- `/enroll_degree` only checks that the student's current `area` matches the requested programme. It does not change the programme or create an enrolment record.
- Business rules live in the Python code. The database has no triggers or stored procedures.
- Response status values are not uniform across routes (see above).
- Most endpoints have no automated tests.
- There is no connection pooling, no rate limiting on `/login` and no token revocation. The app runs on the Flask development server.

## Project structure

```
src/api-projeto.py      Flask API
src/init_db.py          one-shot database initializer
src/db/schema.sql       tables and constraints
src/db/seed.sql         demo programmes, courses and activities
tests/test_api.py       regression tests
docs/architecture.md    architecture notes and diagrams
docs/er-diagram.json    ONDA export of the data model
docs/screenshots/       images used in this README
docker-compose.yaml     PostgreSQL 16
requirements.txt
BD_2024_2025_project_LEI_v1.2.pdf   original assignment
```

## Run locally (Windows or macOS)

### 1. Prerequisites

Python 3.11 or newer (tested with 3.12) and Docker Desktop. On Windows, use Linux containers with the WSL 2 backend. Check that `docker info` and `docker compose version` work. You can use an existing local PostgreSQL instead of Docker.

### 2. Python environment

Open a terminal in the project root.

**macOS:**

```sh
python3 -m venv .venv
.venv/bin/python -m pip install -r requirements.txt
export PGHOST=127.0.0.1
export PGPORT=55432
export PGUSER=userprojeto
export PGDATABASE=projetoDB
export PGPASSWORD=local-demo-only
export JWT_SECRET_KEY="$(.venv/bin/python -c 'import secrets; print(secrets.token_hex(32))')"
```

**Windows PowerShell:**

```powershell
py -3 -m venv .venv
.\.venv\Scripts\python.exe -m pip install -r requirements.txt
$env:PGHOST = "127.0.0.1"
$env:PGPORT = "55432"
$env:PGUSER = "userprojeto"
$env:PGDATABASE = "projetoDB"
$env:PGPASSWORD = "local-demo-only"
$env:JWT_SECRET_KEY = & .\.venv\Scripts\python.exe -c "import secrets; print(secrets.token_hex(32))"
```

Notes on the environment:

- The container exposes PostgreSQL on `127.0.0.1:55432`. The code defaults to port 5432, so `PGPORT` must be set for it to find the container.
- `local-demo-only` is a placeholder for local use, not a real credential.
- Variables are per terminal. Set them again in any new terminal before running the initializer, the API or the integration test.
- `PGPASSWORD` is the database password. `DEMO_PASSWORD` (step 3) only sets the password of the three demo accounts and does not replace it.
- The container password is only set when the `university-data` volume is first created. If you change `PGPASSWORD` afterwards, recreate the volume with `docker compose down -v` (this deletes the local data).
- If `JWT_SECRET_KEY` is not set, the app generates a random secret at startup and tokens stop working after a restart.

### 3. Start PostgreSQL and initialize the database

```sh
docker compose up -d --wait
```

Then, once:

```sh
# macOS
.venv/bin/python src/init_db.py
```

```powershell
# Windows
.\.venv\Scripts\python.exe src\init_db.py
```

The script asks for a password (or reads `DEMO_PASSWORD` if it is set) and creates three synthetic demo accounts with it:

- `admin@example.test` (staff)
- `teacher@example.test` (instructor)
- `student@example.test` (student)

It also loads the seed data plus one course edition (ID 1, course 101) with capacity 2. It runs in a single transaction, contains no DROP statements, and fails if the schema already exists, so use it only on an empty database. To use an existing PostgreSQL server, create a new empty database, point the `PG*` variables at it, skip Docker and run the script.

### 4. Start the API

```sh
# macOS
.venv/bin/python src/api-projeto.py
```

```powershell
# Windows
.\.venv\Scripts\python.exe src\api-projeto.py
```

The server listens on http://127.0.0.1:8080. If that port is in use, set `PORT=8081` first. `FLASK_DEBUG=1` turns on debug mode.

### 5. Try it

```sh
curl -X PUT http://127.0.0.1:8080/login -H 'Content-Type: application/json' \
  -d '{"email":"student@example.test","password":"YOUR_DEMO_PASSWORD"}'
```

Copy the token from `results`, then:

```sh
curl http://127.0.0.1:8080/list_courses -H 'Authorization: Bearer YOUR_TOKEN'
curl -X POST http://127.0.0.1:8080/enroll_course_edition/1 -H 'Authorization: Bearer YOUR_TOKEN'
```

On Windows PowerShell:

```powershell
$body = @{ email = "student@example.test"; password = "YOUR_DEMO_PASSWORD" } | ConvertTo-Json
$login = Invoke-RestMethod -Method Put -Uri "http://127.0.0.1:8080/login" -ContentType "application/json" -Body $body
$headers = @{ Authorization = "Bearer $($login.results)" }
Invoke-RestMethod -Uri "http://127.0.0.1:8080/list_courses" -Headers $headers
Invoke-RestMethod -Method Post -Uri "http://127.0.0.1:8080/enroll_course_edition/1" -Headers $headers
```

In Postman, call the same endpoints and get a fresh token from `/login`.

### 6. Tests and shutdown

```sh
.venv/bin/python -m pip install pytest
.venv/bin/python -m pytest tests -q
```

Without a database this gives `8 passed, 1 skipped`. The skipped test is a database integration test. To run it, use a separate, freshly initialized database: set its `PG*` variables, `DEMO_PASSWORD` (the password you chose in step 3) and `BSC_TEST_DB=1`, then run the same command. It registers two synthetic students and fills edition 1, so never point it at data you want to keep.

Stop Flask with Ctrl+C. `docker compose stop` stops PostgreSQL and keeps its data, and `docker compose start --wait` resumes it. Do not run the initializer again after a normal restart.

## Troubleshooting

- **`/login` returns `internal_error`:** details are not sent to the client. Read the stack trace in the terminal running the API. The last line gives the cause.
- **`connection refused` on port 5432:** `PGPORT=55432` is not set in the terminal that runs the API or the initializer.
- **`password authentication failed`:** `PGPASSWORD` differs from the one used when the volume was created. Run `docker compose down -v`, start the container again and re-initialize.
- **`No module named ...`:** you are not using the `.venv` interpreter. Use `.venv/bin/python` (or `.\.venv\Scripts\python.exe`).

## Testing status

Tested on macOS with Python 3.12 and PostgreSQL 16 (Docker). Fresh initialization works, the 8 tests that need no database pass, and login, enrolment, the capacity limit and role checks were verified by hand with Postman (see Demo). The tests cover malformed login bodies, a signed token without a user ID, connection cleanup after a failed login query and early authorization on `/report`. The database integration test is skipped by default. Windows is untested, and most endpoints have no automated tests.
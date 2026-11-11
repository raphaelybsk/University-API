# University-management REST API

## Goal and implementation

A Python/Flask backend backed by PostgreSQL for university administration: people, student/staff/instructor roles, degree programmes, course editions, activities, grades and reports. It demonstrates relational modelling, SQL, API endpoints and authentication. It has no dedicated frontend; use HTTP requests or configure Postman for the endpoints below.

`api-projeto.py` keeps the original single-file route structure. Each route checks its inputs/role, opens a psycopg2 connection, executes parameterized SQL, commits or rolls back writes, and returns JSON. Passwords use Werkzeug hashes. Login returns a signed JWT; the decorator decodes it and looks up the current role in the database.

The schema separates a `person` from `student` and `employee`, with `instructor`/`admstaff` specializations. A `course` is a subject; a `degreeprogram` is a programme such as Engenharia Informática; a `courseedition` is a particular offering. Junction tables express programme-subject, instructor-subject, student-edition and student-activity relationships. `subject_grade` stores grades for a student/subject/evaluation period.

## Existing endpoints

| Area | Endpoints / behaviour |
|---|---|
| Authentication | `PUT /login`, `POST /logout` |
| People | `GET /person`, `/students`, `/staff`; `POST /register/student`, `/register/staff`, `/register/instructor`; `DELETE /delete_student/<id>` |
| Programmes | `GET /list_areas`, `/degree_details/<programme>`; `POST /enroll_degree/<programme>` |
| Enrolment | `GET /list_courses`, `/activities`; `POST /enroll_course_edition/<id>`, `/enroll_activity/<id>` |
| Assessment | `POST /submit_grades`; `GET /top3`, `/report` |

Keep the existing API response convention in mind: many routes return HTTP 200 with a `status` field in the JSON indicating success/error; some use numeric statuses, others strings. This review did not redesign that contract.

`/enroll_degree` currently verifies that a student's existing `area` matches the requested programme. It does **not** change their programme or insert a new programme-enrolment record. Describe it accurately rather than presenting it as a complete enrolment workflow.

## Run on Windows or macOS

### 1. Install prerequisites

Install Python 3.11–3.13 (tested with 3.13) and Docker Desktop. On Windows, use Linux containers and its WSL 2 backend. On macOS, use the installer matching Apple silicon or Intel. Start Docker Desktop and check `docker info` and `docker compose version`.

Official installers: [Python](https://www.python.org/downloads/), [Docker for macOS](https://docs.docker.com/desktop/setup/install/mac-install/), [Docker for Windows](https://docs.docker.com/desktop/setup/install/windows-install/).

The database can also be an existing local PostgreSQL installation. The review tested an isolated PostgreSQL 14 instance; the supplied container uses PostgreSQL 16. No Docker engine was running during verification, so the container instructions were not executed here.

### 2. Create the Python environment

Open a terminal in `BSC-Projects/University API`.

**macOS:**

```sh
python3.13 -m venv .venv
.venv/bin/python -m pip install -r requirements.txt
export PGHOST=127.0.0.1
export PGPORT=55432
export PGUSER=userprojeto
export PGDATABASE=projetoDB
export PGPASSWORD=local-demo-only
export JWT_SECRET_KEY="$(.venv/bin/python -c 'import secrets; print(secrets.token_hex(32))')"
```

If your installed Python 3.13 command is `python3`, use it in the first line.

**Windows PowerShell:**

```powershell
py -3.13 -m venv .venv
.\.venv\Scripts\python.exe -m pip install -r requirements.txt
$env:PGHOST = "127.0.0.1"
$env:PGPORT = "55432"
$env:PGUSER = "userprojeto"
$env:PGDATABASE = "projetoDB"
$env:PGPASSWORD = "local-demo-only"
$env:JWT_SECRET_KEY = & .\.venv\Scripts\python.exe -c "import secrets; print(secrets.token_hex(32))"
```

The database password above is an explicit local-demo value, not a real credential. Change it in the environment before the first database creation if desired. Docker reads this variable too. PostgreSQL container credentials are initialized only when its volume is first created; changing the environment later does not change an existing database password.

A new terminal does not inherit variables you set in another terminal. Keep initialization and API launch in this terminal or set the variables again. If `JWT_SECRET_KEY` is omitted, the application generates a process-local secret, so tokens stop working after restart. This avoids shipping a fixed signing secret.

### 3. Start PostgreSQL and initialize an empty database

On either OS:

```sh
docker compose up -d --wait
```

Then initialize once:

```sh
# macOS
.venv/bin/python init_db.py
```

```powershell
# Windows
.\.venv\Scripts\python.exe init_db.py
```

The initializer prompts for one password for three **synthetic demo accounts**:

- `admin@example.test` — staff.
- `teacher@example.test` — instructor.
- `student@example.test` — student.

It creates the original programme/course/activity examples and one course edition (ID 1, course 101) with capacity 2, plus an assigned teacher. It hashes the chosen account password with the same library as the API.

The operation is transactional and intended for an **empty** database. It has no DROP statements and refuses an already-created schema. Use `schema.sql` and `seed.sql` through `init_db.py`. The historical manual SQL script is not included in this repository.

For an existing PostgreSQL server, create a new empty database owned by a dedicated login, set the same `PG*` variables to that database, skip Docker, and run the initializer. Do not point it at unrelated data.

### 4. Start the API

```sh
# macOS
.venv/bin/python api-projeto.py
```

```powershell
# Windows
.\.venv\Scripts\python.exe api-projeto.py
```

The server listens on <http://127.0.0.1:8080>. Stop Googol's frontend first if it is using that port, or set `PORT=8081` before starting this API. The Flask development server is for local use. Debug mode is off by default; `FLASK_DEBUG=1` enables it for local troubleshooting.

### 5. Exercise the API

In another terminal, log in using the password chosen during initialization. These examples use `curl` on macOS; on Windows PowerShell use `curl.exe` and an appropriate JSON file or use Postman to avoid shell-quoting differences.

```sh
curl -X PUT http://127.0.0.1:8080/login -H 'Content-Type: application/json' -d '{"email":"student@example.test","password":"YOUR_DEMO_PASSWORD"}'
```

Copy the returned `results` token, then:

```sh
curl http://127.0.0.1:8080/list_courses -H 'Authorization: Bearer YOUR_TOKEN'
curl -X POST http://127.0.0.1:8080/enroll_course_edition/1 -H 'Authorization: Bearer YOUR_TOKEN'
```

**Windows PowerShell without curl quoting:**

```powershell
$body = @{ email = "student@example.test"; password = "YOUR_DEMO_PASSWORD" } | ConvertTo-Json
$login = Invoke-RestMethod -Method Put -Uri "http://127.0.0.1:8080/login" -ContentType "application/json" -Body $body
$headers = @{ Authorization = "Bearer $($login.results)" }
Invoke-RestMethod -Uri "http://127.0.0.1:8080/list_courses" -Headers $headers
Invoke-RestMethod -Method Post -Uri "http://127.0.0.1:8080/enroll_course_edition/1" -Headers $headers
```

In Postman, use the endpoints above with your local host and synthetic demo credentials. Obtain a fresh token through `/login`; historical exported tokens are not included.

### 6. Tests and shutdown

Install pytest in the virtual environment and run `python -m pytest tests -q` using that environment's interpreter. This runs eight database-free regression cases and skips the one database integration test.

The integration test requires a **separate, freshly initialized disposable database** with the demo data: set its `PG*` variables, set `DEMO_PASSWORD` to the initializer password and `BSC_TEST_DB=1`, then run the same test command. It deliberately registers two synthetic students and fills course edition 1. Do not run it against a database you want to keep unchanged.

Stop Flask with Ctrl+C. Run `docker compose stop` to stop PostgreSQL while keeping its data; `docker compose start --wait` resumes it. Do not rerun initialization after a normal restart. The named volume retains your demo data.

## Validation

Fresh-schema initialization and all **9 regression/integration cases passed** on Python 3.13/PostgreSQL 14 on macOS. Tests covered malformed login bodies, a signed token without an ID, login connection cleanup, early report authorization, registration, login, duplicate enrolment and full-capacity rejection. Windows and Docker execution remain unverified on this host; no claim is made that every original endpoint has been fully audited.

# Architecture

## Overview

```mermaid
flowchart LR
    C[Postman / curl] -->|HTTP + JSON, Bearer token| A[Flask app<br/>src/api-projeto.py]
    A -->|parameterized SQL, psycopg2| D[(PostgreSQL)]
```

There is no ORM and no frontend. The API is a single Flask file. Each route opens its own psycopg2 connection (no connection pool) and closes it when it finishes. PostgreSQL runs in Docker (16) or locally.

## Request flow

```mermaid
sequenceDiagram
    participant Client
    participant Flask
    participant DB as PostgreSQL
    Client->>Flask: request with Authorization: Bearer token
    Flask->>Flask: token_required: verify signature and expiry, require id claim
    Flask->>DB: SELECT role FROM person WHERE person_id = id
    Flask->>Flask: route checks the role (staff, student or instructor)
    Flask->>DB: parameterized SQL in one transaction
    DB-->>Flask: rows, then commit or rollback
    Flask-->>Client: JSON with status, results or errors
```

## Authentication and authorization

- `PUT /login` checks the password against a Werkzeug hash and returns an HS256 JWT with the user id and a 2-hour expiry.
- The signing key comes from `JWT_SECRET_KEY`. If it is not set, a random key is generated at startup, so tokens do not survive a restart.
- The token carries only the user id. The `token_required` decorator looks up the role in the database on every request. A role change or a deleted user therefore takes effect immediately, and the role cannot be forged from the token.
- Each route checks the role it needs (see the endpoint table in the README).
- `POST /logout` is stateless: the client discards the token. There is no server-side revocation.

## Data model

```mermaid
erDiagram
    person ||--o| student : "is a"
    person ||--o| employee : "is a"
    employee ||--o| admstaff : "may be"
    employee ||--o| instructor : "may be"
    course ||--o{ courseedition : "offered as"
    instructor ||--o{ courseedition : "coordinates"
    course }o--o{ degreeprogram : "course_degreeprogram"
    instructor }o--o{ course : "instructor_course"
    student }o--o{ courseedition : "student_courseedition"
    student }o--o{ activity : "student_activity"
    student ||--o{ subject_grade : "receives"
    course ||--o{ subject_grade : "graded in"
```

- `person` holds login data and a `role`. `student` and `employee` extend it, and `admstaff` and `instructor` extend `employee`.
- A `course` is a subject, a `degreeprogram` is a programme, and a `courseedition` is one offering of a course (year, semester, capacity, coordinating instructor).
- Many-to-many relationships use junction tables.
- `student.area` is plain text that must match a `degreeprogram.type`. There is no foreign key on it, so the check is done in the API.
- The ONDA export of the model is in `docs/er-diagram.json`.

## Transactions and concurrency

- Write routes commit on success and roll back on any exception. `DELETE /delete_student/<id>` removes the student's enrolments, activities, grades and person rows in one transaction.
- `POST /enroll_course_edition/<id>` reads the edition with `SELECT ... FOR UPDATE`, so concurrent requests for the same edition queue up and the capacity check stays correct. The row lock is released at commit. The insert uses `ON CONFLICT DO NOTHING`, so repeating a request is safe.
- `POST /submit_grades` skips students who do not exist or whose programme does not include the course, and reports how many rows were inserted and skipped.
- `init_db.py` creates the schema, the seed data and the three demo accounts in one transaction. It has no DROP statements, so it fails on a database that already has the schema.

## Error handling and security notes

- All SQL is parameterized.
- Passwords are stored as Werkzeug hashes.
- Unexpected errors are logged on the server with a stack trace. Clients only get a generic message.
- Malformed JSON bodies are treated as empty objects and get a 400-style error in the `status` field.
- The demo credentials (`local-demo-only`, `*@example.test`) are synthetic and for local use only.

## Limitations

- The HTTP status is always 200 and the result is in the `status` field, with mixed numeric and string values.
- Business rules live in Python. There are no triggers or stored procedures.
- `/enroll_degree` only checks that the student's area matches the programme.
- No connection pooling, no rate limiting on `/login`, and no token revocation.
- It runs on the Flask development server. A real deployment would need a production WSGI server and HTTPS.
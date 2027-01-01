"""Initialize an EMPTY demo database. Never drops or replaces existing tables."""
import getpass
import importlib.util
import os
from pathlib import Path
from werkzeug.security import generate_password_hash

ROOT = Path(__file__).resolve().parent
DB_DIR = ROOT / 'db'
spec = importlib.util.spec_from_file_location('university_api', ROOT / 'api-projeto.py')
api = importlib.util.module_from_spec(spec)
spec.loader.exec_module(api)


def initialize(password):
    if not password:
        raise ValueError('Choose a non-empty demo account password.')
    conn = api.db_connection()
    try:
        with conn:
            with conn.cursor() as cur:
                cur.execute((DB_DIR / 'schema.sql').read_text(encoding='utf-8'))
                cur.execute((DB_DIR / 'seed.sql').read_text(encoding='utf-8'))
                ids = {}
                for role, email, name, phone in [
                    ('staff', 'admin@example.test', 'Demo Administrator', '100000001'),
                    ('instructor', 'teacher@example.test', 'Demo Teacher', '100000002'),
                    ('student', 'student@example.test', 'Demo Student', '100000003'),
                ]:
                    cur.execute('''INSERT INTO person (email, name, phone_number, address, password, role)
                        VALUES (%s, %s, %s, 'Demo address', %s, %s) RETURNING person_id''',
                        (email, name, phone, generate_password_hash(password), role))
                    person_id = cur.fetchone()[0]
                    ids[role] = person_id
                    if role == 'student':
                        cur.execute("INSERT INTO student (person_person_id, date_of_birth, area) VALUES (%s, '2000-01-01', 'Engenharia Informática')", (person_id,))
                    else:
                        cur.execute('INSERT INTO employee (person_person_id, hire_date) VALUES (%s, CURRENT_DATE)', (person_id,))
                        if role == 'staff':
                            cur.execute('INSERT INTO admstaff VALUES (%s)', (person_id,))
                        else:
                            cur.execute("INSERT INTO instructor VALUES ('Informatics', %s)", (person_id,))
                cur.execute('''INSERT INTO courseedition (edition_year, semester, capacity, course_course_id, instructor_employee_person_person_id)
                    VALUES (EXTRACT(YEAR FROM CURRENT_DATE)::integer, '1', 2, 101, %s)''', (ids['instructor'],))
                cur.execute('INSERT INTO instructor_course VALUES (%s, 101)', (ids['instructor'],))
    finally:
        conn.close()


if __name__ == '__main__':
    password = os.environ.get('DEMO_PASSWORD') or getpass.getpass('Password for the three local demo accounts: ')
    initialize(password)
    print('Database initialized. Demo logins: admin@example.test, teacher@example.test, student@example.test')
    print('Use the password you supplied. These are synthetic local-demo accounts.')

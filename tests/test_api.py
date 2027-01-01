"""Small regression checks; database integration is opt-in via BSC_TEST_DB=1."""
import importlib.util
import os
from pathlib import Path
from unittest.mock import MagicMock
import jwt
import pytest

ROOT = Path(__file__).resolve().parents[1]
spec = importlib.util.spec_from_file_location('api', ROOT / 'src' / 'api-projeto.py')
api = importlib.util.module_from_spec(spec)
spec.loader.exec_module(api)
api.app.config.update(TESTING=True, JWT_SECRET_KEY='test-secret-only-for-this-local-suite')


@pytest.fixture
def client():
    return api.app.test_client()


@pytest.mark.parametrize('body', [None, [], ['email'], 'text', 12])
def test_login_rejects_non_object_json(client, body):
    response = client.put('/login', json=body)
    assert response.get_json()['status'] == 'api_error'


def test_signed_token_without_user_id_is_rejected(client):
    token = jwt.encode({'other': 1}, api.app.config['JWT_SECRET_KEY'], algorithm='HS256')
    response = client.get('/students', headers={'Authorization': 'Bearer ' + token})
    assert response.get_json()['status'] == 401


def test_login_closes_connection_after_query_failure(client, monkeypatch):
    conn = MagicMock()
    conn.cursor.return_value.execute.side_effect = RuntimeError('database failure')
    monkeypatch.setattr(api, 'db_connection', lambda: conn)
    response = client.put('/login', json={'email': 'admin@example.test', 'password': 'test'})
    assert response.get_json()['status'] == 'internal_error'
    conn.cursor.return_value.close.assert_called_once()
    conn.close.assert_called_once()


def test_report_denies_access_before_opening_report_connection(client, monkeypatch):
    monkeypatch.setattr(api, 'get_user_role', lambda _: 'student')
    connect = MagicMock()
    monkeypatch.setattr(api, 'db_connection', connect)
    token = jwt.encode({'id': 3}, api.app.config['JWT_SECRET_KEY'], algorithm='HS256')
    assert client.get('/report', headers={'Authorization': 'Bearer ' + token}).get_json()['status'] == 401
    connect.assert_not_called()


@pytest.mark.skipif(os.environ.get('BSC_TEST_DB') != '1', reason='requires an isolated demo PostgreSQL database')
def test_registration_login_and_capacity(client):
    password = os.environ['DEMO_PASSWORD']
    def login(email):
        result = client.put('/login', json={'email': email, 'password': password}).get_json()
        assert result['status'] == 'success', result
        return {'Authorization': 'Bearer ' + result['results']}
    staff = login('admin@example.test')
    # Existing enrolment remains idempotent; a third student cannot exceed capacity=2.
    students = [login('student@example.test')]
    for n in (1, 2):
        email = f'regression{n}@example.test'
        result = client.post('/register/student', headers=staff, json={
            'email': email, 'password': password, 'name': f'Regression {n}',
            'phone_number': f'10000001{n}', 'address': 'Demo',
            'date_of_birth': '2000-01-01', 'area': 'Engenharia Informática',
        }).get_json()
        assert result['status'] == 'success', result
        students.append(login(email))
    for headers in students[:2]:
        assert client.post('/enroll_course_edition/1', headers=headers).get_json()['status'] == 200
    assert client.post('/enroll_course_edition/1', headers=students[0]).get_json()['status'] == 200
    rejected = client.post('/enroll_course_edition/1', headers=students[2]).get_json()
    assert rejected['status'] == 400 and rejected['errors'] == 'Course edition is full'
    details = client.get('/degree_details/Engenharia%20Informática', headers=staff).get_json()['results']
    assert next(row for row in details if row['course_edition_id'] == 1)['enrolled_count'] == 2

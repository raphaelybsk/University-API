-- Fresh-database schema using the original project model. No DROP commands.

CREATE TABLE person (
	person_id	 SERIAL,
	email	 VARCHAR(100) NOT NULL,
	name	 VARCHAR(100) NOT NULL,
	phone_number VARCHAR(512) NOT NULL,
	address	 TEXT NOT NULL,
	password	 TEXT NOT NULL,
	role	 TEXT NOT NULL,
	PRIMARY KEY(person_id)
);

CREATE TABLE employee (
	hire_date	 DATE,
	person_person_id INTEGER,
	PRIMARY KEY(person_person_id)
);

CREATE TABLE admstaff (
	employee_person_person_id INTEGER,
	PRIMARY KEY(employee_person_person_id)
);

CREATE TABLE student (
	date_of_birth	 DATE NOT NULL,
	enrolment_date	 DATE NOT NULL DEFAULT CURRENT_DATE,
	area		 TEXT NOT NULL,
	person_person_id INTEGER,
	PRIMARY KEY(person_person_id)
);

CREATE TABLE instructor (
	department		 VARCHAR(100) NOT NULL,
	employee_person_person_id INTEGER,
	PRIMARY KEY(employee_person_person_id)
);

CREATE TABLE course (
	course_id	 INTEGER,
	name	 VARCHAR(100) NOT NULL,
	description TEXT,
	credits	 INTEGER NOT NULL,
	PRIMARY KEY(course_id)
);

CREATE TABLE degreeprogram (
	type	 VARCHAR(512) DEFAULT '50',
	duration INTEGER NOT NULL,
	PRIMARY KEY(type)
);

CREATE TABLE courseedition (
	edition_id				 SERIAL NOT NULL,
	edition_year			 INTEGER NOT NULL,
	semester				 VARCHAR(5) NOT NULL,
	capacity				 INTEGER NOT NULL,
	course_course_id			 INTEGER,
	instructor_employee_person_person_id INTEGER NOT NULL,
	PRIMARY KEY(edition_id)
);

CREATE TABLE subject_grade (
	subject_id		 SERIAL,
	grade_grade		 FLOAT(5) NOT NULL,
	grade_evaluation_period	 VARCHAR(20) NOT NULL,
	student_person_person_id INTEGER NOT NULL,
	course_course_id	 INTEGER,
	PRIMARY KEY(subject_id,course_course_id)
);

CREATE TABLE course_degreeprogram (
	course_course_id	 INTEGER,
	degreeprogram_type VARCHAR(512) DEFAULT '50',
	PRIMARY KEY(course_course_id,degreeprogram_type)
);

CREATE TABLE instructor_course (
	instructor_employee_person_person_id INTEGER,
	course_course_id			 INTEGER,
	PRIMARY KEY(instructor_employee_person_person_id,course_course_id)
);

CREATE TABLE activity (
    activity_id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    fee FLOAT NOT NULL
);

CREATE TABLE student_courseedition (
    student_id INTEGER NOT NULL,
    course_edition_id INTEGER NOT NULL,
    PRIMARY KEY (student_id, course_edition_id),
    FOREIGN KEY (student_id) REFERENCES student(person_person_id),
    FOREIGN KEY (course_edition_id) REFERENCES courseedition(edition_id)
);

CREATE TABLE student_activity (
    student_id INTEGER NOT NULL,
    activity_id INTEGER NOT NULL,
    PRIMARY KEY (student_id, activity_id),
    FOREIGN KEY (student_id) REFERENCES student(person_person_id),
    FOREIGN KEY (activity_id) REFERENCES activity(activity_id)
);

ALTER TABLE student ADD CONSTRAINT student_fk1 FOREIGN KEY (person_person_id) REFERENCES person(person_id);
ALTER TABLE course ADD UNIQUE (name);
ALTER TABLE courseedition ADD CONSTRAINT courseedition_fk1 FOREIGN KEY (course_course_id) REFERENCES course(course_id);
ALTER TABLE courseedition ADD CONSTRAINT courseedition_fk2 FOREIGN KEY (instructor_employee_person_person_id) REFERENCES instructor(employee_person_person_id);
ALTER TABLE instructor ADD CONSTRAINT instructor_fk1 FOREIGN KEY (employee_person_person_id) REFERENCES employee(person_person_id);
ALTER TABLE person ADD UNIQUE (email, phone_number);
ALTER TABLE admstaff ADD CONSTRAINT admstaff_fk1 FOREIGN KEY (employee_person_person_id) REFERENCES employee(person_person_id);
ALTER TABLE employee ADD CONSTRAINT employee_fk1 FOREIGN KEY (person_person_id) REFERENCES person(person_id);
ALTER TABLE subject_grade ADD CONSTRAINT subject_grade_fk1 FOREIGN KEY (student_person_person_id) REFERENCES student(person_person_id);
ALTER TABLE subject_grade ADD CONSTRAINT subject_grade_fk2 FOREIGN KEY (course_course_id) REFERENCES course(course_id);
ALTER TABLE course_degreeprogram ADD CONSTRAINT course_degreeprogram_fk1 FOREIGN KEY (course_course_id) REFERENCES course(course_id);
ALTER TABLE course_degreeprogram ADD CONSTRAINT course_degreeprogram_fk2 FOREIGN KEY (degreeprogram_type) REFERENCES degreeprogram(type);
ALTER TABLE instructor_course ADD CONSTRAINT instructor_course_fk1 FOREIGN KEY (instructor_employee_person_person_id) REFERENCES instructor(employee_person_person_id);
ALTER TABLE instructor_course ADD CONSTRAINT instructor_course_fk2 FOREIGN KEY (course_course_id) REFERENCES course(course_id);

-- Original non-personal course, programme and activity examples.

INSERT INTO degreeprogram (type, duration) VALUES 
('Engenharia Informática', 3),
('Direito', 3),
('Criminologia', 3),
('Economia', 3),
('Medicina', 5);

INSERT INTO course (course_id, name, description, credits) VALUES
(101, 'C1EI', 'Cadeira 1 - EI', 6),
(102, 'C2EI', 'Cadeira 2 - EI', 6),
(103, 'C3EI', 'Cadeira 3 - EI', 6),
(104, 'C4EI', 'Cadeira 4 - EI', 6),
(105, 'C5EI', 'Cadeira 5 - EI', 6),
(106, 'C6EI', 'Cadeira 6 - EI', 6),
(107, 'C7EI', 'Cadeira 7 - EI', 6),
(108, 'C8EI', 'Cadeira 8 - EI', 6),
(109, 'C9EI', 'Cadeira 9 - EI', 6),
(110, 'C10EI', 'Cadeira 10 - EI', 6),
(111, 'C11EI', 'Cadeira 11 - EI', 6),
(112, 'C12EI', 'Cadeira 12 - EI', 6);

INSERT INTO course (course_id, name, description, credits) VALUES
(201, 'C1M', 'Cadeira 1 - M', 6),
(202, 'C2M', 'Cadeira 2 - M', 6),
(203, 'C3M', 'Cadeira 3 - M', 6),
(204, 'C4M', 'Cadeira 4 - M', 6),
(205, 'C5M', 'Cadeira 5 - M', 6),
(206, 'C6M', 'Cadeira 6 - M', 6),
(207, 'C7M', 'Cadeira 7 - M', 6),
(208, 'C8M', 'Cadeira 8 - M', 6),
(209, 'C9M', 'Cadeira 9 - M', 6),
(210, 'C10M', 'Cadeira 10 - M', 6),
(211, 'C11M', 'Cadeira 11 - M', 6),
(212, 'C12M', 'Cadeira 12 - M', 6),
(213, 'C13M', 'Cadeira 13 - M', 6),
(214, 'C14M', 'Cadeira 14 - M', 6),
(215, 'C15M', 'Cadeira 15 - M', 6),
(216, 'C16M', 'Cadeira 16 - M', 6),
(217, 'C17M', 'Cadeira 17 - M', 6),
(218, 'C18M', 'Cadeira 18 - M', 6),
(219, 'C19M', 'Cadeira 19 - M', 6),
(220, 'C20M', 'Cadeira 20 - M', 6);

INSERT INTO course (course_id, name, description, credits) VALUES
(301, 'C1D', 'Cadeira 1 - D', 6),
(302, 'C2D', 'Cadeira 2 - D', 6),
(303, 'C3D', 'Cadeira 3 - D', 6),
(304, 'C4D', 'Cadeira 4 - D', 6),
(305, 'C5D', 'Cadeira 5 - D', 6),
(306, 'C6D', 'Cadeira 6 - D', 6),
(307, 'C7D', 'Cadeira 7 - D', 6),
(308, 'C8D', 'Cadeira 8 - D', 6),
(309, 'C9D', 'Cadeira 9 - D', 6),
(310, 'C10D', 'Cadeira 10 - D', 6),
(311, 'C11D', 'Cadeira 11 - D', 6),
(312, 'C12D', 'Cadeira 12 - D', 6);

INSERT INTO course (course_id, name, description, credits) VALUES
(401, 'C1C', 'Cadeira 1 - C', 6),
(402, 'C2C', 'Cadeira 2 - C', 6),
(403, 'C3C', 'Cadeira 3 - C', 6),
(404, 'C4C', 'Cadeira 4 - C', 6),
(405, 'C5C', 'Cadeira 5 - C', 6),
(406, 'C6C', 'Cadeira 6 - C', 6),
(407, 'C7C', 'Cadeira 7 - C', 6),
(408, 'C8C', 'Cadeira 8 - C', 6),
(409, 'C9C', 'Cadeira 9 - C', 6),
(410, 'C10C', 'Cadeira 10 - C', 6),
(411, 'C11C', 'Cadeira 11 - C', 6),
(412, 'C12C', 'Cadeira 12 - C', 6);

INSERT INTO course (course_id, name, description, credits) VALUES
(501, 'C1E', 'Cadeira 1 - E', 6),
(502, 'C2E', 'Cadeira 2 - E', 6),
(503, 'C3E', 'Cadeira 3 - E', 6),
(504, 'C4E', 'Cadeira 4 - E', 6),
(505, 'C5E', 'Cadeira 5 - E', 6),
(506, 'C6E', 'Cadeira 6 - E', 6),
(507, 'C7E', 'Cadeira 7 - E', 6),
(508, 'C8E', 'Cadeira 8 - E', 6),
(509, 'C9E', 'Cadeira 9 - E', 6),
(510, 'C10E', 'Cadeira 10 - E', 6),
(511, 'C11E', 'Cadeira 11 - E', 6),
(512, 'C12E', 'Cadeira 12 - E', 6);

INSERT INTO activity (name, fee) VALUES
('Futebol', 10),
('Teatro', 5),
('Xadrez', 5),
('Voluntariado', 0),
('Ginástica', 10);

INSERT INTO course_degreeprogram (course_course_id, degreeprogram_type) VALUES
(101, 'Engenharia Informática'), (102, 'Engenharia Informática'), (103, 'Engenharia Informática'), (104, 'Engenharia Informática'),
(105, 'Engenharia Informática'), (106, 'Engenharia Informática'), (107, 'Engenharia Informática'), (108, 'Engenharia Informática'),
(109, 'Engenharia Informática'), (110, 'Engenharia Informática'), (111, 'Engenharia Informática'), (112, 'Engenharia Informática');

INSERT INTO course_degreeprogram (course_course_id, degreeprogram_type) VALUES
(201, 'Medicina'), (202, 'Medicina'), (203, 'Medicina'), (204, 'Medicina'), (205, 'Medicina'), (206, 'Medicina'),
(207, 'Medicina'), (208, 'Medicina'), (209, 'Medicina'), (210, 'Medicina'), (211, 'Medicina'), (212, 'Medicina'),
(213, 'Medicina'), (214, 'Medicina'), (215, 'Medicina'), (216, 'Medicina'), (217, 'Medicina'), (218, 'Medicina'),
(219, 'Medicina'), (220, 'Medicina');

INSERT INTO course_degreeprogram (course_course_id, degreeprogram_type) VALUES
(301, 'Direito'), (302, 'Direito'), (303, 'Direito'), (304, 'Direito'),
(305, 'Direito'), (306, 'Direito'), (307, 'Direito'), (308, 'Direito'),
(309, 'Direito'), (310, 'Direito'), (311, 'Direito'), (312, 'Direito');

INSERT INTO course_degreeprogram (course_course_id, degreeprogram_type) VALUES
(401, 'Criminologia'), (402, 'Criminologia'), (403, 'Criminologia'), (404, 'Criminologia'),
(405, 'Criminologia'), (406, 'Criminologia'), (407, 'Criminologia'), (408, 'Criminologia'),
(409, 'Criminologia'), (410, 'Criminologia'), (411, 'Criminologia'), (412, 'Criminologia');

INSERT INTO course_degreeprogram (course_course_id, degreeprogram_type) VALUES
(501, 'Economia'), (502, 'Economia'), (503, 'Economia'), (504, 'Economia'),
(505, 'Economia'), (506, 'Economia'), (507, 'Economia'), (508, 'Economia'),
(509, 'Economia'), (510, 'Economia'), (511, 'Economia'), (512, 'Economia');

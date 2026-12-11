CREATE DATABASE IF NOT EXISTS language_portal
  CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE language_portal;

DROP TABLE IF EXISTS applications;
DROP TABLE IF EXISTS course_prices;
DROP TABLE IF EXISTS tariffs;
DROP TABLE IF EXISTS courses;

CREATE TABLE courses (
  id          TINYINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
  code        VARCHAR(20)  NOT NULL UNIQUE,
  name        VARCHAR(100) NOT NULL,
  description TEXT         NOT NULL,
  price_from  SMALLINT UNSIGNED NOT NULL COMMENT 'цена «от», руб. за занятие'
) ENGINE=InnoDB;

)
CREATE TABLE tariffs (
  id          TINYINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
  code        VARCHAR(20)  NOT NULL UNIQUE,
  name        VARCHAR(50)  NOT NULL,
  description VARCHAR(255) NOT NULL
) ENGINE=InnoDB;


CREATE TABLE course_prices (
  course_id TINYINT UNSIGNED NOT NULL,
  tariff_id TINYINT UNSIGNED NOT NULL,
  price     SMALLINT UNSIGNED NOT NULL COMMENT 'руб. за занятие',
  PRIMARY KEY (course_id, tariff_id),
  FOREIGN KEY (course_id) REFERENCES courses(id),
  FOREIGN KEY (tariff_id) REFERENCES tariffs(id)
) ENGINE=InnoDB;


CREATE TABLE applications (
  id         INT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
  full_name  VARCHAR(150) NOT NULL,
  phone      CHAR(17)     NOT NULL COMMENT 'формат +7(XXX)-XXX-XX-XX',
  email      VARCHAR(255) NOT NULL,
  course_id  TINYINT UNSIGNED NOT NULL,
  consent    TINYINT(1)   NOT NULL DEFAULT 1 COMMENT 'согласие на обработку персональных данных',
  created_at TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (course_id) REFERENCES courses(id)
) ENGINE=InnoDB;

INSERT INTO courses (id, code, name, description, price_from) VALUES
 (1, 'english', 'Английский язык',   'Интенсивный онлайн курс, который подходит взрослым людям любого возраста, желающим говорить бегло на самом популярном языке мира.', 500),
 (2, 'chinese', 'Китайский язык',    'Интенсивный онлайн курс, который подходит людям любого возраста, желающим свободно общаться на одном из самых перспективных языков мира.', 700),
 (3, 'italian', 'Итальянский язык',  'Курс для людей, отправляющихся в путешествие по Италии, Швейцарии, Сан-Марино или Ватикану. Владея итальянским языком, Вы всегда сможете сориентироваться в сложных ситуациях во время туристической поездки и будете чувствовать себя уверенно.', 650),
 (4, 'spanish', 'Испанский язык',    'Интенсивный курс онлайн обучения для тех, кто желает разговаривать на иностранном языке свободно и без акцента.', 600);

INSERT INTO tariffs (id, code, name, description) VALUES
 (1, 'profitable', 'Выгодный',    'Дешевле, но без отмен и переносов.'),
 (2, 'comfort',    'Комфортный',  'Дороже, но можно отменять уроки.'),
 (3, 'intensive',  'Усиленный',   'Избранные преподаватели и сопровождение методиста.');

INSERT INTO course_prices (course_id, tariff_id, price) VALUES
 (1,1,500),(1,2,550),(1,3,650),
 (2,1,700),(2,2,760),(2,3,820),
 (3,1,650),(3,2,720),(3,3,800),
 (4,1,600),(4,2,700),(4,3,780);

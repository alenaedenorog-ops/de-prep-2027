-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Хост: 127.0.0.1
-- Время создания: Дек 11 2026 г., 08:07
-- Версия сервера: 10.4.32-MariaDB
-- Версия PHP: 8.2.12

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- База данных: `language_portal`
--

-- --------------------------------------------------------

--
-- Структура таблицы `applications`
--

CREATE TABLE `applications` (
  `id` int(10) UNSIGNED NOT NULL,
  `full_name` varchar(150) NOT NULL,
  `phone` char(17) NOT NULL COMMENT 'формат +7(XXX)-XXX-XX-XX',
  `email` varchar(255) NOT NULL,
  `course_id` tinyint(3) UNSIGNED NOT NULL,
  `consent` tinyint(1) NOT NULL DEFAULT 1 COMMENT 'согласие на обработку персональных данных',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Дамп данных таблицы `applications`
--

INSERT INTO `applications` (`id`, `full_name`, `phone`, `email`, `course_id`, `consent`, `created_at`) VALUES
(1, 'Лев толстой', '+7(988)-789-67-87', 'skskaks@gmail.com', 1, 1, '2026-12-11 06:56:26'),
(2, 'алена кошкина', '+7(888)-888-88-88', 'asas@gmail.com', 4, 1, '2026-12-11 06:58:12'),
(3, 'саша иванова', '+7(777)-777-77-77', 'sasadad@gmail.com', 3, 1, '2026-12-11 06:58:53');

-- --------------------------------------------------------

--
-- Структура таблицы `courses`
--

CREATE TABLE `courses` (
  `id` tinyint(3) UNSIGNED NOT NULL,
  `code` varchar(20) NOT NULL,
  `name` varchar(100) NOT NULL,
  `description` text NOT NULL,
  `price_from` smallint(5) UNSIGNED NOT NULL COMMENT 'цена «от», руб. за занятие'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Дамп данных таблицы `courses`
--

INSERT INTO `courses` (`id`, `code`, `name`, `description`, `price_from`) VALUES
(1, 'english', 'Английский язык', 'Интенсивный онлайн курс, который подходит взрослым людям любого возраста, желающим говорить бегло на самом популярном языке мира.', 500),
(2, 'chinese', 'Китайский язык', 'Интенсивный онлайн курс, который подходит людям любого возраста, желающим свободно общаться на одном из самых перспективных языков мира.', 700),
(3, 'italian', 'Итальянский язык', 'Курс для людей, отправляющихся в путешествие по Италии, Швейцарии, Сан-Марино или Ватикану. Владея итальянским языком, Вы всегда сможете сориентироваться в сложных ситуациях во время туристической поездки и будете чувствовать себя уверенно.', 650),
(4, 'spanish', 'Испанский язык', 'Интенсивный курс онлайн обучения для тех, кто желает разговаривать на иностранном языке свободно и без акцента.', 600);

-- --------------------------------------------------------

--
-- Структура таблицы `course_prices`
--

CREATE TABLE `course_prices` (
  `course_id` tinyint(3) UNSIGNED NOT NULL,
  `tariff_id` tinyint(3) UNSIGNED NOT NULL,
  `price` smallint(5) UNSIGNED NOT NULL COMMENT 'руб. за занятие'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Дамп данных таблицы `course_prices`
--

INSERT INTO `course_prices` (`course_id`, `tariff_id`, `price`) VALUES
(1, 1, 500),
(1, 2, 550),
(1, 3, 650),
(2, 1, 700),
(2, 2, 760),
(2, 3, 820),
(3, 1, 650),
(3, 2, 720),
(3, 3, 800),
(4, 1, 600),
(4, 2, 700),
(4, 3, 780);

-- --------------------------------------------------------

--
-- Структура таблицы `tariffs`
--

CREATE TABLE `tariffs` (
  `id` tinyint(3) UNSIGNED NOT NULL,
  `code` varchar(20) NOT NULL,
  `name` varchar(50) NOT NULL,
  `description` varchar(255) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Дамп данных таблицы `tariffs`
--

INSERT INTO `tariffs` (`id`, `code`, `name`, `description`) VALUES
(1, 'profitable', 'Выгодный', 'Дешевле, но без отмен и переносов.'),
(2, 'comfort', 'Комфортный', 'Дороже, но можно отменять уроки.'),
(3, 'intensive', 'Усиленный', 'Избранные преподаватели и сопровождение методиста.');

--
-- Индексы сохранённых таблиц
--

--
-- Индексы таблицы `applications`
--
ALTER TABLE `applications`
  ADD PRIMARY KEY (`id`),
  ADD KEY `course_id` (`course_id`);

--
-- Индексы таблицы `courses`
--
ALTER TABLE `courses`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `code` (`code`);

--
-- Индексы таблицы `course_prices`
--
ALTER TABLE `course_prices`
  ADD PRIMARY KEY (`course_id`,`tariff_id`),
  ADD KEY `tariff_id` (`tariff_id`);

--
-- Индексы таблицы `tariffs`
--
ALTER TABLE `tariffs`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `code` (`code`);

--
-- AUTO_INCREMENT для сохранённых таблиц
--

--
-- AUTO_INCREMENT для таблицы `applications`
--
ALTER TABLE `applications`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT для таблицы `courses`
--
ALTER TABLE `courses`
  MODIFY `id` tinyint(3) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT для таблицы `tariffs`
--
ALTER TABLE `tariffs`
  MODIFY `id` tinyint(3) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- Ограничения внешнего ключа сохраненных таблиц
--

--
-- Ограничения внешнего ключа таблицы `applications`
--
ALTER TABLE `applications`
  ADD CONSTRAINT `applications_ibfk_1` FOREIGN KEY (`course_id`) REFERENCES `courses` (`id`);

--
-- Ограничения внешнего ключа таблицы `course_prices`
--
ALTER TABLE `course_prices`
  ADD CONSTRAINT `course_prices_ibfk_1` FOREIGN KEY (`course_id`) REFERENCES `courses` (`id`),
  ADD CONSTRAINT `course_prices_ibfk_2` FOREIGN KEY (`tariff_id`) REFERENCES `tariffs` (`id`);
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;

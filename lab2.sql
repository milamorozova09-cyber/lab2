
-- ЛАБОРАТОРНАЯ РАБОТА № 2. СОЗДАНИЕ ЗАПРОСОВ (PostgreSQL)
-- ВАРИАНТ 15. 
-- База данных: college_schedule
-- =========================================================

-- =========================================================
-- 0. ПРОВЕРКА ИСХОДНЫХ ДАННЫХ
-- =========================================================

SELECT * FROM public.groups;
SELECT * FROM public.schedule;

SELECT DISTINCT group_number
FROM public.groups
ORDER BY group_number;

SELECT DISTINCT weekday
FROM public.schedule
ORDER BY weekday;


-- =========================================================
-- ЗАДАНИЕ 1
-- «Выбрать лаборатории, которые заняты по понедельникам 2 парой».
-- =========================================================

SELECT DISTINCT lab_number
FROM public.schedule
WHERE weekday = 'Понедельник'
  AND lesson_number = 2
ORDER BY lab_number;


-- =========================================================
-- ЗАДАНИЕ 2
-- «Выбрать группы 2 курса, которые занимаются в 106 лаборатории
-- по средам».
-- Диапазон 200–299 нужно сверить с фактической нумерацией групп.
-- =========================================================

SELECT DISTINCT g.group_number
FROM public.groups AS g
INNER JOIN public.schedule AS s
    ON s.group_number = g.group_number
WHERE g.group_number BETWEEN 200 AND 299
  AND s.lab_number = 106
  AND s.weekday = 'Среда'
ORDER BY g.group_number;


-- =========================================================
-- ЗАДАНИЕ 3
-- «Создать таблицу, содержащую данные 1 запроса с указанием
-- всех данных таблицы "расписание" и групп, которыми будут
-- заняты лаборатории».
-- =========================================================

CREATE TABLE public.variant15_table AS
SELECT
    s.group_number,
    s.lab_number,
    s.discipline,
    s.weekday,
    s.lesson_number,
    g.max_people,
    g.faculty_code,
    g.curator
FROM public.schedule AS s
INNER JOIN public.groups AS g
    ON g.group_number = s.group_number
WHERE s.weekday = 'Понедельник'
  AND s.lesson_number = 2;

SELECT *
FROM public.variant15_table
ORDER BY lab_number, group_number;


-- =========================================================
-- ЗАДАНИЕ 4
-- «В созданную таблицу, добавить расписание занятий всех групп
-- первого курса».
-- Диапазон 100–199 нужно сверить с фактической нумерацией групп.
-- =========================================================

INSERT INTO public.variant15_table
    (group_number, lab_number, discipline, weekday,
     lesson_number, max_people, faculty_code, curator)
SELECT
    s.group_number,
    s.lab_number,
    s.discipline,
    s.weekday,
    s.lesson_number,
    g.max_people,
    g.faculty_code,
    g.curator
FROM public.schedule AS s
INNER JOIN public.groups AS g
    ON g.group_number = s.group_number
WHERE g.group_number BETWEEN 100 AND 199;

SELECT *
FROM public.variant15_table
ORDER BY group_number, weekday, lesson_number;


-- =========================================================
-- ЗАДАНИЕ 5
-- «В созданной таблице сдвинуть все пары на одну вверх
-- по вторникам, четвергам и субботам».
-- Сдвиг вверх трактуется как уменьшение номера пары на 1.
-- Пары с номером 1 не меняем, чтобы не получить номер 0.
-- =========================================================

UPDATE public.variant15_table
SET lesson_number = lesson_number - 1
WHERE weekday IN ('Вторник', 'Четверг', 'Суббота')
  AND lesson_number > 1;

SELECT *
FROM public.variant15_table
WHERE weekday IN ('Вторник', 'Четверг', 'Суббота')
ORDER BY weekday, lesson_number, lab_number;


-- =========================================================
-- ЗАДАНИЕ 6
-- «Удалить из созданной таблицы все занятия в 106 лаборатории
-- по понедельникам».
-- =========================================================

DELETE FROM public.variant15_table
WHERE lab_number = 106
  AND weekday = 'Понедельник';

-- Проверка: результат должен быть пустым.
SELECT *
FROM public.variant15_table
WHERE lab_number = 106
  AND weekday = 'Понедельник';


-- =========================================================
-- ЗАДАНИЕ 7
-- «Посчитать количество занятий по дням недели для каждой
-- лаборатории».
-- =========================================================

SELECT
    lab_number,
    weekday,
    COUNT(*) AS lesson_count
FROM public.variant15_table
GROUP BY lab_number, weekday
ORDER BY lab_number, weekday;

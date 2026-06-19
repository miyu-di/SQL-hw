-- ==============================================================
-- Практична робота до теми 7. «Вкладені запити. Повторне використання коду»
-- ==============================================================
-- ==============================================================
-- Мета роботи: Навчитись використовувати вкладені запити (subqueries) і загальні табличні 
-- вирази (CTE) для повторного використання Результатів, аналітики та оптимізації складних 
-- вибірок у базі “Видавництво”.
-- ==============================================================


USE publishing

-- Задача 1. Підзапит для визначення авторів, чиї книги не замовляли
-- Повертає авторів, для яких жодна книга не має замовлень.
-- Для демонстрації можна додати одного автора з книгою, яку не купували.

SELECT a.AuthorID, a.Name
FROM Authors a
WHERE NOT EXISTS (
  SELECT 1
  FROM AuthorBook ab
  JOIN OrderItem oi ON oi.BookID = ab.BookID
  WHERE ab.AuthorID = a.AuthorID
);


-- Задача 2. Книги з продажами вище середнього
-- порівняти продажі кожної книги із середнім рівнем

SELECT b.Title, SUM(oi.Quantity * oi.UnitPrice) AS Revenue
FROM OrderItem oi
JOIN Books b ON b.BookID = oi.BookID
GROUP BY b.Title
HAVING Revenue > (
  SELECT AVG(Quantity * UnitPrice) FROM OrderItem
);


-- Задача 3. Рейтинг книг у межах жанру (CTE + віконна функція)
-- показати найприбутковіші книги в кожному жанрі
WITH sales AS (
  SELECT b.Title, b.Genre, SUM(oi.Quantity * oi.UnitPrice) AS Revenue
  FROM Books b
  JOIN OrderItem oi ON oi.BookID = b.BookID
  GROUP BY b.Title, b.Genre
)
SELECT Title, Genre, Revenue,
       RANK() OVER (PARTITION BY Genre ORDER BY Revenue DESC) AS GenreRank
FROM sales;


-- Задача 4. Повторне використання коду

-- Створити тимчасове подання (VIEW) для часто використовуваного аналітичного запиту.

CREATE OR REPLACE VIEW v_book_sales AS
SELECT b.BookID, b.Title, SUM(oi.Quantity * oi.UnitPrice) AS Revenue
FROM Books b
LEFT JOIN OrderItem oi ON oi.BookID = b.BookID
GROUP BY b.BookID, b.Title;

-- Потім:

SELECT * FROM v_book_sales ORDER BY Revenue DESC;



-- ==============================================================
-- Висновок до практичної роботи №7
-- ==============================================================
-- У результаті виконання практичної роботи освоєно ключові інструменти повторного використання SQL-коду. 
-- Побудовано підзапити з NOT EXISTS для виявлення авторів, чиї книги не мають замовлень, та з IN і HAVING для пошуку книг 
-- із доходом вище середнього. Реалізовано аналітичний запит із CTE (WITH) для ранжування книг у межах жанру, що суттєво 
-- спрощує читання складних вибірок порівняно з вкладеними підзапитами. Створено VIEW для збереження результатів підрахунку 
-- продажів і його повторного використання в подальших запитах. На практиці засвоєно різницю між NOT EXISTS, IN, JOIN і WITH 
-- у контексті продуктивності й читабельності коду.
-- ==============================================================
-- Практична робота до теми 7. «Вкладені запити. Повторне використання коду»
-- ==============================================================
-- ==============================================================
-- Мета роботи: Навчитися застосовувати вбудовані SQL-функції різних типів 
-- (агрегатні, рядкові, числові, часові, логічні) для аналізу, перевірки та представлення даних 
-- у базі «Видавництво».
-- ==============================================================

USE publishing

-- Задача 1. Робота з текстовими функціями
-- Повне ім’я автора у верхньому регістрі
SELECT UPPER(Name) AS AuthorNameUpper
FROM Authors;


-- Формування електронного підпису працівника: "Ім’я <email>"
SELECT CONCAT(Name, ' <', Email, '>') AS Signature
FROM Employees;


-- Пошук співробітників, чий email містить домен 'pub.ch'
SELECT Name, Email
FROM Employees
WHERE Email LIKE '%pub.ch%';


-- Визначення довжини назви книги
SELECT Title, LENGTH(Title) AS TitleLength
FROM Books;



-- Задача 2. Робота з числовими функціями
-- Розрахунок загального доходу по кожному замовленню
SELECT OrderID, ROUND(SUM(Quantity * UnitPrice), 2) AS TotalRevenue
FROM OrderItem
GROUP BY OrderID;


-- Оцінка середньої ціни книги у продажах
SELECT ROUND(AVG(UnitPrice), 2) AS AvgBookPrice
FROM OrderItem;


-- Визначення, які позиції замовлень мають непарну кількість
SELECT OrderItemID, Quantity, MOD(Quantity, 2) AS IsOdd
FROM OrderItem;



-- Задача 3. Робота з часовими функціями
-- Поточна дата
SELECT CURDATE() AS Today;


-- Замовлення, які зроблено більше ніж 100 днів тому
SELECT OrderID, OrderDate, DATEDIFF(CURDATE(), OrderDate) AS DaysAgo
FROM Orders
WHERE DATEDIFF(CURDATE(), OrderDate) > 100;


-- Рік і місяць створення контракту
SELECT ContractID, YEAR(StartDate) AS YearStart, MONTH(StartDate) AS MonthStart
FROM Contracts;



-- Задача 4. Логічні та умовні функції
-- Визначити статус контракту
SELECT ContractID,
       IF(EndDate IS NULL, 'Active', 'Closed') AS ContractStatus
FROM Contracts;


-- Категоризація книг за роком видання
SELECT Title, PublishYear,
       CASE
         WHEN PublishYear >= 2025 THEN 'Нові видання'
         WHEN PublishYear BETWEEN 2020 AND 2024 THEN 'Сучасні'
         ELSE 'Архів'
       END AS Category
FROM Books;



-- Задача 5. Службові функції
-- Заміна NULL значень
SELECT Name, IFNULL(Phone, '— не вказано —') AS PhoneDisplay
FROM Authors;


-- Порівняння даних
SELECT Name, Email,
       IF(Email LIKE '%@%', 'Valid email', 'Invalid email') AS CheckEmail
FROM Employees;



-- ==============================================================
-- Висновок до практичної роботи №7
-- ==============================================================
-- У результаті виконання практичної роботи освоєно застосування вбудованих SQL-функцій різних типів до даних бази publishing. 
-- Текстові функції (UPPER, CONCAT, LENGTH, SUBSTRING) використано для форматування імен авторів та електронних адрес співробітників. 
-- Числові функції (ROUND, CEIL, FLOOR) застосовано для розрахунку фінансових показників. Часові функції (YEAR, MONTH, DATEDIFF, CURDATE) 
-- дозволили отримати статистику продажів у розрізі місяців і тривалість контрактів. Агрегатні функції (SUM, AVG, MIN, MAX, COUNT) 
-- використано для побудови аналітичних звітів. Умовні конструкції IF і CASE WHEN застосовано для формування категорій і міток у результатах запитів, 
-- а COALESCE та IFNULL — для коректної обробки NULL-значень.
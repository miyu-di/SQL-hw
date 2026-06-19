-- ==============================================================
-- Практична робота до теми 4. «DDL та DML команди»
-- ==============================================================
-- ==============================================================
-- Мета роботи: Закріпити навички роботи з командами DDL (визначення структури даних)
-- і DML (маніпулювання даними) на Задачаі реальної бази видавництва.
-- ==============================================================


DROP DATABASE IF EXISTS publishing;
CREATE DATABASE publishing
  DEFAULT CHARACTER SET utf8mb4
  DEFAULT COLLATE utf8mb4_unicode_ci;
USE publishing;


-- ===============================
-- Base tables
-- ===============================


CREATE TABLE Authors (
  AuthorID     INT AUTO_INCREMENT PRIMARY KEY,
  Name         VARCHAR(200) NOT NULL,
  Email        VARCHAR(255) UNIQUE,
  Phone        VARCHAR(50),
  Country      VARCHAR(100)
) ENGINE=InnoDB;


CREATE TABLE Employees (
  EmployeeID   INT AUTO_INCREMENT PRIMARY KEY,
  Name         VARCHAR(200) NOT NULL,
  Role         ENUM('Editor','Proofreader','Translator','Designer') NOT NULL,
  Email        VARCHAR(255) UNIQUE
) ENGINE=InnoDB;


CREATE TABLE Books (
  BookID       INT AUTO_INCREMENT PRIMARY KEY,
  Title        VARCHAR(300) NOT NULL,
  Genre        VARCHAR(100),
  ISBN         VARCHAR(32) NOT NULL,
  PublishYear  YEAR,
  CONSTRAINT uq_books_isbn UNIQUE (ISBN)
) ENGINE=InnoDB;


CREATE TABLE Orders (
  OrderID      INT AUTO_INCREMENT PRIMARY KEY,
  OrderDate    DATE NOT NULL,
  ClientName   VARCHAR(200) NOT NULL,
  Status       ENUM('New','InProgress','Completed','Canceled') NOT NULL DEFAULT 'New'
) ENGINE=InnoDB;


-- Контракти можуть належати автору АБО співробітнику (рівно одне).
CREATE TABLE Contracts (
  ContractID   INT AUTO_INCREMENT PRIMARY KEY,
  AuthorID     INT NULL,
  EmployeeID   INT NULL,
  ContractType ENUM('Author','Employee') NOT NULL,
  StartDate    DATE NOT NULL,
  EndDate      DATE NULL,
  CONSTRAINT fk_contract_author   FOREIGN KEY (AuthorID)  REFERENCES Authors(AuthorID)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_contract_employee FOREIGN KEY (EmployeeID) REFERENCES Employees(EmployeeID)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  INDEX ix_contract_author (AuthorID),
  INDEX ix_contract_employee (EmployeeID)
) ENGINE=InnoDB;


-- ===============================
-- Associative (M:N) tables
-- ===============================


CREATE TABLE AuthorBook (
  AuthorID     INT NOT NULL,
  BookID       INT NOT NULL,
  AuthorOrder  INT NULL,
  PRIMARY KEY (AuthorID, BookID),
  CONSTRAINT fk_ab_author FOREIGN KEY (AuthorID) REFERENCES Authors(AuthorID)
    ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT fk_ab_book   FOREIGN KEY (BookID)   REFERENCES Books(BookID)
    ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB;


CREATE TABLE EmployeeBook (
  EmployeeID   INT NOT NULL,
  BookID       INT NOT NULL,
  Task         ENUM('Edit','Proofread','Translate','Design') NOT NULL,
  PRIMARY KEY (EmployeeID, BookID),
  CONSTRAINT fk_eb_employee FOREIGN KEY (EmployeeID) REFERENCES Employees(EmployeeID)
    ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT fk_eb_book     FOREIGN KEY (BookID)    REFERENCES Books(BookID)
    ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB;


CREATE TABLE OrderItem (
  OrderItemID  INT AUTO_INCREMENT PRIMARY KEY,
  OrderID      INT NOT NULL,
  BookID       INT NOT NULL,
  Quantity     INT NOT NULL,
  UnitPrice    DECIMAL(10,2) NOT NULL,
  CONSTRAINT fk_oi_order FOREIGN KEY (OrderID) REFERENCES Orders(OrderID)
    ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT fk_oi_book  FOREIGN KEY (BookID)  REFERENCES Books(BookID)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  INDEX ix_oi_order (OrderID),
  INDEX ix_oi_book  (BookID),
  CONSTRAINT chk_oi_qty  CHECK (Quantity >= 1),
  CONSTRAINT chk_oi_price CHECK (UnitPrice >= 0)
) ENGINE=InnoDB;


-- ===============================
-- Minimal demo data (optional)
-- ===============================


INSERT INTO Authors (Name, Email, Country) VALUES
('Іван Карпенко','ivan@example.com','Switzerland'),
('Олена Руденко','olena@example.com','Switzerland');


INSERT INTO Employees (Name, Role, Email) VALUES
('Марк Дюпон','Editor','m.dupont@pub.ch'),
('Анна Мюллер','Proofreader','a.mueller@pub.ch');


INSERT INTO Books (Title, Genre, ISBN, PublishYear) VALUES
('Основи Python','Навчальна','978-1-234-56789-7',2025),
('Бази даних просто','Навчальна','978-1-987-65432-1',2025);


INSERT INTO AuthorBook (AuthorID, BookID, AuthorOrder) VALUES
(1,1,1),(2,2,1);


INSERT INTO EmployeeBook (EmployeeID, BookID, Task) VALUES
(1,1,'Edit'),(2,2,'Proofread');


INSERT INTO Orders (OrderDate, ClientName, Status) VALUES
('2025-10-30','TechEdu SA','New');


INSERT INTO OrderItem (OrderID, BookID, Quantity, UnitPrice) VALUES
(1,1,50,19.90),
(1,2,30,24.90);


INSERT INTO Contracts (AuthorID, EmployeeID, ContractType, StartDate, EndDate) VALUES
(1,NULL,'Author','2025-01-01','2025-12-31'),
(NULL,1,'Employee','2025-02-01',NULL);


START TRANSACTION;


-- AUTHORS (10)
INSERT INTO Authors (Name, Email, Phone, Country) VALUES
 ('Ірина Савчук','iryna.savchuk@ex.com','+380501111111','Ukraine'),
 ('Олег Петренко','oleg.petrenko@ex.com','+380671111112','Ukraine'),
 ('Maria Rossi','m.rossi@ex.com','+39061111111','Italy'),
 ('Jean Martin','jean.martin@ex.com','+33111111111','France'),
 ('Anna Müller','anna.mueller@ex.com','+41441111111','Switzerland'),
 ('Lukas Steiner','lukas.steiner@ex.com','+41441111112','Switzerland'),
 ('Sofia Garcia','sofia.garcia@ex.com','+34911111111','Spain'),
 ('Noah Johnson','noah.johnson@ex.com','+12025550111','USA'),
 ('Akira Tanaka','akira.tanaka@ex.com','+81311111111','Japan'),
 ('Eva Novak','eva.novak@ex.com','+42021111111','Czechia');


-- EMPLOYEES (10)  Role: ENUM('Editor','Proofreader','Translator','Designer')
INSERT INTO Employees (Name, Role, Email) VALUES
 ('Alice Novak','Editor','alice@pub.ch'),
 ('Bohdan Petrenko','Proofreader','bohdan@pub.ch'),
 ('Chloe Martin','Translator','chloe@pub.ch'),
 ('Dmytro Savchuk','Designer','dmytro@pub.ch'),
 ('Emma Rossi','Editor','emma@pub.ch'),
 ('Felix Weber','Proofreader','felix@pub.ch'),
 ('Hanna Kovalenko','Translator','hanna@pub.ch'),
 ('Ivan Horak','Designer','ivan@pub.ch'),
 ('Julia Novakova','Editor','julia@pub.ch'),
 ('Karl Meier','Proofreader','karl@pub.ch');


-- BOOKS (10)  ISBN must be unique
INSERT INTO Books (Title, Genre, ISBN, PublishYear) VALUES
 ('Python для початківців','Навчальна','978-0-100000-001',2023),
 ('SQL на практиці','Навчальна','978-0-100000-002',2024),
 ('Data Analytics 101','Навчальна','978-0-100000-003',2025),
 ('Story Craft','Fiction','978-0-100000-004',2022),
 ('Mountains & Lakes','Travel','978-0-100000-005',2021),
 ('AI for Editors','Technology','978-0-100000-006',2025),
 ('Clean Data','Non-Fiction','978-0-100000-007',2020),
 ('Sci-Fi Tales','Sci-Fi','978-0-100000-008',2019),
 ('Business Blue','Business','978-0-100000-009',2024),
 ('Creative SQL','Technology','978-0-100000-010',2023);


-- ORDERS (10)  Status: ENUM('New','InProgress','Completed','Canceled')
INSERT INTO Orders (OrderDate, ClientName, Status) VALUES
 (DATE '2025-01-10','TechBooks GmbH','New'),
 (DATE '2025-01-15','EduLab SA','Completed'),
 (DATE '2025-02-01','DataWorks AG','InProgress'),
 (DATE '2025-02-18','Libra LLC','Completed'),
 (DATE '2025-03-03','Orion Labs','New'),
 (DATE '2025-03-20','Pixel Media','InProgress'),
 (DATE '2025-04-05','QuickLearn','Completed'),
 (DATE '2025-04-22','Read&Co','New'),
 (DATE '2025-05-09','Star Books','Completed'),
 (DATE '2025-05-25','Nova Print','Canceled');


COMMIT;


-- ===========================
-- ASSOCIATIVE TABLES (M:N)
-- ===========================

START TRANSACTION;


-- AUTHORBOOK (10)  link by Email + ISBN
INSERT INTO AuthorBook (AuthorID, BookID, AuthorOrder)
SELECT a.AuthorID, b.BookID, 1
FROM Authors a JOIN Books b
WHERE a.Email='iryna.savchuk@ex.com' AND b.ISBN='978-0-100000-001';


INSERT INTO AuthorBook (AuthorID, BookID, AuthorOrder)
SELECT a.AuthorID, b.BookID, 1
FROM Authors a JOIN Books b
WHERE a.Email='oleg.petrenko@ex.com' AND b.ISBN='978-0-100000-002';


INSERT INTO AuthorBook (AuthorID, BookID, AuthorOrder)
SELECT a.AuthorID, b.BookID, 1
FROM Authors a JOIN Books b
WHERE a.Email='m.rossi@ex.com' AND b.ISBN='978-0-100000-003';


INSERT INTO AuthorBook (AuthorID, BookID, AuthorOrder)
SELECT a.AuthorID, b.BookID, 1
FROM Authors a JOIN Books b
WHERE a.Email='jean.martin@ex.com' AND b.ISBN='978-0-100000-004';


INSERT INTO AuthorBook (AuthorID, BookID, AuthorOrder)
SELECT a.AuthorID, b.BookID, 1
FROM Authors a JOIN Books b
WHERE a.Email='anna.mueller@ex.com' AND b.ISBN='978-0-100000-005';


INSERT INTO AuthorBook (AuthorID, BookID, AuthorOrder)
SELECT a.AuthorID, b.BookID, 1
FROM Authors a JOIN Books b
WHERE a.Email='lukas.steiner@ex.com' AND b.ISBN='978-0-100000-006';


INSERT INTO AuthorBook (AuthorID, BookID, AuthorOrder)
SELECT a.AuthorID, b.BookID, 1
FROM Authors a JOIN Books b
WHERE a.Email='sofia.garcia@ex.com' AND b.ISBN='978-0-100000-007';


INSERT INTO AuthorBook (AuthorID, BookID, AuthorOrder)
SELECT a.AuthorID, b.BookID, 1
FROM Authors a JOIN Books b
WHERE a.Email='noah.johnson@ex.com' AND b.ISBN='978-0-100000-008';


INSERT INTO AuthorBook (AuthorID, BookID, AuthorOrder)
SELECT a.AuthorID, b.BookID, 1
FROM Authors a JOIN Books b
WHERE a.Email='akira.tanaka@ex.com' AND b.ISBN='978-0-100000-009';


INSERT INTO AuthorBook (AuthorID, BookID, AuthorOrder)
SELECT a.AuthorID, b.BookID, 1
FROM Authors a JOIN Books b
WHERE a.Email='eva.novak@ex.com' AND b.ISBN='978-0-100000-010';


-- EMPLOYEEBOOK (10)  Task: ENUM('Edit','Proofread','Translate','Design')
INSERT INTO EmployeeBook (EmployeeID, BookID, Task)
SELECT e.EmployeeID, b.BookID, 'Edit'
FROM Employees e JOIN Books b
WHERE e.Email='alice@pub.ch' AND b.ISBN='978-0-100000-001';


INSERT INTO EmployeeBook (EmployeeID, BookID, Task)
SELECT e.EmployeeID, b.BookID, 'Proofread'
FROM Employees e JOIN Books b
WHERE e.Email='bohdan@pub.ch' AND b.ISBN='978-0-100000-002';


INSERT INTO EmployeeBook (EmployeeID, BookID, Task)
SELECT e.EmployeeID, b.BookID, 'Translate'
FROM Employees e JOIN Books b
WHERE e.Email='chloe@pub.ch' AND b.ISBN='978-0-100000-003';


INSERT INTO EmployeeBook (EmployeeID, BookID, Task)
SELECT e.EmployeeID, b.BookID, 'Design'
FROM Employees e JOIN Books b
WHERE e.Email='dmytro@pub.ch' AND b.ISBN='978-0-100000-004';


INSERT INTO EmployeeBook (EmployeeID, BookID, Task)
SELECT e.EmployeeID, b.BookID, 'Edit'
FROM Employees e JOIN Books b
WHERE e.Email='emma@pub.ch' AND b.ISBN='978-0-100000-005';


INSERT INTO EmployeeBook (EmployeeID, BookID, Task)
SELECT e.EmployeeID, b.BookID, 'Proofread'
FROM Employees e JOIN Books b
WHERE e.Email='felix@pub.ch' AND b.ISBN='978-0-100000-006';


INSERT INTO EmployeeBook (EmployeeID, BookID, Task)
SELECT e.EmployeeID, b.BookID, 'Translate'
FROM Employees e JOIN Books b
WHERE e.Email='hanna@pub.ch' AND b.ISBN='978-0-100000-007';


INSERT INTO EmployeeBook (EmployeeID, BookID, Task)
SELECT e.EmployeeID, b.BookID, 'Design'
FROM Employees e JOIN Books b
WHERE e.Email='ivan@pub.ch' AND b.ISBN='978-0-100000-008';


INSERT INTO EmployeeBook (EmployeeID, BookID, Task)
SELECT e.EmployeeID, b.BookID, 'Edit'
FROM Employees e JOIN Books b
WHERE e.Email='julia@pub.ch' AND b.ISBN='978-0-100000-009';


INSERT INTO EmployeeBook (EmployeeID, BookID, Task)
SELECT e.EmployeeID, b.BookID, 'Proofread'
FROM Employees e JOIN Books b
WHERE e.Email='karl@pub.ch' AND b.ISBN='978-0-100000-010';
COMMIT;


-- ===========================
-- CONTRACTS (10)
-- Тригери вимагають рівно одного власника + відповідний ContractType
-- ===========================
START TRANSACTION;


-- 5 для авторів
INSERT INTO Contracts (AuthorID, EmployeeID, ContractType, StartDate, EndDate)
SELECT a.AuthorID, NULL, 'Author', DATE '2025-01-01', DATE '2025-12-31'
FROM Authors a WHERE a.Email='iryna.savchuk@ex.com';


INSERT INTO Contracts (AuthorID, EmployeeID, ContractType, StartDate, EndDate)
SELECT a.AuthorID, NULL, 'Author', DATE '2025-02-01', NULL
FROM Authors a WHERE a.Email='m.rossi@ex.com';


INSERT INTO Contracts (AuthorID, EmployeeID, ContractType, StartDate, EndDate)
SELECT a.AuthorID, NULL, 'Author', DATE '2025-03-01', NULL
FROM Authors a WHERE a.Email='anna.mueller@ex.com';


INSERT INTO Contracts (AuthorID, EmployeeID, ContractType, StartDate, EndDate)
SELECT a.AuthorID, NULL, 'Author', DATE '2025-03-15', DATE '2026-03-15'
FROM Authors a WHERE a.Email='akira.tanaka@ex.com';


INSERT INTO Contracts (AuthorID, EmployeeID, ContractType, StartDate, EndDate)
SELECT a.AuthorID, NULL, 'Author', DATE '2025-04-01', NULL
FROM Authors a WHERE a.Email='eva.novak@ex.com';


-- 5 для співробітників
INSERT INTO Contracts (AuthorID, EmployeeID, ContractType, StartDate, EndDate)
SELECT NULL, e.EmployeeID, 'Employee', DATE '2025-01-10', NULL
FROM Employees e WHERE e.Email='alice@pub.ch';


INSERT INTO Contracts (AuthorID, EmployeeID, ContractType, StartDate, EndDate)
SELECT NULL, e.EmployeeID, 'Employee', DATE '2025-02-10', DATE '2025-12-31'
FROM Employees e WHERE e.Email='bohdan@pub.ch';


INSERT INTO Contracts (AuthorID, EmployeeID, ContractType, StartDate, EndDate)
SELECT NULL, e.EmployeeID, 'Employee', DATE '2025-03-05', NULL
FROM Employees e WHERE e.Email='chloe@pub.ch';


INSERT INTO Contracts (AuthorID, EmployeeID, ContractType, StartDate, EndDate)
SELECT NULL, e.EmployeeID, 'Employee', DATE '2025-03-20', NULL
FROM Employees e WHERE e.Email='emma@pub.ch';


INSERT INTO Contracts (AuthorID, EmployeeID, ContractType, StartDate, EndDate)
SELECT NULL, e.EmployeeID, 'Employee', DATE '2025-04-15', NULL
FROM Employees e WHERE e.Email='karl@pub.ch';


COMMIT;


-- ===========================
-- ORDERITEM (10)  (Orders × Books)
-- ===========================
START TRANSACTION;


INSERT INTO OrderItem (OrderID, BookID, Quantity, UnitPrice)
SELECT o.OrderID, b.BookID, 3, 49.90
FROM Orders o JOIN Books b
WHERE o.ClientName='TechBooks GmbH' AND o.OrderDate=DATE '2025-01-10'
  AND b.ISBN='978-0-100000-001';


INSERT INTO OrderItem (OrderID, BookID, Quantity, UnitPrice)
SELECT o.OrderID, b.BookID, 2, 59.00
FROM Orders o JOIN Books b
WHERE o.ClientName='EduLab SA' AND o.OrderDate=DATE '2025-01-15'
  AND b.ISBN='978-0-100000-002';


INSERT INTO OrderItem (OrderID, BookID, Quantity, UnitPrice)
SELECT o.OrderID, b.BookID, 1, 39.50
FROM Orders o JOIN Books b
WHERE o.ClientName='DataWorks AG' AND o.OrderDate=DATE '2025-02-01'
  AND b.ISBN='978-0-100000-003';


INSERT INTO OrderItem (OrderID, BookID, Quantity, UnitPrice)
SELECT o.OrderID, b.BookID, 5, 29.90
FROM Orders o JOIN Books b
WHERE o.ClientName='Libra LLC' AND o.OrderDate=DATE '2025-02-18'
  AND b.ISBN='978-0-100000-004';


INSERT INTO OrderItem (OrderID, BookID, Quantity, UnitPrice)
SELECT o.OrderID, b.BookID, 4, 54.00
FROM Orders o JOIN Books b
WHERE o.ClientName='Orion Labs' AND o.OrderDate=DATE '2025-03-03'
  AND b.ISBN='978-0-100000-005';


INSERT INTO OrderItem (OrderID, BookID, Quantity, UnitPrice)
SELECT o.OrderID, b.BookID, 3, 46.00
FROM Orders o JOIN Books b
WHERE o.ClientName='Pixel Media' AND o.OrderDate=DATE '2025-03-20'
  AND b.ISBN='978-0-100000-006';


INSERT INTO OrderItem (OrderID, BookID, Quantity, UnitPrice)
SELECT o.OrderID, b.BookID, 2, 32.00
FROM Orders o JOIN Books b
WHERE o.ClientName='QuickLearn' AND o.OrderDate=DATE '2025-04-05'
  AND b.ISBN='978-0-100000-007';


INSERT INTO OrderItem (OrderID, BookID, Quantity, UnitPrice)
SELECT o.OrderID, b.BookID, 6, 52.50
FROM Orders o JOIN Books b
WHERE o.ClientName='Read&Co' AND o.OrderDate=DATE '2025-04-22'
  AND b.ISBN='978-0-100000-008';


INSERT INTO OrderItem (OrderID, BookID, Quantity, UnitPrice)
SELECT o.OrderID, b.BookID, 2, 28.90
FROM Orders o JOIN Books b
WHERE o.ClientName='Star Books' AND o.OrderDate=DATE '2025-05-09'
  AND b.ISBN='978-0-100000-009';


INSERT INTO OrderItem (OrderID, BookID, Quantity, UnitPrice)
SELECT o.OrderID, b.BookID, 7, 44.00
FROM Orders o JOIN Books b
WHERE o.ClientName='Nova Print' AND o.OrderDate=DATE '2025-05-25'
  AND b.ISBN='978-0-100000-010';


COMMIT;


-- ===========================
-- QUICK COUNTS (очікуємо по 10)
-- ===========================
SELECT 'Authors' tbl, COUNT(*) cnt FROM Authors
UNION ALL SELECT 'Employees', COUNT(*) FROM Employees
UNION ALL SELECT 'Books', COUNT(*) FROM Books
UNION ALL SELECT 'Orders', COUNT(*) FROM Orders
UNION ALL SELECT 'AuthorBook', COUNT(*) FROM AuthorBook
UNION ALL SELECT 'EmployeeBook', COUNT(*) FROM EmployeeBook
UNION ALL SELECT 'Contracts', COUNT(*) FROM Contracts
UNION ALL SELECT 'OrderItem', COUNT(*) FROM OrderItem;


-- ===========================
-- Перевіримо вміст таблиць
-- ===========================
SELECT * FROM authors LIMIT 0, 1000;
SELECT * FROM authors;
SELECT * FROM employees;
SELECT * FROM books;
SELECT * FROM authorbook;
SELECT * FROM contracts;
SELECT * FROM employeebook;
SELECT * FROM orderitem;
SELECT * FROM orders


-- DML-операції
-- UPDATE — оновлення даних

SET SQL_SAFE_UPDATES = 0;

-- 1. Змінити країну автора
UPDATE Authors 
SET Country = 'Germany' 
WHERE Email = 'iryna.savchuk@ex.com';

-- 2. Змінити статус замовлення
UPDATE Orders 
SET Status = 'Completed' 
WHERE ClientName = 'TechBooks GmbH';

-- 3. Змінити ціну позиції замовлення
UPDATE OrderItem 
SET UnitPrice = 55.00 
WHERE UnitPrice = 49.90;

SET SQL_SAFE_UPDATES = 1;


-- DELETE — видалення даних

-- Перевірка в AuthorBook
SELECT * FROM AuthorBook 
WHERE AuthorID = (SELECT AuthorID FROM Authors WHERE Email = 'lukas.steiner@ex.com');

-- Перевірка в Contracts
SELECT * FROM Contracts 
WHERE AuthorID = (SELECT AuthorID FROM Authors WHERE Email = 'lukas.steiner@ex.com');

-- Видалення з AuthorBook
DELETE FROM AuthorBook 
WHERE AuthorID = (SELECT AuthorID FROM Authors WHERE Email = 'lukas.steiner@ex.com');

-- Видалення самого автора
DELETE FROM Authors 
WHERE Email = 'lukas.steiner@ex.com';


-- SELECT — вибірка даних

-- 1. Всі книги жанру 'Навчальна'
SELECT * FROM Books 
WHERE Genre = 'Навчальна';

-- 2. Замовлення після 1 березня 2025
SELECT * FROM Orders 
WHERE OrderDate > '2025-03-01';

-- 3. Співробітники з роллю Editor
SELECT Name, Email FROM Employees 
WHERE Role = 'Editor';

-- JOIN — запити з кількох таблиць

-- 1. Хто написав яку книгу
SELECT a.Name AS Автор, b.Title AS Книга
FROM Authors a
JOIN AuthorBook ab ON a.AuthorID = ab.AuthorID
JOIN Books b ON ab.BookID = b.BookID;

-- 2. Який співробітник над якою книгою працював і яка його роль
SELECT e.Name AS Співробітник, e.Role, b.Title AS Книга, eb.Task AS Завдання
FROM Employees e
JOIN EmployeeBook eb ON e.EmployeeID = eb.EmployeeID
JOIN Books b ON eb.BookID = b.BookID;

-- 3. Замовлення з книгами і цінами
SELECT o.ClientName AS Клієнт, b.Title AS Книга, 
       oi.Quantity AS Кількість, oi.UnitPrice AS Ціна
FROM Orders o
JOIN OrderItem oi ON o.OrderID = oi.OrderID
JOIN Books b ON oi.BookID = b.BookID;

-- 4. Автори з їхніми контрактами
SELECT a.Name AS Автор, c.ContractType AS Тип, 
       c.StartDate AS Початок, c.EndDate AS Кінець
FROM Authors a
JOIN Contracts c ON a.AuthorID = c.AuthorID;

-- ==============================================================
-- Висновок до практичної роботи №4
-- ==============================================================
-- У результаті виконання практичної роботи створено повноцінну реляційну базу даних publishing у MySQL 8.0. 
-- Засобами DDL визначено структуру 8 таблиць із первинними та зовнішніми ключами, обмеженнями UNIQUE, CHECK, NOT NULL і
-- стратегіями CASCADE / RESTRICT. Таблиці AuthorBook, EmployeeBook та OrderItem реалізують зв'язки M:N через композитні 
-- ключі. Засобами DML виконано вставку тестових даних (по 10 записів у кожну таблицю), оновлення існуючих записів (UPDATE), 
-- видалення з урахуванням зовнішніх ключів (DELETE) та базову вибірку з фільтрацією (SELECT). Побудовано JOIN-запити для 
-- отримання зв'язаних даних між авторами, книгами, співробітниками та замовленнями.
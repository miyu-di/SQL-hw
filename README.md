# Бази даних — Робочий зошит
 
Репозиторій містить практичні роботи з дисципліни **«Бази даних»**.  
Всі практичні виконані на основі бази даних **`publishing`** — видавнича компанія.
 
---
 
## Структура репозиторію
 
```
SQL-hw/
├── practical_3.md       # Проектування реляційних БД, ER-діаграма
├── practical_4.sql      # DDL та DML команди
├── practical_5.sql      # DQL команди (SELECT, JOIN, GROUP BY, підзапити, вікна)
├── practical_6.sql      # Складні SQL вирази (тригери)
├── practical_7.sql      # Вкладені запити, CTE, VIEW
├── practical_8.sql      # Вбудовані SQL функції
└── practical_9/
    └── connect_publishing.py   # Python + pandas аналітика
```
 
---
 
## Про базу даних
 
База даних **`publishing`** моделює роботу видавничої компанії і містить 8 таблиць:
 
| Таблиця | Опис |
|---|---|
| `Authors` | Автори книг |
| `Books` | Книги (назва, жанр, ISBN, рік) |
| `AuthorBook` | Зв'язок M:N між авторами і книгами |
| `Employees` | Співробітники (редактори, коректори, перекладачі) |
| `EmployeeBook` | Зв'язок M:N між співробітниками і книгами |
| `Contracts` | Контракти з авторами або співробітниками |
| `Orders` | Замовлення клієнтів |
| `OrderItem` | Позиції замовлень (книга, кількість, ціна) |
 
---
 
## Як запустити
 
### SQL (практичні 4-8)
 
1. Відкрити **MySQL Workbench**
2. Підключитись до локального сервера (`localhost:3306`)
3. Відкрити потрібний `.sql` файл: `File → Open SQL Script`
4. Виконати: `Ctrl+Shift+Enter` (весь файл) або виділити блок → `Ctrl+Enter`
> ⚠️ Перед запуском практичних 5–8 база `publishing` повинна бути вже створена (практична №4)
 
### Python (практична №9)
 
```bash
# Встановити залежності (один раз)
pip install pandas sqlalchemy pymysql matplotlib seaborn
 
# Перейти в папку
cd practical_9
 
# Запустити скрипт
python connect_publishing.py
```

> ```python
> engine = create_engine("mysql+pymysql://root:YOUR_PASSWORD@localhost:3306/publishing?charset=utf8mb4")
> ```
 
---
 
## Зміст практичних
 
| № | Тема | Технології |
|---|---|---|
| 3 | Проектування БД, ER-діаграма |  MySQL Workbench |
| 4 | DDL (CREATE TABLE) + DML (INSERT, UPDATE, DELETE, SELECT, JOIN) | MySQL Workbench |
| 5 | DQL: SELECT, WHERE, ORDER BY, GROUP BY, HAVING, JOIN, підзапити, вікна | MySQL Workbench |
| 6 | Тригери BEFORE INSERT / BEFORE UPDATE для контролю бізнес-правил | MySQL Workbench |
| 7 | Вкладені запити, CTE (WITH), VIEW | MySQL |
| 8 | Вбудовані функції: агрегатні, текстові, числові, часові, умовні | MySQL Workbench |
| 9 | Python-аналітика: pandas, matplotlib, seaborn, експорт у CSV | Python 3 
# === 1. Підключення до бази MySQL ===
from sqlalchemy import create_engine, text
import pandas as pd
import matplotlib.pyplot as plt


# ⚙️ заміни пароль на свій
engine = create_engine("mysql+pymysql://root:miyu%25Tea%23205@localhost:3306/publishing?charset=utf8mb4")


# Перевірка підключення
with engine.connect() as conn:
    print("OK:", conn.execute(text("SELECT NOW()")).scalar())


# === 2. Завантаження таблиць із бази ===
books = pd.read_sql("SELECT * FROM Books", engine)
orders = pd.read_sql("SELECT * FROM Orders", engine)
orderitem = pd.read_sql("SELECT * FROM OrderItem", engine)


# === 3. Створення аналітичної таблиці df ===
df = (orderitem
      .merge(orders, on='OrderID', how='left')
      .merge(books, on='BookID', how='left'))


df["Revenue"] = df["Quantity"] * df["UnitPrice"]
df["OrderDate"] = pd.to_datetime(df["OrderDate"])  # перетворення у формат дати


print(df.head())


# === 4. Групування по датах ===
sales_by_date = (df.groupby("OrderDate")["Revenue"]
                   .sum()
                   .reset_index()
                   .sort_values("OrderDate"))


print(sales_by_date)


# === 5. Побудова графіка ===
plt.figure(figsize=(8,5))
plt.plot(sales_by_date["OrderDate"], sales_by_date["Revenue"], marker="o", color="teal", linewidth=2)
plt.title("Динаміка продажів за датами", fontsize=14)
plt.xlabel("Дата замовлення")
plt.ylabel("Виручка (CHF)")
plt.grid(True, linestyle="--", alpha=0.6)
plt.tight_layout()
plt.show()


# === 6. Збереження графіка ===
plt.savefig('revenue_by_month.png', dpi=200)
print("Графік збережено: revenue_by_month.png")

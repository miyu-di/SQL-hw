# === 1. Імпорт бібліотек ===
from sqlalchemy import create_engine, text
import pandas as pd
import matplotlib.pyplot as plt


# === 2. Підключення до бази MySQL ===
# ⚙️ Вкажи свій пароль після root:
engine = create_engine("mysql+pymysql://root:miyu%25Tea%23205@localhost:3306/publishing?charset=utf8mb4")


# Перевірка з'єднання
with engine.connect() as conn:
    print("Підключення успішне:", conn.execute(text("SELECT NOW()")).scalar())


# === 3. Завантаження таблиць із бази ===
books = pd.read_sql("SELECT * FROM Books", engine)
orders = pd.read_sql("SELECT * FROM Orders", engine)
orderitem = pd.read_sql("SELECT * FROM OrderItem", engine)


print(f"Таблиці завантажено: Books={books.shape}, Orders={orders.shape}, OrderItem={orderitem.shape}")


# === 4. Об’єднання таблиць для аналітики ===
df = (orderitem
      .merge(orders, on='OrderID', how='left')
      .merge(books, on='BookID', how='left'))


# Розрахунок виручки
df["Revenue"] = df["Quantity"] * df["UnitPrice"]


print("\nПерші рядки аналітичної таблиці:")
print(df.head())


# === 5. Аналіз топ-жанрів ===
# групуємо дані за жанром і підраховуємо суму виручки
genre_revenue = (df.groupby("Genre")["Revenue"]
                   .sum()
                   .sort_values(ascending=False)
                   .reset_index())


print("\nТоп жанри за виручкою:")
print(genre_revenue)


# === 6. Побудова стовпчикової діаграми ===
plt.figure(figsize=(8,5))
plt.barh(genre_revenue["Genre"], genre_revenue["Revenue"], color="cornflowerblue")
plt.title("Топ-жанри за виручкою", fontsize=14)
plt.xlabel("Виручка (CHF)")
plt.ylabel("Жанр")
plt.gca().invert_yaxis()  # щоб найбільші жанри були зверху
plt.grid(axis='x', linestyle="--", alpha=0.6)
plt.tight_layout()
plt.show()


# === 7. Збереження Результату у CSV ===
genre_revenue.to_csv("genre_revenue.csv", index=False)
print("\nРезультат збережено у файл genre_revenue.csv")

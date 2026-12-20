# MAMAN 02 — SQL

Database Systems (מערכות בסיסי נתונים, 20277), chapters 3–5: SQL.

A PostgreSQL database for a food-stand customer preferences and orders system, with relations `Product`, `Shop`, `Customer`, `Favorite`, `Offers`, `Orders`, and `OrderItem`.

## Tasks

1. Define the relations with primary keys, foreign keys, and constraints.
2. Write a trigger (`trigf1`) that updates an order's total when order items are inserted, based on quantity and the shop's price.
3. Load at least 3 records into each relation.
4. Final bill per customer for orders in June of the current year.
5. Food stands that sell shakes.
6. Average offered price per product.
7. Customers with at least 5 orders who never ordered a favorite item.
8. Among products offered but never ordered, the one offered by the most stands.
9. Among customers born after 2005, those with the highest total order amount.
10. Shakes offered by every stand opened after 2023.

## Solution

[maman02.sql](maman02.sql)

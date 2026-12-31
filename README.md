# E-kart Grocery Store

Inventory and orders for a grocery store: products, customers, suppliers, incoming stock and sales.

![The main screen, with sample data](docs/screen.png)

**Stack:** Java 17, Spring Boot, Spring Data JPA, MySQL, HTML, CSS, JavaScript

## What it does

- Adds and lists products, customers and suppliers
- Records stock received from a supplier and updates the product's quantity
- Places an order in a MySQL stored procedure, which saves the order and reduces the stock in one transaction
- Refuses an order when there is not enough stock

## Run it

You need Java 17 or newer and MySQL 8.

1. Create the database: `mysql -u root -p < database/schema.sql`
2. Set `DB_PASSWORD` to your MySQL password. Set `DB_USER` too if it is not `root`.
3. `cd backend`, then `./mvnw spring-boot:run` (on Windows, `mvnw.cmd spring-boot:run`)
4. Open `frontend/index.html` in a browser

## API

| Method | Path | Purpose |
| --- | --- | --- |
| GET, POST | `/products` | List or add products |
| GET, POST | `/customers` | List or add customers |
| GET, POST | `/suppliers` | List or add suppliers |
| POST | `/stock/add` | Record stock from a supplier |
| POST | `/orders/place` | Place an order |

## Team

[jithesh-88](https://github.com/jithesh-88) and [Kiruthikaa-22](https://github.com/Kiruthikaa-22)

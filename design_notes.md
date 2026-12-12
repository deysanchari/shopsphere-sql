# Design Notes

## Normalization
- **1NF** – all columns atomic; no repeating groups (order lines live in `order_items`, not as columns in `orders`).
- **2NF** – every non-key column depends on the whole key (`order_items` attributes depend on the order-product pair).
- **3NF** – no transitive dependencies: category and supplier details are stored once and referenced by FK, customer details are not copied into `orders`.

## Deliberate denormalization
- `order_items.unit_price` stores the price at purchase time so later price changes don't rewrite history.
- `orders.total_amount` is maintained by a trigger for fast reporting; it can always be re-derived from `order_items`.

## Integrity decisions
| Rule | Enforced by |
|------|-------------|
| Price and stock cannot be negative | `CHECK` constraints |
| Rating is 1-5 | `CHECK` |
| One review per customer per product | `UNIQUE (product_id, customer_id)` |
| Product appears once per order | `UNIQUE (order_id, product_id)` |
| Overselling is impossible | `BEFORE INSERT` trigger + `SELECT ... FOR UPDATE` row lock |
| Deleting an order removes its items/payment | `ON DELETE CASCADE` |

## Concurrency
`sp_add_item` and the stock trigger lock the relevant rows with `FOR UPDATE`, so two customers buying the last unit at the same time cannot both succeed.

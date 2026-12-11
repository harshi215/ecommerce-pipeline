dim_customer ─┐
dim_seller   ─┼── fact_order_items ── dim_product
              │
          (dim_date on Day 9)

## Date dimension
- `dim_date` is built by `scripts/build_dim_date.py`, not by SQL. The SQL version crashed the local PostgreSQL 18 server twice, so I used pandas instead. It produces 774 rows, one per day between the first and last order.
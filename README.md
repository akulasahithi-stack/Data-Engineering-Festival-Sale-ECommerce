# Festive-Sale E-commerce Analytics

## 1. Project Overview
This project analyses e-commerce transaction data from a festive-sale scenario to understand customer purchasing patterns, sales performance, product demand, regional trends and order cancellations.

The project uses SQL and relational database concepts to extract meaningful business insights from the data.

## 2. Business Problem
During large festive sales, e-commerce platforms experience high order volumes, changing customer demand and increased pressure on order processing.

The objective of this project is to analyse sales and order data

## 3. Dataset
**Dataset:** Week 8 – Big Billion Days (BBD) Case Dataset

**Tables:**
- `fact_order_event` – Order-level transaction information.
- `dim_product` – Product details and categories.
- `dim_region` – Regional and state information.

*Dataset source: D2 course module sandbox.*

## 4. Tools and Technologies
- GitHub – Project version control and documentation

## 5. Database Design
The project uses a relational database structure consisting of one fact table and two dimension tables.

- `fact_order_event` stores transaction records.
- `dim_product` stores product information.
- `dim_region` stores geographical information.

The dimension tables are connected to the fact table through their respective keys.

## 6. Team Members
| Name | Roll Number |

| Sahithi | 2620560025 |
| Amulya | 2620560037 |
| SyedMeraj | 2620560043 |


## 7. Repository Structure
- `data/` – Data dictionary and dataset information
- `sql/` – SQL analysis queries
- `screenshots/` – Database and query evidence
- `docs/` – Project reports and documentation

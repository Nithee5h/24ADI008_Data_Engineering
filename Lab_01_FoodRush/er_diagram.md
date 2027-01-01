# FoodRush Order Fulfillment Model

```mermaid
erDiagram
    RESTAURANTS {
        int restaurant_id PK
        varchar name
        varchar cuisine
        varchar city
        varchar area
        numeric rating
        date joined_on
    }

    CUSTOMERS {
        int customer_id PK
        varchar name
        varchar city
        varchar area
        varchar segment
        date signup_date
    }

    DISHES {
        int dish_id PK
        int restaurant_id FK
        varchar dish_name
        varchar category
        boolean is_veg
        numeric price
    }

    ORDERS {
        int order_id PK
        int customer_id FK
        int restaurant_id FK
        int rider_id FK
        timestamp order_ts
        varchar status
        varchar payment_mode
        int delivery_minutes
        int customer_rating
    }

    ORDER_ITEMS {
        int order_id PK, FK
        int dish_id PK, FK
        int qty
        numeric unit_price
    }

    RIDERS {
        int rider_id PK
        varchar name
        varchar vehicle
        date joined_on
    }

    RESTAURANTS ||--o{ DISHES : serves
    RESTAURANTS ||--o{ ORDERS : receives
    CUSTOMERS ||--o{ ORDERS : places
    RIDERS o|--o{ ORDERS : delivers
    ORDERS ||--|{ ORDER_ITEMS : contains
    DISHES ||--o{ ORDER_ITEMS : included_in
```
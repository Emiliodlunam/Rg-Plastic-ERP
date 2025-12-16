```mermaid
erDiagram
    suppliers ||--o{ products : "supplies"
    suppliers ||--o{ expenses : "has"
    
    employees ||--o| users : "has_account"
    employees ||--o{ attendances : "records"
    employees ||--o{ shifts : "works"
    
    clients ||--o{ sales_orders : "places"
    
    users ||--o{ audits : "performs"
    users ||--o{ inventory_movements : "registers"
    users ||--o{ production_orders : "creates"
    users ||--o{ sales_orders : "creates"
    
    products ||--o{ inventory_movements : "tracks"
    products ||--o{ production_orders : "produces"
    products ||--o{ production_consumptions : "consumes"
    products ||--o{ order_products : "includes"
    products ||--o{ costings : "calculates"
    
    production_orders ||--o{ production_consumptions : "consumes"
    production_orders ||--o{ wastes : "generates"
    production_orders ||--o{ production_batches : "produces"
    
    sales_orders ||--o{ order_products : "contains"
    sales_orders ||--o{ invoices : "generates"
    
    invoices ||--o{ incomes : "records"
    
    suppliers {
        serial id PK
        varchar name
        varchar contact
        varchar phone
        varchar email
        text address
        boolean is_active
        timestamp created_at
    }
    
    employees {
        serial id PK
        varchar name
        varchar position
        shift_type shift
        date hire_date
        decimal salary
        boolean is_active
        timestamp created_at
        timestamp updated_at
    }
    
    clients {
        serial id PK
        varchar code UK
        varchar name
        varchar tax_id
        varchar contact
        varchar phone
        varchar email
        text address
        decimal credit_limit
        integer payment_terms
        boolean is_active
        timestamp created_at
        timestamp updated_at
    }
    
    users {
        serial id PK
        integer employee_id FK
        varchar username UK
        varchar password_hash
        varchar email UK
        varchar role
        text_array permissions
        boolean is_active
        timestamp last_login
        timestamp created_at
        timestamp updated_at
    }
    
    products {
        serial id PK
        varchar sku UK
        varchar description
        product_type type
        varchar unit
        decimal width
        decimal height
        decimal gauge
        decimal gusset
        decimal weight
        varchar color
        decimal cost_price
        integer min_stock
        integer current_stock
        integer supplier_id FK
        boolean is_active
        timestamp created_at
        timestamp updated_at
    }
    
    audits {
        serial id PK
        integer user_id FK
        varchar action
        text details
        timestamp timestamp
    }
    
    inventory_movements {
        serial id PK
        integer product_id FK
        movement_type_enum movement_type
        integer quantity
        varchar batch
        date expiration_date
        varchar reference_document
        text notes
        integer user_id FK
        timestamp created_at
    }
    
    production_orders {
        serial id PK
        varchar order_number UK
        integer product_id FK
        integer quantity
        decimal gauge
        text measures
        priority_type priority
        production_status_type status
        date planned_start_date
        date planned_end_date
        timestamp actual_start_date
        timestamp actual_end_date
        varchar machine
        text notes
        integer created_by FK
        timestamp created_at
        timestamp updated_at
    }
    
    production_consumptions {
        serial id PK
        integer order_id FK
        integer material_id FK
        decimal consumed_quantity
        decimal theoretical_consumption
        timestamp date
    }
    
    wastes {
        serial id PK
        integer order_id FK
        process_type process
        decimal quantity
        varchar reason
        timestamp date
    }
    
    production_batches {
        serial id PK
        varchar batch_number UK
        integer order_id FK
        date production_date
        quality_type quality
        text_array sub_batches
    }
    
    sales_orders {
        serial id PK
        varchar order_number UK
        integer client_id FK
        date order_date
        date delivery_date
        sales_status_type status
        decimal subtotal
        decimal tax_amount
        decimal total
        text notes
        integer created_by FK
        timestamp created_at
        timestamp updated_at
    }
    
    order_products {
        integer order_id PK_FK
        integer product_id PK_FK
        integer quantity
        decimal price
    }
    
    invoices {
        serial id PK
        integer order_id FK
        decimal amount
        date issue_date
        date due_date
        invoice_status_type status
    }
    
    incomes {
        serial id PK
        decimal amount
        date date
        varchar source
        integer invoice_id FK
        timestamp created_at
    }
    
    expenses {
        serial id PK
        decimal amount
        date date
        varchar category
        integer supplier_id FK
        timestamp created_at
    }
    
    costings {
        serial id PK
        integer product_id FK
        decimal material_cost
        decimal labor_cost
        decimal waste_cost
        decimal total
        date calculation_date
    }
    
    attendances {
        serial id PK
        integer employee_id FK
        date date
        time entry_time
        time exit_time
        decimal overtime_hours
        varchar absence_reason
    }
    
    shifts {
        serial id PK
        integer employee_id FK
        date date
        varchar machine
        decimal duration
    }
```
-- Crear tipos ENUM primero (requerido en PostgreSQL)
CREATE TYPE shift_type AS ENUM ('MORNING', 'AFTERNOON', 'NIGHT');
CREATE TYPE product_type AS ENUM ('RAW_MATERIAL', 'FINISHED_PRODUCT', 'INDIRECT_SUPPLY');
CREATE TYPE movement_type_enum AS ENUM ('ENTRY', 'EXIT', 'ADJUSTMENT', 'RETURN');
CREATE TYPE priority_type AS ENUM ('LOW', 'MEDIUM', 'HIGH', 'URGENT');
CREATE TYPE production_status_type AS ENUM ('PENDING', 'IN_PROGRESS', 'COMPLETED', 'CANCELLED');
CREATE TYPE process_type AS ENUM ('EXTRUSION', 'BLOWING');
CREATE TYPE quality_type AS ENUM ('RELEASED', 'REJECTED');
CREATE TYPE sales_status_type AS ENUM ('QUOTE', 'CONFIRMED', 'IN_PROGRESS', 'COMPLETED', 'CANCELLED');
CREATE TYPE invoice_status_type AS ENUM ('PENDING', 'PAID', 'OVERDUE');

-- Tabla para proveedores
CREATE TABLE suppliers (
  id SERIAL PRIMARY KEY,
  name VARCHAR(200) NOT NULL,
  contact VARCHAR(100),
  phone VARCHAR(20),
  email VARCHAR(100),
  address TEXT,
  is_active BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
-- Índices
CREATE INDEX idx_suppliers_name ON suppliers(name);
-- Reglas de negocio: 

-- Tabla para empleados
CREATE TABLE employees (
  id SERIAL PRIMARY KEY,
  name VARCHAR(200) NOT NULL,
  position VARCHAR(100) NOT NULL,
  shift shift_type DEFAULT 'MORNING',
  hire_date DATE NOT NULL,
  salary DECIMAL(10,2),
  is_active BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
-- Índices
CREATE INDEX idx_employees_position ON employees(position);
-- Reglas de negocio: Link with users for access; relate to productivity.

-- Tabla para clientes
CREATE TABLE clients (
  id SERIAL PRIMARY KEY,
  code VARCHAR(50) UNIQUE NOT NULL,
  name VARCHAR(200) NOT NULL,
  tax_id VARCHAR(50),
  contact VARCHAR(100),
  phone VARCHAR(20),
  email VARCHAR(100),
  address TEXT,
  credit_limit DECIMAL(12,2) DEFAULT 0 CHECK (credit_limit >= 0),
  payment_terms INTEGER DEFAULT 30 CHECK (payment_terms >= 0), -- Days
  is_active BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
-- Índices
CREATE INDEX idx_clients_code ON clients(code);
CREATE INDEX idx_clients_name ON clients(name);
-- Reglas de negocio: Validate credit before orders; integrate with finances for accounts receivable.

-- Tabla para usuarios del sistema, integrada con roles y auditoría
CREATE TABLE users (
  id SERIAL PRIMARY KEY,
  employee_id INTEGER,
  username VARCHAR(50) UNIQUE NOT NULL,
  password_hash VARCHAR(255) NOT NULL CHECK (LENGTH(password_hash) >= 60), -- Hashed with bcrypt
  email VARCHAR(100) UNIQUE,
  role VARCHAR(50) NOT NULL, -- E.g., 'INVENTORY_ADMIN', 'PRODUCTION_OPERATOR'
  permissions TEXT[], -- Array of granular permissions, e.g., {'inventory.read', 'inventory.write'}
  is_active BOOLEAN DEFAULT TRUE,
  last_login TIMESTAMP,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_employee FOREIGN KEY (employee_id) REFERENCES employees(id) ON DELETE SET NULL
);
-- Índices
CREATE INDEX idx_users_username ON users(username);
CREATE INDEX idx_users_role ON users(role);
-- Reglas de negocio: Authentication via JWT; permissions verified in middleware. Automatic auditing in triggers.

-- Tabla para productos y materias primas (unificada para simplicidad, con tipo)
CREATE TABLE products (
  id SERIAL PRIMARY KEY,
  sku VARCHAR(50) UNIQUE NOT NULL,
  description VARCHAR(200) NOT NULL,
  type product_type NOT NULL,
  unit VARCHAR(20) NOT NULL, -- E.g., 'kg', 'units', 'rolls'
  width DECIMAL(10,2), -- Technical sheet
  height DECIMAL(10,2),
  gauge DECIMAL(10,2),
  gusset DECIMAL(10,2),
  weight DECIMAL(10,2),
  color VARCHAR(50),
  cost_price DECIMAL(10,2) DEFAULT 0 CHECK (cost_price >= 0),
  min_stock INTEGER DEFAULT 0 CHECK (min_stock >= 0),
  current_stock INTEGER DEFAULT 0 CHECK (current_stock >= 0),
  supplier_id INTEGER,
  is_active BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_supplier FOREIGN KEY (supplier_id) REFERENCES suppliers(id) ON DELETE SET NULL
);
-- Índices
CREATE INDEX idx_products_sku ON products(sku);
CREATE INDEX idx_products_type ON products(type);
-- Reglas de negocio: Alerts if current_stock < min_stock; technical sheet mandatory for 'FINISHED_PRODUCT'.

-- Tabla para auditorías de acciones
CREATE TABLE audits (
  id SERIAL PRIMARY KEY,
  user_id INTEGER NOT NULL,
  action VARCHAR(100) NOT NULL, -- E.g., 'CREATE_PRODUCT', 'UPDATE_STOCK'
  details TEXT,
  timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_audit_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);
-- Índices
CREATE INDEX idx_audits_user ON audits(user_id);
CREATE INDEX idx_audits_timestamp ON audits(timestamp);
-- Reglas de negocio: Log all critical operations (e.g., inventory movements) via triggers or in backend.

-- Tabla para movimientos de inventario
CREATE TABLE inventory_movements (
  id SERIAL PRIMARY KEY,
  product_id INTEGER NOT NULL,
  movement_type movement_type_enum NOT NULL,
  quantity INTEGER NOT NULL CHECK (quantity != 0),
  batch VARCHAR(50), -- For traceability
  expiration_date DATE, -- For additives
  reference_document VARCHAR(100), -- E.g., purchase invoice
  notes TEXT,
  user_id INTEGER NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_movement_product FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE RESTRICT,
  CONSTRAINT fk_movement_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE RESTRICT
);
-- Índices
CREATE INDEX idx_movements_product ON inventory_movements(product_id);
CREATE INDEX idx_movements_type ON inventory_movements(movement_type);
CREATE INDEX idx_movements_created_at ON inventory_movements(created_at);
-- Reglas de negocio: Update current_stock in products via triggers; only authorized by roles with 'inventory.write'.

-- Tabla para órdenes de producción
CREATE TABLE production_orders (
  id SERIAL PRIMARY KEY,
  order_number VARCHAR(50) UNIQUE NOT NULL,
  product_id INTEGER NOT NULL,
  quantity INTEGER NOT NULL CHECK (quantity > 0),
  gauge DECIMAL(10,2),
  measures TEXT, -- JSON or string for width/height/etc.
  priority priority_type DEFAULT 'MEDIUM',
  status production_status_type DEFAULT 'PENDING',
  planned_start_date DATE,
  planned_end_date DATE,
  actual_start_date TIMESTAMP,
  actual_end_date TIMESTAMP,
  machine VARCHAR(50),
  notes TEXT,
  created_by INTEGER NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_order_product FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE RESTRICT,
  CONSTRAINT fk_order_created_by FOREIGN KEY (created_by) REFERENCES users(id) ON DELETE RESTRICT
);
-- Índices
CREATE INDEX idx_orders_status ON production_orders(status);
CREATE INDEX idx_orders_created_at ON production_orders(created_at);
-- Reglas de negocio: Generate PO from sales orders if no stock; prioritize by urgency.

-- Tabla para consumos en producción
CREATE TABLE production_consumptions (
  id SERIAL PRIMARY KEY,
  order_id INTEGER NOT NULL,
  material_id INTEGER NOT NULL,
  consumed_quantity DECIMAL(10,2) NOT NULL CHECK (consumed_quantity > 0),
  theoretical_consumption DECIMAL(10,2),
  date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_consumption_order FOREIGN KEY (order_id) REFERENCES production_orders(id) ON DELETE CASCADE,
  CONSTRAINT fk_consumption_material FOREIGN KEY (material_id) REFERENCES products(id) ON DELETE RESTRICT
);
-- Índices
CREATE INDEX idx_consumptions_order ON production_consumptions(order_id);
-- Reglas de negocio: Update stock in products; calculate waste as difference vs. theoretical.

-- Tabla para mermas
CREATE TABLE wastes (
  id SERIAL PRIMARY KEY,
  order_id INTEGER NOT NULL,
  process process_type NOT NULL,
  quantity DECIMAL(10,2) NOT NULL CHECK (quantity > 0),
  reason VARCHAR(200),
  date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_waste_order FOREIGN KEY (order_id) REFERENCES production_orders(id) ON DELETE CASCADE
);
-- Índices
CREATE INDEX idx_wastes_order ON wastes(order_id);
CREATE INDEX idx_wastes_process ON wastes(process);
-- Reglas de negocio: Waste reports by process; integrate with costing.

-- Tabla para lotes de producción
CREATE TABLE production_batches (
  id SERIAL PRIMARY KEY,
  batch_number VARCHAR(50) UNIQUE NOT NULL,
  order_id INTEGER NOT NULL,
  production_date DATE NOT NULL,
  quality quality_type DEFAULT 'RELEASED',
  sub_batches TEXT[], -- Array for sub-batches
  CONSTRAINT fk_batch_order FOREIGN KEY (order_id) REFERENCES production_orders(id) ON DELETE CASCADE
);
-- Índices
CREATE INDEX idx_batches_batch_number ON production_batches(batch_number);
-- Reglas de negocio: End-to-end traceability; link with inventory movements.

-- Tabla para pedidos
CREATE TABLE sales_orders (
  id SERIAL PRIMARY KEY,
  order_number VARCHAR(50) UNIQUE NOT NULL,
  client_id INTEGER NOT NULL,
  order_date DATE NOT NULL,
  delivery_date DATE,
  status sales_status_type DEFAULT 'QUOTE',
  subtotal DECIMAL(12,2) NOT NULL CHECK (subtotal >= 0),
  tax_amount DECIMAL(12,2) DEFAULT 0,
  total DECIMAL(12,2) NOT NULL CHECK (total >= 0),
  notes TEXT,
  created_by INTEGER NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_order_client FOREIGN KEY (client_id) REFERENCES clients(id) ON DELETE RESTRICT,
  CONSTRAINT fk_order_created_by FOREIGN KEY (created_by) REFERENCES users(id) ON DELETE RESTRICT
);
-- Índices
CREATE INDEX idx_sales_orders_status ON sales_orders(status);
CREATE INDEX idx_sales_orders_order_date ON sales_orders(order_date);
-- Reglas de negocio: Validate available stock; generate PO if necessary.

-- Tabla intermedia para pedidos-productos (N:N)
CREATE TABLE order_products (
  order_id INTEGER NOT NULL,
  product_id INTEGER NOT NULL,
  quantity INTEGER NOT NULL CHECK (quantity > 0),
  price DECIMAL(10,2) NOT NULL,
  PRIMARY KEY (order_id, product_id),
  CONSTRAINT fk_orderprod_order FOREIGN KEY (order_id) REFERENCES sales_orders(id) ON DELETE CASCADE,
  CONSTRAINT fk_orderprod_product FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE RESTRICT
);

-- Tabla para facturas
CREATE TABLE invoices (
  id SERIAL PRIMARY KEY,
  order_id INTEGER NOT NULL,
  amount DECIMAL(12,2) NOT NULL CHECK (amount > 0),
  issue_date DATE NOT NULL,
  due_date DATE,
  status invoice_status_type DEFAULT 'PENDING',
  CONSTRAINT fk_invoice_order FOREIGN KEY (order_id) REFERENCES sales_orders(id) ON DELETE RESTRICT
);
-- Índices
CREATE INDEX idx_invoices_status ON invoices(status);
-- Reglas de negocio: Generate from completed orders; integrate with incomes.

-- Tabla para ingresos
CREATE TABLE incomes (
  id SERIAL PRIMARY KEY,
  amount DECIMAL(12,2) NOT NULL CHECK (amount > 0),
  date DATE NOT NULL,
  source VARCHAR(100) NOT NULL, -- E.g., 'SALE'
  invoice_id INTEGER,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_income_invoice FOREIGN KEY (invoice_id) REFERENCES invoices(id) ON DELETE SET NULL
);
-- Índices
CREATE INDEX idx_incomes_date ON incomes(date);
-- Reglas de negocio: Update balance; profit reports.

-- Tabla para egresos
CREATE TABLE expenses (
  id SERIAL PRIMARY KEY,
  amount DECIMAL(12,2) NOT NULL CHECK (amount > 0),
  date DATE NOT NULL,
  category VARCHAR(100) NOT NULL, -- E.g., 'RESIN_PURCHASE'
  supplier_id INTEGER,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_expense_supplier FOREIGN KEY (supplier_id) REFERENCES suppliers(id) ON DELETE SET NULL
);
-- Índices
CREATE INDEX idx_expenses_date ON expenses(date);
CREATE INDEX idx_expenses_category ON expenses(category);
-- Reglas de negocio: Reconciliation with purchases; deviation alerts.

-- Tabla para costeos
CREATE TABLE costings (
  id SERIAL PRIMARY KEY,
  product_id INTEGER NOT NULL,
  material_cost DECIMAL(10,2) DEFAULT 0,
  labor_cost DECIMAL(10,2) DEFAULT 0,
  waste_cost DECIMAL(10,2) DEFAULT 0,
  total DECIMAL(10,2) NOT NULL,
  calculation_date DATE NOT NULL,
  CONSTRAINT fk_costing_product FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE
);
-- Índices
CREATE INDEX idx_costings_product ON costings(product_id);
-- Reglas de negocio: Calculate dynamically from production; historical by date.

-- Tabla para asistencias
CREATE TABLE attendances (
  id SERIAL PRIMARY KEY,
  employee_id INTEGER NOT NULL,
  date DATE NOT NULL,
  entry_time TIME,
  exit_time TIME,
  overtime_hours DECIMAL(5,2) DEFAULT 0 CHECK (overtime_hours >= 0),
  absence_reason VARCHAR(200),
  CONSTRAINT fk_attendance_employee FOREIGN KEY (employee_id) REFERENCES employees(id) ON DELETE CASCADE,
  UNIQUE (employee_id, date) -- One per day
);
-- Índices
CREATE INDEX idx_attendances_date ON attendances(date);
-- Reglas de negocio: Calculate worked hours; integrate with payroll in finances.

-- Tabla para turnos
CREATE TABLE shifts (
  id SERIAL PRIMARY KEY,
  employee_id INTEGER NOT NULL,
  date DATE NOT NULL,
  machine VARCHAR(50),
  duration DECIMAL(5,2) NOT NULL CHECK (duration > 0),
  CONSTRAINT fk_shift_employee FOREIGN KEY (employee_id) REFERENCES employees(id) ON DELETE CASCADE
);
-- Índices
CREATE INDEX idx_shifts_date ON shifts(date);
-- Reglas de negocio: Avoid overlaps via constraints or backend; efficiency reports.
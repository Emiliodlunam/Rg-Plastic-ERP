-- =======================================================================
-- SCRIPT DE INSERCIÓN DE DATOS DE EJEMPLO PARA "RG PLASTIC"
-- Ejecutar este script completo una sola vez.
-- El orden está diseñado para respetar las claves foráneas (Foreign Keys).
-- =======================================================================

-- (Opcional) Si necesitas re-ejecutar el script, descomenta y corre estas
-- líneas primero para limpiar las tablas en el orden correcto.
/*
DELETE FROM attendances;
DELETE FROM shifts;
DELETE FROM costings;
DELETE FROM expenses;
DELETE FROM incomes;
DELETE FROM invoices;
DELETE from order_products;
DELETE FROM sales_orders;
DELETE FROM production_batches;
DELETE FROM wastes;
DELETE FROM production_consumptions;
DELETE FROM production_orders;
DELETE FROM inventory_movements;
DELETE FROM audits;
DELETE FROM users;
DELETE FROM employees;
DELETE FROM products;
DELETE FROM suppliers;
DELETE FROM clients;
*/

-- 1. Entidades Base: Proveedores, Empleados y Clientes
-------------------------------------------------------------
-- Proveedores de materia prima
INSERT INTO suppliers (id, name, contact, phone, email, address) VALUES
(1, 'Resinas del Norte S.A.', 'Ing. Ricardo Solis', '818-123-4567', 'ventas@resinasdelnorte.com', 'Parque Industrial Monterrey, NL'),
(2, 'Pigmentos Industriales de México', 'Laura Campos', '449-987-6543', 'laura.c@pigmentos.mx', 'Parque Industrial San Francisco, Ags.');

-- Clientes
INSERT INTO clients (id, code, name, tax_id, contact, phone, email, address, credit_limit, payment_terms) VALUES
(1, 'CLI-001', 'Empacadora San Marcos', 'ESM850101ABC', 'Juan Lopez', '449-111-2233', 'compras@sanmarcos.com', 'Av. Convención 1914, Aguascalientes', 50000.00, 30),
(2, 'CLI-002', 'Distribuidora El Bajío', 'DBA900202XYZ', 'Maria Rodriguez', '477-333-4455', 'pedidos@distribuidora-bajio.com', 'Blvd. Aeropuerto 101, León', 75000.00, 45);

-- Empleados para diferentes roles
INSERT INTO employees (id, name, position, shift, hire_date, salary, is_active) VALUES
(1, 'Ana García', 'Gerente General', 'MORNING', '2020-01-15', 45000.00, TRUE),
(2, 'Carlos Luna', 'Jefe de Producción', 'MORNING', '2021-03-10', 28000.00, TRUE),
(3, 'Sofia Herrera', 'Encargada de Almacén', 'MORNING', '2022-05-20', 18000.00, TRUE),
(4, 'Pedro Martinez', 'Operador de Extrusión', 'AFTERNOON', '2023-01-30', 12000.00, TRUE),
(5, 'Luisa Fernández', 'Ejecutiva de Ventas', 'MORNING', '2022-11-01', 22000.00, TRUE);


-- 2. Usuarios del Sistema
-------------------------------------------------------------
-- Se crea un usuario para cada empleado con su rol correspondiente
-- La contraseña 'password123' está "hasheada". En un sistema real, NUNCA guardes contraseñas en texto plano.
-- Este hash corresponde a 'password123' usando bcrypt con costo 10.
INSERT INTO users (id, employee_id, username, password_hash, email, role, permissions, is_active) VALUES
(1, 1, 'admin', '$2b$10$E9pZ.j/wJ1o.BvF.u9k/pud/wL1fUqf.L2R3c.9t/ZkG2kR.a3e/a', 'admin@rgplastic.com', 'ADMIN', '{"*"}', TRUE),
(2, 2, 'jefe_prod', '$2b$10$E9pZ.j/wJ1o.BvF.u9k/pud/wL1fUqf.L2R3c.9t/ZkG2kR.a3e/a', 'produccion@rgplastic.com', 'PRODUCTION_MANAGER', '{"production.read", "production.write", "inventory.read"}', TRUE),
(3, 3, 'almacen', '$2b$10$E9pZ.j/wJ1o.BvF.u9k/pud/wL1fUqf.L2R3c.9t/ZkG2kR.a3e/a', 'almacen@rgplastic.com', 'INVENTORY_ADMIN', '{"inventory.read", "inventory.write"}', TRUE),
(4, 5, 'ventas', '$2b$10$E9pZ.j/wJ1o.BvF.u9k/pud/wL1fUqf.L2R3c.9t/ZkG2kR.a3e/a', 'ventas@rgplastic.com', 'SALES_REP', '{"sales.read", "sales.write", "clients.read"}', TRUE);


-- 3. Catálogo de Productos (Materia Prima y Productos Terminados)
-------------------------------------------------------------
INSERT INTO products (id, sku, description, type, unit, cost_price, min_stock, current_stock, supplier_id, is_active) VALUES
(1, 'RM-HDPE-001', 'Polietileno de Alta Densidad (HDPE)', 'RAW_MATERIAL', 'kg', 25.50, 500, 2000, 1, TRUE),
(2, 'RM-PIG-AZ-01', 'Pigmento Azul Ultramar', 'RAW_MATERIAL', 'kg', 150.00, 25, 50, 2, TRUE),
(3, 'FP-BAG-3040', 'Bolsa Camiseta 30x40cm Calibre 100', 'FINISHED_PRODUCT', 'bultos', 0, 50, 0, null, TRUE); -- El costo se calculará después


-- 4. Flujo de Ventas: Un cliente hace un pedido
-------------------------------------------------------------
-- Pedido de la Empacadora San Marcos, creado por la vendedora Luisa (user_id=4)
INSERT INTO sales_orders (id, order_number, client_id, order_date, delivery_date, status, subtotal, tax_amount, total, created_by) VALUES
(1, 'SO-2025-001', 1, '2025-10-01', '2025-10-10', 'CONFIRMED', 12500.00, 2000.00, 14500.00, 4);

-- Detalle del pedido: 100 bultos de Bolsa Camiseta
INSERT INTO order_products (order_id, product_id, quantity, price) VALUES
(1, 3, 100, 125.00);


-- 5. Flujo de Producción: Se crea una orden porque no hay stock
-------------------------------------------------------------
-- El Jefe de Producción Carlos (user_id=2) crea la OP para cumplir el pedido SO-2025-001
INSERT INTO production_orders (id, order_number, product_id, quantity, status, planned_start_date, planned_end_date, created_by) VALUES
(1, 'OP-2025-001', 3, 120, 'IN_PROGRESS', '2025-10-02', '2025-10-04', 2); -- Producen 120 bultos (20 extra para stock)

-- Movimiento de inventario: Salida de materia prima hacia producción (autorizado por Almacén, user_id=3)
INSERT INTO inventory_movements (id, product_id, movement_type, quantity, batch, reference_document, user_id) VALUES
(1, 1, 'EXIT', -250, 'LOTE-RES-A123', 'OP-2025-001', 3), -- 250 kg de Polietileno
(2, 2, 'EXIT', -10, 'LOTE-PIG-B456', 'OP-2025-001', 3); -- 10 kg de Pigmento
-- Actualizar el stock manualmente (en un sistema real, un TRIGGER haría esto)
UPDATE products SET current_stock = current_stock - 250 WHERE id = 1;
UPDATE products SET current_stock = current_stock - 10 WHERE id = 2;


-- Se registra el consumo teórico y real en la producción
INSERT INTO production_consumptions (order_id, material_id, consumed_quantity, theoretical_consumption) VALUES
(1, 1, 250.00, 245.00), -- Se consumieron 250kg de resina
(1, 2, 10.00, 9.80);    -- Se consumieron 10kg de pigmento

-- Se registra la merma generada durante el proceso
INSERT INTO wastes (order_id, process, quantity, reason) VALUES
(1, 'EXTRUSION', 5.20, 'Ajuste inicial de la máquina');

-- La producción finaliza y se crea un lote para el producto terminado
INSERT INTO production_batches (id, batch_number, order_id, production_date, quality) VALUES
(1, 'LOTE-FP-20251004-01', 1, '2025-10-04', 'RELEASED');

-- Se actualiza el estado de la orden de producción a 'COMPLETADA'
UPDATE production_orders SET status = 'COMPLETED', actual_end_date = NOW() WHERE id = 1;

-- Movimiento de inventario: Entrada del producto terminado al almacén
INSERT INTO inventory_movements (id, product_id, movement_type, quantity, batch, reference_document, user_id) VALUES
(3, 3, 'ENTRY', 120, 'LOTE-FP-20251004-01', 'OP-2025-001', 3);
-- Actualizar stock del producto terminado
UPDATE products SET current_stock = current_stock + 120 WHERE id = 3;


-- 6. Flujo Financiero: Facturación y Pagos
-------------------------------------------------------------
-- Se genera la factura para el pedido de venta, que ya se puede surtir
INSERT INTO invoices (id, order_id, amount, issue_date, due_date, status) VALUES
(1, 1, 14500.00, '2025-10-05', '2025-11-04', 'PENDING');

-- Se registra un ingreso correspondiente al pago de la factura
INSERT INTO incomes (id, amount, date, source, invoice_id) VALUES
(1, 14500.00, '2025-10-06', 'PAGO CLIENTE CLI-001', 1);
-- Actualizamos el estado de la factura
UPDATE invoices SET status = 'PAID' WHERE id = 1;

-- Se registra un egreso por la compra de materia prima
INSERT INTO expenses (id, amount, date, category, supplier_id) VALUES
(1, 51000.00, '2025-09-20', 'COMPRA_RESINA', 1); -- Compra de 2000 kg de resina a $25.50

-- Se calcula y registra el costo del producto fabricado
INSERT INTO costings (product_id, material_cost, labor_cost, waste_cost, total, calculation_date) VALUES
(3, 6765.00, 1200.00, 132.60, 8097.60, '2025-10-05'); -- Costo total de fabricar los 120 bultos


-- 7. RRHH y Auditoría
-------------------------------------------------------------
-- Registro de asistencias
INSERT INTO attendances (employee_id, date, entry_time, exit_time) VALUES
(4, '2025-10-02', '14:00:00', '22:30:00'),
(5, '2025-10-01', '09:00:00', '18:00:00');

-- Registro de auditoría para una acción crítica
INSERT INTO audits (user_id, action, details) VALUES
(2, 'CREATE_PRODUCTION_ORDER', 'Se creó la orden OP-2025-001 para el producto FP-BAG-3040 por 120 bultos.');


-- Finalización del script
-------------------------------------------------------------
SELECT 'Script de inserción de datos ejecutado correctamente.' AS message;

-- =======================================================================
-- SCRIPT ADICIONAL PARA AGREGAR MÁS DATOS Y REALISMO
-- Ejecutar este script DESPUÉS del script de inserción inicial.
-- =======================================================================

-- 1. Añadir más Entidades Base
-------------------------------------------------------------
-- Nuevo proveedor
INSERT INTO suppliers (id, name, contact, phone, email, address) VALUES
(3, 'Aditivos Especiales de Occidente', 'Mónica Peña', '333-555-7788', 'monica@aditivos-occ.com', 'Corredor Industrial, El Salto, Jal.');

-- Nuevos clientes
INSERT INTO clients (id, code, name, tax_id, contact, phone, email, address, credit_limit, payment_terms) VALUES
(3, 'CLI-003', 'SuperBolsas del Centro', 'SBC010203CDE', 'Ernesto Díaz', '555-666-7788', 'compras@superbolsas.com.mx', 'Central de Abastos, Iztapalapa, CDMX', 100000.00, 60),
(4, 'CLI-004', 'Industria Agrícola del Norte', 'IAN101112FGH', 'Silvia Casas', '614-111-2233', 'silvia.casas@ianorte.com', 'Parque Industrial Américas, Chihuahua', 25000.00, 15);

-- Nuevos empleados
INSERT INTO employees (id, name, position, shift, hire_date, salary, is_active) VALUES
(6, 'Ricardo "Rico" Mendoza', 'Operador de Bolseo', 'NIGHT', '2023-02-15', 12500.00, TRUE),
(7, 'Verónica Islas', 'Ejecutiva de Ventas Jr.', 'MORNING', '2023-08-01', 19000.00, TRUE),
(8, 'David Franco', 'Analista Financiero', 'MORNING', '2022-09-01', 25000.00, TRUE);

-- Nuevos usuarios del sistema
INSERT INTO users (id, employee_id, username, password_hash, email, role, permissions, is_active) VALUES
(5, 6, 'operador_noche', '$2b$10$E9pZ.j/wJ1o.BvF.u9k/pud/wL1fUqf.L2R3c.9t/ZkG2kR.a3e/a', 'operador.noche@rgplastic.com', 'PRODUCTION_OPERATOR', '{"production.read"}', TRUE),
(6, 7, 'ventas_jr', '$2b$10$E9pZ.j/wJ1o.BvF.u9k/pud/wL1fUqf.L2R3c.9t/ZkG2kR.a3e/a', 'veronica.i@rgplastic.com', 'SALES_REP', '{"sales.read", "sales.write", "clients.read"}', TRUE),
(7, 8, 'finanzas', '$2b$10$E9pZ.j/wJ1o.BvF.u9k/pud/wL1fUqf.L2R3c.9t/ZkG2kR.a3e/a', 'david.f@rgplastic.com', 'FINANCE_ANALYST', '{"finance.read", "reports.read"}', TRUE);


-- 2. Añadir más Productos
-------------------------------------------------------------
INSERT INTO products (id, sku, description, type, unit, cost_price, min_stock, current_stock, supplier_id, is_active) VALUES
(4, 'RM-AD-ANTI-E', 'Aditivo Antiestático AE-21', 'RAW_MATERIAL', 'kg', 210.75, 10, 25, 3, TRUE),
(5, 'FP-ROLL-50-200', 'Rollo Polipapel 50cm Calibre 200', 'FINISHED_PRODUCT', 'rollos', 0, 20, 15, null, TRUE),
(6, 'FP-VIV-1520', 'Bolsa para Vivero 15x20cm', 'FINISHED_PRODUCT', 'bultos', 0, 100, 250, null, TRUE);


-- 3. Movimiento de Inventario: Reabastecimiento de Materia Prima
-------------------------------------------------------------
-- Se registra la entrada de una compra reciente de Polietileno
INSERT INTO inventory_movements (id, product_id, movement_type, quantity, batch, reference_document, user_id) VALUES
(4, 1, 'ENTRY', 1500, 'LOTE-RES-C789', 'FACTURA-RN-9876', 3);
-- Actualizamos el stock (recordando que un TRIGGER es la mejor solución en un sistema real)
UPDATE products SET current_stock = current_stock + 1500 WHERE id = 1;


-- 4. ESCENARIO 1: Un pedido histórico con factura VENCIDA
-------------------------------------------------------------
-- Venta de Septiembre a "Distribuidora El Bajío"
INSERT INTO sales_orders (id, order_number, client_id, order_date, delivery_date, status, subtotal, tax_amount, total, created_by) VALUES
(2, 'SO-2025-000', 2, '2025-09-05', '2025-09-12', 'COMPLETED', 37500.00, 6000.00, 43500.00, 4);
-- Detalle del pedido (250 bultos de bolsa para vivero, que sí había en stock)
INSERT INTO order_products (order_id, product_id, quantity, price) VALUES
(2, 6, 250, 150.00);
-- Factura generada en Septiembre, que para la fecha actual (Octubre) ya está vencida
INSERT INTO invoices (id, order_id, amount, issue_date, due_date, status) VALUES
(2, 2, 43500.00, '2025-09-12', '2025-09-27', 'OVERDUE'); -- Venció en Septiembre


-- 5. ESCENARIO 2: Una Cotización
-------------------------------------------------------------
-- "SuperBolsas del Centro" pide una cotización, creada por la nueva vendedora Verónica (user_id=6)
INSERT INTO sales_orders (id, order_number, client_id, order_date, status, subtotal, tax_amount, total, created_by) VALUES
(3, 'QT-2025-003', 3, '2025-10-06', 'QUOTE', 52000.00, 8320.00, 60320.00, 6);
-- Detalle de la cotización
INSERT INTO order_products (order_id, product_id, quantity, price) VALUES
(3, 5, 40, 1300.00); -- 40 rollos de Polipapel


-- 6. ESCENARIO 3: Pedido Urgente que genera nueva Producción
-------------------------------------------------------------
-- Cliente "Industria Agrícola del Norte" pide rollos, no hay suficiente stock.
INSERT INTO sales_orders (id, order_number, client_id, order_date, delivery_date, status, subtotal, tax_amount, total, created_by) VALUES
(4, 'SO-2025-002', 4, '2025-10-07', '2025-10-15', 'CONFIRMED', 26000.00, 4160.00, 30160.00, 4);
INSERT INTO order_products (order_id, product_id, quantity, price) VALUES
(4, 5, 20, 1300.00); -- Piden 20, solo hay 15 en stock.
-- Se crea una orden de producción con prioridad URGENTE
INSERT INTO production_orders (id, order_number, product_id, quantity, priority, status, planned_start_date, planned_end_date, created_by) VALUES
(2, 'OP-2025-002', 5, 50, 'URGENT', 'PENDING', '2025-10-08', '2025-10-10', 2);


-- 7. ESCENARIO 4: Un Lote de Producción RECHAZADO
-------------------------------------------------------------
-- Orden de producción de Septiembre que tuvo problemas
INSERT INTO production_orders (id, order_number, product_id, quantity, status, planned_start_date, actual_end_date, created_by) VALUES
(3, 'OP-2025-000', 6, 100, 'COMPLETED', '2025-09-15', '2025-09-17', 2);
-- Consumos de esa orden
INSERT INTO production_consumptions (order_id, material_id, consumed_quantity) VALUES
(3, 1, 150.00);
-- El lote fue rechazado en control de calidad
INSERT INTO production_batches (id, batch_number, order_id, production_date, quality) VALUES
(2, 'LOTE-FP-20250917-01-R', 3, '2025-09-17', 'REJECTED');
-- IMPORTANTE: Como fue rechazado, NO se hace un movimiento de ENTRADA al inventario.


-- 8. Más Registros Financieros y de RRHH
-------------------------------------------------------------
-- Otros egresos del mes
INSERT INTO expenses (id, amount, date, category, supplier_id) VALUES
(2, 15000.00, '2025-10-01', 'SERVICIOS_PUBLICOS', null),
(3, 7500.00, '2025-10-05', 'MANTENIMIENTO_MAQUINA_EXTRUSION', null);

-- Más registros de asistencia, incluyendo una ausencia justificada
INSERT INTO attendances (employee_id, date, entry_time, exit_time, absence_reason) VALUES
(1, '2025-10-06', '09:05:00', '18:30:00', null),
(2, '2025-10-06', '08:58:00', '19:00:00', null),
(3, '2025-10-07', null, null, 'Cita médica'),
(6, '2025-10-06', '21:55:00', '06:00:00', null);


-- Finalización del script
-------------------------------------------------------------
SELECT 'Script de datos adicionales ejecutado correctamente.' AS message;


-- =======================================================================
-- SCRIPT #3 PARA AÑADIR VOLUMEN, HISTORIAL Y ACTIVIDAD RECIENTE
-- Ejecutar este script DESPUÉS de los dos scripts anteriores.
-- =======================================================================

-- Empezamos IDs a partir de los últimos insertados en el script #2
-- suppliers(4), clients(5), employees(9), users(8), products(7)
-- sales_orders(5), production_orders(4), invoices(3), etc.

-- =======================================================================
-- BLOQUE 1: DATOS HISTÓRICOS DE UN MES ANTERIOR (AGOSTO 2025)
-- =======================================================================

-- Objetivo: Simular un mes de operaciones normales para dar profundidad a los reportes.

-- -- Ventas de Agosto 2025 --
-------------------------------------------------------------
INSERT INTO sales_orders (id, order_number, client_id, order_date, delivery_date, status, subtotal, tax_amount, total, created_by) VALUES
(5, 'SO-2025-AUG-1', 1, '2025-08-10', '2025-08-18', 'COMPLETED', 18750.00, 3000.00, 21750.00, 4),
(6, 'SO-2025-AUG-2', 3, '2025-08-15', '2025-08-25', 'COMPLETED', 39000.00, 6240.00, 45240.00, 6);

INSERT INTO order_products (order_id, product_id, quantity, price) VALUES
(5, 6, 125, 150.00), -- 125 bultos de Bolsa Vivero
(6, 5, 30, 1300.00); -- 30 rollos de Polipapel


-- -- Producción correspondiente a las ventas de Agosto --
-------------------------------------------------------------
-- (Asumimos que no había suficiente stock y se tuvo que producir)
INSERT INTO production_orders (id, order_number, product_id, quantity, status, planned_start_date, actual_end_date, created_by) VALUES
(4, 'OP-2025-AUG-1', 6, 150, 'COMPLETED', '2025-08-11', '2025-08-13', 2),
(5, 'OP-2025-AUG-2', 5, 30, 'COMPLETED', '2025-08-16', '2025-08-18', 2);

-- Consumos y lotes para la producción de Agosto
INSERT INTO production_consumptions (order_id, material_id, consumed_quantity) VALUES
(4, 1, 225.00), -- Consumo para la OP de bolsas
(5, 1, 450.00), -- Consumo para la OP de rollos
(5, 4, 9.00);   -- Consumo de aditivo para los rollos

INSERT INTO production_batches (id, batch_number, order_id, production_date, quality) VALUES
(3, 'LOTE-FP-20250813-01', 4, '2025-08-13', 'RELEASED'),
(4, 'LOTE-FP-20250818-01', 5, '2025-08-18', 'RELEASED');

-- Movimientos de inventario de Agosto (Salidas de materia prima y entradas de producto terminado)
INSERT INTO inventory_movements (id, product_id, movement_type, quantity, batch, reference_document, user_id) VALUES
-- Salidas de materia prima
(5, 1, 'EXIT', -225, 'LOTE-RES-C789', 'OP-2025-AUG-1', 3),
(6, 1, 'EXIT', -450, 'LOTE-RES-C789', 'OP-2025-AUG-2', 3),
(7, 4, 'EXIT', -9, 'LOTE-ADIT-D111', 'OP-2025-AUG-2', 3),
-- Entradas de producto terminado
(8, 6, 'ENTRY', 150, 'LOTE-FP-20250813-01', 'OP-2025-AUG-1', 3),
(9, 5, 'ENTRY', 30, 'LOTE-FP-20250818-01', 'OP-2025-AUG-2', 3);

-- Actualización manual de stock por las operaciones de Agosto
UPDATE products SET current_stock = current_stock - 225 - 450 WHERE id = 1; -- Polietileno
UPDATE products SET current_stock = current_stock - 9 WHERE id = 4;       -- Aditivo
UPDATE products SET current_stock = current_stock + 150 WHERE id = 6;     -- Bolsa Vivero
UPDATE products SET current_stock = current_stock + 30 WHERE id = 5;      -- Rollo Polipapel


-- -- Finanzas de Agosto 2025 --
-------------------------------------------------------------
-- Facturas de las ventas de Agosto
INSERT INTO invoices (id, order_id, amount, issue_date, due_date, status) VALUES
(3, 5, 21750.00, '2025-08-18', '2025-09-17', 'PAID'),
(4, 6, 45240.00, '2025-08-25', '2025-10-24', 'PAID'); -- Asumimos que pagaron por adelantado

-- Ingresos correspondientes
INSERT INTO incomes (id, amount, date, source, invoice_id) VALUES
(2, 21750.00, '2025-09-15', 'PAGO CLIENTE CLI-001', 3),
(3, 45240.00, '2025-08-30', 'PAGO CLIENTE CLI-003', 4);

-- Egresos de Agosto
INSERT INTO expenses (id, amount, date, category, supplier_id) VALUES
(4, 153000.00, '2025-08-30', 'NOMINA', null),
(5, 5268.75, '2025-08-05', 'COMPRA_ADITIVO', 3);


-- =======================================================================
-- BLOQUE 2: ACTIVIDAD RECIENTE (FINALES DE SEP / INICIOS DE OCT 2025)
-- =======================================================================

-- Objetivo: Darle continuidad a los escenarios abiertos en el script anterior.

-- -- Escenario 1: Progresión de la factura VENCIDA --
-------------------------------------------------------------
-- El cliente "Distribuidora El Bajío" (factura ID 2) realiza un pago PARCIAL.
INSERT INTO incomes (id, amount, date, source, invoice_id) VALUES
(4, 20000.00, '2025-10-07', 'ABONO FACTURA 2 CLIENTE CLI-002', 2);
-- Nota: La factura ID 2 por 43500.00 sigue 'OVERDUE' porque el pago no fue total.
-- En un sistema real, se podría añadir un estado 'PARTIALLY_PAID'.


-- -- Escenario 2: La Cotización se convierte en Venta --
-------------------------------------------------------------
-- La cotización para "SuperBolsas del Centro" (sales_order ID 3) es aprobada.
UPDATE sales_orders
SET status = 'CONFIRMED', order_date = '2025-10-07'
WHERE id = 3;
INSERT INTO audits (user_id, action, details) VALUES
(6, 'CONFIRM_QUOTE', 'La cotización QT-2025-003 para el cliente 3 fue confirmada y convertida en pedido SO-2025-003.');


-- -- Escenario 3: La Producción Urgente AVANZA --
-------------------------------------------------------------
-- La orden de producción URGENTE (ID 2) para el rollo de polipapel cambia a 'EN PROGRESO'.
UPDATE production_orders
SET status = 'IN_PROGRESS', actual_start_date = NOW()
WHERE id = 2;
-- Registramos la salida de la materia prima correspondiente del almacén.
INSERT INTO inventory_movements (id, product_id, movement_type, quantity, batch, reference_document, user_id) VALUES
(10, 1, 'EXIT', -750, 'LOTE-RES-C789', 'OP-2025-002', 3), -- 750 kg de Polietileno
(11, 4, 'EXIT', -15, 'LOTE-ADIT-D111', 'OP-2025-002', 3);  -- 15 kg de Aditivo
-- Actualizamos el stock
UPDATE products SET current_stock = current_stock - 750 WHERE id = 1;
UPDATE products SET current_stock = current_stock - 15 WHERE id = 4;


-- -- Escenario 4: Nueva venta simple de producto en stock --
-------------------------------------------------------------
INSERT INTO sales_orders (id, order_number, client_id, order_date, delivery_date, status, subtotal, tax_amount, total, created_by) VALUES
(7, 'SO-2025-004', 2, '2025-10-06', '2025-10-08', 'COMPLETED', 7500.00, 1200.00, 8700.00, 4);
INSERT INTO order_products (order_id, product_id, quantity, price) VALUES
(7, 6, 50, 150.00); -- 50 bultos de Bolsa Vivero, que ya hay en stock.


-- -- Escenario 5: Más registros de RRHH con horas extra --
-------------------------------------------------------------
INSERT INTO attendances (employee_id, date, entry_time, exit_time, overtime_hours) VALUES
(2, '2025-10-07', '09:00:00', '20:00:00', 2.0), -- Jefe de producción con horas extra
(4, '2025-10-07', '14:00:00', '23:30:00', 1.5); -- Operador con horas extra


-- Finalización del script
-------------------------------------------------------------
SELECT 'Script de volumen histórico y actividad reciente ejecutado correctamente.' AS message;
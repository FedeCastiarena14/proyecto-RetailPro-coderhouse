USE Ventas_Tech_DB;
GO

IF NOT EXISTS (SELECT 1 FROM clientes WHERE id_cliente IN (6, 7))
    INSERT INTO clientes (id_cliente, nombre, email, ciudad, fecha_registro) VALUES
      (6, 'Julián Ortiz', 'julian@mail.com', 'Salta',   '2024-03-20'),
      (7, 'Sofía Paz',    'sofia@mail.com',  'Neuquén', '2024-03-22');

IF NOT EXISTS (SELECT 1 FROM productos WHERE id_producto = 7)
    INSERT INTO productos (id_producto, nombre_producto, id_categoria, precio, stock, activo) VALUES
      (7, 'Webcam HD', 2, 65.00, 25, 1);
GO

-- Consulta 1: Vista base del proyecto (INNER JOIN)
-- Propósito: tener en una sola fila cada venta con su cliente, producto y categoría;
-- es la fuente de datos principal para Power BI (se puede agrupar por ciudad o categoría).
SELECT
    v.id_venta,
    v.fecha_venta,
    c.id_cliente,
    c.nombre                           AS cliente,
    c.ciudad,
    p.nombre_producto                  AS producto,
    cat.nombre_categoria               AS categoria,
    v.cantidad,
    v.precio_unitario,
    v.cantidad * v.precio_unitario     AS total_venta
FROM ventas AS v
INNER JOIN clientes   AS c   ON c.id_cliente    = v.id_cliente
INNER JOIN productos  AS p   ON p.id_producto   = v.id_producto
INNER JOIN categorias AS cat ON cat.id_categoria = p.id_categoria
ORDER BY v.fecha_venta, v.id_venta;
GO

-- Hallazgo: las 10 ventas aparecen en la vista, así que todas tienen cliente, producto y categoría válidos.
-- La categoría Computación concentra el 76,8% de la facturación ($4.950 de $6.444) y Buenos Aires y Tucumán suman el 73,6%.

-- Consulta 2: Clientes sin ventas (LEFT JOIN)
-- Propósito: detectar clientes registrados que nunca compraron, para que CRM los contacte.
SELECT
    c.nombre,
    c.email,
    c.fecha_registro
FROM clientes AS c
LEFT JOIN ventas AS v ON v.id_cliente = c.id_cliente
WHERE v.id_venta IS NULL
ORDER BY c.fecha_registro;
GO

-- Hallazgo: 2 de los 7 clientes registrados (28,6%) nunca compraron: Julián Ortiz (Salta) y Sofía Paz (Neuquén).
-- Se registraron el 20 y el 22/03/2024, después de la última venta cargada: CRM puede ofrecerles una primera compra.

-- Consulta 3: Productos sin ventas (LEFT JOIN)
-- Propósito: detectar productos del catálogo sin ninguna venta, para que el área de producto decida qué hacer.
SELECT
    p.nombre_producto,
    cat.nombre_categoria AS categoria,
    p.precio
FROM productos AS p
LEFT JOIN ventas     AS v   ON v.id_producto    = p.id_producto
LEFT JOIN categorias AS cat ON cat.id_categoria = p.id_categoria
WHERE v.id_venta IS NULL
ORDER BY p.nombre_producto;
GO

-- Hallazgo: 1 de los 7 productos (14,3%) no tiene ventas: la Webcam HD, de Accesorios, a $65,00.
-- Tiene 25 unidades en stock (unos $1.625 a precio de lista), por lo que producto puede evaluar una promoción o revisar su visibilidad.

-- Consulta 4: Consolidado por período (UNION ALL)
-- Propósito: comparar la facturación de dos períodos de marzo con una columna fija (periodo) creada en cada SELECT.
SELECT
    periodo,
    COUNT(*)   AS cantidad_pedidos,
    SUM(total) AS total_periodo
FROM (
    SELECT fecha_venta, cantidad * precio_unitario AS total, 'Del 1 al 10 de marzo' AS periodo
    FROM ventas
    WHERE fecha_venta <= '2024-03-10'
    UNION ALL
    SELECT fecha_venta, cantidad * precio_unitario AS total, 'Del 11 al 31 de marzo' AS periodo
    FROM ventas
    WHERE fecha_venta > '2024-03-10'
) AS consolidado
GROUP BY periodo
ORDER BY periodo;
GO

-- Hallazgo: los dos períodos tienen la misma cantidad de pedidos (5), pero del 1 al 10 de marzo se facturó $3.620 (56,2%)
-- contra $2.824 (43,8%) del 11 al 31: el primer período vendió un 28% más, impulsado por la venta de 2 laptops.

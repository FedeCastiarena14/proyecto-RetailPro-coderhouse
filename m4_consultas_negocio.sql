USE Ventas_Tech_DB;
GO

/* ============================================================
   CONSULTA 1 — Resumen ejecutivo mensual
   ============================================================ */
SELECT
    MONTH(fecha_venta)                                   AS mes,
    SUM(cantidad * precio_unitario)                      AS total_facturado,
    COUNT(id_venta)                                      AS cantidad_pedidos,
    CAST(AVG(cantidad * precio_unitario) AS DECIMAL(12,2)) AS ticket_promedio
FROM ventas
GROUP BY MONTH(fecha_venta)
ORDER BY mes;
GO

/* ============================================================
   CONSULTA 2 — Ranking de productos (Top 5 por facturación)
   ============================================================ */
SELECT TOP 5
    id_producto,
    SUM(cantidad)                   AS unidades_vendidas,
    SUM(cantidad * precio_unitario) AS total_facturado
FROM ventas
GROUP BY id_producto
ORDER BY total_facturado DESC;
GO

/* ============================================================
   CONSULTA 3 — Clientes recurrentes (más de un pedido)
   ============================================================ */
SELECT
    id_cliente,
    COUNT(*)                        AS cantidad_pedidos,
    SUM(cantidad * precio_unitario) AS total_gastado
FROM ventas
GROUP BY id_cliente
HAVING COUNT(*) > 1
ORDER BY total_gastado DESC;
GO

/* ============================================================
   CONSULTA 4 — Productos por encima / por debajo del promedio
   ============================================================ */
WITH facturacion_por_producto AS (
    SELECT
        id_producto,
        SUM(cantidad * precio_unitario) AS total_facturado
    FROM ventas
    GROUP BY id_producto
)
SELECT
    id_producto,
    total_facturado,
    (SELECT AVG(total_facturado) FROM facturacion_por_producto) AS promedio_por_producto,
    CASE
        WHEN total_facturado > (SELECT AVG(total_facturado) FROM facturacion_por_producto)
            THEN 'Por encima'
        ELSE 'Por debajo'
    END AS posicion_vs_promedio
FROM facturacion_por_producto
ORDER BY total_facturado DESC;
GO

/* ============================================================
   CIERRE — Hallazgos
   ============================================================ */
-- 1) El producto 1 concentra el 55,9% de la facturación del período
--    ($3.600 de $6.444) con solo 3 unidades vendidas; junto con el
--    producto 3 llegan al 76,8%. Solo esos 2 de los 6 productos
--    quedan por encima del promedio por producto ($1.074).
-- 2) El producto 2 es el más vendido en unidades (13 de 29), pero apenas
--    aporta el 5,6% de la facturación ($364) y queda 5° en el ranking:
--    mucho volumen con un precio unitario bajo ($28).
-- 3) Los 5 clientes compraron exactamente 2 veces (100% recurrentes), pero
--    el gasto está muy concentrado: el cliente 1 gastó $2.640 (41% del
--    total) y, junto con el cliente 5, suman el 73,6%.
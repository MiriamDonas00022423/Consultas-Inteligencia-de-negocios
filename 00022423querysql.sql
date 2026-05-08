SELECT COUNT(*) FROM datawarehouse.fact_ventas;
SELECT * FROM datawarehouse.fact_ventas;

--¿Cuáles son los productos más vendidos?
--Producto con id 189, 500, 984 y 413
SELECT 
	p.productoid,
	p.nombre AS producto,
	SUM(f.unidades) AS total_unidades_vendidas
 FROM datawarehouse.fact_ventas f
 INNER JOIN datawarehouse.dim_producto p
 	ON f.productoid = p.productoid
 GROUP BY p.productoid, p.nombre
 ORDER BY total_unidades_vendidas DESC;

 --¿En qué distritos se generan más ventas?
 --Distrito 17, 8 y 10.
 SELECT
 	t.distrito,
	SUM(f.total) AS total_ventas
 FROM datawarehouse.fact_ventas f
 INNER JOIN datawarehouse.dim_tienda t
 	ON f.tiendaid = t.tiendaid
 GROUP BY t.distrito
 ORDER BY total_ventas DESC;

--¿Quienes compran más? hombres o mujeres
--Los hombres
SELECT 
	c.sexo,
	SUM(f.total) AS total_comprado
 FROM datawarehouse.fact_ventas f
 INNER JOIN datawarehouse.dim_cliente c
 	ON f.clienteid = c.clienteid
  GROUP BY c.sexo
  ORDER BY total_comprado DESC;
--¿Quienes son los vendedores que generan menos ventas?
--Los vendedores con ids: 168, 174, 11, 60 y 175.
SELECT
	v.vendedorid,
	v.nombre AS vendedor,
	SUM(f.total) AS total_vendido
  FROM datawarehouse.fact_ventas f
  INNER JOIN datawarehouse.dim_vendedor v
  	ON f.vendedorid = v.vendedorid
  GROUP BY v.vendedorid, v.nombre
  ORDER BY total_vendido ASC;
--¿En qué mes se hicieron más ventas?
--Julio en el año 2025
SELECT
	t.mes AS MES,
	t.anio,
	SUM(f.total) AS total_vendido
  FROM datawarehouse.fact_ventas f
  INNER JOIN datawarehouse.dim_tiempo t
  	ON f.fechaemision = t.fecha
  GROUP BY t.anio, t.mes
  ORDER BY total_vendido DESC
  LIMIT 1;
 --¿Cual es la subcategoria de productos mas vendida? ¿a que categoria pertenece?
 --subcat_13, que pertenece a la categoría de ropa
 SELECT
 	p.subcategoria,
	p.categoria,
	SUM(f.unidades) AS total_productos
   FROM datawarehouse.fact_ventas f
   INNER JOIN datawarehouse.dim_producto p
   	ON f.productoid = p.productoid
	GROUP BY p.subcategoria, p.categoria
	ORDER BY total_productos DESC
	LIMIT 1;
--¿Cual es el promedio de ventas por mes y año?
--abril 2025 8859.94
--mayo 2025 10393.30
--junio 2025 10243.46
SELECT
	t.mes,
	t.anio,
	AVG(f.total) AS promedio_ventas
	FROM datawarehouse.fact_ventas f
	INNER JOIN datawarehouse.dim_tiempo t
	ON f.fechaemision = t.tiempoid
	GROUP BY t.anio,t.mes
	ORDER BY t.anio,t.mes
--¿Cual es la edad promedio de los clientes por categoria?
--electronica 35.51
--deportes 35.34
--hogar 35.32
--ropa 35.26
SELECT
    categoria,
    ROUND(AVG(edad), 2) AS edad_promedio_clientes
FROM (
    SELECT DISTINCT
        p.categoria,
        c.clienteid,
        EXTRACT(YEAR FROM AGE(CURRENT_DATE, c.fecnacimiento)) AS edad
    FROM datawarehouse.fact_ventas f
    INNER JOIN datawarehouse.dim_cliente c
        ON f.clienteid = c.clienteid
    INNER JOIN datawarehouse.dim_producto p
        ON f.productoid = p.productoid
) clientes_por_categoria
GROUP BY categoria
ORDER BY edad_promedio_clientes DESC;

--¿Cual es la tienda con mas productos vendidos?
--tienda 12
SELECT
    t.tiendaid,
    t.nombre AS tienda,
    SUM(f.unidades) AS total_productos_vendidos
FROM datawarehouse.fact_ventas f
INNER JOIN datawarehouse.dim_tienda t
    ON f.tiendaid = t.tiendaid
GROUP BY t.tiendaid, t.nombre
ORDER BY total_productos_vendidos DESC
LIMIT 1;

--¿Cuanto es el total de venta por tipo de cliente?
--regular 312713444.94
SELECT
    c.tipocliente,
    SUM(f.total) AS total_ventas
FROM datawarehouse.fact_ventas f
INNER JOIN datawarehouse.dim_cliente c
    ON f.clienteid = c.clienteid
GROUP BY c.tipocliente
ORDER BY total_ventas DESC;

--¿Total de IVA por producto?
--producto 189 80386.38
--producto 984 78018.60
SELECT
    p.productoid,
    p.nombre AS producto,
    SUM(f.iva) AS total_iva
FROM datawarehouse.fact_ventas f
INNER JOIN datawarehouse.dim_producto p
    ON f.productoid = p.productoid
GROUP BY p.productoid, p.nombre
ORDER BY total_iva DESC;

--Producto más vendido por cada tienda
--1	"tienda_1"	810	"producto_810"	9
--2	"tienda_2"	471	"producto_471"	21
--3	"tienda_3"	153	"producto_153"	18
SELECT
    tiendaid,
    tienda,
    productoid,
    producto,
    total_unidades_vendidas
FROM (
    SELECT
        t.tiendaid,
        t.nombre AS tienda,
        p.productoid,
        p.nombre AS producto,
        SUM(f.unidades) AS total_unidades_vendidas,
        ROW_NUMBER() OVER (
            PARTITION BY t.tiendaid
            ORDER BY SUM(f.unidades) DESC
        ) AS ranking
    FROM datawarehouse.fact_ventas f
    INNER JOIN datawarehouse.dim_tienda t
        ON f.tiendaid = t.tiendaid
    INNER JOIN datawarehouse.dim_producto p
        ON f.productoid = p.productoid
    GROUP BY t.tiendaid, t.nombre, p.productoid, p.nombre
) productos_por_tienda
WHERE ranking = 1
ORDER BY tiendaid;

--Promedio de unidades vendidas en cada factura
--1	2.33
--2	4.33
--3	2.67
SELECT
    f.numfactura,
    ROUND(AVG(f.unidades),2) AS promedio_unidades_vendidas
FROM datawarehouse.fact_ventas f
GROUP BY f.numfactura
ORDER BY f.numfactura;

--Clientes que compraron en más de una tienda
--557	"cliente_557"	8
--4008	"cliente_4008"	8
--3422	"cliente_3422"	8
SELECT
    c.clienteid,
    c.nombre AS cliente,
    COUNT(DISTINCT f.tiendaid) AS cantidad_tiendas
FROM datawarehouse.fact_ventas f
INNER JOIN datawarehouse.dim_cliente c
    ON f.clienteid = c.clienteid
GROUP BY c.clienteid, c.nombre
HAVING COUNT(DISTINCT f.tiendaid) > 1
ORDER BY cantidad_tiendas DESC;
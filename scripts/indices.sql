/* =====================================================================
   BD CORRUPCION - Índices (optimización)
   SQL Server crea un índice automático para cada PRIMARY KEY y UNIQUE,
   pero NO para las FOREIGN KEY. Se crean índices sobre las claves
   foráneas que se usan en las reuniones (JOIN) y en las reglas de
   borrado/modificación (ON DELETE / ON UPDATE), y sobre fechadesc, que
   se filtra por rangos en las consultas C5, C9 y C12.
   Ejecutar DESPUÉS de tablas.sql (y de preferencia después de inserts.sql).
   ===================================================================== */
use corrupcion;

/* CASO -> PERIODICO y CASO -> JUEZ (un juez puede tener varios casos: 1:N) */
CREATE NONCLUSTERED INDEX ix_caso_nombreper ON CASO(nombreper);
CREATE NONCLUSTERED INDEX ix_caso_nombrej ON CASO(nombrej);

/* consultas por rango de fechas de descubrimiento */
CREATE NONCLUSTERED INDEX ix_caso_fechadesc ON CASO(fechadesc);

/* CIUDADANO -> PARTIDO y PERIODICO -> PARTIDO (afinidad) */
CREATE NONCLUSTERED INDEX ix_ciudadano_nombrep ON CIUDADANO(nombrep);
CREATE NONCLUSTERED INDEX ix_periodico_nombrep ON PERIODICO(nombrep);

/* CASO_CIUDADANO: la PK (cod_caso, DNI_ciud) ya cubre la búsqueda por caso;
   falta la búsqueda por ciudadano */
CREATE NONCLUSTERED INDEX ix_cc_dni ON CASO_CIUDADANO(DNI_ciud);

/* TELEFONO_PARTIDO no necesita índice: su PK (nombrep, telefono) ya
   empieza por nombrep. */

/* verificar */
SELECT t.name AS tabla, i.name AS indice, i.type_desc
FROM sys.indexes AS i JOIN sys.tables AS t ON i.object_id = t.object_id
WHERE i.name LIKE 'ix[_]%'
ORDER BY t.name, i.name;

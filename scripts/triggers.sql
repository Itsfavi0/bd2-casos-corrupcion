/* =====================================================================
   BD CORRUPCION - Triggers (reglas ECA; T1 es del libro, pág. 173)
   Se disparan solos ante INSERT / UPDATE / DELETE y usan las tablas
   temporales INSERTED y DELETED. Cada CREATE TRIGGER va en su propio
   lote, por eso se separan con GO.
   Ejecutar DESPUÉS de tablas.sql e inserts.sql.
   ===================================================================== */
use corrupcion;
GO

/* ---------------------------------------------------------------------
   T1.- Todo ciudadano debe estar implicado en al menos un caso.
   Libro: "debería impedirse el borrado del último caso en que se ha
   visto implicado un determinado ciudadano".
   Si al borrar implicaciones (directamente, o al borrar un caso por la
   cascada) un ciudadano queda sin ningún caso, se anula la operación.
   Borrar al ciudadano completo SÍ está permitido.
--------------------------------------------------------------------- */
CREATE TRIGGER trg_cc_ultimo_caso
ON CASO_CIUDADANO
FOR DELETE
AS
IF EXISTS (
    SELECT * FROM DELETED AS d
    WHERE EXISTS (SELECT * FROM CIUDADANO AS ci WHERE ci.DNI_ciud = d.DNI_ciud)
      AND NOT EXISTS (SELECT * FROM CASO_CIUDADANO AS cc WHERE cc.DNI_ciud = d.DNI_ciud))
BEGIN
    PRINT 'Operación anulada: un ciudadano no puede quedar sin ningún caso.';
    ROLLBACK TRANSACTION;
END;
GO

/* ---------------------------------------------------------------------
   T2.- El dictamen de un caso, una vez registrado, no se borra ni se
   cambia (supuesto: "una vez concluida la investigación emiten un
   dictamen que se registrará"). Registrarlo por primera vez sí se
   permite y se avisa con un mensaje.
--------------------------------------------------------------------- */
CREATE TRIGGER trg_caso_dictamen
ON CASO
FOR UPDATE
AS
IF UPDATE(dictamen)
BEGIN
    IF EXISTS (
        SELECT * FROM DELETED AS d JOIN INSERTED AS i ON d.cod_caso = i.cod_caso
        WHERE d.dictamen IS NOT NULL
          AND (i.dictamen IS NULL OR i.dictamen <> d.dictamen))
    BEGIN
        PRINT 'Operación anulada: un dictamen ya registrado no se puede borrar ni modificar.';
        ROLLBACK TRANSACTION;
    END
    ELSE IF EXISTS (
        SELECT * FROM DELETED AS d JOIN INSERTED AS i ON d.cod_caso = i.cod_caso
        WHERE d.dictamen IS NULL AND i.dictamen IS NOT NULL)
        PRINT 'Dictamen registrado: la investigación del caso ha concluido.';
END;
GO

/* ---------------------------------------------------------------------
   PRUEBAS (cada una en su transacción; al final se deshace todo)
--------------------------------------------------------------------- */
/*
-- T1: C00001 'Caso Fujimori-Montesinos' tiene un implicado que solo está en ese caso -> se anula
BEGIN TRAN;
DELETE FROM CASO WHERE cod_caso = 'C00001';
SELECT @@TRANCOUNT AS transacciones_abiertas;   -- 0: el trigger hizo ROLLBACK
SELECT count(*) AS el_caso_sigue_existiendo FROM CASO WHERE cod_caso = 'C00001';   -- 1

-- T1: borrar un ciudadano completo sí se permite
BEGIN TRAN;
DELETE FROM CIUDADANO WHERE DNI_ciud = '36853580';
SELECT count(*) AS implicaciones_de_ese_dni FROM CASO_CIUDADANO WHERE DNI_ciud = '36853580';  -- 0
ROLLBACK;

-- T2: modificar un dictamen existente -> se anula
BEGIN TRAN;
UPDATE CASO SET dictamen = 'otro' WHERE cod_caso = 'C00001';
SELECT @@TRANCOUNT AS transacciones_abiertas;   -- 0

-- T2: registrar un dictamen nuevo -> se permite y se avisa
BEGIN TRAN;
UPDATE CASO SET dictamen = 'Sentencia condenatoria.' WHERE cod_caso = 'C00002';
ROLLBACK;
*/

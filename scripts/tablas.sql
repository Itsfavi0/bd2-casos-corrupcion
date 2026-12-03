/* =====================================================================
   BD CORRUPCION - Asociación "Voto Justo"
   Script de creación: base de datos, tablas, claves y constraints
   ===================================================================== */

/* ---------------------------------------------------------------------
   1.- BD activa: MASTER  ->  crear la BD corrupcion
   Nota: verifique la ruta de la carpeta DATA en su computadora
   (en esta PC: MSSQL17.MSSQLSERVER; en la del curso puede ser MSSQL15)
   --------------------------------------------------------------------- */

/*
use master;

create database corrupcion on primary(
    name = corrupciondata,
    filename = 'C:\Program Files\Microsoft SQL Server\MSSQL17.MSSQLSERVER\MSSQL\DATA\corrupciondata.mdf',
    size = 12MB,
    maxsize = 24MB,
    filegrowth = 2MB)
    log on(
        name = corrupcionlog,
        filename = 'C:\Program Files\Microsoft SQL Server\MSSQL17.MSSQLSERVER\MSSQL\DATA\corrupcionlog.ldf',
        size = 5MB,
        maxsize = 10MB,
        filegrowth = 1MB);
*/



/* ---------------------------------------------------------------------
   2.- BD activa: corrupcion  ->  crear las tablas y claves primarias
--------------------------------------------------------------------- */
use corrupcion;

CREATE TABLE JUEZ (
    nombrej varchar(40) NOT NULL CONSTRAINT pk_juez PRIMARY KEY,
    direccion varchar(50),
    fecha_nac datetime NOT NULL,
    fecha_inicio datetime NOT NULL
);


CREATE TABLE PARTIDO (
    nombrep varchar(40) NOT NULL CONSTRAINT pk_partido PRIMARY KEY,
    direccion varchar(50) NOT NULL
);

/* atributo multivaluado "teléfonos" -> tabla propia (paso 6) */
CREATE TABLE TELEFONO_PARTIDO (
    nombrep varchar(40) NOT NULL,
    telefono varchar(15) NOT NULL,
    CONSTRAINT pk_tel_partido PRIMARY KEY (nombrep, telefono)
);

CREATE TABLE PERIODICO(
    nombreper varchar(40) NOT NULL CONSTRAINT pk_periodico PRIMARY KEY,
    direccion varchar(50),
    tirada int NOT NULL,
    nombrep varchar(40) NULL        -- afinidad (opcional)
);

CREATE TABLE CASO(
    cod_caso char(6) NOT NULL CONSTRAINT pk_caso PRIMARY KEY,
    nombre varchar(50) NOT NULL,
    descripcion varchar(200),
    estimacion decimal(10,2) NOT NULL,   -- millones desviados
    nombreper varchar(40) NOT NULL,   -- periódico que lo descubrió
    fechadesc datetime NOT NULL,   -- fecha de descubrimiento
    nombrej varchar(40) NOT NULL,   -- juez que lo investiga
    dictamen varchar(200) NULL        -- se registra al concluir
);

CREATE TABLE CIUDADANO (
    DNI_ciud char(8) NOT NULL CONSTRAINT pk_ciudadano PRIMARY KEY,
    nombre varchar(40) NOT NULL,
    direccion varchar(50),
    patrimonio decimal(12,2),
    nombrep varchar(40) NULL, -- partido (opcional)
    puesto varchar(30) NULL -- puesto en el partido
);

/* vínculo M:N "implica" (paso 5) */
CREATE TABLE CASO_CIUDADANO (
    cod_caso char(6) NOT NULL,
    DNI_ciud char(8) NOT NULL,
    cargo varchar(40) NOT NULL
);

ALTER TABLE CASO_CIUDADANO
    ADD CONSTRAINT pk_caso_ciudadano PRIMARY KEY (cod_caso, DNI_ciud);

/* verificar la creación de las tablas */
EXEC sp_help CASO;




/* ---------------------------------------------------------------------
   3.- Claves foráneas (FOREIGN KEY constraint)
   Opciones de borrado (B) y modificación (M) según el libro
   (Diseño de BD: Problemas resueltos, pág. 171-178):
     R = restringido (NO ACTION), N = puesta a nulos (SET NULL),
     C = en cascada (CASCADE)
--------------------------------------------------------------------- */

/* B:C, M:C -> si se borra un partido, se borran sus teléfonos */
ALTER TABLE TELEFONO_PARTIDO
    ADD CONSTRAINT fk_tel_partido
    FOREIGN KEY (nombrep) REFERENCES PARTIDO(nombrep)
    ON DELETE CASCADE
    ON UPDATE CASCADE;

/* B:N, M:C -> si se borra el partido, el periódico queda sin afinidad */
ALTER TABLE PERIODICO
    ADD CONSTRAINT fk_periodico_partido
    FOREIGN KEY (nombrep) REFERENCES PARTIDO(nombrep)
    ON DELETE SET NULL
    ON UPDATE CASCADE;

/* B:R, M:C -> no se puede borrar un periódico que descubrió casos */
ALTER TABLE CASO
    ADD CONSTRAINT fk_caso_periodico
    FOREIGN KEY (nombreper) REFERENCES PERIODICO(nombreper)
    ON DELETE NO ACTION
    ON UPDATE CASCADE;

/* B:R, M:C -> no se puede borrar un juez que investiga un caso */
ALTER TABLE CASO
    ADD CONSTRAINT fk_caso_juez
    FOREIGN KEY (nombrej) REFERENCES JUEZ(nombrej)
    ON DELETE NO ACTION
    ON UPDATE CASCADE;

/* B:N, M:C -> si se borra el partido, el ciudadano queda sin partido */
ALTER TABLE CIUDADANO
    ADD CONSTRAINT fk_ciudadano_partido
    FOREIGN KEY (nombrep) REFERENCES PARTIDO(nombrep)
    ON DELETE SET NULL
    ON UPDATE CASCADE;

/* B:C, M:C -> si se borra un caso, se borran sus implicados */
ALTER TABLE CASO_CIUDADANO
    ADD CONSTRAINT fk_cc_caso
    FOREIGN KEY (cod_caso) REFERENCES CASO(cod_caso)
    ON DELETE CASCADE
    ON UPDATE CASCADE;

/* B:C, M:R -> si se borra un ciudadano, se borran sus implicaciones.
   El libro pone M:C, pero SQL Server no admite dos caminos en cascada
   hacia CASO_CIUDADANO (PARTIDO -> CIUDADANO y PARTIDO -> PERIODICO -> CASO),
   así que la modificación queda restringida: el DNI no cambia. */
ALTER TABLE CASO_CIUDADANO
    ADD CONSTRAINT fk_cc_ciudadano
    FOREIGN KEY (DNI_ciud) REFERENCES CIUDADANO(DNI_ciud)
    ON DELETE CASCADE
    ON UPDATE NO ACTION;




/* ---------------------------------------------------------------------
   4.- Otros constraints (UNIQUE, CHECK, DEFAULT)
--------------------------------------------------------------------- */

/* UNIQUE: un teléfono no puede pertenecer a dos partidos
   (el libro, pág. 174, propone "teléfono" como clave primaria porque no se repiten) */
ALTER TABLE TELEFONO_PARTIDO
    ADD CONSTRAINT uq_tel_telefono UNIQUE (telefono);

/* CHECK: solo se registra un puesto si el ciudadano pertenece a un partido */
ALTER TABLE CIUDADANO
    ADD CONSTRAINT ck_ciud_puesto CHECK (nombrep IS NOT NULL OR puesto IS NULL);

/* CHECK: la estimación de lo desviado no puede ser negativa */
ALTER TABLE CASO
    ADD CONSTRAINT ck_caso_estimacion CHECK (estimacion >= 0);

/* CHECK: el patrimonio no puede ser negativo */
ALTER TABLE CIUDADANO
    ADD CONSTRAINT ck_ciud_patrimonio CHECK (patrimonio >= 0);

/* CHECK: la tirada del periódico debe ser mayor que 0 */
ALTER TABLE PERIODICO
    ADD CONSTRAINT ck_per_tirada CHECK (tirada > 0);

/* CHECK: el juez empezó a ejercer con al menos 18 años
   (fecha de nacimiento + 18 años <= fecha de ejercicio, según el libro) */
ALTER TABLE JUEZ
    ADD CONSTRAINT ck_juez_fechas CHECK (fecha_inicio >= DATEADD(year, 18, fecha_nac));

/* UNIQUE: dos partidos no comparten la misma sede central (según el libro) */
ALTER TABLE PARTIDO
    ADD CONSTRAINT uq_partido_sede UNIQUE (direccion);

/* DEFAULT: si no se indica el patrimonio, se registra 0 */
ALTER TABLE CIUDADANO
    ADD CONSTRAINT df_ciud_patrimonio DEFAULT 0 FOR patrimonio;




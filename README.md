
> [!IMPORTANT] Trabajo final (Base de Datos II)
> - **Lunes 07 de diciembre:** Trabajo final (PPT del caso del grupo).
> - **Grupo:** Ludópatas · **Caso 6:** Casos de corrupción · **Enunciado:** libro *Adoración* (Diseño de Bases de Datos: Problemas resueltos, 2001), pág. 168.
>
> **Estructura del PPT** (entre paréntesis, diapositivas que ocupa en el modelo de 34):
> 1. Portada: título, profesora e integrantes (1)
> 2. Planteamiento del problema: enunciado y entidades (2)
> 3. Diagrama en ERwin: modelo con sus claves (3)
> 4. Modelo relacional: tablas con sus claves (4)
> 5. Creación de la base de datos: `CREATE DATABASE` (5)
> 6. Creación de las tablas: `CREATE TABLE` de cada tabla (6 a 7)
> 7. Ingreso de los datos: `INSERT` tabla por tabla (8 a 13)
> 8. Tablas con datos: resultado de cada tabla llena (14 a 20)
> 9. Claves foráneas (F.K.) (21)
> 10. Diagrama en SQL: diagrama de la BD creada (22)
> 11. Consultas: cada consulta con su resultado (23 a 34)
>
> El modelo (Proyectos de investigación) tiene 12 tablas y 12 consultas; cada grupo adapta la estructura a su caso.

> [!NOTE] Presentación CANVAS (ignorar)
> - Portada
> - Modelo ER
> - Modelo Relacional
> - Modelo Relacional - Erwin
> - Creación de base de datos
> - Creación de tablas
> - Asignación de llaves y constraints
> - Inserción de datos
> - Consultas (mín. 10)
> - ...


# Introducción

Este trabajo desarrolla la base de datos que la asociación internacional **"Voto Justo"** necesita para organizar la información de los casos de corrupción que ha investigado (caso 6 del curso, basado en el libro *Diseño de Bases de Datos: Problemas resueltos*, pág. 168).

**Objetivo:** diseñar e implementar en SQL Server una base de datos relacional, normalizada hasta la tercera forma normal, que permita registrar y consultar los casos de corrupción, los jueces que los investigan, los ciudadanos implicados, los partidos políticos y los periódicos que los descubren.

**Alcance:** la base de datos contempla 5 entidades y sus relaciones:

| **Entidad**   | **Qué registra**                                                                        |
| --------- | ----------------------------------------------------------------------------------- |
| CASO      | Código, nombre, descripción, millones desviados, fecha de descubrimiento y dictamen |
| JUEZ      | Nombre, dirección, fecha de nacimiento y fecha en que comenzó a ejercer             |
| CIUDADANO | DNI, nombre, dirección, patrimonio y, si pertenece a un partido, su puesto          |
| PARTIDO   | Nombre, dirección de la sede central y teléfonos                                    |
| PERIÓDICO | Nombre, dirección, tirada y afinidad política (opcional)                            |

Al pasar al modelo relacional se obtienen **7 tablas**: las 5 entidades más CASO_CIUDADANO (los implicados en cada caso, con su cargo) y TELEFONO_PARTIDO (los teléfonos de cada partido).

**Metodología:**
1. Análisis del enunciado y elaboración del **modelo entidad-relación**.
2. Transformación al **modelo relacional** aplicando las reglas de conversión (pasos 1 al 7) y verificación de la normalización (1FN, 2FN y 3FN).
3. Modelado en **ERwin**.
4. Implementación en **SQL Server**: creación de la base de datos y las tablas (DDL), claves primarias, claves foráneas con sus reglas de borrado y modificación, y constraints (`UNIQUE`, `CHECK`, `DEFAULT`).
5. Carga de datos con `INSERT` (DML) y elaboración de consultas con `SELECT` (DQL).
6. Optimización con índices sobre las claves foráneas y reglas de integridad adicionales con triggers (reglas ECA del libro).

**Herramientas:** Excalidraw (modelo E-R y relacional), ERwin Data Modeler, SQL Server y Visual Studio Code.

> [!NOTE] Sobre los datos
> Solo los **nombres** de los casos, partidos políticos y periódicos son reales. Todo lo demás es **ficticio o referencial** (no verificado): jueces, ciudadanos, DNI, cargos, direcciones, teléfonos, cifras, fechas, dictámenes, qué periódico descubrió cada caso y las afinidades políticas. Los datos se crearon solo para la práctica: no describen hechos ni acusan a personas reales.

# Planteamiento del problema

> [!NOTE] Enunciado (texto del libro)
> *Diseño de Bases de Datos: Problemas resueltos* (2001), Problema 4: Casos de corrupción, pág. 168.

La asociación internacional "Voto Blanco", tras una larga labor de investigación, ha logrado obtener valiosa información acerca de los numerosos casos de corrupción que se están dando en un país imaginario. Para tenerla toda ordenada y accesible va a preparar una base de datos que contenga todos estos datos.

1. De cada caso de corrupción se desea saber su código, nombre por el que se le conoce, una breve descripción y una estimación de los millones que se han desviado.
2. Cada caso es investigado por un juez del que se desea saber su nombre, dirección, fecha de nacimiento y fecha en que comenzó a ejercer. Una vez concluida la investigación del caso emiten un dictamen que se registrará.
3. En cada caso hay una serie de ciudadanos implicados, cada uno de ellos con un cargo principal determinado en el momento en que se produjo el caso. De cada uno de éstos se desea conocer su DNI, nombre, dirección y patrimonio.
4. Estos ciudadanos pueden o no pertenecer a un partido político determinado y, a veces, desempeñan un puesto en él. De cada partido quiere conocerse su nombre, dirección de la sede central y teléfonos.
5. Cada caso de corrupción es descubierto por un periódico (nombre, dirección y tirada) en una fecha determinada, que se desea saber. Cada periódico puede tener o no una afinidad con un partido político (por otro lado un partido político puede tener afinidad con varios periódicos o con ninguno).

> [!NOTE] Adaptaciones de nuestro trabajo
> - La asociación se llama **"Voto Justo"** (el libro: "Voto Blanco") y los datos son referenciales del Perú (el libro habla de "un país imaginario").
> - Se usan 5 entidades y 7 tablas; el modelo del comunicado tiene 12 tablas, y cada grupo adapta la estructura a su caso.

**Supuestos de diseño** (los que adopta el libro en su discusión, págs. 169 a 175):
- Cada caso se identifica por su código; cada ciudadano por su DNI; cada periódico y cada partido por su nombre.
- El nombre del juez (con apellidos) identifica al juez: se supone que no hay dos jueces con exactamente el mismo nombre.
- Un juez puede investigar varios casos (relación 1:N): la clave ajena `nombrej` está en CASO y no es única.
- Un ciudadano puede estar implicado en muchos casos y un caso tiene varios ciudadanos implicados (M:N), con un cargo distinto en cada caso.
- La pertenencia a un partido y el puesto son opcionales; el puesto solo tiene sentido si hay partido.
- Un periódico puede descubrir muchos casos, y todo caso lo descubre un periódico. La afinidad con un partido es opcional.
- Los teléfonos de un partido son varios (atributo multivaluado, tabla propia) y no se repiten entre partidos.

# Modelo ER

**1.** Caso

<img src="ANEXOS/Pasted image 20261201232851.png"> <br><br>

<!-- ![[Pasted image 20261201232851.png]] -->

**2.** Juez (investiga el caso y emite el dictamen)

<img src="ANEXOS/Pasted image 20261201233016.png"> <br><br>

<!-- ![[Pasted image 20261201233016.png]] -->

**3.** Ciudadanos implicados (con su cargo en cada caso)

<img src="ANEXOS/Pasted image 20261201233145.png"> <br><br>

<!-- ![[Pasted image 20261201233145.png]] -->

**4.** Partido político (con su puesto y sus teléfonos)

<img src="ANEXOS/Pasted image 20261201233437.png"> <br><br>

<!-- ![[Pasted image 20261201233437.png]] -->

**5.** Periódico (descubre el caso; afinidad con un partido)

<img src="ANEXOS/Pasted image 20261201233611.png"> <br><br>

<!-- ![[Pasted image 20261201233611.png]] -->

# En ERWIN

<img src="ANEXOS/Pasted image 20261201233938.png"> <br><br>

<!-- ![[Pasted image 20261201233938.png]] -->

# Modelo Relacional

<img src="ANEXOS/Pasted image 20261201233626.png"> <br><br>

<!-- ![[Pasted image 20261201233626.png]] -->

**Diagrama editable (Excalidraw):**
![[diagrama.io|199]]

**Reglas de borrado (B) y modificación (M)** según el libro (págs. 171 a 178): R = restringido, N = puesta a nulos, C = en cascada.

| Clave foránea                             | B | M | En el script                                                              |
| ----------------------------------------- | - | - | ------------------------------------------------------------------------- |
| CASO.nombrej → JUEZ                       | R | C | `NO ACTION` / `CASCADE`                                                   |
| CASO.nombreper → PERIODICO                | R | C | `NO ACTION` / `CASCADE`                                                   |
| CIUDADANO.nombrep → PARTIDO               | N | C | `SET NULL` / `CASCADE`                                                    |
| PERIODICO.nombrep → PARTIDO               | N | C | `SET NULL` / `CASCADE`                                                    |
| TELEFONO_PARTIDO.nombrep → PARTIDO        | C | C | `CASCADE` / `CASCADE`                                                     |
| CASO_CIUDADANO.cod_caso → CASO            | C | C | `CASCADE` / `CASCADE`                                                     |
| CASO_CIUDADANO.DNI_ciud → CIUDADANO       | C | **R** | `CASCADE` / `NO ACTION` (el libro pone M:C)                           |

> [!NOTE] Única diferencia con el libro
> `fk_cc_ciudadano` lleva `ON UPDATE NO ACTION` en lugar de `CASCADE`. SQL Server rechaza el `CASCADE` (error 1785, "multiple cascade paths") porque PARTIDO llegaría a CASO_CIUDADANO por dos caminos: PARTIDO → CIUDADANO → CASO_CIUDADANO y PARTIDO → PERIODICO → CASO → CASO_CIUDADANO. Consecuencia: el DNI de un ciudadano implicado no se puede cambiar.

# Normalización

| Forma normal | Verificación |
| --- | --- |
| **1FN** | Todos los atributos son atómicos y no hay grupos repetidos. El atributo multivaluado "teléfonos" se separó en TELEFONO_PARTIDO, y los ciudadanos implicados en CASO_CIUDADANO. |
| **2FN** | Solo hay claves compuestas en TELEFONO_PARTIDO (todos sus atributos son clave) y en CASO_CIUDADANO, donde `cargo` depende de la clave completa (cod_caso, DNI_ciud), porque un ciudadano tiene un cargo distinto en cada caso. |
| **3FN** | No hay dependencias transitivas entre atributos que no son clave. Los datos de otra entidad nunca se repiten: el partido de un ciudadano o de un periódico se guarda solo con su clave ajena, sin copiar la dirección del partido. |
| **BCNF** | Todo determinante es clave candidata. PARTIDO tiene dos (nombrep y direccion, esta última con `UNIQUE`) y cada una determina a la otra. |

**Dependencias funcionales por tabla:**
- CASO: cod_caso → nombre, descripcion, estimacion, nombreper, fechadesc, nombrej, dictamen.
- JUEZ: nombrej → direccion, fecha_nac, fecha_inicio.
- CIUDADANO: DNI_ciud → nombre, direccion, patrimonio, nombrep, puesto (el puesto depende del ciudadano, no del partido).
- PARTIDO: nombrep → direccion (y direccion → nombrep).
- PERIODICO: nombreper → direccion, tirada, nombrep.
- TELEFONO_PARTIDO: (nombrep, telefono), sin atributos adicionales; telefono tiene además `UNIQUE`.
- CASO_CIUDADANO: (cod_caso, DNI_ciud) → cargo.

**Decisiones de diseño y optimización:**
- **Claves naturales** (nombre del juez, del periódico, del partido): así lo plantea el libro y el modelo del comunicado. Su costo es que cambiar un nombre se propaga por `ON UPDATE CASCADE`. Una clave numérica (`IDENTITY`) sería más ligera, pero se aparta del enunciado.
- **Tipos de dato:** `char` para códigos de longitud fija (cod_caso, DNI), `varchar` para el resto, `decimal` para dinero (estimación con decimales: hay casos de 0.18 millones). Para fechas sin hora, `date` ocuparía 3 bytes frente a 8 de `datetime`; se deja `datetime` porque es el tipo trabajado en clase.
- **Índices** sobre las claves foráneas (SQL Server no las indexa solo): ver `scripts/indices.sql`.
- **Consultas con rangos de fechas** escritas como `fechadesc >= '20200101'` y no con `year(fechadesc) >= 2020`, para que el índice de `fechadesc` se pueda usar.
- **Restricciones con nombre** (`pk_`, `fk_`, `uq_`, `ck_`, `df_`) para que aparezcan claras en el diagrama de SQL y en los mensajes de error.
- **No se creó un catálogo de cargos y puestos.** `cargo` y `puesto` son textos que se repiten, pero no rompen la 3FN y agregar tablas se aparta del modelo del enunciado. Sería la mejora siguiente si el sistema creciera.

# SQL Server

## Conceptos trabajados en clase (T-SQL)
- DDL (Lenguaje de Definición de Datos): `CREATE`, `ALTER`, `DROP`, `TRUNCATE`.
	- Archivos de la BD: principal `.mdf`, secundarios `.ndf` y registro de transacciones `.ldf`.
	- `CREATE DATABASE ... ON PRIMARY (...) LOG ON (...)` con `NAME`, `FILENAME`, `SIZE`, `MAXSIZE`, `FILEGROWTH`.
	- `USE <bd>` / `GO` para activar la BD y separar lotes.
	- `CREATE TABLE` con tipos de datos (`char`, `varchar`, `int`, `decimal`, `money`, `datetime`) y `NULL` / `NOT NULL`.
	- `ALTER TABLE`: `ALTER COLUMN` (cambiar tipo o nulidad), `ADD` (columna o constraint), `DROP COLUMN`.
	- `DROP TABLE` y eliminar una BD (Tasks → Detach → Drop).
	- `sp_help <tabla>` para ver la estructura de una tabla.
- DML (Lenguaje de Manipulación de Datos): `INSERT`, `UPDATE`, `DELETE`.
	- `INSERT [INTO] tabla (columnas) VALUES (...)`.
	- `UPDATE tabla SET columna = valor [WHERE condición]`.
	- `DELETE tabla [WHERE condición]`.
	- `SET DATEFORMAT mdy` / `dmy` para el formato de fechas.
- DQL (Lenguaje de Consulta de Datos): `SELECT`
	- `SELECT ... FROM ... WHERE`, `SELECT *`, `DISTINCT`.
	- Reuniones (joins): en el `WHERE` (`nd = numerod`) o con `JOIN ... ON`.
	- Alias de tablas y columnas con `AS` (p. ej. `empleado AS e, empleado AS s`).
	- Subconsultas (consultas anidadas): `IN`, `> ALL`, `EXISTS`, `NOT EXISTS`, correlacionadas.
	- Conjuntos explícitos: `IN (1, 2, 3)`.
	- Funciones agregadas: `SUM`, `MAX`, `MIN`, `AVG`, `COUNT(*)`, `COUNT(DISTINCT ...)`.
	- Agrupación: `GROUP BY` y `HAVING`.
	- Comparación de subcadenas con `LIKE` y `%`, operadores aritméticos (`1.1*salario`).
	- Ordenación con `ORDER BY`.
- Constraints:
	- Tipos según la integridad que controlan:
		- Rango de valores en columnas: `DEFAULT`, `CHECK`.
		- Unicidad de registros: `PRIMARY KEY`, `UNIQUE`.
		- Referencial: `FOREIGN KEY`, `CHECK`.
	- `PRIMARY KEY`: `ALTER TABLE t ADD CONSTRAINT pk_nombre PRIMARY KEY (col1, ...)` (simple o compuesta).
	- `UNIQUE`: unicidad en columnas que no son clave primaria.
	- `FOREIGN KEY`: `ADD CONSTRAINT fk_nombre FOREIGN KEY (col) REFERENCES tabla(col)`.
	- `CHECK`: valida valores al hacer `INSERT` o `UPDATE` (p. ej. `CHECK (salario > 24000)`).
	- `DEFAULT`: `ADD CONSTRAINT df_nombre DEFAULT valor FOR columna`.
- Vistas: `CREATE VIEW nombre AS SELECT ...` (tablas virtuales); `sp_helptext` muestra su definición.
- Triggers: `CREATE TRIGGER nombre ON tabla FOR INSERT | UPDATE | DELETE AS ...`.
	- Se disparan automáticamente (a diferencia de los procedimientos almacenados).
	- Tablas temporales `INSERTED` y `DELETED` para comparar los datos nuevos y anteriores.
	- `PRINT` para enviar mensajes.

#### CREATE DATABASE (T-SQL)
Sintaxis:
```sql
CREATE DATABASE nombreBaseDatos
[ON [PRIMARY]
	[<filespec>[,...n]]
	[,<grupoArchivos>[,...n]]
]
[LOG ON{<filespec>[,...n] }]
[FOR LOAD | FOR ATTACH]
<filespec> ::=

([NAME = nombreArchivoLógico,]
FILENAME = ‘nombreArchivoSO’
[,SIZE = tamaño]
[,MAXSIZE = { tamañoMáximo | UNLIMITED}]
[,FILEGROWTH = incrementoCrecimiento])[,…n]

<grupoArchivos>::=

FILEGROUP nombreGrupoArchivos<filespec>[,...]

```

# Scripts del proyecto

Orden de ejecución (carpeta `scripts/`):

| Orden | Archivo         | Qué hace                                                                                  |
| ----- | --------------- | ----------------------------------------------------------------------------------------- |
| 1     | `tablas.sql`    | `CREATE DATABASE` (comentado), tablas, claves primarias, foráneas y constraints          |
| 2     | `inserts.sql`   | Datos: 22 partidos, 41 teléfonos, 7 periódicos, 25 jueces, 25 casos, 70 ciudadanos y 120 implicaciones |
| 3     | `indices.sql`   | Índices sobre las claves foráneas y sobre `fechadesc`                                     |
| 4     | `triggers.sql`  | Dos triggers (reglas ECA del libro)                                                       |
| 5     | `consultas.sql` | 15 consultas: C1 a C12 propias y C13 a C15 del libro                                      |

## Constraints (además de PK y FK)

| Tipo      | Tabla            | Regla                                                                 |
| --------- | ---------------- | --------------------------------------------------------------------- |
| `UNIQUE`  | PARTIDO          | `direccion`: dos partidos no comparten sede central (libro)           |
| `UNIQUE`  | TELEFONO_PARTIDO | `telefono`: un teléfono no pertenece a dos partidos (libro, pág. 174) |
| `CHECK`   | CASO             | `estimacion >= 0`                                                     |
| `CHECK`   | CIUDADANO        | `patrimonio >= 0`                                                     |
| `CHECK`   | CIUDADANO        | `nombrep IS NOT NULL OR puesto IS NULL`: solo hay puesto si hay partido |
| `CHECK`   | PERIODICO        | `tirada > 0`                                                          |
| `CHECK`   | JUEZ             | `fecha_inicio >= fecha_nac + 18 años` (libro, pág. 172)               |
| `DEFAULT` | CIUDADANO        | `patrimonio = 0`                                                      |

## Triggers

Se disparan solos y usan las tablas temporales `INSERTED` y `DELETED`. Se ejecutan después de cargar los datos (`triggers.sql`, con sus pruebas al final).

| Trigger               | Tabla           | Evento | Regla                                                                                                                                                      |
| --------------------- | --------------- | ------ | ---------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `trg_cc_ultimo_caso`  | CASO_CIUDADANO  | DELETE | Libro, pág. 173: todo ciudadano debe estar implicado en al menos un caso. Si una operación lo dejaría sin ningún caso, se anula con `ROLLBACK`. Borrar al ciudadano completo sí se permite. |
| `trg_caso_dictamen`   | CASO            | UPDATE | Un dictamen ya registrado no se borra ni se cambia (supuesto del enunciado). Registrarlo por primera vez se permite y avisa con `PRINT`.                   |

## Consultas

| Consulta  | Qué muestra                                                                 | Conceptos                                    |
| --------- | --------------------------------------------------------------------------- | -------------------------------------------- |
| C1        | Partidos con 3 o más militantes implicados                                  | JOIN, `COUNT(DISTINCT)`, `AVG`, `HAVING`     |
| C2        | Ciudadanos con más casos que el promedio                                    | subconsulta correlacionada, tabla derivada   |
| C3        | Casos con estimación mayor que todos los de 'Perú 21'                       | `> ALL`, reunión en el `WHERE`               |
| C4        | Ciudadanos sin partido implicados en casos sin dictamen y nunca congresistas | `EXISTS`, `NOT EXISTS`                      |
| C5        | Partidos sin militantes implicados en casos anteriores a 2015               | `NOT EXISTS` anidado                         |
| C6        | Periódicos que descubrieron más casos que el promedio                       | `GROUP BY`, `SUM/MAX/MIN/AVG`, `HAVING` con subconsulta |
| C7        | Jueces de casos con sentencia o 'Caso Los…': edad y experiencia             | `LIKE`, operadores aritméticos               |
| C8        | Parejas de ciudadanos del mismo partido en el mismo caso                    | autorreunión con alias                       |
| C9        | Casos de 2016 a 2018 de dos periódicos con 4 o más implicados               | `IN`, `1.1 *`, `HAVING`                      |
| C10       | Implicado de mayor patrimonio por caso                                      | subconsultas correlacionadas con `MAX`       |
| C11       | Cargos con 5 o más implicados                                               | `GROUP BY`, `HAVING`                         |
| C12       | Casos sin dictamen desde 2020                                               | `IS NULL`, `GROUP BY`                        |
| C13 a C15 | Las 3 consultas del libro (págs. 178 y 179)                                 | reuniones, `DISTINCT`                        |

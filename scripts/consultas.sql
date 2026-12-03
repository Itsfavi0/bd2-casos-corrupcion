/* =====================================================================
   BD CORRUPCION - Consultas (DQL: SELECT)
   Conceptos usados:
     - reuniones en el WHERE y con JOIN ... ON
     - alias de tablas y columnas (AS), autorreunión (self join)
     - DISTINCT, SELECT *
     - consultas anidadas: IN, > ALL, EXISTS, NOT EXISTS, correlacionadas
     - conjuntos explícitos: IN ('...', '...')
     - funciones agregadas: SUM, MAX, MIN, AVG, COUNT(*), COUNT(DISTINCT)
     - GROUP BY y HAVING
     - LIKE con %, operadores aritméticos, ORDER BY
   ===================================================================== */
use corrupcion;


/* C1: Para cada partido político, obtener el número de militantes
   implicados (distintos), el número de casos distintos en los que
   aparecen y el patrimonio promedio de esos militantes.
   Mostrar solo los partidos con 3 o más militantes implicados,
   ordenados de mayor a menor número de implicados. */
select p.nombrep as PARTIDO,
    count(distinct cc.DNI_ciud) as MILITANTES_IMPLICADOS,
    count(distinct cc.cod_caso) as CASOS_DISTINTOS,
    avg(ci.patrimonio) as PATRIMONIO_PROMEDIO
from ((PARTIDO as p join CIUDADANO as ci on p.nombrep = ci.nombrep)
    join CASO_CIUDADANO as cc on ci.DNI_ciud = cc.DNI_ciud)
group by p.nombrep
having count(distinct cc.DNI_ciud) >= 3
order by MILITANTES_IMPLICADOS desc, p.nombrep;



/* C2: Obtener el DNI, nombre y número de casos de los ciudadanos que
   están implicados en más casos que el promedio de casos por
   ciudadano implicado (subconsulta correlacionada + tabla derivada). */
select ci.DNI_ciud, ci.nombre, 
   (select count(*) from CASO_CIUDADANO where DNI_ciud = ci.DNI_ciud) as NUM_CASOS
from CIUDADANO as ci
where (
   select count(*) from CASO_CIUDADANO
   where DNI_ciud = ci.DNI_ciud) >
   (select avg(1.0 * t.total)
      from (select count(*) as total
         from CASO_CIUDADANO
         group by DNI_ciud) as t)
order by NUM_CASOS desc, ci.nombre;


/* C3: Listar el nombre del caso, su estimación, el juez que lo
   investiga y el periódico que lo descubrió, para los casos cuya
   estimación es mayor que la de TODOS los casos descubiertos por
   'Perú 21' (> ALL). Reunión en el WHERE. */
select c.nombre as CASO, c.estimacion, j.nombrej as JUEZ, pe.nombreper as PERIODICO
from CASO as c, JUEZ as j, PERIODICO as pe
where c.nombrej = j.nombrej and c.nombreper = pe.nombreper
  and c.estimacion > all (select estimacion
                          from CASO
                          where nombreper = 'Perú 21')
order by c.estimacion desc;



/* C4: Obtener los ciudadanos SIN partido político que están implicados
   en al menos un caso que todavía no tiene dictamen (EXISTS) y que
   NO han ocupado nunca un cargo de 'Congresista' (NOT EXISTS). */
select ci.DNI_ciud, ci.nombre, ci.patrimonio from CIUDADANO as ci
where ci.nombrep is null and exists (
   select * from CASO_CIUDADANO as cc, CASO as c
   where cc.cod_caso = c.cod_caso and cc.DNI_ciud = ci.DNI_ciud and c.dictamen is null) 
   and not exists (
      select * from CASO_CIUDADANO as cc
      where cc.DNI_ciud = ci.DNI_ciud and cc.cargo = 'Congresista')
order by ci.patrimonio desc;



/* C5: Obtener los partidos políticos que NO tienen ningún militante
   implicado en un caso descubierto antes del año 2015
   (NOT EXISTS anidado en dos niveles), junto con sus teléfonos. */
select p.nombrep, t.telefono from PARTIDO as p 
join TELEFONO_PARTIDO as t 
on p.nombrep = t.nombrep
where not exists (
   select * from CIUDADANO as ci
   where ci.nombrep = p.nombrep and exists (
      select * from CASO_CIUDADANO as cc 
      join CASO as c
      on cc.cod_caso = c.cod_caso
      where cc.DNI_ciud = ci.DNI_ciud and c.fechadesc < '20150101'))
order by p.nombrep, t.telefono;



/* C6: Para cada periódico, obtener el número de casos descubiertos,
   la suma, el máximo, el mínimo y el promedio de las estimaciones.
   Mostrar solo los periódicos que descubrieron más casos que el
   promedio de casos por periódico (HAVING con subconsulta). */
select pe.nombreper as PERIODICO,
       pe.tirada,
       count(*) as CASOS,
       sum(c.estimacion) as SUMA,
       max(c.estimacion) as MAXIMO,
       min(c.estimacion) as MINIMO,
       avg(c.estimacion) as PROMEDIO
from PERIODICO as pe 
join CASO as c on pe.nombreper = c.nombreper
group by pe.nombreper, pe.tirada
having count(*) > (select 1.0 * count(*) / count(distinct nombreper) from CASO)
order by CASOS desc, PROMEDIO desc;


/* C7: Para los casos con sentencia ('Sentencia%') o cuyo nombre
   empieza con 'Caso Los' (LIKE), mostrar el juez, la edad con la que
   comenzó a ejercer, sus años de experiencia al descubrirse el caso
   y los años transcurridos desde el descubrimiento hasta hoy
   (operadores aritméticos). */
select c.nombre as CASO,
       j.nombrej as JUEZ,
       year(j.fecha_inicio) - year(j.fecha_nac) as EDAD_INICIO,
       year(c.fechadesc) - year(j.fecha_inicio) as EXPERIENCIA_AL_CASO,
       year(getdate()) - year(c.fechadesc) as ANIOS_DESDE_DESCUBRIMIENTO,
       c.dictamen
from CASO as c 
join JUEZ as j 
on c.nombrej = j.nombrej
where c.dictamen like 'Sentencia%' or c.nombre like 'Caso Los%'
order by ANIOS_DESDE_DESCUBRIMIENTO desc;



/* C8: Obtener las parejas de ciudadanos del MISMO partido que están
   implicados juntos en el MISMO caso (autorreunión con alias). */
select distinct c.nombre as CASO,
       ci1.nombrep as PARTIDO,
       ci1.nombre as CIUDADANO_1,
       ci2.nombre as CIUDADANO_2
from CASO_CIUDADANO as cc1, CASO_CIUDADANO as cc2, CIUDADANO as ci1, CIUDADANO as ci2, CASO as c
where cc1.cod_caso = cc2.cod_caso
  and cc1.DNI_ciud < cc2.DNI_ciud
  and cc1.DNI_ciud = ci1.DNI_ciud
  and cc2.DNI_ciud = ci2.DNI_ciud
  and ci1.nombrep = ci2.nombrep
  and cc1.cod_caso = c.cod_caso
order by c.nombre, ci1.nombrep;


/* C9: Para los casos descubiertos por 'El Comercio' o 'La República'
   (conjunto explícito IN) entre 2016 y 2018, obtener el número de
   implicados, el patrimonio total de los implicados, la estimación
   en millones y su equivalente proyectado con un 10% de intereses.
   Solo los casos con al menos 4 implicados. */
select c.cod_caso, c.nombre,
   count(*) as IMPLICADOS,
   sum(ci.patrimonio) as PATRIMONIO_TOTAL,
   c.estimacion,
   1.1 * c.estimacion as ESTIMACION_CON_INTERES
from CASO as c, CASO_CIUDADANO as cc, CIUDADANO as ci
where c.cod_caso = cc.cod_caso
   and cc.DNI_ciud = ci.DNI_ciud
   and c.nombreper in ('El Comercio', 'La República')
   and c.fechadesc >= '20160101' and c.fechadesc < '20190101'
group by c.cod_caso, c.nombre, c.estimacion
having count(*) >= 4
order by IMPLICADOS desc, c.estimacion desc;



/* C10: Para cada caso, obtener el implicado con MAYOR patrimonio, su
   cargo en el caso y su partido; además, cuántos otros casos tiene
   ese ciudadano (subconsultas correlacionadas con MAX y COUNT). */
select c.nombre as CASO,
   ci.nombre as IMPLICADO,
   cc.cargo,
   ci.nombrep as PARTIDO,
   ci.patrimonio,
   (select count(*) from CASO_CIUDADANO as x
   where x.DNI_ciud = ci.DNI_ciud and x.cod_caso <> c.cod_caso) as OTROS_CASOS
from CASO as c
   join CASO_CIUDADANO as cc on c.cod_caso = cc.cod_caso
   join CIUDADANO as ci on cc.DNI_ciud = ci.DNI_ciud
where ci.patrimonio = (
   select max(ci2.patrimonio) from CASO_CIUDADANO as cc2, CIUDADANO as ci2
   where cc2.DNI_ciud = ci2.DNI_ciud and cc2.cod_caso = c.cod_caso)
order by ci.patrimonio desc;



/* C11: Para cada cargo ocupado por los implicados, obtener el número
   de implicados y su patrimonio promedio. Mostrar solo los cargos
   con 5 o más implicados, ordenados de mayor a menor. */
select cc.cargo, count(*) as IMPLICADOS, avg(ci.patrimonio) as PATRIMONIO_PROMEDIO
from CASO_CIUDADANO as cc 
join CIUDADANO as ci 
on cc.DNI_ciud = ci.DNI_ciud
group by cc.cargo
having count(*) >= 5
order by IMPLICADOS desc;


/* C12: Listar los casos que aún no tienen dictamen y fueron descubiertos
   desde el año 2020, con el periódico que los descubrió, el juez que
   los investiga y el número de implicados. */
select c.nombre as CASO,
   c.nombreper as PERIODICO,
   c.nombrej as JUEZ,
   c.fechadesc,
   count(cc.DNI_ciud) as IMPLICADOS
from CASO as c, CASO_CIUDADANO as cc
where c.cod_caso = cc.cod_caso and c.dictamen is null and c.fechadesc >= '20200101'
group by c.nombre, c.nombreper, c.nombrej, c.fechadesc
order by c.fechadesc desc;



/* ---------------------------------------------------------------------
   CONSULTAS DEL LIBRO (Diseño de BD: Problemas resueltos, pág. 178-179)
   "XXX" = caso C00002 (Caso Odebrecht), "YYY" = partido 'Avanza País'
--------------------------------------------------------------------- */

/* C13: Implicados (y partidos en que militan) en el caso "XXX". */
select ci.DNI_ciud, ci.nombre, ci.nombrep as PARTIDO
from CASO_CIUDADANO as cc, CIUDADANO as ci
where cc.cod_caso = 'C00002'
   and cc.DNI_ciud = ci.DNI_ciud;


/* C14: Casos descubiertos por los periódicos afines al partido "YYY". */
select c.*
from CASO as c, PERIODICO as pe
where pe.nombrep = 'Avanza País'
   and c.nombreper = pe.nombreper;


/* C15: Jueces que investigan casos en los que hay implicados miembros
   del partido "YYY". */
select distinct c.nombrej as JUEZ
from CASO as c, CIUDADANO as ci, CASO_CIUDADANO as cc
where ci.nombrep = 'Avanza País'
   and ci.DNI_ciud = cc.DNI_ciud
   and cc.cod_caso = c.cod_caso;

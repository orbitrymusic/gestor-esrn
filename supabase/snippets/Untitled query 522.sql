select
  (select count(*) from alumnos)     as alumnos,
  (select count(*) from cursos)      as cursos,
  (select count(*) from personal)    as personal,
  (select count(*) from trayectoria) as trayectorias;
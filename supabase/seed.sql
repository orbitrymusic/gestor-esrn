-- =====================================================================
-- GestorESRN · seed.sql · DATOS DE PRUEBA FICTICIOS
-- =====================================================================
-- Generado a partir de lib/data/mock/*.ts. Se ejecuta automáticamente
-- después de las migraciones con:   npx supabase db reset
--
--  * Nombres y DNI son ficticios (anonimizados). NO usar en la base con datos reales.
--  * Los códigos del mock (A101, C6, P3...) se tradujeron a uuid de forma
--    determinística: el mismo código da siempre el mismo uuid. El código original
--    figura como comentario al final de cada fila.
--  * Las filas se insertan en orden de dependencias (primero lo que otras tablas referencian).
--  * Si cambian los mocks, hay que regenerar este archivo.
-- =====================================================================

-- personal (10)
insert into public.personal ("id", "apellido", "nombre", "dni", "rol", "email", "telefono", "direccion", "area_del_personal", "activo") values
  ('2e2b1053-e6d0-5723-a32e-ec40e38195aa', 'Marini', 'Alessandro', '25462322', 'admin', 'a.marini@gestoresrn.edu.ar', '299-4000001', 'Cipolletti, Río Negro', 'Administracion', true),  -- P1
  ('2da92f9e-3fcc-569f-9e19-32adbe25bd53', 'Gregory', 'Amalia', '25197868', 'profesor', 'a.gregory@gestoresrn.edu.ar', '299-4000002', 'Cipolletti, Río Negro', 'Ciencia y Tecnologia', true),  -- P2
  ('e438168c-e8a2-5556-a9dc-4463b2e1e824', 'Marini', 'Alessandro', '25462322', 'profesor', 'alessandro.marini@gestoresrn.edu.ar', '299-4000001', 'Cipolletti, Río Negro', 'Ciencia y Tecnologia', true),  -- P3
  ('1d95c03c-ee61-50dd-95e2-3873e4e9da0a', 'Graziano', 'Marta Fernanda', '32150499', 'profesor', 'mf.graziano@gestoresrn.edu.ar', '299-4000004', 'Cipolletti, Río Negro', 'Ciencia y Tecnologia', true),  -- P4
  ('e8c6645d-c884-587b-8ea5-bb8f53a0239f', 'Iniesta', 'Patricia', '27349267', 'profesor', 'p.iniesta@gestoresrn.edu.ar', '299-4000005', 'Cipolletti, Río Negro', 'Ciencia y Tecnologia', true),  -- P5
  ('516ceb77-3033-50ce-b0d5-c3f9a9ed41a3', 'Baez', 'Irma', '40237123', 'profesor', 'i.baez@gestoresrn.edu.ar', '299-4000006', 'Cipolletti, Río Negro', 'Ciencia y Tecnologia', true),  -- P6
  ('f3563d07-1a0d-5c97-9727-7790e7495577', 'Soteli', 'Francisco', '36237129', 'profesor', 'f.soteli@gestoresrn.edu.ar', '299-4000007', 'Cipolletti, Río Negro', 'Ciencias Sociales y Humanidades', true),  -- P7
  ('495026ef-0b34-50d1-973f-f6553ad22801', 'Aranguren', 'Amira', '33237905', 'profesor', 'a.aranguren@gestoresrn.edu.ar', '299-4000008', 'Cipolletti, Río Negro', 'Ciencias Sociales y Humanidades', true),  -- P8
  ('9536e09d-01f5-54ee-b11a-63b6194b6b22', 'Melacini', 'Angelica', '37235320', 'profesor', 'a.melacini@gestoresrn.edu.ar', '299-4000009', 'Cipolletti, Río Negro', 'Lengua y Literatura', true),  -- P9
  ('f3dd4e9e-5091-555b-a11f-799abba009c7', 'Sanabria', 'Leonardo', '30739328', 'profesor', 'l.sanabria@gestoresrn.edu.ar', '299-4000010', 'Cipolletti, Río Negro', 'Matematica', true)  -- P10
;

-- alumnos (24)
insert into public.alumnos ("id", "dni", "apellido", "nombre", "direccion", "email_padre", "tel_padre", "email_madre", "tel_madre", "email_tutor", "tel_tutor", "email_personal", "activo", "observaciones_generales") values
  ('01269d39-751a-5ece-8def-637bb7c61396', '51616951', 'ACIAR MONTENEGRO', 'Ruben Carlos', null, null, null, null, null, null, null, 'ruben.aciar@alumnos.gestoresrn.edu.ar', true, 'Asistencia crítica (0% en 2° cuatrimestre a la fecha de corte del mock).'),  -- A101
  ('0d952944-78ee-5108-b249-93c72fc8bb5b', '50481126', 'ARAYA', 'Amanda Shakira', null, null, null, null, null, null, null, 'amanda.araya@alumnos.gestoresrn.edu.ar', true, null),  -- A102
  ('efe67347-a336-5d98-a6e6-418e5d45d10f', '59180615', 'BARCO', 'Ariel', null, null, null, null, null, null, null, 'ariel.barco@alumnos.gestoresrn.edu.ar', true, null),  -- A103
  ('2087a481-dd22-5fbc-95aa-9d33a0efdc4c', '56573927', 'MANRIQUEZ LISTORTI', 'Mariano', null, null, null, null, null, null, null, 'mariano.manriquez@alumnos.gestoresrn.edu.ar', true, 'Buen desempeño sostenido.'),  -- A104
  ('8a54ae72-b834-5ed9-84af-114702e330e4', '51190593', 'ALEGRE', 'Rafael', null, null, null, null, null, null, null, 'rafael.alegre@alumnos.gestoresrn.edu.ar', false, 'Baja: dejó la escuela en el 1° cuatrimestre 2026.'),  -- A105
  ('d3571980-fe8a-5b74-ae36-62e3a3a37b5e', '54796899', 'BRITES', 'Damian', null, null, null, null, null, null, null, 'damian.brites@alumnos.gestoresrn.edu.ar', false, 'Baja: dejó la escuela en el 1° cuatrimestre 2026.'),  -- A106
  ('9657455a-09dd-5252-9950-e27c0b589e42', '52558346', 'ABDALA', 'Emir', null, null, null, null, null, null, null, 'emir.abdala@alumnos.gestoresrn.edu.ar', true, 'Buen desempeño sostenido.'),  -- A107
  ('aaadc7cc-d05b-5347-a7ec-691d34686658', '52149068', 'MERLO', 'Juan', null, null, null, null, null, null, null, 'juan.merlo@alumnos.gestoresrn.edu.ar', true, 'Desempeño irregular.'),  -- A108
  ('99ba0936-650d-5a61-aa3c-e7cf57aaa27e', '53686590', 'ARMANDINI', 'Roberto Ignacio', null, null, null, null, null, null, null, 'roberto.armandini@alumnos.gestoresrn.edu.ar', true, 'En 2025 no cumplió la asistencia mínima (75%) requerida para aprobar la trayectoria.'),  -- A201
  ('451da646-6481-58bf-9bf5-fe22bddc6026', '51607530', 'ALVAREZ', 'Gabriela Fernanda', null, null, null, null, null, null, null, 'gabriela.alvarez@alumnos.gestoresrn.edu.ar', true, 'Adeuda 1° año: aprobó TTC 2025 pero desaprobó Biología del 2° cuatrimestre → perdió la trayectoria completa.'),  -- A202
  ('ef3822e8-8cf5-5e5c-87fd-bf86fc22c70f', '51026506', 'WEBER GASTALDI', 'Rebeca Gimena', null, null, null, null, null, null, null, 'rebeca.weber@alumnos.gestoresrn.edu.ar', true, null),  -- A203
  ('1b2df5d9-67e0-57c6-ab48-2cbfc86c0b69', '52159359', 'BASUALDO PEREYRA', 'Valentina Estela', null, null, null, null, null, null, null, 'valentina.basualdo@alumnos.gestoresrn.edu.ar', true, 'Adeuda 1° año: aprobó TTC 2025 pero desaprobó Biología del 1° cuatrimestre → perdió la trayectoria completa.'),  -- A204
  ('a2c3c1ac-0853-5673-9a52-7fdf9ad10b39', '50412702', 'SANCHEZ LOMBARDI', 'Francisco Agustin', null, null, null, null, null, null, null, 'francisco.sanchez@alumnos.gestoresrn.edu.ar', true, 'Adeuda la trayectoria de 1° año (2025).'),  -- A205
  ('86858095-a980-5a20-9061-00e6e7e34de1', '53816031', 'GLOMBA MARTINEZ', 'Nahuel Alejandro', null, null, null, null, null, null, null, 'nahuel.glomba@alumnos.gestoresrn.edu.ar', true, 'Adeuda 1° año: aprobó TTC 2025 pero desaprobó Biología en ambos cuatrimestres → perdió la trayectoria completa.'),  -- A206
  ('48a8fc8a-2340-5b0d-bbbd-b00768745008', '52802760', 'FERNANDEZ', 'Aldana', null, null, null, null, null, null, null, 'aldana.fernandez@alumnos.gestoresrn.edu.ar', true, 'Alumna nueva en la institución en 2026, no cursó 1° año en esta escuela.'),  -- A207
  ('89707fc5-8003-5ca2-9eba-fd330af388c7', '50885189', 'PODHAJCER', 'Samuel', null, null, null, null, null, null, null, 'samuel.podhajcer@alumnos.gestoresrn.edu.ar', true, 'Adeuda la trayectoria de 1° año (2025).'),  -- A208
  ('3e36ffbf-e679-5f15-8211-47d3de8698a6', '43258174', 'ASCENCIO', 'Matias Tomas', null, null, null, null, null, null, null, 'matias.ascencio@alumnos.gestoresrn.edu.ar', true, 'Adeuda las trayectorias de 2°, 3° y 4° año.'),  -- A301
  ('3412ab18-bcb3-5be6-8c03-c720a1918a6a', '41703975', 'PEREZ CENSI', 'Carla Agostina', null, null, null, null, null, null, null, 'carla.perez@alumnos.gestoresrn.edu.ar', true, 'Adeuda las trayectorias de 3° y 4° año.'),  -- A302
  ('39257845-3119-5ecc-a7bf-8e49772a41c0', '40368513', 'BASCO', 'Vicente Manuel', null, null, null, null, null, null, null, 'vicente.basco@alumnos.gestoresrn.edu.ar', true, null),  -- A303
  ('a83f8d03-a47d-56ae-b515-7f5813fdc51d', '40576242', 'SALVIA', 'Juan Manuel', null, null, null, null, null, null, null, 'juan.salvia@alumnos.gestoresrn.edu.ar', true, 'Adeuda la trayectoria de 4° año.'),  -- A304
  ('38fa0af5-7b46-5c62-8120-6a0f2134d2a5', '41300288', 'MORALES', 'Brenda Ramona', null, null, null, null, null, null, null, 'brenda.morales@alumnos.gestoresrn.edu.ar', true, 'Adeuda las trayectorias de 3° y 4° año.'),  -- A305
  ('d4ad3549-2437-5cc9-a122-8a3552589bfb', '41294587', 'LEDER', 'Daniel Adolfo', null, null, null, null, null, null, null, 'daniel.leder@alumnos.gestoresrn.edu.ar', true, 'Adeuda las trayectorias de 1°, 2°, 3° y 4° año.'),  -- A306
  ('d4e3975e-028c-5b56-8053-a9489083b93d', '44773591', 'PONZINNIBIO SALIERI', 'Andres Manuel', null, null, null, null, null, null, null, 'andres.ponzinnibio@alumnos.gestoresrn.edu.ar', true, 'Adeuda las trayectorias de 1°, 2°, 3° y 4° año.'),  -- A307
  ('45916471-17e2-509d-b349-5da6e9d2b416', '41618278', 'RANDAZO LEWIS', 'Mariana Sofia', null, null, null, null, null, null, null, 'mariana.randazo@alumnos.gestoresrn.edu.ar', true, null)  -- A308
;

-- cursos (34)
insert into public.cursos ("id", "agrupamiento", "turno", "anio_lectivo") values
  ('647293f3-34f5-564a-815a-2de9ecef9345', '1°2°', 'Mañana', 2025),  -- C1
  ('025c1584-9515-5120-952f-b1d8631c652d', '1°2°', 'Tarde', 2025),  -- C2
  ('5f3b947a-b79a-5e25-863c-d0364ed755e8', '1°1°', 'Mañana', 2026),  -- C3
  ('faf12c47-908a-5888-a460-2e0c55765a63', '1°1°', 'Tarde', 2026),  -- C4
  ('658abf15-abcc-58f6-b770-232540d39f28', '1°2°', 'Mañana', 2026),  -- C5
  ('d5383f86-c80e-52a4-936c-12eb3d1f338a', '1°2°', 'Tarde', 2026),  -- C6
  ('3ff51058-2e88-5cb5-a1de-b07583bcfdd2', '1°3°', 'Mañana', 2026),  -- C7
  ('d6f2d293-ad15-5c6c-a4fe-1e88de89d72c', '1°3°', 'Tarde', 2026),  -- C8
  ('06b5fe1b-3cdb-528a-9877-e8c37506233e', '2°1°', 'Mañana', 2026),  -- C9
  ('040d2f7e-c7b9-5c0d-be35-5157260ba914', '2°1°', 'Tarde', 2026),  -- C10
  ('f1f4ac82-c6ab-537b-b2f5-ae167a6dbafa', '2°2°', 'Mañana', 2026),  -- C11
  ('fdf71589-51de-5758-87bc-b5e33d24ddb1', '2°2°', 'Tarde', 2026),  -- C12
  ('9c53e546-d453-5130-a19c-d2cf3bee8c52', '3°1°', 'Mañana', 2026),  -- C13
  ('b8544515-d1d9-5959-9457-61915948022b', '3°1°', 'Tarde', 2026),  -- C14
  ('5e2d86a5-9e46-5abf-b6f4-00108ecc30fb', '3°2°', 'Mañana', 2026),  -- C15
  ('4516daa2-20c7-5bd7-9768-5a217e8d99f0', '3°2°', 'Tarde', 2026),  -- C16
  ('3d4a67f7-9df5-5734-b73b-2a41402c1a53', '3°3°', 'Mañana', 2026),  -- C17
  ('1fea8d13-60db-5c37-b9b5-f279ca37bb74', '3°3°', 'Tarde', 2026),  -- C18
  ('4fefcd9f-1694-51f7-9c4e-b17bfb8bd8d6', '4°1°', 'Mañana', 2026),  -- C19
  ('1fc9b66b-5861-5c42-b8ca-0dc5833a5167', '4°1°', 'Tarde', 2026),  -- C20
  ('2409fa92-9cea-55c0-a0cd-ec74bc59901a', '4°2°', 'Mañana', 2026),  -- C21
  ('9c49df02-0295-5b0d-8aec-5262ec5b18e4', '4°2°', 'Tarde', 2026),  -- C22
  ('e9a63aaa-4e93-56e9-9c0c-94a0f53d7f36', '4°3°', 'Mañana', 2026),  -- C23
  ('7f18933e-c2ea-5f15-a1f2-dbae1943966a', '4°3°', 'Tarde', 2026),  -- C24
  ('e66763f1-209f-581b-8814-9e70f2ce09a8', '5°1°', 'Mañana', 2026),  -- C25
  ('43496ec1-86a7-5856-9eab-22a24ccc5bb3', '5°1°', 'Tarde', 2026),  -- C26
  ('7bf5c85f-4cb3-5a17-9ba5-8bed712b9238', '5°2°', 'Mañana', 2026),  -- C27
  ('83685348-b8e2-53eb-9881-c2f0fa7558c1', '5°2°', 'Tarde', 2026),  -- C28
  ('09c9776a-cbca-55b0-8c20-cc946e8d6f95', '5°3°', 'Mañana', 2026),  -- C29
  ('2fa5ebd4-fba6-5500-a762-298c2bcd373d', '5°3°', 'Tarde', 2026),  -- C30
  ('71d9c025-1510-5c43-b004-d6b8b0beea9d', '1°3°', 'Tarde', 2022),  -- C31
  ('ac8efb2e-9783-58f2-bb31-e6b1eb09171c', '2°3°', 'Tarde', 2023),  -- C32
  ('42ff4953-df12-5027-bb4d-b7da884fad30', '3°3°', 'Tarde', 2024),  -- C33
  ('2fc308ef-3118-5451-95c0-bd0076aa9163', '4°3°', 'Tarde', 2025)  -- C34
;

-- parametros_anio_lectivo (5): 2022 a 2025 ya cerrados; 2026 en curso.
insert into public.parametros_anio_lectivo ("anio_lectivo", "fin_primer_cuatrimestre", "fecha_cierre", "cierre_ejecutado_en") values
  (2022, '2022-07-08', '2022-12-15', '2022-12-15 18:00:00-03'),
  (2023, '2023-07-07', '2023-12-15', '2023-12-15 18:00:00-03'),
  (2024, '2024-07-05', '2024-12-13', '2024-12-13 18:00:00-03'),
  (2025, '2025-07-04', '2025-12-15', '2025-12-15 18:00:00-03'),
  (2026, '2026-07-10', '2026-12-15', null)
;

-- matricula (24)
insert into public.matricula ("id", "fk_alumno", "fk_curso", "fecha_desde", "fecha_hasta", "activa", "motivo_cambio") values
  ('cf7e05e8-8f66-58f1-9773-ff54a87da7bd', '01269d39-751a-5ece-8def-637bb7c61396', 'd5383f86-c80e-52a4-936c-12eb3d1f338a', '2026-03-01', null, true, null),  -- Matr1
  ('33333885-c06a-5d2f-bd64-35765fbff76f', '0d952944-78ee-5108-b249-93c72fc8bb5b', 'd5383f86-c80e-52a4-936c-12eb3d1f338a', '2026-03-01', null, true, null),  -- Matr2
  ('d417ff6d-3f81-5484-8fbb-59ae3fe92efd', 'efe67347-a336-5d98-a6e6-418e5d45d10f', 'd5383f86-c80e-52a4-936c-12eb3d1f338a', '2026-03-01', null, true, null),  -- Matr3
  ('14a90784-c358-5158-a165-373a9abc7a8d', '2087a481-dd22-5fbc-95aa-9d33a0efdc4c', 'd5383f86-c80e-52a4-936c-12eb3d1f338a', '2026-03-01', null, true, null),  -- Matr4
  ('d573f04f-bfcf-5320-bac0-198dadb71302', '8a54ae72-b834-5ed9-84af-114702e330e4', 'd5383f86-c80e-52a4-936c-12eb3d1f338a', '2026-03-01', '2026-06-30', false, 'Abandono escolar'),  -- Matr5
  ('4711478f-99ce-5069-9d82-94c91d211956', 'd3571980-fe8a-5b74-ae36-62e3a3a37b5e', 'd5383f86-c80e-52a4-936c-12eb3d1f338a', '2026-03-01', '2026-06-30', false, 'Abandono escolar'),  -- Matr6
  ('e275fa5a-b532-55e2-afc8-1bc048eccd17', '9657455a-09dd-5252-9950-e27c0b589e42', 'd5383f86-c80e-52a4-936c-12eb3d1f338a', '2026-03-01', null, true, null),  -- Matr7
  ('77250258-935b-5762-ae1e-4bb674954436', 'aaadc7cc-d05b-5347-a7ec-691d34686658', 'd5383f86-c80e-52a4-936c-12eb3d1f338a', '2026-03-01', null, true, null),  -- Matr8
  ('14b80119-c418-5db4-a0fc-946fa5462490', '99ba0936-650d-5a61-aa3c-e7cf57aaa27e', 'fdf71589-51de-5758-87bc-b5e33d24ddb1', '2026-03-01', null, true, null),  -- Matr9
  ('ecd44a02-4a5a-5476-aadb-86779b084b4f', '451da646-6481-58bf-9bf5-fe22bddc6026', 'fdf71589-51de-5758-87bc-b5e33d24ddb1', '2026-03-01', null, true, null),  -- Matr10
  ('9b14ffba-a720-5a2a-91a4-c71e10235e87', 'ef3822e8-8cf5-5e5c-87fd-bf86fc22c70f', 'fdf71589-51de-5758-87bc-b5e33d24ddb1', '2026-03-01', null, true, null),  -- Matr11
  ('f5a25449-4e00-572c-90ef-1d20d0ada0b2', '1b2df5d9-67e0-57c6-ab48-2cbfc86c0b69', 'fdf71589-51de-5758-87bc-b5e33d24ddb1', '2026-03-01', null, true, null),  -- Matr12
  ('ccef6702-09e6-5c57-a1a4-eed890aaa684', 'a2c3c1ac-0853-5673-9a52-7fdf9ad10b39', 'fdf71589-51de-5758-87bc-b5e33d24ddb1', '2026-03-01', null, true, null),  -- Matr13
  ('a155ad16-dc54-5c09-8d19-ffb48e563ca8', '86858095-a980-5a20-9061-00e6e7e34de1', 'fdf71589-51de-5758-87bc-b5e33d24ddb1', '2026-03-01', null, true, null),  -- Matr14
  ('631a7ccc-be45-5ae2-9faa-60f2736aef6d', '48a8fc8a-2340-5b0d-bbbd-b00768745008', 'fdf71589-51de-5758-87bc-b5e33d24ddb1', '2026-03-01', null, true, null),  -- Matr15
  ('d117b3d9-4188-5bd4-993a-08bf4fba6b77', '89707fc5-8003-5ca2-9eba-fd330af388c7', 'fdf71589-51de-5758-87bc-b5e33d24ddb1', '2026-03-01', null, true, null),  -- Matr16
  ('93e929ff-d8a9-5f28-9a1f-bdefc1c78b32', '3e36ffbf-e679-5f15-8211-47d3de8698a6', '2fa5ebd4-fba6-5500-a762-298c2bcd373d', '2026-03-01', null, true, null),  -- Matr17
  ('f957be1b-d0e1-56c5-a200-bb35dee32ffe', '3412ab18-bcb3-5be6-8c03-c720a1918a6a', '2fa5ebd4-fba6-5500-a762-298c2bcd373d', '2026-03-01', null, true, null),  -- Matr18
  ('c57d74d9-9325-5a04-8df1-d4ac9bdcc2bd', '39257845-3119-5ecc-a7bf-8e49772a41c0', '2fa5ebd4-fba6-5500-a762-298c2bcd373d', '2026-03-01', null, true, null),  -- Matr19
  ('a3529d28-19d4-5851-a74d-898871a50ac7', 'a83f8d03-a47d-56ae-b515-7f5813fdc51d', '2fa5ebd4-fba6-5500-a762-298c2bcd373d', '2026-03-01', null, true, null),  -- Matr20
  ('d9c6f733-262e-5e00-98e5-7992fbbf8aa1', '38fa0af5-7b46-5c62-8120-6a0f2134d2a5', '2fa5ebd4-fba6-5500-a762-298c2bcd373d', '2026-03-01', null, true, null),  -- Matr21
  ('5f9a9f65-85a7-5159-a0a0-fe8f51d33070', 'd4ad3549-2437-5cc9-a122-8a3552589bfb', '2fa5ebd4-fba6-5500-a762-298c2bcd373d', '2026-03-01', null, true, null),  -- Matr22
  ('7fa346af-0a2f-51a8-915b-80e92d811aae', 'd4e3975e-028c-5b56-8053-a9489083b93d', '2fa5ebd4-fba6-5500-a762-298c2bcd373d', '2026-03-01', null, true, null),  -- Matr23
  ('7d7a24be-aea8-5dd6-859e-19c001d6d76e', '45916471-17e2-509d-b349-5da6e9d2b416', '2fa5ebd4-fba6-5500-a762-298c2bcd373d', '2026-03-01', null, true, null)  -- Matr24
;

-- materias (17)
insert into public.materias ("id", "anio_del_ciclo", "nombre", "programa", "contenidos", "area_asignatura", "categorizacion_ciclo", "vigente_desde", "vigente_hasta") values
  ('2ebfc96c-69ed-506b-94d6-e2a4704bb6cb', 1, 'Biologia', 2026, null, 'Ciencia y Tecnologia', 'Ciclo Basico', '2026-02-14', null),  -- M1
  ('dd31a0fe-2d10-5d7c-868f-983df23f0878', 1, 'TTC', 2026, null, 'Ciencia y Tecnologia', 'Ciclo Basico', '2026-02-14', null),  -- M2
  ('4659f5ac-f4e5-5ddc-aab8-83a06b6843b2', 2, 'Quimica', 2026, null, 'Ciencia y Tecnologia', 'Ciclo Basico', '2026-02-14', null),  -- M3
  ('30ec81fc-5048-5afa-9524-20c024aa7d5b', 2, 'Fisica', 2026, null, 'Ciencia y Tecnologia', 'Ciclo Basico', '2026-02-14', null),  -- M4
  ('c39aa6d9-0b12-5836-a058-d1f63fa13895', 2, 'TMult.', 2026, null, 'Ciencia y Tecnologia', 'Ciclo Basico', '2026-02-14', null),  -- M5
  ('bd327104-549b-5205-9aad-a42703515d61', 3, 'Biologia', 2026, null, 'Ciencia y Tecnologia', 'Ciclo Superior', '2026-02-14', null),  -- M6
  ('5b03a230-fd7a-56bf-8c61-aae4e862f5f7', 3, 'Taller PC', 2026, null, 'Ciencia y Tecnologia', 'Ciclo Superior', '2026-02-14', null),  -- M7
  ('a444c7c1-5bac-55cf-bfe6-988fd74c4007', 3, 'Fisica', 2026, null, 'Ciencia y Tecnologia', 'Ciclo Superior', '2026-02-14', null),  -- M8
  ('68dd987c-acd5-5073-85d0-2d24e2a51657', 4, 'Taller PC', 2026, null, 'Ciencia y Tecnologia', 'Ciclo Superior', '2026-02-14', null),  -- M9
  ('6aa2f384-a4dd-5431-b88c-9d3644e17e95', 4, 'Quimica', 2026, null, 'Ciencia y Tecnologia', 'Ciclo Superior', '2026-02-14', null),  -- M10
  ('bf729cf8-ae67-50d6-bf5c-66777517bac0', 5, 'Taller PC', 2026, null, 'Ciencia y Tecnologia', 'Ciclo Orientado', '2026-02-14', null),  -- M11
  ('7860df5f-aca2-5806-8e60-84fff8a16c42', 5, 'Sociologia de las organizaciones', 2026, null, 'Ciencias Sociales y Humanidades', 'Ciclo Orientado', '2026-02-14', null),  -- M12
  ('b4113709-fa8b-5d32-8c7b-da9a35bd0cd7', 1, 'Biologia', 2025, null, 'Ciencia y Tecnologia', 'Ciclo Basico', '2025-02-14', null),  -- M13
  ('09c83f5f-e025-51f6-baec-2e72d15d8b20', 1, 'TTC', 2025, null, 'Ciencia y Tecnologia', 'Ciclo Basico', '2025-02-14', null),  -- M14
  ('8e8e9b51-90f9-5f01-93b4-86c2730896ac', 1, 'Matematicas', 2026, null, 'Matematica', 'Ciclo Basico', '2026-02-14', null),  -- M15
  ('0fc84782-7ebe-5388-afa2-6725589f7620', 1, 'Lengua y Literatura', 2026, null, 'Lengua y Literatura', 'Ciclo Basico', '2026-02-14', null),  -- M16
  ('9c3b01cf-2e20-5952-a39a-ee6df95d55b0', 5, 'Filosofia', 2026, null, 'Ciencias Sociales y Humanidades', 'Ciclo Orientado', '2026-02-16', null)  -- M17
;

-- asignacion_dictado (17)
insert into public.asignacion_dictado ("id", "fk_personal", "fk_materia", "fk_curso", "fecha_asignacion", "fecha_inactivacion") values
  ('78b7080a-cae2-5dcd-a11f-dd64dde92ebf', 'e438168c-e8a2-5556-a9dc-4463b2e1e824', '2ebfc96c-69ed-506b-94d6-e2a4704bb6cb', 'd5383f86-c80e-52a4-936c-12eb3d1f338a', '2026-02-20', null),  -- Asign1
  ('b08c2a01-b299-5320-ac6f-b0437616bf80', 'e8c6645d-c884-587b-8ea5-bb8f53a0239f', 'dd31a0fe-2d10-5d7c-868f-983df23f0878', 'd5383f86-c80e-52a4-936c-12eb3d1f338a', '2026-02-20', null),  -- Asign2
  ('307fa3b8-a0c0-5185-acde-433e274ca903', '2da92f9e-3fcc-569f-9e19-32adbe25bd53', 'dd31a0fe-2d10-5d7c-868f-983df23f0878', 'd5383f86-c80e-52a4-936c-12eb3d1f338a', '2026-02-20', null),  -- Asign3
  ('be078145-4497-5d3c-af75-d09aec0fa7ae', 'e438168c-e8a2-5556-a9dc-4463b2e1e824', 'dd31a0fe-2d10-5d7c-868f-983df23f0878', 'd5383f86-c80e-52a4-936c-12eb3d1f338a', '2026-02-20', null),  -- Asign4
  ('43b1c5fe-fe7c-5594-b1e3-17a53502cec8', 'f3dd4e9e-5091-555b-a11f-799abba009c7', '8e8e9b51-90f9-5f01-93b4-86c2730896ac', 'd5383f86-c80e-52a4-936c-12eb3d1f338a', '2026-02-20', null),  -- Asign5
  ('7f66181b-60e7-5e9e-829a-8106fc318c51', '9536e09d-01f5-54ee-b11a-63b6194b6b22', '0fc84782-7ebe-5388-afa2-6725589f7620', 'd5383f86-c80e-52a4-936c-12eb3d1f338a', '2026-02-20', null),  -- Asign6
  ('ee4828e3-a740-5fab-9864-126142cbc170', 'e438168c-e8a2-5556-a9dc-4463b2e1e824', 'c39aa6d9-0b12-5836-a058-d1f63fa13895', 'fdf71589-51de-5758-87bc-b5e33d24ddb1', '2026-02-20', null),  -- Asign7
  ('4855b963-95ff-5cf3-83d2-c6ea382aa95e', '2da92f9e-3fcc-569f-9e19-32adbe25bd53', 'c39aa6d9-0b12-5836-a058-d1f63fa13895', 'fdf71589-51de-5758-87bc-b5e33d24ddb1', '2026-02-20', null),  -- Asign8
  ('3be52bd7-4fd0-518e-8d19-74df6dffb62d', '1d95c03c-ee61-50dd-95e2-3873e4e9da0a', 'c39aa6d9-0b12-5836-a058-d1f63fa13895', 'fdf71589-51de-5758-87bc-b5e33d24ddb1', '2026-02-20', null),  -- Asign9
  ('feb35723-74a2-530b-b900-dc0b23293629', '1d95c03c-ee61-50dd-95e2-3873e4e9da0a', '4659f5ac-f4e5-5ddc-aab8-83a06b6843b2', 'fdf71589-51de-5758-87bc-b5e33d24ddb1', '2026-02-20', null),  -- Asign10
  ('b4541451-44c8-5e75-834b-84a97fa7f913', '2da92f9e-3fcc-569f-9e19-32adbe25bd53', '30ec81fc-5048-5afa-9524-20c024aa7d5b', 'fdf71589-51de-5758-87bc-b5e33d24ddb1', '2026-02-20', null),  -- Asign11
  ('a2332a8d-b218-5398-af0f-56b04a8c5407', 'e438168c-e8a2-5556-a9dc-4463b2e1e824', 'bf729cf8-ae67-50d6-bf5c-66777517bac0', '2fa5ebd4-fba6-5500-a762-298c2bcd373d', '2026-02-20', null),  -- Asign12
  ('86768150-cf3d-59ed-8020-65932856c4f8', '1d95c03c-ee61-50dd-95e2-3873e4e9da0a', 'bf729cf8-ae67-50d6-bf5c-66777517bac0', '2fa5ebd4-fba6-5500-a762-298c2bcd373d', '2026-02-20', null),  -- Asign13
  ('0f0f8ebe-abcd-5756-8940-98def48f61c8', '516ceb77-3033-50ce-b0d5-c3f9a9ed41a3', 'bf729cf8-ae67-50d6-bf5c-66777517bac0', '2fa5ebd4-fba6-5500-a762-298c2bcd373d', '2026-02-20', null),  -- Asign14
  ('02edd896-7122-599c-83c2-0549ed5f3645', 'f3563d07-1a0d-5c97-9727-7790e7495577', '7860df5f-aca2-5806-8e60-84fff8a16c42', '2fa5ebd4-fba6-5500-a762-298c2bcd373d', '2026-02-20', null),  -- Asign15
  ('74b584bb-baac-52de-9295-3bd3f34d898a', '495026ef-0b34-50d1-973f-f6553ad22801', '7860df5f-aca2-5806-8e60-84fff8a16c42', '2fa5ebd4-fba6-5500-a762-298c2bcd373d', '2026-02-20', null),  -- Asign16
  ('96f00ebe-92df-52e8-8e60-9e4931892eb2', 'f3563d07-1a0d-5c97-9727-7790e7495577', '9c3b01cf-2e20-5952-a39a-ee6df95d55b0', '2fa5ebd4-fba6-5500-a762-298c2bcd373d', '2026-02-20', null)  -- Asign17
;

-- Un titular a cargo por materia y curso (en los talleres, el primero de la lista).
update public.asignacion_dictado set a_cargo = true where id in (
  '78b7080a-cae2-5dcd-a11f-dd64dde92ebf',  -- Asign1  Biología 1°2° (P3)
  'b08c2a01-b299-5320-ac6f-b0437616bf80',  -- Asign2  TTC 1°2°, taller (P5 a cargo; P2 y P3 solo consultan)
  '43b1c5fe-fe7c-5594-b1e3-17a53502cec8',  -- Asign5  Matemática 1°2°
  '7f66181b-60e7-5e9e-829a-8106fc318c51',  -- Asign6  Lengua 1°2°
  'ee4828e3-a740-5fab-9864-126142cbc170',  -- Asign7  TMult. 2°2°, taller (P3 a cargo)
  'feb35723-74a2-530b-b900-dc0b23293629',  -- Asign10 Química 2°2°
  'b4541451-44c8-5e75-834b-84a97fa7f913',  -- Asign11 Física 2°2° (P2)
  'a2332a8d-b218-5398-af0f-56b04a8c5407',  -- Asign12 Taller PC 5°3°, taller (P3 a cargo)
  '02edd896-7122-599c-83c2-0549ed5f3645',  -- Asign15 Sociología 5°3° (P7 a cargo)
  '96f00ebe-92df-52e8-8e60-9e4931892eb2'   -- Asign17 Filosofía 5°3°
);

-- Suplencia de ejemplo: Física 2°2°, P6 reemplaza a P2 durante agosto 2026 (ya vencida:
-- hoy la carga volvió sola a P2).
insert into public.asignacion_dictado ("id", "fk_personal", "fk_materia", "fk_curso", "fecha_asignacion", "fecha_inactivacion", "tipo", "a_cargo", "vigente_hasta") values
  ('6b1e2d4c-0a7f-4c11-9d3e-5f2a8b9c0d11', '516ceb77-3033-50ce-b0d5-c3f9a9ed41a3', '30ec81fc-5048-5afa-9524-20c024aa7d5b', 'fdf71589-51de-5758-87bc-b5e33d24ddb1', '2026-08-03', null, 'suplente', false, '2026-08-28')  -- AsignSup1
;

-- actividades (10)
insert into public.actividades ("id", "fk_materia", "fk_curso", "nombre", "contenidos", "fecha_incorpora_actividad") values
  ('f3b6b731-1403-59c2-a41d-6508111b52b3', '2ebfc96c-69ed-506b-94d6-e2a4704bb6cb', 'd5383f86-c80e-52a4-936c-12eb3d1f338a', 'TP N°1: La biología y sus ramas', 'Ramas de la biología, método científico aplicado a las ciencias naturales.', '2026-03-10'),  -- Activ1
  ('f86b77e8-4f72-5c8a-a355-85e21d94b023', 'dd31a0fe-2d10-5d7c-868f-983df23f0878', 'd5383f86-c80e-52a4-936c-12eb3d1f338a', 'TP N°1: Esa cosa llamada ciencia', 'El método científico, observación y experimentación.', '2026-03-12'),  -- Activ2
  ('af759367-e817-5d8b-851c-719301d057d6', '8e8e9b51-90f9-5f01-93b4-86c2730896ac', 'd5383f86-c80e-52a4-936c-12eb3d1f338a', 'TP N°1: Conjuntos numéricos', 'Números naturales, enteros y racionales.', '2026-03-11'),  -- Activ3
  ('a775f0d2-ac12-5d8a-8ddd-57e299d8f8fd', '0fc84782-7ebe-5388-afa2-6725589f7620', 'd5383f86-c80e-52a4-936c-12eb3d1f338a', 'TP N°1: El texto narrativo', 'Estructura del relato, narrador y personajes.', '2026-03-13'),  -- Activ4
  ('f1b86b06-cc0a-5392-b8c8-e9392983445e', '4659f5ac-f4e5-5ddc-aab8-83a06b6843b2', 'fdf71589-51de-5758-87bc-b5e33d24ddb1', 'TP N°1: Agua, recurso vital', 'Propiedades del agua, ciclo hidrológico.', '2026-03-16'),  -- Activ5
  ('fe48801b-817c-5c00-bab2-536e1f408e76', '30ec81fc-5048-5afa-9524-20c024aa7d5b', 'fdf71589-51de-5758-87bc-b5e33d24ddb1', 'TP N°1: Magnitudes y mediciones', 'Sistema Internacional de Unidades, instrumentos de medición.', '2026-03-17'),  -- Activ6
  ('2d9b9731-c413-5844-9ce6-9dd214aa94ed', 'c39aa6d9-0b12-5836-a058-d1f63fa13895', 'fdf71589-51de-5758-87bc-b5e33d24ddb1', 'TP N°4: Un día sin electricidad', 'Energía eléctrica, fuentes y consumo responsable.', '2026-03-18'),  -- Activ7
  ('64dc1053-4cad-59b2-87ca-3d119fd8e27b', 'bf729cf8-ae67-50d6-bf5c-66777517bac0', '2fa5ebd4-fba6-5500-a762-298c2bcd373d', 'TP N°1: Dieta en la edad de piedra', 'Alimentación humana a lo largo de la historia.', '2026-03-19'),  -- Activ8
  ('a0ed32fc-095c-537b-988e-d367cf56dbe3', '7860df5f-aca2-5806-8e60-84fff8a16c42', '2fa5ebd4-fba6-5500-a762-298c2bcd373d', 'TP N°1: Introducción a las organizaciones', 'Concepto de organización, tipos y estructura.', '2026-03-20'),  -- Activ9
  ('97e4020d-8b73-5492-9e8d-787bf1202500', '9c3b01cf-2e20-5952-a39a-ee6df95d55b0', '2fa5ebd4-fba6-5500-a762-298c2bcd373d', 'TP N°1: ¿Qué es filosofar?', 'Origen del pensamiento filosófico, grandes preguntas.', '2026-03-23')  -- Activ10
;

-- entrega_actividad (10)
insert into public.entrega_actividad ("id", "fk_alumno", "fk_actividad", "estado", "nota", "fecha_aprobacion", "cantidad_devoluciones", "anotaciones", "qr_generado_en", "fecha_entrega", "fk_registrado_por") values
  ('d8b4868b-ee31-575d-9976-976a61acf091', '0d952944-78ee-5108-b249-93c72fc8bb5b', 'f3b6b731-1403-59c2-a41d-6508111b52b3', 'aprobado', 8, '2026-03-24', 0, null, '2026-03-10T13:20:00-03:00', '2026-03-17T14:10:00-03:00', 'e438168c-e8a2-5556-a9dc-4463b2e1e824'),  -- EntAct1
  ('b639fdc7-2755-5a96-beb2-303461c1ff33', 'efe67347-a336-5d98-a6e6-418e5d45d10f', 'f3b6b731-1403-59c2-a41d-6508111b52b3', 'devuelto', null, null, 1, 'Falta desarrollar la conclusión.', '2026-03-10T13:20:00-03:00', '2026-03-17T14:12:00-03:00', 'e438168c-e8a2-5556-a9dc-4463b2e1e824'),  -- EntAct2
  ('a05902d9-a3c1-5acf-864a-12006820f355', '2087a481-dd22-5fbc-95aa-9d33a0efdc4c', 'f3b6b731-1403-59c2-a41d-6508111b52b3', 'aprobado', 9, '2026-03-24', 0, null, '2026-03-10T13:20:00-03:00', '2026-03-17T14:11:00-03:00', 'e438168c-e8a2-5556-a9dc-4463b2e1e824'),  -- EntAct3
  ('4550fae2-17ec-5bcd-985d-3126a8ec33a1', '01269d39-751a-5ece-8def-637bb7c61396', 'f3b6b731-1403-59c2-a41d-6508111b52b3', 'pendiente', null, null, 0, null, '2026-03-10T13:20:00-03:00', null, null),  -- EntAct4
  ('73c0393b-75a9-5d0b-9105-0f7a17f3d144', '0d952944-78ee-5108-b249-93c72fc8bb5b', 'f86b77e8-4f72-5c8a-a355-85e21d94b023', 'aprobado', 7, '2026-03-26', 0, null, null, '2026-03-19T15:20:00-03:00', 'e8c6645d-c884-587b-8ea5-bb8f53a0239f'),  -- EntAct5
  ('5e723e2e-9fdb-5ec8-bd3e-5c7c0204b8a7', 'aaadc7cc-d05b-5347-a7ec-691d34686658', 'f86b77e8-4f72-5c8a-a355-85e21d94b023', 'entregado', null, null, 0, null, null, '2026-03-26T15:05:00-03:00', '2da92f9e-3fcc-569f-9e19-32adbe25bd53'),  -- EntAct6
  ('54c61aa8-1556-546e-8ac5-01b20c754e7c', 'ef3822e8-8cf5-5e5c-87fd-bf86fc22c70f', 'f1b86b06-cc0a-5392-b8c8-e9392983445e', 'aprobado', 8, '2026-03-30', 0, null, null, '2026-03-24T14:30:00-03:00', '1d95c03c-ee61-50dd-95e2-3873e4e9da0a'),  -- EntAct7
  ('ceebc279-fc00-5e81-8be5-f08730e53098', '99ba0936-650d-5a61-aa3c-e7cf57aaa27e', 'f1b86b06-cc0a-5392-b8c8-e9392983445e', 'pendiente', null, null, 0, null, null, null, null),  -- EntAct8
  ('646a0c1b-0906-5bd1-9b09-52b38c601d2d', '39257845-3119-5ecc-a7bf-8e49772a41c0', '64dc1053-4cad-59b2-87ca-3d119fd8e27b', 'aprobado', 9, '2026-04-02', 0, null, '2026-03-19T13:15:00-03:00', '2026-03-27T15:00:00-03:00', 'e438168c-e8a2-5556-a9dc-4463b2e1e824'),  -- EntAct9
  ('6297653a-e1f4-5744-9eee-f34053db3bef', 'd4ad3549-2437-5cc9-a122-8a3552589bfb', '64dc1053-4cad-59b2-87ca-3d119fd8e27b', 'devuelto', null, null, 2, 'Segunda devolución: faltan las citas bibliográficas.', '2026-03-19T13:15:00-03:00', '2026-03-27T15:02:00-03:00', 'e438168c-e8a2-5556-a9dc-4463b2e1e824')  -- EntAct10
;

-- trayectoria (56)
-- anio_del_ciclo lo completa la base desde el curso. Las que eran "vencida-perdida"
-- quedaron "en curso": como su año lectivo ya cerró, cuentan como ADEUDADAS.
insert into public.trayectoria ("id", "fk_alumno", "fk_curso", "area", "ciclo_institucional", "anio_lectivo", "aprobado_fecha", "estado", "anotaciones") values
  ('b1982930-df52-515a-aa34-daecec9808cf', '01269d39-751a-5ece-8def-637bb7c61396', 'd5383f86-c80e-52a4-936c-12eb3d1f338a', 'Ciencia y Tecnologia', 'Ciclo Basico', 2026, null, 'en curso', null),  -- T1
  ('eb681dfd-62ce-53ea-a502-05a2137509d0', '0d952944-78ee-5108-b249-93c72fc8bb5b', 'd5383f86-c80e-52a4-936c-12eb3d1f338a', 'Ciencia y Tecnologia', 'Ciclo Basico', 2026, null, 'en curso', null),  -- T2
  ('b0d1470c-9d48-5ea0-b5de-439057a1ad06', 'efe67347-a336-5d98-a6e6-418e5d45d10f', 'd5383f86-c80e-52a4-936c-12eb3d1f338a', 'Ciencia y Tecnologia', 'Ciclo Basico', 2026, null, 'en curso', null),  -- T3
  ('0ca70462-253c-53f9-ad6f-eea5aa8b44c5', '2087a481-dd22-5fbc-95aa-9d33a0efdc4c', 'd5383f86-c80e-52a4-936c-12eb3d1f338a', 'Ciencia y Tecnologia', 'Ciclo Basico', 2026, null, 'en curso', null),  -- T4
  ('15ddfcfc-b905-50bc-86b5-3a26ae013d11', '8a54ae72-b834-5ed9-84af-114702e330e4', 'd5383f86-c80e-52a4-936c-12eb3d1f338a', 'Ciencia y Tecnologia', 'Ciclo Basico', 2026, null, 'en curso', 'Trayectoria interrumpida por baja del alumno.'),  -- T5
  ('99588149-6a15-5bae-96f7-c1e62a5b6f62', 'd3571980-fe8a-5b74-ae36-62e3a3a37b5e', 'd5383f86-c80e-52a4-936c-12eb3d1f338a', 'Ciencia y Tecnologia', 'Ciclo Basico', 2026, null, 'en curso', 'Trayectoria interrumpida por baja del alumno.'),  -- T6
  ('2051812c-dc04-52ae-b256-115e3caad07d', '9657455a-09dd-5252-9950-e27c0b589e42', 'd5383f86-c80e-52a4-936c-12eb3d1f338a', 'Ciencia y Tecnologia', 'Ciclo Basico', 2026, null, 'en curso', null),  -- T7
  ('5887bf70-5344-5ee4-a28c-e69e9078c9d9', 'aaadc7cc-d05b-5347-a7ec-691d34686658', 'd5383f86-c80e-52a4-936c-12eb3d1f338a', 'Ciencia y Tecnologia', 'Ciclo Basico', 2026, null, 'en curso', null),  -- T8
  ('bf9e84e1-4a72-5b18-844b-746f01515d91', '2087a481-dd22-5fbc-95aa-9d33a0efdc4c', 'd5383f86-c80e-52a4-936c-12eb3d1f338a', 'Matematica', 'Ciclo Basico', 2026, null, 'en curso', null),  -- T9
  ('9b4635e9-3bcc-5e3b-96d8-f767df496153', '9657455a-09dd-5252-9950-e27c0b589e42', 'd5383f86-c80e-52a4-936c-12eb3d1f338a', 'Lengua y Literatura', 'Ciclo Basico', 2026, null, 'en curso', null),  -- T10
  ('74ce3369-5bdb-51f8-b07c-a13b77b038a6', '99ba0936-650d-5a61-aa3c-e7cf57aaa27e', '025c1584-9515-5120-952f-b1d8631c652d', 'Ciencia y Tecnologia', 'Ciclo Basico', 2025, null, 'en curso', 'En 2025 no cumplió la asistencia mínima (75%) para aprobar la trayectoria de 1° año.'),  -- T11
  ('7f86e43d-5376-588a-b282-96ef8ab6b457', '99ba0936-650d-5a61-aa3c-e7cf57aaa27e', 'fdf71589-51de-5758-87bc-b5e33d24ddb1', 'Ciencia y Tecnologia', 'Ciclo Basico', 2026, null, 'en curso', null),  -- T12
  ('a0a548d9-c241-54c9-8991-5b00f86a5776', '451da646-6481-58bf-9bf5-fe22bddc6026', '025c1584-9515-5120-952f-b1d8631c652d', 'Ciencia y Tecnologia', 'Ciclo Basico', 2025, null, 'en curso', 'Aprobó TTC 2025 (ambos cuatrimestres) pero desaprobó Biología del 2° cuatrimestre. Al vencer el plazo perdió también lo aprobado de TTC.'),  -- T13
  ('95791230-6b54-5a88-813b-bcbb9690dc97', '451da646-6481-58bf-9bf5-fe22bddc6026', 'fdf71589-51de-5758-87bc-b5e33d24ddb1', 'Ciencia y Tecnologia', 'Ciclo Basico', 2026, null, 'en curso', null),  -- T14
  ('c97f4610-bbfe-501c-8358-d5a857cdb430', 'ef3822e8-8cf5-5e5c-87fd-bf86fc22c70f', 'fdf71589-51de-5758-87bc-b5e33d24ddb1', 'Ciencia y Tecnologia', 'Ciclo Basico', 2026, null, 'en curso', null),  -- T15
  ('e783453c-50bf-53b8-8130-d3699529dc74', '1b2df5d9-67e0-57c6-ab48-2cbfc86c0b69', '025c1584-9515-5120-952f-b1d8631c652d', 'Ciencia y Tecnologia', 'Ciclo Basico', 2025, null, 'en curso', 'Aprobó TTC 2025 pero desaprobó Biología del 1° cuatrimestre. Al vencer el plazo perdió también lo aprobado de TTC.'),  -- T16
  ('23ee3d98-5f51-5099-843c-01018b820090', '1b2df5d9-67e0-57c6-ab48-2cbfc86c0b69', 'fdf71589-51de-5758-87bc-b5e33d24ddb1', 'Ciencia y Tecnologia', 'Ciclo Basico', 2026, null, 'en curso', null),  -- T17
  ('1f9bbdc3-7dfd-511f-816c-a0181d5248f5', 'a2c3c1ac-0853-5673-9a52-7fdf9ad10b39', '025c1584-9515-5120-952f-b1d8631c652d', 'Ciencia y Tecnologia', 'Ciclo Basico', 2025, null, 'en curso', 'Adeuda la trayectoria de 1° año (2025), sin mayor detalle registrado.'),  -- T18
  ('f758e781-3388-5ef8-b3cb-830caf6fc486', 'a2c3c1ac-0853-5673-9a52-7fdf9ad10b39', 'fdf71589-51de-5758-87bc-b5e33d24ddb1', 'Ciencia y Tecnologia', 'Ciclo Basico', 2026, null, 'en curso', null),  -- T19
  ('3b5503ce-0434-5040-8209-e4a494950ff4', '86858095-a980-5a20-9061-00e6e7e34de1', '025c1584-9515-5120-952f-b1d8631c652d', 'Ciencia y Tecnologia', 'Ciclo Basico', 2025, null, 'en curso', 'Desaprobó Biología en ambos cuatrimestres de 2025. Al vencer el plazo perdió también lo aprobado de TTC.'),  -- T20
  ('fefaf28b-bbc0-55ee-bfac-7e31fa428a64', '86858095-a980-5a20-9061-00e6e7e34de1', 'fdf71589-51de-5758-87bc-b5e33d24ddb1', 'Ciencia y Tecnologia', 'Ciclo Basico', 2026, null, 'en curso', null),  -- T21
  ('50dfcc0e-60c3-57dc-b3da-ae02ff22194f', '48a8fc8a-2340-5b0d-bbbd-b00768745008', 'fdf71589-51de-5758-87bc-b5e33d24ddb1', 'Ciencia y Tecnologia', 'Ciclo Basico', 2026, null, 'en curso', null),  -- T22
  ('f2ff7dbb-5c31-566e-b7e1-62e4ecba59b0', '89707fc5-8003-5ca2-9eba-fd330af388c7', '025c1584-9515-5120-952f-b1d8631c652d', 'Ciencia y Tecnologia', 'Ciclo Basico', 2025, null, 'en curso', 'Adeuda la trayectoria de 1° año (2025), sin mayor detalle registrado.'),  -- T23
  ('a476fb43-c9e9-56dd-91a1-7bc22660058b', '89707fc5-8003-5ca2-9eba-fd330af388c7', 'fdf71589-51de-5758-87bc-b5e33d24ddb1', 'Ciencia y Tecnologia', 'Ciclo Basico', 2026, null, 'en curso', null),  -- T24
  ('b7ef2c10-5d24-5174-842c-5ea870ffd635', '3e36ffbf-e679-5f15-8211-47d3de8698a6', 'ac8efb2e-9783-58f2-bb31-e6b1eb09171c', 'Ciencia y Tecnologia', 'Ciclo Basico', 2023, null, 'en curso', 'Adeuda la trayectoria de 2° año (cursada en 2023). Simplificación del mock: no se detalla el desglose por materia de esta trayectoria histórica (no contamos con el catálogo de Materias vigente en ese año); el checklist real debe completarse al cargar la trayectoria en el sistema definitivo.'),  -- T25
  ('a69fa95c-fef5-54e7-88f4-683abebb1ed3', '3e36ffbf-e679-5f15-8211-47d3de8698a6', '42ff4953-df12-5027-bb4d-b7da884fad30', 'Ciencia y Tecnologia', 'Ciclo Superior', 2024, null, 'en curso', 'Adeuda la trayectoria de 3° año (cursada en 2024). Simplificación del mock: no se detalla el desglose por materia de esta trayectoria histórica (no contamos con el catálogo de Materias vigente en ese año); el checklist real debe completarse al cargar la trayectoria en el sistema definitivo.'),  -- T26
  ('ab75fa37-5a03-569f-9982-2e305f6c992f', '3e36ffbf-e679-5f15-8211-47d3de8698a6', '2fc308ef-3118-5451-95c0-bd0076aa9163', 'Ciencia y Tecnologia', 'Ciclo Superior', 2025, null, 'en curso', 'Adeuda la trayectoria de 4° año (cursada en 2025). Simplificación del mock: no se detalla el desglose por materia de esta trayectoria histórica (no contamos con el catálogo de Materias vigente en ese año); el checklist real debe completarse al cargar la trayectoria en el sistema definitivo.'),  -- T27
  ('33b90d3d-6049-55fd-afaa-30dbc76f3b44', '3e36ffbf-e679-5f15-8211-47d3de8698a6', '2fa5ebd4-fba6-5500-a762-298c2bcd373d', 'Ciencia y Tecnologia', 'Ciclo Orientado', 2026, null, 'en curso', null),  -- T28
  ('11c78e1b-e2f6-5955-ab01-f5d4bff9267e', '3e36ffbf-e679-5f15-8211-47d3de8698a6', '2fa5ebd4-fba6-5500-a762-298c2bcd373d', 'Ciencias Sociales y Humanidades', 'Ciclo Orientado', 2026, null, 'en curso', null),  -- T29
  ('26717e7f-4518-5e48-b664-26c6bef4f119', '3412ab18-bcb3-5be6-8c03-c720a1918a6a', '42ff4953-df12-5027-bb4d-b7da884fad30', 'Ciencia y Tecnologia', 'Ciclo Superior', 2024, null, 'en curso', 'Adeuda la trayectoria de 3° año (cursada en 2024). Simplificación del mock: no se detalla el desglose por materia de esta trayectoria histórica (no contamos con el catálogo de Materias vigente en ese año); el checklist real debe completarse al cargar la trayectoria en el sistema definitivo.'),  -- T30
  ('35c4d206-9eca-54ba-b0b1-befed5f8aa58', '3412ab18-bcb3-5be6-8c03-c720a1918a6a', '2fc308ef-3118-5451-95c0-bd0076aa9163', 'Ciencia y Tecnologia', 'Ciclo Superior', 2025, null, 'en curso', 'Adeuda la trayectoria de 4° año (cursada en 2025). Simplificación del mock: no se detalla el desglose por materia de esta trayectoria histórica (no contamos con el catálogo de Materias vigente en ese año); el checklist real debe completarse al cargar la trayectoria en el sistema definitivo.'),  -- T31
  ('5d505259-2426-5721-84e3-93c7c6e6f902', '3412ab18-bcb3-5be6-8c03-c720a1918a6a', '2fa5ebd4-fba6-5500-a762-298c2bcd373d', 'Ciencia y Tecnologia', 'Ciclo Orientado', 2026, null, 'en curso', null),  -- T32
  ('c8642e61-158f-5cb8-92f1-3d1a387c6289', '3412ab18-bcb3-5be6-8c03-c720a1918a6a', '2fa5ebd4-fba6-5500-a762-298c2bcd373d', 'Ciencias Sociales y Humanidades', 'Ciclo Orientado', 2026, null, 'en curso', null),  -- T33
  ('f6cddccd-61bb-566b-bee6-2696e606a109', '39257845-3119-5ecc-a7bf-8e49772a41c0', '2fa5ebd4-fba6-5500-a762-298c2bcd373d', 'Ciencia y Tecnologia', 'Ciclo Orientado', 2026, null, 'en curso', null),  -- T34
  ('2db03698-8e6c-5f67-a977-6d155ec73d1c', '39257845-3119-5ecc-a7bf-8e49772a41c0', '2fa5ebd4-fba6-5500-a762-298c2bcd373d', 'Ciencias Sociales y Humanidades', 'Ciclo Orientado', 2026, null, 'en curso', null),  -- T35
  ('7f3a1f9c-b51b-5bd0-8032-d9433f042647', 'a83f8d03-a47d-56ae-b515-7f5813fdc51d', '2fc308ef-3118-5451-95c0-bd0076aa9163', 'Ciencia y Tecnologia', 'Ciclo Superior', 2025, null, 'en curso', 'Adeuda la trayectoria de 4° año (cursada en 2025). Simplificación del mock: no se detalla el desglose por materia de esta trayectoria histórica (no contamos con el catálogo de Materias vigente en ese año); el checklist real debe completarse al cargar la trayectoria en el sistema definitivo.'),  -- T36
  ('6cc18b26-07be-5c93-9dc8-b25593b7fc0e', 'a83f8d03-a47d-56ae-b515-7f5813fdc51d', '2fa5ebd4-fba6-5500-a762-298c2bcd373d', 'Ciencia y Tecnologia', 'Ciclo Orientado', 2026, null, 'en curso', null),  -- T37
  ('a42b1112-6a4c-51a0-a0ff-6aa566269cca', 'a83f8d03-a47d-56ae-b515-7f5813fdc51d', '2fa5ebd4-fba6-5500-a762-298c2bcd373d', 'Ciencias Sociales y Humanidades', 'Ciclo Orientado', 2026, null, 'en curso', null),  -- T38
  ('1bd73c9e-1750-5dd3-9124-ee1083f8227f', '38fa0af5-7b46-5c62-8120-6a0f2134d2a5', '42ff4953-df12-5027-bb4d-b7da884fad30', 'Ciencia y Tecnologia', 'Ciclo Superior', 2024, null, 'en curso', 'Adeuda la trayectoria de 3° año (cursada en 2024). Simplificación del mock: no se detalla el desglose por materia de esta trayectoria histórica (no contamos con el catálogo de Materias vigente en ese año); el checklist real debe completarse al cargar la trayectoria en el sistema definitivo.'),  -- T39
  ('86fce718-57d2-53ef-97dc-aaa48e276fe2', '38fa0af5-7b46-5c62-8120-6a0f2134d2a5', '2fc308ef-3118-5451-95c0-bd0076aa9163', 'Ciencia y Tecnologia', 'Ciclo Superior', 2025, null, 'en curso', 'Adeuda la trayectoria de 4° año (cursada en 2025). Simplificación del mock: no se detalla el desglose por materia de esta trayectoria histórica (no contamos con el catálogo de Materias vigente en ese año); el checklist real debe completarse al cargar la trayectoria en el sistema definitivo.'),  -- T40
  ('2ff862f7-05dd-5734-a5ba-cd18ddf00129', '38fa0af5-7b46-5c62-8120-6a0f2134d2a5', '2fa5ebd4-fba6-5500-a762-298c2bcd373d', 'Ciencia y Tecnologia', 'Ciclo Orientado', 2026, null, 'en curso', null),  -- T41
  ('806ddc82-1c00-5b7f-93b5-1c0282076a87', '38fa0af5-7b46-5c62-8120-6a0f2134d2a5', '2fa5ebd4-fba6-5500-a762-298c2bcd373d', 'Ciencias Sociales y Humanidades', 'Ciclo Orientado', 2026, null, 'en curso', null),  -- T42
  ('38d6cc56-9253-5435-a36c-26b4e9457223', 'd4ad3549-2437-5cc9-a122-8a3552589bfb', '71d9c025-1510-5c43-b004-d6b8b0beea9d', 'Ciencia y Tecnologia', 'Ciclo Basico', 2022, null, 'en curso', 'Adeuda la trayectoria de 1° año (cursada en 2022). Simplificación del mock: no se detalla el desglose por materia de esta trayectoria histórica (no contamos con el catálogo de Materias vigente en ese año); el checklist real debe completarse al cargar la trayectoria en el sistema definitivo.'),  -- T43
  ('92e73f72-9a44-5158-862f-f9397fb68401', 'd4ad3549-2437-5cc9-a122-8a3552589bfb', 'ac8efb2e-9783-58f2-bb31-e6b1eb09171c', 'Ciencia y Tecnologia', 'Ciclo Basico', 2023, null, 'en curso', 'Adeuda la trayectoria de 2° año (cursada en 2023). Simplificación del mock: no se detalla el desglose por materia de esta trayectoria histórica (no contamos con el catálogo de Materias vigente en ese año); el checklist real debe completarse al cargar la trayectoria en el sistema definitivo.'),  -- T44
  ('108704bf-bb44-5aeb-afc0-baac70b798a2', 'd4ad3549-2437-5cc9-a122-8a3552589bfb', '42ff4953-df12-5027-bb4d-b7da884fad30', 'Ciencia y Tecnologia', 'Ciclo Superior', 2024, null, 'en curso', 'Adeuda la trayectoria de 3° año (cursada en 2024). Simplificación del mock: no se detalla el desglose por materia de esta trayectoria histórica (no contamos con el catálogo de Materias vigente en ese año); el checklist real debe completarse al cargar la trayectoria en el sistema definitivo.'),  -- T45
  ('beef72a4-6936-575d-aded-605123bbb555', 'd4ad3549-2437-5cc9-a122-8a3552589bfb', '2fc308ef-3118-5451-95c0-bd0076aa9163', 'Ciencia y Tecnologia', 'Ciclo Superior', 2025, null, 'en curso', 'Adeuda la trayectoria de 4° año (cursada en 2025). Simplificación del mock: no se detalla el desglose por materia de esta trayectoria histórica (no contamos con el catálogo de Materias vigente en ese año); el checklist real debe completarse al cargar la trayectoria en el sistema definitivo.'),  -- T46
  ('9f85143c-9b4f-5e75-bbb2-8de617174831', 'd4ad3549-2437-5cc9-a122-8a3552589bfb', '2fa5ebd4-fba6-5500-a762-298c2bcd373d', 'Ciencia y Tecnologia', 'Ciclo Orientado', 2026, null, 'en curso', null),  -- T47
  ('3f65c0c2-6201-50b5-9ec3-b83197a70403', 'd4ad3549-2437-5cc9-a122-8a3552589bfb', '2fa5ebd4-fba6-5500-a762-298c2bcd373d', 'Ciencias Sociales y Humanidades', 'Ciclo Orientado', 2026, null, 'en curso', null),  -- T48
  ('b2326ec7-19e0-5e7d-b20c-2355d5200c04', 'd4e3975e-028c-5b56-8053-a9489083b93d', '71d9c025-1510-5c43-b004-d6b8b0beea9d', 'Ciencia y Tecnologia', 'Ciclo Basico', 2022, null, 'en curso', 'Adeuda la trayectoria de 1° año (cursada en 2022). Simplificación del mock: no se detalla el desglose por materia de esta trayectoria histórica (no contamos con el catálogo de Materias vigente en ese año); el checklist real debe completarse al cargar la trayectoria en el sistema definitivo.'),  -- T49
  ('33b1966c-5bfd-5eb7-8c5a-377f057a378a', 'd4e3975e-028c-5b56-8053-a9489083b93d', 'ac8efb2e-9783-58f2-bb31-e6b1eb09171c', 'Ciencia y Tecnologia', 'Ciclo Basico', 2023, null, 'en curso', 'Adeuda la trayectoria de 2° año (cursada en 2023). Simplificación del mock: no se detalla el desglose por materia de esta trayectoria histórica (no contamos con el catálogo de Materias vigente en ese año); el checklist real debe completarse al cargar la trayectoria en el sistema definitivo.'),  -- T50
  ('e6641761-a97f-53be-bee9-1ea0060e0eb9', 'd4e3975e-028c-5b56-8053-a9489083b93d', '42ff4953-df12-5027-bb4d-b7da884fad30', 'Ciencia y Tecnologia', 'Ciclo Superior', 2024, null, 'en curso', 'Adeuda la trayectoria de 3° año (cursada en 2024). Simplificación del mock: no se detalla el desglose por materia de esta trayectoria histórica (no contamos con el catálogo de Materias vigente en ese año); el checklist real debe completarse al cargar la trayectoria en el sistema definitivo.'),  -- T51
  ('1fda726a-4be3-56c6-b067-0ad08f2f92d3', 'd4e3975e-028c-5b56-8053-a9489083b93d', '2fc308ef-3118-5451-95c0-bd0076aa9163', 'Ciencia y Tecnologia', 'Ciclo Superior', 2025, null, 'en curso', 'Adeuda la trayectoria de 4° año (cursada en 2025). Simplificación del mock: no se detalla el desglose por materia de esta trayectoria histórica (no contamos con el catálogo de Materias vigente en ese año); el checklist real debe completarse al cargar la trayectoria en el sistema definitivo.'),  -- T52
  ('6f595f04-f8c7-597f-a2af-997639379356', 'd4e3975e-028c-5b56-8053-a9489083b93d', '2fa5ebd4-fba6-5500-a762-298c2bcd373d', 'Ciencia y Tecnologia', 'Ciclo Orientado', 2026, null, 'en curso', null),  -- T53
  ('77bf73bc-38e1-54f1-9ed1-6853ed6cc2e3', 'd4e3975e-028c-5b56-8053-a9489083b93d', '2fa5ebd4-fba6-5500-a762-298c2bcd373d', 'Ciencias Sociales y Humanidades', 'Ciclo Orientado', 2026, null, 'en curso', null),  -- T54
  ('6b18d666-c3a5-5c33-b5c8-3714d4e3756b', '45916471-17e2-509d-b349-5da6e9d2b416', '2fa5ebd4-fba6-5500-a762-298c2bcd373d', 'Ciencia y Tecnologia', 'Ciclo Orientado', 2026, null, 'en curso', null),  -- T55
  ('c16f27af-1c6e-5d2b-8048-008c80449b51', '45916471-17e2-509d-b349-5da6e9d2b416', '2fa5ebd4-fba6-5500-a762-298c2bcd373d', 'Ciencias Sociales y Humanidades', 'Ciclo Orientado', 2026, null, 'en curso', null)  -- T56
;

-- trayectoria_materia (78)
insert into public.trayectoria_materia ("id", "fk_trayectoria", "fk_materia", "primer_cuat_aprobado", "segundo_cuat_aprobado", "aprobada", "fecha_aprobacion_materia", "nota", "fecha_vencimiento_plazo", "contenidos_pendientes", "anotaciones") values
  ('c257ac46-a8e7-5369-ba87-7685b170cf89', 'b1982930-df52-515a-aa34-daecec9808cf', '2ebfc96c-69ed-506b-94d6-e2a4704bb6cb', null, null, false, null, null, null, null, null),  -- TM1
  ('3850f07c-c498-5b5f-964c-a057987ddc43', 'b1982930-df52-515a-aa34-daecec9808cf', 'dd31a0fe-2d10-5d7c-868f-983df23f0878', null, null, false, null, null, null, null, null),  -- TM2
  ('6c209f94-4e1c-52f2-b659-6f5a455bc151', 'eb681dfd-62ce-53ea-a502-05a2137509d0', '2ebfc96c-69ed-506b-94d6-e2a4704bb6cb', null, null, false, null, null, null, null, null),  -- TM3
  ('6e30af44-244d-5a11-8342-fd661b34ad6a', 'eb681dfd-62ce-53ea-a502-05a2137509d0', 'dd31a0fe-2d10-5d7c-868f-983df23f0878', null, null, false, null, null, null, null, null),  -- TM4
  ('d70815d1-b8b3-5be0-9d4d-3113696edef5', 'b0d1470c-9d48-5ea0-b5de-439057a1ad06', '2ebfc96c-69ed-506b-94d6-e2a4704bb6cb', null, null, false, null, null, null, null, null),  -- TM5
  ('6d65976d-9fc1-5aad-94b8-fb9b93126b19', 'b0d1470c-9d48-5ea0-b5de-439057a1ad06', 'dd31a0fe-2d10-5d7c-868f-983df23f0878', null, null, false, null, null, null, null, null),  -- TM6
  ('8b37748b-7e02-5272-b33b-effcd43050e7', '0ca70462-253c-53f9-ad6f-eea5aa8b44c5', '2ebfc96c-69ed-506b-94d6-e2a4704bb6cb', null, null, false, null, null, null, null, null),  -- TM7
  ('781a445c-a8a6-575c-aecd-f3cbb1cfe482', '0ca70462-253c-53f9-ad6f-eea5aa8b44c5', 'dd31a0fe-2d10-5d7c-868f-983df23f0878', null, null, false, null, null, null, null, null),  -- TM8
  ('457fa48a-4e7e-5805-ab15-af9fcc326982', '15ddfcfc-b905-50bc-86b5-3a26ae013d11', '2ebfc96c-69ed-506b-94d6-e2a4704bb6cb', null, null, false, null, null, null, null, null),  -- TM9
  ('f0859b46-0ee1-5097-8440-c0ecc7bd646e', '15ddfcfc-b905-50bc-86b5-3a26ae013d11', 'dd31a0fe-2d10-5d7c-868f-983df23f0878', null, null, false, null, null, null, null, null),  -- TM10
  ('ae002351-d27c-57e3-84b4-6ee90662db95', '99588149-6a15-5bae-96f7-c1e62a5b6f62', '2ebfc96c-69ed-506b-94d6-e2a4704bb6cb', null, null, false, null, null, null, null, null),  -- TM11
  ('992dcf4e-2016-52a8-b5af-b8da7389dea3', '99588149-6a15-5bae-96f7-c1e62a5b6f62', 'dd31a0fe-2d10-5d7c-868f-983df23f0878', null, null, false, null, null, null, null, null),  -- TM12
  ('1c9df219-654f-52c1-becc-5d85333b7681', '2051812c-dc04-52ae-b256-115e3caad07d', '2ebfc96c-69ed-506b-94d6-e2a4704bb6cb', null, null, false, null, null, null, null, null),  -- TM13
  ('af2d2503-a21b-5218-ab5b-9362e8da8934', '2051812c-dc04-52ae-b256-115e3caad07d', 'dd31a0fe-2d10-5d7c-868f-983df23f0878', null, null, false, null, null, null, null, null),  -- TM14
  ('9701e964-8b97-52ac-8051-c67db4fb5e1e', '5887bf70-5344-5ee4-a28c-e69e9078c9d9', '2ebfc96c-69ed-506b-94d6-e2a4704bb6cb', null, null, false, null, null, null, null, null),  -- TM15
  ('2ad90a6a-ab37-5180-991e-3d6b3da5bd2c', '5887bf70-5344-5ee4-a28c-e69e9078c9d9', 'dd31a0fe-2d10-5d7c-868f-983df23f0878', null, null, false, null, null, null, null, null),  -- TM16
  ('4b5f8b24-30b3-53c8-956d-e16715568f03', 'bf9e84e1-4a72-5b18-844b-746f01515d91', '8e8e9b51-90f9-5f01-93b4-86c2730896ac', null, null, false, null, null, null, null, null),  -- TM17
  ('ee3085b2-b6b0-54d0-a055-7ce6ab857c67', '9b4635e9-3bcc-5e3b-96d8-f767df496153', '0fc84782-7ebe-5388-afa2-6725589f7620', null, null, false, null, null, null, null, null),  -- TM18
  ('fef7193e-81d9-5b68-a346-6c0004d482ed', '74ce3369-5bdb-51f8-b07c-a13b77b038a6', '09c83f5f-e025-51f6-baec-2e72d15d8b20', null, null, false, null, null, '2026-03-01', null, null),  -- TM19
  ('031baf98-fd12-5c24-a799-14d648a312f1', '74ce3369-5bdb-51f8-b07c-a13b77b038a6', 'b4113709-fa8b-5d32-8c7b-da9a35bd0cd7', null, null, false, null, null, '2026-03-01', null, null),  -- TM20
  ('3a10be08-1f50-55e1-94b1-4c5293568765', '7f86e43d-5376-588a-b282-96ef8ab6b457', '4659f5ac-f4e5-5ddc-aab8-83a06b6843b2', null, null, false, null, null, null, null, null),  -- TM21
  ('8e037ab4-c0dd-51a4-8871-590d5ac2da3c', '7f86e43d-5376-588a-b282-96ef8ab6b457', '30ec81fc-5048-5afa-9524-20c024aa7d5b', null, null, false, null, null, null, null, null),  -- TM22
  ('d2294abc-3d83-598f-a04d-5498fcff51bd', '7f86e43d-5376-588a-b282-96ef8ab6b457', 'c39aa6d9-0b12-5836-a058-d1f63fa13895', null, null, false, null, null, null, null, null),  -- TM23
  ('de7079d1-caf0-5a25-adc0-8b730d678653', 'a0a548d9-c241-54c9-8991-5b00f86a5776', '09c83f5f-e025-51f6-baec-2e72d15d8b20', null, null, false, null, null, '2026-03-01', null, 'Había aprobado ambos cuatrimestres; se resetea por vencimiento de plazo sin aprobar Biología.'),  -- TM24
  ('3e35c8ec-712b-5137-b3e6-bb6d5fe72d75', 'a0a548d9-c241-54c9-8991-5b00f86a5776', 'b4113709-fa8b-5d32-8c7b-da9a35bd0cd7', '2025-06-10', null, false, null, null, '2026-03-01', null, null),  -- TM25
  ('22b7218a-8cb0-5aee-9004-25e09ac75d43', '95791230-6b54-5a88-813b-bcbb9690dc97', '4659f5ac-f4e5-5ddc-aab8-83a06b6843b2', null, null, false, null, null, null, null, null),  -- TM26
  ('d4a61df3-6e22-50ce-a3d8-81fac86a6982', '95791230-6b54-5a88-813b-bcbb9690dc97', '30ec81fc-5048-5afa-9524-20c024aa7d5b', null, null, false, null, null, null, null, null),  -- TM27
  ('8259e9ba-599d-533d-83ca-ab6a3d65edbe', '95791230-6b54-5a88-813b-bcbb9690dc97', 'c39aa6d9-0b12-5836-a058-d1f63fa13895', null, null, false, null, null, null, null, null),  -- TM28
  ('3a1b1abb-a87a-5b60-a2ee-64d682323860', 'c97f4610-bbfe-501c-8358-d5a857cdb430', '4659f5ac-f4e5-5ddc-aab8-83a06b6843b2', null, null, false, null, null, null, null, null),  -- TM29
  ('4dfdcd7e-42ed-56c0-be2d-17fcb99f6895', 'c97f4610-bbfe-501c-8358-d5a857cdb430', '30ec81fc-5048-5afa-9524-20c024aa7d5b', null, null, false, null, null, null, null, null),  -- TM30
  ('da31d90b-411a-545b-8a74-98de0c99156b', 'c97f4610-bbfe-501c-8358-d5a857cdb430', 'c39aa6d9-0b12-5836-a058-d1f63fa13895', null, null, false, null, null, null, null, null),  -- TM31
  ('2864eac3-1f90-50e1-b59b-b37218d2ac64', 'e783453c-50bf-53b8-8130-d3699529dc74', '09c83f5f-e025-51f6-baec-2e72d15d8b20', null, null, false, null, null, '2026-03-01', null, 'Había aprobado ambos cuatrimestres; se resetea por vencimiento de plazo sin aprobar Biología.'),  -- TM32
  ('eb799d50-1afc-5e28-ad06-5ebe9037f940', 'e783453c-50bf-53b8-8130-d3699529dc74', 'b4113709-fa8b-5d32-8c7b-da9a35bd0cd7', null, null, false, null, null, '2026-03-01', null, null),  -- TM33
  ('f060f8bf-263b-522a-b55d-c73192d6298d', '23ee3d98-5f51-5099-843c-01018b820090', '4659f5ac-f4e5-5ddc-aab8-83a06b6843b2', null, null, false, null, null, null, null, null),  -- TM34
  ('94c39386-56a0-57fb-ab62-1ccf55caa461', '23ee3d98-5f51-5099-843c-01018b820090', '30ec81fc-5048-5afa-9524-20c024aa7d5b', null, null, false, null, null, null, null, null),  -- TM35
  ('5ed2332e-2d04-507b-a992-64d979139de6', '23ee3d98-5f51-5099-843c-01018b820090', 'c39aa6d9-0b12-5836-a058-d1f63fa13895', null, null, false, null, null, null, null, null),  -- TM36
  ('7353b552-5bfe-5040-aa81-c2df1aaf454b', '1f9bbdc3-7dfd-511f-816c-a0181d5248f5', '09c83f5f-e025-51f6-baec-2e72d15d8b20', null, null, false, null, null, '2026-03-01', null, null),  -- TM37
  ('275e1c8d-e61e-5463-ab83-461dd861dc77', '1f9bbdc3-7dfd-511f-816c-a0181d5248f5', 'b4113709-fa8b-5d32-8c7b-da9a35bd0cd7', null, null, false, null, null, '2026-03-01', null, null),  -- TM38
  ('ada88eb0-36a6-5f7f-a301-5a992d75725a', 'f758e781-3388-5ef8-b3cb-830caf6fc486', '4659f5ac-f4e5-5ddc-aab8-83a06b6843b2', null, null, false, null, null, null, null, null),  -- TM39
  ('24b22033-3290-575b-9fba-3ac6b6607050', 'f758e781-3388-5ef8-b3cb-830caf6fc486', '30ec81fc-5048-5afa-9524-20c024aa7d5b', null, null, false, null, null, null, null, null),  -- TM40
  ('322389b5-6073-5d00-96a4-7ebbeaabad05', 'f758e781-3388-5ef8-b3cb-830caf6fc486', 'c39aa6d9-0b12-5836-a058-d1f63fa13895', null, null, false, null, null, null, null, null),  -- TM41
  ('77000732-d8c4-5819-82b2-3815cae04dff', '3b5503ce-0434-5040-8209-e4a494950ff4', '09c83f5f-e025-51f6-baec-2e72d15d8b20', null, null, false, null, null, '2026-03-01', null, 'Había aprobado ambos cuatrimestres; se resetea por vencimiento de plazo sin aprobar Biología.'),  -- TM42
  ('2bfb4173-5ec9-5509-b1dd-2d750250a78f', '3b5503ce-0434-5040-8209-e4a494950ff4', 'b4113709-fa8b-5d32-8c7b-da9a35bd0cd7', null, null, false, null, null, '2026-03-01', null, null),  -- TM43
  ('92e2010e-f48a-5f8e-9ba7-3dee85361ba1', 'fefaf28b-bbc0-55ee-bfac-7e31fa428a64', '4659f5ac-f4e5-5ddc-aab8-83a06b6843b2', null, null, false, null, null, null, null, null),  -- TM44
  ('4c460b0d-1c2d-5670-880c-b36fcca23798', 'fefaf28b-bbc0-55ee-bfac-7e31fa428a64', '30ec81fc-5048-5afa-9524-20c024aa7d5b', null, null, false, null, null, null, null, null),  -- TM45
  ('a5ec6f34-10fd-5e4a-922d-796c0ff87bfb', 'fefaf28b-bbc0-55ee-bfac-7e31fa428a64', 'c39aa6d9-0b12-5836-a058-d1f63fa13895', null, null, false, null, null, null, null, null),  -- TM46
  ('6fdd21a4-0eba-5b93-9e67-6d7197f28d07', '50dfcc0e-60c3-57dc-b3da-ae02ff22194f', '4659f5ac-f4e5-5ddc-aab8-83a06b6843b2', null, null, false, null, null, null, null, null),  -- TM47
  ('7e63f035-5aed-555f-aff9-5865a9ec2287', '50dfcc0e-60c3-57dc-b3da-ae02ff22194f', '30ec81fc-5048-5afa-9524-20c024aa7d5b', null, null, false, null, null, null, null, null),  -- TM48
  ('2b442d70-7da8-5d56-9bad-33f688d3bca4', '50dfcc0e-60c3-57dc-b3da-ae02ff22194f', 'c39aa6d9-0b12-5836-a058-d1f63fa13895', null, null, false, null, null, null, null, null),  -- TM49
  ('acd146e4-788d-5373-8721-6fa416d24510', 'f2ff7dbb-5c31-566e-b7e1-62e4ecba59b0', '09c83f5f-e025-51f6-baec-2e72d15d8b20', null, null, false, null, null, '2026-03-01', null, null),  -- TM50
  ('2a4ad852-17e4-5f5d-b81b-6b060503af7d', 'f2ff7dbb-5c31-566e-b7e1-62e4ecba59b0', 'b4113709-fa8b-5d32-8c7b-da9a35bd0cd7', null, null, false, null, null, '2026-03-01', null, null),  -- TM51
  ('fbf47ab5-cf98-5e7e-8b3b-d402554830e5', 'a476fb43-c9e9-56dd-91a1-7bc22660058b', '4659f5ac-f4e5-5ddc-aab8-83a06b6843b2', null, null, false, null, null, null, null, null),  -- TM52
  ('49d91127-9ad2-558f-bada-8c2686e7ea86', 'a476fb43-c9e9-56dd-91a1-7bc22660058b', '30ec81fc-5048-5afa-9524-20c024aa7d5b', null, null, false, null, null, null, null, null),  -- TM53
  ('0e72acce-44cf-56aa-b61d-66f7e3b779a6', 'a476fb43-c9e9-56dd-91a1-7bc22660058b', 'c39aa6d9-0b12-5836-a058-d1f63fa13895', null, null, false, null, null, null, null, null),  -- TM54
  ('74e74445-251a-5489-9e96-afd185902329', '33b90d3d-6049-55fd-afaa-30dbc76f3b44', 'bf729cf8-ae67-50d6-bf5c-66777517bac0', null, null, false, null, null, null, null, null),  -- TM55
  ('02e85e8c-4af3-568c-97b1-f33841f67448', '11c78e1b-e2f6-5955-ab01-f5d4bff9267e', '7860df5f-aca2-5806-8e60-84fff8a16c42', null, null, false, null, null, null, null, null),  -- TM56
  ('88b36b21-c083-5274-97a3-51c4f1e361a8', '11c78e1b-e2f6-5955-ab01-f5d4bff9267e', '9c3b01cf-2e20-5952-a39a-ee6df95d55b0', null, null, false, null, null, null, null, null),  -- TM57
  ('4cac6709-8911-5dd9-87ef-0aa9b8a879b7', '5d505259-2426-5721-84e3-93c7c6e6f902', 'bf729cf8-ae67-50d6-bf5c-66777517bac0', null, null, false, null, null, null, null, null),  -- TM58
  ('2e4bb7de-0669-5cc9-84c1-3682874e093c', 'c8642e61-158f-5cb8-92f1-3d1a387c6289', '7860df5f-aca2-5806-8e60-84fff8a16c42', null, null, false, null, null, null, null, null),  -- TM59
  ('5d3628da-876b-5707-8907-d1a09db46797', 'c8642e61-158f-5cb8-92f1-3d1a387c6289', '9c3b01cf-2e20-5952-a39a-ee6df95d55b0', null, null, false, null, null, null, null, null),  -- TM60
  ('eaadfbd2-c07b-5504-b4c9-c458079995b5', 'f6cddccd-61bb-566b-bee6-2696e606a109', 'bf729cf8-ae67-50d6-bf5c-66777517bac0', null, null, false, null, null, null, null, null),  -- TM61
  ('14d36783-2024-5f73-8688-2f650e8db302', '2db03698-8e6c-5f67-a977-6d155ec73d1c', '7860df5f-aca2-5806-8e60-84fff8a16c42', null, null, false, null, null, null, null, null),  -- TM62
  ('a70de624-5117-5c97-ad87-d2937548ed34', '2db03698-8e6c-5f67-a977-6d155ec73d1c', '9c3b01cf-2e20-5952-a39a-ee6df95d55b0', null, null, false, null, null, null, null, null),  -- TM63
  ('5452978c-0f78-51c8-b292-12b72817f948', '6cc18b26-07be-5c93-9dc8-b25593b7fc0e', 'bf729cf8-ae67-50d6-bf5c-66777517bac0', null, null, false, null, null, null, null, null),  -- TM64
  ('3291a0d5-6190-5dda-918c-9e75e1d2d056', 'a42b1112-6a4c-51a0-a0ff-6aa566269cca', '7860df5f-aca2-5806-8e60-84fff8a16c42', null, null, false, null, null, null, null, null),  -- TM65
  ('f7d6209a-f597-5e84-9f10-cfbbe3cb2db6', 'a42b1112-6a4c-51a0-a0ff-6aa566269cca', '9c3b01cf-2e20-5952-a39a-ee6df95d55b0', null, null, false, null, null, null, null, null),  -- TM66
  ('51b3f105-aaf4-5540-a192-c99d4c0d628f', '2ff862f7-05dd-5734-a5ba-cd18ddf00129', 'bf729cf8-ae67-50d6-bf5c-66777517bac0', null, null, false, null, null, null, null, null),  -- TM67
  ('4bbe4ac8-bf10-5a25-9a82-bf2c403d1d6e', '806ddc82-1c00-5b7f-93b5-1c0282076a87', '7860df5f-aca2-5806-8e60-84fff8a16c42', null, null, false, null, null, null, null, null),  -- TM68
  ('421d2dc1-d51d-5b22-a956-d46ff12c0f2f', '806ddc82-1c00-5b7f-93b5-1c0282076a87', '9c3b01cf-2e20-5952-a39a-ee6df95d55b0', null, null, false, null, null, null, null, null),  -- TM69
  ('c3ac21d6-ccd7-5f90-9952-902046ba2081', '9f85143c-9b4f-5e75-bbb2-8de617174831', 'bf729cf8-ae67-50d6-bf5c-66777517bac0', null, null, false, null, null, null, null, null),  -- TM70
  ('0a8baab9-fa33-5978-8534-eb85c5650c22', '3f65c0c2-6201-50b5-9ec3-b83197a70403', '7860df5f-aca2-5806-8e60-84fff8a16c42', null, null, false, null, null, null, null, null),  -- TM71
  ('e5a9ccf8-5431-5424-a9b8-dc7039213914', '3f65c0c2-6201-50b5-9ec3-b83197a70403', '9c3b01cf-2e20-5952-a39a-ee6df95d55b0', null, null, false, null, null, null, null, null),  -- TM72
  ('36ae074e-cb1e-56a0-82af-2f52fab93416', '6f595f04-f8c7-597f-a2af-997639379356', 'bf729cf8-ae67-50d6-bf5c-66777517bac0', null, null, false, null, null, null, null, null),  -- TM73
  ('477af083-2a62-51b5-880c-f285c53dd456', '77bf73bc-38e1-54f1-9ed1-6853ed6cc2e3', '7860df5f-aca2-5806-8e60-84fff8a16c42', null, null, false, null, null, null, null, null),  -- TM74
  ('2a9fa4a5-6d70-588a-8003-e0aba127ecb3', '77bf73bc-38e1-54f1-9ed1-6853ed6cc2e3', '9c3b01cf-2e20-5952-a39a-ee6df95d55b0', null, null, false, null, null, null, null, null),  -- TM75
  ('14c4f0bd-7ea1-556c-8e2f-acffa01a721b', '6b18d666-c3a5-5c33-b5c8-3714d4e3756b', 'bf729cf8-ae67-50d6-bf5c-66777517bac0', null, null, false, null, null, null, null, null),  -- TM76
  ('3a71f90e-adb2-5e42-80e5-9aa34a604337', 'c16f27af-1c6e-5d2b-8048-008c80449b51', '7860df5f-aca2-5806-8e60-84fff8a16c42', null, null, false, null, null, null, null, null),  -- TM77
  ('1672809e-1017-5a0b-ad54-2d1e0887ba0d', 'c16f27af-1c6e-5d2b-8048-008c80449b51', '9c3b01cf-2e20-5952-a39a-ee6df95d55b0', null, null, false, null, null, null, null, null)  -- TM78
;

-- clases_dictadas (36)
insert into public.clases_dictadas ("id", "fk_curso", "fk_materia", "fecha", "fk_docente_responsable", "hora_primer_presente", "hubo_clase", "cerrada", "observaciones_generales") values
  ('bc7e8cfa-9f1f-5d56-bde9-1ff8ba777a2a', 'd5383f86-c80e-52a4-936c-12eb3d1f338a', '2ebfc96c-69ed-506b-94d6-e2a4704bb6cb', '2026-03-10', 'e438168c-e8a2-5556-a9dc-4463b2e1e824', '13:00:00', true, true, null),  -- CD1
  ('7b944fb8-b7b0-578d-bbe3-6e11de183ea2', 'd5383f86-c80e-52a4-936c-12eb3d1f338a', '2ebfc96c-69ed-506b-94d6-e2a4704bb6cb', '2026-04-14', 'e438168c-e8a2-5556-a9dc-4463b2e1e824', '13:00:00', true, true, null),  -- CD2
  ('b133dad5-5e66-530b-81d8-ecf0d7da19ec', 'd5383f86-c80e-52a4-936c-12eb3d1f338a', '2ebfc96c-69ed-506b-94d6-e2a4704bb6cb', '2026-08-11', 'e438168c-e8a2-5556-a9dc-4463b2e1e824', '13:00:00', true, true, null),  -- CD3
  ('89b0e719-fc3c-5211-840d-f7eac9f2afcb', 'd5383f86-c80e-52a4-936c-12eb3d1f338a', '2ebfc96c-69ed-506b-94d6-e2a4704bb6cb', '2026-09-08', 'e438168c-e8a2-5556-a9dc-4463b2e1e824', '13:00:00', true, true, null),  -- CD4
  ('8eed05af-9c69-568d-811b-7b1fd157be2a', 'd5383f86-c80e-52a4-936c-12eb3d1f338a', 'dd31a0fe-2d10-5d7c-868f-983df23f0878', '2026-03-12', 'e8c6645d-c884-587b-8ea5-bb8f53a0239f', '13:00:00', true, true, null),  -- CD5
  ('9ed3e41f-4c36-56fb-b5bc-c8a0888c56ad', 'd5383f86-c80e-52a4-936c-12eb3d1f338a', 'dd31a0fe-2d10-5d7c-868f-983df23f0878', '2026-04-16', '2da92f9e-3fcc-569f-9e19-32adbe25bd53', null, false, true, 'Sin clase: paro docente.'),  -- CD6
  ('1f8a2de0-33ff-5a22-81fb-7e0e5e4aff16', 'd5383f86-c80e-52a4-936c-12eb3d1f338a', 'dd31a0fe-2d10-5d7c-868f-983df23f0878', '2026-08-13', 'e438168c-e8a2-5556-a9dc-4463b2e1e824', '13:00:00', true, true, null),  -- CD7
  ('908e0284-e63f-56d1-aaca-44b8bc26fe65', 'd5383f86-c80e-52a4-936c-12eb3d1f338a', 'dd31a0fe-2d10-5d7c-868f-983df23f0878', '2026-09-10', 'e8c6645d-c884-587b-8ea5-bb8f53a0239f', '13:00:00', true, true, null),  -- CD8
  ('04dec449-9a0d-521b-8f4c-e4fc9f473097', 'd5383f86-c80e-52a4-936c-12eb3d1f338a', '8e8e9b51-90f9-5f01-93b4-86c2730896ac', '2026-03-11', 'f3dd4e9e-5091-555b-a11f-799abba009c7', '13:00:00', true, true, null),  -- CD9
  ('984073c6-1d74-55c1-8684-56bf6eae1839', 'd5383f86-c80e-52a4-936c-12eb3d1f338a', '8e8e9b51-90f9-5f01-93b4-86c2730896ac', '2026-05-06', 'f3dd4e9e-5091-555b-a11f-799abba009c7', '13:00:00', true, true, null),  -- CD10
  ('faf898ca-3387-5a28-a6e1-fd5cb336bd77', 'd5383f86-c80e-52a4-936c-12eb3d1f338a', '8e8e9b51-90f9-5f01-93b4-86c2730896ac', '2026-08-19', 'f3dd4e9e-5091-555b-a11f-799abba009c7', '13:00:00', true, true, null),  -- CD11
  ('feea4952-6457-56c0-95c7-a0c07be5fd2f', 'd5383f86-c80e-52a4-936c-12eb3d1f338a', '0fc84782-7ebe-5388-afa2-6725589f7620', '2026-03-13', '9536e09d-01f5-54ee-b11a-63b6194b6b22', '13:00:00', true, true, null),  -- CD12
  ('df236671-38cc-5f0b-bd50-b230bfa43852', 'd5383f86-c80e-52a4-936c-12eb3d1f338a', '0fc84782-7ebe-5388-afa2-6725589f7620', '2026-05-08', '9536e09d-01f5-54ee-b11a-63b6194b6b22', '13:00:00', true, true, null),  -- CD13
  ('8ada86d4-9640-5244-b80d-057e7eff009e', 'd5383f86-c80e-52a4-936c-12eb3d1f338a', '0fc84782-7ebe-5388-afa2-6725589f7620', '2026-08-21', '9536e09d-01f5-54ee-b11a-63b6194b6b22', '13:00:00', true, true, null),  -- CD14
  ('3d54f523-f31f-5b23-8dec-49d97d3e26d7', 'fdf71589-51de-5758-87bc-b5e33d24ddb1', '4659f5ac-f4e5-5ddc-aab8-83a06b6843b2', '2026-03-16', '1d95c03c-ee61-50dd-95e2-3873e4e9da0a', '13:00:00', true, true, null),  -- CD15
  ('1e6a271c-5fba-5fe6-9f24-085d5be9901d', 'fdf71589-51de-5758-87bc-b5e33d24ddb1', '4659f5ac-f4e5-5ddc-aab8-83a06b6843b2', '2026-04-20', '1d95c03c-ee61-50dd-95e2-3873e4e9da0a', '13:00:00', true, true, null),  -- CD16
  ('4b8dfd11-0c87-5e56-8366-248b55b968e2', 'fdf71589-51de-5758-87bc-b5e33d24ddb1', '4659f5ac-f4e5-5ddc-aab8-83a06b6843b2', '2026-08-17', '1d95c03c-ee61-50dd-95e2-3873e4e9da0a', '13:00:00', true, true, null),  -- CD17
  ('3a2487fc-4cdb-5df9-9a10-854098c1435e', 'fdf71589-51de-5758-87bc-b5e33d24ddb1', '4659f5ac-f4e5-5ddc-aab8-83a06b6843b2', '2026-09-14', '1d95c03c-ee61-50dd-95e2-3873e4e9da0a', '13:00:00', true, true, null),  -- CD18
  ('843bf05f-648d-5a54-9895-cb51bac072fb', 'fdf71589-51de-5758-87bc-b5e33d24ddb1', '30ec81fc-5048-5afa-9524-20c024aa7d5b', '2026-03-17', '2da92f9e-3fcc-569f-9e19-32adbe25bd53', '13:00:00', true, true, null),  -- CD19
  ('88b30fb5-4490-55d4-ad62-bfaa6161161a', 'fdf71589-51de-5758-87bc-b5e33d24ddb1', '30ec81fc-5048-5afa-9524-20c024aa7d5b', '2026-04-21', '2da92f9e-3fcc-569f-9e19-32adbe25bd53', '13:00:00', true, true, null),  -- CD20
  ('ae6b81df-9c17-5648-b63a-516617bb6222', 'fdf71589-51de-5758-87bc-b5e33d24ddb1', '30ec81fc-5048-5afa-9524-20c024aa7d5b', '2026-08-18', '2da92f9e-3fcc-569f-9e19-32adbe25bd53', '13:00:00', true, true, null),  -- CD21
  ('91978db2-fbfe-544e-bd90-efaa852c5efa', 'fdf71589-51de-5758-87bc-b5e33d24ddb1', '30ec81fc-5048-5afa-9524-20c024aa7d5b', '2026-09-15', '2da92f9e-3fcc-569f-9e19-32adbe25bd53', '13:00:00', true, true, null),  -- CD22
  ('3199a7f2-6371-56f8-9bc1-4d2da998180b', 'fdf71589-51de-5758-87bc-b5e33d24ddb1', 'c39aa6d9-0b12-5836-a058-d1f63fa13895', '2026-03-18', 'e438168c-e8a2-5556-a9dc-4463b2e1e824', '13:00:00', true, true, null),  -- CD23
  ('fac40539-ca85-5295-82ce-9d80143a4fd8', 'fdf71589-51de-5758-87bc-b5e33d24ddb1', 'c39aa6d9-0b12-5836-a058-d1f63fa13895', '2026-04-22', '2da92f9e-3fcc-569f-9e19-32adbe25bd53', '13:00:00', true, true, null),  -- CD24
  ('f53515cb-755a-5ddf-a9b8-e020f34adebf', 'fdf71589-51de-5758-87bc-b5e33d24ddb1', 'c39aa6d9-0b12-5836-a058-d1f63fa13895', '2026-08-19', '1d95c03c-ee61-50dd-95e2-3873e4e9da0a', '13:00:00', true, true, null),  -- CD25
  ('ba4eeb57-f25c-5d66-bdc6-9a18000dd8e0', 'fdf71589-51de-5758-87bc-b5e33d24ddb1', 'c39aa6d9-0b12-5836-a058-d1f63fa13895', '2026-09-16', 'e438168c-e8a2-5556-a9dc-4463b2e1e824', '13:00:00', true, true, null),  -- CD26
  ('d403b808-7c8e-5acf-9f1a-6d837b426e2d', '2fa5ebd4-fba6-5500-a762-298c2bcd373d', 'bf729cf8-ae67-50d6-bf5c-66777517bac0', '2026-03-19', 'e438168c-e8a2-5556-a9dc-4463b2e1e824', '13:00:00', true, true, null),  -- CD27
  ('a78d6231-7a62-50aa-8d1e-e38abc31d011', '2fa5ebd4-fba6-5500-a762-298c2bcd373d', 'bf729cf8-ae67-50d6-bf5c-66777517bac0', '2026-04-23', '1d95c03c-ee61-50dd-95e2-3873e4e9da0a', '13:00:00', true, true, null),  -- CD28
  ('b48e8b8a-4819-5691-99b1-d8a98266a45e', '2fa5ebd4-fba6-5500-a762-298c2bcd373d', 'bf729cf8-ae67-50d6-bf5c-66777517bac0', '2026-08-20', '516ceb77-3033-50ce-b0d5-c3f9a9ed41a3', '13:00:00', true, true, null),  -- CD29
  ('ab05283e-07c7-5f79-b2b0-b73a0a3dbfaf', '2fa5ebd4-fba6-5500-a762-298c2bcd373d', 'bf729cf8-ae67-50d6-bf5c-66777517bac0', '2026-09-17', 'e438168c-e8a2-5556-a9dc-4463b2e1e824', '13:00:00', true, true, null),  -- CD30
  ('848adc24-541f-54e3-9f21-b3862a8f3bf1', '2fa5ebd4-fba6-5500-a762-298c2bcd373d', '7860df5f-aca2-5806-8e60-84fff8a16c42', '2026-03-20', 'f3563d07-1a0d-5c97-9727-7790e7495577', '13:00:00', true, true, null),  -- CD31
  ('a57c5df1-f911-511f-baff-cec947f7994b', '2fa5ebd4-fba6-5500-a762-298c2bcd373d', '7860df5f-aca2-5806-8e60-84fff8a16c42', '2026-05-11', '495026ef-0b34-50d1-973f-f6553ad22801', '13:00:00', true, true, null),  -- CD32
  ('15962f42-4200-553d-b33c-e53c10d00325', '2fa5ebd4-fba6-5500-a762-298c2bcd373d', '7860df5f-aca2-5806-8e60-84fff8a16c42', '2026-08-24', 'f3563d07-1a0d-5c97-9727-7790e7495577', '13:00:00', true, true, null),  -- CD33
  ('ef511c78-ae56-5a68-b827-285ad9a81671', '2fa5ebd4-fba6-5500-a762-298c2bcd373d', '9c3b01cf-2e20-5952-a39a-ee6df95d55b0', '2026-03-23', 'f3563d07-1a0d-5c97-9727-7790e7495577', '13:00:00', true, true, null),  -- CD34
  ('231efa3a-ac6b-5b94-99e7-0ec1a781a35a', '2fa5ebd4-fba6-5500-a762-298c2bcd373d', '9c3b01cf-2e20-5952-a39a-ee6df95d55b0', '2026-05-13', 'f3563d07-1a0d-5c97-9727-7790e7495577', '13:00:00', true, true, null),  -- CD35
  ('2927ffb9-3fb1-5805-8409-91c4fbf97e19', '2fa5ebd4-fba6-5500-a762-298c2bcd373d', '9c3b01cf-2e20-5952-a39a-ee6df95d55b0', '2026-08-26', 'f3563d07-1a0d-5c97-9727-7790e7495577', '13:00:00', true, true, null)  -- CD36
;

-- desempeno_diario_por_materia (268)
insert into public.desempeno_diario_por_materia ("id", "fk_clase_dictada", "fk_alumno", "fk_trayectoria", "fk_actividades", "hora_asistencia", "presente", "tarde", "anotaciones_docente", "anotaciones_alumno", "retirada_anticipada", "trabaja", "participa_oralmente", "situacion_problematica") values
  ('0dc701d0-969d-580a-8fb0-4581582cda27', 'bc7e8cfa-9f1f-5d56-bde9-1ff8ba777a2a', '01269d39-751a-5ece-8def-637bb7c61396', 'b1982930-df52-515a-aa34-daecec9808cf', 'f3b6b731-1403-59c2-a41d-6508111b52b3', null, false, false, null, null, null, false, false, null),  -- D1
  ('66ada4b9-5ec8-5695-a098-6a7802bdb6b6', 'bc7e8cfa-9f1f-5d56-bde9-1ff8ba777a2a', '0d952944-78ee-5108-b249-93c72fc8bb5b', 'eb681dfd-62ce-53ea-a502-05a2137509d0', 'f3b6b731-1403-59c2-a41d-6508111b52b3', '13:00:00', true, false, null, null, null, true, false, null),  -- D2
  ('063a7caf-a174-5544-96e1-de18d375557f', 'bc7e8cfa-9f1f-5d56-bde9-1ff8ba777a2a', 'efe67347-a336-5d98-a6e6-418e5d45d10f', 'b0d1470c-9d48-5ea0-b5de-439057a1ad06', 'f3b6b731-1403-59c2-a41d-6508111b52b3', '13:00:00', true, false, null, null, null, false, true, null),  -- D3
  ('0b5f3cba-bb46-5a9e-a44d-ce6c61fc334b', 'bc7e8cfa-9f1f-5d56-bde9-1ff8ba777a2a', '2087a481-dd22-5fbc-95aa-9d33a0efdc4c', '0ca70462-253c-53f9-ad6f-eea5aa8b44c5', 'f3b6b731-1403-59c2-a41d-6508111b52b3', '13:00:00', true, false, null, null, null, true, true, null),  -- D4
  ('02496610-3bf6-5f4b-8a26-f919299bce5f', 'bc7e8cfa-9f1f-5d56-bde9-1ff8ba777a2a', '8a54ae72-b834-5ed9-84af-114702e330e4', '15ddfcfc-b905-50bc-86b5-3a26ae013d11', 'f3b6b731-1403-59c2-a41d-6508111b52b3', '13:00:00', true, false, null, null, null, true, true, null),  -- D5
  ('3ff61fd4-b5bf-571b-b61d-07e376dbabaa', 'bc7e8cfa-9f1f-5d56-bde9-1ff8ba777a2a', 'd3571980-fe8a-5b74-ae36-62e3a3a37b5e', '99588149-6a15-5bae-96f7-c1e62a5b6f62', 'f3b6b731-1403-59c2-a41d-6508111b52b3', '13:00:00', true, false, null, null, null, true, true, null),  -- D6
  ('e82c10ba-1957-58cf-bd6e-5a471d68508e', 'bc7e8cfa-9f1f-5d56-bde9-1ff8ba777a2a', '9657455a-09dd-5252-9950-e27c0b589e42', '2051812c-dc04-52ae-b256-115e3caad07d', 'f3b6b731-1403-59c2-a41d-6508111b52b3', '13:00:00', true, false, null, null, null, false, true, null),  -- D7
  ('c05332d9-5d7d-548a-8071-55b730d1fcec', 'bc7e8cfa-9f1f-5d56-bde9-1ff8ba777a2a', 'aaadc7cc-d05b-5347-a7ec-691d34686658', '5887bf70-5344-5ee4-a28c-e69e9078c9d9', 'f3b6b731-1403-59c2-a41d-6508111b52b3', '13:00:00', true, false, null, null, null, true, true, null),  -- D8
  ('9585c5d4-c046-5967-8954-36aa9f5d5f51', '7b944fb8-b7b0-578d-bbe3-6e11de183ea2', '01269d39-751a-5ece-8def-637bb7c61396', 'b1982930-df52-515a-aa34-daecec9808cf', 'f3b6b731-1403-59c2-a41d-6508111b52b3', null, false, false, null, null, null, false, false, null),  -- D9
  ('f46c6e85-859b-5109-99b0-9c694688f120', '7b944fb8-b7b0-578d-bbe3-6e11de183ea2', '0d952944-78ee-5108-b249-93c72fc8bb5b', 'eb681dfd-62ce-53ea-a502-05a2137509d0', 'f3b6b731-1403-59c2-a41d-6508111b52b3', '13:00:00', true, false, null, null, null, true, true, null),  -- D10
  ('4a456666-c7fc-535d-bf74-70cdc6bd6ae7', '7b944fb8-b7b0-578d-bbe3-6e11de183ea2', 'efe67347-a336-5d98-a6e6-418e5d45d10f', 'b0d1470c-9d48-5ea0-b5de-439057a1ad06', 'f3b6b731-1403-59c2-a41d-6508111b52b3', '13:00:00', true, false, null, null, null, true, false, null),  -- D11
  ('09c89acc-d4a0-5e75-b0f2-dd6f84d7ea0a', '7b944fb8-b7b0-578d-bbe3-6e11de183ea2', '2087a481-dd22-5fbc-95aa-9d33a0efdc4c', '0ca70462-253c-53f9-ad6f-eea5aa8b44c5', 'f3b6b731-1403-59c2-a41d-6508111b52b3', '13:00:00', true, false, null, null, null, true, false, null),  -- D12
  ('e036f7e5-7e8c-56cd-bde3-070a03ee308d', '7b944fb8-b7b0-578d-bbe3-6e11de183ea2', '8a54ae72-b834-5ed9-84af-114702e330e4', '15ddfcfc-b905-50bc-86b5-3a26ae013d11', 'f3b6b731-1403-59c2-a41d-6508111b52b3', '13:00:00', true, false, null, null, null, true, false, null),  -- D13
  ('af6037e3-0731-5b6b-a1bc-96a231f1f612', '7b944fb8-b7b0-578d-bbe3-6e11de183ea2', 'd3571980-fe8a-5b74-ae36-62e3a3a37b5e', '99588149-6a15-5bae-96f7-c1e62a5b6f62', 'f3b6b731-1403-59c2-a41d-6508111b52b3', '13:00:00', true, false, null, null, null, false, false, null),  -- D14
  ('11933574-b2eb-56c7-b14d-a93c25c95a55', '7b944fb8-b7b0-578d-bbe3-6e11de183ea2', '9657455a-09dd-5252-9950-e27c0b589e42', '2051812c-dc04-52ae-b256-115e3caad07d', 'f3b6b731-1403-59c2-a41d-6508111b52b3', '13:00:00', true, false, null, null, null, true, true, null),  -- D15
  ('31ce8409-4b80-5a6b-8654-e1ddf5586c57', '7b944fb8-b7b0-578d-bbe3-6e11de183ea2', 'aaadc7cc-d05b-5347-a7ec-691d34686658', '5887bf70-5344-5ee4-a28c-e69e9078c9d9', 'f3b6b731-1403-59c2-a41d-6508111b52b3', '13:00:00', true, false, null, null, null, true, true, 'Discusión con un compañero durante la clase; se conversó con preceptoría.'),  -- D16
  ('f0da7df9-efd5-5ed5-aa24-4601cb841864', 'b133dad5-5e66-530b-81d8-ecf0d7da19ec', '01269d39-751a-5ece-8def-637bb7c61396', 'b1982930-df52-515a-aa34-daecec9808cf', 'f3b6b731-1403-59c2-a41d-6508111b52b3', null, false, false, null, null, null, false, false, null),  -- D17
  ('08eeb698-13f7-5e07-afe4-0bb2611b52cf', 'b133dad5-5e66-530b-81d8-ecf0d7da19ec', '0d952944-78ee-5108-b249-93c72fc8bb5b', 'eb681dfd-62ce-53ea-a502-05a2137509d0', 'f3b6b731-1403-59c2-a41d-6508111b52b3', '13:00:00', true, false, null, null, null, true, false, null),  -- D18
  ('11b8cec5-643a-5a7e-a581-cf6d46adc86e', 'b133dad5-5e66-530b-81d8-ecf0d7da19ec', 'efe67347-a336-5d98-a6e6-418e5d45d10f', 'b0d1470c-9d48-5ea0-b5de-439057a1ad06', 'f3b6b731-1403-59c2-a41d-6508111b52b3', '13:22:00', true, true, null, null, null, true, false, null),  -- D19
  ('c1ce1434-5383-5a81-96ef-d015a1ab42df', 'b133dad5-5e66-530b-81d8-ecf0d7da19ec', '2087a481-dd22-5fbc-95aa-9d33a0efdc4c', '0ca70462-253c-53f9-ad6f-eea5aa8b44c5', 'f3b6b731-1403-59c2-a41d-6508111b52b3', '13:00:00', true, false, null, null, null, true, true, null),  -- D20
  ('9a1d30b2-0af5-5180-9c15-a5d9520ce84e', 'b133dad5-5e66-530b-81d8-ecf0d7da19ec', '9657455a-09dd-5252-9950-e27c0b589e42', '2051812c-dc04-52ae-b256-115e3caad07d', 'f3b6b731-1403-59c2-a41d-6508111b52b3', '13:00:00', true, false, null, null, null, true, false, null),  -- D21
  ('8b773710-7dde-5cb4-9419-70ca69850737', 'b133dad5-5e66-530b-81d8-ecf0d7da19ec', 'aaadc7cc-d05b-5347-a7ec-691d34686658', '5887bf70-5344-5ee4-a28c-e69e9078c9d9', 'f3b6b731-1403-59c2-a41d-6508111b52b3', null, false, false, null, null, null, false, false, null),  -- D22
  ('a2321160-43b1-53e7-b30f-37c4faedce51', '89b0e719-fc3c-5211-840d-f7eac9f2afcb', '01269d39-751a-5ece-8def-637bb7c61396', 'b1982930-df52-515a-aa34-daecec9808cf', 'f3b6b731-1403-59c2-a41d-6508111b52b3', null, false, false, null, null, null, false, false, null),  -- D23
  ('701c2735-ee6e-5738-9045-f0cb1bdd38cb', '89b0e719-fc3c-5211-840d-f7eac9f2afcb', '0d952944-78ee-5108-b249-93c72fc8bb5b', 'eb681dfd-62ce-53ea-a502-05a2137509d0', 'f3b6b731-1403-59c2-a41d-6508111b52b3', '13:00:00', true, false, null, null, null, true, true, null),  -- D24
  ('c2eba0ba-38e1-5388-bfe2-24318670c6ff', '89b0e719-fc3c-5211-840d-f7eac9f2afcb', 'efe67347-a336-5d98-a6e6-418e5d45d10f', 'b0d1470c-9d48-5ea0-b5de-439057a1ad06', 'f3b6b731-1403-59c2-a41d-6508111b52b3', '13:00:00', true, false, null, null, null, true, true, null),  -- D25
  ('bbcb3bd0-8753-5a7c-abf6-b08b5d30d4fa', '89b0e719-fc3c-5211-840d-f7eac9f2afcb', '2087a481-dd22-5fbc-95aa-9d33a0efdc4c', '0ca70462-253c-53f9-ad6f-eea5aa8b44c5', 'f3b6b731-1403-59c2-a41d-6508111b52b3', null, false, false, null, null, null, false, false, null),  -- D26
  ('b4626901-e55d-5cf9-babb-d0d18465aeeb', '89b0e719-fc3c-5211-840d-f7eac9f2afcb', '9657455a-09dd-5252-9950-e27c0b589e42', '2051812c-dc04-52ae-b256-115e3caad07d', 'f3b6b731-1403-59c2-a41d-6508111b52b3', '13:00:00', true, false, null, null, null, true, false, null),  -- D27
  ('52d18284-5ea4-5859-86a8-8dec9c2406a1', '89b0e719-fc3c-5211-840d-f7eac9f2afcb', 'aaadc7cc-d05b-5347-a7ec-691d34686658', '5887bf70-5344-5ee4-a28c-e69e9078c9d9', 'f3b6b731-1403-59c2-a41d-6508111b52b3', '13:00:00', true, false, null, null, null, true, true, null),  -- D28
  ('238835e0-8a35-5a4c-ad71-d526b096ca9e', '8eed05af-9c69-568d-811b-7b1fd157be2a', '01269d39-751a-5ece-8def-637bb7c61396', 'b1982930-df52-515a-aa34-daecec9808cf', 'f86b77e8-4f72-5c8a-a355-85e21d94b023', null, false, false, null, null, null, false, false, null),  -- D29
  ('a8550f6f-fd87-55d0-8649-8e9b3e91bfd6', '8eed05af-9c69-568d-811b-7b1fd157be2a', '0d952944-78ee-5108-b249-93c72fc8bb5b', 'eb681dfd-62ce-53ea-a502-05a2137509d0', 'f86b77e8-4f72-5c8a-a355-85e21d94b023', '13:00:00', true, false, null, null, null, false, false, null),  -- D30
  ('db861e79-14a2-5a12-945e-e1c18504a1bd', '8eed05af-9c69-568d-811b-7b1fd157be2a', 'efe67347-a336-5d98-a6e6-418e5d45d10f', 'b0d1470c-9d48-5ea0-b5de-439057a1ad06', 'f86b77e8-4f72-5c8a-a355-85e21d94b023', '13:00:00', true, false, null, null, null, false, false, null),  -- D31
  ('bafa1786-74a5-5d85-ad93-5d6d0d7c9976', '8eed05af-9c69-568d-811b-7b1fd157be2a', '2087a481-dd22-5fbc-95aa-9d33a0efdc4c', '0ca70462-253c-53f9-ad6f-eea5aa8b44c5', 'f86b77e8-4f72-5c8a-a355-85e21d94b023', '13:00:00', true, false, null, null, null, true, true, null),  -- D32
  ('12549fbe-6e33-5ad8-ab2b-398d0985119f', '8eed05af-9c69-568d-811b-7b1fd157be2a', '8a54ae72-b834-5ed9-84af-114702e330e4', '15ddfcfc-b905-50bc-86b5-3a26ae013d11', 'f86b77e8-4f72-5c8a-a355-85e21d94b023', '13:00:00', true, false, null, null, null, false, false, null),  -- D33
  ('d3ebeea8-a005-5922-b1a9-0e7e77fb4abf', '8eed05af-9c69-568d-811b-7b1fd157be2a', 'd3571980-fe8a-5b74-ae36-62e3a3a37b5e', '99588149-6a15-5bae-96f7-c1e62a5b6f62', 'f86b77e8-4f72-5c8a-a355-85e21d94b023', '13:00:00', true, false, null, null, null, true, false, null),  -- D34
  ('028eedcd-9e95-5b79-a6b8-5cb3b44ed048', '8eed05af-9c69-568d-811b-7b1fd157be2a', '9657455a-09dd-5252-9950-e27c0b589e42', '2051812c-dc04-52ae-b256-115e3caad07d', 'f86b77e8-4f72-5c8a-a355-85e21d94b023', '13:00:00', true, false, null, null, null, false, false, null),  -- D35
  ('607aa3b4-671a-5277-9de5-d956c09f13fe', '8eed05af-9c69-568d-811b-7b1fd157be2a', 'aaadc7cc-d05b-5347-a7ec-691d34686658', '5887bf70-5344-5ee4-a28c-e69e9078c9d9', 'f86b77e8-4f72-5c8a-a355-85e21d94b023', '13:00:00', true, false, null, null, null, true, false, null),  -- D36
  ('6785dd78-0545-5d27-a4a1-fb5671063ca7', '1f8a2de0-33ff-5a22-81fb-7e0e5e4aff16', '01269d39-751a-5ece-8def-637bb7c61396', 'b1982930-df52-515a-aa34-daecec9808cf', 'f86b77e8-4f72-5c8a-a355-85e21d94b023', null, false, false, null, null, null, false, false, null),  -- D37
  ('24eedd3e-9ceb-5a5f-af72-3cfc3c503275', '1f8a2de0-33ff-5a22-81fb-7e0e5e4aff16', '0d952944-78ee-5108-b249-93c72fc8bb5b', 'eb681dfd-62ce-53ea-a502-05a2137509d0', 'f86b77e8-4f72-5c8a-a355-85e21d94b023', '13:00:00', true, false, null, null, null, true, false, null),  -- D38
  ('bf7b6ed7-65a8-53b0-8b4b-39c63eb08383', '1f8a2de0-33ff-5a22-81fb-7e0e5e4aff16', 'efe67347-a336-5d98-a6e6-418e5d45d10f', 'b0d1470c-9d48-5ea0-b5de-439057a1ad06', 'f86b77e8-4f72-5c8a-a355-85e21d94b023', '13:00:00', true, false, null, null, null, false, false, null),  -- D39
  ('3876d269-9654-5e24-9c90-20009a82c82d', '1f8a2de0-33ff-5a22-81fb-7e0e5e4aff16', '2087a481-dd22-5fbc-95aa-9d33a0efdc4c', '0ca70462-253c-53f9-ad6f-eea5aa8b44c5', 'f86b77e8-4f72-5c8a-a355-85e21d94b023', '13:00:00', true, false, null, null, null, true, true, null),  -- D40
  ('d9b06831-b528-5951-8bf7-7823665e71ba', '1f8a2de0-33ff-5a22-81fb-7e0e5e4aff16', '9657455a-09dd-5252-9950-e27c0b589e42', '2051812c-dc04-52ae-b256-115e3caad07d', 'f86b77e8-4f72-5c8a-a355-85e21d94b023', null, false, false, null, null, null, false, false, null),  -- D41
  ('038b30dd-59d7-5168-97b7-78c63b30ced9', '1f8a2de0-33ff-5a22-81fb-7e0e5e4aff16', 'aaadc7cc-d05b-5347-a7ec-691d34686658', '5887bf70-5344-5ee4-a28c-e69e9078c9d9', 'f86b77e8-4f72-5c8a-a355-85e21d94b023', '13:00:00', true, false, null, null, null, true, true, null),  -- D42
  ('a7de9ecf-6c9d-53b9-8acb-c82b990544c5', '908e0284-e63f-56d1-aaca-44b8bc26fe65', '01269d39-751a-5ece-8def-637bb7c61396', 'b1982930-df52-515a-aa34-daecec9808cf', 'f86b77e8-4f72-5c8a-a355-85e21d94b023', null, false, false, null, null, null, false, false, null),  -- D43
  ('3340254e-1d66-5b13-a7e3-1150c8cc9fa5', '908e0284-e63f-56d1-aaca-44b8bc26fe65', '0d952944-78ee-5108-b249-93c72fc8bb5b', 'eb681dfd-62ce-53ea-a502-05a2137509d0', 'f86b77e8-4f72-5c8a-a355-85e21d94b023', '13:00:00', true, false, null, null, null, true, true, null),  -- D44
  ('3062d77d-7a38-5919-9150-0cb3f6f90e78', '908e0284-e63f-56d1-aaca-44b8bc26fe65', 'efe67347-a336-5d98-a6e6-418e5d45d10f', 'b0d1470c-9d48-5ea0-b5de-439057a1ad06', 'f86b77e8-4f72-5c8a-a355-85e21d94b023', '13:00:00', true, false, null, null, null, true, false, null),  -- D45
  ('cf4fe469-7c75-5384-b994-d5033d3b5cc7', '908e0284-e63f-56d1-aaca-44b8bc26fe65', '2087a481-dd22-5fbc-95aa-9d33a0efdc4c', '0ca70462-253c-53f9-ad6f-eea5aa8b44c5', 'f86b77e8-4f72-5c8a-a355-85e21d94b023', null, false, false, null, null, null, false, false, null),  -- D46
  ('4b94ed07-45f9-5275-8992-a91e3029343d', '908e0284-e63f-56d1-aaca-44b8bc26fe65', '9657455a-09dd-5252-9950-e27c0b589e42', '2051812c-dc04-52ae-b256-115e3caad07d', 'f86b77e8-4f72-5c8a-a355-85e21d94b023', '13:00:00', true, false, null, null, null, false, false, null),  -- D47
  ('d3e05f87-8811-506a-9608-4da099af9806', '908e0284-e63f-56d1-aaca-44b8bc26fe65', 'aaadc7cc-d05b-5347-a7ec-691d34686658', '5887bf70-5344-5ee4-a28c-e69e9078c9d9', 'f86b77e8-4f72-5c8a-a355-85e21d94b023', '13:00:00', true, false, null, null, null, true, true, null),  -- D48
  ('1c1f342d-73a3-5f06-9bbb-450e74521dc3', '04dec449-9a0d-521b-8f4c-e4fc9f473097', '01269d39-751a-5ece-8def-637bb7c61396', null, 'af759367-e817-5d8b-851c-719301d057d6', null, false, false, null, null, null, false, false, null),  -- D49
  ('e16f2ce2-d3a3-5863-a908-4dcdd7ddae4f', '04dec449-9a0d-521b-8f4c-e4fc9f473097', '0d952944-78ee-5108-b249-93c72fc8bb5b', null, 'af759367-e817-5d8b-851c-719301d057d6', '13:00:00', true, false, null, null, null, true, false, null),  -- D50
  ('677a385f-eebf-5922-b3f5-102afa76966b', '04dec449-9a0d-521b-8f4c-e4fc9f473097', 'efe67347-a336-5d98-a6e6-418e5d45d10f', null, 'af759367-e817-5d8b-851c-719301d057d6', '13:00:00', true, false, null, null, null, false, false, null),  -- D51
  ('9fee183c-aa29-5045-b68f-9f9d165a455b', '04dec449-9a0d-521b-8f4c-e4fc9f473097', '2087a481-dd22-5fbc-95aa-9d33a0efdc4c', 'bf9e84e1-4a72-5b18-844b-746f01515d91', 'af759367-e817-5d8b-851c-719301d057d6', '13:00:00', true, false, null, null, null, true, false, null),  -- D52
  ('70507909-3e38-58dd-abfc-67732e0bafdc', '04dec449-9a0d-521b-8f4c-e4fc9f473097', '8a54ae72-b834-5ed9-84af-114702e330e4', null, 'af759367-e817-5d8b-851c-719301d057d6', '13:00:00', true, false, null, null, null, true, false, null),  -- D53
  ('69f45ffe-f2e3-55f6-aa93-83278e29e9c7', '04dec449-9a0d-521b-8f4c-e4fc9f473097', 'd3571980-fe8a-5b74-ae36-62e3a3a37b5e', null, 'af759367-e817-5d8b-851c-719301d057d6', '13:00:00', true, false, null, null, null, true, false, null),  -- D54
  ('980c3ba3-3074-508f-b6cd-2d4f9326a5ab', '04dec449-9a0d-521b-8f4c-e4fc9f473097', '9657455a-09dd-5252-9950-e27c0b589e42', null, 'af759367-e817-5d8b-851c-719301d057d6', '13:00:00', true, false, null, null, null, true, true, null),  -- D55
  ('d67f5877-844a-5f9c-b102-d2496f61f71c', '04dec449-9a0d-521b-8f4c-e4fc9f473097', 'aaadc7cc-d05b-5347-a7ec-691d34686658', null, 'af759367-e817-5d8b-851c-719301d057d6', '13:00:00', true, false, null, null, null, true, true, null),  -- D56
  ('46167a83-2dcf-5476-8c06-04dee86ae189', '984073c6-1d74-55c1-8684-56bf6eae1839', '01269d39-751a-5ece-8def-637bb7c61396', null, 'af759367-e817-5d8b-851c-719301d057d6', null, false, false, null, null, null, false, false, null),  -- D57
  ('54a9fe1f-a54d-5c37-9c95-14759e33db90', '984073c6-1d74-55c1-8684-56bf6eae1839', '0d952944-78ee-5108-b249-93c72fc8bb5b', null, 'af759367-e817-5d8b-851c-719301d057d6', '13:00:00', true, false, null, null, null, false, false, null),  -- D58
  ('529794d1-9519-561c-a9dc-36af588206ac', '984073c6-1d74-55c1-8684-56bf6eae1839', 'efe67347-a336-5d98-a6e6-418e5d45d10f', null, 'af759367-e817-5d8b-851c-719301d057d6', '13:00:00', true, false, null, null, null, true, false, null),  -- D59
  ('85906bab-b0cb-58a5-98c7-f29d404cc2a1', '984073c6-1d74-55c1-8684-56bf6eae1839', '2087a481-dd22-5fbc-95aa-9d33a0efdc4c', 'bf9e84e1-4a72-5b18-844b-746f01515d91', 'af759367-e817-5d8b-851c-719301d057d6', '13:00:00', true, false, null, null, null, true, false, null),  -- D60
  ('c670dd3c-71bf-5e1a-91b2-831ab7efec58', '984073c6-1d74-55c1-8684-56bf6eae1839', '8a54ae72-b834-5ed9-84af-114702e330e4', null, 'af759367-e817-5d8b-851c-719301d057d6', '13:00:00', true, false, null, null, null, true, false, null),  -- D61
  ('d2893afc-7513-5dfe-9ae8-a194c3527089', '984073c6-1d74-55c1-8684-56bf6eae1839', 'd3571980-fe8a-5b74-ae36-62e3a3a37b5e', null, 'af759367-e817-5d8b-851c-719301d057d6', '13:00:00', true, false, null, null, null, true, true, null),  -- D62
  ('8f683de2-b2b2-536e-a74e-4d0c31cf971c', '984073c6-1d74-55c1-8684-56bf6eae1839', '9657455a-09dd-5252-9950-e27c0b589e42', null, 'af759367-e817-5d8b-851c-719301d057d6', '13:00:00', true, false, null, null, null, true, false, null),  -- D63
  ('5a139619-9a96-5870-8a79-de331ac52b18', '984073c6-1d74-55c1-8684-56bf6eae1839', 'aaadc7cc-d05b-5347-a7ec-691d34686658', null, 'af759367-e817-5d8b-851c-719301d057d6', '13:00:00', true, false, null, null, null, true, false, null),  -- D64
  ('4733dc12-cd31-5a7b-afe7-394d41e74747', 'faf898ca-3387-5a28-a6e1-fd5cb336bd77', '01269d39-751a-5ece-8def-637bb7c61396', null, 'af759367-e817-5d8b-851c-719301d057d6', null, false, false, null, null, null, false, false, null),  -- D65
  ('d7ced15f-6838-5f49-bc0c-8fbf72566cca', 'faf898ca-3387-5a28-a6e1-fd5cb336bd77', '0d952944-78ee-5108-b249-93c72fc8bb5b', null, 'af759367-e817-5d8b-851c-719301d057d6', '13:00:00', true, false, null, null, null, false, true, null),  -- D66
  ('8ec0b798-8e53-57cb-a39e-4ef6d6cf22ad', 'faf898ca-3387-5a28-a6e1-fd5cb336bd77', 'efe67347-a336-5d98-a6e6-418e5d45d10f', null, 'af759367-e817-5d8b-851c-719301d057d6', '13:00:00', true, false, null, null, null, true, false, null),  -- D67
  ('c2ba08d0-c5bd-537f-895d-f2c943bc2a62', 'faf898ca-3387-5a28-a6e1-fd5cb336bd77', '2087a481-dd22-5fbc-95aa-9d33a0efdc4c', 'bf9e84e1-4a72-5b18-844b-746f01515d91', 'af759367-e817-5d8b-851c-719301d057d6', '13:00:00', true, false, null, null, null, true, false, null),  -- D68
  ('5c729843-ee0a-50a9-a34b-b29735373da5', 'faf898ca-3387-5a28-a6e1-fd5cb336bd77', '9657455a-09dd-5252-9950-e27c0b589e42', null, 'af759367-e817-5d8b-851c-719301d057d6', '13:00:00', true, false, null, null, null, false, false, null),  -- D69
  ('fe08105d-d520-54f8-bed6-758e41b9a0f7', 'faf898ca-3387-5a28-a6e1-fd5cb336bd77', 'aaadc7cc-d05b-5347-a7ec-691d34686658', null, 'af759367-e817-5d8b-851c-719301d057d6', '13:00:00', true, false, null, null, null, false, false, null),  -- D70
  ('5b5665c5-3764-56ac-8b4e-d0f795980572', 'feea4952-6457-56c0-95c7-a0c07be5fd2f', '01269d39-751a-5ece-8def-637bb7c61396', null, 'a775f0d2-ac12-5d8a-8ddd-57e299d8f8fd', null, false, false, null, null, null, false, false, null),  -- D71
  ('60eb7c7e-ee25-554d-bac4-9697358934a9', 'feea4952-6457-56c0-95c7-a0c07be5fd2f', '0d952944-78ee-5108-b249-93c72fc8bb5b', null, 'a775f0d2-ac12-5d8a-8ddd-57e299d8f8fd', '13:00:00', true, false, null, null, null, true, false, null),  -- D72
  ('2fb4c89c-39ef-56f4-a84b-de827d6290fd', 'feea4952-6457-56c0-95c7-a0c07be5fd2f', 'efe67347-a336-5d98-a6e6-418e5d45d10f', null, 'a775f0d2-ac12-5d8a-8ddd-57e299d8f8fd', '13:00:00', true, false, null, null, null, true, true, null),  -- D73
  ('d5f1f99c-3549-59bd-afda-3f7d4cf97a2f', 'feea4952-6457-56c0-95c7-a0c07be5fd2f', '2087a481-dd22-5fbc-95aa-9d33a0efdc4c', null, 'a775f0d2-ac12-5d8a-8ddd-57e299d8f8fd', '13:00:00', true, false, null, null, null, false, true, null),  -- D74
  ('a1ea4073-bb3b-5b0b-b6ab-8165ceb6cd8f', 'feea4952-6457-56c0-95c7-a0c07be5fd2f', '8a54ae72-b834-5ed9-84af-114702e330e4', null, 'a775f0d2-ac12-5d8a-8ddd-57e299d8f8fd', '13:00:00', true, false, null, null, null, true, false, null),  -- D75
  ('3248f6fb-be14-5560-b2df-acebf089c6d1', 'feea4952-6457-56c0-95c7-a0c07be5fd2f', 'd3571980-fe8a-5b74-ae36-62e3a3a37b5e', null, 'a775f0d2-ac12-5d8a-8ddd-57e299d8f8fd', null, false, false, null, null, null, false, false, null),  -- D76
  ('77d99481-8422-5c7d-a45e-07569d2ec3e1', 'feea4952-6457-56c0-95c7-a0c07be5fd2f', '9657455a-09dd-5252-9950-e27c0b589e42', '9b4635e9-3bcc-5e3b-96d8-f767df496153', 'a775f0d2-ac12-5d8a-8ddd-57e299d8f8fd', '13:00:00', true, false, null, null, null, true, true, null),  -- D77
  ('e286ac38-dbb3-5815-b153-7f6c257e317a', 'feea4952-6457-56c0-95c7-a0c07be5fd2f', 'aaadc7cc-d05b-5347-a7ec-691d34686658', null, 'a775f0d2-ac12-5d8a-8ddd-57e299d8f8fd', null, false, false, null, null, null, false, false, null),  -- D78
  ('aa9e08cc-75e5-56ab-81dd-77a4db9a2926', 'df236671-38cc-5f0b-bd50-b230bfa43852', '01269d39-751a-5ece-8def-637bb7c61396', null, 'a775f0d2-ac12-5d8a-8ddd-57e299d8f8fd', null, false, false, null, null, null, false, false, null),  -- D79
  ('aa351973-4b99-581e-95b5-f13fcea0645b', 'df236671-38cc-5f0b-bd50-b230bfa43852', '0d952944-78ee-5108-b249-93c72fc8bb5b', null, 'a775f0d2-ac12-5d8a-8ddd-57e299d8f8fd', '13:00:00', true, false, null, null, null, true, false, null),  -- D80
  ('5730bba8-74c0-5a37-852c-8f3f5c2172bf', 'df236671-38cc-5f0b-bd50-b230bfa43852', 'efe67347-a336-5d98-a6e6-418e5d45d10f', null, 'a775f0d2-ac12-5d8a-8ddd-57e299d8f8fd', '13:00:00', true, false, null, null, null, false, true, null),  -- D81
  ('4991e27a-94c6-5215-a6fe-47fc1c2e96b3', 'df236671-38cc-5f0b-bd50-b230bfa43852', '2087a481-dd22-5fbc-95aa-9d33a0efdc4c', null, 'a775f0d2-ac12-5d8a-8ddd-57e299d8f8fd', '13:00:00', true, false, null, null, null, true, false, null),  -- D82
  ('a355e239-0a66-5c16-9428-ce01b8c56a2a', 'df236671-38cc-5f0b-bd50-b230bfa43852', '8a54ae72-b834-5ed9-84af-114702e330e4', null, 'a775f0d2-ac12-5d8a-8ddd-57e299d8f8fd', '13:00:00', true, false, null, null, null, true, false, null),  -- D83
  ('c720f797-877f-5937-9eea-17f463014060', 'df236671-38cc-5f0b-bd50-b230bfa43852', 'd3571980-fe8a-5b74-ae36-62e3a3a37b5e', null, 'a775f0d2-ac12-5d8a-8ddd-57e299d8f8fd', '13:00:00', true, false, null, null, null, true, false, null),  -- D84
  ('e40a952e-f918-525a-aedf-d718e1171f15', 'df236671-38cc-5f0b-bd50-b230bfa43852', '9657455a-09dd-5252-9950-e27c0b589e42', '9b4635e9-3bcc-5e3b-96d8-f767df496153', 'a775f0d2-ac12-5d8a-8ddd-57e299d8f8fd', '13:00:00', true, false, null, null, null, true, false, null),  -- D85
  ('82365933-6595-5c41-8a59-b073337fc183', 'df236671-38cc-5f0b-bd50-b230bfa43852', 'aaadc7cc-d05b-5347-a7ec-691d34686658', null, 'a775f0d2-ac12-5d8a-8ddd-57e299d8f8fd', null, false, false, null, null, null, false, false, null),  -- D86
  ('72f7e063-c11e-5496-8f65-4bded064e72e', '8ada86d4-9640-5244-b80d-057e7eff009e', '01269d39-751a-5ece-8def-637bb7c61396', null, 'a775f0d2-ac12-5d8a-8ddd-57e299d8f8fd', null, false, false, null, null, null, false, false, null),  -- D87
  ('68082916-ddb9-55ba-a988-1a56d4baaa25', '8ada86d4-9640-5244-b80d-057e7eff009e', '0d952944-78ee-5108-b249-93c72fc8bb5b', null, 'a775f0d2-ac12-5d8a-8ddd-57e299d8f8fd', '13:00:00', true, false, null, null, null, true, true, null),  -- D88
  ('4a68101d-4a77-56c7-8541-7effb0aea050', '8ada86d4-9640-5244-b80d-057e7eff009e', 'efe67347-a336-5d98-a6e6-418e5d45d10f', null, 'a775f0d2-ac12-5d8a-8ddd-57e299d8f8fd', '13:00:00', true, false, null, null, null, true, false, null),  -- D89
  ('e7a4bff7-3340-53f3-8444-4994bed29788', '8ada86d4-9640-5244-b80d-057e7eff009e', '2087a481-dd22-5fbc-95aa-9d33a0efdc4c', null, 'a775f0d2-ac12-5d8a-8ddd-57e299d8f8fd', null, false, false, null, null, null, false, false, null),  -- D90
  ('109e2a35-cd72-54b9-8cd9-d558ac679722', '8ada86d4-9640-5244-b80d-057e7eff009e', '9657455a-09dd-5252-9950-e27c0b589e42', '9b4635e9-3bcc-5e3b-96d8-f767df496153', 'a775f0d2-ac12-5d8a-8ddd-57e299d8f8fd', '13:00:00', true, false, null, null, null, true, false, null),  -- D91
  ('99516482-c932-5c4a-8ec5-927d906d58ec', '8ada86d4-9640-5244-b80d-057e7eff009e', 'aaadc7cc-d05b-5347-a7ec-691d34686658', null, 'a775f0d2-ac12-5d8a-8ddd-57e299d8f8fd', null, false, false, null, null, null, false, false, null),  -- D92
  ('bdf3be1a-b9a1-5b32-920f-321516be74ca', '3d54f523-f31f-5b23-8dec-49d97d3e26d7', '99ba0936-650d-5a61-aa3c-e7cf57aaa27e', '7f86e43d-5376-588a-b282-96ef8ab6b457', 'f1b86b06-cc0a-5392-b8c8-e9392983445e', '13:00:00', true, false, null, null, null, false, false, null),  -- D93
  ('bfae4bd7-a3f3-518c-97f2-99529b81e07a', '3d54f523-f31f-5b23-8dec-49d97d3e26d7', '451da646-6481-58bf-9bf5-fe22bddc6026', '95791230-6b54-5a88-813b-bcbb9690dc97', 'f1b86b06-cc0a-5392-b8c8-e9392983445e', '13:00:00', true, false, null, null, null, false, false, null),  -- D94
  ('21c9aebd-4dae-584c-b6b9-3f7052023e70', '3d54f523-f31f-5b23-8dec-49d97d3e26d7', 'ef3822e8-8cf5-5e5c-87fd-bf86fc22c70f', 'c97f4610-bbfe-501c-8358-d5a857cdb430', 'f1b86b06-cc0a-5392-b8c8-e9392983445e', '13:00:00', true, false, null, null, null, false, true, null),  -- D95
  ('c525368c-2ebb-5978-a877-3fe80488186a', '3d54f523-f31f-5b23-8dec-49d97d3e26d7', '1b2df5d9-67e0-57c6-ab48-2cbfc86c0b69', '23ee3d98-5f51-5099-843c-01018b820090', 'f1b86b06-cc0a-5392-b8c8-e9392983445e', '13:00:00', true, false, null, null, null, false, true, null),  -- D96
  ('8553ed3e-c816-59da-8a15-3b0758cf7797', '3d54f523-f31f-5b23-8dec-49d97d3e26d7', 'a2c3c1ac-0853-5673-9a52-7fdf9ad10b39', 'f758e781-3388-5ef8-b3cb-830caf6fc486', 'f1b86b06-cc0a-5392-b8c8-e9392983445e', '13:00:00', true, false, null, null, null, true, false, null),  -- D97
  ('d3594483-762c-5b91-9033-112f0cf55a9b', '3d54f523-f31f-5b23-8dec-49d97d3e26d7', '86858095-a980-5a20-9061-00e6e7e34de1', 'fefaf28b-bbc0-55ee-bfac-7e31fa428a64', 'f1b86b06-cc0a-5392-b8c8-e9392983445e', '13:00:00', true, false, null, null, null, true, false, null),  -- D98
  ('48c5e9fc-6f42-5460-98b6-af07e85ac16b', '3d54f523-f31f-5b23-8dec-49d97d3e26d7', '48a8fc8a-2340-5b0d-bbbd-b00768745008', '50dfcc0e-60c3-57dc-b3da-ae02ff22194f', 'f1b86b06-cc0a-5392-b8c8-e9392983445e', '13:00:00', true, false, null, null, null, true, true, null),  -- D99
  ('d71e3fa5-6d35-5255-bf61-d2f27ae2fe67', '3d54f523-f31f-5b23-8dec-49d97d3e26d7', '89707fc5-8003-5ca2-9eba-fd330af388c7', 'a476fb43-c9e9-56dd-91a1-7bc22660058b', 'f1b86b06-cc0a-5392-b8c8-e9392983445e', '13:00:00', true, false, null, null, null, false, false, null),  -- D100
  ('7e02376d-9233-5771-897e-bc05e5fcaf8e', '1e6a271c-5fba-5fe6-9f24-085d5be9901d', '99ba0936-650d-5a61-aa3c-e7cf57aaa27e', '7f86e43d-5376-588a-b282-96ef8ab6b457', 'f1b86b06-cc0a-5392-b8c8-e9392983445e', '13:00:00', true, false, null, null, null, true, true, null),  -- D101
  ('a9cf75d1-8e04-595e-b334-46dc02dc95e0', '1e6a271c-5fba-5fe6-9f24-085d5be9901d', '451da646-6481-58bf-9bf5-fe22bddc6026', '95791230-6b54-5a88-813b-bcbb9690dc97', 'f1b86b06-cc0a-5392-b8c8-e9392983445e', '13:00:00', true, false, null, null, null, false, false, null),  -- D102
  ('47d9ecd5-a2b9-5278-b5bf-dad0a3a94ef9', '1e6a271c-5fba-5fe6-9f24-085d5be9901d', 'ef3822e8-8cf5-5e5c-87fd-bf86fc22c70f', 'c97f4610-bbfe-501c-8358-d5a857cdb430', 'f1b86b06-cc0a-5392-b8c8-e9392983445e', '13:00:00', true, false, null, null, null, true, false, null),  -- D103
  ('e4f2b03c-76db-5ffa-b3a0-785d46ecf58e', '1e6a271c-5fba-5fe6-9f24-085d5be9901d', '1b2df5d9-67e0-57c6-ab48-2cbfc86c0b69', '23ee3d98-5f51-5099-843c-01018b820090', 'f1b86b06-cc0a-5392-b8c8-e9392983445e', '13:00:00', true, false, null, null, null, true, true, null),  -- D104
  ('1da2f9df-622f-513e-adad-e1bade7a217a', '1e6a271c-5fba-5fe6-9f24-085d5be9901d', 'a2c3c1ac-0853-5673-9a52-7fdf9ad10b39', 'f758e781-3388-5ef8-b3cb-830caf6fc486', 'f1b86b06-cc0a-5392-b8c8-e9392983445e', null, false, false, null, null, null, false, false, null),  -- D105
  ('850cdd4c-c7a0-593d-ac56-c2056f37ed3f', '1e6a271c-5fba-5fe6-9f24-085d5be9901d', '86858095-a980-5a20-9061-00e6e7e34de1', 'fefaf28b-bbc0-55ee-bfac-7e31fa428a64', 'f1b86b06-cc0a-5392-b8c8-e9392983445e', '13:00:00', true, false, null, null, null, true, true, null),  -- D106
  ('985f1cee-f737-5efa-8f6e-c6c32caa56b0', '1e6a271c-5fba-5fe6-9f24-085d5be9901d', '48a8fc8a-2340-5b0d-bbbd-b00768745008', '50dfcc0e-60c3-57dc-b3da-ae02ff22194f', 'f1b86b06-cc0a-5392-b8c8-e9392983445e', '13:00:00', true, false, null, null, null, true, false, null),  -- D107
  ('99a1d5e8-a169-5fc4-9c03-6acf7b4b0956', '1e6a271c-5fba-5fe6-9f24-085d5be9901d', '89707fc5-8003-5ca2-9eba-fd330af388c7', 'a476fb43-c9e9-56dd-91a1-7bc22660058b', 'f1b86b06-cc0a-5392-b8c8-e9392983445e', '13:00:00', true, false, null, null, null, false, false, null),  -- D108
  ('662f5ea0-19a9-5c71-9100-01d675c4ecac', '4b8dfd11-0c87-5e56-8366-248b55b968e2', '99ba0936-650d-5a61-aa3c-e7cf57aaa27e', '7f86e43d-5376-588a-b282-96ef8ab6b457', 'f1b86b06-cc0a-5392-b8c8-e9392983445e', '13:00:00', true, false, null, null, null, true, true, null),  -- D109
  ('80281cff-35cd-5058-ba9a-280bbcca158b', '4b8dfd11-0c87-5e56-8366-248b55b968e2', '451da646-6481-58bf-9bf5-fe22bddc6026', '95791230-6b54-5a88-813b-bcbb9690dc97', 'f1b86b06-cc0a-5392-b8c8-e9392983445e', '13:00:00', true, false, null, null, null, false, false, null),  -- D110
  ('1139c733-f60c-57bc-9c99-4a59787620a2', '4b8dfd11-0c87-5e56-8366-248b55b968e2', 'ef3822e8-8cf5-5e5c-87fd-bf86fc22c70f', 'c97f4610-bbfe-501c-8358-d5a857cdb430', 'f1b86b06-cc0a-5392-b8c8-e9392983445e', '13:00:00', true, false, null, null, null, true, false, null),  -- D111
  ('5c28b95c-1389-5f53-83ff-609f032f24bb', '4b8dfd11-0c87-5e56-8366-248b55b968e2', '1b2df5d9-67e0-57c6-ab48-2cbfc86c0b69', '23ee3d98-5f51-5099-843c-01018b820090', 'f1b86b06-cc0a-5392-b8c8-e9392983445e', null, false, false, null, null, null, false, false, null),  -- D112
  ('87c43e70-e922-5602-868b-044554f42dbc', '4b8dfd11-0c87-5e56-8366-248b55b968e2', 'a2c3c1ac-0853-5673-9a52-7fdf9ad10b39', 'f758e781-3388-5ef8-b3cb-830caf6fc486', 'f1b86b06-cc0a-5392-b8c8-e9392983445e', null, false, false, null, null, null, false, false, null),  -- D113
  ('a5b3d9aa-f4ec-5064-b64a-9e80462febcc', '4b8dfd11-0c87-5e56-8366-248b55b968e2', '86858095-a980-5a20-9061-00e6e7e34de1', 'fefaf28b-bbc0-55ee-bfac-7e31fa428a64', 'f1b86b06-cc0a-5392-b8c8-e9392983445e', '13:00:00', true, false, null, null, null, false, false, null),  -- D114
  ('df7a9abf-5c04-5769-8349-00c8dba1e378', '4b8dfd11-0c87-5e56-8366-248b55b968e2', '48a8fc8a-2340-5b0d-bbbd-b00768745008', '50dfcc0e-60c3-57dc-b3da-ae02ff22194f', 'f1b86b06-cc0a-5392-b8c8-e9392983445e', null, false, false, null, null, null, false, false, null),  -- D115
  ('46f67df6-0326-5b75-8e73-45bd3e28f990', '4b8dfd11-0c87-5e56-8366-248b55b968e2', '89707fc5-8003-5ca2-9eba-fd330af388c7', 'a476fb43-c9e9-56dd-91a1-7bc22660058b', 'f1b86b06-cc0a-5392-b8c8-e9392983445e', '13:00:00', true, false, null, null, null, true, false, null),  -- D116
  ('6b361c05-71e4-5499-9d51-7e17787106dd', '3a2487fc-4cdb-5df9-9a10-854098c1435e', '99ba0936-650d-5a61-aa3c-e7cf57aaa27e', '7f86e43d-5376-588a-b282-96ef8ab6b457', 'f1b86b06-cc0a-5392-b8c8-e9392983445e', null, false, false, null, null, null, false, false, null),  -- D117
  ('12dd621b-43ee-55f2-a9c4-879238826a59', '3a2487fc-4cdb-5df9-9a10-854098c1435e', '451da646-6481-58bf-9bf5-fe22bddc6026', '95791230-6b54-5a88-813b-bcbb9690dc97', 'f1b86b06-cc0a-5392-b8c8-e9392983445e', '13:00:00', true, false, null, null, null, true, false, null),  -- D118
  ('2044aab2-506b-5bda-ba46-15bd7192ead5', '3a2487fc-4cdb-5df9-9a10-854098c1435e', 'ef3822e8-8cf5-5e5c-87fd-bf86fc22c70f', 'c97f4610-bbfe-501c-8358-d5a857cdb430', 'f1b86b06-cc0a-5392-b8c8-e9392983445e', '13:00:00', true, false, null, null, null, true, true, null),  -- D119
  ('1e3993fb-1e0c-5986-9205-73114f48b337', '3a2487fc-4cdb-5df9-9a10-854098c1435e', '1b2df5d9-67e0-57c6-ab48-2cbfc86c0b69', '23ee3d98-5f51-5099-843c-01018b820090', 'f1b86b06-cc0a-5392-b8c8-e9392983445e', '13:00:00', true, false, null, null, null, false, false, null),  -- D120
  ('59bfc9c2-fd05-5d04-a296-71b0fa976b04', '3a2487fc-4cdb-5df9-9a10-854098c1435e', 'a2c3c1ac-0853-5673-9a52-7fdf9ad10b39', 'f758e781-3388-5ef8-b3cb-830caf6fc486', 'f1b86b06-cc0a-5392-b8c8-e9392983445e', '13:00:00', true, false, null, null, null, true, false, null),  -- D121
  ('3b1b4602-9524-52c7-852c-446f88e78ccc', '3a2487fc-4cdb-5df9-9a10-854098c1435e', '86858095-a980-5a20-9061-00e6e7e34de1', 'fefaf28b-bbc0-55ee-bfac-7e31fa428a64', 'f1b86b06-cc0a-5392-b8c8-e9392983445e', null, false, false, null, null, null, false, false, null),  -- D122
  ('212cd418-4662-50d1-a094-91b70b8cbba6', '3a2487fc-4cdb-5df9-9a10-854098c1435e', '48a8fc8a-2340-5b0d-bbbd-b00768745008', '50dfcc0e-60c3-57dc-b3da-ae02ff22194f', 'f1b86b06-cc0a-5392-b8c8-e9392983445e', '13:00:00', true, false, null, null, null, false, true, null),  -- D123
  ('d5b47b6a-fa96-5924-98e3-5b52b7d67ad9', '3a2487fc-4cdb-5df9-9a10-854098c1435e', '89707fc5-8003-5ca2-9eba-fd330af388c7', 'a476fb43-c9e9-56dd-91a1-7bc22660058b', 'f1b86b06-cc0a-5392-b8c8-e9392983445e', null, false, false, null, null, null, false, false, null),  -- D124
  ('73aa2b32-8e46-5787-aaa5-0def8ffeccea', '843bf05f-648d-5a54-9895-cb51bac072fb', '99ba0936-650d-5a61-aa3c-e7cf57aaa27e', '7f86e43d-5376-588a-b282-96ef8ab6b457', 'fe48801b-817c-5c00-bab2-536e1f408e76', '13:00:00', true, false, null, null, null, true, true, null),  -- D125
  ('e0527973-96c4-59be-bd2d-8cc0b8b04f12', '843bf05f-648d-5a54-9895-cb51bac072fb', '451da646-6481-58bf-9bf5-fe22bddc6026', '95791230-6b54-5a88-813b-bcbb9690dc97', 'fe48801b-817c-5c00-bab2-536e1f408e76', '13:00:00', true, false, null, null, null, true, false, null),  -- D126
  ('9b5e57e8-e2ff-5e6e-8b39-742100592d82', '843bf05f-648d-5a54-9895-cb51bac072fb', 'ef3822e8-8cf5-5e5c-87fd-bf86fc22c70f', 'c97f4610-bbfe-501c-8358-d5a857cdb430', 'fe48801b-817c-5c00-bab2-536e1f408e76', '13:00:00', true, false, null, null, null, true, false, null),  -- D127
  ('61bb4181-3e12-5a82-9cd5-758bdb51861d', '843bf05f-648d-5a54-9895-cb51bac072fb', '1b2df5d9-67e0-57c6-ab48-2cbfc86c0b69', '23ee3d98-5f51-5099-843c-01018b820090', 'fe48801b-817c-5c00-bab2-536e1f408e76', '13:00:00', true, false, null, null, null, false, false, null),  -- D128
  ('fe429ce6-5f71-5d36-9711-22d76b3a0507', '843bf05f-648d-5a54-9895-cb51bac072fb', 'a2c3c1ac-0853-5673-9a52-7fdf9ad10b39', 'f758e781-3388-5ef8-b3cb-830caf6fc486', 'fe48801b-817c-5c00-bab2-536e1f408e76', '13:00:00', true, false, null, null, null, true, false, null),  -- D129
  ('13bc1f9d-0428-5b44-bf8b-b0e0e5fd1e51', '843bf05f-648d-5a54-9895-cb51bac072fb', '86858095-a980-5a20-9061-00e6e7e34de1', 'fefaf28b-bbc0-55ee-bfac-7e31fa428a64', 'fe48801b-817c-5c00-bab2-536e1f408e76', '13:00:00', true, false, null, null, null, true, false, null),  -- D130
  ('15d55797-348f-575a-903b-35235d200d13', '843bf05f-648d-5a54-9895-cb51bac072fb', '48a8fc8a-2340-5b0d-bbbd-b00768745008', '50dfcc0e-60c3-57dc-b3da-ae02ff22194f', 'fe48801b-817c-5c00-bab2-536e1f408e76', '13:00:00', true, false, null, null, null, true, false, null),  -- D131
  ('1aa5f6d7-cb00-52b3-a216-8f08ed12d061', '843bf05f-648d-5a54-9895-cb51bac072fb', '89707fc5-8003-5ca2-9eba-fd330af388c7', 'a476fb43-c9e9-56dd-91a1-7bc22660058b', 'fe48801b-817c-5c00-bab2-536e1f408e76', '13:00:00', true, false, null, null, null, true, true, null),  -- D132
  ('667a0e21-56fe-58a2-a713-822790e8d71e', '88b30fb5-4490-55d4-ad62-bfaa6161161a', '99ba0936-650d-5a61-aa3c-e7cf57aaa27e', '7f86e43d-5376-588a-b282-96ef8ab6b457', 'fe48801b-817c-5c00-bab2-536e1f408e76', '13:00:00', true, false, null, null, null, true, true, null),  -- D133
  ('eac94d12-5a73-5f7a-a543-fc6cd80f2f7a', '88b30fb5-4490-55d4-ad62-bfaa6161161a', '451da646-6481-58bf-9bf5-fe22bddc6026', '95791230-6b54-5a88-813b-bcbb9690dc97', 'fe48801b-817c-5c00-bab2-536e1f408e76', '13:00:00', true, false, null, null, null, true, false, null),  -- D134
  ('8db70e69-c78f-5ef6-8550-3396cf55951f', '88b30fb5-4490-55d4-ad62-bfaa6161161a', 'ef3822e8-8cf5-5e5c-87fd-bf86fc22c70f', 'c97f4610-bbfe-501c-8358-d5a857cdb430', 'fe48801b-817c-5c00-bab2-536e1f408e76', '13:22:00', true, true, null, null, null, false, false, null),  -- D135
  ('b6f07f24-03cc-5425-a670-430ac1416c63', '88b30fb5-4490-55d4-ad62-bfaa6161161a', '1b2df5d9-67e0-57c6-ab48-2cbfc86c0b69', '23ee3d98-5f51-5099-843c-01018b820090', 'fe48801b-817c-5c00-bab2-536e1f408e76', '13:00:00', true, false, null, null, null, true, true, null),  -- D136
  ('11a6f124-b1b1-5235-83af-c9b2e7e8b777', '88b30fb5-4490-55d4-ad62-bfaa6161161a', 'a2c3c1ac-0853-5673-9a52-7fdf9ad10b39', 'f758e781-3388-5ef8-b3cb-830caf6fc486', 'fe48801b-817c-5c00-bab2-536e1f408e76', '13:00:00', true, false, null, null, null, true, false, null),  -- D137
  ('1511b954-9558-58bb-86d4-171708387bb3', '88b30fb5-4490-55d4-ad62-bfaa6161161a', '86858095-a980-5a20-9061-00e6e7e34de1', 'fefaf28b-bbc0-55ee-bfac-7e31fa428a64', 'fe48801b-817c-5c00-bab2-536e1f408e76', '13:00:00', true, false, null, null, null, true, false, null),  -- D138
  ('7d9e1de7-7efc-58d7-80cc-66ebaa03fb3c', '88b30fb5-4490-55d4-ad62-bfaa6161161a', '48a8fc8a-2340-5b0d-bbbd-b00768745008', '50dfcc0e-60c3-57dc-b3da-ae02ff22194f', 'fe48801b-817c-5c00-bab2-536e1f408e76', '13:00:00', true, false, null, null, null, true, false, null),  -- D139
  ('504957c3-f841-58fb-bd82-8982a4014cfd', '88b30fb5-4490-55d4-ad62-bfaa6161161a', '89707fc5-8003-5ca2-9eba-fd330af388c7', 'a476fb43-c9e9-56dd-91a1-7bc22660058b', 'fe48801b-817c-5c00-bab2-536e1f408e76', '13:00:00', true, false, null, null, null, true, true, null),  -- D140
  ('ed2c70af-42f6-5bd0-91cd-7acec6583fdf', 'ae6b81df-9c17-5648-b63a-516617bb6222', '99ba0936-650d-5a61-aa3c-e7cf57aaa27e', '7f86e43d-5376-588a-b282-96ef8ab6b457', 'fe48801b-817c-5c00-bab2-536e1f408e76', '13:00:00', true, false, null, null, null, true, true, null),  -- D141
  ('350f4910-c31b-5157-8d5a-d9284f754ff2', 'ae6b81df-9c17-5648-b63a-516617bb6222', '451da646-6481-58bf-9bf5-fe22bddc6026', '95791230-6b54-5a88-813b-bcbb9690dc97', 'fe48801b-817c-5c00-bab2-536e1f408e76', '13:00:00', true, false, null, null, null, false, false, null),  -- D142
  ('cae72ef7-01dc-5c1d-b73d-0e804c1541b7', 'ae6b81df-9c17-5648-b63a-516617bb6222', 'ef3822e8-8cf5-5e5c-87fd-bf86fc22c70f', 'c97f4610-bbfe-501c-8358-d5a857cdb430', 'fe48801b-817c-5c00-bab2-536e1f408e76', '13:00:00', true, false, null, null, null, true, true, null),  -- D143
  ('a554535c-f85d-5bfa-84db-c332c9a1e78e', 'ae6b81df-9c17-5648-b63a-516617bb6222', '1b2df5d9-67e0-57c6-ab48-2cbfc86c0b69', '23ee3d98-5f51-5099-843c-01018b820090', 'fe48801b-817c-5c00-bab2-536e1f408e76', '13:00:00', true, false, null, null, null, true, false, null),  -- D144
  ('69ed1a33-c62d-5451-9e53-45aaabc5d7bb', 'ae6b81df-9c17-5648-b63a-516617bb6222', 'a2c3c1ac-0853-5673-9a52-7fdf9ad10b39', 'f758e781-3388-5ef8-b3cb-830caf6fc486', 'fe48801b-817c-5c00-bab2-536e1f408e76', '13:00:00', true, false, null, null, null, true, false, null),  -- D145
  ('e70bc8f9-a0fc-5538-b3f4-e352f9c097e7', 'ae6b81df-9c17-5648-b63a-516617bb6222', '86858095-a980-5a20-9061-00e6e7e34de1', 'fefaf28b-bbc0-55ee-bfac-7e31fa428a64', 'fe48801b-817c-5c00-bab2-536e1f408e76', '13:00:00', true, false, null, null, null, true, false, null),  -- D146
  ('3de46b67-8f40-53fa-8c08-ca5fd9a068ef', 'ae6b81df-9c17-5648-b63a-516617bb6222', '48a8fc8a-2340-5b0d-bbbd-b00768745008', '50dfcc0e-60c3-57dc-b3da-ae02ff22194f', 'fe48801b-817c-5c00-bab2-536e1f408e76', '13:00:00', true, false, null, null, null, true, true, null),  -- D147
  ('15b671a7-9668-59f4-943f-fec67820ff5e', 'ae6b81df-9c17-5648-b63a-516617bb6222', '89707fc5-8003-5ca2-9eba-fd330af388c7', 'a476fb43-c9e9-56dd-91a1-7bc22660058b', 'fe48801b-817c-5c00-bab2-536e1f408e76', '13:00:00', true, false, null, null, null, false, true, null),  -- D148
  ('1e6ec4f8-8174-5a4a-adb6-69822958d203', '91978db2-fbfe-544e-bd90-efaa852c5efa', '99ba0936-650d-5a61-aa3c-e7cf57aaa27e', '7f86e43d-5376-588a-b282-96ef8ab6b457', 'fe48801b-817c-5c00-bab2-536e1f408e76', '13:00:00', true, false, null, null, null, true, false, null),  -- D149
  ('94711355-3a9e-5e4f-9808-e41235a99cdf', '91978db2-fbfe-544e-bd90-efaa852c5efa', '451da646-6481-58bf-9bf5-fe22bddc6026', '95791230-6b54-5a88-813b-bcbb9690dc97', 'fe48801b-817c-5c00-bab2-536e1f408e76', '13:00:00', true, false, null, null, null, true, true, null),  -- D150
  ('3088d135-4f34-5d24-90c9-1bef8ae051ae', '91978db2-fbfe-544e-bd90-efaa852c5efa', 'ef3822e8-8cf5-5e5c-87fd-bf86fc22c70f', 'c97f4610-bbfe-501c-8358-d5a857cdb430', 'fe48801b-817c-5c00-bab2-536e1f408e76', '13:00:00', true, false, null, null, null, true, false, null),  -- D151
  ('e7abdded-9faf-5930-8afc-2e1f66b3dbf9', '91978db2-fbfe-544e-bd90-efaa852c5efa', '1b2df5d9-67e0-57c6-ab48-2cbfc86c0b69', '23ee3d98-5f51-5099-843c-01018b820090', 'fe48801b-817c-5c00-bab2-536e1f408e76', '13:00:00', true, false, null, null, null, false, false, null),  -- D152
  ('dda467af-fe3b-5b5c-9dc2-2d193b408953', '91978db2-fbfe-544e-bd90-efaa852c5efa', 'a2c3c1ac-0853-5673-9a52-7fdf9ad10b39', 'f758e781-3388-5ef8-b3cb-830caf6fc486', 'fe48801b-817c-5c00-bab2-536e1f408e76', null, false, false, null, null, null, false, false, null),  -- D153
  ('1a1669e8-b6a6-50d3-a85b-ec2bf49883d1', '91978db2-fbfe-544e-bd90-efaa852c5efa', '86858095-a980-5a20-9061-00e6e7e34de1', 'fefaf28b-bbc0-55ee-bfac-7e31fa428a64', 'fe48801b-817c-5c00-bab2-536e1f408e76', '13:00:00', true, false, null, null, null, true, false, null),  -- D154
  ('a8947905-5b4c-5bed-a5ef-93acef100e52', '91978db2-fbfe-544e-bd90-efaa852c5efa', '48a8fc8a-2340-5b0d-bbbd-b00768745008', '50dfcc0e-60c3-57dc-b3da-ae02ff22194f', 'fe48801b-817c-5c00-bab2-536e1f408e76', '13:00:00', true, false, null, null, null, false, false, null),  -- D155
  ('7fe26b73-aa34-527c-9960-c61c38cff84f', '91978db2-fbfe-544e-bd90-efaa852c5efa', '89707fc5-8003-5ca2-9eba-fd330af388c7', 'a476fb43-c9e9-56dd-91a1-7bc22660058b', 'fe48801b-817c-5c00-bab2-536e1f408e76', '13:00:00', true, false, null, null, null, true, true, null),  -- D156
  ('36a35549-4936-5923-a3db-f9f9be959f27', '3199a7f2-6371-56f8-9bc1-4d2da998180b', '99ba0936-650d-5a61-aa3c-e7cf57aaa27e', '7f86e43d-5376-588a-b282-96ef8ab6b457', '2d9b9731-c413-5844-9ce6-9dd214aa94ed', '13:00:00', true, false, null, null, null, false, false, null),  -- D157
  ('2011f1e1-f13a-5c7e-b102-e849544775ee', '3199a7f2-6371-56f8-9bc1-4d2da998180b', '451da646-6481-58bf-9bf5-fe22bddc6026', '95791230-6b54-5a88-813b-bcbb9690dc97', '2d9b9731-c413-5844-9ce6-9dd214aa94ed', '13:00:00', true, false, null, null, null, true, true, null),  -- D158
  ('423973dc-fdf5-5a92-9ffe-bbef8f71aff3', '3199a7f2-6371-56f8-9bc1-4d2da998180b', 'ef3822e8-8cf5-5e5c-87fd-bf86fc22c70f', 'c97f4610-bbfe-501c-8358-d5a857cdb430', '2d9b9731-c413-5844-9ce6-9dd214aa94ed', '13:00:00', true, false, null, null, null, true, true, null),  -- D159
  ('34b4dc17-f95c-5579-816d-52499a1c661a', '3199a7f2-6371-56f8-9bc1-4d2da998180b', '1b2df5d9-67e0-57c6-ab48-2cbfc86c0b69', '23ee3d98-5f51-5099-843c-01018b820090', '2d9b9731-c413-5844-9ce6-9dd214aa94ed', '13:00:00', true, false, null, null, null, true, true, null),  -- D160
  ('809f0600-985a-5cbd-8c08-6df589f7decf', '3199a7f2-6371-56f8-9bc1-4d2da998180b', 'a2c3c1ac-0853-5673-9a52-7fdf9ad10b39', 'f758e781-3388-5ef8-b3cb-830caf6fc486', '2d9b9731-c413-5844-9ce6-9dd214aa94ed', '13:00:00', true, false, null, null, null, true, true, null),  -- D161
  ('79deba17-e32b-529b-8850-604012f2f319', '3199a7f2-6371-56f8-9bc1-4d2da998180b', '86858095-a980-5a20-9061-00e6e7e34de1', 'fefaf28b-bbc0-55ee-bfac-7e31fa428a64', '2d9b9731-c413-5844-9ce6-9dd214aa94ed', '13:00:00', true, false, null, null, null, true, false, null),  -- D162
  ('18ef08ab-b709-5cdb-9173-6db7855b3255', '3199a7f2-6371-56f8-9bc1-4d2da998180b', '48a8fc8a-2340-5b0d-bbbd-b00768745008', '50dfcc0e-60c3-57dc-b3da-ae02ff22194f', '2d9b9731-c413-5844-9ce6-9dd214aa94ed', '13:00:00', true, false, null, null, null, true, false, null),  -- D163
  ('7089dab7-b191-5f60-9f75-52e3b131a6a3', '3199a7f2-6371-56f8-9bc1-4d2da998180b', '89707fc5-8003-5ca2-9eba-fd330af388c7', 'a476fb43-c9e9-56dd-91a1-7bc22660058b', '2d9b9731-c413-5844-9ce6-9dd214aa94ed', '13:00:00', true, false, null, null, null, true, false, null),  -- D164
  ('03ff5839-deca-5278-abb2-35574c5be298', 'fac40539-ca85-5295-82ce-9d80143a4fd8', '99ba0936-650d-5a61-aa3c-e7cf57aaa27e', '7f86e43d-5376-588a-b282-96ef8ab6b457', '2d9b9731-c413-5844-9ce6-9dd214aa94ed', '13:00:00', true, false, null, null, null, true, true, null),  -- D165
  ('6589ce7b-1dec-5031-8f0f-6cd647cc0eb4', 'fac40539-ca85-5295-82ce-9d80143a4fd8', '451da646-6481-58bf-9bf5-fe22bddc6026', '95791230-6b54-5a88-813b-bcbb9690dc97', '2d9b9731-c413-5844-9ce6-9dd214aa94ed', '13:00:00', true, false, null, null, null, false, false, null),  -- D166
  ('42b7a79f-e5f5-58c7-a152-40862260faa3', 'fac40539-ca85-5295-82ce-9d80143a4fd8', 'ef3822e8-8cf5-5e5c-87fd-bf86fc22c70f', 'c97f4610-bbfe-501c-8358-d5a857cdb430', '2d9b9731-c413-5844-9ce6-9dd214aa94ed', null, false, false, null, null, null, false, false, null),  -- D167
  ('8bcf4733-db2b-58a8-a567-482702970fed', 'fac40539-ca85-5295-82ce-9d80143a4fd8', '1b2df5d9-67e0-57c6-ab48-2cbfc86c0b69', '23ee3d98-5f51-5099-843c-01018b820090', '2d9b9731-c413-5844-9ce6-9dd214aa94ed', '13:00:00', true, false, null, null, null, true, true, null),  -- D168
  ('e5117611-a50b-5bcf-9c54-3bfd1e188821', 'fac40539-ca85-5295-82ce-9d80143a4fd8', 'a2c3c1ac-0853-5673-9a52-7fdf9ad10b39', 'f758e781-3388-5ef8-b3cb-830caf6fc486', '2d9b9731-c413-5844-9ce6-9dd214aa94ed', '13:00:00', true, false, null, null, null, true, true, null),  -- D169
  ('14659389-dcff-5398-9a94-53e5d97f71a6', 'fac40539-ca85-5295-82ce-9d80143a4fd8', '86858095-a980-5a20-9061-00e6e7e34de1', 'fefaf28b-bbc0-55ee-bfac-7e31fa428a64', '2d9b9731-c413-5844-9ce6-9dd214aa94ed', '13:00:00', true, false, null, null, null, true, false, null),  -- D170
  ('207c1ad2-6085-5f80-b38d-6452b48168c0', 'fac40539-ca85-5295-82ce-9d80143a4fd8', '48a8fc8a-2340-5b0d-bbbd-b00768745008', '50dfcc0e-60c3-57dc-b3da-ae02ff22194f', '2d9b9731-c413-5844-9ce6-9dd214aa94ed', '13:00:00', true, false, null, null, null, true, true, null),  -- D171
  ('f1fd2784-16c4-5cc6-925d-ece968471822', 'fac40539-ca85-5295-82ce-9d80143a4fd8', '89707fc5-8003-5ca2-9eba-fd330af388c7', 'a476fb43-c9e9-56dd-91a1-7bc22660058b', '2d9b9731-c413-5844-9ce6-9dd214aa94ed', '13:00:00', true, false, null, null, null, true, false, null),  -- D172
  ('177aa521-4bde-5ff2-bbc3-0ed9d237062e', 'f53515cb-755a-5ddf-a9b8-e020f34adebf', '99ba0936-650d-5a61-aa3c-e7cf57aaa27e', '7f86e43d-5376-588a-b282-96ef8ab6b457', '2d9b9731-c413-5844-9ce6-9dd214aa94ed', '13:00:00', true, false, null, null, null, true, false, 'Discusión con un compañero durante la clase; se conversó con preceptoría.'),  -- D173
  ('d34fca0c-c924-5de8-9dc2-fb2f34e49b01', 'f53515cb-755a-5ddf-a9b8-e020f34adebf', '451da646-6481-58bf-9bf5-fe22bddc6026', '95791230-6b54-5a88-813b-bcbb9690dc97', '2d9b9731-c413-5844-9ce6-9dd214aa94ed', '13:00:00', true, false, null, null, null, true, true, null),  -- D174
  ('8b3fc5fe-78ca-58d8-9857-f58fe9e6965c', 'f53515cb-755a-5ddf-a9b8-e020f34adebf', 'ef3822e8-8cf5-5e5c-87fd-bf86fc22c70f', 'c97f4610-bbfe-501c-8358-d5a857cdb430', '2d9b9731-c413-5844-9ce6-9dd214aa94ed', '13:00:00', true, false, null, null, null, true, true, null),  -- D175
  ('49505a2c-b2c7-5542-924c-40aa6cd9f41f', 'f53515cb-755a-5ddf-a9b8-e020f34adebf', '1b2df5d9-67e0-57c6-ab48-2cbfc86c0b69', '23ee3d98-5f51-5099-843c-01018b820090', '2d9b9731-c413-5844-9ce6-9dd214aa94ed', '13:00:00', true, false, null, null, null, true, false, null),  -- D176
  ('7d0a608d-e5da-5d09-a6fb-49503ffee32f', 'f53515cb-755a-5ddf-a9b8-e020f34adebf', 'a2c3c1ac-0853-5673-9a52-7fdf9ad10b39', 'f758e781-3388-5ef8-b3cb-830caf6fc486', '2d9b9731-c413-5844-9ce6-9dd214aa94ed', '13:00:00', true, false, null, null, null, true, true, null),  -- D177
  ('5883e743-e3ad-595b-9ef5-9dbae685906b', 'f53515cb-755a-5ddf-a9b8-e020f34adebf', '86858095-a980-5a20-9061-00e6e7e34de1', 'fefaf28b-bbc0-55ee-bfac-7e31fa428a64', '2d9b9731-c413-5844-9ce6-9dd214aa94ed', '13:00:00', true, false, null, null, null, true, false, null),  -- D178
  ('cf932db5-4284-5413-95e1-fa0ee46f028c', 'f53515cb-755a-5ddf-a9b8-e020f34adebf', '48a8fc8a-2340-5b0d-bbbd-b00768745008', '50dfcc0e-60c3-57dc-b3da-ae02ff22194f', '2d9b9731-c413-5844-9ce6-9dd214aa94ed', '13:00:00', true, false, null, null, null, true, false, null),  -- D179
  ('5ab8948a-c226-589b-9c24-3b457d8c5899', 'f53515cb-755a-5ddf-a9b8-e020f34adebf', '89707fc5-8003-5ca2-9eba-fd330af388c7', 'a476fb43-c9e9-56dd-91a1-7bc22660058b', '2d9b9731-c413-5844-9ce6-9dd214aa94ed', '13:00:00', true, false, null, null, null, false, false, null),  -- D180
  ('e1ba9d6c-d1ae-5ed9-9ff6-bf03c17f143c', 'ba4eeb57-f25c-5d66-bdc6-9a18000dd8e0', '99ba0936-650d-5a61-aa3c-e7cf57aaa27e', '7f86e43d-5376-588a-b282-96ef8ab6b457', '2d9b9731-c413-5844-9ce6-9dd214aa94ed', '13:00:00', true, false, null, null, null, true, true, null),  -- D181
  ('88475aa5-77ea-55b0-905c-cb1f6fac0cf2', 'ba4eeb57-f25c-5d66-bdc6-9a18000dd8e0', '451da646-6481-58bf-9bf5-fe22bddc6026', '95791230-6b54-5a88-813b-bcbb9690dc97', '2d9b9731-c413-5844-9ce6-9dd214aa94ed', '13:00:00', true, false, null, null, null, true, false, null),  -- D182
  ('46843607-4553-5205-9eac-9207df218688', 'ba4eeb57-f25c-5d66-bdc6-9a18000dd8e0', 'ef3822e8-8cf5-5e5c-87fd-bf86fc22c70f', 'c97f4610-bbfe-501c-8358-d5a857cdb430', '2d9b9731-c413-5844-9ce6-9dd214aa94ed', '13:00:00', true, false, null, null, null, true, false, null),  -- D183
  ('1a99e405-fb0a-5d68-935a-a2f2f5411b7e', 'ba4eeb57-f25c-5d66-bdc6-9a18000dd8e0', '1b2df5d9-67e0-57c6-ab48-2cbfc86c0b69', '23ee3d98-5f51-5099-843c-01018b820090', '2d9b9731-c413-5844-9ce6-9dd214aa94ed', '13:00:00', true, false, null, null, null, true, false, null),  -- D184
  ('afc2e900-dd6b-5474-9365-29dffa5ac157', 'ba4eeb57-f25c-5d66-bdc6-9a18000dd8e0', 'a2c3c1ac-0853-5673-9a52-7fdf9ad10b39', 'f758e781-3388-5ef8-b3cb-830caf6fc486', '2d9b9731-c413-5844-9ce6-9dd214aa94ed', '13:00:00', true, false, null, null, null, false, false, null),  -- D185
  ('47ac201b-6e93-503a-9f48-37de752c4c4b', 'ba4eeb57-f25c-5d66-bdc6-9a18000dd8e0', '86858095-a980-5a20-9061-00e6e7e34de1', 'fefaf28b-bbc0-55ee-bfac-7e31fa428a64', '2d9b9731-c413-5844-9ce6-9dd214aa94ed', '13:00:00', true, false, null, null, null, true, true, null),  -- D186
  ('841c733e-4eea-5e98-8c8f-2d76b953ad88', 'ba4eeb57-f25c-5d66-bdc6-9a18000dd8e0', '48a8fc8a-2340-5b0d-bbbd-b00768745008', '50dfcc0e-60c3-57dc-b3da-ae02ff22194f', '2d9b9731-c413-5844-9ce6-9dd214aa94ed', '13:00:00', true, false, null, null, null, false, false, null),  -- D187
  ('5b14e088-f64d-542b-9e4f-087878ca36e0', 'ba4eeb57-f25c-5d66-bdc6-9a18000dd8e0', '89707fc5-8003-5ca2-9eba-fd330af388c7', 'a476fb43-c9e9-56dd-91a1-7bc22660058b', '2d9b9731-c413-5844-9ce6-9dd214aa94ed', '13:00:00', true, false, null, null, null, true, false, null),  -- D188
  ('dc52d7b1-aaaf-5553-b736-466c06d9b19a', 'd403b808-7c8e-5acf-9f1a-6d837b426e2d', '3e36ffbf-e679-5f15-8211-47d3de8698a6', '33b90d3d-6049-55fd-afaa-30dbc76f3b44', '64dc1053-4cad-59b2-87ca-3d119fd8e27b', '13:00:00', true, false, null, null, null, true, false, null),  -- D189
  ('fd4208d2-4943-53af-b306-b8eaa84728c0', 'd403b808-7c8e-5acf-9f1a-6d837b426e2d', '3412ab18-bcb3-5be6-8c03-c720a1918a6a', '5d505259-2426-5721-84e3-93c7c6e6f902', '64dc1053-4cad-59b2-87ca-3d119fd8e27b', null, false, false, null, null, null, false, false, null),  -- D190
  ('d44719f8-ff4a-5ad5-ae69-6f2fab70769a', 'd403b808-7c8e-5acf-9f1a-6d837b426e2d', '39257845-3119-5ecc-a7bf-8e49772a41c0', 'f6cddccd-61bb-566b-bee6-2696e606a109', '64dc1053-4cad-59b2-87ca-3d119fd8e27b', null, false, false, null, null, null, false, false, null),  -- D191
  ('eb680aaa-ad97-5a70-a647-89c357ce177e', 'd403b808-7c8e-5acf-9f1a-6d837b426e2d', 'a83f8d03-a47d-56ae-b515-7f5813fdc51d', '6cc18b26-07be-5c93-9dc8-b25593b7fc0e', '64dc1053-4cad-59b2-87ca-3d119fd8e27b', '13:00:00', true, false, null, null, null, true, false, null),  -- D192
  ('f487f09c-0831-5fc0-a310-63546a6ee44b', 'd403b808-7c8e-5acf-9f1a-6d837b426e2d', '38fa0af5-7b46-5c62-8120-6a0f2134d2a5', '2ff862f7-05dd-5734-a5ba-cd18ddf00129', '64dc1053-4cad-59b2-87ca-3d119fd8e27b', '13:00:00', true, false, null, null, null, false, false, null),  -- D193
  ('619725d5-fb6c-5acf-ab73-0a3aba50a33e', 'd403b808-7c8e-5acf-9f1a-6d837b426e2d', 'd4ad3549-2437-5cc9-a122-8a3552589bfb', '9f85143c-9b4f-5e75-bbb2-8de617174831', '64dc1053-4cad-59b2-87ca-3d119fd8e27b', '13:00:00', true, false, null, null, null, false, false, null),  -- D194
  ('4af289ce-9e9f-5a9f-80bf-07fb030e19c3', 'd403b808-7c8e-5acf-9f1a-6d837b426e2d', 'd4e3975e-028c-5b56-8053-a9489083b93d', '6f595f04-f8c7-597f-a2af-997639379356', '64dc1053-4cad-59b2-87ca-3d119fd8e27b', '13:00:00', true, false, null, null, null, true, false, null),  -- D195
  ('3e730db6-ec9f-59d7-a4cf-140c9a64e18c', 'd403b808-7c8e-5acf-9f1a-6d837b426e2d', '45916471-17e2-509d-b349-5da6e9d2b416', '6b18d666-c3a5-5c33-b5c8-3714d4e3756b', '64dc1053-4cad-59b2-87ca-3d119fd8e27b', '13:00:00', true, false, null, null, null, false, true, null),  -- D196
  ('96a0f813-ac13-5142-af9b-bc16fb998795', 'a78d6231-7a62-50aa-8d1e-e38abc31d011', '3e36ffbf-e679-5f15-8211-47d3de8698a6', '33b90d3d-6049-55fd-afaa-30dbc76f3b44', '64dc1053-4cad-59b2-87ca-3d119fd8e27b', '13:00:00', true, false, null, null, null, true, false, null),  -- D197
  ('e98c4a11-387a-57b1-9b56-b1ee9cd7f831', 'a78d6231-7a62-50aa-8d1e-e38abc31d011', '3412ab18-bcb3-5be6-8c03-c720a1918a6a', '5d505259-2426-5721-84e3-93c7c6e6f902', '64dc1053-4cad-59b2-87ca-3d119fd8e27b', '13:00:00', true, false, null, null, null, true, true, null),  -- D198
  ('860b5662-acac-50c8-9560-192434c610d6', 'a78d6231-7a62-50aa-8d1e-e38abc31d011', '39257845-3119-5ecc-a7bf-8e49772a41c0', 'f6cddccd-61bb-566b-bee6-2696e606a109', '64dc1053-4cad-59b2-87ca-3d119fd8e27b', null, false, false, null, null, null, false, false, null),  -- D199
  ('30b6235b-ede2-5673-a628-cffc45bb8409', 'a78d6231-7a62-50aa-8d1e-e38abc31d011', 'a83f8d03-a47d-56ae-b515-7f5813fdc51d', '6cc18b26-07be-5c93-9dc8-b25593b7fc0e', '64dc1053-4cad-59b2-87ca-3d119fd8e27b', null, false, false, null, null, null, false, false, null),  -- D200
  ('bbac1c8c-0e93-5bb8-a81f-844bbff3dd5e', 'a78d6231-7a62-50aa-8d1e-e38abc31d011', '38fa0af5-7b46-5c62-8120-6a0f2134d2a5', '2ff862f7-05dd-5734-a5ba-cd18ddf00129', '64dc1053-4cad-59b2-87ca-3d119fd8e27b', '13:00:00', true, false, null, null, null, true, true, null),  -- D201
  ('e083bb50-a14a-59a4-a92c-b51125fd4965', 'a78d6231-7a62-50aa-8d1e-e38abc31d011', 'd4ad3549-2437-5cc9-a122-8a3552589bfb', '9f85143c-9b4f-5e75-bbb2-8de617174831', '64dc1053-4cad-59b2-87ca-3d119fd8e27b', null, false, false, null, null, null, false, false, null),  -- D202
  ('48fb0940-b82d-56c2-9ea7-005d5c9e2d90', 'a78d6231-7a62-50aa-8d1e-e38abc31d011', 'd4e3975e-028c-5b56-8053-a9489083b93d', '6f595f04-f8c7-597f-a2af-997639379356', '64dc1053-4cad-59b2-87ca-3d119fd8e27b', '13:00:00', true, false, null, null, null, true, false, null),  -- D203
  ('b3b34d5d-270d-5041-a747-db8e573705e0', 'a78d6231-7a62-50aa-8d1e-e38abc31d011', '45916471-17e2-509d-b349-5da6e9d2b416', '6b18d666-c3a5-5c33-b5c8-3714d4e3756b', '64dc1053-4cad-59b2-87ca-3d119fd8e27b', '13:00:00', true, false, null, null, null, true, true, null),  -- D204
  ('1e9d6a59-0e1e-5920-a397-5c58f95a87d2', 'b48e8b8a-4819-5691-99b1-d8a98266a45e', '3e36ffbf-e679-5f15-8211-47d3de8698a6', '33b90d3d-6049-55fd-afaa-30dbc76f3b44', '64dc1053-4cad-59b2-87ca-3d119fd8e27b', null, false, false, null, null, null, false, false, null),  -- D205
  ('1c2ed5ce-3ab3-5d58-b5d9-a44b75a70dd4', 'b48e8b8a-4819-5691-99b1-d8a98266a45e', '3412ab18-bcb3-5be6-8c03-c720a1918a6a', '5d505259-2426-5721-84e3-93c7c6e6f902', '64dc1053-4cad-59b2-87ca-3d119fd8e27b', '13:00:00', true, false, null, null, null, false, false, null),  -- D206
  ('9a16b435-0f9b-59e3-a92c-dcc07b383577', 'b48e8b8a-4819-5691-99b1-d8a98266a45e', '39257845-3119-5ecc-a7bf-8e49772a41c0', 'f6cddccd-61bb-566b-bee6-2696e606a109', '64dc1053-4cad-59b2-87ca-3d119fd8e27b', '13:00:00', true, false, null, null, null, true, false, null),  -- D207
  ('0bb976e8-b5f8-5f51-b1a7-23a1125691a4', 'b48e8b8a-4819-5691-99b1-d8a98266a45e', 'a83f8d03-a47d-56ae-b515-7f5813fdc51d', '6cc18b26-07be-5c93-9dc8-b25593b7fc0e', '64dc1053-4cad-59b2-87ca-3d119fd8e27b', '13:00:00', true, false, null, null, null, true, false, null),  -- D208
  ('01f791f5-bd9b-56aa-9596-596e951bc4cb', 'b48e8b8a-4819-5691-99b1-d8a98266a45e', '38fa0af5-7b46-5c62-8120-6a0f2134d2a5', '2ff862f7-05dd-5734-a5ba-cd18ddf00129', '64dc1053-4cad-59b2-87ca-3d119fd8e27b', '13:00:00', true, false, null, null, null, true, false, null),  -- D209
  ('cceb01c7-b886-5e87-8d0e-a145ffac3ad4', 'b48e8b8a-4819-5691-99b1-d8a98266a45e', 'd4ad3549-2437-5cc9-a122-8a3552589bfb', '9f85143c-9b4f-5e75-bbb2-8de617174831', '64dc1053-4cad-59b2-87ca-3d119fd8e27b', '13:00:00', true, false, null, null, null, true, false, null),  -- D210
  ('65693e77-6ebc-5633-8d00-71e84053a1db', 'b48e8b8a-4819-5691-99b1-d8a98266a45e', 'd4e3975e-028c-5b56-8053-a9489083b93d', '6f595f04-f8c7-597f-a2af-997639379356', '64dc1053-4cad-59b2-87ca-3d119fd8e27b', '13:00:00', true, false, null, null, null, true, true, null),  -- D211
  ('3cb7b646-fe48-5025-9e21-f9ac75d87ffe', 'b48e8b8a-4819-5691-99b1-d8a98266a45e', '45916471-17e2-509d-b349-5da6e9d2b416', '6b18d666-c3a5-5c33-b5c8-3714d4e3756b', '64dc1053-4cad-59b2-87ca-3d119fd8e27b', '13:00:00', true, false, null, null, null, true, true, null),  -- D212
  ('521df75f-a143-599a-8faa-d10f91a74776', 'ab05283e-07c7-5f79-b2b0-b73a0a3dbfaf', '3e36ffbf-e679-5f15-8211-47d3de8698a6', '33b90d3d-6049-55fd-afaa-30dbc76f3b44', '64dc1053-4cad-59b2-87ca-3d119fd8e27b', '13:00:00', true, false, null, null, null, true, false, null),  -- D213
  ('868a7d52-c453-5b65-b68a-a36956f4aa90', 'ab05283e-07c7-5f79-b2b0-b73a0a3dbfaf', '3412ab18-bcb3-5be6-8c03-c720a1918a6a', '5d505259-2426-5721-84e3-93c7c6e6f902', '64dc1053-4cad-59b2-87ca-3d119fd8e27b', '13:00:00', true, false, null, null, null, true, false, null),  -- D214
  ('380c3aad-44f3-504b-89b1-4c98c4b7eb5e', 'ab05283e-07c7-5f79-b2b0-b73a0a3dbfaf', '39257845-3119-5ecc-a7bf-8e49772a41c0', 'f6cddccd-61bb-566b-bee6-2696e606a109', '64dc1053-4cad-59b2-87ca-3d119fd8e27b', '13:00:00', true, false, null, null, null, false, false, null),  -- D215
  ('e3ca5ecb-3ccb-5771-b3d2-072987d90716', 'ab05283e-07c7-5f79-b2b0-b73a0a3dbfaf', 'a83f8d03-a47d-56ae-b515-7f5813fdc51d', '6cc18b26-07be-5c93-9dc8-b25593b7fc0e', '64dc1053-4cad-59b2-87ca-3d119fd8e27b', '13:00:00', true, false, null, null, null, true, true, null),  -- D216
  ('f1490d8f-744f-50bb-8e04-118a1210caf3', 'ab05283e-07c7-5f79-b2b0-b73a0a3dbfaf', '38fa0af5-7b46-5c62-8120-6a0f2134d2a5', '2ff862f7-05dd-5734-a5ba-cd18ddf00129', '64dc1053-4cad-59b2-87ca-3d119fd8e27b', '13:00:00', true, false, null, null, null, true, true, null),  -- D217
  ('f7a1887c-ab5a-5943-8d19-1b96ca230466', 'ab05283e-07c7-5f79-b2b0-b73a0a3dbfaf', 'd4ad3549-2437-5cc9-a122-8a3552589bfb', '9f85143c-9b4f-5e75-bbb2-8de617174831', '64dc1053-4cad-59b2-87ca-3d119fd8e27b', '13:00:00', true, false, null, null, null, true, false, null),  -- D218
  ('b6103da2-0da5-5c42-b5a6-c536d38f8b44', 'ab05283e-07c7-5f79-b2b0-b73a0a3dbfaf', 'd4e3975e-028c-5b56-8053-a9489083b93d', '6f595f04-f8c7-597f-a2af-997639379356', '64dc1053-4cad-59b2-87ca-3d119fd8e27b', '13:00:00', true, false, null, null, null, true, true, null),  -- D219
  ('de9ebd47-516d-574a-b854-1c3a22a56129', 'ab05283e-07c7-5f79-b2b0-b73a0a3dbfaf', '45916471-17e2-509d-b349-5da6e9d2b416', '6b18d666-c3a5-5c33-b5c8-3714d4e3756b', '64dc1053-4cad-59b2-87ca-3d119fd8e27b', null, false, false, null, null, null, false, false, null),  -- D220
  ('07be4b4b-baef-5ef3-9725-5ff3955ef788', '848adc24-541f-54e3-9f21-b3862a8f3bf1', '3e36ffbf-e679-5f15-8211-47d3de8698a6', '11c78e1b-e2f6-5955-ab01-f5d4bff9267e', 'a0ed32fc-095c-537b-988e-d367cf56dbe3', '13:00:00', true, false, null, null, null, true, false, null),  -- D221
  ('55213ccc-8cfb-543b-b6b0-a1e69e41a035', '848adc24-541f-54e3-9f21-b3862a8f3bf1', '3412ab18-bcb3-5be6-8c03-c720a1918a6a', 'c8642e61-158f-5cb8-92f1-3d1a387c6289', 'a0ed32fc-095c-537b-988e-d367cf56dbe3', '13:00:00', true, false, null, null, null, true, false, null),  -- D222
  ('d0970858-5bef-5ba2-a865-cb9353c6d8c1', '848adc24-541f-54e3-9f21-b3862a8f3bf1', '39257845-3119-5ecc-a7bf-8e49772a41c0', '2db03698-8e6c-5f67-a977-6d155ec73d1c', 'a0ed32fc-095c-537b-988e-d367cf56dbe3', '13:00:00', true, false, null, null, null, false, false, null),  -- D223
  ('f2b3c08f-49f6-5ba1-a8d4-cc99380d8846', '848adc24-541f-54e3-9f21-b3862a8f3bf1', 'a83f8d03-a47d-56ae-b515-7f5813fdc51d', 'a42b1112-6a4c-51a0-a0ff-6aa566269cca', 'a0ed32fc-095c-537b-988e-d367cf56dbe3', '13:00:00', true, false, null, null, null, true, true, null),  -- D224
  ('070c1d84-d9db-5d24-8dd8-e5334e361d80', '848adc24-541f-54e3-9f21-b3862a8f3bf1', '38fa0af5-7b46-5c62-8120-6a0f2134d2a5', '806ddc82-1c00-5b7f-93b5-1c0282076a87', 'a0ed32fc-095c-537b-988e-d367cf56dbe3', '13:00:00', true, false, null, null, null, true, true, null),  -- D225
  ('5b3b03ba-208d-5b44-b923-bec7bcd74308', '848adc24-541f-54e3-9f21-b3862a8f3bf1', 'd4ad3549-2437-5cc9-a122-8a3552589bfb', '3f65c0c2-6201-50b5-9ec3-b83197a70403', 'a0ed32fc-095c-537b-988e-d367cf56dbe3', null, false, false, null, null, null, false, false, null),  -- D226
  ('b7fbd7fa-82b6-5bf5-b2d7-1f1e4bbb8887', '848adc24-541f-54e3-9f21-b3862a8f3bf1', 'd4e3975e-028c-5b56-8053-a9489083b93d', '77bf73bc-38e1-54f1-9ed1-6853ed6cc2e3', 'a0ed32fc-095c-537b-988e-d367cf56dbe3', '13:00:00', true, false, null, null, null, false, true, null),  -- D227
  ('cdd764c3-be86-5f04-b266-46cdcd6aa905', '848adc24-541f-54e3-9f21-b3862a8f3bf1', '45916471-17e2-509d-b349-5da6e9d2b416', 'c16f27af-1c6e-5d2b-8048-008c80449b51', 'a0ed32fc-095c-537b-988e-d367cf56dbe3', '13:00:00', true, false, null, null, null, true, false, null),  -- D228
  ('74ab7aaa-3d9c-59e4-ac54-93b390d2c1d3', 'a57c5df1-f911-511f-baff-cec947f7994b', '3e36ffbf-e679-5f15-8211-47d3de8698a6', '11c78e1b-e2f6-5955-ab01-f5d4bff9267e', 'a0ed32fc-095c-537b-988e-d367cf56dbe3', null, false, false, null, null, null, false, false, null),  -- D229
  ('74b6494a-7965-5118-a7ab-8ba30c0c9ffb', 'a57c5df1-f911-511f-baff-cec947f7994b', '3412ab18-bcb3-5be6-8c03-c720a1918a6a', 'c8642e61-158f-5cb8-92f1-3d1a387c6289', 'a0ed32fc-095c-537b-988e-d367cf56dbe3', '13:00:00', true, false, null, null, null, true, false, null),  -- D230
  ('4d6fdeaf-b31b-5351-a040-5b74379ffa43', 'a57c5df1-f911-511f-baff-cec947f7994b', '39257845-3119-5ecc-a7bf-8e49772a41c0', '2db03698-8e6c-5f67-a977-6d155ec73d1c', 'a0ed32fc-095c-537b-988e-d367cf56dbe3', null, false, false, null, null, null, false, false, null),  -- D231
  ('f723bfd5-6b0a-5846-929c-75a5be5b3787', 'a57c5df1-f911-511f-baff-cec947f7994b', 'a83f8d03-a47d-56ae-b515-7f5813fdc51d', 'a42b1112-6a4c-51a0-a0ff-6aa566269cca', 'a0ed32fc-095c-537b-988e-d367cf56dbe3', '13:00:00', true, false, null, null, null, true, true, null),  -- D232
  ('ebc1a3bb-6826-594a-a5d9-f6b329865f82', 'a57c5df1-f911-511f-baff-cec947f7994b', '38fa0af5-7b46-5c62-8120-6a0f2134d2a5', '806ddc82-1c00-5b7f-93b5-1c0282076a87', 'a0ed32fc-095c-537b-988e-d367cf56dbe3', '13:00:00', true, false, null, null, null, true, false, null),  -- D233
  ('cd5e0139-e783-5165-8a40-33c0e04b7356', 'a57c5df1-f911-511f-baff-cec947f7994b', 'd4ad3549-2437-5cc9-a122-8a3552589bfb', '3f65c0c2-6201-50b5-9ec3-b83197a70403', 'a0ed32fc-095c-537b-988e-d367cf56dbe3', '13:00:00', true, false, null, null, null, true, true, null),  -- D234
  ('27c0ee85-312b-515f-ba1f-144ee96688d8', 'a57c5df1-f911-511f-baff-cec947f7994b', 'd4e3975e-028c-5b56-8053-a9489083b93d', '77bf73bc-38e1-54f1-9ed1-6853ed6cc2e3', 'a0ed32fc-095c-537b-988e-d367cf56dbe3', '13:00:00', true, false, null, null, null, true, false, null),  -- D235
  ('0be97413-5a09-55a1-acc1-bc498f94c824', 'a57c5df1-f911-511f-baff-cec947f7994b', '45916471-17e2-509d-b349-5da6e9d2b416', 'c16f27af-1c6e-5d2b-8048-008c80449b51', 'a0ed32fc-095c-537b-988e-d367cf56dbe3', '13:00:00', true, false, null, null, null, false, false, null),  -- D236
  ('92a6e08f-5bd8-5fc7-87bf-5912880c20c1', '15962f42-4200-553d-b33c-e53c10d00325', '3e36ffbf-e679-5f15-8211-47d3de8698a6', '11c78e1b-e2f6-5955-ab01-f5d4bff9267e', 'a0ed32fc-095c-537b-988e-d367cf56dbe3', '13:00:00', true, false, null, null, null, true, false, null),  -- D237
  ('e0235271-1406-5139-ab17-f5e8c657e8a4', '15962f42-4200-553d-b33c-e53c10d00325', '3412ab18-bcb3-5be6-8c03-c720a1918a6a', 'c8642e61-158f-5cb8-92f1-3d1a387c6289', 'a0ed32fc-095c-537b-988e-d367cf56dbe3', '13:00:00', true, false, null, null, null, true, false, null),  -- D238
  ('d7770f47-45da-506f-b293-f51e3518b729', '15962f42-4200-553d-b33c-e53c10d00325', '39257845-3119-5ecc-a7bf-8e49772a41c0', '2db03698-8e6c-5f67-a977-6d155ec73d1c', 'a0ed32fc-095c-537b-988e-d367cf56dbe3', null, false, false, null, null, null, false, false, null),  -- D239
  ('0a6172e8-8428-5da3-bbc3-38c624e3c084', '15962f42-4200-553d-b33c-e53c10d00325', 'a83f8d03-a47d-56ae-b515-7f5813fdc51d', 'a42b1112-6a4c-51a0-a0ff-6aa566269cca', 'a0ed32fc-095c-537b-988e-d367cf56dbe3', '13:00:00', true, false, null, null, null, true, false, null),  -- D240
  ('05a7d1be-b785-5d5f-9b8d-2391e57453a4', '15962f42-4200-553d-b33c-e53c10d00325', '38fa0af5-7b46-5c62-8120-6a0f2134d2a5', '806ddc82-1c00-5b7f-93b5-1c0282076a87', 'a0ed32fc-095c-537b-988e-d367cf56dbe3', '13:00:00', true, false, null, null, null, true, true, null),  -- D241
  ('3651f543-0037-52f5-8cba-f7d14a5fb53b', '15962f42-4200-553d-b33c-e53c10d00325', 'd4ad3549-2437-5cc9-a122-8a3552589bfb', '3f65c0c2-6201-50b5-9ec3-b83197a70403', 'a0ed32fc-095c-537b-988e-d367cf56dbe3', '13:00:00', true, false, null, null, null, true, false, null),  -- D242
  ('7cf4ac38-2d57-581c-bcd9-8169600192e5', '15962f42-4200-553d-b33c-e53c10d00325', 'd4e3975e-028c-5b56-8053-a9489083b93d', '77bf73bc-38e1-54f1-9ed1-6853ed6cc2e3', 'a0ed32fc-095c-537b-988e-d367cf56dbe3', '13:00:00', true, false, null, null, null, true, true, null),  -- D243
  ('04f94527-9158-5e8d-89cc-6c60f5e07bec', '15962f42-4200-553d-b33c-e53c10d00325', '45916471-17e2-509d-b349-5da6e9d2b416', 'c16f27af-1c6e-5d2b-8048-008c80449b51', 'a0ed32fc-095c-537b-988e-d367cf56dbe3', '13:00:00', true, false, null, null, null, true, true, null),  -- D244
  ('19df24fe-d3ea-527d-9587-7ad127374908', 'ef511c78-ae56-5a68-b827-285ad9a81671', '3e36ffbf-e679-5f15-8211-47d3de8698a6', '11c78e1b-e2f6-5955-ab01-f5d4bff9267e', '97e4020d-8b73-5492-9e8d-787bf1202500', '13:00:00', true, false, null, null, null, true, false, null),  -- D245
  ('67727e13-d40f-59f6-b440-b2f45f8f7945', 'ef511c78-ae56-5a68-b827-285ad9a81671', '3412ab18-bcb3-5be6-8c03-c720a1918a6a', 'c8642e61-158f-5cb8-92f1-3d1a387c6289', '97e4020d-8b73-5492-9e8d-787bf1202500', '13:00:00', true, false, null, null, null, true, false, null),  -- D246
  ('1cf735da-b784-53de-a97f-3e114bfd1163', 'ef511c78-ae56-5a68-b827-285ad9a81671', '39257845-3119-5ecc-a7bf-8e49772a41c0', '2db03698-8e6c-5f67-a977-6d155ec73d1c', '97e4020d-8b73-5492-9e8d-787bf1202500', null, false, false, null, null, null, false, false, null),  -- D247
  ('632fa11b-7989-5be7-8dba-7b17581e2177', 'ef511c78-ae56-5a68-b827-285ad9a81671', 'a83f8d03-a47d-56ae-b515-7f5813fdc51d', 'a42b1112-6a4c-51a0-a0ff-6aa566269cca', '97e4020d-8b73-5492-9e8d-787bf1202500', '13:00:00', true, false, null, null, null, false, false, null),  -- D248
  ('efa83c58-c80c-5b74-a0bd-b8b46224c1d3', 'ef511c78-ae56-5a68-b827-285ad9a81671', '38fa0af5-7b46-5c62-8120-6a0f2134d2a5', '806ddc82-1c00-5b7f-93b5-1c0282076a87', '97e4020d-8b73-5492-9e8d-787bf1202500', '13:00:00', true, false, null, null, null, false, true, null),  -- D249
  ('827c8e26-35d6-5625-a5e3-0ca007280d28', 'ef511c78-ae56-5a68-b827-285ad9a81671', 'd4ad3549-2437-5cc9-a122-8a3552589bfb', '3f65c0c2-6201-50b5-9ec3-b83197a70403', '97e4020d-8b73-5492-9e8d-787bf1202500', '13:00:00', true, false, null, null, null, true, false, null),  -- D250
  ('3190ce73-f716-54ac-9845-3fd0aa3a87c0', 'ef511c78-ae56-5a68-b827-285ad9a81671', 'd4e3975e-028c-5b56-8053-a9489083b93d', '77bf73bc-38e1-54f1-9ed1-6853ed6cc2e3', '97e4020d-8b73-5492-9e8d-787bf1202500', '13:00:00', true, false, null, null, null, true, true, null),  -- D251
  ('70104077-da5f-5b2d-91ef-a1a4c278c42b', 'ef511c78-ae56-5a68-b827-285ad9a81671', '45916471-17e2-509d-b349-5da6e9d2b416', 'c16f27af-1c6e-5d2b-8048-008c80449b51', '97e4020d-8b73-5492-9e8d-787bf1202500', '13:00:00', true, false, null, null, null, false, true, null),  -- D252
  ('c5918cc9-7407-51c1-a168-d6ea62ff0302', '231efa3a-ac6b-5b94-99e7-0ec1a781a35a', '3e36ffbf-e679-5f15-8211-47d3de8698a6', '11c78e1b-e2f6-5955-ab01-f5d4bff9267e', '97e4020d-8b73-5492-9e8d-787bf1202500', '13:00:00', true, false, null, null, null, true, false, null),  -- D253
  ('0a27b59d-b578-545a-afd7-a536284abccf', '231efa3a-ac6b-5b94-99e7-0ec1a781a35a', '3412ab18-bcb3-5be6-8c03-c720a1918a6a', 'c8642e61-158f-5cb8-92f1-3d1a387c6289', '97e4020d-8b73-5492-9e8d-787bf1202500', '13:00:00', true, false, null, null, null, true, false, null),  -- D254
  ('5da75cc4-33fa-5e83-9427-ca4b002a915e', '231efa3a-ac6b-5b94-99e7-0ec1a781a35a', '39257845-3119-5ecc-a7bf-8e49772a41c0', '2db03698-8e6c-5f67-a977-6d155ec73d1c', '97e4020d-8b73-5492-9e8d-787bf1202500', '13:00:00', true, false, null, null, null, true, false, null),  -- D255
  ('498f7189-4c2b-532c-adb4-d5ff27ab3b89', '231efa3a-ac6b-5b94-99e7-0ec1a781a35a', 'a83f8d03-a47d-56ae-b515-7f5813fdc51d', 'a42b1112-6a4c-51a0-a0ff-6aa566269cca', '97e4020d-8b73-5492-9e8d-787bf1202500', '13:00:00', true, false, null, null, null, true, false, null),  -- D256
  ('ba33cc33-bcc6-530e-94ab-978168bb5554', '231efa3a-ac6b-5b94-99e7-0ec1a781a35a', '38fa0af5-7b46-5c62-8120-6a0f2134d2a5', '806ddc82-1c00-5b7f-93b5-1c0282076a87', '97e4020d-8b73-5492-9e8d-787bf1202500', '13:00:00', true, false, null, null, null, true, false, null),  -- D257
  ('98c0c1ad-74af-5d67-a6f4-110ec1112f83', '231efa3a-ac6b-5b94-99e7-0ec1a781a35a', 'd4ad3549-2437-5cc9-a122-8a3552589bfb', '3f65c0c2-6201-50b5-9ec3-b83197a70403', '97e4020d-8b73-5492-9e8d-787bf1202500', '13:00:00', true, false, null, null, null, true, false, null),  -- D258
  ('a1fe77f2-2dec-5ce9-9f0f-b694f87d95c4', '231efa3a-ac6b-5b94-99e7-0ec1a781a35a', 'd4e3975e-028c-5b56-8053-a9489083b93d', '77bf73bc-38e1-54f1-9ed1-6853ed6cc2e3', '97e4020d-8b73-5492-9e8d-787bf1202500', '13:00:00', true, false, null, null, null, false, true, null),  -- D259
  ('3a148d67-9a6d-5e47-8f87-1cd2fdcdf6ba', '231efa3a-ac6b-5b94-99e7-0ec1a781a35a', '45916471-17e2-509d-b349-5da6e9d2b416', 'c16f27af-1c6e-5d2b-8048-008c80449b51', '97e4020d-8b73-5492-9e8d-787bf1202500', '13:00:00', true, false, null, null, null, false, false, null),  -- D260
  ('5541af1b-5b6f-5735-8653-675f2ac953dc', '2927ffb9-3fb1-5805-8409-91c4fbf97e19', '3e36ffbf-e679-5f15-8211-47d3de8698a6', '11c78e1b-e2f6-5955-ab01-f5d4bff9267e', '97e4020d-8b73-5492-9e8d-787bf1202500', '13:00:00', true, false, null, null, null, true, false, null),  -- D261
  ('14ff6bea-7de9-5338-b7af-1c76583abd4e', '2927ffb9-3fb1-5805-8409-91c4fbf97e19', '3412ab18-bcb3-5be6-8c03-c720a1918a6a', 'c8642e61-158f-5cb8-92f1-3d1a387c6289', '97e4020d-8b73-5492-9e8d-787bf1202500', '13:00:00', true, false, null, null, null, true, true, null),  -- D262
  ('72db1148-1770-5a35-bad7-4c145d2916d2', '2927ffb9-3fb1-5805-8409-91c4fbf97e19', '39257845-3119-5ecc-a7bf-8e49772a41c0', '2db03698-8e6c-5f67-a977-6d155ec73d1c', '97e4020d-8b73-5492-9e8d-787bf1202500', '13:00:00', true, false, null, null, null, true, true, null),  -- D263
  ('90f55c59-8b4a-5c9e-b436-7f238101dceb', '2927ffb9-3fb1-5805-8409-91c4fbf97e19', 'a83f8d03-a47d-56ae-b515-7f5813fdc51d', 'a42b1112-6a4c-51a0-a0ff-6aa566269cca', '97e4020d-8b73-5492-9e8d-787bf1202500', null, false, false, null, null, null, false, false, null),  -- D264
  ('64b99538-176e-535d-ad85-2649e930e621', '2927ffb9-3fb1-5805-8409-91c4fbf97e19', '38fa0af5-7b46-5c62-8120-6a0f2134d2a5', '806ddc82-1c00-5b7f-93b5-1c0282076a87', '97e4020d-8b73-5492-9e8d-787bf1202500', '13:00:00', true, false, null, null, null, false, false, null),  -- D265
  ('07ecbdfb-78d4-57bf-9d3e-aefb2f94f5c8', '2927ffb9-3fb1-5805-8409-91c4fbf97e19', 'd4ad3549-2437-5cc9-a122-8a3552589bfb', '3f65c0c2-6201-50b5-9ec3-b83197a70403', '97e4020d-8b73-5492-9e8d-787bf1202500', '13:00:00', true, false, null, null, null, true, true, null),  -- D266
  ('396fbf34-58de-5711-b62b-afcb4639118b', '2927ffb9-3fb1-5805-8409-91c4fbf97e19', 'd4e3975e-028c-5b56-8053-a9489083b93d', '77bf73bc-38e1-54f1-9ed1-6853ed6cc2e3', '97e4020d-8b73-5492-9e8d-787bf1202500', '13:00:00', true, false, null, null, null, false, true, null),  -- D267
  ('a633d679-e0bb-5bac-8b6e-9bf97e1cb1e4', '2927ffb9-3fb1-5805-8409-91c4fbf97e19', '45916471-17e2-509d-b349-5da6e9d2b416', 'c16f27af-1c6e-5d2b-8048-008c80449b51', '97e4020d-8b73-5492-9e8d-787bf1202500', '13:00:00', true, false, null, null, null, true, false, null)  -- D268
;

-- control_salidas (2)
insert into public.control_salidas ("id", "fk_desempeno", "fk_alumno", "salida_clase", "motivo", "otro_motivo", "vuelta_clase", "notas") values
  ('785abdcf-c751-5421-b318-8fdaae8e0f3e', '701c2735-ee6e-5738-9045-f0cb1bdd38cb', '0d952944-78ee-5108-b249-93c72fc8bb5b', '13:40:00', 'Baño', null, '13:55:00', null),  -- CS1
  ('230b853a-09b1-534e-91c5-b6eb121f8617', '380c3aad-44f3-504b-89b1-4c98c4b7eb5e', '39257845-3119-5ecc-a7bf-8e49772a41c0', '13:50:00', 'Fotocopias', null, '14:05:00', null)  -- CS2
;

-- mensajes_potenciales (3)
insert into public.mensajes_potenciales ("id", "fk_curso", "fk_personal", "fecha", "mensaje") values
  ('40c1bafa-71f4-5700-9840-6aa24a1b3a13', 'd5383f86-c80e-52a4-936c-12eb3d1f338a', 'e438168c-e8a2-5556-a9dc-4463b2e1e824', '2026-09-24', 'Sres. padres/madres: el próximo viernes 30 de octubre se realizará la visita al Museo Carlos Ameghino. Necesitamos que firme esta nota si autoriza que su hijo/a realice la visita.'),  -- Mensajes1
  ('17f885f5-7a47-5f1f-92a9-6aea73035b38', 'fdf71589-51de-5758-87bc-b5e33d24ddb1', '2e2b1053-e6d0-5723-a32e-ec40e38195aa', '2026-08-05', 'Se recuerda a las familias que el horario de salida los días viernes será a las 17:30 hs por reunión de personal docente.'),  -- Mensajes2
  ('763dbb10-c2b0-5d82-b44f-a9306a786c37', '2fa5ebd4-fba6-5500-a762-298c2bcd373d', 'f3563d07-1a0d-5c97-9727-7790e7495577', '2026-09-01', 'Se convoca a una reunión informativa sobre orientación vocacional para las familias de 5° año, el martes 8/9 a las 18:00 hs en el SUM.')  -- Mensajes3
;

-- mensaje_familia_tutor (6)
insert into public.mensaje_familia_tutor ("id", "fk_mensaje", "fk_alumno", "fk_matricula", "persona_autoriza", "firmado", "fecha_firma", "medio") values
  ('a0c575e7-a4b7-5b1c-9f7f-9d4f8763e6f5', '40c1bafa-71f4-5700-9840-6aa24a1b3a13', '01269d39-751a-5ece-8def-637bb7c61396', 'cf7e05e8-8f66-58f1-9773-ff54a87da7bd', null, false, null, null),  -- MensFam_Tut1
  ('f0df24e9-3076-5a4a-9600-ed9c6ed4bf88', '40c1bafa-71f4-5700-9840-6aa24a1b3a13', '0d952944-78ee-5108-b249-93c72fc8bb5b', '33333885-c06a-5d2f-bd64-35765fbff76f', 'Madre', true, '2026-09-25', 'Email'),  -- MensFam_Tut2
  ('34930f67-7dfb-59c8-9355-d7909ceed686', '40c1bafa-71f4-5700-9840-6aa24a1b3a13', 'efe67347-a336-5d98-a6e6-418e5d45d10f', 'd417ff6d-3f81-5484-8fbb-59ae3fe92efd', 'Padre', true, '2026-09-26', 'Impreso'),  -- MensFam_Tut3
  ('859d9a01-8ee3-57f0-9697-37c34b00e2eb', '40c1bafa-71f4-5700-9840-6aa24a1b3a13', '2087a481-dd22-5fbc-95aa-9d33a0efdc4c', '14a90784-c358-5158-a165-373a9abc7a8d', 'Madre', true, '2026-09-25', 'Email'),  -- MensFam_Tut4
  ('f9a54390-1c37-5b48-9c3d-a0f1026bb434', '40c1bafa-71f4-5700-9840-6aa24a1b3a13', '9657455a-09dd-5252-9950-e27c0b589e42', 'e275fa5a-b532-55e2-afc8-1bc048eccd17', null, false, null, null),  -- MensFam_Tut5
  ('4a9ba829-8409-5118-824c-86882af4c15b', '40c1bafa-71f4-5700-9840-6aa24a1b3a13', 'aaadc7cc-d05b-5347-a7ec-691d34686658', '77250258-935b-5762-ae1e-4bb674954436', null, false, null, null)  -- MensFam_Tut6
;

-- informes (4)
insert into public.informes ("id", "fk_alumno", "fk_curso", "fk_materia", "fk_trayectoria", "fecha_generacion", "pct_asistencia", "pct_trabajo", "pct_participacion", "informe_cualitativo") values
  ('71682411-e8f0-5993-b731-460aacd7246b', '2087a481-dd22-5fbc-95aa-9d33a0efdc4c', 'd5383f86-c80e-52a4-936c-12eb3d1f338a', '2ebfc96c-69ed-506b-94d6-e2a4704bb6cb', null, '2026-09-20', 75.0, 100.0, 66.7, 'Se destaca su compromiso en la elaboración y presentación de las actividades propuestas.'),  -- Inf1
  ('58832470-8e97-5dd1-b4ae-03a4365fee99', '01269d39-751a-5ece-8def-637bb7c61396', 'd5383f86-c80e-52a4-936c-12eb3d1f338a', '2ebfc96c-69ed-506b-94d6-e2a4704bb6cb', null, '2026-09-20', 0.0, 0.0, 0.0, 'Falta compromiso en la elaboración y presentación de las actividades. No avanza en la construcción de los saberes propuestos. No participa en clase.'),  -- Inf2
  ('183c8788-1735-5e08-9f51-660c26b6de31', '2087a481-dd22-5fbc-95aa-9d33a0efdc4c', 'd5383f86-c80e-52a4-936c-12eb3d1f338a', null, '0ca70462-253c-53f9-ad6f-eea5aa8b44c5', '2026-09-20', 76.9, 90.0, 50.0, null),  -- Inf3
  ('dd32b920-5566-5a83-a858-76ed6b8a9fa2', '01269d39-751a-5ece-8def-637bb7c61396', 'd5383f86-c80e-52a4-936c-12eb3d1f338a', null, 'b1982930-df52-515a-aa34-daecec9808cf', '2026-09-20', 0.0, 0.0, 0.0, null)  -- Inf4
;

-- =====================================================================
-- Casos de la migración 09 (trayectorias, regularización, pases, SAGE)
-- =====================================================================

-- 1) Regularización: A202 adeuda 1° de Ciencia y Tecnología (2025). En 2026, cursando 2°2°,
--    desaprueba la 1ª instancia (mayo) y aprueba la 2ª (septiembre) → 1° queda aprobada.
insert into public.instancia_regularizacion ("id", "fk_trayectoria", "fecha", "contenidos", "guia_entregada_en", "guia_devuelta_en", "defensa_fecha", "resultado", "nota", "observaciones", "fk_registrado_por") values
  ('3c9d1f20-6b7e-4a51-8c2d-1e0f9a8b7c61', 'a0a548d9-c241-54c9-8991-5b00f86a5776', '2026-05-20', 'Célula, niveles de organización, método científico.', '2026-05-06', '2026-05-13', '2026-05-20', 'desaprobado', null, 'No pudo explicar los niveles de organización en la defensa.', '1d95c03c-ee61-50dd-95e2-3873e4e9da0a'),  -- InstReg1
  ('3c9d1f20-6b7e-4a51-8c2d-1e0f9a8b7c62', 'a0a548d9-c241-54c9-8991-5b00f86a5776', '2026-09-15', 'Célula, niveles de organización, método científico.', '2026-09-01', '2026-09-08', '2026-09-15', 'aprobado', 8, null, '1d95c03c-ee61-50dd-95e2-3873e4e9da0a')  -- InstReg2
;
insert into public.instancia_docente ("fk_instancia", "fk_personal", "responsable") values
  ('3c9d1f20-6b7e-4a51-8c2d-1e0f9a8b7c61', '1d95c03c-ee61-50dd-95e2-3873e4e9da0a', true),   -- P4
  ('3c9d1f20-6b7e-4a51-8c2d-1e0f9a8b7c62', '1d95c03c-ee61-50dd-95e2-3873e4e9da0a', true),   -- P4
  ('3c9d1f20-6b7e-4a51-8c2d-1e0f9a8b7c62', '2da92f9e-3fcc-569f-9e19-32adbe25bd53', false)   -- P2 participó
;

-- 2) Pase: A207 llegó en 2026 desde otra escuela con 1° de Ciencia y Tecnología aprobado.
select public.cargar_trayectorias_externas(
  '48a8fc8a-2340-5b0d-bbbd-b00768745008', 'Ciencia y Tecnologia', 1::smallint, 1::smallint,
  'aprobada', 'pase', 'ESRN N° 12 (pase)', '2025-12-12');

-- 3) Egresada con título por FinEs: alumna ficticia que egresó sin título en 2024 y
--    aprobó de 1° a 5° por el Plan FinEs en 2026 (cargado por el admin, en orden).
insert into public.alumnos ("id", "dni", "apellido", "nombre", "email_personal", "activo", "observaciones_generales", "fecha_egreso") values
  ('9e8d7c6b-5a49-4382-9170-6f5e4d3c2b1a', '39111222', 'QUIROGA', 'Lucia Belen', null, false, 'Egresó en 2024 adeudando Ciencia y Tecnología; aprobó por FinEs en 2026.', '2024-12-13')  -- A401
;
select public.cargar_trayectorias_externas(
  '9e8d7c6b-5a49-4382-9170-6f5e4d3c2b1a', 'Ciencia y Tecnologia', 1::smallint, 5::smallint,
  'aprobada', 'externa', 'Plan FinEs 2026', '2026-06-30');

-- 4) Forzado por SAGE: a A304 le cargaron 4° de Ciencia y Tecnología como aprobado en SAGE
--    por error. SAGE manda: se fuerza 4° y quedan aprobados también 1° a 3°.
select public.forzar_por_sage(
  'a83f8d03-a47d-56ae-b515-7f5813fdc51d', 'Ciencia y Tecnologia', 4::smallint,
  'Aprobado en SAGE por error (carga del 2026-03-10). SAGE manda: se replica en la app.');

-- 5) Cuatrimestres aprobados (migración 14) en Ciencia y Tecnología de 1°2° Tarde 2026:
--    ARAYA, MANRIQUEZ y ABDALA aprobaron el 1° cuatrimestre de Biología y de TTC
--    (→ 1° cuatrimestre del área aprobado). MANRIQUEZ también aprobó el 2° de las dos.
update public.trayectoria_materia tm
   set primer_cuat_aprobado = '2026-07-08'
  from public.trayectoria t
 where tm.fk_trayectoria = t.id
   and t.fk_curso = 'd5383f86-c80e-52a4-936c-12eb3d1f338a' and t.area = 'Ciencia y Tecnologia'
   and t.fk_alumno in ('0d952944-78ee-5108-b249-93c72fc8bb5b',   -- A102 ARAYA
                       '2087a481-dd22-5fbc-95aa-9d33a0efdc4c',   -- A104 MANRIQUEZ
                       '9657455a-09dd-5252-9950-e27c0b589e42');  -- A107 ABDALA
update public.trayectoria_materia tm
   set segundo_cuat_aprobado = '2026-11-20', aprobada = true, fecha_aprobacion_materia = '2026-11-20'
  from public.trayectoria t
 where tm.fk_trayectoria = t.id
   and t.fk_curso = 'd5383f86-c80e-52a4-936c-12eb3d1f338a' and t.area = 'Ciencia y Tecnologia'
   and t.fk_alumno = '2087a481-dd22-5fbc-95aa-9d33a0efdc4c';     -- A104 MANRIQUEZ

-- =====================================================================
-- Usuarios de prueba de Supabase Auth (migración 10) · SOLO DESARROLLO LOCAL
-- =====================================================================
-- Un usuario por cada fila de personal, con su email y la contraseña
--   gestor2026
-- El id del usuario de Auth es el mismo uuid que su fila de personal (solo para
-- que el seed sea simple). Los campos *_token van como '' porque el servicio de
-- login de Supabase falla si quedan en null.
insert into auth.users (
  instance_id, id, aud, role, email, encrypted_password, email_confirmed_at,
  raw_app_meta_data, raw_user_meta_data, created_at, updated_at,
  confirmation_token, recovery_token, email_change_token_new, email_change
)
select '00000000-0000-0000-0000-000000000000', p.id, 'authenticated', 'authenticated',
       p.email, extensions.crypt('gestor2026', extensions.gen_salt('bf')), now(),
       '{"provider":"email","providers":["email"]}'::jsonb, '{}'::jsonb, now(), now(),
       '', '', '', ''
  from public.personal p
 where p.email is not null;

insert into auth.identities (
  id, user_id, provider_id, identity_data, provider, last_sign_in_at, created_at, updated_at
)
select gen_random_uuid(), p.id, p.id::text,
       jsonb_build_object('sub', p.id::text, 'email', p.email, 'email_verified', true),
       'email', now(), now(), now()
  from public.personal p
 where p.email is not null;

update public.personal set auth_user_id = id where email is not null;

-- Los inserts del seed dispararon la auditoría: se limpia para que la bitácora
-- empiece vacía y solo refleje cambios reales hechos a partir de ahora.
truncate table public.audit_log restart identity;

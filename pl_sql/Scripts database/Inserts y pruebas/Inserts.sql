-- ### Estados de usuario ###
INSERT INTO usuario_estados (nombre) VALUES ('Activo');
INSERT INTO usuario_estados (nombre) VALUES ('Inactivo');
-- ### Estados de asistencia ###
INSERT INTO asistencia_estados (nombre) VALUES ('Puntual');
INSERT INTO asistencia_estados (nombre) VALUES ('Tardanza');
INSERT INTO asistencia_estados (nombre) VALUES ('Entrada puntual, salida temprana');
INSERT INTO asistencia_estados (nombre) VALUES ('Tardanza y salida temprana');
INSERT INTO asistencia_estados (nombre) VALUES ('Ausente');
INSERT INTO asistencia_estados (nombre) VALUES ('Entrada puntual');
INSERT INTO asistencia_estados (nombre) VALUES ('Fuera de jornada');
-- ### Estados de justificacion ###
INSERT INTO justificacion_estados (nombre) VALUES ('Pendiente');
INSERT INTO justificacion_estados (nombre) VALUES ('Aprobado');
INSERT INTO justificacion_estados (nombre) VALUES ('Rechazado');
-- ### Tipos de Justificacion ###
INSERT INTO tipo_justificacion (nombre) VALUES ('Tardanza');
INSERT INTO tipo_justificacion (nombre) VALUES ('Ausencia');  
-- ### Roles ###
INSERT INTO roles (nombre) VALUES ('ADMIN');
INSERT INTO roles (nombre) VALUES ('EMPLEADO');
-- ### Configuraciones ###
INSERT INTO configuraciones (clave, valor, tipo) VALUES ('tolerancia_tardanza_minutos', '10', 'NUMBER');

-- ### Festivos ###
INSERT INTO festivos (dia, mes, mca_repetible, fecha_efecto, descripcion) VALUES (25, 12, 'S', SYSDATE, 'Navidad');
INSERT INTO festivos (dia, mes, mca_repetible, fecha_efecto, descripcion) VALUES (1, 1, 'S', SYSDATE, 'Año Nuevo');
INSERT INTO festivos (dia, mes, mca_repetible, fecha_efecto, descripcion) VALUES (28, 6, 'S', SYSDATE, 'Fiestas patrias');
INSERT INTO festivos (dia, mes, mca_repetible, fecha_efecto, descripcion) VALUES (29, 6, 'S', SYSDATE, 'Fiestas patrias');
--INSERT INTO festivos (dia, mes, mca_repetible, fecha_efecto, descripcion) VALUES (16, 8, 'N', TO_DATE('16/08/2024', 'DD/MM/YYYY'), 'Dia libre para toda la empresa 1'); 
-- ### Insert de empleados de prueba ### 
INSERT INTO empleados (nombre, apellido_paterno, apellido_materno, dni, fecha_incorporacion) VALUES ('Juan', 'Perez', 'Gallardo', '11223344', TO_DATE('12/12/2024', 'DD/MM/YYYY'));
INSERT INTO empleados (nombre, apellido_paterno, apellido_materno, dni, fecha_incorporacion) VALUES ('Maria', 'Lopez', 'Ramirez', '22334455', TO_DATE('15/01/2023', 'DD/MM/YYYY'));
INSERT INTO empleados (nombre, apellido_paterno, apellido_materno, dni, fecha_incorporacion) VALUES ('Carlos', 'Sanchez', 'Torres', '33445566', TO_DATE('20/03/2022', 'DD/MM/YYYY'));
INSERT INTO empleados (nombre, apellido_paterno, apellido_materno, dni, fecha_incorporacion) VALUES ('Ana', 'Gomez', 'Vargas', '44556677', TO_DATE('05/06/2021', 'DD/MM/YYYY'));
INSERT INTO empleados (nombre, apellido_paterno, apellido_materno, dni, fecha_incorporacion) VALUES ('Horacio', 'Zamora', 'Huayamares', '55667788', TO_DATE('10/10/2025', 'DD/MM/YYYY'));
-- ## Insert de horarios de prueba ###
INSERT INTO horarios (nombre) VALUES ('L-V Estándar (8:00-17:00)');
INSERT INTO horarios (nombre) VALUES ('L-S Intensivo (9:00-18:30)');
-- ## Insert de detalle de horarios de prueba ### 
-- horario 1: L-V Estándar (8:00-17:00)
INSERT INTO horario_detalle (id_horario, dia_semana, hora_entrada, hora_salida) VALUES (1, 2, TO_DATE('08:00', 'HH24:MI'), TO_DATE('17:00', 'HH24:MI')); -- Lunes 
INSERT INTO horario_detalle (id_horario, dia_semana, hora_entrada, hora_salida) VALUES (1, 3, TO_DATE('08:00', 'HH24:MI'), TO_DATE('17:00', 'HH24:MI')); -- Martes
INSERT INTO horario_detalle (id_horario, dia_semana, hora_entrada, hora_salida) VALUES (1, 4, TO_DATE('08:00', 'HH24:MI'), TO_DATE('17:00', 'HH24:MI')); -- Miércoles 
INSERT INTO horario_detalle (id_horario, dia_semana, hora_entrada, hora_salida) VALUES (1, 5, TO_DATE('08:00', 'HH24:MI'), TO_DATE('17:00', 'HH24:MI')); -- Jueves
INSERT INTO horario_detalle (id_horario, dia_semana, hora_entrada, hora_salida) VALUES (1, 6, TO_DATE('08:00', 'HH24:MI'), TO_DATE('17:00', 'HH24:MI')); -- Viernes
-- horario 2: L-S Intensivo (9:00-18:30)
INSERT INTO horario_detalle (id_horario, dia_semana, hora_entrada, hora_salida) VALUES (2, 2, TO_DATE('09:00', 'HH24:MI'), TO_DATE('18:30', 'HH24:MI')); -- Lunes
INSERT INTO horario_detalle (id_horario, dia_semana, hora_entrada, hora_salida) VALUES (2, 3, TO_DATE('09:00', 'HH24:MI'), TO_DATE('18:30', 'HH24:MI')); -- Martes
INSERT INTO horario_detalle (id_horario, dia_semana, hora_entrada, hora_salida) VALUES (2, 4, TO_DATE('09:00', 'HH24:MI'), TO_DATE('18:30', 'HH24:MI')); -- Miercoles
INSERT INTO horario_detalle (id_horario, dia_semana, hora_entrada, hora_salida) VALUES (2, 5, TO_DATE('09:00', 'HH24:MI'), TO_DATE('18:30', 'HH24:MI')); -- Jueves
INSERT INTO horario_detalle (id_horario, dia_semana, hora_entrada, hora_salida) VALUES (2, 6, TO_DATE('09:00', 'HH24:MI'), TO_DATE('18:30', 'HH24:MI')); -- Viernes
INSERT INTO horario_detalle (id_horario, dia_semana, hora_entrada, hora_salida) VALUES (2, 7, TO_DATE('09:00', 'HH24:MI'), TO_DATE('18:30', 'HH24:MI')); -- Sábado
-- ### Asignacion de horarios a empleados de prueba ###
INSERT INTO horario_empleados (id_empleado, id_horario) VALUES (1, 1); -- Juan Perez - L-V Estándar (8:00-17:00)
INSERT INTO horario_empleados (id_empleado, id_horario) VALUES (2, 2); -- Maria Lopez - L-S Intensivo (9:00-18:30)
INSERT INTO horario_empleados (id_empleado, id_horario) VALUES (3, 1); -- Carlos Sanchez - L-V Estándar (8:00-17:00)
INSERT INTO horario_empleados (id_empleado, id_horario) VALUES (4, 2); -- Ana Gomez - L-S Intensivo (9:00-18:30)
INSERT INTO horario_empleados (id_empleado, id_horario) VALUES (5, 1); -- Horacio Zamora - L-V Estándar (8:00-17:00) 
-- ### Insert de usuarios de prueba ###  
INSERT INTO usuarios (id_empleado, username, contrasenia, id_estado) VALUES (1, 'jperez@indra.com', 'password123', 1); -- Juan Perez
INSERT INTO usuarios (id_empleado, username, contrasenia, id_estado) VALUES (2, 'mlopez@indra.com', 'password123', 1); -- Maria Lopez
INSERT INTO usuarios (id_empleado, username, contrasenia, id_estado) VALUES (3, 'csanchez@indra.com', 'password123', 1); -- Carlos Sanchez
INSERT INTO usuarios (id_empleado, username, contrasenia, id_estado) VALUES (4, 'agomez@indra.com', 'password123', 2); -- Ana Gomez
INSERT INTO usuarios (id_empleado, username, contrasenia, id_estado) VALUES (5, 'hhzamora@indra.com', 'password123', 1); -- Horacio Zamora
-- ### Asignacion de roles a usuarios de prueba ### 
INSERT INTO usuario_roles (id_usuario, id_rol) VALUES (1, 2); -- jperez - EMPLEADO
INSERT INTO usuario_roles (id_usuario, id_rol) VALUES (2, 2); -- mlopez - EMPLEADO
INSERT INTO usuario_roles (id_usuario, id_rol) VALUES (3, 1); -- csanchez - ADMIN
INSERT INTO usuario_roles (id_usuario, id_rol) VALUES (3, 2); -- csanchez - EMPLEADO
INSERT INTO usuario_roles (id_usuario, id_rol) VALUES (4, 2); -- agomez - EMPLEADO
INSERT INTO usuario_roles (id_usuario, id_rol) VALUES (5, 2); -- hzamora - EMPLEADO
INSERT INTO usuario_roles (id_usuario, id_rol) VALUES (5, 1); -- hzamora - ADMIN
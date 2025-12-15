-- ### Inserts de prueba de asistencias (usando paquetes) ###
BEGIN
   asistencias_pkg.check_in(p_id_usuario => 1); -- Juan Perez
END;
/* select * from ASISTENCIAS; 
select * from USUARIOS;
select * from ASISTENCIA_ESTADOS;
select * from LOG_ASISTENCIAS; */
BEGIN
    asistencias_pkg.check_out(p_id_usuario => 1); -- Juan Perez
END;
-- ### Test del paquete de festivos ###
BEGIN
    festivos_pkg.crear_festivo(1, 6, 'N', TO_DATE('01/05/1999', 'DD/MM/YYYY'), 'Festivo repetible de prueba 1 ');
END;
--- ### Test del paquete de festivos (funcion es_festivo) ###
DECLARE
    l_es_festivo BOOLEAN;
BEGIN
    --l_es_festivo := festivos_pkg.es_festivo(TO_DATE('25/12/2099', 'DD/MM/YYYY')); -- Navidad
    l_es_festivo := festivos_pkg.es_festivo(TRUNC(SYSDATE)+22); -- Navidad
    IF l_es_festivo THEN
        DBMS_OUTPUT.PUT_LINE('La fecha es un festivo.');
    ELSE
        DBMS_OUTPUT.PUT_LINE('La fecha no es un festivo.');
    END IF;
END;
/
-- ### Test es_dia_laboral del paquete de asistencias ###
DECLARE
    l_es_dia_laboral BOOLEAN;
BEGIN
    l_es_dia_laboral := asistencias_pkg.es_dia_laboral(p_id_usuario => 2, -- Maria Lopez
                                                       p_fecha      => TO_DATE('14/12/2025', 'DD/MM/YYYY')); -- Domingo de dic
    IF l_es_dia_laboral THEN
        DBMS_OUTPUT.PUT_LINE('La fecha es un día laboral para el usuario.');
    ELSE
        DBMS_OUTPUT.PUT_LINE('La fecha no es un día laboral para el usuario.');
    END IF;
END; 
-- ### Test del paquete de justificaciones ###
-- CREAR JUSTIFICACION
BEGIN 
   justificaciones_pkg.crear_justificacion(
      p_id_usuario => 1, -- Juan Perez
      p_fecha      => TO_DATE('12/12/2025', 'DD/MM/YYYY'), -- lunes
      p_id_tipo    => 2, -- Ausencia
      p_comentario => 'No pude asistir por motivos personales.' 
   );
END;
select trunc(sysdate)+21 as fecha_justificacion from dual;
select * from JUSTIFICACIONES;

-- APROBAR JUSTIFICACION
BEGIN
   justificaciones_pkg.aprobar_justificacion(
      p_id_justificacion => 21, -- ID de la justificacion creada anteriormente
      p_id_admin         => 3  -- Carlos Sanchez (ADMIN)
   );
END;
--
-- ### Test del paquete de asistencias: generar ausencias ###
BEGIN
   asistencias_pkg.generar_ausencias(p_fecha => SYSDATE-1); -- Ayer
END;
select * from asistencias where FECHA = TRUNC(SYSDATE)-1;
select * from asistencia_estados where nombre = 'Ausente';

select banner from v$version;
SELECT * FROM v$version;

/* ----------------------------------------------------------------------------------------------
   ||        TRIGGER que valida que el usuario se encuentre activo al marcar entrada o salida  ||
   ---------------------------------------------------------------------------------------------- */
--
CREATE OR REPLACE TRIGGER trg_asistencias_insert_update
--
BEFORE INSERT OR UPDATE ON asistencias
FOR EACH ROW
--
DECLARE
    l_estado NUMBER;
BEGIN
   --
   SELECT id_estado 
     INTO l_estado 
     FROM usuarios 
    WHERE id = :NEW.id_usuario;
   -- El estado 'Activo'    tiene id = 1
   IF l_estado <> 1 THEN 
      RAISE_APPLICATION_ERROR(-20001, '[TRIGGER]: El usuario no está activo. No se puede registrar la asistencia.');
   END IF;
END;
/
--
/* ----------------------------------------------------------------------------------------------
   ||        TRIGGER que valida que el usuario se encuentre activo al crear una justificacion  ||
   ----------------------------------------------------------------------------------------------*/
CREATE OR REPLACE TRIGGER trg_justificaciones_insert_update
--
BEFORE INSERT OR UPDATE ON justificaciones
FOR EACH ROW
--
DECLARE
    l_estado NUMBER;
BEGIN
   --
   SELECT id_estado 
     INTO l_estado 
     FROM usuarios 
    WHERE id = :NEW.id_usuario;
   -- El estado 'Activo'    tiene id = 1
   IF l_estado <> 1 THEN 
      RAISE_APPLICATION_ERROR(-20001, '[TRIGGER]: El usuario no está activo. No se puede registrar la justificacion.');
   END IF;
END;
--
/
/* -----------------------------------------------------------------------------------------------------------
   ||        TRIGGER que valida que no exista ya un festivo igual al tratar de insertar o actualizar        ||
   ----------------------------------------------------------------------------------------------------------- */
--
CREATE OR REPLACE TRIGGER trg_festivos_insert_update
--
FOR INSERT OR UPDATE ON festivos
COMPOUND TRIGGER
   --
   TYPE r_festivos IS RECORD( id            festivos.id            %TYPE,
                              dia           festivos.dia           %TYPE,
                              mes           festivos.mes           %TYPE,
                              mca_repetible festivos.mca_repetible %TYPE,
                              fecha_efecto  festivos.fecha_efecto  %TYPE );

   TYPE t_festivos IS TABLE OF r_festivos INDEX BY PLS_INTEGER;
   l_t_festivos t_festivos;
BEFORE EACH ROW IS
BEGIN
   --
   l_t_festivos(1).id            := NVL(:NEW.id, -1);
   l_t_festivos(1).dia           := :NEW.dia;
   l_t_festivos(1).mes           := :NEW.mes;
   l_t_festivos(1).mca_repetible := :NEW.mca_repetible;
   l_t_festivos(1).fecha_efecto  := :NEW.fecha_efecto;
   --
END BEFORE EACH ROW;
AFTER STATEMENT IS
   --
   l_count NUMBER;
BEGIN
   --
   FOR i IN l_t_festivos.FIRST .. l_t_festivos.LAST LOOP
      --
      SELECT COUNT(*)
      INTO l_count
      FROM festivos
      WHERE dia = l_t_festivos(i).dia
        AND mes = l_t_festivos(i).mes
        AND (mca_repetible = 'S' OR 
            (mca_repetible = 'N' AND EXTRACT(YEAR FROM fecha_efecto) = EXTRACT(YEAR FROM l_t_festivos(i).fecha_efecto)))
        AND id <> l_t_festivos(i).id;  
      --
      IF l_count > 0 THEN
         --
         RAISE_APPLICATION_ERROR(-20001, '[TRIGGER]: Ya existe un festivo con la misma fecha.');
         --
      END IF;
      --
   END LOOP;
   --
   END AFTER STATEMENT;
   --
END;
/
/* ---------------------------------------------------
   ||   TRIGGER de tabla de logs de asistencias     ||
   --------------------------------------------------- */
CREATE OR REPLACE TRIGGER trg_log_asistencias
--
AFTER INSERT OR UPDATE OR DELETE ON asistencias
FOR EACH ROW
--
DECLARE
   --
   l_estado  log_justificaciones.estado%TYPE;  
   --
BEGIN
   --
   SELECT nombre
   INTO l_estado
   FROM asistencia_estados
   WHERE id = NVL(:NEW.id_estado, :OLD.id_estado);
   --
   if INSERTING THEN 
      --
      INSERT INTO log_asistencias (id_asistencia, 
                                   id_usuario,
                                   fecha, 
                                   hora_entrada, 
                                   hora_salida,
                                   estado,
                                   id_admin, 
                                   fecha_modificacion, 
                                   accion,
                                   user_database)
      VALUES (:NEW.id,
              :NEW.id_usuario,
              :NEW.fecha,
              :NEW.hora_entrada,
              :NEW.hora_salida,
              SUBSTR(l_estado, 1, 50),
              :NEW.id_admin,
              SYSDATE,
              'INSERT',
              USER);
      --
   ELSIF UPDATING THEN
      --
      INSERT INTO log_asistencias (id_asistencia, 
                                   id_usuario,
                                   fecha, 
                                   hora_entrada, 
                                   hora_salida,
                                   estado, 
                                   id_admin, 
                                   fecha_modificacion, 
                                   accion,
                                   user_database)
      VALUES (:NEW.id,
              :NEW.id_usuario,
              :NEW.fecha,
              :NEW.hora_entrada,
              :NEW.hora_salida,
              SUBSTR(l_estado, 1, 50),
              :NEW.id_admin,
              SYSDATE,
              'UPDATE',
              USER);
      --
   ELSIF DELETING THEN
      --
      INSERT INTO log_asistencias (id_asistencia, 
                                   id_usuario,
                                   fecha, 
                                   hora_entrada, 
                                   hora_salida,
                                   estado,
                                   id_admin, 
                                   fecha_modificacion, 
                                   accion,
                                   user_database) 
      VALUES (:OLD.id,
              :OLD.id_usuario,
              :OLD.fecha,
              :OLD.hora_entrada,  
              :OLD.hora_salida,
              SUBSTR(l_estado, 1, 50),
              :OLD.id_admin,
              SYSDATE,
              'DELETE',
              USER);  
   END IF;
   --
END;
/
/* -------------------------------------------------------
   ||   TRIGGER de tabla de logs de justificaciones     ||
   ------------------------------------------------------- */
CREATE OR REPLACE TRIGGER trg_log_justificaciones
--
AFTER INSERT OR UPDATE OR DELETE ON justificaciones
FOR EACH ROW
--
DECLARE
   --
   l_tipo    log_justificaciones.tipo%TYPE;
   l_estado  log_justificaciones.estado%TYPE;
   --
BEGIN
   -- 
   SELECT nombre
   INTO l_tipo
   FROM tipo_justificacion
   WHERE id = NVL(:NEW.id_tipo, :OLD.id_tipo);
   --
   SELECT nombre
   INTO l_estado
   FROM justificacion_estados
   WHERE id = NVL(:NEW.id_estado, :OLD.id_estado);
   --
   if INSERTING THEN
      --
      INSERT INTO log_justificaciones (id_justificacion, 
                                       id_usuario,
                                       fecha, 
                                       tipo,
                                       comentario, 
                                       estado, 
                                       id_admin, 
                                       fecha_modificacion, 
                                       accion,
                                       user_database)
      VALUES (:NEW.id,
              :NEW.id_usuario,
              :NEW.fecha,
              SUBSTR(l_tipo, 1, 30),
              :NEW.comentario,
              SUBSTR(l_estado, 1, 50),
              :NEW.id_admin, 
              SYSDATE,
              'INSERT',
              USER);
      --
   ELSIF UPDATING THEN
      --
      INSERT INTO log_justificaciones (id_justificacion, 
                                       id_usuario,
                                       fecha, 
                                       tipo,
                                       comentario, 
                                       estado, 
                                       id_admin, 
                                       fecha_modificacion, 
                                       accion,
                                       user_database)
      VALUES (:NEW.id,
              :NEW.id_usuario,
              :NEW.fecha, 
              SUBSTR(l_tipo, 1, 30),
              :NEW.comentario,
              SUBSTR(l_estado, 1, 50),
              :NEW.id_admin, 
              SYSDATE,
              'UPDATE',
              USER);
      --
   ELSIF DELETING THEN
      --
      INSERT INTO log_justificaciones (id_justificacion, 
                                       id_usuario,
                                       fecha, 
                                       tipo,
                                       comentario, 
                                       estado, 
                                       id_admin, 
                                       fecha_modificacion, 
                                       accion,
                                       user_database)
      VALUES (:OLD.id,
              :OLD.id_usuario,
              :OLD.fecha, 
              SUBSTR(l_tipo, 1, 30),
              :OLD.comentario,
              SUBSTR(l_estado, 1, 50),
              :OLD.id_admin, 
              SYSDATE,
              'DELETE',
              USER); 
   END IF;
   --
END;
/* -----------------------------------------------------
   || Package specification: asistencias_pkg          ||
   || Tolerancia para el checkin y checkout           || 
   || Con procedures para hacer check in y check_out. ||
   ----------------------------------------------------- */
CREATE OR REPLACE PACKAGE asistencias_pkg 
AS
   --
   g_tolerancia_minutos NUMBER;
   --
   PROCEDURE check_in  (p_id_usuario     IN  usuarios.id%TYPE,
                        p_id_asistencia OUT asistencias.id%TYPE);
   --
   PROCEDURE check_out (p_id_usuario  IN  usuarios.id%TYPE,
                        p_id_asistencia OUT asistencias.id%TYPE);
   --
   PROCEDURE generar_ausencias (p_fecha IN DATE);   
   --
   FUNCTION es_dia_laboral (p_id_usuario IN usuarios.id%TYPE, 
                            p_fecha IN DATE)
   RETURN BOOLEAN;
   --
END asistencias_pkg;
/
/* -----------------------------------------------------
   || Package BODY: asistencias_pkg                   ||
   || Tolerancia para el checkin y checkout           || 
   || Con procedures para hacer check in y check_out. ||
   ----------------------------------------------------- */
CREATE OR REPLACE PACKAGE BODY asistencias_pkg 
IS
   --
    /*  Funcion local para conseguir hora de entrada segun horario laboral */
   --
   FUNCTION obtener_hora_entrada (p_id_usuario IN usuarios.id%TYPE)
   RETURN DATE;
   --
   /*  Funcion local para conseguir hora de salida segun horario laboral */
   --
   FUNCTION obtener_hora_salida (p_id_usuario IN usuarios.id%TYPE)
   RETURN DATE;
   --
   /*  Funcion local para determinar tardanzas, devuelve el numero de estado en asistencias_estados */
   --
   FUNCTION calcular_tardanza (p_hora_marcada   IN   asistencias.hora_entrada%TYPE,
                               p_hora_esperada  IN   horario_detalle.hora_entrada%TYPE,
                               p_tipo           IN   CHAR)
   RETURN BOOLEAN;
   --
   /* Procedure para realizar el check-in */
   --
   PROCEDURE check_in (p_id_usuario   IN  usuarios.id%TYPE, 
                       p_id_asistencia OUT asistencias.id%TYPE)
   --
   IS
      --
      l_hora_entrada              asistencias.hora_entrada%TYPE;
      l_estado                    asistencia_estados.id%TYPE;
      l_horario_empleado_entrada  horario_detalle.hora_entrada%TYPE;
      l_existe                    NUMBER;
      l_es_dia_laboral            BOOLEAN;
      l_id_asistencia             asistencias.id%TYPE;
      --
   --
   BEGIN
      -- Revisar si ya se hizo check-in hoy
      SELECT COUNT(*)
        INTO l_existe 
        FROM asistencias 
       WHERE id_usuario = p_id_usuario
         AND TRUNC(fecha) = TRUNC(SYSDATE)
         AND hora_entrada IS NOT NULL;
      --
      IF l_existe > 0 THEN
         --
         RAISE_APPLICATION_ERROR(-20002, '[CHECK-IN]: Ya se ha realizado el check-in el día de hoy.');
         --
         RETURN;
         --
      END IF;
      l_hora_entrada := SYSDATE;
      -- Determinar el estado de la asistencia 
      -- Verificar si hoy es un día laboral para el empleado
      l_es_dia_laboral := es_dia_laboral(p_id_usuario, TRUNC(SYSDATE));
      IF l_es_dia_laboral = FALSE THEN
         --
         l_estado := 7; /* Fuera de jornada */
         --
      ELSE
         l_horario_empleado_entrada := obtener_hora_entrada(p_id_usuario);
         IF calcular_tardanza(l_hora_entrada, l_horario_empleado_entrada, 'E') THEN
            --
            l_estado := 6; /* Entrada Puntual */ 
            --
         ELSE
            --
            l_estado := 2; /* Tardanza */
            --
         END IF;
         --
      END IF;

      INSERT INTO asistencias ( id_usuario, 
                                fecha,
                                hora_entrada,
                                id_estado )
      VALUES ( p_id_usuario,
               TRUNC(SYSDATE),
               l_hora_entrada,
               l_estado )
      RETURNING id INTO l_id_asistencia;
      --
      COMMIT;
      p_id_asistencia := l_id_asistencia;
       --
   EXCEPTION
      WHEN OTHERS THEN
         --
         ROLLBACK;
         RAISE_APPLICATION_ERROR(-20003, '[CHECK-IN]: ' || SQLERRM);   
         --
   END check_in;
   --
   /* Procedure para realizar el check-out */
   --
   PROCEDURE check_out (p_id_usuario   IN usuarios.id%TYPE,
                        p_id_asistencia OUT asistencias.id%TYPE)
   --
   IS
      --
      l_hora_salida               asistencias.hora_salida%TYPE;
      l_estado                    asistencia_estados.id%TYPE;
      l_horario_empleado_salida   horario_detalle.hora_salida%TYPE;
      l_id_asistencia             asistencias.id%TYPE;
      --
   BEGIN
      --
      --Revisar si existe un check-in para hoy
      SELECT id, id_estado
        INTO l_id_asistencia, l_estado
        FROM asistencias 
       WHERE id_usuario = p_id_usuario
         AND TRUNC(fecha) = TRUNC(SYSDATE)
         AND hora_entrada IS NOT NULL
         AND hora_salida IS NULL;
      --
      IF l_id_asistencia IS NULL THEN
         --
         RAISE_APPLICATION_ERROR(-20004, '[CHECK-OUT]: No se ha realizado el check-in el día de hoy.');
         --
         RETURN;
         --
      END IF;
      l_hora_salida := SYSDATE;
      -- Determinar el estado de la asistencia
      IF l_estado = 7 THEN
         --
         l_estado := 7; /* Fuera de jornada */
         --
      ELSE 
         l_horario_empleado_salida := obtener_hora_salida(p_id_usuario);
         IF calcular_tardanza(l_hora_salida, l_horario_empleado_salida, 'S') THEN
         --
         IF l_estado = 6 THEN
            --
            l_estado := 1; /* Puntual */
            --
         END IF;
         --
         ELSE
            --
            IF l_estado = 6 THEN
               --
               l_estado := 3; /* Entrada puntual, salida temprana */
               --
            ELSIF l_estado = 2 THEN
               --
               l_estado := 4; /* Tardanza y salida temprana */
               --
            END IF;
            --
         END IF;
      END IF;
      --
      UPDATE asistencias 
         SET hora_salida = l_hora_salida,
             id_estado   = l_estado
       WHERE id = l_id_asistencia;
      --
      COMMIT;
      p_id_asistencia := l_id_asistencia;
      --
   EXCEPTION 
      WHEN OTHERS THEN
         --
         ROLLBACK;
         RAISE_APPLICATION_ERROR(-20005, '[CHECK-OUT]: ' || SQLERRM);   
         --
   END check_out;
   --
   /* Implementación de la función calcular_tardanza*/
   --
   FUNCTION calcular_tardanza (p_hora_marcada   IN   asistencias.hora_entrada%TYPE,
                               p_hora_esperada  IN   horario_detalle.hora_entrada%TYPE,
                               p_tipo           IN   CHAR)
   RETURN BOOLEAN IS
      --
   BEGIN
      --
      /* Lógica para entradas, true si marca antes de la hora de entrada*/
      --
      IF p_tipo = 'E' THEN 
         --
         RETURN p_hora_marcada <= p_hora_esperada + (g_tolerancia_minutos / 1440);
         --
      --
      /* Lógica para salidas, true si marca después de la hora de salida */
      --
      ELSIF p_tipo = 'S' THEN
         --
         RETURN p_hora_marcada >= p_hora_esperada - (g_tolerancia_minutos / 1440);
         --
      END IF;
   END calcular_tardanza;
   --
   /* Implementacion de la funcion obtener_hora_entrada */
   --
   FUNCTION obtener_hora_entrada (p_id_usuario usuarios.id%TYPE)
   RETURN DATE IS 
      --
      l_id_empleado              usuarios.id_empleado%TYPE;
      l_id_horario_empleado      horario_empleados.id%TYPE;
      l_hora_entrada             horario_detalle.hora_entrada%TYPE;
      l_dia                      horario_detalle.dia_semana%TYPE := TO_NUMBER(TO_CHAR(SYSDATE, 'D'));
      --
   --
   BEGIN 
      --
      SELECT id 
      INTO l_id_horario_empleado 
      FROM horario_empleados a
      WHERE a.id_empleado = (SELECT u.id_empleado 
                             FROM usuarios u 
                             WHERE u.id = p_id_usuario);
      --
      SELECT hora_entrada
        INTO l_hora_entrada
        FROM horario_detalle a
       WHERE a.id_horario = l_id_horario_empleado
         AND a.dia_semana = l_dia; 
      --
      RETURN l_hora_entrada;
      --
   END obtener_hora_entrada;
   --
   /* Implementacion de la funcion obtener_hora_salida */
   --
   FUNCTION obtener_hora_salida (p_id_usuario usuarios.id%TYPE)
   RETURN DATE IS 
     --
     l_id_empleado              usuarios.id_empleado%TYPE;
     l_id_usuario               usuarios.id%TYPE;
     l_id_horario_empleado      horario_empleados.id%TYPE;
     l_hora_salida              horario_detalle.hora_salida%TYPE;
     l_dia                      horario_detalle.dia_semana%TYPE := TO_NUMBER(TO_CHAR(SYSDATE, 'D'));
     --
   --
   BEGIN 
     --
     SELECT id 
     INTO l_id_horario_empleado 
     FROM horario_empleados a
     WHERE a.id_empleado = (SELECT u.id_empleado 
                            FROM usuarios u 
                            WHERE u.id = p_id_usuario);
     --
     SELECT hora_salida
       INTO l_hora_salida
       FROM horario_detalle a
      WHERE a.id_horario = l_id_horario_empleado
        AND a.dia_semana = l_dia;
     --
     RETURN l_hora_salida;
     --
   EXCEPTION
      WHEN NO_DATA_FOUND THEN
         RAISE_APPLICATION_ERROR(-20007, '[OBTENER_HORA_SALIDA]: No se encontró horario de salida para el usuario.');
      --
   END obtener_hora_salida;
   --
   /* Implementacion de funcion para conocer si es dia laboral */
   --
   FUNCTION es_dia_laboral (p_id_usuario IN usuarios.id%TYPE, 
                            p_fecha IN DATE)
   RETURN BOOLEAN 
   IS
      --
      l_dia_semana NUMBER := TO_NUMBER(TO_CHAR(p_fecha, 'D'));
      l_count NUMBER;
      --
   BEGIN
      --
      IF festivos_pkg.es_festivo(p_fecha) THEN
         --
         RETURN FALSE;
         --
      END IF;
      --
      SELECT COUNT(*)
        INTO l_count
        FROM horario_detalle hd
        JOIN horario_empleados he
          ON hd.id_horario = he.id_horario
       WHERE he.id_empleado = (SELECT u.id_empleado 
                                 FROM usuarios u 
                                WHERE u.id = p_id_usuario)
         AND hd.dia_semana = l_dia_semana;
      --
      IF l_count > 0 THEN
         --
         RETURN TRUE;
         --
      ELSE
         --
         RETURN FALSE;
         --
      END IF;
   END es_dia_laboral;
   --
   /* Procedure para generar ausencias diarias */
   --
   PROCEDURE generar_ausencias (p_fecha IN DATE) 
   IS
      --
      l_es_festivo          BOOLEAN;
      l_mca_justificada     asistencias.mca_justificada%TYPE;
      --Cursor que obtiene los empleados activos, sin registro de asistencia, y que tengan dia laboral en la fecha dada 
      --
      CURSOR c_empleados IS
         --
         SELECT u.id AS id_usuario
           FROM usuarios u
           JOIN horario_empleados he
             ON u.id_empleado = he.id_empleado
          WHERE u.id_estado = 1 /* Activo */
            AND NOT EXISTS (SELECT 1 
                              FROM asistencias a
                             WHERE a.id_usuario = u.id
                               AND TRUNC(a.fecha) = TRUNC(p_fecha))
            AND EXISTS (SELECT 1
                          FROM horario_detalle hd
                         WHERE hd.id_horario = he.id_horario
                           AND hd.dia_semana = TO_NUMBER(TO_CHAR(p_fecha, 'D')));  
                           /* añadir otro not exists 1 para justificaciones */
      -- 
   BEGIN
      --
      IF TRUNC(p_fecha) >= TRUNC(SYSDATE) THEN
         --
         RAISE_APPLICATION_ERROR(-20008, '[GENERAR_AUSENCIAS]: No se pueden generar ausencias para fechas futuras o para hoy.');
         RETURN;
         --
      END IF;
      /* Verificar si la fecha es un festivo */
      l_es_festivo := festivos_pkg.es_festivo(p_fecha);
      IF l_es_festivo THEN
         --
         RETURN; /* No generar ausencias en festivos */
         --
      END IF;
      --
      /* Recorrer los empleados y generar ausencias */
      --
      FOR r_empleado IN c_empleados LOOP
         --
         IF justificaciones_pkg.existe_justificacion_aprobada(r_empleado.id_usuario, p_fecha) THEN
            --
            l_mca_justificada := 'S';
         ELSE
            --
            l_mca_justificada := 'N';
         END IF;
         INSERT INTO asistencias ( id_usuario, 
                                   fecha,
                                   id_estado,
                                   mca_justificada )
         VALUES ( r_empleado.id_usuario,
                  TRUNC(p_fecha),
                  5, /* Ausencia */
                  l_mca_justificada );
         --
      END LOOP;
      --
      COMMIT;
      --
   EXCEPTION
      WHEN OTHERS THEN
         --
         ROLLBACK;
         RAISE_APPLICATION_ERROR(-20006, '[GENERAR_AUSENCIAS]: ' || SQLERRM);   
         --
   END generar_ausencias;
BEGIN
   --
   SELECT TO_NUMBER(valor)
   INTO g_tolerancia_minutos 
   FROM configuraciones 
   WHERE clave='tolerancia_tardanza_minutos'; 
   --
END asistencias_pkg;
/

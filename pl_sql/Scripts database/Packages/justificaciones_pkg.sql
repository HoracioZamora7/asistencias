/* -----------------------------------------------------
   || Package specification: justificaciones_pkg          ||
   || Paquete que contiene procedimientos y funciones     || 
   || para la gestión de justificaciones en el sistema.   ||
   ----------------------------------------------------- */
CREATE OR REPLACE PACKAGE justificaciones_pkg
AS
   --
   PROCEDURE aprobar_justificacion  ( p_id_justificacion IN    justificaciones.id%TYPE,
                                      p_id_admin         IN    usuarios.id%TYPE       );
   --
   PROCEDURE rechazar_justificacion ( p_id_justificacion IN    justificaciones.id%TYPE ,
                                      p_id_admin         IN    usuarios.id%TYPE        );
   -- 
   PROCEDURE crear_justificacion   (  p_id_usuario        IN   usuarios.id%TYPE                 ,
                                      p_fecha             IN   justificaciones.fecha%TYPE       ,
                                      p_id_tipo           IN   tipo_justificacion.id%TYPE       ,
                                      p_comentario        IN   justificaciones.comentario%TYPE  ,
                                      p_id_justificacion OUT   justificaciones.id%TYPE );
   --
   FUNCTION existe_justificacion_aprobada ( p_id_usuario  IN  usuarios.id%TYPE,
                                            p_fecha       IN  justificaciones.fecha%TYPE)
   RETURN BOOLEAN;
   --
END justificaciones_pkg;  
/
CREATE OR REPLACE PACKAGE BODY justificaciones_pkg
IS
   --
   /* Procedure para crear justificaciones */
   --
   PROCEDURE crear_justificacion  (p_id_usuario        IN  usuarios.id%TYPE                ,
                                   p_fecha             IN  justificaciones.fecha%TYPE      ,
                                   p_id_tipo           IN  tipo_justificacion.id%TYPE      ,
                                   p_comentario        IN  justificaciones.comentario%TYPE ,
                                   p_id_justificacion OUT  justificaciones.id%TYPE         ) 
   IS
      --
      l_existe              NUMBER;
      l_puntual             NUMBER;
      l_es_festivo          BOOLEAN := festivos_pkg.es_festivo(p_fecha);
      l_es_dia_laboral      BOOLEAN := asistencias_pkg.es_dia_laboral(p_id_usuario, p_fecha);
      l_id_justificacion    justificaciones.id%TYPE;
      --
   BEGIN
      --
      --Validar que sea fecha justificable
      IF NOT l_es_dia_laboral THEN
         RAISE_APPLICATION_ERROR(-20009, '[CREAR JUSTIFICACION]: La fecha indicada no es un día justificable. (dia no laboral)');
         RETURN;
      END IF;
      IF l_es_festivo THEN
         RAISE_APPLICATION_ERROR(-20009, '[CREAR JUSTIFICACION]: La fecha indicada es un festivo.');
         RETURN;
      END IF;
      -- Validar que no se ingrese una justificacion adicional para el mismo día
      SELECT COUNT(*)
        INTO l_existe
        FROM justificaciones
       WHERE id_usuario = p_id_usuario
         AND TRUNC(fecha) = TRUNC(p_fecha);
      --
      IF l_existe = 0 THEN 
         --
         SELECT COUNT(*)
           INTO l_puntual 
           FROM asistencias
          WHERE id_usuario = p_id_usuario
            AND TRUNC(fecha) = TRUNC(p_fecha)
            AND id_estado = 1; /* Si fue puntual, no es necesaria una justificacion */
         --
         IF l_puntual  > 0 THEN
            --
            RAISE_APPLICATION_ERROR(-20009, '[CREAR JUSTIFICACION]: No existe una asistencia justificable para este usuario en la fecha indicada.');
            RETURN;
            --
         END IF;
         --
      ELSE 
         --
         RAISE_APPLICATION_ERROR(-20009, '[CREAR JUSTIFICACION]: Ya existe una justificacion para este usuario en la fecha indicada.');
         RETURN;
         --
      END IF;
      --
      INSERT INTO justificaciones (id_usuario,
                                   fecha,
                                   id_tipo,
                                   comentario,
                                   id_estado)
      VALUES (p_id_usuario,
              p_fecha,
              p_id_tipo,
              p_comentario,
              1) /* Estado 'Pendiente' */
      RETURNING id INTO l_id_justificacion;
      --
      COMMIT;
      p_id_justificacion := l_id_justificacion;
      --
   EXCEPTION 
      WHEN OTHERS THEN
         --
         ROLLBACK;
         RAISE_APPLICATION_ERROR(-20010, '[CREAR JUSTIFICACION]: ' || SQLERRM);   
         --
   END crear_justificacion;
   --
   /* Procedure para aprobar justificaciones */
   --
   PROCEDURE aprobar_justificacion ( p_id_justificacion IN justificaciones.id%TYPE,
                                     p_id_admin         IN usuarios.id%TYPE       )
   IS
      --
      l_fecha_justificacion justificaciones.fecha%TYPE;
      --
   BEGIN
      --
      SELECT fecha
        INTO l_fecha_justificacion
        FROM justificaciones
       WHERE id = p_id_justificacion
      FOR UPDATE;
      --
      UPDATE justificaciones
         SET id_estado      = 2, /* Estado 'Aprobado' */
             id_admin       = p_id_admin,
             fecha_revision = SYSDATE
      WHERE id = p_id_justificacion;
      --
      IF TRUNC(l_fecha_justificacion) < TRUNC(SYSDATE) THEN
         --
         UPDATE asistencias
            SET mca_justificada = 'S',
                id_admin = p_id_admin,
                fecha_revision = SYSDATE
          WHERE id_usuario = (SELECT id_usuario FROM justificaciones WHERE id = p_id_justificacion)
            AND TRUNC(fecha) = TRUNC(l_fecha_justificacion);
         --
      END IF;

      COMMIT;
      -- 
   EXCEPTION
         WHEN OTHERS THEN
            --
            ROLLBACK;
            RAISE_APPLICATION_ERROR(-20007, '[APROBAR JUSTIFICACION]: ' || SQLERRM);   
            --
   END aprobar_justificacion;
   --
   /* Procedure para rechazar justificaciones */
   -- 
   PROCEDURE rechazar_justificacion ( p_id_justificacion IN justificaciones.id%TYPE ,
                                      p_id_admin         IN usuarios.id%TYPE        )
   IS
   --
   BEGIN
      --
      UPDATE justificaciones
         SET id_estado      = 3, /* Estado 'Rechazado' */
             id_admin       = p_id_admin,
             fecha_revision = SYSDATE
      WHERE id = p_id_justificacion;
      --
      COMMIT;
      --
   EXCEPTION
         WHEN OTHERS THEN
            --
            ROLLBACK;
            RAISE_APPLICATION_ERROR(-20008, '[RECHAZAR JUSTIFICACION]: ' || SQLERRM);   
            --
   END rechazar_justificacion;
   --
   /* Funcion existe_justificacion_aprobada */
   --
   FUNCTION existe_justificacion_aprobada ( p_id_usuario IN usuarios.id%TYPE,
                                            p_fecha      IN justificaciones.fecha%TYPE )
   RETURN BOOLEAN
   IS
      --
      l_count NUMBER;
      --
   BEGIN
      --
      SELECT COUNT(*)
        INTO l_count
        FROM justificaciones
       WHERE id_usuario = p_id_usuario
         AND TRUNC(fecha) = TRUNC(p_fecha)
         AND id_estado = 2; /* Estado 'Aprobado' */
      --
      RETURN l_count > 0;
      --
   END existe_justificacion_aprobada;
   --
END justificaciones_pkg;
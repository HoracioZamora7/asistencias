CREATE OR REPLACE PACKAGE reportes_pkg
AS
   --
   PROCEDURE reporte_global_asistencias_diarias (p_fecha_inicio   IN   DATE,
                                                 p_fecha_fin      IN   DATE   ,
                                                 p_c_resultado   OUT   SYS_REFCURSOR);
   --
   PROCEDURE reporte_por_usuario_asistencias_diarias (p_id_usuario     IN   NUMBER,
                                                      p_fecha_inicio   IN   DATE,
                                                      p_fecha_fin      IN   DATE   ,
                                                      p_c_resultado   OUT   SYS_REFCURSOR);
   --
   PROCEDURE reporte_global_asistencias (p_fecha_inicio   IN   DATE,
                                         p_fecha_fin      IN   DATE   ,
                                         p_c_resultado   OUT   SYS_REFCURSOR);
   --
   PROCEDURE reporte_por_usuario_asistencias (p_id_usuario     IN   NUMBER,
                                        p_fecha_inicio   IN   DATE,
                                        p_fecha_fin      IN   DATE   ,
                                        p_c_resultado   OUT   SYS_REFCURSOR);
END reportes_pkg;
/
CREATE OR REPLACE PACKAGE BODY reportes_pkg
IS
   --
   PROCEDURE reporte_global_asistencias_diarias (p_fecha_inicio   IN   DATE,
                                         p_fecha_fin      IN   DATE   ,
                                         p_c_resultado   OUT   SYS_REFCURSOR)
   IS
   BEGIN
      --
      OPEN p_c_resultado FOR
         --
         SELECT TRUNC(a.fecha) AS fecha,
                COUNT(*) AS total_asistencias,
                SUM(CASE WHEN a.id_estado = 1 THEN 1 ELSE 0 END) AS puntuales,
                SUM(CASE WHEN a.id_estado = 2 AND a.mca_justificada = 'N' THEN 1 ELSE 0 END) AS tardanzas,
                SUM(CASE WHEN a.id_estado = 3 AND a.mca_justificada = 'N' THEN 1 ELSE 0 END) AS entradas_puntuales_salidas_tempranas,
                SUM(CASE WHEN a.id_estado = 4 AND a.mca_justificada = 'N' THEN 1 ELSE 0 END) AS entradas_tardias_salidas_tempranas,
                SUM(CASE WHEN a.id_estado = 5 AND a.mca_justificada = 'N' THEN 1 ELSE 0 END) AS faltas,
                SUM(CASE WHEN a.id_estado = 6 AND a.mca_justificada = 'N' THEN 1 ELSE 0 END) AS entradas_sin_salidas,
                SUM(CASE WHEN a.mca_justificada = 'S' THEN 1 ELSE 0 END) AS justificaciones_aceptadas,
                (SELECT COUNT(*) FROM justificaciones j WHERE TRUNC(j.fecha) = TRUNC(a.fecha)) AS total_justificaciones
         FROM asistencias a
         WHERE TRUNC(a.fecha) BETWEEN TRUNC(p_fecha_inicio) AND TRUNC(p_fecha_fin)+1
         GROUP BY TRUNC(a.fecha)
         ORDER BY TRUNC(a.fecha);
      --
   EXCEPTION 
      WHEN OTHERS THEN
         RAISE_APPLICATION_ERROR(-20010, '[reportes_pkg.reporte_global_asistencias_diarias]: ' || SQLERRM);
   END reporte_global_asistencias_diarias;
   --
   /* Reporte diario por usuario */
   --
   PROCEDURE reporte_por_usuario_asistencias_diarias (p_id_usuario     IN   NUMBER,
                                                      p_fecha_inicio   IN   DATE,
                                                      p_fecha_fin      IN   DATE   ,
                                                      p_c_resultado   OUT   SYS_REFCURSOR)
   IS
   BEGIN
      --
      OPEN p_c_resultado FOR
         --
         SELECT TRUNC(a.fecha) AS fecha,
                COUNT(*) AS total_asistencias,
                SUM(CASE WHEN a.id_estado = 1 THEN 1 ELSE 0 END) AS puntuales,
                SUM(CASE WHEN a.id_estado = 2 AND a.mca_justificada = 'N' THEN 1 ELSE 0 END) AS tardanzas,
                SUM(CASE WHEN a.id_estado = 3 AND a.mca_justificada = 'N' THEN 1 ELSE 0 END) AS entradas_puntuales_salidas_tempranas,
                SUM(CASE WHEN a.id_estado = 4 AND a.mca_justificada = 'N' THEN 1 ELSE 0 END) AS entradas_tardias_salidas_tempranas,
                SUM(CASE WHEN a.id_estado = 5 AND a.mca_justificada = 'N' THEN 1 ELSE 0 END) AS faltas,
                SUM(CASE WHEN a.id_estado = 6 AND a.mca_justificada = 'N' THEN 1 ELSE 0 END) AS entradas_sin_salidas,
                SUM(CASE WHEN a.mca_justificada = 'S' THEN 1 ELSE 0 END) AS justificaciones_aceptadas,
                (SELECT COUNT(*) FROM justificaciones j WHERE TRUNC(j.fecha) = TRUNC(a.fecha)) AS total_justificaciones
         FROM asistencias a
         WHERE a.id_usuario = p_id_usuario
           AND TRUNC(a.fecha) BETWEEN TRUNC(p_fecha_inicio) AND TRUNC(p_fecha_fin)+1
         GROUP BY TRUNC(a.fecha)
         ORDER BY TRUNC(a.fecha);
      --
   EXCEPTION 
      WHEN OTHERS THEN
         RAISE_APPLICATION_ERROR(-20011, '[reportes_pkg.reporte_por_usuario_asistencias_diarias]: ' || SQLERRM);
   END reporte_por_usuario_asistencias_diarias;
   --
   /*  */
   PROCEDURE reporte_global_asistencias (p_fecha_inicio   IN   DATE,
                                         p_fecha_fin      IN   DATE   ,
                                         p_c_resultado   OUT   SYS_REFCURSOR)
   IS
   BEGIN
      --
      OPEN p_c_resultado FOR
         --
         SELECT e.nombre, 
                a.mca_justificada, 
                COUNT(*) AS total
         FROM asistencias a
         JOIN asistencia_estados e ON a.id_estado = e.id
         WHERE TRUNC(a.fecha) BETWEEN TRUNC(p_fecha_inicio)
                                  AND TRUNC(p_fecha_fin)+1
         GROUP BY e.nombre, a.mca_justificada;
         --
      --
   EXCEPTION 
      WHEN OTHERS THEN
         RAISE_APPLICATION_ERROR(-20012, '[reportes_pkg.reporte_global_asistencias]: ' || SQLERRM);
   END reporte_global_asistencias;
   --
   /* Procedure */
   PROCEDURE reporte_por_usuario_asistencias (p_id_usuario     IN   NUMBER,
                                        p_fecha_inicio   IN   DATE,
                                        p_fecha_fin      IN   DATE   ,
                                        p_c_resultado   OUT   SYS_REFCURSOR)
   IS
   BEGIN
      --
      OPEN p_c_resultado FOR
         -- 
         SELECT e.nombre, 
                a.mca_justificada, 
                COUNT(*) AS total
         FROM asistencias a
         JOIN asistencia_estados e ON a.id_estado = e.id
         WHERE a.id_usuario = p_id_usuario
           AND TRUNC(a.fecha) BETWEEN TRUNC(p_fecha_inicio)
                                    AND TRUNC(p_fecha_fin)+1
         GROUP BY e.nombre, a.mca_justificada;
         --
      --
   EXCEPTION 
      WHEN OTHERS THEN
         RAISE_APPLICATION_ERROR(-20013, '[reportes_pkg.reporte_por_usuario_asistencias]: ' || SQLERRM);
   END reporte_por_usuario_asistencias;
END reportes_pkg;

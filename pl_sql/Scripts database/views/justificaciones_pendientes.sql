CREATE OR REPLACE VIEW vw_justificaciones_pendientes 
AS
   --
   SELECT j.id,
          e.apellido_paterno || ' ' || e.apellido_materno || ', ' || e.nombre AS nombre_empleado,
          e.dni,
          u.username,
          j.id_tipo,
          tj.nombre AS tipo_justificacion,
          j.fecha,
          j.comentario,
          j.id_estado,
          je.nombre AS estado_justificacion
     FROM justificaciones j
     JOIN usuarios u
       ON j.id_usuario = u.id
     JOIN empleados e
       ON u.id_empleado = e.id   
     JOIN tipo_justificacion tj
       ON j.id_tipo = tj.id
     JOIN justificacion_estados je
       ON j.id_estado = je.id
    WHERE j.id_estado = 1; /* Pendiente */
    --

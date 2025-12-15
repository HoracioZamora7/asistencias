CREATE TABLE empleados (
    id                     NUMBER GENERATED ALWAYS AS IDENTITY,
    nombre                 VARCHAR2(50) NOT NULL,
    apellido_paterno       VARCHAR2(50) NOT NULL,
    apellido_materno       VARCHAR2(50) NOT NULL,
    dni                    CHAR(8) UNIQUE NOT NULL,
    fecha_incorporacion    DATE DEFAULT SYSDATE NOT NULL,
    
    CONSTRAINT empleado_pk PRIMARY KEY (id)
);
/ 
CREATE TABLE usuario_estados(
    id      NUMBER GENERATED ALWAYS AS IDENTITY,
    nombre  VARCHAR2(50) UNIQUE NOT NULL,

    CONSTRAINT estado_pk PRIMARY KEY (id)
);
/
CREATE TABLE usuarios(
    id             NUMBER GENERATED ALWAYS AS IDENTITY,
    username       VARCHAR2(50) UNIQUE NOT NULL,
    contrasenia    VARCHAR2(200) NOT NULL,
    id_estado      NUMBER DEFAULT 1 NOT NULL,
    id_empleado    NUMBER UNIQUE NOT NULL, 
     
    CONSTRAINT usuario_pk PRIMARY KEY (id)
    /* ,CONSTRAINT usuario_ck_estado CHECK (id_estado IN (1,2,3)) */
);
ALTER TABLE usuarios ADD CONSTRAINT usuario_fk_empleado FOREIGN KEY (id_empleado) REFERENCES empleados(id);
ALTER TABLE usuarios ADD CONSTRAINT usuario_fk_estado FOREIGN KEY (id_estado) REFERENCES usuario_estados(id);
/
CREATE TABLE roles(
    id       NUMBER GENERATED ALWAYS AS IDENTITY,
    nombre   VARCHAR2(30) UNIQUE NOT NULL,

    CONSTRAINT rol_pk PRIMARY KEY (id)   
);
/
CREATE TABLE usuario_roles(
    id           NUMBER GENERATED ALWAYS AS IDENTITY,
    id_rol       NUMBER NOT NULL,
    id_usuario   NUMBER NOT NULL,

    CONSTRAINT usuario_roles_pk PRIMARY KEY (id)
);
ALTER TABLE usuario_roles ADD CONSTRAINT usuario_roles_fk_rol FOREIGN KEY (id_rol) REFERENCES roles(id);
ALTER TABLE usuario_roles ADD CONSTRAINT usuario_roles_fk_usuario FOREIGN KEY (id_usuario) REFERENCES usuarios(id);
/
CREATE TABLE asistencia_estados(
    id      NUMBER GENERATED ALWAYS AS IDENTITY,
    nombre  VARCHAR2(50) UNIQUE NOT NULL,

    CONSTRAINT asistencia_estado_pk PRIMARY KEY (id)
);
/
CREATE TABLE asistencias(
    id              NUMBER GENERATED ALWAYS AS IDENTITY,
    id_usuario      NUMBER NOT NULL, /* idx */
    fecha           DATE NOT NULL, /* idx */
    hora_entrada    DATE, /* NOT NULL */
    hora_salida     DATE,
    mca_justificada CHAR(1) DEFAULT 'N' CHECK (mca_justificada IN ('S','N')),
    id_estado       NUMBER NOT NULL,
    id_admin        NUMBER,
    fecha_revision  DATE,
    
    CONSTRAINT asistencias_pk PRIMARY KEY (id)
);
ALTER TABLE asistencias ADD CONSTRAINT asistencias_fk_usuario FOREIGN KEY (id_usuario) REFERENCES usuarios(id);
ALTER TABLE asistencias ADD CONSTRAINT asistencias_fk_admin FOREIGN KEY (id_admin) REFERENCES usuarios(id);
ALTER TABLE asistencias ADD CONSTRAINT asistencias_fk_estado FOREIGN KEY (id_estado) REFERENCES asistencia_estados(id);    
ALTER TABLE asistencias ADD CONSTRAINT asistencias_uk_usuario_fecha UNIQUE (id_usuario, fecha);
/* CREATE INDEX idx_asistencias_usuario_fecha ON asistencias (id_usuario, fecha);  el unique ya creo el indice*/ 
CREATE INDEX idx_asistencias_fecha ON asistencias (fecha);
CREATE INDEX idx_asistencias_usuario ON asistencias (id_usuario);
/* select * from user_indexes where table_name='ASISTENCIAS'; */
/
CREATE TABLE tipo_justificacion(
    id       NUMBER GENERATED ALWAYS AS IDENTITY,
    nombre   VARCHAR2(30) UNIQUE NOT NULL,

    CONSTRAINT tipo_justificacion_pk PRIMARY KEY (id)  
);
/
CREATE TABLE justificacion_estados(
    id      NUMBER GENERATED ALWAYS AS IDENTITY,
    nombre  VARCHAR2(50) UNIQUE NOT NULL,

    CONSTRAINT justificacion_estado_pk PRIMARY KEY (id)
);
CREATE TABLE justificaciones (
    id              NUMBER GENERATED ALWAYS AS IDENTITY,
    id_usuario      NUMBER NOT NULL, /* idx */ 
    fecha           DATE NOT NULL, /* hago un 1check para q sea como maximo sysdate + 7? */
    id_tipo         NUMBER NOT NULL, /* cumpleaños, medica, etc */
    comentario      VARCHAR2(200),
    id_estado       NUMBER NOT NULL,  /* aprobado, rechazado, pendiente */
    id_admin        NUMBER,
    fecha_revision  DATE,

    CONSTRAINT justificaciones_pk PRIMARY KEY (id)
);
ALTER TABLE justificaciones ADD CONSTRAINT justificaciones_fk_usuario FOREIGN KEY (id_usuario) REFERENCES usuarios(id);
ALTER TABLE justificaciones ADD CONSTRAINT justificaciones_fk_tipo FOREIGN KEY (id_tipo) REFERENCES tipo_justificacion(id);
ALTER TABLE justificaciones ADD CONSTRAINT justificaciones_fk_estado FOREIGN KEY (id_estado) REFERENCES justificacion_estados(id);
ALTER TABLE justificaciones ADD CONSTRAINT justificaciones_fk_admin FOREIGN KEY (id_admin) REFERENCES usuarios(id);
ALTER TABLE justificaciones ADD CONSTRAINT justificaciones_uk_usuario_fecha UNIQUE (id_usuario, fecha);
CREATE INDEX idx_justificaciones_fecha ON justificaciones (fecha);
CREATE INDEX idx_justificaciones_usuario ON justificaciones (id_usuario);
/
CREATE TABLE log_asistencias(
    id                   NUMBER GENERATED ALWAYS AS IDENTITY,
    id_asistencia        NUMBER NOT NULL,
    id_usuario           NUMBER NOT NULL, /* idx */
    fecha                DATE NOT NULL, /* idx */
    hora_entrada         DATE, /* NOT NULL */
    hora_salida          DATE, /* checkear que exista la hora entrada? */
    estado               VARCHAR2(50) NOT NULL,
    id_admin             NUMBER,
    fecha_modificacion   DATE,
    user_database        VARCHAR(30),
    accion               VARCHAR2(10) NOT NULL, /* INSERT, UPDATE, DELETE */

    CONSTRAINT log_asistencias_pk PRIMARY KEY (id)
);
/ 
CREATE TABLE log_justificaciones (
    id                  NUMBER GENERATED ALWAYS AS IDENTITY,
    id_justificacion    NUMBER NOT NULL,
    id_usuario          NUMBER NOT NULL,
    fecha               DATE NOT NULL, /* hago un 1check para q sea como maximo sysdate + 7? */
    tipo                VARCHAR2(30) NOT NULL,
    comentario          VARCHAR2(200),
    estado              VARCHAR2(50) NOT NULL,
    id_admin            NUMBER,
    fecha_modificacion  DATE,
    accion              VARCHAR2(10) NOT NULL, /* INSERT, UPDATE, DELETE */
    user_database       VARCHAR(30),
    CONSTRAINT log_justificaciones_pk PRIMARY KEY (id)
);
CREATE INDEX idx_log_justificaciones_usuario ON log_justificaciones (id_usuario);
/
CREATE TABLE configuraciones (
    id        NUMBER GENERATED ALWAYS AS IDENTITY,
    clave     VARCHAR2(50) UNIQUE NOT NULL,
    valor     VARCHAR2(100) NOT NULL,
    tipo      VARCHAR2(20) NOT NULL,

    CONSTRAINT configuraciones_pk PRIMARY KEY (id)
);
/
CREATE TABLE festivos (
    id                   NUMBER GENERATED ALWAYS AS IDENTITY,
    dia                  NUMBER(2) NOT NULL,
    mes                  NUMBER(2) NOT NULL,
    mca_repetible        CHAR(1),
    fecha_efecto         DATE DEFAULT SYSDATE NOT NULL,
    descripcion          VARCHAR2(200),

    CONSTRAINT festivos_pk PRIMARY KEY (id),
    CONSTRAINT festivos_ck_mca_repetible CHECK (mca_repetible IN ('S','N')),
    CONSTRAINT festivos_ck_dia CHECK (dia BETWEEN 1 AND 31),
    CONSTRAINT festivos_ck_mes CHECK (mes BETWEEN 1 AND 12) 
);
/
CREATE TABLE horarios (
    id      NUMBER GENERATED ALWAYS AS IDENTITY,
    nombre  VARCHAR2(30) UNIQUE,  -- para guardar como "nombre de perfil"

    CONSTRAINT horarios_pk PRIMARY KEY (id)
);
/
CREATE TABLE horario_empleados (
    id           NUMBER GENERATED ALWAYS AS IDENTITY,
    id_empleado  NUMBER UNIQUE NOT NULL,
    id_horario   NUMBER NOT NULL,

    CONSTRAINT horario_empleados_pk PRIMARY KEY (id)
);
ALTER TABLE horario_empleados ADD CONSTRAINT horario_empleados_fk_empleado FOREIGN KEY (id_empleado) REFERENCES empleados(id);
ALTER TABLE horario_empleados ADD CONSTRAINT horario_empleados_fk_horario FOREIGN KEY (id_horario) REFERENCES horarios(id);
/
CREATE TABLE horario_detalle(
    id           NUMBER GENERATED ALWAYS AS IDENTITY,
    id_horario   NUMBER NOT NULL,
    dia_semana   NUMBER(1) NOT NULL, --1: Domingo, 4: Miercoles, ... , 7: Sabado :D
    hora_entrada DATE NOT NULL,
    hora_salida  DATE NOT NULL,
    
    CONSTRAINT horario_detalle_pk PRIMARY KEY (id),
    CONSTRAINT horarios_ck_dia CHECK (dia_semana BETWEEN 1 AND 7)
);
ALTER TABLE horario_detalle ADD CONSTRAINT horario_detalle_fk_horario FOREIGN KEY (id_horario) REFERENCES horarios(id);
ALTER TABLE horario_detalle ADD CONSTRAINT horario_detalle_ck_horas CHECK (hora_salida > hora_entrada);

/* select * from user_objects where object_type='TABLE' order by CREATED desc; */
/* ALTER TABLE asistencia_estados MODIFY id GENERATED ALWAYS AS IDENTITY
(
  START WITH 1
);
 */
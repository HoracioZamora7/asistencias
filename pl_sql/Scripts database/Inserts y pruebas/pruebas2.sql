select * from user_objects where object_type='TABLE' order by CREATED desc;

describe asistencias; 
describe usuarios;

describe asistencias_pkg

DECLARE
    var1 NUMBER;
BEGIN
    insert INTO asistencia_estados(nombre) VALUES ('Test') RETURNING id INTO var1;
    DBMS_OUTPUT.PUT_LINE('Valor retornado: ' || var1);
    rollback;
END;

select * from ASISTENCIAS where FECHA = TRUNC(SYSDATE);


describe usuarios


update usuarios set contrasenia = '$2a$10$llfwbsHqA/bjQMBgJVLtF.zAQJ9DY9yGapOI/9UpGqmOhJbBTaQAa';
select * from usuarios;
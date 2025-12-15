CREATE OR REPLACE PACKAGE festivos_pkg
AS
   --
   PROCEDURE crear_festivo (p_dia IN NUMBER,
                            p_mes IN NUMBER,
                            p_mca_repetible IN CHAR,
                            p_fecha_efecto IN DATE,
                            p_descripcion IN VARCHAR2);   
   --
   FUNCTION es_festivo (p_fecha IN DATE)
   RETURN BOOLEAN;
   --
END festivos_pkg;
/
CREATE OR REPLACE PACKAGE BODY festivos_pkg
IS
   --
   PROCEDURE crear_festivo (p_dia IN NUMBER,
                            p_mes IN NUMBER,
                            p_mca_repetible IN CHAR,
                            p_fecha_efecto IN DATE,
                            p_descripcion IN VARCHAR2)
   IS
   BEGIN
      INSERT INTO festivos (dia, mes, mca_repetible, fecha_efecto, descripcion)
      VALUES (p_dia, p_mes, p_mca_repetible, p_fecha_efecto, p_descripcion);
      COMMIT;
   END crear_festivo;
   --
   FUNCTION es_festivo (p_fecha IN DATE)
   RETURN BOOLEAN
   IS
      --
      l_dia NUMBER := TO_NUMBER(TO_CHAR(p_fecha, 'DD'));
      l_mes NUMBER := TO_NUMBER(TO_CHAR(p_fecha, 'MM'));
      l_anio NUMBER := TO_NUMBER(TO_CHAR(p_fecha, 'YYYY'));
      l_count NUMBER;
      --
   BEGIN
      SELECT COUNT(*)
      INTO l_count
      FROM festivos
      WHERE dia = l_dia
        AND mes = l_mes
        AND (mca_repetible = 'S' OR 
            (mca_repetible = 'N' AND EXTRACT(YEAR FROM fecha_efecto) = l_anio));
      --
      RETURN l_count > 0;
      --
   EXCEPTION 
      WHEN OTHERS THEN 
         --
         ROLLBACK;
         --
         DBMS_OUTPUT.PUT_LINE('[festivos_pkg.es_festivo] Error: ' || SQLERRM);
         --
   END es_festivo;
   --
END festivos_pkg;
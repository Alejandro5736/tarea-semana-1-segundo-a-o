SET SERVEROUTPUT ON;

DECLARE
   
    v_nro_cli          cliente.nro_cliente%TYPE;
    v_run_fmt          VARCHAR2(20);
    v_nom_cli          VARCHAR2(100);
    v_tipo_cli         tipo_cliente.nombre_tipo_cliente%TYPE;
    v_monto_total      NUMBER := 0;
    
    
    v_pesos_final      NUMBER := 0;
    v_valor_tramo      NUMBER := 0;
    
    v_anno_proceso     NUMBER := EXTRACT(YEAR FROM SYSDATE) - 1;
BEGIN
   
 
    SELECT 
        c.nro_cliente,
        TO_CHAR(c.numrun, '99G999G999') || '-' || c.dvrun,
        c.pnombre || ' ' || c.snombre || ' ' || c.appaterno || ' ' || c.apmaterno,
        tc.nombre_tipo_cliente,
        NVL((SELECT SUM(monto_solicitado) FROM credito_cliente 
             WHERE nro_cliente = c.nro_cliente AND EXTRACT(YEAR FROM fecha_solic_cred) = v_anno_proceso), 0)
    INTO v_nro_cli, v_run_fmt, v_nom_cli, v_tipo_cli, v_monto_total
    FROM cliente c
    JOIN tipo_cliente tc ON c.cod_tipo_cliente = tc.cod_tipo_cliente
    WHERE c.numrun = :b_run_cliente;

  
    IF v_monto_total > 0 THEN
        v_pesos_final := :b_peso_normal; 
        
    
        IF v_monto_total < :b_tramo_1 THEN 
            v_valor_tramo := :b_peso_extra_t1;
        ELSIF v_monto_total BETWEEN :b_tramo_1 AND :b_tramo_2 THEN 
            v_valor_tramo := :b_peso_extra_t2;
        ELSE 
            v_valor_tramo := :b_peso_extra_t3;
        END IF;
        
       
        v_pesos_final := v_pesos_final + (TRUNC(v_monto_total / 100000) * v_valor_tramo);
    END IF;

    
    DELETE FROM cliente_todosuma WHERE nro_cliente = v_nro_cli;
    
 
    INSERT INTO cliente_todosuma VALUES (v_nro_cli, v_run_fmt, v_nom_cli, v_tipo_cli, v_monto_total, v_pesos_final);
    
    COMMIT; 
    DBMS_OUTPUT.PUT_LINE('Procesado: ' || v_nom_cli || ' | Pesos: ' || v_pesos_final);
END;
/
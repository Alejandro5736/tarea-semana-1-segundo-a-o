DECLARE
    v_nom_cred          credito.nombre_credito%TYPE;
    v_tasa_int          NUMBER := 0;
    v_u_nro             NUMBER;
    v_u_fec             DATE;
    v_u_val             NUMBER;
    v_conteo_prev       NUMBER := 0;
    v_nuevo_valor       NUMBER;
BEGIN
  
    SELECT cr.nombre_credito INTO v_nom_cred
    FROM credito_cliente cc 
    JOIN credito cr ON cc.cod_credito = cr.cod_credito
    WHERE cc.nro_solic_credito = :b_solic;

    IF v_nom_cred = 'Crédito Hipotecario' THEN
        IF :b_cant_post = 1 THEN v_tasa_int := 0; ELSE v_tasa_int := 0.005; END IF;
    ELSIF v_nom_cred = 'Crédito de Consumo' THEN 
        v_tasa_int := 0.01;
    ELSIF v_nom_cred = 'Crédito Automotriz' THEN 
        v_tasa_int := 0.02;
    END IF;

    SELECT MAX(nro_cuota) INTO v_u_nro FROM cuota_credito_cliente WHERE nro_solic_credito = :b_solic;
    
    SELECT fecha_venc_cuota, valor_cuota 
    INTO v_u_fec, v_u_val
    FROM cuota_credito_cliente 
    WHERE nro_solic_credito = :b_solic AND nro_cuota = v_u_nro;

    SELECT COUNT(*) INTO v_conteo_prev 
    FROM credito_cliente
    WHERE nro_cliente = :b_nro_cli 
    AND EXTRACT(YEAR FROM fecha_solic_cred) = EXTRACT(YEAR FROM SYSDATE) - 1;

    IF v_conteo_prev > 1 THEN
        UPDATE cuota_credito_cliente 
        SET fecha_pago_cuota = fecha_venc_cuota, 
            monto_pagado = valor_cuota, 
            saldo_por_pagar = 0
        WHERE nro_solic_credito = :b_solic AND nro_cuota = v_u_nro;
    END IF;


    FOR i IN 1..:b_cant_post LOOP
        
        
        v_nuevo_valor := v_u_val * (1 + v_tasa_int);
        
        INSERT INTO cuota_credito_cliente (
            nro_solic_credito, nro_cuota, fecha_venc_cuota, 
            valor_cuota, monto_pagado, fecha_pago_cuota, 
            saldo_por_pagar, cod_forma_pago
        )
        VALUES (
            :b_solic, 
            v_u_nro + i, 
            ADD_MONTHS(v_u_fec, i), 
            v_nuevo_valor, 
            NULL, 
            NULL, 
            NULL, 
            NULL  
        );
    END LOOP;

    COMMIT;
    DBMS_OUTPUT.PUT_LINE('Proceso completado para solicitud ' || :b_solic);
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('Error en el proceso: ' || SQLERRM);
END;

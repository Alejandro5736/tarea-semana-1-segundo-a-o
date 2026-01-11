SELECT * FROM cliente_todosuma WHERE nro_cliente = 5;



SELECT nro_solic_credito, nro_cuota, fecha_venc_cuota, valor_cuota, saldo_por_pagar
FROM cuota_credito_cliente
WHERE nro_solic_credito IN (2001, 3004, 2004)
ORDER BY nro_solic_credito, nro_cuota DESC;





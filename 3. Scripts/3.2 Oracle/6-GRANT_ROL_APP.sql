/* ============================================================
   PROYECTO: MERCADO DIRECTO - ORACLE
   GRANTS DE APLICACION (rol_aplicacion / app_service)
   ============================================================
   Cuando ejecutar esto: DESPUES de correr, en este orden:
     1) 1-SCRIPT_CONFIGURACION_INICIAL.sql    (crea rol_aplicacion)
     2) 2-SCRIPT_CREACION_TABLAS.sql          (crea las tablas)
     3) 4-SCRIPT_FUNCIONES_PROCEDIMIENTOS.sql (crea las funciones/SP)
     4) 8-SCRIPT_PREGUNTA_NEGOCIO.sql         (crea fn_volumen_por_centro
                                               y sp_inventario_por_lote)

   Con que usuario conectarse: MD_OWNER.
   Los objetos (tablas, funciones, procedimientos) pertenecen a
   MD_OWNER, asi que solo MD_OWNER (o alguien con privilegio
   GRANT ANY OBJECT PRIVILEGE, como bryan/rol_dba) puede otorgar
   privilegios sobre ellos. Lo mas simple y explicito es conectar
   como MD_OWNER y correr este script tal cual.

   Filosofia de los permisos:
     - Tablas de CATALOGO / REFERENCIA (cat_maestro, cat_detalle,
       departamento, provincia, distrito, tipo_vehiculo): la app
       solo LEE estos valores, no los mantiene. Se otorga SELECT
       unicamente. Si en el futuro la app necesita un CRUD de
       administracion de catalogos, se amplia puntualmente.
     - Tablas TRANSACCIONALES de operacion diaria (centro_acopio,
       vehiculo, transportista, lote, recepcion_acopio, pago,
       entrega): SELECT, INSERT y UPDATE. No se otorga DELETE: el
       historial no se borra, los registros cambian de estado.
     - Tablas con trazabilidad (movimiento_inventario, ruta_pedido,
       ruta_reparto): solo SELECT. Se modifican unicamente a traves
       de los procedimientos (sp_registrar_movimiento_inventario,
       sp_asignar_pedido_a_ruta, sp_actualizar_estado_ruta), que
       se ejecutan con los privilegios de MD_OWNER.
   ============================================================ */


/* ============================================================
   1. TABLAS DE CATALOGO / REFERENCIA -> SOLO LECTURA
   ============================================================ */

GRANT SELECT ON MD_OWNER.cat_maestro   TO rol_aplicacion;
GRANT SELECT ON MD_OWNER.cat_detalle   TO rol_aplicacion;
GRANT SELECT ON MD_OWNER.departamento  TO rol_aplicacion;
GRANT SELECT ON MD_OWNER.provincia     TO rol_aplicacion;
GRANT SELECT ON MD_OWNER.distrito      TO rol_aplicacion;
GRANT SELECT ON MD_OWNER.tipo_vehiculo TO rol_aplicacion;


/* ============================================================
   2. TABLAS TRANSACCIONALES
   ============================================================ */

GRANT SELECT, INSERT, UPDATE ON MD_OWNER.centro_acopio  TO rol_aplicacion;
GRANT SELECT, INSERT, UPDATE ON MD_OWNER.vehiculo       TO rol_aplicacion;
GRANT SELECT, INSERT, UPDATE ON MD_OWNER.transportista  TO rol_aplicacion;

GRANT SELECT, INSERT, UPDATE ON MD_OWNER.lote             TO rol_aplicacion;
GRANT SELECT, INSERT, UPDATE ON MD_OWNER.recepcion_acopio TO rol_aplicacion;
GRANT SELECT, INSERT, UPDATE ON MD_OWNER.pago             TO rol_aplicacion;
GRANT SELECT, INSERT, UPDATE ON MD_OWNER.entrega          TO rol_aplicacion;

GRANT SELECT ON MD_OWNER.movimiento_inventario TO rol_aplicacion;
GRANT SELECT ON MD_OWNER.ruta_pedido           TO rol_aplicacion;
GRANT SELECT ON MD_OWNER.ruta_reparto          TO rol_aplicacion;


/* ============================================================
   3. EXECUTE SOBRE FUNCIONES Y PROCEDIMIENTOS
   ============================================================
   Sin esto, app_service no puede invocar la logica de negocio
   centralizada (sp_registrar_movimiento_inventario, etc.), que es
   la unica via de escritura sobre las tablas de solo lectura.
   ------------------------------------------------------------ */

GRANT EXECUTE ON MD_OWNER.fn_stock_actual_lote             TO rol_aplicacion;
GRANT EXECUTE ON MD_OWNER.sp_registrar_movimiento_inventario TO rol_aplicacion;
GRANT EXECUTE ON MD_OWNER.fn_capacidad_disponible_centro    TO rol_aplicacion;
GRANT EXECUTE ON MD_OWNER.sp_asignar_pedido_a_ruta          TO rol_aplicacion;
GRANT EXECUTE ON MD_OWNER.fn_monto_total_pagado_pedido      TO rol_aplicacion;
GRANT EXECUTE ON MD_OWNER.sp_actualizar_estado_ruta         TO rol_aplicacion;
GRANT EXECUTE ON MD_OWNER.fn_volumen_por_centro             TO rol_aplicacion;
GRANT EXECUTE ON MD_OWNER.sp_inventario_por_lote            TO rol_aplicacion;

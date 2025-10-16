WITH capitalizacion AS (
    SELECT
        CASE WHEN OACQ.CancelOpt = 1 THEN 0 ELSE 1 END AS Flag_Cancelado,
        OACQ.DprArea,
        1 AS Flag_MovDireccion,
        OACQ.PostDate AS Id_fechaMovActivoFijo,
        ACQ1.ItemCode AS Cod_ActivoFijo,
        COALESCE(OSRN.DistNumber, OITM.U_itemcode) AS Cod_SerieProducto,
        ACQ1.Quantity AS Cant_MovActivoFijo,
        ACQ1.LineTotal AS Monto_MovActivoFijo,
        ACQ1.LineTotal AS Monto_MovActivoFijoValorizada,
        ACQ1.Quantity AS Cant_MovActivoFijoValorizada,
        ACQ1.TransType AS Cod_TipoTransaccion,
        ACQ1.DocEntry AS DocID,
        ACQ1.Remarks AS Txt_Comentario,
        CASE WHEN ACQ1.Partial = 'Y' THEN 1 ELSE 0 END AS Flag_MovParcialActivoFijo,
        'Capitalizacion' AS Nombre_TipoMovimientoActivoFijo,
        'OACQ' AS Cod_TipoMovimientoActivoFijo,
        COALESCE(OACQ.TransId, -1) AS TransId,
        COALESCE(OACQ.U_TMCap, '-1') AS Cod_SubTipoMovimientoActivoFijo
    FROM TecnoFast.dbo.ACQ1
    INNER JOIN TecnoFast.dbo.OACQ ON OACQ.DocEntry = ACQ1.DocEntry
    INNER JOIN TecnoFast.dbo.OITM ON ACQ1.ItemCode = OITM.ItemCode AND OITM.ItemType = 'F'
    LEFT JOIN TecnoFast.dbo.OSRN ON OITM.ItemCode = OSRN.DistNumber
    WHERE OACQ.CancelOpt = 1 AND YEAR(OACQ.PostDate) = 2024
),

depreciacion_manual AS (
    SELECT
        CASE WHEN OMDP.CancelOpt = 1 THEN 0 ELSE 1 END AS Flag_Cancelado,
        OMDP.DprArea,
        -1 AS Flag_MovDireccion,
        OMDP.PostDate AS Id_fechaMovActivoFijo,
        MDP1.ItemCode AS Cod_ActivoFijo,
        COALESCE(OSRN.DistNumber, OITM.U_itemcode) AS Cod_SerieProducto,
        MDP1.Quantity AS Cant_MovActivoFijo,
        MDP1.LineTotal AS Monto_MovActivoFijo,
        MDP1.LineTotal * -1 AS Monto_MovActivoFijoValorizada,
        MDP1.Quantity * -1 AS Cant_MovActivoFijoValorizada,
        MDP1.TransType AS Cod_TipoTransaccion,
        MDP1.DocEntry AS DocID,
        MDP1.Remarks AS Txt_Comentario,
        CASE WHEN MDP1.Partial = 'Y' THEN 1 ELSE 0 END AS Flag_MovParcialActivoFijo,
        'Depreciación Manual' AS Nombre_TipoMovimientoActivoFijo,
        'OMDP' AS Cod_TipoMovimientoActivoFijo,
        COALESCE(OMDP.TransId, -1) AS TransId,
        COALESCE(OMDP.U_TMCap, '-1') AS Cod_SubTipoMovimientoActivoFijo
    FROM TecnoFast.dbo.MDP1
    INNER JOIN TecnoFast.dbo.OMDP ON OMDP.DocEntry = MDP1.DocEntry
    INNER JOIN TecnoFast.dbo.OITM ON MDP1.ItemCode = OITM.ItemCode AND OITM.ItemType = 'F'
    LEFT JOIN TecnoFast.dbo.OSRN ON OITM.ItemCode = OSRN.DistNumber
    WHERE OMDP.DprArea = 'FINANCIERA' AND OMDP.CancelOpt = 1 AND YEAR(OMDP.PostDate) = 2025
),

baja AS (
    SELECT
        CASE WHEN ORTI.CancelOpt = 1 THEN 0 ELSE 1 END AS Flag_Cancelado,
        ORTI.DprArea,
        -1 AS Flag_MovDireccion,
        ORTI.PostDate AS Id_fechaMovActivoFijo,
        RTI1.ItemCode AS Cod_ActivoFijo,
        COALESCE(OSRN.DistNumber, OITM.U_itemcode) AS Cod_SerieProducto,
        RTI1.Quantity AS Cant_MovActivoFijo,
        RTI1.LineTotal AS Monto_MovActivoFijo,
        RTI1.LineTotal * -1 AS Monto_MovActivoFijoValorizada,
        RTI1.Quantity * -1 AS Cant_MovActivoFijoValorizada,
        RTI1.TransType AS Cod_TipoTransaccion,
        RTI1.DocEntry AS DocID,
        RTI1.Remarks AS Txt_Comentario,
        CASE WHEN RTI1.Partial = 'Y' THEN 1 ELSE 0 END AS Flag_MovParcialActivoFijo,
        'Baja' AS Nombre_TipoMovimientoActivoFijo,
        'ORTI' AS Cod_TipoMovimientoActivoFijo,
        COALESCE(ORTI.TransId, -1) AS TransId,
        COALESCE(ORTI.U_TMCap, '-1') AS Cod_SubTipoMovimientoActivoFijo
    FROM TecnoFast.dbo.RTI1
    INNER JOIN TecnoFast.dbo.ORTI ON ORTI.DocEntry = RTI1.DocEntry
    INNER JOIN TecnoFast.dbo.OITM ON RTI1.ItemCode = OITM.ItemCode AND OITM.ItemType = 'F'
    LEFT JOIN TecnoFast.dbo.OSRN ON OITM.ItemCode = OSRN.DistNumber
    WHERE ORTI.CancelOpt = 1 AND YEAR(ORTI.PostDate) = 2024
),

depreciacion_automatica AS (
    SELECT
        CASE WHEN ODRN.Canceled = 'N' THEN 0 ELSE 1 END AS Flag_Cancelado,
        ODRN.DprArea,
        -1 AS Flag_MovDireccion,
        ODRN.KeyDate AS Id_fechaMovActivoFijo,
        DRN2.ItemCode AS Cod_ActivoFijo,
        COALESCE(OSRN.DistNumber, OITM.U_itemcode) AS Cod_SerieProducto,
        0 AS Cant_MovActivoFijo,
        (DRN2.OrdDprAmt + DRN2.SpDprAmt) AS Monto_MovActivoFijo,
        (DRN2.OrdDprAmt + DRN2.SpDprAmt) * -1 AS Monto_MovActivoFijoValorizada,
        0 AS Cant_MovActivoFijoValorizada,
        ODRN.TransType AS Cod_TipoTransaccion,
        DRN1.DocEntry AS DocID,
        'No existe' AS Txt_Comentario,
        0 AS Flag_MovParcialActivoFijo,
        'Depreciación Automatica' AS Nombre_TipoMovimientoActivoFijo,
        'ODRN' AS Cod_TipoMovimientoActivoFijo,
        COALESCE(DRN1.TransId, -1) AS TransId,
        '-1' AS Cod_SubTipoMovimientoActivoFijo,
        NULL AS Project
    FROM TecnoFast.dbo.DRN2
    INNER JOIN TecnoFast.dbo.DRN1 ON DRN2.DocEntry = DRN1.DocEntry AND DRN2.AcctDtn = DRN1.AcctDtn
    INNER JOIN TecnoFast.dbo.ODRN ON ODRN.DocEntry = DRN1.DocEntry
    INNER JOIN TecnoFast.dbo.OITM ON DRN2.ItemCode = OITM.ItemCode AND OITM.ItemType = 'F'
    LEFT JOIN TecnoFast.dbo.OSRN ON OITM.ItemCode = OSRN.DistNumber
    WHERE ODRN.DprArea = 'FINANCIERA' AND ODRN.Canceled = 'N' AND YEAR(ODRN.KeyDate) = 2024
)

SELECT
    CAST(FORMAT(Id_fechaMovActivoFijo, 'yyyyMMdd') AS INT) AS Id_FechaMovActivoFijo,
    Cod_ActivoFijo,
    Cod_SerieProducto,
    'CLP' AS Cod_MonedaOperacion,
    'CLP' AS Cod_MonedaLocal,
    'SYS' AS Cod_MonedaSys,
    CAST(Flag_MovParcialActivoFijo AS BIT) AS Flag_MovParcialActivoFijo,
    Flag_MovDireccion AS Id_MovimientoDireccion,
    CAST(Cant_MovActivoFijo AS DECIMAL(19,6)) AS Cant_MovActivoFijoDef,
    Cod_TipoTransaccion,
    CAST(0 AS BIT) AS Flag_AjusteCantMovActivoFijo,
    CAST(Monto_MovActivoFijo AS DECIMAL(19,6)) AS Monto_MovActivoFijoDef,
    CAST(0 AS BIT) AS Flag_AjusteMontoMovActivoFijo,
    CAST(NULL AS DECIMAL(19,6)) AS Monto_CantValorActivoFijo,
    CAST(NULL AS BIT) AS Flag
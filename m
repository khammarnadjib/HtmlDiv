
Valeur_Agg =
VAR SelectedUnit =
    SELECTEDVALUE ( 'Unit'[Order], 0 )
RETURN
    SWITCH (
        SelectedUnit,
        0,
            SUM (
                'acc_cashbreak Aggregated Table'[NB Suspense]
            ),
        1,
            SUM (
                'acc_cashbreak Aggregated Table'[Montant EUR]
            ),
        2,
            SUM (
                'acc_cashbreak Aggregated Table'[Montant USD]
            ),
        BLANK()
    )




-------------


Moyenne_30J =
VAR DatesDisponibles =
    CALCULATETABLE (
        SELECTCOLUMNS (
            VALUES (
                'acc_cashbreak Aggregated Table'[dat_eff]
            ),
            "SnapshotDate",
                'acc_cashbreak Aggregated Table'[dat_eff]
        ),
        REMOVEFILTERS ( 'Calendar' ),
        REMOVEFILTERS (
            'acc_cashbreak Aggregated Table'[dat_eff]
        )
    )

VAR DerniereDate =
    MAXX ( DatesDisponibles, [SnapshotDate] )

VAR Last30 =
    TOPN (
        30,
        FILTER (
            DatesDisponibles,
            [SnapshotDate] <= DerniereDate
        ),
        [SnapshotDate], DESC
    )

RETURN
    AVERAGEX (
        Last30,
        VAR d = [SnapshotDate]
        RETURN
            CALCULATE (
                [Valeur_Agg],
                REMOVEFILTERS ( 'Calendar' ),
                REMOVEFILTERS (
                    'acc_cashbreak Aggregated Table'[dat_eff]
                ),
                'acc_cashbreak Aggregated Table'[dat_eff] = d
            )
    )

-----------

Moyenne_30J_Precedente =
VAR DatesDisponibles =
    CALCULATETABLE (
        SELECTCOLUMNS (
            VALUES (
                'acc_cashbreak Aggregated Table'[dat_eff]
            ),
            "SnapshotDate",
                'acc_cashbreak Aggregated Table'[dat_eff]
        ),
        REMOVEFILTERS ( 'Calendar' ),
        REMOVEFILTERS (
            'acc_cashbreak Aggregated Table'[dat_eff]
        )
    )

VAR DerniereDate =
    MAXX ( DatesDisponibles, [SnapshotDate] )

VAR DatePrecedente =
    MAXX (
        FILTER (
            DatesDisponibles,
            [SnapshotDate] < DerniereDate
        ),
        [SnapshotDate]
    )

VAR Last30J1 =
    TOPN (
        30,
        FILTER (
            DatesDisponibles,
            [SnapshotDate] <= DatePrecedente
        ),
        [SnapshotDate], DESC
    )

RETURN
    AVERAGEX (
        Last30J1,
        VAR d = [SnapshotDate]
        RETURN
            CALCULATE (
                [Valeur_Agg],
                REMOVEFILTERS ( 'Calendar' ),
                REMOVEFILTERS (
                    'acc_cashbreak Aggregated Table'[dat_eff]
                ),
                'acc_cashbreak Aggregated Table'[dat_eff] = d
            )
    )


----------


Variation_Daily =
DIVIDE (
    [Moyenne_30J] - [Moyenne_30J_Precedente],
    [Moyenne_30J_Precedente]
)


-----------


Valeur_Monthly =
VAR DatesDisponibles =
    CALCULATETABLE (
        SELECTCOLUMNS (
            VALUES (
                'acc_cashbreak Aggregated Table'[dat_eff]
            ),
            "SnapshotDate",
                'acc_cashbreak Aggregated Table'[dat_eff]
        ),
        REMOVEFILTERS ( 'Calendar' ),
        REMOVEFILTERS (
            'acc_cashbreak Aggregated Table'[dat_eff]
        )
    )

VAR DerniereDate =
    MAXX ( DatesDisponibles, [SnapshotDate] )

VAR DernierSnapshotMois =
    MAXX (
        FILTER (
            DatesDisponibles,
            EOMONTH ( [SnapshotDate], 0 )
                = EOMONTH ( DerniereDate, 0 )
        ),
        [SnapshotDate]
    )

RETURN
    CALCULATE (
        [Valeur_Agg],
        REMOVEFILTERS ( 'Calendar' ),
        REMOVEFILTERS (
            'acc_cashbreak Aggregated Table'[dat_eff]
        ),
        'acc_cashbreak Aggregated Table'[dat_eff]
            = DernierSnapshotMois
    )


--------


Valeur_Monthly_Precedente =
VAR DatesDisponibles =
    CALCULATETABLE (
        SELECTCOLUMNS (
            VALUES (
                'acc_cashbreak Aggregated Table'[dat_eff]
            ),
            "SnapshotDate",
                'acc_cashbreak Aggregated Table'[dat_eff]
        ),
        REMOVEFILTERS ( 'Calendar' ),
        REMOVEFILTERS (
            'acc_cashbreak Aggregated Table'[dat_eff]
        )
    )

VAR DerniereDate =
    MAXX ( DatesDisponibles, [SnapshotDate] )

VAR DernierSnapshotMoisPrecedent =
    MAXX (
        FILTER (
            DatesDisponibles,
            EOMONTH ( [SnapshotDate], 0 )
                = EOMONTH ( DerniereDate, -1 )
        ),
        [SnapshotDate]
    )

RETURN
    CALCULATE (
        [Valeur_Agg],
        REMOVEFILTERS ( 'Calendar' ),
        REMOVEFILTERS (
            'acc_cashbreak Aggregated Table'[dat_eff]
        ),
        'acc_cashbreak Aggregated Table'[dat_eff]
            = DernierSnapshotMoisPrecedent
    )


-------


Variation_Monthly =
DIVIDE (
    [Valeur_Monthly] - [Valeur_Monthly_Precedente],
    [Valeur_Monthly_Precedente]
)

--------


Variation Agg % =
VAR VisionSelected =
    SELECTEDVALUE (
        'Aged Balance Parameter'[Aged Balance Parameter Order],
        0
    )

RETURN
    SWITCH (
        VisionSelected,
        0, [Variation_Daily],
        1, [Variation_Monthly],
        BLANK()
    )



















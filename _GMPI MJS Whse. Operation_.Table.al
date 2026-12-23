table 70102 "MJS Whse. Operation"
{
    // 26.1.0.56: one row per warehouse write the web app sent with an
    // "operationId" (Register Pick, Register Put-away, Register Movement, Bin
    // Count). Inserted in the same transaction as the BC registration, so the
    // row exists if and only if BC committed that operation. The web app reads
    // it back (warehouseOperations) to reconcile a timeout or a crash without
    // registering twice, and a repeated call with the same id is a no-op.
    Caption = 'Warehouse App Operation';
    DataClassification = CustomerContent;
    // 26.1.0.65: the warehouseOperations API page reads this table directly, and
    // BC answers 403 when the web app's user has no permission set for it, which
    // stops every register action. Read only; writes stay with codeunit
    // "MJS Whse. Operation Mgt.".
    InherentPermissions = R;

    fields
    {
        field(1; "Operation ID"; Guid)
        {
            Caption = 'Operation ID';
        }
        field(2; "Operation Type"; Code[30])
        {
            Caption = 'Operation Type';
        }
        field(3; "Document No."; Code[20])
        {
            Caption = 'Document No.';
        }
        field(4; "Activity No."; Code[20])
        {
            Caption = 'Activity No.';
        }
        field(5; "Registered No."; Code[20])
        {
            Caption = 'Registered No.';
        }
        field(6; Quantity; Decimal)
        {
            Caption = 'Quantity';
            DecimalPlaces = 0 : 5;
        }
        field(7; "Line Count"; Integer)
        {
            Caption = 'Line Count';
        }
        field(8; "Request Hash"; Text[64])
        {
            Caption = 'Request Hash';
        }
        field(9; "Created At"; DateTime)
        {
            Caption = 'Created At';
        }
        field(10; "Created By"; Code[50])
        {
            Caption = 'Created By';
            DataClassification = EndUserIdentifiableInformation;
        }
        // 26.1.0.57 (V56-R2): the location the operation wrote to, so the web
        // app can check a replayed operation against the caller's location
        // scope. Blank on rows written by 26.1.0.56.
        field(11; "Location Code"; Code[10])
        {
            Caption = 'Location Code';
        }
    }
    keys
    {
        key(PK; "Operation ID")
        {
            Clustered = true;
        }
        key(Document; "Operation Type", "Document No.") { }
    }
}

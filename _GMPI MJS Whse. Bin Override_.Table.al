table 70103 "MJS Whse. Bin Override"
{
    // AL-CR-04/05 (26.1.0.56): audit record for the Inventory Controller. One
    // row each time the warehouse app registers a put-away or movement in a
    // bin other than the one BC suggested, with the reason the stock in-charge
    // gave. Written in the registration's own transaction, so a refused
    // registration leaves no row. Shown in BC on "Warehouse App Bin Overrides".
    Caption = 'Warehouse App Bin Override';
    DataClassification = CustomerContent;
    LookupPageId = "MJS Whse. Bin Overrides";
    DrillDownPageId = "MJS Whse. Bin Overrides";

    fields
    {
        field(1; "Entry No."; Integer)
        {
            Caption = 'Entry No.';
            AutoIncrement = true;
        }
        field(2; "Activity Type"; Enum "Warehouse Activity Type")
        {
            Caption = 'Activity Type';
        }
        field(3; "Activity No."; Code[20])
        {
            Caption = 'Activity No.';
        }
        field(4; "Activity Line No."; Integer)
        {
            Caption = 'Activity Line No.';
        }
        field(5; "Action Type"; Enum "Warehouse Action Type")
        {
            Caption = 'Action Type';
        }
        field(6; "Location Code"; Code[10])
        {
            Caption = 'Location Code';
        }
        field(7; "Item No."; Code[20])
        {
            Caption = 'Item No.';
        }
        field(8; "Variant Code"; Code[10])
        {
            Caption = 'Variant Code';
        }
        field(9; "Unit of Measure Code"; Code[10])
        {
            Caption = 'Unit of Measure Code';
        }
        field(10; "Lot No."; Code[50])
        {
            Caption = 'Lot No.';
        }
        field(11; "Suggested Bin Code"; Code[20])
        {
            Caption = 'Suggested Bin Code';
        }
        field(12; "Bin Code"; Code[20])
        {
            Caption = 'Bin Code';
        }
        field(13; Quantity; Decimal)
        {
            Caption = 'Quantity';
            DecimalPlaces = 0 : 5;
        }
        field(14; Reason; Text[250])
        {
            Caption = 'Reason';
        }
        field(15; "Operation ID"; Guid)
        {
            Caption = 'Operation ID';
        }
        field(16; "Created At"; DateTime)
        {
            Caption = 'Created At';
        }
        field(17; "Created By"; Code[50])
        {
            Caption = 'Created By';
            DataClassification = EndUserIdentifiableInformation;
        }
        field(18; "App User"; Text[100])
        {
            Caption = 'Warehouse App User';
            DataClassification = EndUserIdentifiableInformation;
        }
    }
    keys
    {
        key(PK; "Entry No.")
        {
            Clustered = true;
        }
        key(Activity; "Activity Type", "Activity No.") { }
    }
}

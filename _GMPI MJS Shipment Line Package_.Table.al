table 70101 "MJS Shipment Line Package"
{
    // AL-CR-01/02 (26.1.0.56): the shipping packages of one Warehouse Shipment
    // LINE, so the same item on two lines (other UOM or variant) keeps its own
    // packages, and a bulk line can be split into one package per full case.
    // Written by Register Pick when the web app sends "sourceLineNo". Keyed by
    // the Whse. Shipment No. and Line No., which Whse.-Post Shipment keeps on
    // the posted line ("Whse. Shipment No." / "Whse Shipment Line No."), so the
    // rows stay readable after posting. Registrations made before 26.1.0.56
    // stay in "MJS Shipment Package" (by item) and are read as a fallback.
    Caption = 'Shipment Line Package';
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Whse. Shipment No."; Code[20])
        {
            Caption = 'Whse. Shipment No.';
        }
        field(2; "Whse. Shipment Line No."; Integer)
        {
            Caption = 'Whse. Shipment Line No.';
        }
        field(3; "Package No."; Code[50])
        {
            Caption = 'Shipping Package No.';
        }
        field(4; "Item No."; Code[20])
        {
            Caption = 'Item No.';
        }
        field(5; "Variant Code"; Code[10])
        {
            Caption = 'Variant Code';
        }
        field(6; "Unit of Measure Code"; Code[10])
        {
            Caption = 'Unit of Measure Code';
        }
        field(7; Quantity; Decimal)
        {
            Caption = 'Quantity';
            DecimalPlaces = 0 : 5;
        }
        field(8; "Quantity (Base)"; Decimal)
        {
            Caption = 'Quantity (Base)';
            DecimalPlaces = 0 : 5;
        }
        field(9; "Full Case"; Boolean)
        {
            Caption = 'Full Case';
        }
    }
    keys
    {
        key(PK; "Whse. Shipment No.", "Whse. Shipment Line No.", "Package No.")
        {
            Clustered = true;
        }
        key(PackageNo; "Package No.") { }
    }
}

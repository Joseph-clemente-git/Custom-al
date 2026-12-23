tableextension 70103 "MJS Reg. Activity Line" extends "Registered Whse. Activity Line"
{
    // 26.1.0.67: BC fills "Whse. Activity No." (the pick, put-away or movement's No. before registering) only on the
    // registered header, never on its lines. The registered-line APIs read and filter it through this FlowField.
    fields
    {
        field(70103; "MJS Whse. Activity No."; Code[20])
        {
            Caption = 'Whse. Activity No.';
            FieldClass = FlowField;
            CalcFormula = lookup("Registered Whse. Activity Hdr."."Whse. Activity No." where(Type = field("Activity Type"), "No." = field("No.")));
            Editable = false;
        }
    }
}

pageextension 70137 "MJS Customer Hold" extends "Customer Card"
{
    layout
    {
        addafter(Blocked)
        {
            field("MJS Hold Reason"; Rec."MJS Hold Reason")
            {
                ApplicationArea = All;
                MultiLine = true;
            }
            field("MJS Hold By"; Rec."MJS Hold By")
            {
                ApplicationArea = All;
            }
            field("MJS Hold Since"; Rec."MJS Hold Since")
            {
                ApplicationArea = All;
            }
        }
    }
}

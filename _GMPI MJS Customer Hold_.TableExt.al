tableextension 70102 "MJS Customer Hold" extends Customer
{
    // 26.1.0.66: why, by whom and since when a customer is on hold. BC's own
    // Blocked field says only that it is. Accounting types the reason on the
    // Customer Card; the web app shows it (customerHolds API, query 70114).
    fields
    {
        field(70102; "MJS Hold Reason"; Text[250])
        {
            Caption = 'Hold Reason';
            DataClassification = CustomerContent;
            ToolTip = 'Specifies why the customer is on hold. The Sales App shows it when an order is created for this customer. It is cleared when Blocked is cleared.';

            trigger OnValidate()
            begin
                if Rec."MJS Hold Reason" <> '' then
                    if Rec.Blocked = Rec.Blocked::" " then
                        Error(NotBlockedErr);
            end;
        }
        field(70103; "MJS Hold By"; Code[50])
        {
            Caption = 'Hold By';
            DataClassification = EndUserIdentifiableInformation;
            Editable = false;
            ToolTip = 'Specifies the user who blocked the customer.';
        }
        field(70104; "MJS Hold Since"; Date)
        {
            Caption = 'Hold Since';
            DataClassification = CustomerContent;
            Editable = false;
            ToolTip = 'Specifies the date the customer was blocked.';
        }
        modify(Blocked)
        {
            trigger OnAfterValidate()
            begin
                if Rec.Blocked = Rec.Blocked::" " then begin
                    Rec."MJS Hold Reason" := '';
                    Rec."MJS Hold By" := '';
                    Rec."MJS Hold Since" := 0D;
                    exit;
                end;
                // Changing the kind of block keeps who started the hold, and when.
                if xRec.Blocked <> xRec.Blocked::" " then
                    exit;
                Rec."MJS Hold By" := CopyStr(UserId(), 1, MaxStrLen(Rec."MJS Hold By"));
                Rec."MJS Hold Since" := Today();
            end;
        }
    }

    var
        NotBlockedErr: Label 'Set Blocked first. A hold reason is only for a blocked customer.';
}

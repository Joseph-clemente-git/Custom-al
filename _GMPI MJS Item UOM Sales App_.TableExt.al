tableextension 70146 "MJS Item UOM Sales App" extends "Item Unit of Measure"
{
    // Rolled back in 26.1.0.39: the Sales App Applicable flag is no longer
    // shown on Item Units of Measure or returned by the itemUnitOfMeasures API
    // (page 70118). The field is kept as obsolete instead of deleted because
    // 26.1.0.38 already created it in the database, and removing a table
    // extension field is a destructive schema change BC will not sync.
    fields
    {
        field(70146; "MJS Sales App Applicable"; Boolean)
        {
            Caption = 'Sales App Applicable';
            DataClassification = CustomerContent;
            ToolTip = 'Specifies whether this unit of measure can be used as entered on Sales App order lines. Otherwise the line is converted to the item''s Sales Unit of Measure.';
            ObsoleteState = Pending;
            ObsoleteReason = 'Sales App UOM rule rolled back; field is no longer used.';
            ObsoleteTag = '26.1.0.39';
        }
        // 26.1.0.57 (V56-R5): the shipping case is configured, never inferred.
        // Before this, the largest unit of measure was taken as the case, which
        // can be a pallet or another packing level. An item whose case is not
        // marked cannot be split across shipping packages (one package per
        // line still works). At most one unit per item is the case.
        field(70147; "MJS Shipping Case"; Boolean)
        {
            Caption = 'Shipping Case';
            DataClassification = CustomerContent;
            ToolTip = 'Specifies that this unit of measure is the item''s full shipping case. Checking may split a shipment line into one shipping package per full case only for items with exactly one unit marked.';

            trigger OnValidate()
            var
                OtherUoM: Record "Item Unit of Measure";
                Item: Record Item;
            begin
                if not Rec."MJS Shipping Case" then begin
                    Rec."MJS Case Remainder Allowed" := false;
                    exit;
                end;
                if Rec."Qty. per Unit of Measure" <= 1 then
                    Error(CaseNotLargerErr, Rec.Code, Rec."Item No.");
                if Item.Get(Rec."Item No.") then
                    if Item."Base Unit of Measure" = Rec.Code then
                        Error(CaseNotLargerErr, Rec.Code, Rec."Item No.");
                OtherUoM.SetRange("Item No.", Rec."Item No.");
                OtherUoM.SetFilter(Code, '<>%1', Rec.Code);
                OtherUoM.SetRange("MJS Shipping Case", true);
                if OtherUoM.FindFirst() then
                    Error(OneCaseErr, Rec."Item No.", OtherUoM.Code);
            end;
        }
        // 26.1.0.57 (V56-R5): whether a split line may end with one package
        // below a full case. Off until Warehouse approves it for the item.
        field(70148; "MJS Case Remainder Allowed"; Boolean)
        {
            Caption = 'Case Remainder Allowed';
            DataClassification = CustomerContent;
            ToolTip = 'Specifies that a shipment line split into full cases may put the rest (less than one case) in one more package. Only on the unit marked as Shipping Case.';

            trigger OnValidate()
            begin
                if Rec."MJS Case Remainder Allowed" then
                    Rec.TestField("MJS Shipping Case", true);
            end;
        }
    }

    var
        CaseNotLargerErr: Label 'Unit %1 of item %2 cannot be the shipping case: a case must hold more than one base unit.', Comment = '%1 = unit of measure code, %2 = item no.';
        OneCaseErr: Label 'Item %1 already has %2 as its shipping case. Clear it there first.', Comment = '%1 = item no., %2 = unit of measure code';
}

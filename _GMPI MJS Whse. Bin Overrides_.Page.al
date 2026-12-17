page 70104 "MJS Whse. Bin Overrides"
{
    // 26.1.0.56 (AL-CR-04/05): where the Inventory Controller sees, in BC, the
    // put-aways and movements the warehouse app registered in a bin other than
    // BC's suggestion, and why.
    Caption = 'Warehouse App Bin Overrides';
    PageType = List;
    ApplicationArea = Warehouse;
    UsageCategory = Lists;
    SourceTable = "MJS Whse. Bin Override";
    SourceTableView = sorting("Entry No.") order(descending);
    Editable = false;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(Records)
            {
                field("Created At"; Rec."Created At")
                {
                    ToolTip = 'Specifies when the warehouse app registered the line.';
                }
                field("Activity Type"; Rec."Activity Type")
                {
                    ToolTip = 'Specifies whether it was a put-away or a movement.';
                }
                field("Activity No."; Rec."Activity No.")
                {
                    ToolTip = 'Specifies the warehouse activity document.';
                }
                field("Action Type"; Rec."Action Type")
                {
                    ToolTip = 'Specifies whether the bin was the take or the place bin.';
                }
                field("Location Code"; Rec."Location Code")
                {
                    ToolTip = 'Specifies the location.';
                }
                field("Item No."; Rec."Item No.")
                {
                    ToolTip = 'Specifies the item.';
                }
                field("Variant Code"; Rec."Variant Code")
                {
                    ToolTip = 'Specifies the item variant.';
                }
                field("Unit of Measure Code"; Rec."Unit of Measure Code")
                {
                    ToolTip = 'Specifies the unit of measure.';
                }
                field("Lot No."; Rec."Lot No.")
                {
                    ToolTip = 'Specifies the lot.';
                }
                field("Suggested Bin Code"; Rec."Suggested Bin Code")
                {
                    ToolTip = 'Specifies the bin Business Central suggested.';
                }
                field("Bin Code"; Rec."Bin Code")
                {
                    ToolTip = 'Specifies the bin the stock in-charge used instead.';
                }
                field(Quantity; Rec.Quantity)
                {
                    ToolTip = 'Specifies the quantity registered in that bin.';
                }
                field(Reason; Rec.Reason)
                {
                    ToolTip = 'Specifies why the suggested bin was not used.';
                }
                field("App User"; Rec."App User")
                {
                    ToolTip = 'Specifies the warehouse app user who registered it.';
                }
                field("Created By"; Rec."Created By")
                {
                    ToolTip = 'Specifies the Business Central user the warehouse app connects as.';
                }
            }
        }
    }
}

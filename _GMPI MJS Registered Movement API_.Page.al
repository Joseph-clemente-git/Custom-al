page 70105 "MJS Registered Movement API"
{
    // 26.1.0.58: the Place lines of BC's registered warehouse movements, for the web app's Replenishment report
    // (how often each pick bin was refilled). One row per Place line, with the Take line it pairs with (same
    // registered movement, item, variant and lot, the nearest earlier line) and whether each bin is a pick bin by
    // its Bin Type's own Pick flag. A replenishment is a Place into a pick bin taken from a bin that is not one.
    // registeredAt is when BC registered the line (SystemCreatedAt). Read-only.
    PageType = API;
    APIPublisher = 'majesty';
    APIGroup = 'wms';
    APIVersion = 'v1.0';
    EntityCaption = 'Registered Movement Line';
    EntitySetCaption = 'Registered Movement Lines';
    EntityName = 'registeredMovementLine';
    EntitySetName = 'registeredMovementLines';
    SourceTable = "Registered Whse. Activity Line";
    SourceTableView = where("Activity Type" = const(Movement), "Action Type" = const(Place));
    ODataKeyFields = SystemId;
    Editable = false;
    Extensible = false;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(Records)
            {
                field(id; Rec.SystemId)
                {
                    Caption = 'Id';
                }
                field(registeredNo; Rec."No.")
                {
                    Caption = 'Registered No.';
                }
                field(lineNo; Rec."Line No.")
                {
                    Caption = 'Line No.';
                }
                field(whseActivityNo; Rec."MJS Whse. Activity No.")
                {
                    Caption = 'Whse. Activity No.';
                }
                field(itemNo; Rec."Item No.")
                {
                    Caption = 'Item No.';
                }
                field(variantCode; Rec."Variant Code")
                {
                    Caption = 'Variant Code';
                }
                field(description; Rec.Description)
                {
                    Caption = 'Description';
                }
                field(unitOfMeasureCode; Rec."Unit of Measure Code")
                {
                    Caption = 'Unit of Measure Code';
                }
                field(locationCode; Rec."Location Code")
                {
                    Caption = 'Location Code';
                }
                field(zoneCode; Rec."Zone Code")
                {
                    Caption = 'Zone Code';
                }
                field(binCode; Rec."Bin Code")
                {
                    Caption = 'Bin Code';
                }
                field(quantity; Rec.Quantity)
                {
                    Caption = 'Quantity';
                }
                field(quantityBase; Rec."Qty. (Base)")
                {
                    Caption = 'Quantity (Base)';
                }
                field(lotNo; Rec."Lot No.")
                {
                    Caption = 'Lot No.';
                }
                field(registeredAt; Rec.SystemCreatedAt)
                {
                    Caption = 'Registered At';
                }
                field(takeBinCode; TakeBinCode)
                {
                    Caption = 'Take Bin Code';
                }
                field(toPickBin; ToPickBin)
                {
                    Caption = 'To Pick Bin';
                }
                field(fromPickBin; FromPickBin)
                {
                    Caption = 'From Pick Bin';
                }
            }
        }
    }

    var
        TakeBinCode: Code[20];
        ToPickBin: Boolean;
        FromPickBin: Boolean;

    trigger OnAfterGetRecord()
    var
        TakeLine: Record "Registered Whse. Activity Line";
    begin
        ToPickBin := IsPickBin(Rec."Location Code", Rec."Bin Code");
        TakeBinCode := '';
        TakeLine.SetRange("Activity Type", Rec."Activity Type");
        TakeLine.SetRange("No.", Rec."No.");
        TakeLine.SetRange("Action Type", TakeLine."Action Type"::Take);
        TakeLine.SetRange("Item No.", Rec."Item No.");
        TakeLine.SetRange("Variant Code", Rec."Variant Code");
        TakeLine.SetRange("Lot No.", Rec."Lot No.");
        TakeLine.SetFilter("Line No.", '<%1', Rec."Line No.");
        if TakeLine.FindLast() then
            TakeBinCode := TakeLine."Bin Code";
        FromPickBin := IsPickBin(Rec."Location Code", TakeBinCode);
    end;

    local procedure IsPickBin(LocationCode: Code[10]; BinCode: Code[20]): Boolean
    var
        Bin: Record Bin;
        BinType: Record "Bin Type";
    begin
        if BinCode = '' then
            exit(false);
        if not Bin.Get(LocationCode, BinCode) then
            exit(false);
        if Bin."Bin Type Code" = '' then
            exit(false);
        if not BinType.Get(Bin."Bin Type Code") then
            exit(false);
        exit(BinType.Pick);
    end;
}

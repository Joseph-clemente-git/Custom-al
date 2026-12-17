page 70114 "MJS Bin Content API"
{
    PageType = API;
    APIPublisher = 'majesty';
    APIGroup = 'wms';
    APIVersion = 'v1.0';
    EntityCaption = 'Bin Content';
    EntitySetCaption = 'Bin Contents';
    EntityName = 'binContent';
    EntitySetName = 'binContents';
    SourceTable = "Bin Content";
    DelayedInsert = true;
    ODataKeyFields = SystemId;
    Editable = false;
    Extensible = false;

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
                field(locationCode; Rec."Location Code")
                {
                    Caption = 'Location Code';
                }
                field(binCode; Rec."Bin Code")
                {
                    Caption = 'Bin Code';
                }
                field(itemNo; Rec."Item No.")
                {
                    Caption = 'Item No.';
                }
                field(variantCode; Rec."Variant Code")
                {
                    Caption = 'Variant Code';
                }
                field(unitOfMeasureCode; Rec."Unit of Measure Code")
                {
                    Caption = 'Unit of Measure Code';
                }
                field(isDefault; Rec.Default)
                {
                    Caption = 'Default';
                }
                field(isFixed; Rec.Fixed)
                {
                    Caption = 'Fixed';
                }
                field(isDedicated; Rec.Dedicated)
                {
                    Caption = 'Dedicated';
                }
                field(quantity; Rec.Quantity)
                {
                    Caption = 'Quantity';
                }
                field(quantityBase; Rec."Quantity (Base)")
                {
                    Caption = 'Quantity (Base)';
                }
                // 26.1.0.58: the Replenishment report's pick bins (Bin Type with Pick), with zone and max quantity.
                field(zoneCode; Rec."Zone Code")
                {
                    Caption = 'Zone Code';
                }
                field(binTypeCode; Rec."Bin Type Code")
                {
                    Caption = 'Bin Type Code';
                }
                field(minQty; Rec."Min. Qty.")
                {
                    Caption = 'Min. Qty.';
                }
                field(maxQty; Rec."Max. Qty.")
                {
                    Caption = 'Max. Qty.';
                }
                field(pickBin; PickBin)
                {
                    Caption = 'Pick Bin';
                }
                field(itemDescription; ItemDescription)
                {
                    Caption = 'Item Description';
                }
            }
        }
    }

    var
        PickBin: Boolean;
        ItemDescription: Text[100];

    trigger OnAfterGetRecord()
    var
        BinType: Record "Bin Type";
        Item: Record Item;
    begin
        PickBin := false;
        if Rec."Bin Type Code" <> '' then
            if BinType.Get(Rec."Bin Type Code") then
                PickBin := BinType.Pick;
        ItemDescription := '';
        if Item.Get(Rec."Item No.") then
            ItemDescription := Item.Description;
    end;
}

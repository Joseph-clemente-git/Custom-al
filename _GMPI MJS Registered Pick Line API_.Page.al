page 70100 "MJS Registered Pick Line API"
{
    // 26.1.0.56: BC's Registered Whse. Activity Lines of picks — the
    // authoritative record of what a Register Pick committed: per original
    // pick ("whseActivityNo") and Warehouse Shipment line, the registered
    // quantity, lot and bin. The web app reads it to prove a specific pick
    // was registered before it advances a shipment it has no open pick for
    // (B1-R1), instead of trusting the shipment header's Document Status.
    PageType = API;
    APIPublisher = 'majesty';
    APIGroup = 'wms';
    APIVersion = 'v1.0';
    EntityCaption = 'Registered Pick Line';
    EntitySetCaption = 'Registered Pick Lines';
    EntityName = 'registeredPickLine';
    EntitySetName = 'registeredPickLines';
    SourceTable = "Registered Whse. Activity Line";
    SourceTableView = where("Activity Type" = const(Pick));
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
                field(actionType; Rec."Action Type")
                {
                    Caption = 'Action Type';
                }
                field(whseDocumentType; Rec."Whse. Document Type")
                {
                    Caption = 'Whse. Document Type';
                }
                field(whseDocumentNo; Rec."Whse. Document No.")
                {
                    Caption = 'Whse. Document No.';
                }
                field(whseDocumentLineNo; Rec."Whse. Document Line No.")
                {
                    Caption = 'Whse. Document Line No.';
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
                field(locationCode; Rec."Location Code")
                {
                    Caption = 'Location Code';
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
                field(expirationDate; Rec."Expiration Date")
                {
                    Caption = 'Expiration Date';
                }
            }
        }
    }
}

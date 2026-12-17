page 70103 "MJS Whse. Count Line API"
{
    // 26.1.0.56 (AL-CR-06): the open bin-count lines the warehouse app wrote
    // (Warehouse Physical Inventory Journal, batch MJSCOUNT) until Inventory
    // Control registers them in BC. qtyCalculated is BC's expected stock: the
    // web app hides it from a counter until their count is in (blind count).
    PageType = API;
    APIPublisher = 'majesty';
    APIGroup = 'wms';
    APIVersion = 'v1.0';
    EntityCaption = 'Warehouse Count Line';
    EntitySetCaption = 'Warehouse Count Lines';
    EntityName = 'warehouseCountLine';
    EntitySetName = 'warehouseCountLines';
    SourceTable = "Warehouse Journal Line";
    SourceTableView = where("Journal Batch Name" = const('MJSCOUNT'), "Phys. Inventory" = const(true));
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
                field(countNo; Rec."Whse. Document No.")
                {
                    Caption = 'Count No.';
                }
                field(lineNo; Rec."Line No.")
                {
                    Caption = 'Line No.';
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
                field(lotNo; Rec."Lot No.")
                {
                    Caption = 'Lot No.';
                }
                field(expirationDate; Rec."Expiration Date")
                {
                    Caption = 'Expiration Date';
                }
                field(qtyCalculated; Rec."Qty. (Calculated)")
                {
                    Caption = 'Qty. (Calculated)';
                }
                field(qtyPhysInventory; Rec."Qty. (Phys. Inventory)")
                {
                    Caption = 'Qty. (Phys. Inventory)';
                }
                field(quantity; Rec.Quantity)
                {
                    Caption = 'Quantity';
                }
                field(registeringDate; Rec."Registering Date")
                {
                    Caption = 'Registering Date';
                }
                field(userId; Rec."User ID")
                {
                    Caption = 'User ID';
                }
            }
        }
    }
}

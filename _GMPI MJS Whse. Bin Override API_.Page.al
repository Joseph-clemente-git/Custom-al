page 70102 "MJS Whse. Bin Override API"
{
    // 26.1.0.56 (AL-CR-04/05): alternate-bin registrations with their reason,
    // for the Inventory Controller's audit view in the web app.
    PageType = API;
    APIPublisher = 'majesty';
    APIGroup = 'wms';
    APIVersion = 'v1.0';
    EntityCaption = 'Warehouse Bin Override';
    EntitySetCaption = 'Warehouse Bin Overrides';
    EntityName = 'warehouseBinOverride';
    EntitySetName = 'warehouseBinOverrides';
    SourceTable = "MJS Whse. Bin Override";
    ODataKeyFields = SystemId;
    Editable = false;
    Extensible = false;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;
    Permissions = tabledata "MJS Whse. Bin Override" = R;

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
                field(entryNo; Rec."Entry No.")
                {
                    Caption = 'Entry No.';
                }
                field(activityType; Rec."Activity Type")
                {
                    Caption = 'Activity Type';
                }
                field(activityNo; Rec."Activity No.")
                {
                    Caption = 'Activity No.';
                }
                field(activityLineNo; Rec."Activity Line No.")
                {
                    Caption = 'Activity Line No.';
                }
                field(actionType; Rec."Action Type")
                {
                    Caption = 'Action Type';
                }
                field(locationCode; Rec."Location Code")
                {
                    Caption = 'Location Code';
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
                field(suggestedBinCode; Rec."Suggested Bin Code")
                {
                    Caption = 'Suggested Bin Code';
                }
                field(binCode; Rec."Bin Code")
                {
                    Caption = 'Bin Code';
                }
                field(quantity; Rec.Quantity)
                {
                    Caption = 'Quantity';
                }
                field(reason; Rec.Reason)
                {
                    Caption = 'Reason';
                }
                field(operationId; Rec."Operation ID")
                {
                    Caption = 'Operation ID';
                }
                field(appUser; Rec."App User")
                {
                    Caption = 'Warehouse App User';
                }
                field(createdAt; Rec."Created At")
                {
                    Caption = 'Created At';
                }
            }
        }
    }
}

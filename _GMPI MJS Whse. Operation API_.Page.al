page 70101 "MJS Whse. Operation API"
{
    // 26.1.0.56: read back a warehouse app operation by its id. A row means BC
    // committed the operation (it is written in the same transaction); none
    // means it did not commit. Used to reconcile a timeout or crash after a
    // Register Pick / Put-away / Movement or a bin count (B1-R6).
    PageType = API;
    APIPublisher = 'majesty';
    APIGroup = 'wms';
    APIVersion = 'v1.0';
    EntityCaption = 'Warehouse Operation';
    EntitySetCaption = 'Warehouse Operations';
    EntityName = 'warehouseOperation';
    EntitySetName = 'warehouseOperations';
    SourceTable = "MJS Whse. Operation";
    ODataKeyFields = SystemId;
    Editable = false;
    Extensible = false;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;
    Permissions = tabledata "MJS Whse. Operation" = R;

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
                field(operationId; Rec."Operation ID")
                {
                    Caption = 'Operation ID';
                }
                field(operationType; Rec."Operation Type")
                {
                    Caption = 'Operation Type';
                }
                field(documentNo; Rec."Document No.")
                {
                    Caption = 'Document No.';
                }
                field(activityNo; Rec."Activity No.")
                {
                    Caption = 'Activity No.';
                }
                field(registeredNo; Rec."Registered No.")
                {
                    Caption = 'Registered No.';
                }
                field(quantity; Rec.Quantity)
                {
                    Caption = 'Quantity';
                }
                field(lineCount; Rec."Line Count")
                {
                    Caption = 'Line Count';
                }
                field(createdAt; Rec."Created At")
                {
                    Caption = 'Created At';
                }
                // 26.1.0.57 (V56-R2): the evidence the web app checks before it
                // treats an operation ID as its own: the SHA-256 of the exact
                // request BC registered, the location and BC's user.
                field(requestHash; Rec."Request Hash")
                {
                    Caption = 'Request Hash';
                }
                field(locationCode; Rec."Location Code")
                {
                    Caption = 'Location Code';
                }
                field(createdBy; Rec."Created By")
                {
                    Caption = 'Created By';
                }
            }
        }
    }
}

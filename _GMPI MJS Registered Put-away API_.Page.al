page 70108 "MJS Registered Put-away API"
{
    // 26.1.0.59: the lines of BC's registered warehouse put-aways (Take and Place), for the web app's put-away history
    // (Stock In-charge History, Inbound board). whseActivityNo is the put-away's own No. before registering;
    // whseDocumentNo is the posted receipt it came from. registeredAt is when BC registered the line. Read-only.
    PageType = API;
    APIPublisher = 'majesty';
    APIGroup = 'wms';
    APIVersion = 'v1.0';
    EntityCaption = 'Registered Put-away Line';
    EntitySetCaption = 'Registered Put-away Lines';
    EntityName = 'registeredPutAwayLine';
    EntitySetName = 'registeredPutAwayLines';
    SourceTable = "Registered Whse. Activity Line";
    SourceTableView = where("Activity Type" = const("Put-away"));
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
                field(sourceDocument; Rec."Source Document")
                {
                    Caption = 'Source Document';
                }
                field(sourceNo; Rec."Source No.")
                {
                    Caption = 'Source No.';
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
                field(description; Rec.Description)
                {
                    Caption = 'Description';
                }
                field(unitOfMeasureCode; Rec."Unit of Measure Code")
                {
                    Caption = 'Unit of Measure Code';
                }
                field(quantity; Rec.Quantity)
                {
                    Caption = 'Quantity';
                }
                field(lotNo; Rec."Lot No.")
                {
                    Caption = 'Lot No.';
                }
                field(expirationDate; Rec."Expiration Date")
                {
                    Caption = 'Expiration Date';
                }
                field(registeredAt; Rec.SystemCreatedAt)
                {
                    Caption = 'Registered At';
                }
                field(registeringDate; RegisteringDate)
                {
                    Caption = 'Registering Date';
                }
                field(assignedUserId; AssignedUserId)
                {
                    Caption = 'Assigned User ID';
                }
            }
        }
    }

    var
        RegisteringDate: Date;
        AssignedUserId: Code[50];

    trigger OnAfterGetRecord()
    var
        Header: Record "Registered Whse. Activity Hdr.";
    begin
        RegisteringDate := 0D;
        AssignedUserId := '';
        if Header.Get(Rec."Activity Type", Rec."No.") then begin
            RegisteringDate := Header."Registering Date";
            AssignedUserId := Header."Assigned User ID";
        end;
    end;
}

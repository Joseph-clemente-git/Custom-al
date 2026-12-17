page 70113 "MJS Bin API"
{
    PageType = API;
    APIPublisher = 'majesty';
    APIGroup = 'wms';
    APIVersion = 'v1.0';
    EntityCaption = 'Bin';
    EntitySetCaption = 'Bins';
    EntityName = 'bin';
    EntitySetName = 'bins';
    SourceTable = Bin;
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
                field(binCode; Rec.Code)
                {
                    Caption = 'Bin Code';
                }
                field(description; Rec.Description)
                {
                    Caption = 'Description';
                }
                field(binTypeCode; Rec."Bin Type Code")
                {
                    Caption = 'Bin Type Code';
                }
                field(zoneCode; Rec."Zone Code")
                {
                    Caption = 'Zone Code';
                }
                field(blockMovement; Rec."Block Movement")
                {
                    Caption = 'Block Movement';
                }
            }
        }
    }
    /// <summary>
    /// Bound action (26.1.0.56, AL-CR-06): POST
    /// .../bins({systemId})/Microsoft.NAV.submitCount
    /// Body: { "countNo": "C2612140001", "operationId": "(a GUID)",
    /// "rowsJson": "[{\"itemNo\":\"A\",\"variantCode\":\"\",\"unitOfMeasureCode\":\"BOX\",\"lotNo\":\"L1\",\"counted\":7}]" }
    /// Writes the bin's counted rows as Warehouse Physical Inventory Journal
    /// lines (batch MJSCOUNT) for Inventory Control to review and register in
    /// BC. A recount replaces the open line. See MJS Whse. Count Mgt.
    /// </summary>
    [ServiceEnabled]
    procedure submitCount(var actionContext: WebServiceActionContext; countNo: Text; rowsJson: Text; operationId: Text)
    var
        CountMgt: Codeunit "MJS Whse. Count Mgt.";
    begin
        CountMgt.SubmitBinCount(Rec, countNo, rowsJson, operationId);
        actionContext.SetObjectType(ObjectType::Page);
        actionContext.SetObjectId(Page::"MJS Bin API");
        actionContext.AddEntityKey(Rec.FieldNo(SystemId), Rec.SystemId);
        actionContext.SetResultCode(WebServiceActionResultCode::Updated);
    end;
}

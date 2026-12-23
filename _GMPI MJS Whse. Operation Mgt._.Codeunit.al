codeunit 70137 "MJS Whse. Operation Mgt."
{
    // 26.1.0.56: the warehouse app's operation ids. A write action that carries
    // an "operationId" first asks AlreadyDone: a retry of a committed operation
    // returns without touching BC again, and the same id with another request
    // is refused. After the BC write, Track inserts the row in the same
    // transaction, so the row and the registration commit (or roll back)
    // together. See table "MJS Whse. Operation".
    var
        InvalidOperationIdErr: Label 'The operationId %1 is not a valid GUID.', Comment = '%1 = operation id';
        OperationReusedErr: Label 'Operation %1 was already used for another %2 request (%3). Send a new operation id.', Comment = '%1 = operation id, %2 = operation type, %3 = document no.';
        BinNotFoundErr: Label 'Bin %1 does not exist at location %2.', Comment = '%1 = bin code, %2 = location code';
        BinBlockedErr: Label 'Bin %1 is blocked for movement (%2).', Comment = '%1 = bin code, %2 = block movement value';
        MissingFieldErr: Label 'Every line needs a valid "%1".', Comment = '%1 = JSON field name';
        MixedPayloadErr: Label 'Every line object must have "%1" once one of them has it.', Comment = '%1 = JSON field name';

    /// <summary>
    /// Reads "operationId" from a JSON object. False when it is absent or
    /// blank (callers that send none keep the behaviour before 26.1.0.56).
    /// </summary>
    procedure TryGetOperationId(Obj: JsonObject; var OperationId: Guid): Boolean
    var
        Token: JsonToken;
        Value: Text;
    begin
        Clear(OperationId);
        if not Obj.Get('operationId', Token) then
            exit(false);
        if not Token.IsValue() then
            exit(false);
        if Token.AsValue().IsNull() then
            exit(false);
        Value := Token.AsValue().AsText();
        if Value = '' then
            exit(false);
        if not Evaluate(OperationId, Value) then
            Error(InvalidOperationIdErr, Value);
        exit(not IsNullGuid(OperationId));
    end;

    /// <summary>
    /// Reads "operationId" from the first object of a JSON array (the lines
    /// parameter of the register actions).
    /// </summary>
    procedure TryGetOperationIdFromLines(LinesJson: Text; var OperationId: Guid): Boolean
    var
        Items: JsonArray;
        ItemToken: JsonToken;
    begin
        Clear(OperationId);
        if LinesJson = '' then
            exit(false);
        if not Items.ReadFrom(LinesJson) then
            exit(false);
        if not Items.Get(0, ItemToken) then
            exit(false);
        if not ItemToken.IsObject() then
            exit(false);
        exit(TryGetOperationId(ItemToken.AsObject(), OperationId));
    end;

    /// <summary>
    /// True when this operation already committed with the same request: the
    /// caller must then exit without writing. Refuses an id that committed with
    /// a different request or type.
    /// </summary>
    [InherentPermissions(PermissionObjectType::TableData, Database::"MJS Whse. Operation", 'R')]
    procedure AlreadyDone(OperationId: Guid; OperationType: Code[30]; DocumentNo: Code[20]; RequestText: Text): Boolean
    var
        Operation: Record "MJS Whse. Operation";
    begin
        if IsNullGuid(OperationId) then
            exit(false);
        if not Operation.Get(OperationId) then
            exit(false);
        if (Operation."Operation Type" <> OperationType) or (Operation."Document No." <> DocumentNo) or (Operation."Request Hash" <> RequestHash(RequestText)) then
            Error(OperationReusedErr, OperationId, Operation."Operation Type", Operation."Document No.");
        exit(true);
    end;

    /// <summary>
    /// Records a committed operation. Runs inside the BC write's transaction.
    /// A second concurrent call with the same id fails here on the primary key
    /// and its whole registration rolls back.
    /// </summary>
    [InherentPermissions(PermissionObjectType::TableData, Database::"MJS Whse. Operation", 'RI')]
    procedure Track(OperationId: Guid; OperationType: Code[30]; DocumentNo: Code[20]; ActivityNo: Code[20]; RegisteredNo: Code[20]; Qty: Decimal; LineCount: Integer; RequestText: Text; LocationCode: Code[10])
    var
        Operation: Record "MJS Whse. Operation";
    begin
        if IsNullGuid(OperationId) then
            exit;
        Operation.Init();
        Operation."Operation ID" := OperationId;
        Operation."Operation Type" := OperationType;
        Operation."Document No." := DocumentNo;
        Operation."Activity No." := ActivityNo;
        Operation."Registered No." := RegisteredNo;
        Operation.Quantity := Qty;
        Operation."Line Count" := LineCount;
        Operation."Request Hash" := CopyStr(RequestHash(RequestText), 1, MaxStrLen(Operation."Request Hash"));
        Operation."Created At" := CurrentDateTime();
        Operation."Created By" := CopyStr(UserId(), 1, MaxStrLen(Operation."Created By"));
        Operation."Location Code" := LocationCode;
        Operation.Insert();
    end;

    /// <summary>
    /// The newest Registered Whse. Activity document created from an activity
    /// (its "Whse. Activity No."), or '' when there is none.
    /// </summary>
    // Read permission on Registered Whse. Activity Hdr. comes from the
    // "GMPI MJS Whse. API" permission set.
    procedure LastRegisteredNo(ActivityType: Enum "Warehouse Activity Type"; ActivityNo: Code[20]): Code[20]
    var
        RegisteredHeader: Record "Registered Whse. Activity Hdr.";
    begin
        RegisteredHeader.SetRange(Type, ActivityType);
        RegisteredHeader.SetRange("Whse. Activity No.", ActivityNo);
        if RegisteredHeader.FindLast() then
            exit(RegisteredHeader."No.");
        exit('');
    end;

    /// <summary>
    /// AL-CR-04/05: records a registration in a bin other than BC's suggestion
    /// (the Inventory Controller's audit trail). Runs inside the registration.
    /// </summary>
    [InherentPermissions(PermissionObjectType::TableData, Database::"MJS Whse. Bin Override", 'I')]
    procedure LogBinOverride(WhseActivityLine: Record "Warehouse Activity Line"; SuggestedBin: Code[20]; BinCode: Code[20]; Qty: Decimal; Reason: Text; OperationId: Guid; AppUser: Text)
    var
        BinOverride: Record "MJS Whse. Bin Override";
    begin
        BinOverride.Init();
        BinOverride."Activity Type" := WhseActivityLine."Activity Type";
        BinOverride."Activity No." := WhseActivityLine."No.";
        BinOverride."Activity Line No." := WhseActivityLine."Line No.";
        BinOverride."Action Type" := WhseActivityLine."Action Type";
        BinOverride."Location Code" := WhseActivityLine."Location Code";
        BinOverride."Item No." := WhseActivityLine."Item No.";
        BinOverride."Variant Code" := WhseActivityLine."Variant Code";
        BinOverride."Unit of Measure Code" := WhseActivityLine."Unit of Measure Code";
        BinOverride."Lot No." := WhseActivityLine."Lot No.";
        BinOverride."Suggested Bin Code" := SuggestedBin;
        BinOverride."Bin Code" := BinCode;
        BinOverride.Quantity := Qty;
        BinOverride.Reason := CopyStr(Reason, 1, MaxStrLen(BinOverride.Reason));
        BinOverride."Operation ID" := OperationId;
        BinOverride."Created At" := CurrentDateTime();
        BinOverride."Created By" := CopyStr(UserId(), 1, MaxStrLen(BinOverride."Created By"));
        BinOverride."App User" := CopyStr(AppUser, 1, MaxStrLen(BinOverride."App User"));
        BinOverride.Insert();
    end;

    /// <summary>
    /// Sets the bin of an activity line. BC looks the bin up within the line's
    /// zone, so a bin in another zone first takes that zone.
    /// </summary>
    procedure SetLineBin(var Line: Record "Warehouse Activity Line"; BinCode: Code[20])
    var
        Bin: Record Bin;
    begin
        if Bin.Get(Line."Location Code", BinCode) then
            Line."Zone Code" := Bin."Zone Code";
        Line.Validate("Bin Code", BinCode);
    end;

    /// <summary>
    /// A destination bin must exist at the location and accept inbound
    /// movement.
    /// </summary>
    procedure CheckDestinationBin(LocationCode: Code[10]; BinCode: Code[20])
    var
        Bin: Record Bin;
    begin
        if not Bin.Get(LocationCode, BinCode) then
            Error(BinNotFoundErr, BinCode, LocationCode);
        if Bin."Block Movement" in [Bin."Block Movement"::Inbound, Bin."Block Movement"::All] then
            Error(BinBlockedErr, BinCode, Bin."Block Movement");
    end;

    procedure GetText(Obj: JsonObject; KeyName: Text): Text
    var
        Token: JsonToken;
    begin
        if Obj.Get(KeyName, Token) then
            if Token.IsValue() then
                if not Token.AsValue().IsNull() then
                    exit(Token.AsValue().AsText());
        exit('');
    end;

    procedure GetPositiveInteger(Obj: JsonObject; KeyName: Text): Integer
    var
        Token: JsonToken;
        Value: Integer;
    begin
        if not Obj.Get(KeyName, Token) then Error(MissingFieldErr, KeyName);
        if not Token.IsValue() then Error(MissingFieldErr, KeyName);
        if Token.AsValue().IsNull() then Error(MissingFieldErr, KeyName);
        Value := Token.AsValue().AsInteger();
        if Value <= 0 then Error(MissingFieldErr, KeyName);
        exit(Value);
    end;

    procedure GetPositiveDecimal(Obj: JsonObject; KeyName: Text): Decimal
    var
        Token: JsonToken;
        Value: Decimal;
    begin
        if not Obj.Get(KeyName, Token) then Error(MissingFieldErr, KeyName);
        if not Token.IsValue() then Error(MissingFieldErr, KeyName);
        if Token.AsValue().IsNull() then Error(MissingFieldErr, KeyName);
        Value := Token.AsValue().AsDecimal();
        if Value <= 0 then Error(MissingFieldErr, KeyName);
        exit(Value);
    end;

    /// <summary>
    /// True when the first object of the array has KeyName; then every object
    /// must have it (the 26.1.0.56 payloads cannot be mixed with the old ones).
    /// </summary>
    procedure ArrayUsesKey(Items: JsonArray; KeyName: Text): Boolean
    var
        ItemToken: JsonToken;
        WithKey: Integer;
        WithoutKey: Integer;
    begin
        foreach ItemToken in Items do begin
            if not ItemToken.IsObject() then Error(MissingFieldErr, KeyName);
            if ItemToken.AsObject().Contains(KeyName) then
                WithKey += 1
            else
                WithoutKey += 1;
        end;
        if (WithKey > 0) and (WithoutKey > 0) then Error(MixedPayloadErr, KeyName);
        exit(WithKey > 0);
    end;

    /// <summary>
    /// 26.1.0.57 (V56-R2): the SHA-256 of a request as stored in "Request
    /// Hash" (upper-case hex of the UTF-8 text). The web app computes the same
    /// hash over the exact text it sent and compares it with the
    /// warehouseOperations readback before it treats an operation as its own.
    /// </summary>
    procedure RequestHash(RequestText: Text): Text
    var
        CryptographyManagement: Codeunit "Cryptography Management";
        HashAlgorithmType: Option MD5,SHA1,SHA256,SHA384,SHA512;
    begin
        exit(CryptographyManagement.GenerateHash(RequestText, HashAlgorithmType::SHA256));
    end;
}

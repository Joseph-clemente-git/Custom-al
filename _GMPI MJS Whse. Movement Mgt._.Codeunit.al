codeunit 70135 "MJS Whse. Movement Mgt."
{
    var InvalidJsonErr: Label 'The lines parameter is not valid JSON. Expected an array like [{"itemNo":"...","quantity":1}].';
    NothingToRegisterErr: Label 'Movement %1 has no quantity to register — every Qty. to Handle is 0.', Comment = '%1 = warehouse movement no.';
    // AL-CR-05 (26.1.0.56): explicit Take and Place bins per Take line.
    TakeLineNotFoundErr: Label 'Movement %1 has no line %2.', Comment = '%1 = movement no., %2 = line no.';
    NotTakeLineErr: Label 'Line %1 of movement %2 is a %3 line; send the Take line.', Comment = '%1 = line no., %2 = movement no., %3 = action type';
    DuplicateLineErr: Label 'Line %1 is listed more than once.', Comment = '%1 = activity line no.';
    BreakbulkErr: Label 'Line %1 of movement %2 breaks bulk into another unit of measure; register it in Business Central.', Comment = '%1 = line no., %2 = movement no.';
    QtyOverOutstandingErr: Label 'Line %1 (item %2) has %3 outstanding; %4 cannot be moved.', Comment = '%1 = line no., %2 = item no., %3 = outstanding, %4 = quantity';
    NoPlaceLineErr: Label 'Movement %1 has no Place line for Take line %2 with %3 outstanding.', Comment = '%1 = movement no., %2 = take line no., %3 = quantity';
    LotMismatchErr: Label 'Line %1 is lot %2, but lot %3 was scanned. Stop and report the mismatch.', Comment = '%1 = line no., %2 = lot on the line, %3 = scanned lot';
    ReasonRequiredErr: Label 'Give the reason bin %1 is used instead of the suggested bin %2 for line %3.', Comment = '%1 = bin code, %2 = suggested bin, %3 = line no.';
    NoStockInBinErr: Label 'Bin %1 holds %2 (base) of item %3 %4 lot %5; %6 cannot be taken from it.', Comment = '%1 = bin, %2 = base qty, %3 = item, %4 = unit of measure, %5 = lot, %6 = base quantity';
    SameBinErr: Label 'Line %1 would take from and place in the same bin %2.', Comment = '%1 = line no., %2 = bin code';
    RegisterMovementOpTok: Label 'REGISTER-MOVEMENT', Locked = true;
    /// <summary>
    /// Replicates Register on a Warehouse Movement document — the activity BC
    /// creates from the Movement Worksheet's Create Movement function.
    /// LinesJson is an array like [{"itemNo":"TI-000001","quantity":1}] — the
    /// given quantity is applied as Qty. to Handle per item (distributed
    /// across that item's Take and Place lines); items not mentioned register
    /// 0. An empty LinesJson registers everything outstanding (BC's Autofill
    /// Qty. to Handle).
    /// </summary>
    /// 26.1.0.56 (AL-CR-05): a payload with "activityLineNo" (the Take line)
    /// moves per line with explicit bins — [{"activityLineNo":10000,
    /// "fromBin":"B-02","toBin":"P-01","quantity":4,"lotNo":"L1",
    /// "reason":"suggested bin empty"}]. A bin other than BC's suggestion
    /// needs a reason and is logged in "MJS Whse. Bin Override". A partial
    /// quantity splits the Take and Place lines, so the rest stays open with
    /// BC's original bins. "operationId" (GUID) and "appUser" on the first
    /// object: idempotent retry and audit name.
    procedure RegisterMovement(var MovementHeader: Record "Warehouse Activity Header"; LinesJson: Text)
    var
        OperationMgt: Codeunit "MJS Whse. Operation Mgt.";
        Items: JsonArray;
        OperationId: Guid;
        HasOperation: Boolean;
        RegisteredQty: Decimal;
        RegisteredLines: Integer;
        DocumentNo: Code[20];
    begin
        DocumentNo := MovementHeader."No.";
        HasOperation := OperationMgt.TryGetOperationIdFromLines(LinesJson, OperationId);
        if HasOperation then
            if OperationMgt.AlreadyDone(OperationId, RegisterMovementOpTok, DocumentNo, LinesJson) then
                exit;
        if LinesJson = '' then AutofillQtyToHandle(MovementHeader)
        else begin
            if not Items.ReadFrom(LinesJson) then Error(InvalidJsonErr);
            if OperationMgt.ArrayUsesKey(Items, 'activityLineNo') then
                ApplyMoves(MovementHeader, Items, OperationId)
            else
                ApplyQuantities(MovementHeader, LinesJson);
        end;
        RegisterMovementDoc(MovementHeader, RegisteredQty, RegisteredLines);
        if HasOperation then
            OperationMgt.Track(OperationId, RegisterMovementOpTok, DocumentNo, DocumentNo,
                OperationMgt.LastRegisteredNo(MovementHeader.Type, DocumentNo), RegisteredQty, RegisteredLines, LinesJson, MovementHeader."Location Code");
    end;
    local procedure ApplyMoves(var MovementHeader: Record "Warehouse Activity Header"; Items: JsonArray; OperationId: Guid)
    var
        WhseActivityLine: Record "Warehouse Activity Line";
        TakeLine: Record "Warehouse Activity Line";
        OperationMgt: Codeunit "MJS Whse. Operation Mgt.";
        ItemToken: JsonToken;
        ItemObject: JsonObject;
        SeenLines: List of[Integer];
        ActivityLineNo: Integer;
        PlaceLineNo: Integer;
        Qty: Decimal;
        FromBin: Code[20];
        ToBin: Code[20];
        LotNo: Code[50];
        Reason: Text;
        AppUser: Text;
        FirstObject: Boolean;
    begin
        WhseActivityLine.SetRange("Activity Type", MovementHeader.Type);
        WhseActivityLine.SetRange("No.", MovementHeader."No.");
        if WhseActivityLine.FindSet(true) then
            repeat
                WhseActivityLine.Validate("Qty. to Handle", 0);
                WhseActivityLine.Modify(true);
            until WhseActivityLine.Next() = 0;
        FirstObject := true;
        foreach ItemToken in Items do begin
            ItemObject := ItemToken.AsObject();
            if FirstObject then
                AppUser := OperationMgt.GetText(ItemObject, 'appUser');
            FirstObject := false;
            ActivityLineNo := OperationMgt.GetPositiveInteger(ItemObject, 'activityLineNo');
            if SeenLines.Contains(ActivityLineNo) then Error(DuplicateLineErr, ActivityLineNo);
            SeenLines.Add(ActivityLineNo);
            Qty := OperationMgt.GetPositiveDecimal(ItemObject, 'quantity');
            FromBin := CopyStr(OperationMgt.GetText(ItemObject, 'fromBin'), 1, MaxStrLen(FromBin));
            ToBin := CopyStr(OperationMgt.GetText(ItemObject, 'toBin'), 1, MaxStrLen(ToBin));
            LotNo := CopyStr(OperationMgt.GetText(ItemObject, 'lotNo'), 1, MaxStrLen(LotNo));
            Reason := OperationMgt.GetText(ItemObject, 'reason');
            if not TakeLine.Get(MovementHeader.Type, MovementHeader."No.", ActivityLineNo) then
                Error(TakeLineNotFoundErr, MovementHeader."No.", ActivityLineNo);
            if TakeLine."Action Type" <> TakeLine."Action Type"::Take then
                Error(NotTakeLineErr, ActivityLineNo, MovementHeader."No.", TakeLine."Action Type");
            if TakeLine."Breakbulk No." <> 0 then Error(BreakbulkErr, ActivityLineNo, MovementHeader."No.");
            if Qty > TakeLine."Qty. Outstanding" then
                Error(QtyOverOutstandingErr, ActivityLineNo, TakeLine."Item No.", TakeLine."Qty. Outstanding", Qty);
            if (LotNo <> '') and (TakeLine."Lot No." <> '') and (LotNo <> TakeLine."Lot No.") then
                Error(LotMismatchErr, ActivityLineNo, TakeLine."Lot No.", LotNo);
            PlaceLineNo := FindPlaceLine(MovementHeader, TakeLine, Qty);
            HandleLine(MovementHeader, ActivityLineNo, Qty, FromBin, Reason, OperationId, AppUser);
            HandleLine(MovementHeader, PlaceLineNo, Qty, ToBin, Reason, OperationId, AppUser);
            CheckNotSameBin(MovementHeader, ActivityLineNo, PlaceLineNo);
        end;
    end;
    /// <summary>
    /// The Place line paired with a Take line: same worksheet/document line,
    /// item, variant, unit of measure and lot, enough outstanding, and not
    /// already used in this call. The nearest one after the Take line wins.
    /// </summary>
    local procedure FindPlaceLine(var MovementHeader: Record "Warehouse Activity Header"; TakeLine: Record "Warehouse Activity Line"; Qty: Decimal): Integer
    var
        PlaceLine: Record "Warehouse Activity Line";
    begin
        PlaceLine.SetRange("Activity Type", MovementHeader.Type);
        PlaceLine.SetRange("No.", MovementHeader."No.");
        PlaceLine.SetRange("Action Type", PlaceLine."Action Type"::Place);
        PlaceLine.SetRange("Whse. Document Type", TakeLine."Whse. Document Type");
        PlaceLine.SetRange("Whse. Document No.", TakeLine."Whse. Document No.");
        PlaceLine.SetRange("Whse. Document Line No.", TakeLine."Whse. Document Line No.");
        PlaceLine.SetRange("Item No.", TakeLine."Item No.");
        PlaceLine.SetRange("Variant Code", TakeLine."Variant Code");
        PlaceLine.SetRange("Unit of Measure Code", TakeLine."Unit of Measure Code");
        PlaceLine.SetRange("Lot No.", TakeLine."Lot No.");
        PlaceLine.SetRange("Breakbulk No.", 0);
        PlaceLine.SetRange("Qty. to Handle", 0);
        PlaceLine.SetFilter("Qty. Outstanding", '>=%1', Qty);
        PlaceLine.SetFilter("Line No.", '>%1', TakeLine."Line No.");
        if PlaceLine.FindFirst() then
            exit(PlaceLine."Line No.");
        PlaceLine.SetRange("Line No.");
        if PlaceLine.FindFirst() then
            exit(PlaceLine."Line No.");
        Error(NoPlaceLineErr, MovementHeader."No.", TakeLine."Line No.", Qty);
    end;
    /// <summary>
    /// Sets Qty to Handle on one line, splits off what is not moved now (it
    /// keeps BC's bin), then puts the moved part in the chosen bin.
    /// </summary>
    local procedure HandleLine(var MovementHeader: Record "Warehouse Activity Header"; LineNo: Integer; Qty: Decimal; BinCode: Code[20]; Reason: Text; OperationId: Guid; AppUser: Text)
    var
        Line: Record "Warehouse Activity Line";
        NewLine: Record "Warehouse Activity Line";
        Splitter: Record "Warehouse Activity Line";
        OperationMgt: Codeunit "MJS Whse. Operation Mgt.";
        SuggestedBin: Code[20];
    begin
        Line.Get(MovementHeader.Type, MovementHeader."No.", LineNo);
        SuggestedBin := Line."Bin Code";
        if (BinCode <> '') and (BinCode <> SuggestedBin) then begin
            if (SuggestedBin <> '') and (DelChr(Reason, '<>', ' ') = '') then
                Error(ReasonRequiredErr, BinCode, SuggestedBin, LineNo);
            if Line."Action Type" = Line."Action Type"::Take then
                CheckStockInBin(Line, BinCode, Qty)
            else
                OperationMgt.CheckDestinationBin(Line."Location Code", BinCode);
        end;
        Line.Validate("Qty. to Handle", Qty);
        Line.Modify(true);
        if Line."Qty. Outstanding" > Qty then begin
            Splitter := Line;
            Splitter.SplitLine(Line, NewLine);
            // The open rest keeps BC's own bin (directed locations blank it).
            if (NewLine."Bin Code" = '') and (SuggestedBin <> '') then begin
                NewLine.Validate("Bin Code", SuggestedBin);
                NewLine.Validate("Qty. to Handle", 0);
                NewLine.Modify(true);
            end else
                if NewLine."Qty. to Handle" <> 0 then begin
                    NewLine.Validate("Qty. to Handle", 0);
                    NewLine.Modify(true);
                end;
            Line.Get(MovementHeader.Type, MovementHeader."No.", LineNo);
        end;
        if (BinCode <> '') and (BinCode <> Line."Bin Code") then begin
            OperationMgt.SetLineBin(Line, BinCode);
            Line.Modify(true);
            if SuggestedBin <> '' then
                OperationMgt.LogBinOverride(Line, SuggestedBin, BinCode, Qty, Reason, OperationId, AppUser);
        end;
    end;
    /// <summary>
    /// The Take bin must hold the lot in the line's unit of measure: the same
    /// Warehouse Entry sum BC's bin content uses.
    /// </summary>
    local procedure CheckStockInBin(Line: Record "Warehouse Activity Line"; BinCode: Code[20]; Qty: Decimal)
    var
        WarehouseEntry: Record "Warehouse Entry";
        QtyBase: Decimal;
    begin
        WarehouseEntry.SetRange("Location Code", Line."Location Code");
        WarehouseEntry.SetRange("Bin Code", BinCode);
        WarehouseEntry.SetRange("Item No.", Line."Item No.");
        WarehouseEntry.SetRange("Variant Code", Line."Variant Code");
        WarehouseEntry.SetRange("Unit of Measure Code", Line."Unit of Measure Code");
        if Line."Lot No." <> '' then
            WarehouseEntry.SetRange("Lot No.", Line."Lot No.");
        WarehouseEntry.CalcSums("Qty. (Base)");
        QtyBase := Round(Qty * Line."Qty. per Unit of Measure", 0.00001);
        if WarehouseEntry."Qty. (Base)" < QtyBase then
            Error(NoStockInBinErr, BinCode, WarehouseEntry."Qty. (Base)", Line."Item No.", Line."Unit of Measure Code", Line."Lot No.", QtyBase);
    end;
    local procedure CheckNotSameBin(var MovementHeader: Record "Warehouse Activity Header"; TakeLineNo: Integer; PlaceLineNo: Integer)
    var
        TakeLine: Record "Warehouse Activity Line";
        PlaceLine: Record "Warehouse Activity Line";
    begin
        TakeLine.Get(MovementHeader.Type, MovementHeader."No.", TakeLineNo);
        PlaceLine.Get(MovementHeader.Type, MovementHeader."No.", PlaceLineNo);
        if (TakeLine."Bin Code" <> '') and (TakeLine."Bin Code" = PlaceLine."Bin Code") then
            Error(SameBinErr, TakeLineNo, TakeLine."Bin Code");
    end;
    local procedure AutofillQtyToHandle(var MovementHeader: Record "Warehouse Activity Header")
    var
        WhseActivityLine: Record "Warehouse Activity Line";
    begin
        WhseActivityLine.SetRange("Activity Type", MovementHeader.Type);
        WhseActivityLine.SetRange("No.", MovementHeader."No.");
        WhseActivityLine.AutofillQtyToHandle(WhseActivityLine);
    end;
    local procedure ApplyQuantities(var MovementHeader: Record "Warehouse Activity Header"; LinesJson: Text)
    var
        WhseActivityLine: Record "Warehouse Activity Line";
        Items: JsonArray;
        ItemToken: JsonToken;
        ValueToken: JsonToken;
        ItemObject: JsonObject;
        ItemNo: Code[20];
        Qty: Decimal;
    begin
        if not Items.ReadFrom(LinesJson)then Error(InvalidJsonErr);
        // Zero everything first so items the caller doesn't mention (or sends
        // 0 for) register nothing.
        WhseActivityLine.SetRange("Activity Type", MovementHeader.Type);
        WhseActivityLine.SetRange("No.", MovementHeader."No.");
        if WhseActivityLine.FindSet(true)then repeat WhseActivityLine.Validate("Qty. to Handle", 0);
                WhseActivityLine.Modify(true);
            until WhseActivityLine.Next() = 0;
        foreach ItemToken in Items do begin
            ItemObject:=ItemToken.AsObject();
            if not ItemObject.Get('itemNo', ValueToken)then Error(InvalidJsonErr);
            ItemNo:=CopyStr(ValueToken.AsValue().AsText(), 1, MaxStrLen(ItemNo));
            if not ItemObject.Get('quantity', ValueToken)then Error(InvalidJsonErr);
            Qty:=ValueToken.AsValue().AsDecimal();
            // Optional per-item destination bin: on locations without
            // directed put-away and pick, BC can leave the Place line's bin
            // blank — the caller selects the destination bin (from
            // binContents / the movement line list) and it is validated onto
            // the blank Place lines here.
            SetPlaceBinIfBlank(MovementHeader, ItemNo, CopyStr(GetJsonText(ItemObject, 'binCode'), 1, 20));
            DistributeQty(MovementHeader, ItemNo, "Warehouse Action Type"::Take, Qty);
            DistributeQty(MovementHeader, ItemNo, "Warehouse Action Type"::Place, Qty);
        end;
    end;
    local procedure GetJsonText(Obj: JsonObject; KeyName: Text): Text var
        Token: JsonToken;
    begin
        if Obj.Get(KeyName, Token)then if Token.IsValue() and not Token.AsValue().IsNull()then exit(Token.AsValue().AsText());
        exit('');
    end;
    local procedure SetPlaceBinIfBlank(var MovementHeader: Record "Warehouse Activity Header"; ItemNo: Code[20]; BinCode: Code[20])
    var
        WhseActivityLine: Record "Warehouse Activity Line";
    begin
        if BinCode = '' then exit;
        WhseActivityLine.SetRange("Activity Type", MovementHeader.Type);
        WhseActivityLine.SetRange("No.", MovementHeader."No.");
        WhseActivityLine.SetRange("Item No.", ItemNo);
        WhseActivityLine.SetRange("Action Type", WhseActivityLine."Action Type"::Place);
        WhseActivityLine.SetRange("Bin Code", '');
        if WhseActivityLine.FindSet(true)then repeat WhseActivityLine.Validate("Bin Code", BinCode);
                WhseActivityLine.Modify(true);
            until WhseActivityLine.Next() = 0;
    end;
    /// <summary>
    /// Spreads an item's registered quantity across its movement lines of one
    /// action type, first line first, capped per line at Qty. Outstanding.
    /// </summary>
    local procedure DistributeQty(var MovementHeader: Record "Warehouse Activity Header"; ItemNo: Code[20]; ActionType: Enum "Warehouse Action Type"; Qty: Decimal)
    var
        WhseActivityLine: Record "Warehouse Activity Line";
        Remaining: Decimal;
        Handle: Decimal;
    begin
        Remaining:=Qty;
        WhseActivityLine.SetRange("Activity Type", MovementHeader.Type);
        WhseActivityLine.SetRange("No.", MovementHeader."No.");
        WhseActivityLine.SetRange("Item No.", ItemNo);
        WhseActivityLine.SetRange("Action Type", ActionType);
        if WhseActivityLine.FindSet(true)then repeat Handle:=WhseActivityLine."Qty. Outstanding";
                if Handle > Remaining then Handle:=Remaining;
                if WhseActivityLine."Qty. to Handle" <> Handle then begin
                    WhseActivityLine.Validate("Qty. to Handle", Handle);
                    WhseActivityLine.Modify(true);
                end;
                Remaining-=Handle;
            until(WhseActivityLine.Next() = 0) or (Remaining <= 0);
    end;
    local procedure RegisterMovementDoc(var MovementHeader: Record "Warehouse Activity Header"; var RegisteredQty: Decimal; var RegisteredLines: Integer)
    var
        WhseActivityLine: Record "Warehouse Activity Line";
        PlaceLine: Record "Warehouse Activity Line";
        WhseActivityRegister: Codeunit "Whse.-Activity-Register";
    begin
        WhseActivityLine.SetRange("Activity Type", MovementHeader.Type);
        WhseActivityLine.SetRange("No.", MovementHeader."No.");
        WhseActivityLine.SetFilter("Qty. to Handle", '>0');
        if not WhseActivityLine.FindFirst()then Error(NothingToRegisterErr, MovementHeader."No.");
        PlaceLine.CopyFilters(WhseActivityLine);
        PlaceLine.SetRange("Action Type", PlaceLine."Action Type"::Place);
        PlaceLine.CalcSums("Qty. to Handle");
        RegisteredQty := PlaceLine."Qty. to Handle";
        RegisteredLines := PlaceLine.Count();
        WhseActivityRegister.ShowHideDialog(true);
        // 26.1.0.56: one transaction with the operation row and bin overrides.
        WhseActivityRegister.SetSuppressCommit(true);
        WhseActivityRegister.Run(WhseActivityLine);
    end;
}

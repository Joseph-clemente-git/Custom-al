codeunit 70138 "MJS Whse. Count Mgt."
{
    // AL-CR-06 (26.1.0.56): bin counts from the warehouse app (SIC count).
    // The app writes the counted quantity per item / variant / unit of measure
    // / lot of one bin as lines of BC's Warehouse Physical Inventory Journal
    // (batch MJSCOUNT of the location's Physical Inventory template), built
    // the way BC's own Calculate Inventory report builds them: Qty.
    // (Calculated) from the bin's Warehouse Entries, Qty. (Phys. Inventory)
    // from the count. The app never registers the journal — Inventory Control
    // reviews and registers it in BC, which owns the adjustment approval. A
    // recount replaces the open line of the same bin / item / variant / unit
    // of measure / lot. Directed put-away-and-pick locations only.
    var
        InvalidJsonErr: Label 'The rows parameter is not valid JSON. Expected an array like [{"itemNo":"A","variantCode":"","unitOfMeasureCode":"BOX","lotNo":"L1","counted":7}].';
        CountNoErr: Label 'The count No. must be 1 to 20 characters.';
        NoRowsErr: Label 'Send at least one counted row.';
        NotDirectedErr: Label 'Location %1 does not use directed put-away and pick. Count it in Business Central with the Physical Inventory Journal.', Comment = '%1 = location code';
        AdjustmentBinErr: Label 'Bin %1 is the adjustment bin of location %2 and cannot be counted.', Comment = '%1 = bin code, %2 = location code';
        TemplateDescriptionTxt: Label '%1 Journal', Comment = '%1 = journal template type';
        UomErr: Label 'Item %1 has no unit of measure %2.', Comment = '%1 = item no., %2 = unit of measure';
        CountedErr: Label 'The count of item %1 must be a number from 0 to 99,999.', Comment = '%1 = item no.';
        LotRequiredErr: Label 'Item %1 is lot-tracked in the warehouse: every counted row needs its Lot No.', Comment = '%1 = item no.';
        DuplicateRowErr: Label 'Item %1 %2 %3 lot %4 is listed more than once.', Comment = '%1 = item no., %2 = variant, %3 = unit of measure, %4 = lot no.';
        BatchDescriptionTok: Label 'Warehouse app bin counts', Locked = true;
        BatchNameTok: Label 'MJSCOUNT', Locked = true;
        BinCountOpTok: Label 'BIN-COUNT', Locked = true;

    procedure SubmitBinCount(Bin: Record Bin; CountNo: Text; RowsJson: Text; OperationIdText: Text)
    var
        Location: Record Location;
        Template: Record "Warehouse Journal Template";
        Batch: Record "Warehouse Journal Batch";
        OperationMgt: Codeunit "MJS Whse. Operation Mgt.";
        Rows: JsonArray;
        RowToken: JsonToken;
        OperationId: Guid;
        HasOperation: Boolean;
        DocumentNo: Code[20];
        RequestText: Text;
        Total: Decimal;
    begin
        if (CountNo = '') or (StrLen(CountNo) > 20) then Error(CountNoErr);
        DocumentNo := CopyStr(CountNo, 1, MaxStrLen(DocumentNo));
        RequestText := Bin."Location Code" + '|' + Bin.Code + '|' + DocumentNo + '|' + RowsJson;
        if OperationIdText <> '' then begin
            if not Evaluate(OperationId, OperationIdText) then Error(InvalidJsonErr);
            HasOperation := not IsNullGuid(OperationId);
        end;
        if HasOperation then
            if OperationMgt.AlreadyDone(OperationId, BinCountOpTok, DocumentNo, RequestText) then
                exit;
        Location.Get(Bin."Location Code");
        if not Location."Directed Put-away and Pick" then Error(NotDirectedErr, Location.Code);
        Location.TestField("Adjustment Bin Code");
        if Bin.Code = Location."Adjustment Bin Code" then Error(AdjustmentBinErr, Bin.Code, Location.Code);
        if not Rows.ReadFrom(RowsJson) then Error(InvalidJsonErr);
        if Rows.Count() = 0 then Error(NoRowsErr);
        CheckRows(Rows);
        GetBatch(Location.Code, Template, Batch);
        foreach RowToken in Rows do
            Total += ReplaceCountLine(Location, Bin, Template, Batch, DocumentNo, RowToken.AsObject());
        if HasOperation then
            OperationMgt.Track(OperationId, BinCountOpTok, DocumentNo, Bin.Code, '', Total, Rows.Count(), RequestText, Bin."Location Code");
    end;

    /// <summary>
    /// Validates every row before anything is written.
    /// </summary>
    local procedure CheckRows(Rows: JsonArray)
    var
        Item: Record Item;
        ItemUoM: Record "Item Unit of Measure";
        WhseItemTrackingSetup: Record "Item Tracking Setup";
        ItemTrackingMgt: Codeunit "Item Tracking Management";
        RowToken: JsonToken;
        Row: JsonObject;
        Seen: List of[Text];
        ItemNo: Code[20];
        VariantCode: Code[10];
        UoMCode: Code[10];
        LotNo: Code[50];
        RowKey: Text;
        Counted: Decimal;
    begin
        foreach RowToken in Rows do begin
            if not RowToken.IsObject() then Error(InvalidJsonErr);
            Row := RowToken.AsObject();
            ReadRow(Row, ItemNo, VariantCode, UoMCode, LotNo, Counted);
            Item.Get(ItemNo);
            if not ItemUoM.Get(ItemNo, UoMCode) then Error(UomErr, ItemNo, UoMCode);
            if (Counted < 0) or (Counted > 99999) then Error(CountedErr, ItemNo);
            if ItemTrackingMgt.GetWhseItemTrkgSetup(ItemNo, WhseItemTrackingSetup) then
                if WhseItemTrackingSetup."Lot No. Required" and (LotNo = '') then
                    Error(LotRequiredErr, ItemNo);
            RowKey := ItemNo + '|' + VariantCode + '|' + UoMCode + '|' + LotNo;
            if Seen.Contains(RowKey) then Error(DuplicateRowErr, ItemNo, VariantCode, UoMCode, LotNo);
            Seen.Add(RowKey);
        end;
    end;

    local procedure ReadRow(Row: JsonObject; var ItemNo: Code[20]; var VariantCode: Code[10]; var UoMCode: Code[10]; var LotNo: Code[50]; var Counted: Decimal)
    var
        OperationMgt: Codeunit "MJS Whse. Operation Mgt.";
        Token: JsonToken;
    begin
        ItemNo := CopyStr(OperationMgt.GetText(Row, 'itemNo'), 1, MaxStrLen(ItemNo));
        VariantCode := CopyStr(OperationMgt.GetText(Row, 'variantCode'), 1, MaxStrLen(VariantCode));
        UoMCode := CopyStr(OperationMgt.GetText(Row, 'unitOfMeasureCode'), 1, MaxStrLen(UoMCode));
        LotNo := CopyStr(OperationMgt.GetText(Row, 'lotNo'), 1, MaxStrLen(LotNo));
        if (ItemNo = '') or (UoMCode = '') then Error(InvalidJsonErr);
        if not Row.Get('counted', Token) then Error(InvalidJsonErr);
        if not Token.IsValue() then Error(InvalidJsonErr);
        if Token.AsValue().IsNull() then Error(InvalidJsonErr);
        Counted := Token.AsValue().AsDecimal();
    end;

    /// <summary>
    /// The MJSCOUNT batch of the first Physical Inventory template, for the
    /// location; the template and the batch are created on first use.
    /// </summary>
    local procedure GetBatch(LocationCode: Code[10]; var Template: Record "Warehouse Journal Template"; var Batch: Record "Warehouse Journal Batch")
    begin
        Template.SetRange(Type, Template.Type::"Physical Inventory");
        if not Template.FindFirst() then begin
            // The same template BC creates the first time someone opens the Whse. Phys. Inventory Journal.
            Template.Init();
            Template.Validate(Type, Template.Type::"Physical Inventory");
            Template.Validate("Page ID");
            Template.Name := CopyStr(Format(Template.Type), 1, MaxStrLen(Template.Name));
            Template.Description := StrSubstNo(TemplateDescriptionTxt, Template.Type);
            Template.Insert();
        end;
        if Batch.Get(Template.Name, BatchNameTok, LocationCode) then
            exit;
        Batch.Init();
        Batch."Journal Template Name" := Template.Name;
        Batch.Name := BatchNameTok;
        Batch."Location Code" := LocationCode;
        Batch.Description := BatchDescriptionTok;
        Batch."Registering No. Series" := Template."Registering No. Series";
        Batch."Reason Code" := Template."Reason Code";
        Batch.Insert(true);
    end;

    /// <summary>
    /// Deletes the open count line of the same bin / item / variant / unit of
    /// measure / lot (a recount before Inventory Control registers it) and
    /// inserts the new one. Returns the counted quantity.
    /// </summary>
    local procedure ReplaceCountLine(Location: Record Location; Bin: Record Bin; Template: Record "Warehouse Journal Template"; Batch: Record "Warehouse Journal Batch"; DocumentNo: Code[20]; Row: JsonObject): Decimal
    var
        WhseJnlLine: Record "Warehouse Journal Line";
        OldLine: Record "Warehouse Journal Line";
        AdjustmentBin: Record Bin;
        ItemUoM: Record "Item Unit of Measure";
        SourceCodeSetup: Record "Source Code Setup";
        ItemNo: Code[20];
        VariantCode: Code[10];
        UoMCode: Code[10];
        LotNo: Code[50];
        Counted: Decimal;
        CalculatedBase: Decimal;
        NextLineNo: Integer;
    begin
        ReadRow(Row, ItemNo, VariantCode, UoMCode, LotNo, Counted);
        ItemUoM.Get(ItemNo, UoMCode);
        OldLine.SetRange("Journal Template Name", Template.Name);
        OldLine.SetRange("Journal Batch Name", Batch.Name);
        OldLine.SetRange("Location Code", Location.Code);
        OldLine.SetRange("Bin Code", Bin.Code);
        OldLine.SetRange("Item No.", ItemNo);
        OldLine.SetRange("Variant Code", VariantCode);
        OldLine.SetRange("Unit of Measure Code", UoMCode);
        OldLine.SetRange("Lot No.", LotNo);
        OldLine.DeleteAll(true);

        OldLine.Reset();
        OldLine.SetRange("Journal Template Name", Template.Name);
        OldLine.SetRange("Journal Batch Name", Batch.Name);
        OldLine.SetRange("Location Code", Location.Code);
        if OldLine.FindLast() then
            NextLineNo := OldLine."Line No.";
        NextLineNo += 10000;

        CalculatedBase := BinQtyBase(Location.Code, Bin.Code, ItemNo, VariantCode, UoMCode, LotNo);
        AdjustmentBin.Get(Location.Code, Location."Adjustment Bin Code");
        SourceCodeSetup.Get();

        WhseJnlLine.Init();
        WhseJnlLine."Journal Template Name" := Template.Name;
        WhseJnlLine."Journal Batch Name" := Batch.Name;
        WhseJnlLine."Location Code" := Location.Code;
        WhseJnlLine."Line No." := NextLineNo;
        WhseJnlLine.Validate("Registering Date", WorkDate());
        WhseJnlLine.Validate("Entry Type", WhseJnlLine."Entry Type"::"Positive Adjmt.");
        WhseJnlLine.Validate("Whse. Document No.", DocumentNo);
        WhseJnlLine.Validate("Item No.", ItemNo);
        WhseJnlLine.Validate("Variant Code", VariantCode);
        WhseJnlLine.Validate("Location Code", Location.Code);
        WhseJnlLine."From Bin Code" := Location."Adjustment Bin Code";
        WhseJnlLine."From Zone Code" := AdjustmentBin."Zone Code";
        WhseJnlLine."From Bin Type Code" := AdjustmentBin."Bin Type Code";
        WhseJnlLine.Validate("To Zone Code", Bin."Zone Code");
        WhseJnlLine.Validate("To Bin Code", Bin.Code);
        WhseJnlLine.Validate("Zone Code", Bin."Zone Code");
        WhseJnlLine.Validate("Bin Code", Bin.Code);
        WhseJnlLine.Validate("Source Code", SourceCodeSetup."Whse. Phys. Invt. Journal");
        WhseJnlLine.Validate("Unit of Measure Code", UoMCode);
        WhseJnlLine."Lot No." := LotNo;
        WhseJnlLine."Expiration Date" := LotExpirationDate(Location.Code, ItemNo, VariantCode, LotNo);
        WhseJnlLine."Phys. Inventory" := true;
        WhseJnlLine."Qty. (Calculated)" := Round(CalculatedBase / ItemUoM."Qty. per Unit of Measure", 0.00001);
        WhseJnlLine."Qty. (Calculated) (Base)" := CalculatedBase;
        WhseJnlLine.Validate("Qty. (Phys. Inventory)", Counted);
        WhseJnlLine."Registering No. Series" := Batch."Registering No. Series";
        WhseJnlLine."Whse. Document Type" := WhseJnlLine."Whse. Document Type"::"Whse. Phys. Inventory";
        if Batch."Reason Code" <> '' then
            WhseJnlLine."Reason Code" := Batch."Reason Code";
        WhseJnlLine.Insert(true);
        exit(Counted);
    end;

    /// <summary>
    /// The bin's stock of one item / variant / unit of measure / lot in base
    /// units: the Warehouse Entry sum Calculate Inventory uses.
    /// </summary>
    local procedure BinQtyBase(LocationCode: Code[10]; BinCode: Code[20]; ItemNo: Code[20]; VariantCode: Code[10]; UoMCode: Code[10]; LotNo: Code[50]): Decimal
    var
        WarehouseEntry: Record "Warehouse Entry";
    begin
        WarehouseEntry.SetCurrentKey("Item No.", "Bin Code", "Location Code", "Variant Code", "Unit of Measure Code", "Lot No.", "Serial No.");
        WarehouseEntry.SetRange("Item No.", ItemNo);
        WarehouseEntry.SetRange("Bin Code", BinCode);
        WarehouseEntry.SetRange("Location Code", LocationCode);
        WarehouseEntry.SetRange("Variant Code", VariantCode);
        WarehouseEntry.SetRange("Unit of Measure Code", UoMCode);
        WarehouseEntry.SetRange("Lot No.", LotNo);
        WarehouseEntry.CalcSums("Qty. (Base)");
        exit(WarehouseEntry."Qty. (Base)");
    end;

    local procedure LotExpirationDate(LocationCode: Code[10]; ItemNo: Code[20]; VariantCode: Code[10]; LotNo: Code[50]): Date
    var
        WarehouseEntry: Record "Warehouse Entry";
    begin
        if LotNo = '' then
            exit(0D);
        WarehouseEntry.SetRange("Item No.", ItemNo);
        WarehouseEntry.SetRange("Location Code", LocationCode);
        WarehouseEntry.SetRange("Variant Code", VariantCode);
        WarehouseEntry.SetRange("Lot No.", LotNo);
        WarehouseEntry.SetFilter("Expiration Date", '<>%1', 0D);
        if WarehouseEntry.FindLast() then
            exit(WarehouseEntry."Expiration Date");
        exit(0D);
    end;
}

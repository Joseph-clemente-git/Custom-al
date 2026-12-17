codeunit 70132 "MJS Whse. Pick Mgt."
{
    var NoLinesErr: Label 'Warehouse shipment %1 has no lines to pick.', Comment = '%1 = warehouse shipment no.';
    NothingToHandleErr: Label 'No pick was created for warehouse shipment %1 — nothing to handle. Check item availability and bin contents at the location.', Comment = '%1 = warehouse shipment no.';
    NoPickErr: Label 'Warehouse shipment %1 has no open pick to register.', Comment = '%1 = warehouse shipment no.';
    PickNotOnShipmentErr: Label 'Pick %1 is not an open pick of warehouse shipment %2. It may already be registered.', Comment = '%1 = warehouse pick no., %2 = warehouse shipment no.';
    InvalidJsonErr: Label 'The lines parameter is not valid JSON. Expected an array like [{"itemNo":"...","quantity":1}].';
    NothingToRegisterErr: Label 'Pick %1 has no quantity to register — every Qty. to Handle is 0.', Comment = '%1 = warehouse pick no.';
    LotTotalErr: Label 'The lots of item %1 total %2, but %3 is being registered.', Comment = '%1 = item no., %2 = lot total, %3 = quantity';
    DuplicateLotErr: Label 'Lot %1 is listed more than once for item %2.', Comment = '%1 = lot no., %2 = item no.';
    LotsOverOutstandingErr: Label 'The lots of item %1 exceed its outstanding quantity on the pick.', Comment = '%1 = item no.';
    PackageUsedErr: Label 'Shipping package %1 is already used on %2 %3. Use a new package label.', Comment = '%1 = package no., %2 = document type, %3 = document no.';
    PackageTotalErr: Label 'The shipping packages of item %1 total %2, but %3 is being registered.', Comment = '%1 = item no., %2 = package total, %3 = quantity';
    ItemOnePackageErr: Label 'Item %1 must go in one shipping package. Several items can share a package, but one item can''t be split across packages.', Comment = '%1 = item no.';
    ItemPackedErr: Label 'Item %1 is already packed in shipping package %2 on this shipment.', Comment = '%1 = item no., %2 = package no.';
    VariantRequiredErr: Label 'Item %1 (%2) needs a Variant Code, but its pick line has none. The item has variants and "Variant Mandatory if Exists" is on. To fix: on the item card set "Variant Mandatory if Exists" to No, or put the variant on the sales order line and create the pick again.', Comment = '%1 = item no., %2 = item description';
    DuplicatePackageErr: Label 'Shipping package %1 is listed more than once for item %2.', Comment = '%1 = package no., %2 = item no.';
    // AL-CR-01/02 (26.1.0.56): line-keyed registration and line packages.
    MixedLineKeysErr: Label 'Every line object must have a sourceLineNo once one of them has it. Send the Warehouse Shipment Line No. on each line.';
    DuplicateSourceLineErr: Label 'Warehouse shipment line %1 is listed more than once.', Comment = '%1 = whse. shipment line no.';
    SourceLineNotOnPickErr: Label 'Warehouse shipment line %1 has no line on pick %2.', Comment = '%1 = whse. shipment line no., %2 = pick no.';
    SourceLineItemErr: Label 'Warehouse shipment line %1 is item %2, not %3.', Comment = '%1 = whse. shipment line no., %2 = item no. on the line, %3 = item no. sent';
    NegativeQtyErr: Label 'The quantity of item %1 cannot be negative.', Comment = '%1 = item no.';
    LineQtyOverOutstandingErr: Label 'Shipment line %1 (item %2) has %3 outstanding on pick %4; %5 cannot be registered.', Comment = '%1 = line no., %2 = item no., %3 = outstanding, %4 = pick no., %5 = quantity';
    LinePackageTotalErr: Label 'The shipping packages of shipment line %1 (item %2) total %3, but %4 is being registered.', Comment = '%1 = line no., %2 = item no., %3 = package total, %4 = quantity';
    LinePackagesOverLineErr: Label 'The shipping packages of shipment line %1 (item %2) would total %3, more than the line quantity %4.', Comment = '%1 = line no., %2 = item no., %3 = package total, %4 = line quantity';
    NoCaseUomErr: Label 'Item %1 has no unit of measure marked as Shipping Case, so shipment line %3 (%2) cannot be split across shipping packages. Put it in one package, or ask Warehouse to mark the case on the item''s Units of Measure.', Comment = '%1 = item no., %2 = line unit of measure, %3 = line no.';
    NoRemainderErr: Label 'Shipment line %1 (item %2) is split into packages, and one holds less than a full case (%3 %4). Item %2 allows only full cases in a split line. Put the line in one package, or ask Warehouse to allow a case remainder for the item.', Comment = '%1 = line no., %2 = item no., %3 = case quantity, %4 = base unit of measure';
    PackageOverCaseErr: Label 'Shipping package %1 holds %2 %3 of item %4, more than one full case (%5 %3). A split line gets one package per full case.', Comment = '%1 = package no., %2 = base quantity, %3 = base unit of measure, %4 = item no., %5 = case quantity in base';
    OneRemainderErr: Label 'Shipment line %1 (item %2) is split into several packages that are not full cases. Only one package may hold the remainder below a full case (%3 %4).', Comment = '%1 = line no., %2 = item no., %3 = case quantity, %4 = case unit of measure';
    SplitNeedsFullCaseErr: Label 'Shipment line %1 (item %2) is split across packages but none holds a full case (%3 %4). Put it in one package.', Comment = '%1 = line no., %2 = item no., %3 = case quantity, %4 = case unit of measure';
    LegacyPackagesErr: Label 'Item %1 was packed on shipment %2 before line-level packages (26.1.0.56) and is on more than one line. Register the rest of this pick in Business Central.', Comment = '%1 = item no., %2 = whse. shipment no.';
    RegisterPickOpTok: Label 'REGISTER-PICK', Locked = true;
    // API sessions run in UTC, so Today/Time would stamp UTC times on the
    // documents. Convert to warehouse local time instead. The Philippines
    // is UTC+8 with no DST — Windows id "Singapore Standard Time".
    WarehouseTzTok: Label 'Singapore Standard Time', Locked = true;
    /// <summary>
    /// Replicates the BC client's Create Pick action on the Warehouse Shipment
    /// page: releases the shipment if it is still open, then runs the
    /// Whse.-Shipment - Create Pick report silently for all its lines.
    /// Errors if BC ends up creating no pick activity (so an API caller gets a
    /// real failure instead of a silent no-op).
    /// </summary>
    procedure CreatePick(var WhseShptHeader: Record "Warehouse Shipment Header"; AssignedUserId: Code[50]; SortingMethod: Enum "Whse. Activity Sorting Method")
    var
        WhseShptLine: Record "Warehouse Shipment Line";
        ReleaseWhseShipment: Codeunit "Whse.-Shipment Release";
        CreatePickReport: Report "Whse.-Shipment - Create Pick";
    begin
        if WhseShptHeader.Status = WhseShptHeader.Status::Open then ReleaseWhseShipment.Release(WhseShptHeader);
        // Stamp the assignment onto the shipment header too, so Assigned User
        // ID / Assignment Date / Assignment Time / Sorting Method show on the
        // BC document (the report below only writes them to the pick).
        // Validating Assigned User ID fills the date/time automatically (it
        // requires the user to be a Warehouse Employee at the location), but
        // with the session's UTC clock — override with warehouse local time.
        if(AssignedUserId <> '') and (AssignedUserId <> WhseShptHeader."Assigned User ID")then begin
            WhseShptHeader.Validate("Assigned User ID", AssignedUserId);
            WhseShptHeader."Assignment Date":=DT2Date(LocalNow());
            WhseShptHeader."Assignment Time":=DT2Time(LocalNow());
        end;
        if SortingMethod <> WhseShptHeader."Sorting Method" then WhseShptHeader.Validate("Sorting Method", SortingMethod);
        WhseShptHeader.Modify(true);
        WhseShptLine.SetRange("No.", WhseShptHeader."No.");
        if not WhseShptLine.FindFirst()then Error(NoLinesErr, WhseShptHeader."No.");
        CreatePickReport.SetWhseShipmentLine(WhseShptLine, WhseShptHeader);
        CreatePickReport.Initialize(AssignedUserId, SortingMethod, false, false, false);
        CreatePickReport.SetHideValidationDialog(true);
        CreatePickReport.UseRequestPage(false);
        CreatePickReport.RunModal();
        if not PickExists(WhseShptHeader."No.")then Error(NothingToHandleErr, WhseShptHeader."No.");
        FixPickAssignmentTime(WhseShptHeader."No.");
    end;
    /// <summary>
    /// The Create Pick report stamps Assignment Date/Time on the pick using
    /// the API session's UTC clock — rewrite them in warehouse local time.
    /// </summary>
    local procedure FixPickAssignmentTime(WhseShipmentNo: Code[20])
    var
        PickHeader: Record "Warehouse Activity Header";
    begin
        FindPick(WhseShipmentNo, '', PickHeader);
        if PickHeader."Assigned User ID" = '' then exit;
        PickHeader."Assignment Date":=DT2Date(LocalNow());
        PickHeader."Assignment Time":=DT2Time(LocalNow());
        PickHeader.Modify();
    end;
    local procedure LocalNow(): DateTime var
        TimeZoneCU: Codeunit "Time Zone";
    begin
        exit(CurrentDateTime() + TimeZoneCU.GetTimezoneOffset(CurrentDateTime(), WarehouseTzTok));
    end;
    /// <summary>
    /// Replicates Register Pick on the Warehouse Pick document belonging to
    /// the shipment. LinesJson is an array like
    /// [{"itemNo":"TI-000001","quantity":1}] (optional binCode and lots
    /// [{"lotNo","expirationDate","quantity"}] and packages [{"packageNo","quantity"}]
    /// or a single packageNo per item) — the given quantity is applied
    /// as Qty. to Handle per item (distributed across that item's Take and
    /// Place lines); items not mentioned register 0. An empty LinesJson
    /// registers everything outstanding (BC's Autofill Qty. to Handle).
    /// A shipment can have several open picks: an optional "pickNo" on the
    /// first line object names the one to register; without it the first
    /// open pick is used.
    /// </summary>
    /// 26.1.0.56: "sourceLineNo" (Warehouse Shipment Line No.) on every line
    /// object registers per shipment line (AL-CR-01): bins, lots, quantities
    /// and packages apply only to that line's pick lines, so the same item on
    /// two lines is no longer merged. A line may then be split into one
    /// shipping package per full case (AL-CR-02, see CheckLinePackageRule).
    /// "operationId" (a GUID) on the first line object makes the call
    /// idempotent: a retry of a committed registration changes nothing, and
    /// the warehouseOperations API proves the commit.
    procedure RegisterPick(WhseShipmentNo: Code[20]; LinesJson: Text)
    var
        PickHeader: Record "Warehouse Activity Header";
        OperationMgt: Codeunit "MJS Whse. Operation Mgt.";
        OperationId: Guid;
        HasOperation: Boolean;
        RegisteredQty: Decimal;
        RegisteredLines: Integer;
    begin
        HasOperation := OperationMgt.TryGetOperationIdFromLines(LinesJson, OperationId);
        if HasOperation then
            if OperationMgt.AlreadyDone(OperationId, RegisterPickOpTok, WhseShipmentNo, LinesJson) then
                exit;
        FindPick(WhseShipmentNo, PickNoFromLines(LinesJson), PickHeader);
        if LinesJson = '' then AutofillQtyToHandle(PickHeader)
        else
            ApplyQuantities(PickHeader, WhseShipmentNo, LinesJson);
        RegisterPickDoc(PickHeader, RegisteredQty, RegisteredLines);
        if HasOperation then
            OperationMgt.Track(OperationId, RegisterPickOpTok, WhseShipmentNo, PickHeader."No.",
                OperationMgt.LastRegisteredNo(PickHeader.Type, PickHeader."No."), RegisteredQty, RegisteredLines, LinesJson, PickHeader."Location Code");
    end;
    local procedure FindPick(WhseShipmentNo: Code[20]; PickNo: Code[20]; var PickHeader: Record "Warehouse Activity Header")
    var
        WhseActivityLine: Record "Warehouse Activity Line";
    begin
        WhseActivityLine.SetRange("Activity Type", WhseActivityLine."Activity Type"::Pick);
        WhseActivityLine.SetRange("Whse. Document Type", WhseActivityLine."Whse. Document Type"::Shipment);
        WhseActivityLine.SetRange("Whse. Document No.", WhseShipmentNo);
        if PickNo <> '' then WhseActivityLine.SetRange("No.", PickNo);
        if not WhseActivityLine.FindFirst()then begin
            if PickNo <> '' then Error(PickNotOnShipmentErr, PickNo, WhseShipmentNo);
            Error(NoPickErr, WhseShipmentNo);
        end;
        PickHeader.Get(PickHeader.Type::Pick, WhseActivityLine."No.");
    end;
    local procedure PickNoFromLines(LinesJson: Text): Code[20]
    var
        Items: JsonArray;
        ItemToken: JsonToken;
    begin
        // Invalid JSON is reported by ApplyQuantities; here it only means no pick No.
        if LinesJson = '' then exit('');
        if not Items.ReadFrom(LinesJson)then exit('');
        if not Items.Get(0, ItemToken)then exit('');
        if not ItemToken.IsObject()then exit('');
        exit(CopyStr(GetJsonText(ItemToken.AsObject(), 'pickNo'), 1, 20));
    end;
    local procedure AutofillQtyToHandle(var PickHeader: Record "Warehouse Activity Header")
    var
        WhseActivityLine: Record "Warehouse Activity Line";
    begin
        WhseActivityLine.SetRange("Activity Type", PickHeader.Type);
        WhseActivityLine.SetRange("No.", PickHeader."No.");
        WhseActivityLine.AutofillQtyToHandle(WhseActivityLine);
    end;
    local procedure ApplyQuantities(var PickHeader: Record "Warehouse Activity Header"; WhseShipmentNo: Code[20]; LinesJson: Text)
    var
        WhseActivityLine: Record "Warehouse Activity Line";
        Items: JsonArray;
        ItemToken: JsonToken;
        ValueToken: JsonToken;
        ItemObject: JsonObject;
        ItemNo: Code[20];
        Qty: Decimal;
        SourceLineNo: Integer;
        LineMode: Boolean;
        SeenLines: List of[Integer];
    begin
        if not Items.ReadFrom(LinesJson)then Error(InvalidJsonErr);
        LineMode := UsesSourceLineNo(Items);
        // Zero everything first so items the caller doesn't mention (or sends
        // 0 for) register nothing.
        WhseActivityLine.SetRange("Activity Type", PickHeader.Type);
        WhseActivityLine.SetRange("No.", PickHeader."No.");
        if WhseActivityLine.FindSet(true)then repeat WhseActivityLine.Validate("Qty. to Handle", 0);
                WhseActivityLine.Modify(true);
            until WhseActivityLine.Next() = 0;
        foreach ItemToken in Items do begin
            ItemObject:=ItemToken.AsObject();
            if not ItemObject.Get('itemNo', ValueToken)then Error(InvalidJsonErr);
            ItemNo:=CopyStr(ValueToken.AsValue().AsText(), 1, MaxStrLen(ItemNo));
            if not ItemObject.Get('quantity', ValueToken)then Error(InvalidJsonErr);
            Qty:=ValueToken.AsValue().AsDecimal();
            SourceLineNo := 0;
            if LineMode then begin
                // AL-CR-01: everything below applies to this shipment line only.
                if Qty < 0 then Error(NegativeQtyErr, ItemNo);
                SourceLineNo := GetJsonInteger(ItemObject, 'sourceLineNo');
                if SeenLines.Contains(SourceLineNo) then Error(DuplicateSourceLineErr, SourceLineNo);
                SeenLines.Add(SourceLineNo);
                CheckSourceLineOnPick(PickHeader, WhseShipmentNo, SourceLineNo, ItemNo);
            end;
            // Optional per-item take bin: BC only pre-fills the Take bin from
            // the item's DEFAULT bin content, so a non-default bin arrives
            // blank and registration would fail — the caller selects the bin
            // (from binContents) and it is validated onto the blank Take
            // lines here.
            SetTakeBinIfBlank(PickHeader, ItemNo, SourceLineNo, CopyStr(GetJsonText(ItemObject, 'binCode'), 1, 20));
            // Optional lots chosen by the checker: a lot-tracked item can't
            // register with a blank Lot No.
            if ItemObject.Get('lots', ValueToken)then if ValueToken.IsArray()then AssignLots(PickHeader, ItemNo, SourceLineNo, ValueToken.AsArray(), Qty);
            // Optional shipping packages the checker packed the item in.
            if LineMode then
                SetLinePackages(WhseShipmentNo, SourceLineNo, ItemNo, ItemObject, Qty)
            else
                SetPackages(WhseShipmentNo, ItemNo, ItemObject, Qty);
            DistributeQty(PickHeader, ItemNo, SourceLineNo, "Warehouse Action Type"::Take, Qty);
            DistributeQty(PickHeader, ItemNo, SourceLineNo, "Warehouse Action Type"::Place, Qty);
        end;
    end;
    /// <summary>
    /// True when the lines carry "sourceLineNo" (26.1.0.56 line-keyed
    /// payload). Every line object must then carry it.
    /// </summary>
    local procedure UsesSourceLineNo(Items: JsonArray): Boolean
    var
        ItemToken: JsonToken;
        WithKey: Integer;
        WithoutKey: Integer;
    begin
        foreach ItemToken in Items do begin
            if not ItemToken.IsObject() then Error(InvalidJsonErr);
            if ItemToken.AsObject().Contains('sourceLineNo') then
                WithKey += 1
            else
                WithoutKey += 1;
        end;
        if (WithKey > 0) and (WithoutKey > 0) then Error(MixedLineKeysErr);
        exit(WithKey > 0);
    end;
    local procedure GetJsonInteger(Obj: JsonObject; KeyName: Text): Integer
    var
        Token: JsonToken;
        Value: Integer;
    begin
        if not Obj.Get(KeyName, Token) then Error(InvalidJsonErr);
        if not Token.IsValue() then Error(InvalidJsonErr);
        if Token.AsValue().IsNull() then Error(InvalidJsonErr);
        Value := Token.AsValue().AsInteger();
        if Value <= 0 then Error(InvalidJsonErr);
        exit(Value);
    end;
    /// <summary>
    /// The shipment line must have lines on this pick, for the same item.
    /// </summary>
    local procedure CheckSourceLineOnPick(var PickHeader: Record "Warehouse Activity Header"; WhseShipmentNo: Code[20]; SourceLineNo: Integer; ItemNo: Code[20])
    var
        WhseActivityLine: Record "Warehouse Activity Line";
    begin
        WhseActivityLine.SetRange("Activity Type", PickHeader.Type);
        WhseActivityLine.SetRange("No.", PickHeader."No.");
        WhseActivityLine.SetRange("Whse. Document Type", WhseActivityLine."Whse. Document Type"::Shipment);
        WhseActivityLine.SetRange("Whse. Document No.", WhseShipmentNo);
        WhseActivityLine.SetRange("Whse. Document Line No.", SourceLineNo);
        if not WhseActivityLine.FindFirst() then Error(SourceLineNotOnPickErr, SourceLineNo, PickHeader."No.");
        if WhseActivityLine."Item No." <> ItemNo then Error(SourceLineItemErr, SourceLineNo, WhseActivityLine."Item No.", ItemNo);
    end;
    /// <summary>
    /// Filters the pick's lines of an item; with a shipment line No. (AL-CR-01)
    /// only that line's Take and Place lines.
    /// </summary>
    local procedure FilterItemLines(var WhseActivityLine: Record "Warehouse Activity Line"; var PickHeader: Record "Warehouse Activity Header"; ItemNo: Code[20]; SourceLineNo: Integer)
    begin
        WhseActivityLine.SetRange("Activity Type", PickHeader.Type);
        WhseActivityLine.SetRange("No.", PickHeader."No.");
        WhseActivityLine.SetRange("Item No.", ItemNo);
        if SourceLineNo <> 0 then
            WhseActivityLine.SetRange("Whse. Document Line No.", SourceLineNo);
    end;
    local procedure GetJsonText(Obj: JsonObject; KeyName: Text): Text var
        Token: JsonToken;
    begin
        if Obj.Get(KeyName, Token)then if Token.IsValue() and not Token.AsValue().IsNull()then exit(Token.AsValue().AsText());
        exit('');
    end;
    /// <summary>
    /// Custom rule: records the shipping package the item went into —
    /// "packages" [{"packageNo","quantity"}] with one entry for the registered
    /// Qty, or a single "packageNo". An item goes in one package; several
    /// items can share one; a package belongs to one shipment only (open or
    /// posted). Partial registrations add up. Runs inside the Register Pick
    /// call, so a refusal rolls it all back.
    /// </summary>
    // The API user may lack a permission set for this table; grant it here only.
    [InherentPermissions(PermissionObjectType::TableData, Database::"MJS Shipment Package", 'RIM')]
    local procedure SetPackages(WhseShipmentNo: Code[20]; ItemNo: Code[20]; ItemObject: JsonObject; Qty: Decimal)
    var
        ShipmentPackage: Record "MJS Shipment Package";
        WhseShptLine: Record "Warehouse Shipment Line";
        Packages: JsonArray;
        PackageToken: JsonToken;
        PackageObject: JsonObject;
        ValueToken: JsonToken;
        PackageNos: List of[Code[50]];
        PackageQtys: List of[Decimal];
        PackageNo: Code[50];
        PackageQty: Decimal;
        Total: Decimal;
        i: Integer;
    begin
        if Qty <= 0 then exit;
        if ItemObject.Get('packages', ValueToken)then if ValueToken.IsArray()then Packages:=ValueToken.AsArray();
        foreach PackageToken in Packages do begin
            PackageObject:=PackageToken.AsObject();
            PackageNo:=CopyStr(GetJsonText(PackageObject, 'packageNo'), 1, MaxStrLen(PackageNo));
            if(PackageNo = '') or not PackageObject.Get('quantity', ValueToken)then Error(InvalidJsonErr);
            PackageQty:=ValueToken.AsValue().AsDecimal();
            if PackageQty <= 0 then Error(InvalidJsonErr);
            if PackageNos.Contains(PackageNo)then Error(DuplicatePackageErr, PackageNo, ItemNo);
            PackageNos.Add(PackageNo);
            PackageQtys.Add(PackageQty);
            Total+=PackageQty;
        end;
        if PackageNos.Count() = 0 then begin
            PackageNo:=CopyStr(GetJsonText(ItemObject, 'packageNo'), 1, MaxStrLen(PackageNo));
            if PackageNo = '' then exit;
            PackageNos.Add(PackageNo);
            PackageQtys.Add(Qty);
            Total:=Qty;
        end;
        if Total <> Qty then Error(PackageTotalErr, ItemNo, Total, Qty);
        // Custom rule (GMPI 26.1.0.48): an item goes whole into one package
        // (several items can share one), also over partial registrations.
        if PackageNos.Count() > 1 then Error(ItemOnePackageErr, ItemNo);
        ShipmentPackage.SetRange("Whse. Shipment No.", WhseShipmentNo);
        ShipmentPackage.SetRange("Item No.", ItemNo);
        ShipmentPackage.SetFilter("Package No.", '<>%1', PackageNos.Get(1));
        if ShipmentPackage.FindFirst()then Error(ItemPackedErr, ItemNo, ShipmentPackage."Package No.");
        ShipmentPackage.Reset();
        WhseShptLine.SetRange("No.", WhseShipmentNo);
        WhseShptLine.SetRange("Item No.", ItemNo);
        WhseShptLine.SetFilter("MJS Package No.", '<>%1&<>%2', '', PackageNos.Get(1));
        if WhseShptLine.FindFirst()then Error(ItemPackedErr, ItemNo, WhseShptLine."MJS Package No.");
        // The one package holds everything picked of the item: what earlier
        // registrations picked plus this one (not +=, so a stale row from a
        // failed attempt can't double it).
        WhseShptLine.SetRange("MJS Package No.");
        WhseShptLine.CalcSums("Qty. Picked");
        PackageQtys.Set(1, PackageQtys.Get(1) + WhseShptLine."Qty. Picked");
        WhseShptLine.Reset();
        for i:=1 to PackageNos.Count()do begin
            PackageNo:=PackageNos.Get(i);
            CheckPackageFree(WhseShipmentNo, PackageNo);
            if ShipmentPackage.Get(WhseShipmentNo, ItemNo, PackageNo)then begin
                ShipmentPackage.Quantity:=PackageQtys.Get(i);
                ShipmentPackage.Modify();
            end
            else
            begin
                ShipmentPackage.Init();
                ShipmentPackage."Whse. Shipment No.":=WhseShipmentNo;
                ShipmentPackage."Item No.":=ItemNo;
                ShipmentPackage."Package No.":=PackageNo;
                ShipmentPackage.Quantity:=PackageQtys.Get(i);
                ShipmentPackage.Insert();
            end;
        end;
        // The line's own field (shown on the BC pages) names the package only
        // while the whole item is in one box; the split is in this table.
        ShipmentPackage.Reset();
        ShipmentPackage.SetRange("Whse. Shipment No.", WhseShipmentNo);
        ShipmentPackage.SetRange("Item No.", ItemNo);
        PackageNo:='';
        if ShipmentPackage.Count() = 1 then if ShipmentPackage.FindFirst()then PackageNo:=ShipmentPackage."Package No.";
        WhseShptLine.SetRange("No.", WhseShipmentNo);
        WhseShptLine.SetRange("Item No.", ItemNo);
        WhseShptLine.ModifyAll("MJS Package No.", PackageNo);
    end;
    [InherentPermissions(PermissionObjectType::TableData, Database::"MJS Shipment Package", 'R')]
    [InherentPermissions(PermissionObjectType::TableData, Database::"MJS Shipment Line Package", 'R')]
    local procedure CheckPackageFree(WhseShipmentNo: Code[20]; PackageNo: Code[50])
    var
        ShipmentPackage: Record "MJS Shipment Package";
        LinePackage: Record "MJS Shipment Line Package";
        WhseShptLine: Record "Warehouse Shipment Line";
        PostedWhseShptLine: Record "Posted Whse. Shipment Line";
    begin
        ShipmentPackage.SetCurrentKey("Package No.");
        ShipmentPackage.SetRange("Package No.", PackageNo);
        ShipmentPackage.SetFilter("Whse. Shipment No.", '<>%1', WhseShipmentNo);
        if ShipmentPackage.FindFirst()then Error(PackageUsedErr, PackageNo, 'warehouse shipment', ShipmentPackage."Whse. Shipment No.");
        // Line packages (26.1.0.56) keep the Whse. Shipment No. after posting,
        // so this also covers posted shipments.
        LinePackage.SetCurrentKey("Package No.");
        LinePackage.SetRange("Package No.", PackageNo);
        LinePackage.SetFilter("Whse. Shipment No.", '<>%1', WhseShipmentNo);
        if LinePackage.FindFirst() then Error(PackageUsedErr, PackageNo, 'warehouse shipment', LinePackage."Whse. Shipment No.");
        // Packages registered before GMPI 26.1.0.45 exist only on the lines.
        WhseShptLine.SetCurrentKey("MJS Package No.");
        WhseShptLine.SetRange("MJS Package No.", PackageNo);
        WhseShptLine.SetFilter("No.", '<>%1', WhseShipmentNo);
        if WhseShptLine.FindFirst()then Error(PackageUsedErr, PackageNo, 'warehouse shipment', WhseShptLine."No.");
        PostedWhseShptLine.SetCurrentKey("MJS Package No.");
        PostedWhseShptLine.SetRange("MJS Package No.", PackageNo);
        PostedWhseShptLine.SetFilter("Whse. Shipment No.", '<>%1', WhseShipmentNo);
        if PostedWhseShptLine.FindFirst()then Error(PackageUsedErr, PackageNo, 'posted warehouse shipment', PostedWhseShptLine."No.");
    end;
    /// <summary>
    /// The shipping packages of an item on a warehouse shipment as JSON
    /// [{"packageNo","quantity"}], in the pick line's unit of measure.
    /// </summary>
    /// <summary>
    /// The shipping packages of an item on a warehouse shipment for the BC
    /// pages: "P1" for one box, "P1 (10), P2 (2)" when split. Falls back to
    /// LinePackageNo (packages registered before GMPI 26.1.0.45).
    /// </summary>
    [InherentPermissions(PermissionObjectType::TableData, Database::"MJS Shipment Package", 'R')]
    procedure PackagesText(WhseShipmentNo: Code[20]; ItemNo: Code[20]; LinePackageNo: Code[50]): Text
    var
        ShipmentPackage: Record "MJS Shipment Package";
        Result: Text;
    begin
        ShipmentPackage.SetRange("Whse. Shipment No.", WhseShipmentNo);
        ShipmentPackage.SetRange("Item No.", ItemNo);
        if ShipmentPackage.Count() = 0 then exit(LinePackageNo);
        if ShipmentPackage.Count() = 1 then begin
            ShipmentPackage.FindFirst();
            exit(ShipmentPackage."Package No.");
        end;
        ShipmentPackage.FindSet();
        repeat
            if Result <> '' then Result += ', ';
            Result += StrSubstNo('%1 (%2)', ShipmentPackage."Package No.", Format(ShipmentPackage.Quantity));
        until ShipmentPackage.Next() = 0;
        exit(Result);
    end;
    [InherentPermissions(PermissionObjectType::TableData, Database::"MJS Shipment Package", 'R')]
    procedure PackagesJson(WhseShipmentNo: Code[20]; ItemNo: Code[20]): Text var
        ShipmentPackage: Record "MJS Shipment Package";
        Packages: JsonArray;
        PackageObject: JsonObject;
        Result: Text;
    begin
        ShipmentPackage.SetRange("Whse. Shipment No.", WhseShipmentNo);
        ShipmentPackage.SetRange("Item No.", ItemNo);
        if ShipmentPackage.FindSet()then repeat Clear(PackageObject);
                PackageObject.Add('packageNo', ShipmentPackage."Package No.");
                PackageObject.Add('quantity', ShipmentPackage.Quantity);
                Packages.Add(PackageObject);
            until ShipmentPackage.Next() = 0;
        Packages.WriteTo(Result);
        exit(Result);
    end;
    local procedure SetTakeBinIfBlank(var PickHeader: Record "Warehouse Activity Header"; ItemNo: Code[20]; SourceLineNo: Integer; BinCode: Code[20])
    var
        WhseActivityLine: Record "Warehouse Activity Line";
    begin
        if BinCode = '' then exit;
        FilterItemLines(WhseActivityLine, PickHeader, ItemNo, SourceLineNo);
        WhseActivityLine.SetRange("Action Type", WhseActivityLine."Action Type"::Take);
        WhseActivityLine.SetRange("Bin Code", '');
        if WhseActivityLine.FindSet(true)then repeat WhseActivityLine.Validate("Bin Code", BinCode);
                WhseActivityLine.Modify(true);
            until WhseActivityLine.Next() = 0;
    end;
    /// <summary>
    /// Sets the checker's lots (Lot No., Expiration Date as yyyy-mm-dd,
    /// Quantity in the pick line's UOM) on the item's Take and Place lines,
    /// replacing any lot Create Pick set, and splits a line (BC's Split Line)
    /// where a lot covers only part of it. The lots must total Qty. On
    /// Register, BC carries the pick's lots back to the source line's Item
    /// Tracking Lines.
    /// </summary>
    local procedure AssignLots(var PickHeader: Record "Warehouse Activity Header"; ItemNo: Code[20]; SourceLineNo: Integer; Lots: JsonArray; Qty: Decimal)
    var
        LotToken: JsonToken;
        LotObject: JsonObject;
        ValueToken: JsonToken;
        LotNos: List of[Code[50]];
        ExpirationDates: List of[Date];
        LotQtys: List of[Decimal];
        LotNo: Code[50];
        ExpirationDateText: Text;
        ExpirationDate: Date;
        LotQty: Decimal;
        Total: Decimal;
    begin
        if Lots.Count() = 0 then exit;
        foreach LotToken in Lots do begin
            LotObject:=LotToken.AsObject();
            LotNo:=CopyStr(GetJsonText(LotObject, 'lotNo'), 1, MaxStrLen(LotNo));
            if(LotNo = '') or not LotObject.Get('quantity', ValueToken)then Error(InvalidJsonErr);
            LotQty:=ValueToken.AsValue().AsDecimal();
            if LotQty <= 0 then Error(InvalidJsonErr);
            ExpirationDate:=0D;
            ExpirationDateText:=GetJsonText(LotObject, 'expirationDate');
            if ExpirationDateText <> '' then if not Evaluate(ExpirationDate, ExpirationDateText, 9)then Error(InvalidJsonErr);
            if LotNos.Contains(LotNo)then Error(DuplicateLotErr, LotNo, ItemNo);
            LotNos.Add(LotNo);
            ExpirationDates.Add(ExpirationDate);
            LotQtys.Add(LotQty);
            Total+=LotQty;
        end;
        if Total <> Qty then Error(LotTotalErr, ItemNo, Total, Qty);
        AssignLotsToLines(PickHeader, ItemNo, SourceLineNo, "Warehouse Action Type"::Take, LotNos, ExpirationDates, LotQtys);
        AssignLotsToLines(PickHeader, ItemNo, SourceLineNo, "Warehouse Action Type"::Place, LotNos, ExpirationDates, LotQtys);
    end;
    /// <summary>
    /// Walks the item's lines of one action type in Line No. order (the order
    /// DistributeQty fills) and gives each lot its quantity; a split inserts
    /// the remainder right after the line, so it is the next line visited.
    /// </summary>
    local procedure AssignLotsToLines(var PickHeader: Record "Warehouse Activity Header"; ItemNo: Code[20]; SourceLineNo: Integer; ActionType: Enum "Warehouse Action Type"; LotNos: List of[Code[50]]; ExpirationDates: List of[Date]; LotQtys: List of[Decimal])
    var
        WhseActivityLine: Record "Warehouse Activity Line";
        LineToSet: Record "Warehouse Activity Line";
        NewWhseActivityLine: Record "Warehouse Activity Line";
        LotIndex: Integer;
        LotLeft: Decimal;
    begin
        LotIndex:=1;
        LotLeft:=LotQtys.Get(1);
        FilterItemLines(WhseActivityLine, PickHeader, ItemNo, SourceLineNo);
        WhseActivityLine.SetRange("Action Type", ActionType);
        WhseActivityLine.SetFilter("Qty. Outstanding", '>0');
        while(LotIndex <= LotNos.Count()) and WhseActivityLine.FindFirst()do begin
            // Unfiltered copy: SplitLine finds the next line No. through the
            // record's own filters.
            LineToSet.Get(WhseActivityLine."Activity Type", WhseActivityLine."No.", WhseActivityLine."Line No.");
            if LineToSet."Qty. Outstanding" > LotLeft then begin
                LineToSet.Validate("Qty. to Handle", LotLeft);
                WhseActivityLine.SplitLine(LineToSet, NewWhseActivityLine);
                // Directed put-away and pick blanks the new Take line's bin; the
                // remainder is still in the same bin.
                if(NewWhseActivityLine."Bin Code" = '') and (LineToSet."Bin Code" <> '')then begin
                    NewWhseActivityLine.Validate("Bin Code", LineToSet."Bin Code");
                    NewWhseActivityLine.Modify(true);
                end;
            end;
            LineToSet.Validate("Lot No.", LotNos.Get(LotIndex));
            if ExpirationDates.Get(LotIndex) <> 0D then LineToSet.Validate("Expiration Date", ExpirationDates.Get(LotIndex));
            LineToSet.Modify(true);
            LotLeft-=LineToSet."Qty. Outstanding";
            if LotLeft <= 0 then begin
                LotIndex+=1;
                if LotIndex <= LotNos.Count()then LotLeft:=LotQtys.Get(LotIndex);
            end;
            WhseActivityLine.SetFilter("Line No.", '>%1', LineToSet."Line No.");
        end;
        if LotIndex <= LotNos.Count()then Error(LotsOverOutstandingErr, ItemNo);
    end;
    /// <summary>
    /// Fills PickLot with the Lot No. lookup of one pick line — what the BC
    /// client's Item Tracking Summary shows from the line's Lot No. field
    /// (Warehouse Activity Line.LookUpTrackingSummary): the standard Item
    /// Tracking Data Collection, with the line's bin as the current bin.
    /// Filtered to the pick line's unit of measure: only lots with stock in
    /// that UOM in the line's bin are returned, Total Quantity is that UOM
    /// stock, and Available = min(that, Bin Content, Total Available Quantity)
    /// in the line's UOM (the standard summary is in base across all UOMs).
    /// </summary>
    procedure FillPickLots(PickNo: Code[20]; PickLineNo: Integer; BinCode: Code[20]; var PickLot: Record "MJS Pick Lot Buffer" temporary)
    var
        WhseActivityLine: Record "Warehouse Activity Line";
        Item: Record Item;
        ItemTrackingCode: Record "Item Tracking Code";
        TempTrackingSpecification: Record "Tracking Specification" temporary;
        TempEntrySummary: Record "Entry Summary" temporary;
        ItemTrackingDataCollection: Codeunit "Item Tracking Data Collection";
        AvailableBase: Decimal;
        QtyPerUoM: Decimal;
        UoMQty: Decimal;
        Available: Decimal;
    begin
        if not WhseActivityLine.Get(WhseActivityLine."Activity Type"::Pick, PickNo, PickLineNo)then exit;
        // A blank take bin is filled at Register Pick from the caller's
        // choice (SetTakeBinIfBlank); look lots up in that bin. Not saved here.
        if(WhseActivityLine."Bin Code" = '') and (BinCode <> '')then WhseActivityLine."Bin Code":=BinCode;
        Item.Get(WhseActivityLine."Item No.");
        if Item."Item Tracking Code" = '' then exit;
        ItemTrackingCode.Get(Item."Item Tracking Code");
        // Same tracking spec the standard lookup builds
        // (InitTrackingSpecFromWhseActivLine is local in the base app).
        TempTrackingSpecification.Init();
        TempTrackingSpecification.SetSource(WhseActivityLine."Source Type", WhseActivityLine."Source Subtype", WhseActivityLine."Source No.", WhseActivityLine."Source Line No.", '', 0);
        TempTrackingSpecification."Item No.":=WhseActivityLine."Item No.";
        TempTrackingSpecification."Location Code":=WhseActivityLine."Location Code";
        TempTrackingSpecification."Variant Code":=WhseActivityLine."Variant Code";
        TempTrackingSpecification."Qty. per Unit of Measure":=WhseActivityLine."Qty. per Unit of Measure";
        TempTrackingSpecification."Bin Code":=WhseActivityLine."Bin Code";
        TempTrackingSpecification."Quantity (Base)":=WhseActivityLine."Qty. Outstanding (Base)";
        TempTrackingSpecification."Qty. to Handle":=WhseActivityLine."Qty. Outstanding";
        TempTrackingSpecification."Qty. to Handle (Base)":=WhseActivityLine."Qty. Outstanding (Base)";
        ItemTrackingDataCollection.SetCurrentBinAndItemTrkgCode(WhseActivityLine."Bin Code", ItemTrackingCode);
        ItemTrackingDataCollection.RetrieveLookupData(TempTrackingSpecification, true);
        ItemTrackingDataCollection.GetTempGlobalEntrySummary(TempEntrySummary);
        QtyPerUoM:=WhseActivityLine."Qty. per Unit of Measure";
        if QtyPerUoM = 0 then QtyPerUoM:=1;
        TempEntrySummary.Reset();
        TempEntrySummary.SetRange("Serial No.", '');
        TempEntrySummary.SetRange("Non Serial Tracking", true);
        TempEntrySummary.SetFilter("Lot No.", '<>%1', '');
        if TempEntrySummary.FindSet()then repeat UoMQty:=LotQtyInUoM(WhseActivityLine, TempEntrySummary."Lot No.");
                if UoMQty > 0 then begin
                    AvailableBase:=TempEntrySummary."Total Available Quantity";
                    if TempEntrySummary."Bin Active" and (TempEntrySummary."Bin Content" < AvailableBase)then AvailableBase:=TempEntrySummary."Bin Content";
                    Available:=Round(AvailableBase / QtyPerUoM, 0.00001);
                    if UoMQty < Available then Available:=UoMQty;
                    PickLot.Init();
                    PickLot."Pick No.":=PickNo;
                    PickLot."Pick Line No.":=PickLineNo;
                    PickLot."Lot No.":=TempEntrySummary."Lot No.";
                    if not PickLot.Find()then begin
                        PickLot."Expiration Date":=TempEntrySummary."Expiration Date";
                        PickLot."Total Quantity":=UoMQty;
                        PickLot."Available Quantity":=Available;
                        PickLot."Unit of Measure Code":=WhseActivityLine."Unit of Measure Code";
                        PickLot."Bin Code":=WhseActivityLine."Bin Code";
                        PickLot.Insert();
                    end;
                end;
            until TempEntrySummary.Next() = 0;
    end;
    /// <summary>
    /// A lot's stock in the pick line's own unit of measure (Warehouse Entry
    /// Quantity, not base) in the line's bin — the same Warehouse Entry
    /// filters the standard bin-content calculation uses, plus the UOM. A
    /// blank bin falls back to the whole location.
    /// </summary>
    local procedure LotQtyInUoM(WhseActivityLine: Record "Warehouse Activity Line"; LotNo: Code[50]): Decimal var
        WarehouseEntry: Record "Warehouse Entry";
    begin
        WarehouseEntry.SetRange("Item No.", WhseActivityLine."Item No.");
        if WhseActivityLine."Bin Code" <> '' then WarehouseEntry.SetRange("Bin Code", WhseActivityLine."Bin Code");
        WarehouseEntry.SetRange("Location Code", WhseActivityLine."Location Code");
        WarehouseEntry.SetRange("Variant Code", WhseActivityLine."Variant Code");
        WarehouseEntry.SetRange("Unit of Measure Code", WhseActivityLine."Unit of Measure Code");
        WarehouseEntry.SetRange("Lot No.", LotNo);
        WarehouseEntry.CalcSums(Quantity);
        exit(WarehouseEntry.Quantity);
    end;
    /// <summary>
    /// Spreads an item's registered quantity across its pick lines of one
    /// action type, first line first, capped per line at Qty. Outstanding;
    /// later lines get 0 (a split line starts with its whole quantity).
    /// </summary>
    local procedure DistributeQty(var PickHeader: Record "Warehouse Activity Header"; ItemNo: Code[20]; SourceLineNo: Integer; ActionType: Enum "Warehouse Action Type"; Qty: Decimal)
    var
        WhseActivityLine: Record "Warehouse Activity Line";
        Remaining: Decimal;
        Handle: Decimal;
        Outstanding: Decimal;
    begin
        Remaining:=Qty;
        FilterItemLines(WhseActivityLine, PickHeader, ItemNo, SourceLineNo);
        WhseActivityLine.SetRange("Action Type", ActionType);
        if WhseActivityLine.FindSet(true)then repeat Handle:=WhseActivityLine."Qty. Outstanding";
                Outstanding += WhseActivityLine."Qty. Outstanding";
                if Handle > Remaining then Handle:=Remaining;
                if WhseActivityLine."Qty. to Handle" <> Handle then begin
                    WhseActivityLine.Validate("Qty. to Handle", Handle);
                    WhseActivityLine.Modify(true);
                end;
                Remaining-=Handle;
            until WhseActivityLine.Next() = 0;
        // Line-keyed (26.1.0.56): never register less than was counted
        // without saying so. The item-keyed payload keeps its old capping.
        if (SourceLineNo <> 0) and (Remaining > 0) then
            Error(LineQtyOverOutstandingErr, SourceLineNo, ItemNo, Outstanding, PickHeader."No.", Qty);
    end;
    local procedure RegisterPickDoc(var PickHeader: Record "Warehouse Activity Header"; var RegisteredQty: Decimal; var RegisteredLines: Integer)
    var
        WhseActivityLine: Record "Warehouse Activity Line";
        PlaceLine: Record "Warehouse Activity Line";
        WhseActivityRegister: Codeunit "Whse.-Activity-Register";
    begin
        WhseActivityLine.SetRange("Activity Type", PickHeader.Type);
        WhseActivityLine.SetRange("No.", PickHeader."No.");
        WhseActivityLine.SetFilter("Qty. to Handle", '>0');
        if not WhseActivityLine.FindFirst()then Error(NothingToRegisterErr, PickHeader."No.");
        PlaceLine.CopyFilters(WhseActivityLine);
        PlaceLine.SetRange("Action Type", PlaceLine."Action Type"::Place);
        PlaceLine.CalcSums("Qty. to Handle");
        RegisteredQty := PlaceLine."Qty. to Handle";
        RegisteredLines := PlaceLine.Count();
        CheckVariants(WhseActivityLine);
        WhseActivityRegister.ShowHideDialog(true);
        // BC commits early (CheckLines, after the Registering No.); without
        // this a later refusal would keep our lots, Qty. to Handle and packages.
        WhseActivityRegister.SetSuppressCommit(true);
        WhseActivityRegister.Run(WhseActivityLine);
    end;
    /// <summary>
    /// Same test BC's Whse. Jnl.-Register Line runs at register
    /// (Item.IsVariantMandatory), made earlier so the message names the item
    /// and the fix instead of a blank Warehouse Journal Line.
    /// </summary>
    local procedure CheckVariants(var WhseActivityLine: Record "Warehouse Activity Line")
    var
        Item: Record Item;
    begin
        WhseActivityLine.SetRange("Variant Code", '');
        if WhseActivityLine.FindSet()then repeat if Item.Get(WhseActivityLine."Item No.")then if Item.IsVariantMandatory()then Error(VariantRequiredErr, Item."No.", Item.Description);
            until WhseActivityLine.Next() = 0;
        WhseActivityLine.SetRange("Variant Code");
        WhseActivityLine.FindFirst();
    end;
    /// <summary>
    /// AL-CR-02 (26.1.0.56): the shipping packages of one Warehouse Shipment
    /// line — "packages" [{"packageNo","quantity"}] totalling the registered
    /// Qty, or a single "packageNo". Partial registrations add to the line's
    /// packages. A line in one package is always allowed; a line split across
    /// packages must follow CheckLinePackageRule (one package per full case,
    /// at most one remainder). Several lines can share a package; a package
    /// belongs to one shipment. Runs inside Register Pick, so a refusal rolls
    /// everything back.
    /// </summary>
    [InherentPermissions(PermissionObjectType::TableData, Database::"MJS Shipment Line Package", 'RIMD')]
    local procedure SetLinePackages(WhseShipmentNo: Code[20]; SourceLineNo: Integer; ItemNo: Code[20]; ItemObject: JsonObject; Qty: Decimal)
    var
        LinePackage: Record "MJS Shipment Line Package";
        WhseShptLine: Record "Warehouse Shipment Line";
        Packages: JsonArray;
        PackageToken: JsonToken;
        PackageObject: JsonObject;
        ValueToken: JsonToken;
        PackageNos: List of[Code[50]];
        PackageQtys: List of[Decimal];
        PackageNo: Code[50];
        PackageQty: Decimal;
        Total: Decimal;
        QtyPerUoM: Decimal;
        i: Integer;
    begin
        if Qty <= 0 then exit;
        if ItemObject.Get('packages', ValueToken) then if ValueToken.IsArray() then Packages := ValueToken.AsArray();
        foreach PackageToken in Packages do begin
            if not PackageToken.IsObject() then Error(InvalidJsonErr);
            PackageObject := PackageToken.AsObject();
            PackageNo := CopyStr(GetJsonText(PackageObject, 'packageNo'), 1, MaxStrLen(PackageNo));
            if (PackageNo = '') or not PackageObject.Get('quantity', ValueToken) then Error(InvalidJsonErr);
            PackageQty := ValueToken.AsValue().AsDecimal();
            if PackageQty <= 0 then Error(InvalidJsonErr);
            if PackageNos.Contains(PackageNo) then Error(DuplicatePackageErr, PackageNo, ItemNo);
            PackageNos.Add(PackageNo);
            PackageQtys.Add(PackageQty);
            Total += PackageQty;
        end;
        if PackageNos.Count() = 0 then begin
            PackageNo := CopyStr(GetJsonText(ItemObject, 'packageNo'), 1, MaxStrLen(PackageNo));
            if PackageNo = '' then exit;
            PackageNos.Add(PackageNo);
            PackageQtys.Add(Qty);
            Total := Qty;
        end;
        if Round(Total, 0.00001) <> Round(Qty, 0.00001) then Error(LinePackageTotalErr, SourceLineNo, ItemNo, Total, Qty);
        WhseShptLine.Get(WhseShipmentNo, SourceLineNo);
        QtyPerUoM := WhseShptLine."Qty. per Unit of Measure";
        if QtyPerUoM = 0 then QtyPerUoM := 1;
        MigrateLegacyPackages(WhseShptLine);
        for i := 1 to PackageNos.Count() do begin
            PackageNo := PackageNos.Get(i);
            CheckPackageFree(WhseShipmentNo, PackageNo);
            if LinePackage.Get(WhseShipmentNo, SourceLineNo, PackageNo) then begin
                LinePackage.Quantity += PackageQtys.Get(i);
                LinePackage."Quantity (Base)" := Round(LinePackage.Quantity * QtyPerUoM, 0.00001);
                LinePackage.Modify();
            end else begin
                LinePackage.Init();
                LinePackage."Whse. Shipment No." := WhseShipmentNo;
                LinePackage."Whse. Shipment Line No." := SourceLineNo;
                LinePackage."Package No." := PackageNo;
                LinePackage."Item No." := WhseShptLine."Item No.";
                LinePackage."Variant Code" := WhseShptLine."Variant Code";
                LinePackage."Unit of Measure Code" := WhseShptLine."Unit of Measure Code";
                LinePackage.Quantity := PackageQtys.Get(i);
                LinePackage."Quantity (Base)" := Round(LinePackage.Quantity * QtyPerUoM, 0.00001);
                LinePackage.Insert();
            end;
        end;
        LinePackage.Reset();
        LinePackage.SetRange("Whse. Shipment No.", WhseShipmentNo);
        LinePackage.SetRange("Whse. Shipment Line No.", SourceLineNo);
        LinePackage.CalcSums(Quantity);
        if LinePackage.Quantity > WhseShptLine.Quantity then Error(LinePackagesOverLineErr, SourceLineNo, ItemNo, LinePackage.Quantity, WhseShptLine.Quantity);
        CheckLinePackageRule(WhseShptLine);
        // The line's own field (shown on the BC pages and the posted line)
        // names the package only while the whole line is in one box.
        PackageNo := '';
        if LinePackage.Count() = 1 then if LinePackage.FindFirst() then PackageNo := LinePackage."Package No.";
        WhseShptLine.Get(WhseShipmentNo, SourceLineNo);
        if WhseShptLine."MJS Package No." <> PackageNo then begin
            WhseShptLine."MJS Package No." := PackageNo;
            WhseShptLine.Modify();
        end;
    end;
    /// <summary>
    /// Bulk full-case rule (AL-CR-02, configured since 26.1.0.57 / V56-R5). A
    /// line in one package is free. A line split across packages: every package
    /// holds exactly one full case of the item; at least one package is a full
    /// case; one remainder package below a full case only when the case unit
    /// has "MJS Case Remainder Allowed". The full case is the Item Unit of
    /// Measure marked "MJS Shipping Case" — no request field can change it, and
    /// an item without one cannot be split. Marks each row "Full Case".
    /// </summary>
    [InherentPermissions(PermissionObjectType::TableData, Database::"MJS Shipment Line Package", 'RM')]
    local procedure CheckLinePackageRule(WhseShptLine: Record "Warehouse Shipment Line")
    var
        LinePackage: Record "MJS Shipment Line Package";
        Item: Record Item;
        CaseUoM: Code[10];
        CaseQtyBase: Decimal;
        QtyPerUoM: Decimal;
        PackageBase: Decimal;
        FullCases: Integer;
        Remainders: Integer;
        RemainderAllowed: Boolean;
    begin
        LinePackage.SetRange("Whse. Shipment No.", WhseShptLine."No.");
        LinePackage.SetRange("Whse. Shipment Line No.", WhseShptLine."Line No.");
        if LinePackage.Count() <= 1 then begin
            LinePackage.ModifyAll("Full Case", false);
            exit;
        end;
        QtyPerUoM := WhseShptLine."Qty. per Unit of Measure";
        if QtyPerUoM = 0 then QtyPerUoM := 1;
        // The line's own UOM is one of the item's, so the largest is never
        // smaller than it; an item with only its base unit has no case.
        if not FullCaseUoM(WhseShptLine."Item No.", CaseUoM, CaseQtyBase, RemainderAllowed) then
            Error(NoCaseUomErr, WhseShptLine."Item No.", WhseShptLine."Unit of Measure Code", WhseShptLine."Line No.");
        Item.Get(WhseShptLine."Item No.");
        LinePackage.FindSet(true);
        repeat
            PackageBase := Round(LinePackage.Quantity * QtyPerUoM, 0.00001);
            if PackageBase = CaseQtyBase then begin
                FullCases += 1;
                LinePackage."Full Case" := true;
            end else begin
                if PackageBase > CaseQtyBase then
                    Error(PackageOverCaseErr, LinePackage."Package No.", PackageBase, Item."Base Unit of Measure", WhseShptLine."Item No.", CaseQtyBase);
                Remainders += 1;
                LinePackage."Full Case" := false;
            end;
            LinePackage.Modify();
        until LinePackage.Next() = 0;
        if (Remainders > 0) and not RemainderAllowed then Error(NoRemainderErr, WhseShptLine."Line No.", WhseShptLine."Item No.", CaseQtyBase, Item."Base Unit of Measure");
        if Remainders > 1 then Error(OneRemainderErr, WhseShptLine."Line No.", WhseShptLine."Item No.", CaseQtyBase, Item."Base Unit of Measure");
        if FullCases = 0 then Error(SplitNeedsFullCaseErr, WhseShptLine."Line No.", WhseShptLine."Item No.", CaseQtyBase, Item."Base Unit of Measure");
    end;
    /// <summary>
    /// The item's full shipping case (26.1.0.57, V56-R5): the one Item Unit of
    /// Measure marked "MJS Shipping Case", with its Qty. per Unit of Measure in
    /// base units and its remainder policy. False when the item has none, or
    /// (data written outside the field's validation) more than one, or one
    /// that is not larger than the base unit: the case is then unknown and a
    /// line cannot be split. The largest unit is no longer assumed.
    /// </summary>
    procedure FullCaseUoM(ItemNo: Code[20]; var CaseUoM: Code[10]; var CaseQtyBase: Decimal; var RemainderAllowed: Boolean): Boolean
    var
        ItemUoM: Record "Item Unit of Measure";
    begin
        CaseUoM := '';
        CaseQtyBase := 1;
        RemainderAllowed := false;
        ItemUoM.SetRange("Item No.", ItemNo);
        ItemUoM.SetRange("MJS Shipping Case", true);
        if ItemUoM.Count() <> 1 then
            exit(false);
        ItemUoM.FindFirst();
        if ItemUoM."Qty. per Unit of Measure" <= 1 then
            exit(false);
        CaseUoM := ItemUoM.Code;
        CaseQtyBase := ItemUoM."Qty. per Unit of Measure";
        RemainderAllowed := ItemUoM."MJS Case Remainder Allowed";
        exit(true);
    end;
    /// <summary>
    /// Moves the item's packages registered before 26.1.0.56 (MJS Shipment
    /// Package, by item) onto its shipment line, so a pick registered partly
    /// before the update continues line by line. Refused when the item is on
    /// several lines: the old rows cannot say which line they belong to.
    /// </summary>
    [InherentPermissions(PermissionObjectType::TableData, Database::"MJS Shipment Package", 'RD')]
    [InherentPermissions(PermissionObjectType::TableData, Database::"MJS Shipment Line Package", 'RIM')]
    local procedure MigrateLegacyPackages(WhseShptLine: Record "Warehouse Shipment Line")
    var
        ShipmentPackage: Record "MJS Shipment Package";
        LinePackage: Record "MJS Shipment Line Package";
        OtherLine: Record "Warehouse Shipment Line";
        QtyPerUoM: Decimal;
    begin
        ShipmentPackage.SetRange("Whse. Shipment No.", WhseShptLine."No.");
        ShipmentPackage.SetRange("Item No.", WhseShptLine."Item No.");
        if ShipmentPackage.IsEmpty() then exit;
        OtherLine.SetRange("No.", WhseShptLine."No.");
        OtherLine.SetRange("Item No.", WhseShptLine."Item No.");
        OtherLine.SetFilter("Line No.", '<>%1', WhseShptLine."Line No.");
        if not OtherLine.IsEmpty() then Error(LegacyPackagesErr, WhseShptLine."Item No.", WhseShptLine."No.");
        QtyPerUoM := WhseShptLine."Qty. per Unit of Measure";
        if QtyPerUoM = 0 then QtyPerUoM := 1;
        ShipmentPackage.FindSet();
        repeat
            if LinePackage.Get(WhseShptLine."No.", WhseShptLine."Line No.", ShipmentPackage."Package No.") then begin
                LinePackage.Quantity += ShipmentPackage.Quantity;
                LinePackage."Quantity (Base)" := Round(LinePackage.Quantity * QtyPerUoM, 0.00001);
                LinePackage.Modify();
            end else begin
                LinePackage.Init();
                LinePackage."Whse. Shipment No." := WhseShptLine."No.";
                LinePackage."Whse. Shipment Line No." := WhseShptLine."Line No.";
                LinePackage."Package No." := ShipmentPackage."Package No.";
                LinePackage."Item No." := WhseShptLine."Item No.";
                LinePackage."Variant Code" := WhseShptLine."Variant Code";
                LinePackage."Unit of Measure Code" := WhseShptLine."Unit of Measure Code";
                LinePackage.Quantity := ShipmentPackage.Quantity;
                LinePackage."Quantity (Base)" := Round(LinePackage.Quantity * QtyPerUoM, 0.00001);
                LinePackage.Insert();
            end;
        until ShipmentPackage.Next() = 0;
        ShipmentPackage.DeleteAll();
    end;
    /// <summary>
    /// The shipping packages of one shipment line as JSON
    /// [{"packageNo","quantity","fullCase"}] in the line's unit of measure.
    /// Lines registered before 26.1.0.56 fall back to the item's packages
    /// (PackagesJson), as the API returned them before.
    /// </summary>
    [InherentPermissions(PermissionObjectType::TableData, Database::"MJS Shipment Line Package", 'R')]
    procedure LinePackagesJson(WhseShipmentNo: Code[20]; LineNo: Integer; ItemNo: Code[20]): Text
    var
        LinePackage: Record "MJS Shipment Line Package";
        Packages: JsonArray;
        PackageObject: JsonObject;
        Result: Text;
    begin
        LinePackage.SetRange("Whse. Shipment No.", WhseShipmentNo);
        LinePackage.SetRange("Whse. Shipment Line No.", LineNo);
        if not LinePackage.FindSet() then
            exit(PackagesJson(WhseShipmentNo, ItemNo));
        repeat
            Clear(PackageObject);
            PackageObject.Add('packageNo', LinePackage."Package No.");
            PackageObject.Add('quantity', LinePackage.Quantity);
            PackageObject.Add('fullCase', LinePackage."Full Case");
            Packages.Add(PackageObject);
        until LinePackage.Next() = 0;
        Packages.WriteTo(Result);
        exit(Result);
    end;
    /// <summary>
    /// For the BC pages: "P1" for one box, "P1 (1), P2 (1)" when split, for
    /// one shipment line. Falls back to the item's packages (before 26.1.0.56)
    /// and then to LinePackageNo.
    /// </summary>
    [InherentPermissions(PermissionObjectType::TableData, Database::"MJS Shipment Line Package", 'R')]
    procedure LinePackagesText(WhseShipmentNo: Code[20]; LineNo: Integer; ItemNo: Code[20]; LinePackageNo: Code[50]): Text
    var
        LinePackage: Record "MJS Shipment Line Package";
        Result: Text;
    begin
        LinePackage.SetRange("Whse. Shipment No.", WhseShipmentNo);
        LinePackage.SetRange("Whse. Shipment Line No.", LineNo);
        if LinePackage.IsEmpty() then
            exit(PackagesText(WhseShipmentNo, ItemNo, LinePackageNo));
        if LinePackage.Count() = 1 then begin
            LinePackage.FindFirst();
            exit(LinePackage."Package No.");
        end;
        LinePackage.FindSet();
        repeat
            if Result <> '' then Result += ', ';
            Result += StrSubstNo('%1 (%2)', LinePackage."Package No.", Format(LinePackage.Quantity));
        until LinePackage.Next() = 0;
        exit(Result);
    end;
    /// <summary>
    /// Posted readback: the packages of the shipment line a posted line came
    /// from; else the item's packages before 26.1.0.56; else the posted line's
    /// own package field.
    /// </summary>
    [InherentPermissions(PermissionObjectType::TableData, Database::"MJS Shipment Package", 'R')]
    procedure PostedLinePackagesJson(PostedLine: Record "Posted Whse. Shipment Line"): Text
    var
        ShipmentPackage: Record "MJS Shipment Package";
        Packages: JsonArray;
        PackageObject: JsonObject;
        Result: Text;
    begin
        if PostedLine."Whse. Shipment No." <> '' then begin
            if PostedLine."Whse Shipment Line No." <> 0 then
                if HasLinePackages(PostedLine."Whse. Shipment No.", PostedLine."Whse Shipment Line No.") then
                    exit(LinePackagesJson(PostedLine."Whse. Shipment No.", PostedLine."Whse Shipment Line No.", PostedLine."Item No."));
            ShipmentPackage.SetRange("Whse. Shipment No.", PostedLine."Whse. Shipment No.");
            ShipmentPackage.SetRange("Item No.", PostedLine."Item No.");
            if not ShipmentPackage.IsEmpty() then
                exit(PackagesJson(PostedLine."Whse. Shipment No.", PostedLine."Item No."));
        end;
        if PostedLine."MJS Package No." <> '' then begin
            PackageObject.Add('packageNo', PostedLine."MJS Package No.");
            PackageObject.Add('quantity', PostedLine.Quantity);
            PackageObject.Add('fullCase', false);
            Packages.Add(PackageObject);
        end;
        Packages.WriteTo(Result);
        exit(Result);
    end;
    [InherentPermissions(PermissionObjectType::TableData, Database::"MJS Shipment Line Package", 'R')]
    local procedure HasLinePackages(WhseShipmentNo: Code[20]; LineNo: Integer): Boolean
    var
        LinePackage: Record "MJS Shipment Line Package";
    begin
        LinePackage.SetRange("Whse. Shipment No.", WhseShipmentNo);
        LinePackage.SetRange("Whse. Shipment Line No.", LineNo);
        exit(not LinePackage.IsEmpty());
    end;
    procedure PickExists(WhseShipmentNo: Code[20]): Boolean var
        WhseActivityLine: Record "Warehouse Activity Line";
    begin
        WhseActivityLine.SetRange("Activity Type", WhseActivityLine."Activity Type"::Pick);
        WhseActivityLine.SetRange("Whse. Document Type", WhseActivityLine."Whse. Document Type"::Shipment);
        WhseActivityLine.SetRange("Whse. Document No.", WhseShipmentNo);
        exit(not WhseActivityLine.IsEmpty());
    end;
    /// <summary>
    /// Maps the sorting-method captions the web app sends (and BC's own
    /// captions) onto the enum. Unknown values fall back to None, matching the
    /// Create Pick dialog's default.
    /// </summary>
    procedure SortingMethodFromText(Value: Text): Enum "Whse. Activity Sorting Method" begin
        case UpperCase(Value)of 'ITEM': exit("Whse. Activity Sorting Method"::Item);
        'DOCUMENT': exit("Whse. Activity Sorting Method"::Document);
        'SHELF OR BIN', 'SHELF/BIN NO.', 'SHELF OR BIN NO.': exit("Whse. Activity Sorting Method"::"Shelf or Bin");
        'DUE DATE': exit("Whse. Activity Sorting Method"::"Due Date");
        'SHIP-TO', 'DESTINATION': exit("Whse. Activity Sorting Method"::"Ship-To");
        'BIN RANKING': exit("Whse. Activity Sorting Method"::"Bin Ranking");
        'ACTION TYPE': exit("Whse. Activity Sorting Method"::"Action Type");
        else
            exit("Whse. Activity Sorting Method"::None);
        end;
    end;
}

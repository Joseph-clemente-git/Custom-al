page 70107 "MJS Posted Whse. Rcpt Line API"
{
    // 26.1.0.59: the lines of BC's posted warehouse receipts, for the web app's receipt history (Inbound Checker
    // History, Inbound board, Posted RR). vendorNo/vendorName come from the posted purchase receipt (Posted Source No.)
    // when the line came from a Purchase Order. postedAt is when BC posted the line (SystemCreatedAt). Read-only.
    PageType = API;
    APIPublisher = 'majesty';
    APIGroup = 'wms';
    APIVersion = 'v1.0';
    EntityCaption = 'Posted Whse. Receipt Line';
    EntitySetCaption = 'Posted Whse. Receipt Lines';
    EntityName = 'postedWarehouseReceiptLine';
    EntitySetName = 'postedWarehouseReceiptLines';
    SourceTable = "Posted Whse. Receipt Line";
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
                field(postedReceiptNo; Rec."No.")
                {
                    Caption = 'Posted Receipt No.';
                }
                field(lineNo; Rec."Line No.")
                {
                    Caption = 'Line No.';
                }
                field(whseReceiptNo; Rec."Whse. Receipt No.")
                {
                    Caption = 'Whse. Receipt No.';
                }
                field(sourceDocument; Rec."Source Document")
                {
                    Caption = 'Source Document';
                }
                field(sourceNo; Rec."Source No.")
                {
                    Caption = 'Source No.';
                }
                field(sourceLineNo; Rec."Source Line No.")
                {
                    Caption = 'Source Line No.';
                }
                field(postedSourceDocument; Rec."Posted Source Document")
                {
                    Caption = 'Posted Source Document';
                }
                field(postedSourceNo; Rec."Posted Source No.")
                {
                    Caption = 'Posted Source No.';
                }
                field(locationCode; Rec."Location Code")
                {
                    Caption = 'Location Code';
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
                field(qtyPutAway; Rec."Qty. Put Away")
                {
                    Caption = 'Qty. Put Away';
                }
                field(lotNo; Rec."Lot No.")
                {
                    Caption = 'Lot No.';
                }
                field(expirationDate; Rec."Expiration Date")
                {
                    Caption = 'Expiration Date';
                }
                field(postingDate; Rec."Posting Date")
                {
                    Caption = 'Posting Date';
                }
                field(vendorShipmentNo; Rec."Vendor Shipment No.")
                {
                    Caption = 'Vendor Shipment No.';
                }
                field(status; Rec.Status)
                {
                    Caption = 'Status';
                }
                field(postedAt; Rec.SystemCreatedAt)
                {
                    Caption = 'Posted At';
                }
                field(vendorNo; VendorNo)
                {
                    Caption = 'Vendor No.';
                }
                field(vendorName; VendorName)
                {
                    Caption = 'Vendor Name';
                }
            }
        }
    }

    var
        VendorNo: Code[20];
        VendorName: Text[100];

    trigger OnAfterGetRecord()
    var
        PurchRcptHeader: Record "Purch. Rcpt. Header";
    begin
        VendorNo := '';
        VendorName := '';
        if Rec."Posted Source No." = '' then
            exit;
        if Rec."Posted Source Document" <> Rec."Posted Source Document"::"Posted Receipt" then
            exit;
        if PurchRcptHeader.Get(Rec."Posted Source No.") then begin
            VendorNo := PurchRcptHeader."Buy-from Vendor No.";
            VendorName := PurchRcptHeader."Buy-from Vendor Name";
        end;
    end;
}

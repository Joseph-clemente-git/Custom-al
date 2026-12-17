query 70112 "MJS Sales Summary API"
{
    // Backs majesty-pharma-web's sales dashboards and reports (gap A7,
    // fetchBcSalesSummary in lib/server/bc.ts): posted item sales summed per
    // customer + item + salesperson + posting month, so the app reads one
    // compact table instead of every posted invoice and its lines.
    //
    // Source is the Value Entry of item sales (Item Ledger Entry Type = Sale,
    // Source Type = Customer): posted sales invoices add, posted sales credit
    // memos subtract (BC already signs them), amounts are net of line and
    // invoice discounts and exclude VAT, and item charges are included on the
    // item they were assigned to. Cost adjustments only move costAmount.
    // invoicedQuantity is in the item's base unit and negative for a sale
    // (BC's sign); the web app flips it.
    //
    // Principal (item default dimension PRINCIPAL), customer class (customer
    // default dimension CUSTOMER CATEGORY) and territory (SALESPEOPLE AREA) are
    // joined in the web app from the standard defaultDimensions API.
    //
    // Filter by year (and month) with $filter, e.g. postingYear ge 2025.
    Caption = 'Sales Summary API';
    QueryType = API;
    APIPublisher = 'majesty';
    APIGroup = 'wms';
    APIVersion = 'v1.0';
    EntityName = 'salesSummary';
    EntitySetName = 'salesSummary';
    DataAccessIntent = ReadOnly;

    elements
    {
        dataitem(ValueEntry;
            "Value Entry")
        {
            DataItemTableFilter = "Item Ledger Entry Type" = const(Sale),
                "Source Type" = const(Customer);

            column(customerNo;
                "Source No.")
            {
            }
            column(itemNo;
                "Item No.")
            {
            }
            column(salespersonCode;
                "Salespers./Purch. Code")
            {
            }
            column(postingYear;
                "Posting Date")
            {
                Method = Year;
            }
            column(postingMonth;
                "Posting Date")
            {
                Method = Month;
            }
            column(salesAmount;
                "Sales Amount (Actual)")
            {
                Method = Sum;
            }
            column(costAmount;
                "Cost Amount (Actual)")
            {
                Method = Sum;
            }
            column(invoicedQuantity;
                "Invoiced Quantity")
            {
                Method = Sum;
            }
        }
    }
}

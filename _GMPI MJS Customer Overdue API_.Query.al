query 70113 "MJS Customer Overdue API"
{
    // Backs majesty-pharma-web's "oldest overdue" on New Sales Order (gap A2,
    // fetchBcCustomerOverdue in lib/server/bc.ts): open invoices counted per
    // customer and Due Date. The web app reads the rows with
    // $filter=dueDate lt <today> and keeps the earliest date per customer (AL
    // has no Min on a Date column). The overdue amount comes from the standard
    // customerFinancialDetail; "oldest N days" shows only when it is above 0.
    //
    // Open = true means the invoice still has a remaining amount; a partly paid
    // invoice stays open until it is fully applied.
    Caption = 'Customer Overdue API';
    QueryType = API;
    APIPublisher = 'majesty';
    APIGroup = 'wms';
    APIVersion = 'v1.0';
    EntityName = 'customerOverdue';
    EntitySetName = 'customerOverdue';
    DataAccessIntent = ReadOnly;

    elements
    {
        dataitem(CustLedgerEntry;
            "Cust. Ledger Entry")
        {
            DataItemTableFilter = Open = const(true),
                "Document Type" = const(Invoice);

            column(customerNo;
                "Customer No.")
            {
            }
            column(dueDate;
                "Due Date")
            {
            }
            column(openInvoices)
            {
                Method = Count;
            }
        }
    }
}

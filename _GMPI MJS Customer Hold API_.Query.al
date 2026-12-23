query 70114 "MJS Customer Hold API"
{
    // 26.1.0.66. Backs majesty-pharma-web's "On hold" reason and "New account"
    // tag (fetchBcCustomerHolds in lib/server/bc.ts), read once per customer
    // sync: the hold fields of table extension 70102 and the day the customer
    // card was created. The standard customers API returns neither.
    Caption = 'Customer Hold API';
    QueryType = API;
    APIPublisher = 'majesty';
    APIGroup = 'wms';
    APIVersion = 'v1.0';
    EntityName = 'customerHold';
    EntitySetName = 'customerHolds';
    DataAccessIntent = ReadOnly;

    elements
    {
        dataitem(Customer;
            Customer)
        {
            column(customerNo;
                "No.")
            {
            }
            column(holdReason;
                "MJS Hold Reason")
            {
            }
            column(holdBy;
                "MJS Hold By")
            {
            }
            column(holdSince;
                "MJS Hold Since")
            {
            }
            column(createdAt;
                SystemCreatedAt)
            {
            }
        }
    }
}

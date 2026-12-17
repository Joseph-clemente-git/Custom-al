query 70111 "MJS Whse. Bin Lot API"
{
    // AL-CR-07 (26.1.0.56): warehouse stock in EVERY bin and zone — receiving,
    // staging, put-away/pick, bulk, quarantine — per item / variant / bin /
    // unit of measure / lot with the lot's expiration date, summed from
    // Warehouse Entry (Bin Content carries no lot or expiry). For the SIC item
    // and bin lookup, counts and expiry/BO views. Rows that net to zero are
    // left out. "MJS Item Lot Expiry API" (itemLotExpiries) is unchanged and
    // still counts PUTPICK only, so sales stock keeps its meaning.
    Caption = 'Warehouse Bin Lot API';
    QueryType = API;
    APIPublisher = 'majesty';
    APIGroup = 'wms';
    APIVersion = 'v1.0';
    EntityName = 'warehouseBinLot';
    EntitySetName = 'warehouseBinLots';

    elements
    {
        dataitem(WarehouseEntry; "Warehouse Entry")
        {
            column(locationCode; "Location Code")
            {
            }
            column(zoneCode; "Zone Code")
            {
            }
            column(binCode; "Bin Code")
            {
            }
            column(binTypeCode; "Bin Type Code")
            {
            }
            column(itemNo; "Item No.")
            {
            }
            column(variantCode; "Variant Code")
            {
            }
            column(unitOfMeasureCode; "Unit of Measure Code")
            {
            }
            column(lotNo; "Lot No.")
            {
            }
            column(expirationDate; "Expiration Date")
            {
            }
            column(quantity; Quantity)
            {
                Method = Sum;
            }
            column(quantityBase; "Qty. (Base)")
            {
                Method = Sum;
                ColumnFilter = quantityBase = filter(<> 0);
            }
        }
    }
}

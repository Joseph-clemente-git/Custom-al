pageextension 70146 "MJS Item UOM Sales App" extends "Item Units of Measure"
{
    // The Sales App flag users maintain is GMPI's own "Allow in Sales
    // Application" column on this page; the obsolete "MJS Sales App
    // Applicable" is not shown. 26.1.0.57 (V56-R5): Warehouse marks the
    // shipping case and whether one remainder package is allowed here.
    layout
    {
        addlast(Control1)
        {
            field("MJS Shipping Case"; Rec."MJS Shipping Case")
            {
                ApplicationArea = All;
            }
            field("MJS Case Remainder Allowed"; Rec."MJS Case Remainder Allowed")
            {
                ApplicationArea = All;
            }
        }
    }
}

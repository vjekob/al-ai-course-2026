namespace Vjeko.Demos.Library;

page 50111 "Publisher List"
{
    PageType = List;
    SourceTable = Publisher;
    Caption = 'Publishers';
    UsageCategory = Lists;
    ApplicationArea = All;
    CardPageId = "Publisher Card";
    Editable = false;

    layout
    {
        area(content)
        {
            repeater(Publishers)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field("Country Code"; Rec."Country Code") { ApplicationArea = All; }
                field("Vendor No."; Rec."Vendor No.") { ApplicationArea = All; }
            }
        }
    }
}

namespace Vjeko.Demos.Library;

page 50113 "Author List"
{
    PageType = List;
    SourceTable = Author;
    Caption = 'Authors';
    UsageCategory = Lists;
    ApplicationArea = All;
    CardPageId = "Author Card";
    Editable = false;

    layout
    {
        area(content)
        {
            repeater(Authors)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field("Birth Year"; Rec."Birth Year") { ApplicationArea = All; }
                field(Nationality; Rec.Nationality) { ApplicationArea = All; }
            }
        }
    }
}

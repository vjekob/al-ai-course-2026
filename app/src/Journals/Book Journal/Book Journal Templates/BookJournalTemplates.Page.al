namespace Vjeko.Demos.Library;

page 50143 "Book Journal Templates"
{
    PageType = List;
    SourceTable = "Book Journal Template";
    Caption = 'Book Journal Templates';
    UsageCategory = Administration;
    ApplicationArea = All;

    layout
    {
        area(content)
        {
            repeater(Templates)
            {
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Description; Rec.Description) { ApplicationArea = All; }
                field("Source Code"; Rec."Source Code") { ApplicationArea = All; }
                field("Reason Code"; Rec."Reason Code") { ApplicationArea = All; }
            }
        }
    }
}

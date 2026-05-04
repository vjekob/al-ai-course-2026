namespace Vjeko.Demos.Library;

page 50139 "Loan Subform"
{
    PageType = ListPart;
    SourceTable = "Loan Line";
    Caption = 'Lines';
    ApplicationArea = All;
    AutoSplitKey = true;
    DelayedInsert = true;

    layout
    {
        area(content)
        {
            repeater(Lines)
            {
                field(Type; Rec.Type) { ApplicationArea = All; }
                field("Book No."; Rec."Book No.") { ApplicationArea = All; }
                field(Description; Rec.Description) { ApplicationArea = All; }
                field(Quantity; Rec.Quantity) { ApplicationArea = All; }
                field("Due Date"; Rec."Due Date") { ApplicationArea = All; }
                field("Applies-to Entry"; Rec."Applies-to Entry") { ApplicationArea = All; }
            }
        }
    }
}

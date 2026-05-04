namespace Vjeko.Demos.Library;

page 50144 "Book Journal Batches"
{
    PageType = List;
    SourceTable = "Book Journal Batch";
    Caption = 'Book Journal Batches';
    UsageCategory = Administration;
    ApplicationArea = All;

    layout
    {
        area(content)
        {
            repeater(Batches)
            {
                field("Journal Template Name"; Rec."Journal Template Name") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Description; Rec.Description) { ApplicationArea = All; }
                field("No. Series"; Rec."No. Series") { ApplicationArea = All; }
                field("Reason Code"; Rec."Reason Code") { ApplicationArea = All; }
            }
        }
    }
}

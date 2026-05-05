namespace Vjeko.Demos.Library;

page 50147 "Book Registers"
{
    PageType = List;
    SourceTable = "Book Register";
    Caption = 'Book Registers';
    UsageCategory = History;
    ApplicationArea = All;
    Editable = false;
    SourceTableView = sorting("No.") order(descending);

    layout
    {
        area(content)
        {
            repeater(Registers)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field("Creation Date"; Rec."Creation Date") { ApplicationArea = All; }
                field("From Entry No."; Rec."From Entry No.") { ApplicationArea = All; }
                field("To Entry No."; Rec."To Entry No.") { ApplicationArea = All; }
                field("Source Code"; Rec."Source Code") { ApplicationArea = All; }
                field("Journal Batch Name"; Rec."Journal Batch Name") { ApplicationArea = All; }
                field("Reason Code"; Rec."Reason Code") { ApplicationArea = All; }
                field("User ID"; Rec."User ID") { ApplicationArea = All; }
            }
        }
    }
}

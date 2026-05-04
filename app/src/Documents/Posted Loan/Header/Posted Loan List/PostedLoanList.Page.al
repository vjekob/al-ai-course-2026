namespace Vjeko.Demos.Library;

page 50140 "Posted Loan List"
{
    PageType = List;
    SourceTable = "Posted Loan Header";
    Caption = 'Posted Loans';
    UsageCategory = History;
    ApplicationArea = All;
    CardPageId = "Posted Loan Card";
    Editable = false;

    layout
    {
        area(content)
        {
            repeater(PostedLoans)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field("Member No."; Rec."Member No.") { ApplicationArea = All; }
                field("Member Name"; Rec."Member Name") { ApplicationArea = All; }
                field("Loan Date"; Rec."Loan Date") { ApplicationArea = All; }
                field("Posting Date"; Rec."Posting Date") { ApplicationArea = All; }
                field("Due Date"; Rec."Due Date") { ApplicationArea = All; }
                field("External Document No."; Rec."External Document No.") { ApplicationArea = All; }
                field("User ID"; Rec."User ID") { ApplicationArea = All; }
            }
        }
    }
}

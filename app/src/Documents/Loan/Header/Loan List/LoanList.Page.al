namespace Vjeko.Demos.Library;

page 50137 "Loan List"
{
    PageType = List;
    SourceTable = "Loan Header";
    Caption = 'Loans';
    UsageCategory = Lists;
    ApplicationArea = All;
    CardPageId = "Loan Card";
    Editable = false;

    layout
    {
        area(content)
        {
            repeater(Loans)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field("Member No."; Rec."Member No.") { ApplicationArea = All; }
                field("Member Name"; Rec."Member Name") { ApplicationArea = All; }
                field("Loan Date"; Rec."Loan Date") { ApplicationArea = All; }
                field("Posting Date"; Rec."Posting Date") { ApplicationArea = All; }
                field("Due Date"; Rec."Due Date") { ApplicationArea = All; }
                field("External Document No."; Rec."External Document No.") { ApplicationArea = All; }
            }
        }
    }
}

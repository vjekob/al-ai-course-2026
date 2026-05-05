namespace Vjeko.Demos.Library;

page 50151 "Library Activities"
{
    PageType = CardPart;
    SourceTable = "Library Cue";
    Caption = 'Activities';
    RefreshOnActivate = true;

    layout
    {
        area(content)
        {
            cuegroup(Loans)
            {
                Caption = 'Loans';

                field("Open Loans"; Rec."Open Loans")
                {
                    ApplicationArea = All;
                    DrillDownPageId = "Loan List";
                }
                field("Books On Loan"; Rec."Books On Loan")
                {
                    ApplicationArea = All;
                    DrillDownPageId = "Book Ledger Entries";
                }
                field("Overdue Loans"; Rec."Overdue Loans")
                {
                    ApplicationArea = All;
                    DrillDownPageId = "Book Ledger Entries";
                    Style = Unfavorable;
                }
            }
            cuegroup(Journals)
            {
                Caption = 'Journals';

                field("Pending Journal Lines"; Rec."Pending Journal Lines")
                {
                    ApplicationArea = All;
                    DrillDownPageId = "Book Journal";
                }
            }
            cuegroup(Members)
            {
                Caption = 'Members';

                field("Active Members"; Rec."Active Members")
                {
                    ApplicationArea = All;
                    DrillDownPageId = "Member List";
                }
                field("Blocked Members"; Rec."Blocked Members")
                {
                    ApplicationArea = All;
                    DrillDownPageId = "Member List";
                    Style = Attention;
                }
            }
            cuegroup(Catalog)
            {
                Caption = 'Catalog';

                field("Books in Catalog"; Rec."Books in Catalog")
                {
                    ApplicationArea = All;
                    DrillDownPageId = "Book List";
                }
                field("Loans Posted (MTD)"; Rec."Loans Posted (MTD)")
                {
                    ApplicationArea = All;
                    DrillDownPageId = "Posted Loan List";
                }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Logic().OnOpenPage(Rec);
    end;

    local procedure Logic(): Interface ILibraryActivities
    var
        Factory: Codeunit Factory;
    begin
        exit(Factory.LibraryActivities());
    end;
}

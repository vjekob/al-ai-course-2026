namespace Vjeko.Demos.Library;

page 50117 "Library Setup Card"
{
    PageType = Card;
    SourceTable = "Library Setup";
    Caption = 'Library Setup';
    UsageCategory = Administration;
    ApplicationArea = All;
    DeleteAllowed = false;
    InsertAllowed = false;

    layout
    {
        area(content)
        {
            group(Loans)
            {
                Caption = 'Loans';

                field("Default Loan Duration (Days)"; Rec."Default Loan Duration (Days)")
                {
                    ApplicationArea = All;
                }
                field("Max Active Loans Per Member"; Rec."Max Active Loans Per Member")
                {
                    ApplicationArea = All;
                }
            }
            group("Number Series")
            {
                Caption = 'Number Series';

                field("Author Nos."; Rec."Author Nos.")
                {
                    ApplicationArea = All;
                }
                field("Book Nos."; Rec."Book Nos.")
                {
                    ApplicationArea = All;
                }
                field("Member Nos."; Rec."Member Nos.")
                {
                    ApplicationArea = All;
                }
                field("Publisher Nos."; Rec."Publisher Nos.")
                {
                    ApplicationArea = All;
                }
                field("Loan Nos."; Rec."Loan Nos.")
                {
                    ApplicationArea = All;
                }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Logic().OnOpenPage(Rec);
    end;

    local procedure Logic(): Interface ILibrarySetupCard
    var
        Factory: Codeunit Factory;
    begin
        exit(Factory.LibrarySetupCard());
    end;
}

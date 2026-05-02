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

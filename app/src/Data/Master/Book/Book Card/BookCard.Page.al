namespace Vjeko.Demos.Library;

page 50110 "Book Card"
{
    PageType = Card;
    SourceTable = Book;
    Caption = 'Book';
    ApplicationArea = All;
    UsageCategory = Administration;

    layout
    {
        area(content)
        {
            group(General)
            {
                Caption = 'General';

                field("No."; Rec."No.")
                {
                    ApplicationArea = All;
                    AssistEdit = true;
                    trigger OnAssistEdit()
                    begin
                        if Rec.AssistEdit(xRec) then
                            CurrPage.Update();
                    end;
                }
                field("No. Series"; Rec."No. Series") { ApplicationArea = All; }
                field(Title; Rec.Title) { ApplicationArea = All; }
                field("Author No."; Rec."Author No.")
                {
                    ApplicationArea = All;
                    Importance = Promoted;
                }
                field("Publisher No."; Rec."Publisher No.") { ApplicationArea = All; }
            }
            group(Classification)
            {
                Caption = 'Classification';

                field("Genre Code"; Rec."Genre Code") { ApplicationArea = All; }
                field("Language Code"; Rec."Language Code") { ApplicationArea = All; }
                field("Publication Year"; Rec."Publication Year") { ApplicationArea = All; }
                field(ISBN; Rec.ISBN) { ApplicationArea = All; }
            }
        }
    }
}

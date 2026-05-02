namespace Vjeko.Demos.Library;

page 50109 "Book List"
{
    PageType = List;
    SourceTable = Book;
    Caption = 'Books';
    UsageCategory = Lists;
    ApplicationArea = All;
    CardPageId = "Book Card";
    Editable = false;

    layout
    {
        area(content)
        {
            repeater(Books)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Title; Rec.Title) { ApplicationArea = All; }
                field("Author No."; Rec."Author No.") { ApplicationArea = All; }
                field("Publisher No."; Rec."Publisher No.") { ApplicationArea = All; }
                field("Genre Code"; Rec."Genre Code") { ApplicationArea = All; }
                field("Language Code"; Rec."Language Code") { ApplicationArea = All; }
                field("Publication Year"; Rec."Publication Year") { ApplicationArea = All; }
                field(ISBN; Rec.ISBN) { ApplicationArea = All; }
                field("Resource No."; Rec."Resource No.") { ApplicationArea = All; }
            }
        }
    }
}

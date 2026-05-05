namespace Vjeko.Demos.Library;

page 50114 "Author Card"
{
    PageType = Card;
    SourceTable = Author;
    Caption = 'Author';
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
                }
                field("No. Series"; Rec."No. Series") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field("Birth Year"; Rec."Birth Year") { ApplicationArea = All; }
                field(Nationality; Rec.Nationality) { ApplicationArea = All; }
            }
        }
    }
}

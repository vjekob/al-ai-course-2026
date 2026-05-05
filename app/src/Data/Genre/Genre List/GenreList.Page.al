namespace Vjeko.Demos.Library;

page 50115 "Genre List"
{
    PageType = List;
    SourceTable = Genre;
    Caption = 'Genres';
    UsageCategory = Lists;
    ApplicationArea = All;

    layout
    {
        area(content)
        {
            repeater(Genres)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Description; Rec.Description) { ApplicationArea = All; }
            }
        }
    }
}

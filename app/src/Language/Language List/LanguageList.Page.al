namespace Vjeko.Demos.Library;

page 50116 "Language List"
{
    PageType = List;
    SourceTable = Language;
    Caption = 'Languages';
    UsageCategory = Lists;
    ApplicationArea = All;

    layout
    {
        area(content)
        {
            repeater(Languages)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Description; Rec.Description) { ApplicationArea = All; }
            }
        }
    }
}

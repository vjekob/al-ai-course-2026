namespace Vjeko.Demos.Library;

page 50112 "Publisher Card"
{
    PageType = Card;
    SourceTable = Publisher;
    Caption = 'Publisher';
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
                field(Name; Rec.Name) { ApplicationArea = All; }
                field("Country Code"; Rec."Country Code") { ApplicationArea = All; }
            }
        }
    }
}

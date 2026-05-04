namespace Vjeko.Demos.Library;

page 50108 "Member Card"
{
    PageType = Card;
    SourceTable = Member;
    Caption = 'Member';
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
                field("Member Since"; Rec."Member Since") { ApplicationArea = All; }
                field(Blocked; Rec.Blocked) { ApplicationArea = All; }
            }
            group(Communication)
            {
                Caption = 'Communication';

                field("E-Mail"; Rec."E-Mail") { ApplicationArea = All; }
                field("Phone No."; Rec."Phone No.") { ApplicationArea = All; }
            }
        }
    }
}

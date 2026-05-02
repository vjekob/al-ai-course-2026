namespace Vjeko.Demos.Library;

page 50107 "Member List"
{
    PageType = List;
    SourceTable = Member;
    Caption = 'Members';
    UsageCategory = Lists;
    ApplicationArea = All;
    CardPageId = "Member Card";
    Editable = false;

    layout
    {
        area(content)
        {
            repeater(Members)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field("E-Mail"; Rec."E-Mail") { ApplicationArea = All; }
                field("Phone No."; Rec."Phone No.") { ApplicationArea = All; }
                field("Member Since"; Rec."Member Since") { ApplicationArea = All; }
                field(Blocked; Rec.Blocked) { ApplicationArea = All; }
                field("Customer No."; Rec."Customer No.") { ApplicationArea = All; }
            }
        }
    }
}

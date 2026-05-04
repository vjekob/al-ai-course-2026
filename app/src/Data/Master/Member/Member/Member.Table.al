namespace Vjeko.Demos.Library;
using Microsoft.Foundation.NoSeries;

table 50100 Member
{
    Caption = 'Member';
    DataClassification = CustomerContent;
    LookupPageId = "Member List";
    DrillDownPageId = "Member List";

    fields
    {
        field(1; "No."; Code[20])
        {
            Caption = 'No.';
            ToolTip = 'Specifies the unique identifier of the member.';
            trigger OnValidate()
            begin
                Logic().OnValidateNo(Rec, xRec);
            end;
        }
        field(2; Name; Text[100])
        {
            Caption = 'Name';
            ToolTip = 'Specifies the name of the member.';
        }
        field(3; "E-Mail"; Text[80])
        {
            Caption = 'E-Mail';
            ToolTip = 'Specifies the e-mail address of the member.';
            ExtendedDatatype = EMail;
        }
        field(4; "Phone No."; Text[30])
        {
            Caption = 'Phone No.';
            ToolTip = 'Specifies the phone number of the member.';
            ExtendedDatatype = PhoneNo;
        }
        field(5; "Member Since"; Date)
        {
            Caption = 'Member Since';
            ToolTip = 'Specifies the date the membership was first created.';
        }
        field(6; Blocked; Boolean)
        {
            Caption = 'Blocked';
            ToolTip = 'Specifies whether the member is blocked from borrowing.';
        }
        field(7; "No. Series"; Code[20])
        {
            Caption = 'No. Series';
            ToolTip = 'Specifies the number series used to assign the No. of this record.';
            TableRelation = "No. Series";
            Editable = false;
        }
    }

    keys
    {
        key(PK; "No.")
        {
            Clustered = true;
        }
    }

    fieldgroups
    {
        fieldgroup(DropDown; "No.", Name, "E-Mail") { }
        fieldgroup(Brick; "No.", Name, "E-Mail", Blocked) { }
    }

    var
        _logic: Interface IMember;
        _logicInitialized: Boolean;

    trigger OnInsert()
    begin
        Logic().OnInsert(Rec);
    end;

    procedure AssistEdit(var xMember: Record Member): Boolean
    begin
        exit(Logic().AssistEdit(Rec, xMember));
    end;

    local procedure Logic(): Interface IMember
    var
        Factory: Codeunit Factory;
    begin
        if not _logicInitialized then begin
            _logic := Factory.Member();
            _logicInitialized := true;
        end;
        exit(_logic);
    end;
}

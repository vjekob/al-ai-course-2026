namespace Vjeko.Demos.Library;

using Microsoft.Sales.Customer;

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
        }
        field(2; "Customer No."; Code[20])
        {
            Caption = 'Customer No.';
            ToolTip = 'Specifies the customer in Business Central that this member is linked to. Filled in by finance to enable billing.';
            TableRelation = Customer."No.";
        }
        field(3; Name; Text[100])
        {
            Caption = 'Name';
            ToolTip = 'Specifies the name of the member.';
        }
        field(4; "E-Mail"; Text[80])
        {
            Caption = 'E-Mail';
            ToolTip = 'Specifies the e-mail address of the member.';
            ExtendedDatatype = EMail;
        }
        field(5; "Phone No."; Text[30])
        {
            Caption = 'Phone No.';
            ToolTip = 'Specifies the phone number of the member.';
            ExtendedDatatype = PhoneNo;
        }
        field(6; "Member Since"; Date)
        {
            Caption = 'Member Since';
            ToolTip = 'Specifies the date the membership was first created.';
        }
        field(7; Blocked; Boolean)
        {
            Caption = 'Blocked';
            ToolTip = 'Specifies whether the member is blocked from borrowing.';
        }
    }

    keys
    {
        key(PK; "No.")
        {
            Clustered = true;
        }
        key(CustomerNo; "Customer No.") { }
    }

    fieldgroups
    {
        fieldgroup(DropDown; "No.", Name, "E-Mail") { }
        fieldgroup(Brick; "No.", Name, "E-Mail", Blocked) { }
    }

    trigger OnInsert()
    begin
        Logic().OnInsert(Rec);
    end;

    local procedure Logic(): Interface IMember
    var
        Factory: Codeunit Factory;
    begin
        exit(Factory.Member());
    end;
}

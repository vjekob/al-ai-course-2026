namespace Vjeko.Demos.Library;

using Microsoft.Foundation.NoSeries;

table 50103 Author
{
    Caption = 'Author';
    DataClassification = CustomerContent;
    LookupPageId = "Author List";
    DrillDownPageId = "Author List";

    fields
    {
        field(1; "No."; Code[20])
        {
            Caption = 'No.';
            ToolTip = 'Specifies the unique identifier of the author.';
        }
        field(2; Name; Text[100])
        {
            Caption = 'Name';
            ToolTip = 'Specifies the full name of the author.';
        }
        field(3; "Birth Year"; Integer)
        {
            Caption = 'Birth Year';
            ToolTip = 'Specifies the year the author was born.';
        }
        field(4; Nationality; Code[10])
        {
            Caption = 'Nationality';
            ToolTip = 'Specifies a free-form code describing the nationality of the author.';
        }
        field(5; "No. Series"; Code[20])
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
        key(Name; Name) { }
    }

    fieldgroups
    {
        fieldgroup(DropDown; "No.", Name) { }
        fieldgroup(Brick; "No.", Name, Nationality) { }
    }
}

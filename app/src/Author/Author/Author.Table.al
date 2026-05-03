namespace Vjeko.Demos.Library;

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

    var
        _logic: Interface IAuthor;
        _logicInitialized: Boolean;

    trigger OnDelete()
    begin
        Logic().OnDelete(Rec);
    end;

    local procedure Logic(): Interface IAuthor
    var
        Factory: Codeunit Factory;
    begin
        if not _logicInitialized then begin
            _logic := Factory.Author();
            _logicInitialized := true;
        end;
        exit(_logic);
    end;
}

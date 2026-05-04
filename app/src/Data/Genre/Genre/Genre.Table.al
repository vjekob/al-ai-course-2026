namespace Vjeko.Demos.Library;

table 50104 Genre
{
    Caption = 'Genre';
    DataClassification = CustomerContent;
    LookupPageId = "Genre List";
    DrillDownPageId = "Genre List";

    fields
    {
        field(1; "Code"; Code[10])
        {
            Caption = 'Code';
            ToolTip = 'Specifies the code identifying the genre.';
            NotBlank = true;
        }
        field(2; Description; Text[50])
        {
            Caption = 'Description';
            ToolTip = 'Specifies a description of the genre.';
        }
    }

    keys
    {
        key(PK; "Code")
        {
            Clustered = true;
        }
    }

    fieldgroups
    {
        fieldgroup(DropDown; "Code", Description) { }
        fieldgroup(Brick; "Code", Description) { }
    }

    var
        _logic: Interface IGenre;
        _logicInitialized: Boolean;

    trigger OnDelete()
    begin
        Logic().OnDelete(Rec);
    end;

    local procedure Logic(): Interface IGenre
    var
        Factory: Codeunit Factory;
    begin
        if not _logicInitialized then begin
            _logic := Factory.Genre();
            _logicInitialized := true;
        end;
        exit(_logic);
    end;
}

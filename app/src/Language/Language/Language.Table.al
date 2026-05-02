namespace Vjeko.Demos.Library;

table 50105 Language
{
    Caption = 'Language';
    DataClassification = CustomerContent;
    LookupPageId = "Language List";
    DrillDownPageId = "Language List";

    fields
    {
        field(1; "Code"; Code[10])
        {
            Caption = 'Code';
            ToolTip = 'Specifies the code identifying the language.';
            NotBlank = true;
        }
        field(2; Description; Text[50])
        {
            Caption = 'Description';
            ToolTip = 'Specifies a description of the language.';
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

    trigger OnDelete()
    begin
        Logic().OnDelete(Rec);
    end;

    local procedure Logic(): Interface ILanguage
    var
        Factory: Codeunit Factory;
    begin
        exit(Factory.Language());
    end;
}

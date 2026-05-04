namespace Vjeko.Demos.Library;

table 50132 "Book Journal Template"
{
    Caption = 'Book Journal Template';
    DataClassification = CustomerContent;
    LookupPageId = "Book Journal Templates";
    DrillDownPageId = "Book Journal Templates";

    fields
    {
        field(1; Name; Code[10])
        {
            Caption = 'Name';
            ToolTip = 'Specifies the name of the book journal template.';
            NotBlank = true;
        }
        field(2; Description; Text[80])
        {
            Caption = 'Description';
            ToolTip = 'Specifies a description for the journal template.';
        }
        field(4; "Source Code"; Code[10])
        {
            Caption = 'Source Code';
            ToolTip = 'Specifies the default source code applied to entries posted from this template.';
            TableRelation = Microsoft.Foundation.AuditCodes."Source Code";
        }
        field(5; "Reason Code"; Code[10])
        {
            Caption = 'Reason Code';
            ToolTip = 'Specifies the default reason code applied to entries posted from this template.';
            TableRelation = Microsoft.Foundation.AuditCodes."Reason Code";
        }
    }

    keys
    {
        key(PK; Name)
        {
            Clustered = true;
        }
    }

    var
        _logic: Interface IBookJournalTemplate;
        _logicInitialized: Boolean;

    procedure EnsureDefault()
    begin
        Logic().EnsureDefault(Rec);
    end;

    local procedure Logic(): Interface IBookJournalTemplate
    var
        Factory: Codeunit Factory;
    begin
        if not _logicInitialized then begin
            _logic := Factory.BookJournalTemplate();
            _logicInitialized := true;
        end;
        exit(_logic);
    end;
}

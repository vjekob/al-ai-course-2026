namespace Vjeko.Demos.Library;

using Microsoft.Foundation.NoSeries;

table 50133 "Book Journal Batch"
{
    Caption = 'Book Journal Batch';
    DataClassification = CustomerContent;
    LookupPageId = "Book Journal Batches";
    DrillDownPageId = "Book Journal Batches";

    fields
    {
        field(1; "Journal Template Name"; Code[10])
        {
            Caption = 'Journal Template Name';
            ToolTip = 'Specifies the journal template this batch belongs to.';
            TableRelation = "Book Journal Template".Name;
            NotBlank = true;
        }
        field(2; Name; Code[10])
        {
            Caption = 'Name';
            ToolTip = 'Specifies the name of the journal batch.';
            NotBlank = true;
        }
        field(3; Description; Text[80])
        {
            Caption = 'Description';
            ToolTip = 'Specifies a description for the journal batch.';
        }
        field(4; "Reason Code"; Code[10])
        {
            Caption = 'Reason Code';
            ToolTip = 'Specifies the default reason code applied to entries posted from this batch.';
            TableRelation = Microsoft.Foundation.AuditCodes."Reason Code";
        }
        field(5; "No. Series"; Code[20])
        {
            Caption = 'No. Series';
            ToolTip = 'Specifies the number series used to assign Document No. to lines created in this batch.';
            TableRelation = "No. Series";
        }
    }

    keys
    {
        key(PK; "Journal Template Name", Name)
        {
            Clustered = true;
        }
    }

    var
        _logic: Interface IBookJournalBatch;
        _logicInitialized: Boolean;

    procedure EnsureDefault(TemplateName: Code[10])
    begin
        Logic().EnsureDefault(Rec, TemplateName);
    end;

    local procedure Logic(): Interface IBookJournalBatch
    var
        Factory: Codeunit Factory;
    begin
        if not _logicInitialized then begin
            _logic := Factory.BookJournalBatch();
            _logicInitialized := true;
        end;
        exit(_logic);
    end;
}

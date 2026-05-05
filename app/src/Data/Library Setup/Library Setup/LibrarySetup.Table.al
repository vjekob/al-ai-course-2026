namespace Vjeko.Demos.Library;

using Microsoft.Foundation.NoSeries;

table 50106 "Library Setup"
{
    Caption = 'Library Setup';
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Primary Key"; Code[10])
        {
            Caption = 'Primary Key';
        }
        field(2; "Default Loan Duration (Days)"; Integer)
        {
            Caption = 'Default Loan Duration (Days)';
            ToolTip = 'Specifies the default number of days a member may keep a book before it is due back.';
            MinValue = 0;
        }
        field(3; "Max Active Loans Per Member"; Integer)
        {
            Caption = 'Max Active Loans Per Member';
            ToolTip = 'Specifies the maximum number of books a single member may have on loan at the same time.';
            MinValue = 0;
        }
        field(4; "Author Nos."; Code[20])
        {
            Caption = 'Author Nos.';
            ToolTip = 'Specifies the number series used to assign numbers to Author records.';
            TableRelation = "No. Series";
        }
        field(5; "Book Nos."; Code[20])
        {
            Caption = 'Book Nos.';
            ToolTip = 'Specifies the number series used to assign numbers to Book records.';
            TableRelation = "No. Series";
        }
        field(6; "Member Nos."; Code[20])
        {
            Caption = 'Member Nos.';
            ToolTip = 'Specifies the number series used to assign numbers to Member records.';
            TableRelation = "No. Series";
        }
        field(7; "Publisher Nos."; Code[20])
        {
            Caption = 'Publisher Nos.';
            ToolTip = 'Specifies the number series used to assign numbers to Publisher records.';
            TableRelation = "No. Series";
        }
        field(8; "Loan Nos."; Code[20])
        {
            Caption = 'Loan Nos.';
            ToolTip = 'Specifies the number series used to assign numbers to loan records.';
            TableRelation = "No. Series";
        }
    }

    keys
    {
        key(PK; "Primary Key")
        {
            Clustered = true;
        }
    }

    var
        _logic: Interface ILibrarySetup;
        _logicInitialized: Boolean;

    trigger OnDelete()
    begin
        Logic().OnDelete(Rec);
    end;

    procedure GetOrInsert()
    begin
        Logic().GetOrInsert(Rec);
    end;

    local procedure Logic(): Interface ILibrarySetup
    var
        Factory: Codeunit Factory;
    begin
        if not _logicInitialized then begin
            _logic := Factory.LibrarySetup();
            _logicInitialized := true;
        end;
        exit(_logic);
    end;
}

namespace Vjeko.Demos.Library;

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
    }

    keys
    {
        key(PK; "Primary Key")
        {
            Clustered = true;
        }
    }

    trigger OnDelete()
    begin
        Logic().OnDelete(Rec);
    end;

    procedure GetRecordOnce()
    begin
        Logic().GetRecordOnce(Rec);
    end;

    local procedure Logic(): Interface ILibrarySetup
    var
        Factory: Codeunit Factory;
    begin
        exit(Factory.LibrarySetup());
    end;
}

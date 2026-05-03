namespace Vjeko.Demos.Library;

table 50102 Publisher
{
    Caption = 'Publisher';
    DataClassification = CustomerContent;
    LookupPageId = "Publisher List";
    DrillDownPageId = "Publisher List";

    fields
    {
        field(1; "No."; Code[20])
        {
            Caption = 'No.';
            ToolTip = 'Specifies the unique identifier of the publisher.';
        }
        field(2; Name; Text[100])
        {
            Caption = 'Name';
            ToolTip = 'Specifies the name of the publisher.';
        }
        field(3; "Country Code"; Code[10])
        {
            Caption = 'Country Code';
            ToolTip = 'Specifies a free-form code identifying the country of the publisher.';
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
        fieldgroup(DropDown; "No.", Name) { }
        fieldgroup(Brick; "No.", Name, "Country Code") { }
    }

    var
        _logic: Interface IPublisher;
        _logicInitialized: Boolean;

    trigger OnDelete()
    begin
        Logic().OnDelete(Rec);
    end;

    local procedure Logic(): Interface IPublisher
    var
        Factory: Codeunit Factory;
    begin
        if not _logicInitialized then begin
            _logic := Factory.Publisher();
            _logicInitialized := true;
        end;
        exit(_logic);
    end;
}

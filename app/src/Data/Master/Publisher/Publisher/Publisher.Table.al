namespace Vjeko.Demos.Library;

using Microsoft.Foundation.NoSeries;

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

            trigger OnValidate()
            begin
                Logic().OnValidateNo(Rec, xRec);
            end;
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
        field(4; "No. Series"; Code[20])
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
    }

    fieldgroups
    {
        fieldgroup(DropDown; "No.", Name) { }
        fieldgroup(Brick; "No.", Name, "Country Code") { }
    }

    var
        _logic: Interface IPublisher;
        _logicInitialized: Boolean;

    trigger OnInsert()
    begin
        Logic().OnInsert(Rec);
    end;

    trigger OnDelete()
    begin
        Logic().OnDelete(Rec);
    end;

    procedure AssistEdit(var xPublisher: Record Publisher): Boolean
    begin
        exit(Logic().AssistEdit(Rec, xPublisher));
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

namespace Vjeko.Demos.Library;

using Microsoft.Purchases.Vendor;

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
        field(2; "Vendor No."; Code[20])
        {
            Caption = 'Vendor No.';
            ToolTip = 'Specifies the vendor in Business Central that this publisher is linked to. Filled in by finance to enable acquisition posting.';
            TableRelation = Vendor."No.";
        }
        field(3; Name; Text[100])
        {
            Caption = 'Name';
            ToolTip = 'Specifies the name of the publisher.';
        }
        field(4; "Country Code"; Code[10])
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
        key(VendorNo; "Vendor No.") { }
    }

    fieldgroups
    {
        fieldgroup(DropDown; "No.", Name) { }
        fieldgroup(Brick; "No.", Name, "Country Code") { }
    }

    trigger OnDelete()
    begin
        Logic().OnDelete(Rec);
    end;

    local procedure Logic(): Interface IPublisher
    var
        Factory: Codeunit Factory;
    begin
        exit(Factory.Publisher());
    end;
}

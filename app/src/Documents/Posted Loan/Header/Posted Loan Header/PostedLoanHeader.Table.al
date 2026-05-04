namespace Vjeko.Demos.Library;

table 50130 "Posted Loan Header"
{
    Caption = 'Posted Loan';
    DataClassification = CustomerContent;
    LookupPageId = "Posted Loan List";
    DrillDownPageId = "Posted Loan List";

    fields
    {
        field(1; "No."; Code[20])
        {
            Caption = 'No.';
            ToolTip = 'Specifies the unique identifier of the posted loan document, retained from the source document.';
        }
        field(2; "Member No."; Code[20])
        {
            Caption = 'Member No.';
            ToolTip = 'Specifies the member that the posted loan applied to.';
            TableRelation = Member."No.";
        }
        field(3; "Member Name"; Text[100])
        {
            Caption = 'Member Name';
            ToolTip = 'Specifies the name of the member at the time the loan was posted.';
        }
        field(4; "Loan Date"; Date)
        {
            Caption = 'Loan Date';
            ToolTip = 'Specifies the date on which the loan transaction took place.';
        }
        field(5; "Posting Date"; Date)
        {
            Caption = 'Posting Date';
            ToolTip = 'Specifies the accounting date used when this loan was posted.';
        }
        field(6; "Document Date"; Date)
        {
            Caption = 'Document Date';
            ToolTip = 'Specifies the document date associated with this posted loan.';
        }
        field(7; "Due Date"; Date)
        {
            Caption = 'Due Date';
            ToolTip = 'Specifies the default due date carried over from the source document.';
        }
        field(8; "External Document No."; Code[35])
        {
            Caption = 'External Document No.';
            ToolTip = 'Specifies an external reference number associated with this posted loan.';
        }
        field(9; "Reason Code"; Code[10])
        {
            Caption = 'Reason Code';
            ToolTip = 'Specifies the reason code that explains why this loan was recorded.';
            TableRelation = Microsoft.Foundation.AuditCodes."Reason Code";
        }
        field(10; "Posting Description"; Text[100])
        {
            Caption = 'Posting Description';
            ToolTip = 'Specifies the description carried over from the source document.';
        }
        field(11; "Source Code"; Code[10])
        {
            Caption = 'Source Code';
            ToolTip = 'Specifies the source code identifying the origin of this posted document.';
            TableRelation = Microsoft.Foundation.AuditCodes."Source Code";
        }
        field(12; "User ID"; Code[50])
        {
            Caption = 'User ID';
            ToolTip = 'Specifies the user that posted this loan.';
            DataClassification = EndUserIdentifiableInformation;
        }
        field(13; "No. Printed"; Integer)
        {
            Caption = 'No. Printed';
            ToolTip = 'Specifies how many times this posted document has been printed.';
        }
    }

    keys
    {
        key(PK; "No.")
        {
            Clustered = true;
        }
        key(Member; "Member No.") { }
        key(Posting; "Posting Date") { }
    }
}

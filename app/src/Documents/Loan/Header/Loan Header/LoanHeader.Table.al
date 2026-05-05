namespace Vjeko.Demos.Library;

using Microsoft.Foundation.NoSeries;

table 50128 "Loan Header"
{
    Caption = 'Loan';
    DataClassification = CustomerContent;
    LookupPageId = "Loan List";
    DrillDownPageId = "Loan List";

    fields
    {
        field(1; "No."; Code[20])
        {
            Caption = 'No.';
            ToolTip = 'Specifies the unique identifier of the loan document.';

            trigger OnValidate()
            begin
                Logic().OnValidateNo(Rec, xRec);
            end;
        }
        field(2; "Member No."; Code[20])
        {
            Caption = 'Member No.';
            ToolTip = 'Specifies the member that the loan applies to.';
            TableRelation = Member."No.";
        }
        field(3; "Member Name"; Text[100])
        {
            Caption = 'Member Name';
            ToolTip = 'Specifies the name of the member, copied from the Member record.';
        }
        field(4; "Loan Date"; Date)
        {
            Caption = 'Loan Date';
            ToolTip = 'Specifies the date on which the loan transaction takes place.';
        }
        field(5; "Posting Date"; Date)
        {
            Caption = 'Posting Date';
            ToolTip = 'Specifies the accounting date used when this loan is posted.';
        }
        field(6; "Document Date"; Date)
        {
            Caption = 'Document Date';
            ToolTip = 'Specifies the document date associated with this loan.';
        }
        field(7; "Due Date"; Date)
        {
            Caption = 'Due Date';
            ToolTip = 'Specifies the default due date applied to Loan-type lines on this document.';
        }
        field(9; "External Document No."; Code[35])
        {
            Caption = 'External Document No.';
            ToolTip = 'Specifies an external reference number associated with this loan.';
        }
        field(10; "Reason Code"; Code[10])
        {
            Caption = 'Reason Code';
            ToolTip = 'Specifies the reason code that explains why this loan is recorded.';
            TableRelation = Microsoft.Foundation.AuditCodes."Reason Code";
        }
        field(11; "Posting Description"; Text[100])
        {
            Caption = 'Posting Description';
            ToolTip = 'Specifies the description that will be carried to the posted entries.';
        }
        field(12; "No. Series"; Code[20])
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
        key(Member; "Member No.") { }
    }

    var
        _logic: Interface ILoanHeader;
        _logicInitialized: Boolean;

    trigger OnInsert()
    begin
        Logic().OnInsert(Rec);
    end;

    procedure AssistEdit(var xLoanHeader: Record "Loan Header"): Boolean
    begin
        exit(Logic().AssistEdit(Rec, xLoanHeader));
    end;

    local procedure Logic(): Interface ILoanHeader
    var
        Factory: Codeunit Factory;
    begin
        if not _logicInitialized then begin
            _logic := Factory.LoanHeader();
            _logicInitialized := true;
        end;
        exit(_logic);
    end;
}

namespace Vjeko.Demos.Library;

table 50150 "Library Cue"
{
    Caption = 'Library Cue';
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Primary Key"; Code[10])
        {
            Caption = 'Primary Key';
            ToolTip = 'Specifies the primary key for the singleton record that backs the cue page.';
        }
        field(10; "Open Loans"; Integer)
        {
            Caption = 'Open Loans';
            FieldClass = FlowField;
            CalcFormula = count("Loan Header");
            ToolTip = 'Specifies the number of unposted loan documents.';
        }
        field(11; "Books On Loan"; Integer)
        {
            Caption = 'Books On Loan';
            FieldClass = FlowField;
            CalcFormula = count("Book Ledger Entry" where("Entry Type" = const(Loan), Open = const(true)));
            ToolTip = 'Specifies the number of books currently lent out.';
        }
        field(12; "Overdue Loans"; Integer)
        {
            Caption = 'Overdue Loans';
            FieldClass = FlowField;
            CalcFormula = count("Book Ledger Entry" where("Entry Type" = const(Loan), Open = const(true), "Due Date" = field("Overdue Date Filter")));
            ToolTip = 'Specifies the number of borrowed books past their due date.';
        }
        field(20; "Pending Journal Lines"; Integer)
        {
            Caption = 'Pending Journal Lines';
            FieldClass = FlowField;
            CalcFormula = count("Book Journal Line");
            ToolTip = 'Specifies the number of book journal lines awaiting posting.';
        }
        field(30; "Active Members"; Integer)
        {
            Caption = 'Active Members';
            FieldClass = FlowField;
            CalcFormula = count(Member where(Blocked = const(false)));
            ToolTip = 'Specifies the number of members in good standing.';
        }
        field(31; "Blocked Members"; Integer)
        {
            Caption = 'Blocked Members';
            FieldClass = FlowField;
            CalcFormula = count(Member where(Blocked = const(true)));
            ToolTip = 'Specifies the number of members blocked from borrowing.';
        }
        field(40; "Books in Catalog"; Integer)
        {
            Caption = 'Books in Catalog';
            FieldClass = FlowField;
            CalcFormula = count(Book);
            ToolTip = 'Specifies the total number of titles in the catalog.';
        }
        field(41; "Loans Posted (MTD)"; Integer)
        {
            Caption = 'Loans Posted (MTD)';
            FieldClass = FlowField;
            CalcFormula = count("Posted Loan Header" where("Posting Date" = field("Posting Date Filter")));
            ToolTip = 'Specifies the number of loan documents posted in the current month.';
        }
        field(100; "Overdue Date Filter"; Date)
        {
            Caption = 'Overdue Date Filter';
            FieldClass = FlowFilter;
            ToolTip = 'Specifies the date range used to calculate overdue loans.';
        }
        field(101; "Posting Date Filter"; Date)
        {
            Caption = 'Posting Date Filter';
            FieldClass = FlowFilter;
            ToolTip = 'Specifies the date range used to calculate posted loan totals.';
        }
    }

    keys
    {
        key(PK; "Primary Key")
        {
            Clustered = true;
        }
    }
}

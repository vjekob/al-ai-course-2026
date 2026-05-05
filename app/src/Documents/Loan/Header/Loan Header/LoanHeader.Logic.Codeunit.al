namespace Vjeko.Demos.Library;

codeunit 50162 "Loan Header Logic" implements ILoanHeader
{
    procedure OnInsert(var LoanHeader: Record "Loan Header")
    var
        LibrarySetup: Record "Library Setup";
    begin
        AssignNoFromSeries(LoanHeader, LibrarySetup);
    end;

    procedure OnValidateNo(var LoanHeader: Record "Loan Header"; var xLoanHeader: Record "Loan Header")
    var
        LibrarySetup: Record "Library Setup";
    begin
        OnValidateNo(LoanHeader, xLoanHeader, LibrarySetup);
    end;

    procedure AssistEdit(var LoanHeader: Record "Loan Header"; var xLoanHeader: Record "Loan Header"): Boolean
    var
        LibrarySetup: Record "Library Setup";
    begin
        exit(AssistEdit(LoanHeader, xLoanHeader, LibrarySetup));
    end;

    internal procedure AssignNoFromSeries(var LoanHeader: Record "Loan Header"; var LibrarySetup: Record "Library Setup")
    begin
        if LoanHeader."No." <> '' then
            exit;
        LibrarySetup.GetOrInsert();
        LibrarySetup.TestField("Loan Nos.");
        LoanHeader."No. Series" := LibrarySetup."Loan Nos.";
        LoanHeader."No." := NoSeries().GetNextNo(LibrarySetup."Loan Nos.");
    end;

    internal procedure OnValidateNo(var LoanHeader: Record "Loan Header"; var xLoanHeader: Record "Loan Header"; var LibrarySetup: Record "Library Setup")
    begin
        if LoanHeader."No." = xLoanHeader."No." then
            exit;
        LibrarySetup.GetOrInsert();
        LibrarySetup.TestField("Loan Nos.");
        NoSeries().TestManual(LibrarySetup."Loan Nos.", LoanHeader."No.");
        LoanHeader."No. Series" := '';
    end;

    internal procedure AssistEdit(var LoanHeader: Record "Loan Header"; var xLoanHeader: Record "Loan Header"; var LibrarySetup: Record "Library Setup"): Boolean
    var
        NewSeriesCode: Code[20];
    begin
        LibrarySetup.GetOrInsert();
        LibrarySetup.TestField("Loan Nos.");
        if not NoSeries().LookupRelatedNoSeries(LibrarySetup."Loan Nos.", xLoanHeader."No. Series", NewSeriesCode) then
            exit(false);
        NoSeries().TestManual(LibrarySetup."Loan Nos.");
        LoanHeader."No. Series" := NewSeriesCode;
        LoanHeader."No." := NoSeries().GetNextNo(NewSeriesCode);
        exit(true);
    end;

    local procedure NoSeries(): Interface INoSeries
    var
        Factory: Codeunit Factory;
    begin
        exit(Factory.NoSeries());
    end;
}
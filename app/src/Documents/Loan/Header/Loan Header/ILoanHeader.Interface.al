namespace Vjeko.Demos.Library;

interface ILoanHeader
{
    Access = Internal;

    procedure OnInsert(var LoanHeader: Record "Loan Header");
    procedure OnValidateNo(var LoanHeader: Record "Loan Header"; var xLoanHeader: Record "Loan Header");
    procedure AssistEdit(var LoanHeader: Record "Loan Header"; var xLoanHeader: Record "Loan Header"): Boolean;
}
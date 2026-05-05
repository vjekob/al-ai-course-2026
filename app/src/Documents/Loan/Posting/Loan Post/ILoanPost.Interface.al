namespace Vjeko.Demos.Library;

interface ILoanPost
{
    Access = Internal;

    procedure Post(var LoanHeader: Record "Loan Header");
}

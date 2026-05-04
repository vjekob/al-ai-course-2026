namespace Vjeko.Demos.Library;

permissionset 50149 LibraryManagement
{
    Assignable = true;
    Caption = 'Library Management', MaxLength = 30;

    Permissions =
        tabledata Author = RIMD,
        tabledata Book = RIMD,
        tabledata "Book Journal Batch" = RIMD,
        tabledata "Book Journal Line" = RIMD,
        tabledata "Book Journal Template" = RIMD,
        tabledata "Book Ledger Entry" = RIMD,
        tabledata "Book Register" = RIMD,
        tabledata Genre = RIMD,
        tabledata "Library Cue" = RIMD,
        tabledata "Library Setup" = RIMD,
        tabledata "Loan Header" = RIMD,
        tabledata "Loan Line" = RIMD,
        tabledata Member = RIMD,
        tabledata "Posted Loan Header" = RIMD,
        tabledata "Posted Loan Line" = RIMD,
        tabledata Publisher = RIMD;
}

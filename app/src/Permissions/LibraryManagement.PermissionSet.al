namespace Vjeko.Demos.Library;

permissionset 50149 LibraryManagement
{
    Assignable = true;
    Caption = 'Library Management', MaxLength = 30;

    Permissions =
        tabledata Author = RIMD,
        tabledata Book = RIMD,
        tabledata Genre = RIMD,
        tabledata Language = RIMD,
        tabledata "Library Setup" = RIMD,
        tabledata Member = RIMD,
        tabledata Publisher = RIMD;
}

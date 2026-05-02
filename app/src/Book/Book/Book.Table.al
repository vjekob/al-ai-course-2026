namespace Vjeko.Demos.Library;

using Microsoft.Projects.Resources.Resource;

table 50101 Book
{
    Caption = 'Book';
    DataClassification = CustomerContent;
    LookupPageId = "Book List";
    DrillDownPageId = "Book List";

    fields
    {
        field(1; "No."; Code[20])
        {
            Caption = 'No.';
            ToolTip = 'Specifies the unique identifier of the book.';
        }
        field(2; "Resource No."; Code[20])
        {
            Caption = 'Resource No.';
            ToolTip = 'Specifies the resource in Business Central that this book is linked to. Filled in by finance to enable lending posting.';
            TableRelation = Resource."No.";
        }
        field(3; Title; Text[100])
        {
            Caption = 'Title';
            ToolTip = 'Specifies the title of the book.';
        }
        field(4; ISBN; Code[20])
        {
            Caption = 'ISBN';
            ToolTip = 'Specifies the International Standard Book Number.';
        }
        field(5; "Author No."; Code[20])
        {
            Caption = 'Author No.';
            ToolTip = 'Specifies the author of the book.';
            NotBlank = true;
            TableRelation = Author."No.";
        }
        field(6; "Publisher No."; Code[20])
        {
            Caption = 'Publisher No.';
            ToolTip = 'Specifies the publisher of the book.';
            TableRelation = Publisher."No.";
        }
        field(7; "Genre Code"; Code[10])
        {
            Caption = 'Genre Code';
            ToolTip = 'Specifies the genre of the book.';
            TableRelation = Genre.Code;
        }
        field(8; "Language Code"; Code[10])
        {
            Caption = 'Language Code';
            ToolTip = 'Specifies the language the book is written in.';
            TableRelation = Language.Code;
        }
        field(9; "Publication Year"; Integer)
        {
            Caption = 'Publication Year';
            ToolTip = 'Specifies the year the book was published.';
        }
    }

    keys
    {
        key(PK; "No.")
        {
            Clustered = true;
        }
        key(ResourceNo; "Resource No.") { }
        key(AuthorTitle; "Author No.", Title) { }
        key(ISBN; ISBN) { }
    }

    fieldgroups
    {
        fieldgroup(DropDown; "No.", Title, "Author No.") { }
        fieldgroup(Brick; "No.", Title, "Author No.", "Publisher No.") { }
    }

}

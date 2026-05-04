namespace Vjeko.Demos.Library;
using Microsoft.Foundation.NoSeries;
using System.Globalization;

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

            trigger OnValidate()
            begin
                Logic().OnValidateNo(Rec, xRec);
            end;
        }
        field(2; Title; Text[100])
        {
            Caption = 'Title';
            ToolTip = 'Specifies the title of the book.';
        }
        field(3; ISBN; Code[20])
        {
            Caption = 'ISBN';
            ToolTip = 'Specifies the International Standard Book Number.';
        }
        field(4; "Author No."; Code[20])
        {
            Caption = 'Author No.';
            ToolTip = 'Specifies the author of the book.';
            NotBlank = true;
            TableRelation = Author."No.";
        }
        field(5; "Publisher No."; Code[20])
        {
            Caption = 'Publisher No.';
            ToolTip = 'Specifies the publisher of the book.';
            TableRelation = Publisher."No.";
        }
        field(6; "Genre Code"; Code[10])
        {
            Caption = 'Genre Code';
            ToolTip = 'Specifies the genre of the book.';
            TableRelation = Genre.Code;
        }
        field(7; "Language Code"; Code[10])
        {
            Caption = 'Language Code';
            ToolTip = 'Specifies the language the book is written in.';
            TableRelation = Language.Code;
        }
        field(8; "Publication Year"; Integer)
        {
            Caption = 'Publication Year';
            ToolTip = 'Specifies the year the book was published.';
        }
        field(9; "No. Series"; Code[20])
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
        key(AuthorTitle; "Author No.", Title) { }
        key(ISBN; ISBN) { }
    }

    fieldgroups
    {
        fieldgroup(DropDown; "No.", Title, "Author No.") { }
        fieldgroup(Brick; "No.", Title, "Author No.", "Publisher No.") { }
    }

    var
        _logic: Interface IBook;
        _logicInitialized: Boolean;

    trigger OnInsert()
    begin
        Logic().OnInsert(Rec);
    end;

    procedure AssistEdit(var xBook: Record Book): Boolean
    begin
        exit(Logic().AssistEdit(Rec, xBook));
    end;

    local procedure Logic(): Interface IBook
    var
        Factory: Codeunit Factory;
    begin
        if not _logicInitialized then begin
            _logic := Factory.Book();
            _logicInitialized := true;
        end;
        exit(_logic);
    end;
}

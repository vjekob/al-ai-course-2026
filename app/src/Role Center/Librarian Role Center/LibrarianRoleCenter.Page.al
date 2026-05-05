namespace Vjeko.Demos.Library;

page 50153 "Librarian Role Center"
{
    PageType = RoleCenter;
    Caption = 'Librarian Role Center';

    layout
    {
        area(rolecenter)
        {
            part(Activities; "Library Activities")
            {
                Caption = 'Activities';
                ApplicationArea = All;
            }
        }
    }

    actions
    {
        area(sections)
        {
            group(Loans)
            {
                Caption = 'Loans';

                action(LoanList)
                {
                    Caption = 'Loans';
                    ToolTip = 'View and manage open loan documents.';
                    ApplicationArea = All;
                    RunObject = page "Loan List";
                }
                action(PostedLoanList)
                {
                    Caption = 'Posted Loans';
                    ToolTip = 'View loan documents that have been posted.';
                    ApplicationArea = All;
                    RunObject = page "Posted Loan List";
                }
                action(BookJournal)
                {
                    Caption = 'Book Journals';
                    ToolTip = 'Open the book journal to record manual book movements.';
                    ApplicationArea = All;
                    RunObject = page "Book Journal";
                }
            }
            group(Journals)
            {
                Caption = 'Journals';

                action(BookJournalTemplates)
                {
                    Caption = 'Book Journal Templates';
                    ToolTip = 'Set up book journal templates.';
                    ApplicationArea = All;
                    RunObject = page "Book Journal Templates";
                }
                action(BookJournalBatches)
                {
                    Caption = 'Book Journal Batches';
                    ToolTip = 'Set up book journal batches for the journal templates.';
                    ApplicationArea = All;
                    RunObject = page "Book Journal Batches";
                }
            }
            group(MasterData)
            {
                Caption = 'Master Data';

                action(MemberList)
                {
                    Caption = 'Members';
                    ToolTip = 'View and manage members.';
                    ApplicationArea = All;
                    RunObject = page "Member List";
                }
                action(BookList)
                {
                    Caption = 'Books';
                    ToolTip = 'View and manage the book catalog.';
                    ApplicationArea = All;
                    RunObject = page "Book List";
                }
                action(AuthorList)
                {
                    Caption = 'Authors';
                    ToolTip = 'View and manage authors.';
                    ApplicationArea = All;
                    RunObject = page "Author List";
                }
                action(PublisherList)
                {
                    Caption = 'Publishers';
                    ToolTip = 'View and manage publishers.';
                    ApplicationArea = All;
                    RunObject = page "Publisher List";
                }
                action(GenreList)
                {
                    Caption = 'Genres';
                    ToolTip = 'View and manage genres.';
                    ApplicationArea = All;
                    RunObject = page "Genre List";
                }
            }
            group(History)
            {
                Caption = 'History';

                action(BookLedgerEntries)
                {
                    Caption = 'Book Ledger Entries';
                    ToolTip = 'View posted book movements.';
                    ApplicationArea = All;
                    RunObject = page "Book Ledger Entries";
                }
                action(BookRegisters)
                {
                    Caption = 'Book Registers';
                    ToolTip = 'View posting registers grouping the entries created in a single posting run.';
                    ApplicationArea = All;
                    RunObject = page "Book Registers";
                }
            }
        }

        area(creation)
        {
            action(NewLoan)
            {
                Caption = 'Loan';
                ToolTip = 'Create a new loan document.';
                ApplicationArea = All;
                RunObject = page "Loan Card";
                RunPageMode = Create;
                Image = NewDocument;
            }
            action(NewMember)
            {
                Caption = 'Member';
                ToolTip = 'Register a new member.';
                ApplicationArea = All;
                RunObject = page "Member Card";
                RunPageMode = Create;
                Image = NewCustomer;
            }
            action(NewBook)
            {
                Caption = 'Book';
                ToolTip = 'Add a new book to the catalog.';
                ApplicationArea = All;
                RunObject = page "Book Card";
                RunPageMode = Create;
                Image = NewItem;
            }
        }

        area(processing)
        {
            action(LibrarySetup)
            {
                Caption = 'Library Setup';
                ToolTip = 'Configure library defaults and number series.';
                ApplicationArea = All;
                RunObject = page "Library Setup Card";
                Image = Setup;
            }
        }
    }
}

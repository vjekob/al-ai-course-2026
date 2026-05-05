namespace Vjeko.Demos.Library;

codeunit 50118 Factory
{
    SingleInstance = true;

    var
        AuthorImplementation: Interface IAuthor;
        AuthorImplementationDefined: Boolean;
        BookImplementation: Interface IBook;
        BookImplementationDefined: Boolean;
        GenreImplementation: Interface IGenre;
        GenreImplementationDefined: Boolean;
        MemberImplementation: Interface IMember;
        MemberImplementationDefined: Boolean;
        PublisherImplementation: Interface IPublisher;
        PublisherImplementationDefined: Boolean;
        LibrarySetupImplementation: Interface ILibrarySetup;
        LibrarySetupImplementationDefined: Boolean;
        LibrarySetupCardImplementation: Interface ILibrarySetupCard;
        LibrarySetupCardImplementationDefined: Boolean;
        NoSeriesImplementation: Interface INoSeries;
        NoSeriesImplementationDefined: Boolean;
        PageRunnerImplementation: Interface IPageRunner;
        PageRunnerImplementationDefined: Boolean;
        LibraryActivitiesImplementation: Interface ILibraryActivities;
        LibraryActivitiesImplementationDefined: Boolean;
        BookJournalTemplateImplementation: Interface IBookJournalTemplate;
        BookJournalTemplateImplementationDefined: Boolean;
        BookJournalBatchImplementation: Interface IBookJournalBatch;
        BookJournalBatchImplementationDefined: Boolean;
        BookJournalImplementation: Interface IBookJournal;
        BookJournalImplementationDefined: Boolean;
        BookJournalLineImplementation: Interface IBookJournalLine;
        BookJournalLineImplementationDefined: Boolean;
        BookJournalPostLineImplementation: Interface IBookJournalPostLine;
        BookJournalPostLineImplementationDefined: Boolean;
        BookJournalPostBatchImplementation: Interface IBookJournalPostBatch;
        BookJournalPostBatchImplementationDefined: Boolean;
        LoanHeaderImplementation: Interface ILoanHeader;
        LoanHeaderImplementationDefined: Boolean;
        LoanPostImplementation: Interface ILoanPost;
        LoanPostImplementationDefined: Boolean;

    internal procedure Author(): Interface IAuthor
    var
        DefaultImplementation: Codeunit "Author Logic";
    begin
        if not AuthorImplementationDefined then
            Implement(DefaultImplementation);
        exit(AuthorImplementation);
    end;

    internal procedure Implement(Implementation: Interface IAuthor)
    begin
        AuthorImplementation := Implementation;
        AuthorImplementationDefined := true;
    end;

    internal procedure Book(): Interface IBook
    var
        DefaultImplementation: Codeunit "Book Logic";
    begin
        if not BookImplementationDefined then
            Implement(DefaultImplementation);
        exit(BookImplementation);
    end;

    internal procedure Implement(Implementation: Interface IBook)
    begin
        BookImplementation := Implementation;
        BookImplementationDefined := true;
    end;

    internal procedure Genre(): Interface IGenre
    var
        DefaultImplementation: Codeunit "Genre Logic";
    begin
        if not GenreImplementationDefined then
            Implement(DefaultImplementation);
        exit(GenreImplementation);
    end;

    internal procedure Implement(Implementation: Interface IGenre)
    begin
        GenreImplementation := Implementation;
        GenreImplementationDefined := true;
    end;

    internal procedure Member(): Interface IMember
    var
        DefaultImplementation: Codeunit "Member Logic";
    begin
        if not MemberImplementationDefined then
            Implement(DefaultImplementation);
        exit(MemberImplementation);
    end;

    internal procedure Implement(Implementation: Interface IMember)
    begin
        MemberImplementation := Implementation;
        MemberImplementationDefined := true;
    end;

    internal procedure Publisher(): Interface IPublisher
    var
        DefaultImplementation: Codeunit "Publisher Logic";
    begin
        if not PublisherImplementationDefined then
            Implement(DefaultImplementation);
        exit(PublisherImplementation);
    end;

    internal procedure Implement(Implementation: Interface IPublisher)
    begin
        PublisherImplementation := Implementation;
        PublisherImplementationDefined := true;
    end;

    internal procedure LibrarySetup(): Interface ILibrarySetup
    var
        DefaultImplementation: Codeunit "Library Setup Logic";
    begin
        if not LibrarySetupImplementationDefined then
            Implement(DefaultImplementation);
        exit(LibrarySetupImplementation);
    end;

    internal procedure Implement(Implementation: Interface ILibrarySetup)
    begin
        LibrarySetupImplementation := Implementation;
        LibrarySetupImplementationDefined := true;
    end;

    internal procedure LibrarySetupCard(): Interface ILibrarySetupCard
    var
        DefaultImplementation: Codeunit "Library Setup Card Logic";
    begin
        if not LibrarySetupCardImplementationDefined then
            Implement(DefaultImplementation);
        exit(LibrarySetupCardImplementation);
    end;

    internal procedure Implement(Implementation: Interface ILibrarySetupCard)
    begin
        LibrarySetupCardImplementation := Implementation;
        LibrarySetupCardImplementationDefined := true;
    end;

    internal procedure NoSeries(): Interface INoSeries
    var
        DefaultImplementation: Codeunit "No. Series Wrapper";
    begin
        if NoSeriesImplementationDefined then
            exit(NoSeriesImplementation);
        exit(DefaultImplementation);
    end;

    internal procedure Implement(Implementation: Interface INoSeries)
    begin
        NoSeriesImplementation := Implementation;
        NoSeriesImplementationDefined := true;
    end;

    internal procedure PageRunner(): Interface IPageRunner
    var
        DefaultImplementation: Codeunit PageRunner;
    begin
        if PageRunnerImplementationDefined then
            exit(PageRunnerImplementation);
        exit(DefaultImplementation);
    end;

    internal procedure Implement(Implementation: Interface IPageRunner)
    begin
        PageRunnerImplementation := Implementation;
        PageRunnerImplementationDefined := true;
    end;

    internal procedure LibraryActivities(): Interface ILibraryActivities
    var
        DefaultImplementation: Codeunit "Library Activities Logic";
    begin
        if not LibraryActivitiesImplementationDefined then
            Implement(DefaultImplementation);
        exit(LibraryActivitiesImplementation);
    end;

    internal procedure Implement(Implementation: Interface ILibraryActivities)
    begin
        LibraryActivitiesImplementation := Implementation;
        LibraryActivitiesImplementationDefined := true;
    end;

    internal procedure BookJournalTemplate(): Interface IBookJournalTemplate
    var
        DefaultImplementation: Codeunit "Book Journal Template Logic";
    begin
        if not BookJournalTemplateImplementationDefined then
            Implement(DefaultImplementation);
        exit(BookJournalTemplateImplementation);
    end;

    internal procedure Implement(Implementation: Interface IBookJournalTemplate)
    begin
        BookJournalTemplateImplementation := Implementation;
        BookJournalTemplateImplementationDefined := true;
    end;

    internal procedure BookJournalBatch(): Interface IBookJournalBatch
    var
        DefaultImplementation: Codeunit "Book Journal Batch Logic";
    begin
        if not BookJournalBatchImplementationDefined then
            Implement(DefaultImplementation);
        exit(BookJournalBatchImplementation);
    end;

    internal procedure Implement(Implementation: Interface IBookJournalBatch)
    begin
        BookJournalBatchImplementation := Implementation;
        BookJournalBatchImplementationDefined := true;
    end;

    internal procedure BookJournal(): Interface IBookJournal
    var
        DefaultImplementation: Codeunit "Book Journal Logic";
    begin
        if not BookJournalImplementationDefined then
            Implement(DefaultImplementation);
        exit(BookJournalImplementation);
    end;

    internal procedure Implement(Implementation: Interface IBookJournal)
    begin
        BookJournalImplementation := Implementation;
        BookJournalImplementationDefined := true;
    end;

    internal procedure BookJournalLine(): Interface IBookJournalLine
    var
        DefaultImplementation: Codeunit "Book Journal Line Logic";
    begin
        if not BookJournalLineImplementationDefined then
            Implement(DefaultImplementation);
        exit(BookJournalLineImplementation);
    end;

    internal procedure Implement(Implementation: Interface IBookJournalLine)
    begin
        BookJournalLineImplementation := Implementation;
        BookJournalLineImplementationDefined := true;
    end;

    internal procedure BookJournalPostLine(): Interface IBookJournalPostLine
    var
        DefaultImplementation: Codeunit "Book Journal Post Line";
    begin
        if not BookJournalPostLineImplementationDefined then
            Implement(DefaultImplementation);
        exit(BookJournalPostLineImplementation);
    end;

    internal procedure Implement(Implementation: Interface IBookJournalPostLine)
    begin
        BookJournalPostLineImplementation := Implementation;
        BookJournalPostLineImplementationDefined := true;
    end;

    internal procedure BookJournalPostBatch(): Interface IBookJournalPostBatch
    var
        DefaultImplementation: Codeunit "Book Journal Post Batch";
    begin
        if not BookJournalPostBatchImplementationDefined then
            Implement(DefaultImplementation);
        exit(BookJournalPostBatchImplementation);
    end;

    internal procedure Implement(Implementation: Interface IBookJournalPostBatch)
    begin
        BookJournalPostBatchImplementation := Implementation;
        BookJournalPostBatchImplementationDefined := true;
    end;

    internal procedure LoanHeader(): Interface ILoanHeader
    var
        DefaultImplementation: Codeunit "Loan Header Logic";
    begin
        if not LoanHeaderImplementationDefined then
            Implement(DefaultImplementation);
        exit(LoanHeaderImplementation);
    end;

    internal procedure Implement(Implementation: Interface ILoanHeader)
    begin
        LoanHeaderImplementation := Implementation;
        LoanHeaderImplementationDefined := true;
    end;

    internal procedure LoanPost(): Interface ILoanPost
    var
        DefaultImplementation: Codeunit "Loan Post";
    begin
        if not LoanPostImplementationDefined then
            Implement(DefaultImplementation);
        exit(LoanPostImplementation);
    end;

    internal procedure Implement(Implementation: Interface ILoanPost)
    begin
        LoanPostImplementation := Implementation;
        LoanPostImplementationDefined := true;
    end;
}

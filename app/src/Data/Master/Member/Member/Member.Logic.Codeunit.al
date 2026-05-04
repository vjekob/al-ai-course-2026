namespace Vjeko.Demos.Library;

codeunit 50122 "Member Logic" implements IMember
{
    procedure OnInsert(var Member: Record Member)
    var
        LibrarySetup: Record "Library Setup";
    begin
        AssignNoFromSeries(Member, LibrarySetup);
        OnInsert(Member, Today());
    end;

    internal procedure OnInsert(var Member: Record Member; CurrentDate: Date)
    begin
        if Member."Member Since" = 0D then
            Member."Member Since" := CurrentDate;
    end;

    procedure OnValidateNo(var Member: Record Member; var xMember: Record Member)
    var
        LibrarySetup: Record "Library Setup";
    begin
        OnValidateNo(Member, xMember, LibrarySetup);
    end;

    procedure AssistEdit(var Member: Record Member; var xMember: Record Member): Boolean
    var
        LibrarySetup: Record "Library Setup";
    begin
        exit(AssistEdit(Member, xMember, LibrarySetup));
    end;

    internal procedure AssignNoFromSeries(var Member: Record Member; var LibrarySetup: Record "Library Setup")
    begin
        if Member."No." <> '' then
            exit;
        LibrarySetup.GetOrInsert();
        LibrarySetup.TestField("Member Nos.");
        Member."No. Series" := LibrarySetup."Member Nos.";
        Member."No." := NoSeries().GetNextNo(LibrarySetup."Member Nos.");
    end;

    internal procedure OnValidateNo(var Member: Record Member; var xMember: Record Member; var LibrarySetup: Record "Library Setup")
    begin
        if Member."No." = xMember."No." then
            exit;
        LibrarySetup.GetOrInsert();
        LibrarySetup.TestField("Member Nos.");
        NoSeries().TestManual(LibrarySetup."Member Nos.", Member."No.");
        Member."No. Series" := '';
    end;

    internal procedure AssistEdit(var Member: Record Member; var xMember: Record Member; var LibrarySetup: Record "Library Setup"): Boolean
    var
        NewSeriesCode: Code[20];
    begin
        LibrarySetup.GetOrInsert();
        LibrarySetup.TestField("Member Nos.");
        if not NoSeries().LookupRelatedNoSeries(LibrarySetup."Member Nos.", xMember."No. Series", NewSeriesCode) then
            exit(false);
        NoSeries().TestManual(LibrarySetup."Member Nos.");
        Member."No. Series" := NewSeriesCode;
        Member."No." := NoSeries().GetNextNo(NewSeriesCode);
        exit(true);
    end;

    local procedure NoSeries(): Interface INoSeries
    var
        Factory: Codeunit Factory;
    begin
        exit(Factory.NoSeries());
    end;
}

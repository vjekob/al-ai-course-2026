namespace Vjeko.Demos.Library;

codeunit 50122 "Member Logic" implements IMember
{
    procedure OnInsert(var Member: Record Member)
    begin
        OnInsert(Member, Today());
    end;

    internal procedure OnInsert(var Member: Record Member; CurrentDate: Date)
    begin
        if Member."Member Since" = 0D then
            Member."Member Since" := CurrentDate;
    end;
}

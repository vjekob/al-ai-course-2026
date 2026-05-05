namespace Vjeko.Demos.Library;

using Microsoft.Foundation.NoSeries;

codeunit 50126 "No. Series Wrapper" implements INoSeries
{
    Access = Internal;

    var
        NoSeries: Codeunit "No. Series";

    procedure GetNextNo(NoSeriesCode: Code[20]): Code[20]
    begin
        exit(NoSeries.GetNextNo(NoSeriesCode));
    end;

    procedure TestManual(NoSeriesCode: Code[20])
    begin
        NoSeries.TestManual(NoSeriesCode);
    end;

    procedure TestManual(NoSeriesCode: Code[20]; DocumentNo: Code[20])
    begin
        NoSeries.TestManual(NoSeriesCode, DocumentNo);
    end;

    procedure LookupRelatedNoSeries(OriginalNoSeriesCode: Code[20]; DefaultHighlightedNoSeriesCode: Code[20]; var NewNoSeriesCode: Code[20]): Boolean
    begin
        exit(NoSeries.LookupRelatedNoSeries(OriginalNoSeriesCode, DefaultHighlightedNoSeriesCode, NewNoSeriesCode));
    end;
}

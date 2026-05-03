namespace Vjeko.Demos.Library;

interface INoSeries
{
    Access = Internal;

    procedure GetNextNo(NoSeriesCode: Code[20]): Code[20];
    procedure TestManual(NoSeriesCode: Code[20]);
    procedure TestManual(NoSeriesCode: Code[20]; DocumentNo: Code[20]);
    procedure LookupRelatedNoSeries(OriginalNoSeriesCode: Code[20]; DefaultHighlightedNoSeriesCode: Code[20]; var NewNoSeriesCode: Code[20]): Boolean;
}

namespace Vjeko.Demos.Library;

codeunit 50118 Factory
{
    SingleInstance = true;

    var
        NoSeriesImplementation: Interface INoSeries;
        NoSeriesImplementationDefined: Boolean;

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

}

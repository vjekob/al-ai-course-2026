// Mock for interface INoSeries.
// If changes are required to this, use the `writing-mocks` skill.
namespace Vjeko.Demos.Library.Tests;

using Vjeko.Demos.Library;

codeunit 99500 "No. Series Mock" implements INoSeries
{
    var
        // Stub state
        _getNextNoReturn: Code[20];
        _lookupRelatedNoSeriesReturn: Boolean;
        _lookupRelatedNoSeriesOutNew: Code[20];

        // Spy state
        _getNextNoInvocationCount: Integer;
        _getNextNoLastNoSeriesCode: Code[20];

        _testManual1ArgInvocationCount: Integer;
        _testManual1ArgLastNoSeriesCode: Code[20];

        _testManual2ArgInvocationCount: Integer;
        _testManual2ArgLastNoSeriesCode: Code[20];
        _testManual2ArgLastDocumentNo: Code[20];

        _lookupRelatedNoSeriesInvocationCount: Integer;
        _lookupRelatedNoSeriesLastOriginal: Code[20];
        _lookupRelatedNoSeriesLastDefaultHighlighted: Code[20];
        _lookupRelatedNoSeriesLastNewIncoming: Code[20];

    // === INoSeries implementation ===

    procedure GetNextNo(_noSeriesCode: Code[20]): Code[20]
    begin
        _getNextNoInvocationCount += 1;
        _getNextNoLastNoSeriesCode := _noSeriesCode;
        exit(_getNextNoReturn);
    end;

    procedure TestManual(_noSeriesCode: Code[20])
    begin
        _testManual1ArgInvocationCount += 1;
        _testManual1ArgLastNoSeriesCode := _noSeriesCode;
    end;

    procedure TestManual(_noSeriesCode: Code[20]; _documentNo: Code[20])
    begin
        _testManual2ArgInvocationCount += 1;
        _testManual2ArgLastNoSeriesCode := _noSeriesCode;
        _testManual2ArgLastDocumentNo := _documentNo;
    end;

    procedure LookupRelatedNoSeries(_originalNoSeriesCode: Code[20]; _defaultHighlightedNoSeriesCode: Code[20]; var _newNoSeriesCode: Code[20]): Boolean
    begin
        _lookupRelatedNoSeriesInvocationCount += 1;
        _lookupRelatedNoSeriesLastOriginal := _originalNoSeriesCode;
        _lookupRelatedNoSeriesLastDefaultHighlighted := _defaultHighlightedNoSeriesCode;
        _lookupRelatedNoSeriesLastNewIncoming := _newNoSeriesCode;

        _newNoSeriesCode := _lookupRelatedNoSeriesOutNew;
        exit(_lookupRelatedNoSeriesReturn);
    end;

    // === Stub configuration ===

    procedure Expect_GetNextNo(_returnValue: Code[20])
    begin
        _getNextNoReturn := _returnValue;
    end;

    procedure Expect_LookupRelatedNoSeries(_returnValue: Boolean)
    begin
        _lookupRelatedNoSeriesReturn := _returnValue;
    end;

    procedure Expect_LookupRelatedNoSeries_Parameters(_newNoSeriesCode: Code[20])
    begin
        _lookupRelatedNoSeriesOutNew := _newNoSeriesCode;
    end;

    // === Spy ===

    procedure IsInvoked_GetNextNo(): Boolean
    begin
        exit(_getNextNoInvocationCount > 0);
    end;

    procedure CountInvoked_GetNextNo(): Integer
    begin
        exit(_getNextNoInvocationCount);
    end;

    procedure IsInvokedWith_GetNextNo(_noSeriesCode: Code[20]): Boolean
    begin
        exit((_getNextNoInvocationCount > 0)
            and (_getNextNoLastNoSeriesCode = _noSeriesCode));
    end;

    procedure IsInvoked_TestManual(): Boolean
    begin
        exit((_testManual1ArgInvocationCount + _testManual2ArgInvocationCount) > 0);
    end;

    procedure CountInvoked_TestManual(): Integer
    begin
        exit(_testManual1ArgInvocationCount + _testManual2ArgInvocationCount);
    end;

    procedure IsInvokedWith_TestManual(_noSeriesCode: Code[20]): Boolean
    begin
        exit((_testManual1ArgInvocationCount > 0)
            and (_testManual1ArgLastNoSeriesCode = _noSeriesCode));
    end;

    procedure IsInvokedWith_TestManual(_noSeriesCode: Code[20]; _documentNo: Code[20]): Boolean
    begin
        exit((_testManual2ArgInvocationCount > 0)
            and (_testManual2ArgLastNoSeriesCode = _noSeriesCode)
            and (_testManual2ArgLastDocumentNo = _documentNo));
    end;

    procedure IsInvoked_LookupRelatedNoSeries(): Boolean
    begin
        exit(_lookupRelatedNoSeriesInvocationCount > 0);
    end;

    procedure CountInvoked_LookupRelatedNoSeries(): Integer
    begin
        exit(_lookupRelatedNoSeriesInvocationCount);
    end;

    procedure IsInvokedWith_LookupRelatedNoSeries(_originalNoSeriesCode: Code[20]; _defaultHighlightedNoSeriesCode: Code[20]; _newNoSeriesCode: Code[20]): Boolean
    begin
        exit((_lookupRelatedNoSeriesInvocationCount > 0)
            and (_lookupRelatedNoSeriesLastOriginal = _originalNoSeriesCode)
            and (_lookupRelatedNoSeriesLastDefaultHighlighted = _defaultHighlightedNoSeriesCode)
            and (_lookupRelatedNoSeriesLastNewIncoming = _newNoSeriesCode));
    end;
}

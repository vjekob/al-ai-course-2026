namespace Vjeko.Demos.Library;

page 50145 "Book Journal"
{
    PageType = Worksheet;
    SourceTable = "Book Journal Line";
    Caption = 'Book Journal';
    UsageCategory = Tasks;
    ApplicationArea = All;
    AutoSplitKey = true;
    DelayedInsert = true;

    layout
    {
        area(content)
        {
            group(Batch)
            {
                Caption = 'Batch';
                ShowCaption = false;

                field(CurrentBatchName; CurrentBatchName)
                {
                    ApplicationArea = All;
                    Caption = 'Batch Name';
                    Lookup = true;
                    ToolTip = 'Specifies the name of the journal batch shown on this worksheet.';

                    trigger OnLookup(var Text: Text): Boolean
                    begin
                        Logic().LookupBatch(Rec, CurrentTemplateName, CurrentBatchName);
                        CurrPage.Update(false);
                    end;

                    trigger OnValidate()
                    begin
                        Logic().ValidateBatch(Rec, CurrentTemplateName, CurrentBatchName);
                        CurrPage.Update(false);
                    end;
                }
            }
            repeater(Lines)
            {
                field("Posting Date"; Rec."Posting Date") { ApplicationArea = All; }
                field("Document Date"; Rec."Document Date") { ApplicationArea = All; }
                field("Document No."; Rec."Document No.")
                {
                    ApplicationArea = All;
                    AssistEdit = true;

                    trigger OnAssistEdit()
                    begin
                        if Rec.AssistEditDocumentNo(xRec) then
                            CurrPage.Update();
                    end;
                }
                field("Entry Type"; Rec."Entry Type") { ApplicationArea = All; }
                field("Book No."; Rec."Book No.") { ApplicationArea = All; }
                field(Description; Rec.Description) { ApplicationArea = All; }
                field(Quantity; Rec.Quantity) { ApplicationArea = All; }
                field("Member No."; Rec."Member No.") { ApplicationArea = All; }
                field("Due Date"; Rec."Due Date") { ApplicationArea = All; }
                field("Applies-to Entry"; Rec."Applies-to Entry") { ApplicationArea = All; }
                field("Source Code"; Rec."Source Code") { ApplicationArea = All; }
                field("Reason Code"; Rec."Reason Code") { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Post)
            {
                ApplicationArea = All;
                Caption = 'Post';
                Image = Post;
                ToolTip = 'Post the currently selected journal batch.';

                trigger OnAction()
                begin
                    Logic().PostBatch(Rec, CurrentTemplateName, CurrentBatchName);
                    CurrPage.Update(false);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Logic().OpenJournal(Rec, CurrentTemplateName, CurrentBatchName);
    end;

    var
        CurrentTemplateName: Code[10];
        CurrentBatchName: Code[10];

    local procedure Logic(): Interface IBookJournal
    var
        Factory: Codeunit Factory;
    begin
        exit(Factory.BookJournal());
    end;
}

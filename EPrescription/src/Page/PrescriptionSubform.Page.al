page 50038 "PDS Prescription Subform"
{
    AutoSplitKey = true;
    Caption = 'Lines';
    LinksAllowed = false;
    InsertAllowed = false;
    PageType = ListPart;
    SourceTable = "PDS Prescription Line Buffer";

    layout
    {
        area(Content)
        {
            repeater(General)
            {
                ShowCaption = false;
                field("Line No."; Rec."Line No.")
                {
                    Editable = false;
                    ToolTip = 'Specifies the value of the Line No. field.', Comment = '%';
                }
                field(Medicine; Rec.Medicine)
                {
                    Editable = false;
                    ToolTip = 'Specifies the value of the Medicine field.', Comment = '%';
                }
                field("Item No."; Rec."Item No.")
                {
                    Editable = Rec."Converted to POS" = false;
                    ToolTip = 'Specifies the value of the Item No. field.', Comment = '%';
                }
                field("Item Sub Description"; Rec."Item Sub Description")
                {
                    ToolTip = 'Specifies the value of the Item Description field.', Comment = '%';
                }
                field("Item Sub Brand"; Rec."Item Sub Brand")
                {
                    ToolTip = 'Specifies the value of the Item Brand field.', Comment = '%';
                }
                field(Qty; Rec.Qty)
                {
                    Editable = false;
                    ToolTip = 'Specifies the value of the Qty field.', Comment = '%';
                }
                field("Qty. to Dispense"; Rec."Qty. to Dispense")
                {
                    Editable = Rec."Converted to POS" = false;
                    Style = Attention;
                    ToolTip = 'Specifies the value of the Qty. to Dispense field.', Comment = '%';
                }
                field("Lot No."; Rec."Lot No.")
                {
                    Editable = false;
                    Style = Attention;
                    ToolTip = 'Specifies the value of the Lot No. field.', Comment = '%';
                    trigger OnDrillDown()
                    var
                        InvLookupTable: Record "LSC Inventory Lookup Table";
                        GeneralLedgerSetup: Record "General Ledger Setup";
                        RetailUser: Record "LSC Retail User";
                        EnhanceFunc: Codeunit "Enhancement Functions PDI";
                        PDSInvLookupList: Page "PDS Inventory Lookup List";
                    begin
                        if Rec."Converted to POS" then
                            Error('Cannot change Lot No. for a line that has been converted to POS.');
                        Rec.TestField("Qty. to Dispense");
                        if RetailUser.Get(UserId) then;
                        RetailUser.TestField("Inventory Location");
                        EnhanceFunc.UpdateInvLookupTableQ(Rec."Item No.", '', RetailUser."Inventory Location", true);    //comment for testing

                        InvLookupTable.Reset();
                        InvLookupTable.SetRange("Item No.", Rec."Item No.");
                        InvLookupTable.SetRange(Location, RetailUser."Inventory Location");
                        if InvLookupTable.Count = 0 then
                            Error(StrSubstNo('Item No. %1 has zero inventory for the location %2.', Rec."Item No.", RetailUser."Inventory Location"));
                        if InvLookupTable.FindSet() then
                            repeat
                                reValidateInventory(InvLookupTable);
                            until InvLookupTable.Next() = 0;
                            
                        InvLookupTable.Reset();
                        InvLookupTable.SetRange("Item No.", Rec."Item No.");
                        InvLookupTable.SetRange(Location, RetailUser."Inventory Location");
                        GeneralLedgerSetup.Get();
                        if not GeneralLedgerSetup."Show Zero Inv. in Prescription" then
                            InvLookupTable.SetFilter("PDI Net Inventory", '>%1', 0);
                        if InvLookupTable.FindSet() then;

                        Clear(PDSInvLookupList);
                        PDSInvLookupList.SetTableView(InvLookupTable);
                        PDSInvLookupList.SetRecord(InvLookupTable);
                        PDSInvLookupList.LookupMode(true);
                        PDSInvLookupList.SetUp(Rec."Item Sub Description", Rec."Item Sub Brand");
                        if PDSInvLookupList.RunModal() = Action::LookupOK then begin
                            PDSInvLookupList.GetRecord(InvLookupTable);
                            Rec."Lot No." := InvLookupTable."Lot No.";
                            Rec."Expiration Date" := InvLookupTable."Expiration Date";
                            Rec.Modify(false);
                        end;
                    end;
                }
                field("Expiration Date"; Rec."Expiration Date")
                {
                    Style = Attention;
                    ToolTip = 'Specifies the value of the Expiration Date field.', Comment = '%';
                }
                field(Dosage; Rec.Dosage)
                {
                    Editable = Rec."Converted to POS" = false;
                    ToolTip = 'Specifies the value of the Dosage field.', Comment = '%';
                }
                field(Signa; Rec.Signa)
                {
                    Editable = Rec."Converted to POS" = false;
                    ToolTip = 'Specifies the value of the Signa field.', Comment = '%';
                }
                field("Duration"; Rec."Duration")
                {
                    Editable = Rec."Converted to POS" = false;
                    ToolTip = 'Specifies the value of the Duration field.', Comment = '%';
                }
                field("Converted to POS"; Rec."Converted to POS")
                {
                    ToolTip = 'Specifies the value of the Converted to POS field.', Comment = '%';
                }
            }
        }
    }

    local procedure reValidateInventory(var pInvLookupTable: Record "LSC Inventory Lookup Table")
    var
        PrescLines: Record "PDS Prescription Line Buffer";
        LookupRecRef: RecordRef;
        FieldRefMod: FieldRef;
    begin
        PrescLines.Reset();
        PrescLines.SetRange("Item No.", pInvLookupTable."Item No.");
        PrescLines.SetRange("Location Code", pInvLookupTable.Location);
        PrescLines.SetRange("Lot No.", pInvLookupTable."Lot No.");
        PrescLines.CalcSums("Qty. to Dispense");

        LookupRecRef.GetTable(pInvLookupTable);
        if LookupRecRef.FindSet() then begin
            FieldRefMod := LookupRecRef.Field(50051);   //--PDI Net Inventory
            FieldRefMod.Value := pInvLookupTable."PDI Net Inventory" - PrescLines."Qty. to Dispense";
            LookupRecRef.Modify();
        end;

        // pInvLookupTable."PDI Net Inventory" := pInvLookupTable."PDI Net Inventory" - PrescLines."Qty. to Dispense";
        // pInvLookupTable.Modify();
        exit;
    end;
}

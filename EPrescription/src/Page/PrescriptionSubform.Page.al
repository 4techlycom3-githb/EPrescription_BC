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
                        PrescLines: Record "PDS Prescription Line Buffer";
                        EnhanceFunc: Codeunit "Enhancement Functions PDI";
                        PDSInvLookupList: Page "PDS Inventory Lookup List";
                    begin
                        if Rec."Converted to POS" then
                            Error('Cannot change Lot No. for a line that has been converted to POS.');
                        Rec.TestField("Qty. to Dispense");
                        if RetailUser.Get(UserId) then;
                        RetailUser.TestField("Inventory Location");
                        EnhanceFunc.UpdateInvLookupTableQ(Rec."Item No.", '', RetailUser."Inventory Location", true);    //comment for testing
                        commit;

                        InvLookupTable.Reset();
                        InvLookupTable.SetRange("Item No.", Rec."Item No.");
                        InvLookupTable.SetRange(Location, RetailUser."Inventory Location");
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
                        if InvLookupTable.Count = 0 then
                            Error(StrSubstNo('Item No. %1 has zero inventory for the location %2.', Rec."Item No.", RetailUser."Inventory Location"));
                        if InvLookupTable.FindSet() then;

                        Clear(PDSInvLookupList);
                        PDSInvLookupList.SetTableView(InvLookupTable);
                        PDSInvLookupList.SetRecord(InvLookupTable);
                        PDSInvLookupList.LookupMode(true);
                        PDSInvLookupList.SetUp(Rec."Item Sub Description", Rec."Item Sub Brand");
                        if PDSInvLookupList.RunModal() = Action::LookupOK then begin
                            PDSInvLookupList.GetRecord(InvLookupTable);
                            if InvLookupTable."PDS Inventory Presc" < Rec."Qty. to Dispense" then
                                error('The selected Lot No. %1 has insufficient inventory to fulfill the prescription line quantity of %2.', InvLookupTable."Lot No.", Rec."Qty. to Dispense");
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
        // FieldRef1: FieldRef;
        // FieldRef2: FieldRef;
        // FieldRef3: FieldRef;
        // FieldRef4: FieldRef;
        // FieldRef5: FieldRef;
        FieldRefMod: FieldRef;
    // InvLookupTable: Record "LSC Inventory Lookup Table";
    begin
        PrescLines.Reset();
        PrescLines.SetRange("Item No.", pInvLookupTable."Item No.");
        PrescLines.SetRange("Location Code", pInvLookupTable.Location);
        PrescLines.SetRange("Lot No.", pInvLookupTable."Lot No.");
        PrescLines.CalcSums("Qty. to Dispense");

        pInvLookupTable."PDS Inventory Presc" := pInvLookupTable."PDI Net Inventory" - PrescLines."Qty. to Dispense";
        pInvLookupTable.Modify();
        Commit();

        // LookupRecRef.Open(Database::"LSC Inventory Lookup Table");
        // FieldRef1 := LookupRecRef.Field(10);
        // FieldRef1.Value := pInvLookupTable."Item No.";
        // FieldRef2 := LookupRecRef.Field(15);
        // FieldRef2.Value := pInvLookupTable."Variant Code";
        // FieldRef3 := LookupRecRef.Field(25);
        // FieldRef3.Value := pInvLookupTable."Store No.";
        // FieldRef4 := LookupRecRef.Field(101);
        // FieldRef4.Value := pInvLookupTable."Lot No.";
        // FieldRef5 := LookupRecRef.Field(100);
        // FieldRef5.Value := pInvLookupTable."Serial No.";
        // message('Item No.: %1, Variant Code: %2, Store No.: %3, Lot No.: %4, Serial No.: %5', FieldRef1.Value, FieldRef2.Value, FieldRef3.Value, FieldRef4.Value, FieldRef5.Value);
        // // message('xx %1', LookupRecRef.Count);
        // message('PDI Net Inventory: %1, Qty. to Dispense: %2', pInvLookupTable."PDI Net Inventory", PrescLines."Qty. to Dispense");
        // if LookupRecRef.FindFirst() then begin
        //     FieldRefMod := LookupRecRef.Field(50051);   //--PDI Net Inventory
        //     FieldRefMod.Value := pInvLookupTable."PDI Net Inventory" - PrescLines."Qty. to Dispense";
        //     LookupRecRef.Modify();
        //     Commit;

        //     message('Modified PDI Net Inventory: %1', FieldRefMod.Value);
        // end;
        // LookupRecRef.Close();

        // InvLookupTable.Copy(pInvLookupTable);
        // if InvLookupTable.FindFirst() then begin
        //     InvLookupTable."PDI Net Inventory" := pInvLookupTable."PDI Net Inventory" - PrescLines."Qty. to Dispense";
        //     InvLookupTable.Modify();
        //     Commit;
        //     message('Modified PDI Net Inventory: %1', InvLookupTable."PDI Net Inventory");
        // end;
        // pInvLookupTable."PDI Net Inventory" := pInvLookupTable."PDI Net Inventory" - PrescLines."Qty. to Dispense";
        // pInvLookupTable.Modify();
        // exit;
    end;
}

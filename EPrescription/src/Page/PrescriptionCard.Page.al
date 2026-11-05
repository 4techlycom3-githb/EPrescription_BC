page 50037 "PDS Prescription Card"
{
    ApplicationArea = All;
    Caption = 'Prescription Card';
    PageType = Card;
    SourceTable = "PDS Prescription Hdr Buffer";

    layout
    {
        area(Content)
        {
            group(General)
            {
                Caption = 'General';

                field("Prescription ID"; Rec."Prescription ID")
                {
                    Editable = false;
                    ToolTip = 'Specifies the value of the Prescription ID field.', Comment = '%';
                }
                field("Health Plus No."; Rec."Health Plus No.")
                {
                    Editable = false;
                    ToolTip = 'Specifies the value of the Health Plus No. field.', Comment = '%';
                }
                field("Member Account No."; Rec."Member Account No.")
                {
                    Editable = false;
                    ToolTip = 'Specifies the value of the Member Account No. field.', Comment = '%';

                    trigger OnDrillDown()
                    var
                        MemberAccountNew: Record "LSC Member Account";
                        MemberContactNew: Record "LSC Member Contact";
                        MembershipCardNew: Record "LSC Membership Card";
                        MemberClub: Record "LSC Member Club";
                        UserSetup: Record "User Setup";
                        NoSeriesMgt: Codeunit NoSeriesManagement;
                    begin
                        if Rec."Member Account No." = '' then begin
                            //--Assign and validate account no series
                            if not UserSetup.Get(UserId) then
                                Error('Please assigned Member Club Code in the User Setup for User %1.', UserId);
                            UserSetup.TestField("Member Club Code");
                            if not MemberClub.Get(UserSetup."Member Club Code") then
                                Error('Assigned Member Club (%1) does not exist.', UserSetup."Member Club Code");
                            MemberClub.TestField("Account No. Series");
                            MemberClub.TestField("Contact No. Series");
                            MemberClub.TestField("Card No. Series");

                            //  Member Account
                            MemberAccountNew.Init();
                            MemberAccountNew."Club Code" := MemberClub.Code;
                            MemberAccountNew."No. Series" := MemberClub."Account No. Series";
                            MemberAccountNew."No." := NoSeriesMgt.GetNextNo(MemberAccountNew."No. Series", WorkDate, true);
                            MemberAccountNew.Description := StrSubstNo('%1 %2 %3', Rec."Patient First Name", Rec."Patient Middle Name", Rec."Patient Last Name");
                            MemberAccountNew.Insert(true);

                            //  Member Contract
                            MemberContactNew.Init();
                            MemberContactNew.Validate("Account No.", MemberAccountNew."No.");
                            MemberContactNew."Contact No." := '';
                            MemberContactNew."First Name" := Rec."Patient First Name";
                            MemberContactNew."Middle Name" := Rec."Patient Middle Name";
                            MemberContactNew.Surname := Rec."Patient Last Name";
                            MemberContactNew.Name := StrSubstNo('%1 %2 %3', Rec."Patient First Name", Rec."Patient Middle Name", Rec."Patient Last Name");
                            MemberContactNew."PDI Age" := Rec.Age;
                            MemberContactNew."Date of Birth" := Rec.Birthdate;
                            MemberContactNew.Address := Rec.Address;
                            if StrPos(Rec.Gender, 'female') <> 0 then
                                MemberContactNew.Gender := MemberContactNew.Gender::Female
                            else
                                MemberContactNew.Gender := MemberContactNew.Gender::Male;
                            MemberContactNew.Insert(true);

                            //  Membership Card
                            MembershipCardNew.Init();
                            MembershipCardNew."Card No." := '';
                            MembershipCardNew."Account No." := MemberAccountNew."No.";
                            MembershipCardNew."Contact No." := MemberContactNew."Contact No.";
                            MembershipCardNew."Club Code" := MemberAccountNew."Club Code";
                            MembershipCardNew.Insert(true);

                            Page.Run(Page::"LSC Member Account", MemberAccountNew);

                            MembershipCardNew.Reset();
                            MembershipCardNew.SetRange("Account No.", MemberAccountNew."No.");
                            if MembershipCardNew.FindFirst() then;
                            Rec."Member Account No." := MemberAccountNew."No.";
                            Rec."Member Card No." := MembershipCardNew."Card No.";
                            Rec.Modify(false);
                        end;
                    end;
                }
                field("Member Card No."; Rec."Member Card No.")
                {
                    Editable = false;
                    ToolTip = 'Specifies the value of the Member Card No. field.', Comment = '%';
                }
                field("Patient First Name"; Rec."Patient First Name")
                {
                    Editable = false;
                    ToolTip = 'Specifies the value of the Patient First Name field.', Comment = '%';
                }
                field("Patient Middle Name"; Rec."Patient Middle Name")
                {
                    Editable = false;
                    ToolTip = 'Specifies the value of the Patient Middle Name field.', Comment = '%';
                }
                field("Patient Last Name"; Rec."Patient Last Name")
                {
                    Editable = false;
                    ToolTip = 'Specifies the value of the Patient Last Name field.', Comment = '%';
                }
                field(Gender; Rec.Gender)
                {
                    Editable = false;
                    ToolTip = 'Specifies the value of the Gender field.', Comment = '%';
                }
                field(Birthdate; Rec.Birthdate)
                {
                    Editable = false;
                    ToolTip = 'Specifies the value of the Birthdate field.', Comment = '%';
                }
                field(Age; Rec.Age)
                {
                    Editable = false;
                    ToolTip = 'Specifies the value of the Age field.', Comment = '%';
                }
                field(Address; Rec.Address)
                {
                    Editable = false;
                    ToolTip = 'Specifies the value of the Address field.', Comment = '%';
                }
                field("Prescribing Doctor"; Rec."Prescribing Doctor")
                {
                    Editable = false;
                    ToolTip = 'Specifies the value of the Prescribing Doctor field.', Comment = '%';
                }
                field("Healthcare Assistant"; Rec."Healthcare Assistant")
                {
                    Editable = false;
                    ToolTip = 'Specifies the value of the Healthcare Assistant field.', Comment = '%';
                }
                field("Pharmacy No."; Rec."Pharmacy No.")
                {
                    Editable = false;
                    ToolTip = 'Specifies the value of the Pharmacy No. field.', Comment = '%';
                }
                field("Sent to POS"; Rec."Sent to POS")
                {
                    ToolTip = 'Specifies the value of the Sent to POS field.', Comment = '%';
                }
                field(InventoryLocation; InventoryLocation)
                {
                    Editable = false;
                    ToolTip = 'Specifies the value of the Inventory Location field.', Comment = '%';
                }
            }
            part(presciptionLines; "PDS Prescription Subform")
            {
                Caption = 'Prescription Lines';
                SubPageLink = "Prescription ID" = field("Prescription ID");
            }
            part(memberSalesHistory; "PDS Member Sales History")
            {
                Caption = 'Member Sales History';
                // Provider = presciptionLines;
                // SubPageLink = "Item No." = field("Item No.");
                SubPageLink = "Member Account" = field("Member Card No.");
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ShowMemberAccount)
            {
                Caption = 'Show Member Account';
                ToolTip = 'Show the member account.';
                Image = ShowSelected;
                PromotedCategory = Process;
                Promoted = true;
                PromotedIsBig = true;
                PromotedOnly = true;

                trigger OnAction()
                var
                    MemberAccount: Record "LSC Member Account";
                begin
                    if Rec."Member Account No." <> '' then
                        if MemberAccount.Get(Rec."Member Account No.") then
                            Page.Run(Page::"LSC Member Account", MemberAccount);
                end;
            }
            action(PrintPrescription)
            {
                Caption = 'Print Prescription';
                ToolTip = 'Print this prescription.';
                Image = Print;
                PromotedCategory = Process;
                Promoted = true;
                PromotedIsBig = true;
                PromotedOnly = true;

                trigger OnAction()
                var
                    PrescriptionHeader: record "PDS Prescription Hdr Buffer";
                begin
                    PrescriptionHeader.SetRange("Prescription ID", Rec."Prescription ID");
                    Report.RunModal(Report::"PDS Prescription", true, false, PrescriptionHeader);
                end;
            }
            action("SendToPOS")
            {
                Caption = 'Send to POS';
                ToolTip = 'Send the prescription to a point-of-sale transaction.';
                Image = ChangeTo;
                Promoted = true;
                promotedCategory = Process;

                trigger OnAction()
                var
                    PrescriptionEventFns: Codeunit "PDS E-Prescription Event & Fns";
                    StoreNoTxt: Code[20];
                    TerminalNoTxt: Code[20];
                    StaffNoTxt: Code[20];
                begin
                    if PrescriptionEventFns.HasIncompleteLineBeforeConvertToPOS(Rec."Prescription ID") then
                        Error('The prescription has incomplete lines and cannot be sent to POS.');

                    Rec."Sent to POS" := true;
                    Rec.Modify();
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    var
        RetailUser: Record "LSC Retail User";
        PrescLines: Record "PDS Prescription Line Buffer";
        MemberAccount: Record "LSC Member Account";
        MembershipCard: Record "LSC Membership Card";
    begin
        if RetailUser.Get(UserId()) then
            InventoryLocation := RetailUser."Inventory Location";

        PrescLines.Reset();
        PrescLines.SetRange("Prescription ID", Rec."Prescription ID");
        if PrescLines.FindSet() then
            repeat
                PrescLines."Store No." := Rec."Pharmacy No.";
                PrescLines."Location Code" := InventoryLocation;
                PrescLines.Modify();
            until PrescLines.Next() = 0;
        if Rec."Member Card No." <> '' then
            CurrPage.memberSalesHistory.Page.LoadData(Rec."Member Card No.");    //comment for testing

        if Rec."Member Account No." = '' then begin
            MemberAccount.Reset();
            MemberAccount.SetFilter(Description, '%1 %2 %3', Rec."Patient First Name", Rec."Patient Middle Name", Rec."Patient Last Name");
            if MemberAccount.FindFirst() then begin
                MembershipCard.Reset();
                MembershipCard.SetRange("Account No.", MemberAccount."No.");
                if MembershipCard.FindFirst() then
                    Rec."Member Card No." := MembershipCard."Card No.";
                Rec."Member Account No." := MemberAccount."No.";
                Rec.Modify();
            end;
        end;
    end;

    var
        InventoryLocation: Code[20];
}

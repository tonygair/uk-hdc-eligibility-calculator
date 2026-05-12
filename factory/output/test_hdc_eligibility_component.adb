--  Machine-generated component-tier test driver.
--  Source of truth: /tmp/hdc-test-cases.json
--  Exit code: 0 if all pass; 100+10*case+check on first failure.

with Ada.Command_Line; use Ada.Command_Line;
with Ada.Text_IO;      use Ada.Text_IO;
with HDC_Eligibility;
use HDC_Eligibility;

procedure Test_HDC_Eligibility_Component is
begin
   --  Case 0: records_disagree_subject_mismatch
   declare
      MoJ_R   : MoJ_Record       := (Subject => 12345, Sentence_Start => 45_000, Sentence_Length_Days => 730, Offence => HDC_Eligibility.Standard);
      HMP_R   : HMPPS_Record     := (Subject => 99999, Sentence_Start => 45_000, Recall_Active => False);
      Prob_R  : Probation_Record := (Subject => 12345, Conditions_Met => True);
      Citi_R  : Citizen_Record   := (Subject => 12345);
      Ctx     : Query_Context    := (As_Of_Date => 45_500);
      Days    : Days_Counter;
      Rsn     : Decision_Reason;
   begin
      Decide (MoJ_R, HMP_R, Prob_R, Citi_R, Ctx, Days, Rsn);
      if not (Rsn = Records_Disagree) then
         Put_Line (Standard_Error, "FAIL case=0 (records_disagree_subject_mismatch) check=0: Rsn = Records_Disagree");
         Set_Exit_Status (100);
         return;
      end if;
      if not (Days = 0) then
         Put_Line (Standard_Error, "FAIL case=0 (records_disagree_subject_mismatch) check=1: Days = 0");
         Set_Exit_Status (101);
         return;
      end if;
   end;

   --  Case 1: sentence_too_short
   declare
      MoJ_R   : MoJ_Record       := (Subject => 12345, Sentence_Start => 45_000, Sentence_Length_Days => 60, Offence => HDC_Eligibility.Standard);
      HMP_R   : HMPPS_Record     := (Subject => 12345, Sentence_Start => 45_000, Recall_Active => False);
      Prob_R  : Probation_Record := (Subject => 12345, Conditions_Met => True);
      Citi_R  : Citizen_Record   := (Subject => 12345);
      Ctx     : Query_Context    := (As_Of_Date => 45_500);
      Days    : Days_Counter;
      Rsn     : Decision_Reason;
   begin
      Decide (MoJ_R, HMP_R, Prob_R, Citi_R, Ctx, Days, Rsn);
      if not (Rsn = Sentence_Out_Of_HDC_Range) then
         Put_Line (Standard_Error, "FAIL case=1 (sentence_too_short) check=0: Rsn = Sentence_Out_Of_HDC_Range");
         Set_Exit_Status (110);
         return;
      end if;
      if not (Days = 0) then
         Put_Line (Standard_Error, "FAIL case=1 (sentence_too_short) check=1: Days = 0");
         Set_Exit_Status (111);
         return;
      end if;
   end;

   --  Case 2: excluded_offence_sex
   declare
      MoJ_R   : MoJ_Record       := (Subject => 12345, Sentence_Start => 45_000, Sentence_Length_Days => 730, Offence => HDC_Eligibility.Sexual_Offence);
      HMP_R   : HMPPS_Record     := (Subject => 12345, Sentence_Start => 45_000, Recall_Active => False);
      Prob_R  : Probation_Record := (Subject => 12345, Conditions_Met => True);
      Citi_R  : Citizen_Record   := (Subject => 12345);
      Ctx     : Query_Context    := (As_Of_Date => 45_500);
      Days    : Days_Counter;
      Rsn     : Decision_Reason;
   begin
      Decide (MoJ_R, HMP_R, Prob_R, Citi_R, Ctx, Days, Rsn);
      if not (Rsn = Excluded_Offence) then
         Put_Line (Standard_Error, "FAIL case=2 (excluded_offence_sex) check=0: Rsn = Excluded_Offence");
         Set_Exit_Status (120);
         return;
      end if;
      if not (Days = 0) then
         Put_Line (Standard_Error, "FAIL case=2 (excluded_offence_sex) check=1: Days = 0");
         Set_Exit_Status (121);
         return;
      end if;
   end;

   --  Case 3: recall_active
   declare
      MoJ_R   : MoJ_Record       := (Subject => 12345, Sentence_Start => 45_000, Sentence_Length_Days => 730, Offence => HDC_Eligibility.Standard);
      HMP_R   : HMPPS_Record     := (Subject => 12345, Sentence_Start => 45_000, Recall_Active => True);
      Prob_R  : Probation_Record := (Subject => 12345, Conditions_Met => True);
      Citi_R  : Citizen_Record   := (Subject => 12345);
      Ctx     : Query_Context    := (As_Of_Date => 45_500);
      Days    : Days_Counter;
      Rsn     : Decision_Reason;
   begin
      Decide (MoJ_R, HMP_R, Prob_R, Citi_R, Ctx, Days, Rsn);
      if not (Rsn = Recall_Active) then
         Put_Line (Standard_Error, "FAIL case=3 (recall_active) check=0: Rsn = Recall_Active");
         Set_Exit_Status (130);
         return;
      end if;
      if not (Days = 0) then
         Put_Line (Standard_Error, "FAIL case=3 (recall_active) check=1: Days = 0");
         Set_Exit_Status (131);
         return;
      end if;
   end;

   --  Case 4: pre_hdc_window
   declare
      MoJ_R   : MoJ_Record       := (Subject => 12345, Sentence_Start => 45_000, Sentence_Length_Days => 730, Offence => HDC_Eligibility.Standard);
      HMP_R   : HMPPS_Record     := (Subject => 12345, Sentence_Start => 45_000, Recall_Active => False);
      Prob_R  : Probation_Record := (Subject => 12345, Conditions_Met => True);
      Citi_R  : Citizen_Record   := (Subject => 12345);
      Ctx     : Query_Context    := (As_Of_Date => 45_100);
      Days    : Days_Counter;
      Rsn     : Decision_Reason;
   begin
      Decide (MoJ_R, HMP_R, Prob_R, Citi_R, Ctx, Days, Rsn);
      if not (Rsn = Pre_HDC_Window) then
         Put_Line (Standard_Error, "FAIL case=4 (pre_hdc_window) check=0: Rsn = Pre_HDC_Window");
         Set_Exit_Status (140);
         return;
      end if;
      if not (Days = 0) then
         Put_Line (Standard_Error, "FAIL case=4 (pre_hdc_window) check=1: Days = 0");
         Set_Exit_Status (141);
         return;
      end if;
   end;

   --  Case 5: probation_conditions_failed
   declare
      MoJ_R   : MoJ_Record       := (Subject => 12345, Sentence_Start => 45_000, Sentence_Length_Days => 730, Offence => HDC_Eligibility.Standard);
      HMP_R   : HMPPS_Record     := (Subject => 12345, Sentence_Start => 45_000, Recall_Active => False);
      Prob_R  : Probation_Record := (Subject => 12345, Conditions_Met => False);
      Citi_R  : Citizen_Record   := (Subject => 12345);
      Ctx     : Query_Context    := (As_Of_Date => 45_300);
      Days    : Days_Counter;
      Rsn     : Decision_Reason;
   begin
      Decide (MoJ_R, HMP_R, Prob_R, Citi_R, Ctx, Days, Rsn);
      if not (Rsn = Probation_Conditions_Not_Met) then
         Put_Line (Standard_Error, "FAIL case=5 (probation_conditions_failed) check=0: Rsn = Probation_Conditions_Not_Met");
         Set_Exit_Status (150);
         return;
      end if;
      if not (Days = 0) then
         Put_Line (Standard_Error, "FAIL case=5 (probation_conditions_failed) check=1: Days = 0");
         Set_Exit_Status (151);
         return;
      end if;
   end;

   --  Case 6: eligible_for_hdc
   declare
      MoJ_R   : MoJ_Record       := (Subject => 12345, Sentence_Start => 45_000, Sentence_Length_Days => 730, Offence => HDC_Eligibility.Standard);
      HMP_R   : HMPPS_Record     := (Subject => 12345, Sentence_Start => 45_000, Recall_Active => False);
      Prob_R  : Probation_Record := (Subject => 12345, Conditions_Met => True);
      Citi_R  : Citizen_Record   := (Subject => 12345);
      Ctx     : Query_Context    := (As_Of_Date => 45_300);
      Days    : Days_Counter;
      Rsn     : Decision_Reason;
   begin
      Decide (MoJ_R, HMP_R, Prob_R, Citi_R, Ctx, Days, Rsn);
      if not (Rsn = Eligible_For_HDC) then
         Put_Line (Standard_Error, "FAIL case=6 (eligible_for_hdc) check=0: Rsn = Eligible_For_HDC");
         Set_Exit_Status (160);
         return;
      end if;
      if not (Days = 0) then
         Put_Line (Standard_Error, "FAIL case=6 (eligible_for_hdc) check=1: Days = 0");
         Set_Exit_Status (161);
         return;
      end if;
   end;

   Put_Line ("PASS — all cases / all checks");
   Set_Exit_Status (0);
end Test_HDC_Eligibility_Component;

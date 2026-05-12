package body HDC_Eligibility with SPARK_Mode => On is
  function Conditional_Release_Day (Sentence_Start : Sentence_Start_Day; Sentence_Length : Sentence_Days) return Day_Number is
  begin
    return Day_Number(Sentence_Start) + Day_Number(Sentence_Length / 2);
  end Conditional_Release_Day;

  procedure Decide (MoJ : in MoJ_Record;
                    HMPPS : in HMPPS_Record;
                    Probation : in Probation_Record;
                    Citizen : in Citizen_Record;
                    Context : in Query_Context;
                    Days_Until_HDC : out Days_Counter;
                    Reason : out Decision_Reason) is
  begin
    if not Records_Agree (MoJ, HMPPS, Probation, Citizen) then
      Days_Until_HDC := 0;
      Reason := Records_Disagree;
      return;
    end if;

    if MoJ.Sentence_Length_Days < Min_HDC_Sentence_Days or MoJ.Sentence_Length_Days > Max_HDC_Sentence_Days then
      Days_Until_HDC := 0;
      Reason := Sentence_Out_Of_HDC_Range;
      return;
    end if;

    if MoJ.Offence /= Standard then
      Days_Until_HDC := 0;
      Reason := Excluded_Offence;
      return;
    end if;

    if HMPPS.Recall_Active then
      Days_Until_HDC := 0;
      Reason := Recall_Active;
      return;
    end if;

    if Context.As_Of_Date < Conditional_Release_Day(MoJ.Sentence_Start, MoJ.Sentence_Length_Days) - Day_Number(HDC_Window_Days) then
      Days_Until_HDC := 0;
      Reason := Pre_HDC_Window;
      return;
    end if;

    if not Probation.Conditions_Met then
      Days_Until_HDC := 0;
      Reason := Probation_Conditions_Not_Met;
      return;
    end if;

    Days_Until_HDC := 0;
    Reason := Eligible_For_HDC;
  end Decide;
end HDC_Eligibility;

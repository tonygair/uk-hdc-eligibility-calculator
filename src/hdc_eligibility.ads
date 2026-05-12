package HDC_Eligibility with SPARK_Mode => On is
  type MoJ_Subject_Id       is new Natural;
  type HMPPS_Subject_Id     is new Natural;
  type Probation_Subject_Id is new Natural;
  type Citizen_Subject_Id   is new Natural;
  type Day_Number is range 0 .. 100_000;  -- days from 1901-01-01
  subtype Sentence_Start_Day is Day_Number range 36_525 .. 65_000;
  subtype Sentence_Days is Integer range 0 .. 2_920;  -- 0 to 8 years
  HDC_Window_Days : constant Natural := 135;  -- 4.5 months
  Min_HDC_Sentence_Days : constant Sentence_Days := 84;    -- 12 weeks
  Max_HDC_Sentence_Days : constant Sentence_Days := 1_459; -- under 4 years
  type Offence_Class is (Standard, Sexual_Offence, Extended_Violence, Life_Mandatory);
  type MoJ_Record is record
    Subject : MoJ_Subject_Id;
    Sentence_Start : Sentence_Start_Day;
    Sentence_Length_Days : Sentence_Days;
    Offence : Offence_Class;
  end record;
  type HMPPS_Record is record
    Subject : HMPPS_Subject_Id;
    Sentence_Start : Sentence_Start_Day;
    Recall_Active : Boolean;
  end record;
  type Probation_Record is record
    Subject : Probation_Subject_Id;
    Conditions_Met : Boolean;
  end record;
  type Citizen_Record is record
    Subject : Citizen_Subject_Id;
  end record;
  type Query_Context is record
    As_Of_Date : Day_Number;
  end record;
  function Records_Agree (MoJ : MoJ_Record; HMPPS : HMPPS_Record; Probation : Probation_Record; Citizen : Citizen_Record) return Boolean is
    (Natural(MoJ.Subject) = Natural(HMPPS.Subject) and then Natural(HMPPS.Subject) = Natural(Probation.Subject) and then Natural(Probation.Subject) = Natural(Citizen.Subject) and then MoJ.Sentence_Start = HMPPS.Sentence_Start);
  function Conditional_Release_Day (Sentence_Start : Sentence_Start_Day; Sentence_Length : Sentence_Days) return Day_Number
    with Post => Conditional_Release_Day'Result = Day_Number(Sentence_Start) + Day_Number(Sentence_Length / 2);
  type Decision_Reason is
    (Records_Disagree,
     Sentence_Out_Of_HDC_Range,
     Excluded_Offence,
     Recall_Active,
     Pre_HDC_Window,
     Probation_Conditions_Not_Met,
     Eligible_For_HDC);
  subtype Days_Counter is Integer range 0 .. 100_000;
  procedure Decide (MoJ : in MoJ_Record;
                    HMPPS : in HMPPS_Record;
                    Probation : in Probation_Record;
                    Citizen : in Citizen_Record;
                    Context : in Query_Context;
                    Days_Until_HDC : out Days_Counter;
                    Reason : out Decision_Reason)
    with Post =>
      (if Reason = Records_Disagree then
         Days_Until_HDC = 0
         and not Records_Agree(MoJ, HMPPS, Probation, Citizen))
      and then
      (if Reason = Sentence_Out_Of_HDC_Range then
         Days_Until_HDC = 0
         and Records_Agree(MoJ, HMPPS, Probation, Citizen)
         and (MoJ.Sentence_Length_Days < Min_HDC_Sentence_Days
              or MoJ.Sentence_Length_Days > Max_HDC_Sentence_Days))
      and then
      (if Reason = Excluded_Offence then
         Days_Until_HDC = 0
         and Records_Agree(MoJ, HMPPS, Probation, Citizen)
         and MoJ.Sentence_Length_Days >= Min_HDC_Sentence_Days
         and MoJ.Sentence_Length_Days <= Max_HDC_Sentence_Days
         and MoJ.Offence /= Standard)
      and then
      (if Reason = Recall_Active then
         Days_Until_HDC = 0
         and Records_Agree(MoJ, HMPPS, Probation, Citizen)
         and MoJ.Sentence_Length_Days >= Min_HDC_Sentence_Days
         and MoJ.Sentence_Length_Days <= Max_HDC_Sentence_Days
         and MoJ.Offence = Standard
         and HMPPS.Recall_Active)
      and then
      (if Reason = Pre_HDC_Window then
         Days_Until_HDC = 0
         and Records_Agree(MoJ, HMPPS, Probation, Citizen)
         and MoJ.Sentence_Length_Days >= Min_HDC_Sentence_Days
         and MoJ.Sentence_Length_Days <= Max_HDC_Sentence_Days
         and MoJ.Offence = Standard
         and not HMPPS.Recall_Active
         and Context.As_Of_Date < Conditional_Release_Day(MoJ.Sentence_Start, MoJ.Sentence_Length_Days) - Day_Number(HDC_Window_Days))
      and then
      (if Reason = Probation_Conditions_Not_Met then
         Days_Until_HDC = 0
         and Records_Agree(MoJ, HMPPS, Probation, Citizen)
         and MoJ.Sentence_Length_Days >= Min_HDC_Sentence_Days
         and MoJ.Sentence_Length_Days <= Max_HDC_Sentence_Days
         and MoJ.Offence = Standard
         and not HMPPS.Recall_Active
         and Context.As_Of_Date >= Conditional_Release_Day(MoJ.Sentence_Start, MoJ.Sentence_Length_Days) - Day_Number(HDC_Window_Days)
         and not Probation.Conditions_Met)
      and then
      (if Reason = Eligible_For_HDC then
         Records_Agree(MoJ, HMPPS, Probation, Citizen)
         and MoJ.Sentence_Length_Days >= Min_HDC_Sentence_Days
         and MoJ.Sentence_Length_Days <= Max_HDC_Sentence_Days
         and MoJ.Offence = Standard
         and not HMPPS.Recall_Active
         and Context.As_Of_Date >= Conditional_Release_Day(MoJ.Sentence_Start, MoJ.Sentence_Length_Days) - Day_Number(HDC_Window_Days)
         and Probation.Conditions_Met
         and Days_Until_HDC = 0);
end HDC_Eligibility;

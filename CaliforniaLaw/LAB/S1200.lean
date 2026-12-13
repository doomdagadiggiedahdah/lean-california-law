/-!
# Labor Code § 1200

Status: **passed**

## The law

Stats. 1937, Ch. 90. In force from between 1937-01-01 and 1939-01-01 (exact day not in files).

**P01** In every prosecution for violation of any provision of this chapter, the minimum wage, the maximum hours of work, and the standard conditions of labor fixed by the commission shall be presumed to be reasonable and lawful.
-/

/-!
## Choices made where the text is open

- "Fixed by the commission" is read as applying to all three items (minimum wage, maximum hours, standard conditions of labor). It could be read as applying only to the last. The rule requires it for all three.
- "Any other requirement" is not presumed. Is that right, or could some other commission order also be presumed reasonable and lawful?
- Does the presumption bind the court or only shift the burden? The header does not cover this and the rule says nothing about it.
-/

/-!
## Points a checker marked as unclear or missing

- The section does not say whether the presumption can be rebutted. The code makes no claim either way.
-/

namespace CaliforniaLaw.LAB.S1200

/-- What kind of requirement the commission fixed. (P01) -/
inductive Standard where
  | minimumWage
  | maximumHours
  | standardConditionsOfLabor
  /-- Any other requirement. -/
  | other
  deriving DecidableEq, Repr

/-- Facts about a requirement challenged in a prosecution. -/
structure Case where
  /-- The proceeding is a prosecution for violating a provision of this chapter. (P01) -/
  isProsecutionUnderChapter : Bool := true
  /-- The requirement was fixed by the commission. (P01) -/
  fixedByCommission : Bool := true
  /-- Kind of requirement at issue. (P01) -/
  standard : Standard := Standard.minimumWage
  deriving DecidableEq, Repr

/-- True if the requirement is presumed reasonable and lawful in this prosecution. Does NOT say whether the presumption can be rebutted or whether the defendant is guilty. -/
/- "In every prosecution for violation of any provision of this chapter, the minimum wage, the maximum
   hours of work, and the standard conditions of labor fixed by the commission shall be presumed to be
   reasonable and lawful."
   The presumption needs all of: a prosecution under this chapter, the requirement fixed by the
   commission, and one of the three named kinds. Any other requirement is not covered. -/
def presumedReasonableAndLawful (c : Case) : Bool :=
  c.isProsecutionUnderChapter && c.fixedByCommission &&
    (match c.standard with
     | Standard.other => false
     | _ => true)

#guard presumedReasonableAndLawful {} = true
#guard presumedReasonableAndLawful { standard := Standard.maximumHours } = true
#guard presumedReasonableAndLawful { standard := Standard.standardConditionsOfLabor } = true
#guard presumedReasonableAndLawful { standard := Standard.minimumWage } = true
#guard presumedReasonableAndLawful { standard := Standard.other } = false
#guard presumedReasonableAndLawful { isProsecutionUnderChapter := false } = false
#guard presumedReasonableAndLawful { fixedByCommission := false } = false
#guard presumedReasonableAndLawful { fixedByCommission := false, standard := Standard.other } = false
#guard presumedReasonableAndLawful { isProsecutionUnderChapter := false, standard := Standard.maximumHours } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- minimum wage default (P01): prosecution, commission-fixed minimum wage
#guard (presumedReasonableAndLawful {} == true)

-- minimum wage (P01): listed standard
#guard (presumedReasonableAndLawful {standard := Standard.minimumWage} == true)

-- maximum hours (P01): listed standard
#guard (presumedReasonableAndLawful {standard := Standard.maximumHours} == true)

-- standard conditions (P01): listed standard
#guard (presumedReasonableAndLawful {standard := Standard.standardConditionsOfLabor} == true)

-- other requirement (P01): not one of the three listed
#guard (presumedReasonableAndLawful {standard := Standard.other} == false)

-- not a prosecution: minimum wage (P01): presumption only in prosecutions
#guard (presumedReasonableAndLawful {isProsecutionUnderChapter := false} == false)

-- not a prosecution: maximum hours (P01): presumption only in prosecutions
#guard (presumedReasonableAndLawful {isProsecutionUnderChapter := false, standard := Standard.maximumHours} == false)

-- not a prosecution: conditions (P01): presumption only in prosecutions
#guard (presumedReasonableAndLawful {isProsecutionUnderChapter := false, standard := Standard.standardConditionsOfLabor} == false)

-- not fixed by commission: minimum wage (P01): must be fixed by the commission
#guard (presumedReasonableAndLawful {fixedByCommission := false} == false)

-- not fixed by commission: maximum hours (P01): must be fixed by the commission
#guard (presumedReasonableAndLawful {fixedByCommission := false, standard := Standard.maximumHours} == false)

-- not fixed by commission: conditions (P01): must be fixed by the commission
#guard (presumedReasonableAndLawful {fixedByCommission := false, standard := Standard.standardConditionsOfLabor} == false)

-- neither prosecution nor commission (P01): both conditions fail
#guard (presumedReasonableAndLawful {isProsecutionUnderChapter := false, fixedByCommission := false} == false)

-- other, not prosecution (P01): fails twice
#guard (presumedReasonableAndLawful {isProsecutionUnderChapter := false, standard := Standard.other} == false)

-- other, not by commission (P01): fails twice
#guard (presumedReasonableAndLawful {fixedByCommission := false, standard := Standard.other} == false)

end CaliforniaLaw.LAB.S1200

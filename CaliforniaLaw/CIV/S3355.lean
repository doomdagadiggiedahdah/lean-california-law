/-!
# Civil Code § 3355

Status: **passed**

## The law

Enacted 1872.. In force from between 1872-01-01 and 1874-01-01 (exact day not in files).

**P01** Where certain property has a peculiar value to a person recovering damages for deprivation thereof, or injury thereto, that may be deemed to be its value against one who had notice thereof before incurring a liability to damages in respect thereof, or against a willful wrongdoer.
-/

/-!
## Choices made where the text is open

- "may be deemed" is discretionary: the rule returns true when the conditions hold, leaving the court's discretion aside. Confirm.
- "Peculiar value" and "willful wrongdoer" are left to a court; they are taken as given facts.
- "Notice thereof" is read as notice of the peculiar value, as the header does.
-/

/-!
## Points a checker marked as unclear or missing

- 'may be deemed' is permissive. The code returns true meaning the peculiar value is available, not that the court must use it. That is a fair reading.
-/

namespace CaliforniaLaw.CIV.S3355

/-- Facts for CIV 3355 (P01): when peculiar value may be deemed the value of property in a damages claim. -/
structure Case where
  /-- The property has a peculiar value to the person recovering damages for deprivation of, or injury to, it (P01). -/
  hasPeculiarValue : Bool := false
  /-- The defendant had notice of the peculiar value before incurring a liability to damages in respect of the property (P01). -/
  defendantHadNoticeBeforeLiability : Bool := false
  /-- The defendant is a willful wrongdoer (P01). A court may decide this; one yes/no field. -/
  defendantIsWillfulWrongdoer : Bool := false
  deriving DecidableEq, Repr

/-- True if the peculiar value to the claimant may be deemed the property's value against this defendant (P01).
Does NOT cover the amount of that value or any other damages rule. -/
-- "Where certain property has a peculiar value to a person recovering damages ..., that may be
-- deemed to be its value against one who had notice thereof before incurring a liability to
-- damages in respect thereof, or against a willful wrongdoer."
-- Reading: peculiar value AND (notice OR willful wrongdoer). "may be deemed" is treated as
-- permission being available (true), not as a decision made by the court.
def peculiarValueApplies (c : Case) : Bool :=
  c.hasPeculiarValue && (c.defendantHadNoticeBeforeLiability || c.defendantIsWillfulWrongdoer)

#guard peculiarValueApplies { hasPeculiarValue := true, defendantHadNoticeBeforeLiability := true } = true
#guard peculiarValueApplies { hasPeculiarValue := true, defendantIsWillfulWrongdoer := true } = true
#guard peculiarValueApplies { hasPeculiarValue := true, defendantHadNoticeBeforeLiability := true, defendantIsWillfulWrongdoer := true } = true
#guard peculiarValueApplies { hasPeculiarValue := true } = false
#guard peculiarValueApplies { defendantHadNoticeBeforeLiability := true } = false
#guard peculiarValueApplies { defendantIsWillfulWrongdoer := true } = false
#guard peculiarValueApplies {} = false
#guard peculiarValueApplies { defendantHadNoticeBeforeLiability := true, defendantIsWillfulWrongdoer := true } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- peculiar value, notice before liability (P01): peculiar value may be deemed value against one who had notice before incurring liability
#guard (peculiarValueApplies {hasPeculiarValue := true, defendantHadNoticeBeforeLiability := true} == true)

-- peculiar value, willful wrongdoer (P01): or against a willful wrongdoer
#guard (peculiarValueApplies {hasPeculiarValue := true, defendantIsWillfulWrongdoer := true} == true)

-- peculiar value, notice and willful (P01): both alternatives met
#guard (peculiarValueApplies {hasPeculiarValue := true, defendantHadNoticeBeforeLiability := true, defendantIsWillfulWrongdoer := true} == true)

-- peculiar value, no notice, not willful (P01): neither notice nor willful wrongdoing
#guard (peculiarValueApplies {hasPeculiarValue := true} == false)

-- no peculiar value, notice (P01): rule requires property to have peculiar value
#guard (peculiarValueApplies {defendantHadNoticeBeforeLiability := true} == false)

-- no peculiar value, willful (P01): rule requires peculiar value
#guard (peculiarValueApplies {defendantIsWillfulWrongdoer := true} == false)

-- no peculiar value, both (P01): rule requires peculiar value
#guard (peculiarValueApplies {defendantHadNoticeBeforeLiability := true, defendantIsWillfulWrongdoer := true} == false)

-- nothing (P01): no facts met
#guard (peculiarValueApplies {} == false)

-- explicit false notice, willful true (P01): willful wrongdoer alone suffices
#guard (peculiarValueApplies {hasPeculiarValue := true, defendantHadNoticeBeforeLiability := false, defendantIsWillfulWrongdoer := true} == true)

-- explicit notice true, willful false (P01): notice alone suffices
#guard (peculiarValueApplies {hasPeculiarValue := true, defendantHadNoticeBeforeLiability := true, defendantIsWillfulWrongdoer := false} == true)

-- all explicit false (P01): nothing met
#guard (peculiarValueApplies {hasPeculiarValue := false, defendantHadNoticeBeforeLiability := false, defendantIsWillfulWrongdoer := false} == false)

-- explicit peculiar false with notice and willful (P01): peculiar value required
#guard (peculiarValueApplies {hasPeculiarValue := false, defendantHadNoticeBeforeLiability := true, defendantIsWillfulWrongdoer := true} == false)

end CaliforniaLaw.CIV.S3355

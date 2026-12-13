/-!
# Code of Civil Procedure § 488.065

Status: **passed**

## The law

Stats. 1984, Ch. 759, Sec. 1. In force from between 1984-01-01 and 1986-01-01 (exact day not in files).

**P01** A copy of the original notice of attachment which has been served upon a third party holding the property sought to be attached, if served upon the defendant or any other party, shall suffice as the notice of attachment to that person.
-/

/-!
## Points a checker marked as unclear or missing

- The result is not tied to which person it is notice to; with both service flags true it answers for both, which is consistent with 'to that person'.
-/

namespace CaliforniaLaw.CCP.S488_065

/-- Facts about one attachment notice (CCP 488.065, P01). -/
structure Case where
  /-- A copy of the original notice of attachment was served on a third party holding the property sought to be attached (P01). -/
  copy_served_on_third_party : Bool := false
  /-- The copy served on the third party is a copy of the original notice of attachment (P01). -/
  is_copy_of_original_notice : Bool := false
  /-- That copy was served upon the defendant (P01). -/
  served_on_defendant : Bool := false
  /-- That copy was served upon some other party (not the defendant and not the third party) (P01). -/
  served_on_other_party : Bool := false
  deriving DecidableEq, Repr

/-- Whether the copy served on the third party holder counts as the notice of attachment
for the person it was served on (the defendant or another party), per P01.
True means it suffices. It does NOT say whether the underlying attachment is valid or whether service was proper. -/
-- "A copy of the original notice of attachment which has been served upon a third party
-- holding the property sought to be attached, if served upon the defendant or any other
-- party, shall suffice as the notice of attachment to that person."
def copy_suffices_as_notice (c : Case) : Bool :=
  c.copy_served_on_third_party && c.is_copy_of_original_notice &&
    (c.served_on_defendant || c.served_on_other_party)

#guard copy_suffices_as_notice ({ copy_served_on_third_party := true, is_copy_of_original_notice := true, served_on_defendant := true } : Case) = true
#guard copy_suffices_as_notice ({ copy_served_on_third_party := true, is_copy_of_original_notice := true, served_on_other_party := true } : Case) = true
#guard copy_suffices_as_notice ({ copy_served_on_third_party := true, is_copy_of_original_notice := true, served_on_defendant := true, served_on_other_party := true } : Case) = true
#guard copy_suffices_as_notice ({ copy_served_on_third_party := true, is_copy_of_original_notice := true } : Case) = false
#guard copy_suffices_as_notice ({ copy_served_on_third_party := false, is_copy_of_original_notice := true, served_on_defendant := true } : Case) = false
#guard copy_suffices_as_notice ({ copy_served_on_third_party := true, is_copy_of_original_notice := false, served_on_defendant := true } : Case) = false
#guard copy_suffices_as_notice ({} : Case) = false
#guard copy_suffices_as_notice ({ served_on_defendant := true } : Case) = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- served on defendant (P01): copy suffices as notice to defendant
#guard (copy_suffices_as_notice {copy_served_on_third_party := true, is_copy_of_original_notice := true, served_on_defendant := true} == true)

-- served on other party (P01): or any other party
#guard (copy_suffices_as_notice {copy_served_on_third_party := true, is_copy_of_original_notice := true, served_on_other_party := true} == true)

-- served on both (P01): suffices
#guard (copy_suffices_as_notice {copy_served_on_third_party := true, is_copy_of_original_notice := true, served_on_defendant := true, served_on_other_party := true} == true)

-- not served on anyone else (P01): must be served on defendant or other party
#guard (copy_suffices_as_notice {copy_served_on_third_party := true, is_copy_of_original_notice := true} == false)

-- not copy of original, defendant (P01): must be copy of original notice
#guard (copy_suffices_as_notice {copy_served_on_third_party := true, is_copy_of_original_notice := false, served_on_defendant := true} == false)

-- not copy of original, other (P01): must be copy of original notice
#guard (copy_suffices_as_notice {copy_served_on_third_party := true, is_copy_of_original_notice := false, served_on_other_party := true} == false)

-- not served on third party, defendant (P01): must have been served on third-party holder
#guard (copy_suffices_as_notice {copy_served_on_third_party := false, is_copy_of_original_notice := true, served_on_defendant := true} == false)

-- not served on third party, other (P01): must have been served on third-party holder
#guard (copy_suffices_as_notice {copy_served_on_third_party := false, is_copy_of_original_notice := true, served_on_other_party := true} == false)

-- defaults (P01): nothing
#guard (copy_suffices_as_notice {} == false)

-- only defendant service (P01): other conditions missing
#guard (copy_suffices_as_notice {served_on_defendant := true} == false)

-- only other party service (P01): other conditions missing
#guard (copy_suffices_as_notice {served_on_other_party := true} == false)

-- third party only, not original (P01): not original copy, not served on anyone
#guard (copy_suffices_as_notice {copy_served_on_third_party := true} == false)

end CaliforniaLaw.CCP.S488_065

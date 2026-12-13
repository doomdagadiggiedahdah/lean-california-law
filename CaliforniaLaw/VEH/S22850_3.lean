/-!
# Vehicle Code § 22850.3

Status: **passed**

## The law

Stats. 1994, Ch. 1220, Sec. 64 (AB 3132, 1993-94 session). In force from 1994-09-30.

**P01** (a) A vehicle placed in storage pursuant to Section 22850 shall be released to the owner or person in control of the vehicle only if the owner or person furnishes, to the law enforcement agency or employee who placed the vehicle in storage, satisfactory proof of current vehicle registration.

**P02** The agency which caused the vehicle to be stored may, in its discretion, issue a notice to appear for the registration violation, if the two days immediately following the day of impoundment are weekend days or holidays.

**P03** (b) At every storage facility there shall be posted in a conspicuous place a notice to the effect that a vehicle placed in storage pursuant to Section 22850 may be released only on proof of current registration or, at the discretion of the impounding agency, upon the issuance of a notice to appear for the registration violation by the local agency which caused the vehicle to be stored, specifying the name and telephone number of that local agency.
-/

/-!
## Choices made where the text is open

- Should release require that the vehicle was stored under Section 22850? The rule follows the header's definition and does not test that field; a vehicle not stored under 22850 is outside this section and not decided here.
- Does a notice to appear replace proof of registration for release (the model's reading, following the header), or does P02 only permit the notice and P03 describe release "at the discretion of the impounding agency, upon the issuance of a notice to appear"? P03 supports the model's reading, but P02 alone does not say it.
- P03 says the notice to appear is issued "by the local agency which caused the vehicle to be stored"; P02 says "the agency". Treated as the same.
- Vehicle not stored under Section 22850: the section does not govern it, so whether `mayRelease` should be false or simply apply the same test is not stated.
-/

/-!
## Points a checker marked as unclear or missing

- P02 makes the notice to appear discretionary ('may'), and the code takes the issuance as a given fact. That is fine. P01's proof route requires proof furnished to 'the law enforcement agency or employee who placed the vehicle in storage', and that is folded into furnishedProofOfCurrentRegistration.
- P01 says release happens 'only if' proof of registration is given, but P03 treats a notice to appear as an alternative. The code allows release on proof OR on a notice issued under the P02 weekend/holiday condition. That is a fair way to reconcile them.
- The posting requirement at storage facilities (P03) is not modeled.
-/

namespace CaliforniaLaw.VEH.S22850_3

/-- A vehicle in storage and a request to release it (VEH 22850.3). -/
structure Case where
  /-- Whether the vehicle was placed in storage pursuant to Section 22850 (P01). -/
  storedUnderSection22850 : Bool := false
  /-- Whether the person seeking release is the owner or person in control of the vehicle (P01). -/
  requesterIsOwnerOrPersonInControl : Bool := false
  /-- Whether the requester furnished satisfactory proof of current registration to the law enforcement agency or employee who placed the vehicle in storage (P01). -/
  furnishedProofOfCurrentRegistration : Bool := false
  /-- Whether the two days immediately following the day of impoundment are weekend days or holidays (P02). -/
  twoDaysAfterImpoundmentWeekendOrHoliday : Bool := false
  /-- Whether the agency that caused the storage, in its discretion, actually issued a notice to appear for the registration violation (P02, P03). -/
  noticeToAppearIssued : Bool := false
  deriving DecidableEq, Repr

/-- True if the vehicle may be released to the requester under this section: the requester is owner or person in control and either furnished proof of current registration, or the agency issued a notice to appear (only possible when the two days after impoundment are weekend days or holidays). Does not cover fees or other release conditions. -/
-- P01: "shall be released to the owner or person in control of the vehicle only if the owner or person furnishes ... satisfactory proof of current vehicle registration."
-- P02: "may, in its discretion, issue a notice to appear for the registration violation, if the two days immediately following the day of impoundment are weekend days or holidays."
-- P03 reads the notice as an alternative to proof. Plainest reading: release needs proof OR (weekend/holiday condition AND notice issued).
def mayRelease (c : Case) : Bool :=
  c.storedUnderSection22850 && c.requesterIsOwnerOrPersonInControl &&
    (c.furnishedProofOfCurrentRegistration ||
      (c.twoDaysAfterImpoundmentWeekendOrHoliday && c.noticeToAppearIssued))

#guard mayRelease { storedUnderSection22850 := true, requesterIsOwnerOrPersonInControl := true, furnishedProofOfCurrentRegistration := true } == true
#guard mayRelease { storedUnderSection22850 := true, requesterIsOwnerOrPersonInControl := true } == false
#guard mayRelease { storedUnderSection22850 := true, requesterIsOwnerOrPersonInControl := true, twoDaysAfterImpoundmentWeekendOrHoliday := true, noticeToAppearIssued := true } == true
#guard mayRelease { storedUnderSection22850 := true, requesterIsOwnerOrPersonInControl := true, twoDaysAfterImpoundmentWeekendOrHoliday := true } == false
#guard mayRelease { storedUnderSection22850 := true, requesterIsOwnerOrPersonInControl := true, noticeToAppearIssued := true } == false
#guard mayRelease { storedUnderSection22850 := true, furnishedProofOfCurrentRegistration := true } == false
#guard mayRelease { requesterIsOwnerOrPersonInControl := true, furnishedProofOfCurrentRegistration := true } == false
#guard mayRelease {} == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- owner with proof (P01): owner furnished proof of current registration
#guard (mayRelease {storedUnderSection22850 := true, requesterIsOwnerOrPersonInControl := true, furnishedProofOfCurrentRegistration := true} == true)

-- owner without proof, weekday (P01): release only if proof furnished
#guard (mayRelease {storedUnderSection22850 := true, requesterIsOwnerOrPersonInControl := true} == false)

-- non-owner with proof (P01): release only to owner or person in control
#guard (mayRelease {storedUnderSection22850 := true, furnishedProofOfCurrentRegistration := true} == false)

-- weekend and notice issued, no proof (P02 P03): notice to appear allowed when next two days are weekend/holiday
#guard (mayRelease {storedUnderSection22850 := true, requesterIsOwnerOrPersonInControl := true, twoDaysAfterImpoundmentWeekendOrHoliday := true, noticeToAppearIssued := true} == true)

-- weekend, no notice, no proof (P01 P02): notice is discretionary and was not issued
#guard (mayRelease {storedUnderSection22850 := true, requesterIsOwnerOrPersonInControl := true, twoDaysAfterImpoundmentWeekendOrHoliday := true} == false)

-- notice issued but not weekend (P01 P02): notice route only available if two following days are weekend or holidays; otherwise proof required
#guard (mayRelease {storedUnderSection22850 := true, requesterIsOwnerOrPersonInControl := true, noticeToAppearIssued := true} == false)

-- non-owner, weekend and notice (P01 P02): not owner or person in control
#guard (mayRelease {storedUnderSection22850 := true, twoDaysAfterImpoundmentWeekendOrHoliday := true, noticeToAppearIssued := true} == false)

-- owner, proof, weekend and notice (P01 P02): proof suffices
#guard (mayRelease {storedUnderSection22850 := true, requesterIsOwnerOrPersonInControl := true, furnishedProofOfCurrentRegistration := true, twoDaysAfterImpoundmentWeekendOrHoliday := true, noticeToAppearIssued := true} == true)

-- owner, proof, weekend, no notice (P01): proof suffices
#guard (mayRelease {storedUnderSection22850 := true, requesterIsOwnerOrPersonInControl := true, furnishedProofOfCurrentRegistration := true, twoDaysAfterImpoundmentWeekendOrHoliday := true} == true)

-- owner, proof, notice, not weekend (P01): proof suffices
#guard (mayRelease {storedUnderSection22850 := true, requesterIsOwnerOrPersonInControl := true, furnishedProofOfCurrentRegistration := true, noticeToAppearIssued := true} == true)

-- nothing (P01): no owner, no proof
#guard (mayRelease {storedUnderSection22850 := true} == false)

-- non-owner, everything else (P01): release only to owner or person in control
#guard (mayRelease {storedUnderSection22850 := true, furnishedProofOfCurrentRegistration := true, twoDaysAfterImpoundmentWeekendOrHoliday := true, noticeToAppearIssued := true} == false)

-- audit 1 case 0 (whole section): The release rule and the notice-to-appear alternative cover only vehicles stored under Section 22850. When the vehicle was not stored under that section, nothing in this section allows its release, so mayRelease is false. The opposing view is that the section only restricts release and so does not block it here. But the predicate asks what release this section provides, and the answer is none.
#guard (mayRelease { storedUnderSection22850 := false, requesterIsOwnerOrPersonInControl := true, twoDaysAfterImpoundmentWeekendOrHoliday := true, noticeToAppearIssued := true } == false)

end CaliforniaLaw.VEH.S22850_3

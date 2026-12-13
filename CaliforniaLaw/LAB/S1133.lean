/-!
# Labor Code § 1133

Status: **passed**

## The law

Stats. 1976, Ch. 1079. In force from between 1976-01-01 and 1978-01-01 (exact day not in files).

**P01** “Professional strikebreaker” means any person other than supervisorial personnel who have been in the employ of the employer before the commencement of the strike or lockout or members of the immediate family of the owner of the place of business:

**P02** (1) Who during a period of five years immediately preceding the acts described in subdivision (2) of this section has offered himself and has been accepted on repeated occasions to two or more employers at whose places of business a strike or lockout was currently in progress, for employment for the duration of such strike or lockout for the purpose of replacing an employee or employees involved in such strike or lockout, and

**P03** (2) Who currently offers himself to an employer at whose place of business a strike or lockout is presently in progress for employment for the purpose of replacing an employee or employees involved in such strike or lockout.

**P04** As used in this section:
(a) “Repeated occasions” means on three or more occasions (exclusive of any current offer for employment in connection with a current strike or lockout).

**P05** (b) “Employment for the duration of such strike or lockout” includes employment for all or part of the duration of such strike or lockout; and, in connection therewith, includes services during all or part of such strike or lockout which began no more than one month prior to the initiation thereof, or, in the alternative, which concluded not later than one month after the termination of such strike or lockout.

**P06** (c) “Employment” means services for an employer, whether compensated by wages, salary, or any other consideration not limited to the foregoing and whether secured, arranged or paid for by an employer or any other person, partnership, firm, corporation, association or other entity.

**P07** (d) “Supervisorial personnel” means those employees who have the authority to hire, fire, reward, or discipline other employees of the employer, or who have a history of having had the authority to effectively recommend such action.
-/

/-!
## Choices made where the text is open

- P01 exclusion: "other than supervisorial personnel who have been in the employ of the employer before ... or members of the immediate family". I read it as (supervisorial AND employed before the strike) OR owner's family. It could instead exclude all supervisorial personnel. Please confirm.
- "Repeated occasions to two or more employers" (P02, P04): I read it as at least three qualifying occasions in total, with at least two distinct employers among them. It could mean three occasions at each of two employers.
- "Five years immediately preceding the acts" is measured as 1826 days before the current offer, as the header says.
- P05 ("all or part of the duration", plus one month before or after) is taken as the single flag forAllOrPartOfDuration on each past occasion; the one-month margin is not computed.
- P05 says the period "began no more than one month prior to the initiation thereof" which is hard to parse; I left its application to that flag.
- A past occasion counts only if all five of its flags hold.
-/

/-!
## Points a checker marked as unclear or missing

- The five-year window is counted as 1826 days. A five-year span that contains two leap days is 1827 days, so the boundary could fairly be one day longer.
- The P01 exclusion is read as (supervisorial AND employed before the strike) OR owner's immediate family. That matches the grammar.
- P05's one-month-before/after rule for 'duration' is collapsed into the single Bool forAllOrPartOfDuration.
-/

namespace CaliforniaLaw.LAB.S1133

/-- One past occasion on which the person offered to work for an employer during a strike or lockout (P02, P04, P05). -/
structure Occasion where
  /-- Days before the current offer that this occasion took place (P02: must fall within the five years immediately preceding; count 5 years as 1826 days). -/
  daysBeforeCurrentOffer : Nat := 0
  /-- Identifier of the employer; equal numbers mean the same employer (P02: two or more employers). -/
  employerId : Nat := 0
  /-- A strike or lockout was currently in progress at that employer's place of business (P02). -/
  strikeOrLockoutInProgress : Bool := false
  /-- The person offered and was accepted for employment (P02). -/
  offeredAndAccepted : Bool := false
  /-- The employment was for the purpose of replacing an employee involved in that strike or lockout (P02). -/
  forPurposeOfReplacing : Bool := false
  /-- The employment was for all or part of the strike or lockout, including services starting up to one month before or ending up to one month after it (P05). -/
  forAllOrPartOfDuration : Bool := false
  deriving DecidableEq, Repr

/-- The person being classified and the current offer. -/
structure Case where
  /-- The person was employed by the employer before the strike or lockout began (P01). -/
  employedBeforeStrike : Bool := false
  /-- The person has authority to hire, fire, reward or discipline other employees (P07). -/
  hasSupervisoryAuthority : Bool := false
  /-- The person has a history of having had authority to effectively recommend such action (P07). -/
  historyOfEffectiveRecommendation : Bool := false
  /-- The person is a member of the immediate family of the owner of the place of business (P01). -/
  immediateFamilyOfOwner : Bool := false
  /-- Past occasions of offering for work during strikes or lockouts, excluding the current offer (P02, P04). -/
  pastOccasions : List Occasion := []
  /-- A strike or lockout is presently in progress at the place of business to which the person now offers himself (P03). -/
  currentStrikeInProgress : Bool := false
  /-- The person currently offers for employment (services for any consideration, paid by anyone, P06) to that employer (P03). -/
  currentOfferMade : Bool := false
  /-- The current offer is for the purpose of replacing an employee involved in the strike or lockout (P03). -/
  currentOfferToReplace : Bool := false
  deriving DecidableEq, Repr

/- "'Supervisorial personnel' means those employees who have the authority to hire, fire, reward, or
   discipline other employees of the employer, or who have a history of having had the authority to
   effectively recommend such action." -/
def isSupervisorial (c : Case) : Bool :=
  c.hasSupervisoryAuthority || c.historyOfEffectiveRecommendation

/- "any person other than supervisorial personnel who have been in the employ of the employer before the
   commencement of the strike or lockout or members of the immediate family of the owner"
   Reading: the exclusion covers (supervisorial AND employed before the strike) OR owner's family. -/
def excluded (c : Case) : Bool :=
  (isSupervisorial c && c.employedBeforeStrike) || c.immediateFamilyOfOwner

/- "(1) Who during a period of five years immediately preceding ... has offered himself and has been
   accepted ... to ... employers at whose places of business a strike or lockout was currently in
   progress, for employment for the duration of such strike or lockout for the purpose of replacing an
   employee ... involved in such strike or lockout" with (b) "all or part of the duration". -/
def qualifies (o : Occasion) : Bool :=
  decide (o.daysBeforeCurrentOffer ≤ 1826) && o.strikeOrLockoutInProgress && o.offeredAndAccepted
    && o.forPurposeOfReplacing && o.forAllOrPartOfDuration

def qualifyingOccasions (c : Case) : List Occasion :=
  c.pastOccasions.filter qualifies

/-- Number of distinct employers among a list of occasions. -/
def distinctEmployers (os : List Occasion) : Nat :=
  (os.foldl (fun (acc : List Nat) o => if acc.contains o.employerId then acc else o.employerId :: acc) []).length

/-- Whether the person is a "professional strikebreaker" under this section: not excluded supervisorial personnel employed before the strike or owner's family, has on three or more past occasions (within five years, at two or more employers) been accepted for work to replace strikers, and currently so offers. 1 = yes, 0 = no. Does NOT cover whether any employer has used such a person. -/
/- "'Repeated occasions' means on three or more occasions (exclusive of any current offer ...)."
   "(2) Who currently offers himself to an employer at whose place of business a strike or lockout is
   presently in progress for employment for the purpose of replacing an employee ..."
   Reading: at least 3 qualifying occasions in total, spread across at least 2 distinct employers. -/
def isProfessionalStrikebreaker (c : Case) : Nat :=
  if !excluded c
      && decide ((qualifyingOccasions c).length ≥ 3)
      && decide (distinctEmployers (qualifyingOccasions c) ≥ 2)
      && c.currentStrikeInProgress && c.currentOfferMade && c.currentOfferToReplace then 1 else 0

def occ (days emp : Nat) : Occasion :=
  { daysBeforeCurrentOffer := days, employerId := emp, strikeOrLockoutInProgress := true,
    offeredAndAccepted := true, forPurposeOfReplacing := true, forAllOrPartOfDuration := true }

def sb : Case :=
  { pastOccasions := [occ 10 1, occ 20 1, occ 30 2], currentStrikeInProgress := true,
    currentOfferMade := true, currentOfferToReplace := true }

#guard isProfessionalStrikebreaker sb == 1
#guard isProfessionalStrikebreaker { sb with pastOccasions := [occ 10 1, occ 20 2] } == 0
#guard isProfessionalStrikebreaker { sb with pastOccasions := [occ 10 1, occ 20 1, occ 30 1] } == 0
#guard isProfessionalStrikebreaker { sb with pastOccasions := [occ 10 1, occ 20 1, occ 1826 2] } == 1
#guard isProfessionalStrikebreaker { sb with pastOccasions := [occ 10 1, occ 20 1, occ 1827 2] } == 0
#guard isProfessionalStrikebreaker { sb with pastOccasions := [occ 10 1, occ 20 1, { occ 30 2 with offeredAndAccepted := false }] } == 0
#guard isProfessionalStrikebreaker { sb with currentOfferMade := false } == 0
#guard isProfessionalStrikebreaker { sb with currentStrikeInProgress := false } == 0
#guard isProfessionalStrikebreaker { sb with currentOfferToReplace := false } == 0
#guard isProfessionalStrikebreaker { sb with immediateFamilyOfOwner := true } == 0
#guard isProfessionalStrikebreaker { sb with hasSupervisoryAuthority := true, employedBeforeStrike := true } == 0
#guard isProfessionalStrikebreaker { sb with hasSupervisoryAuthority := true } == 1
#guard isProfessionalStrikebreaker { sb with employedBeforeStrike := true } == 1

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- three occasions, three employers, current offer (P02 P03 P04): all elements
#guard (isProfessionalStrikebreaker {pastOccasions := [{daysBeforeCurrentOffer := 100, employerId := 1, strikeOrLockoutInProgress := true, offeredAndAccepted := true, forPurposeOfReplacing := true, forAllOrPartOfDuration := true}, {daysBeforeCurrentOffer := 200, employerId := 2, strikeOrLockoutInProgress := true, offeredAndAccepted := true, forPurposeOfReplacing := true, forAllOrPartOfDuration := true}, {daysBeforeCurrentOffer := 300, employerId := 3, strikeOrLockoutInProgress := true, offeredAndAccepted := true, forPurposeOfReplacing := true, forAllOrPartOfDuration := true}], currentStrikeInProgress := true, currentOfferMade := true, currentOfferToReplace := true} == 1)

-- only two past occasions (P04): repeated occasions means three or more
#guard (isProfessionalStrikebreaker {pastOccasions := [{daysBeforeCurrentOffer := 100, employerId := 1, strikeOrLockoutInProgress := true, offeredAndAccepted := true, forPurposeOfReplacing := true, forAllOrPartOfDuration := true}, {daysBeforeCurrentOffer := 200, employerId := 2, strikeOrLockoutInProgress := true, offeredAndAccepted := true, forPurposeOfReplacing := true, forAllOrPartOfDuration := true}], currentStrikeInProgress := true, currentOfferMade := true, currentOfferToReplace := true} == 0)

-- three occasions, one employer (P02): two or more employers needed
#guard (isProfessionalStrikebreaker {pastOccasions := [{daysBeforeCurrentOffer := 100, employerId := 1, strikeOrLockoutInProgress := true, offeredAndAccepted := true, forPurposeOfReplacing := true, forAllOrPartOfDuration := true}, {daysBeforeCurrentOffer := 200, employerId := 1, strikeOrLockoutInProgress := true, offeredAndAccepted := true, forPurposeOfReplacing := true, forAllOrPartOfDuration := true}, {daysBeforeCurrentOffer := 300, employerId := 1, strikeOrLockoutInProgress := true, offeredAndAccepted := true, forPurposeOfReplacing := true, forAllOrPartOfDuration := true}], currentStrikeInProgress := true, currentOfferMade := true, currentOfferToReplace := true} == 0)

-- three occasions, two employers (P02): two employers suffice
#guard (isProfessionalStrikebreaker {pastOccasions := [{daysBeforeCurrentOffer := 100, employerId := 1, strikeOrLockoutInProgress := true, offeredAndAccepted := true, forPurposeOfReplacing := true, forAllOrPartOfDuration := true}, {daysBeforeCurrentOffer := 200, employerId := 1, strikeOrLockoutInProgress := true, offeredAndAccepted := true, forPurposeOfReplacing := true, forAllOrPartOfDuration := true}, {daysBeforeCurrentOffer := 300, employerId := 2, strikeOrLockoutInProgress := true, offeredAndAccepted := true, forPurposeOfReplacing := true, forAllOrPartOfDuration := true}], currentStrikeInProgress := true, currentOfferMade := true, currentOfferToReplace := true} == 1)

-- one occasion at 1827 days (P02): outside five years leaves two
#guard (isProfessionalStrikebreaker {pastOccasions := [{daysBeforeCurrentOffer := 100, employerId := 1, strikeOrLockoutInProgress := true, offeredAndAccepted := true, forPurposeOfReplacing := true, forAllOrPartOfDuration := true}, {daysBeforeCurrentOffer := 200, employerId := 2, strikeOrLockoutInProgress := true, offeredAndAccepted := true, forPurposeOfReplacing := true, forAllOrPartOfDuration := true}, {daysBeforeCurrentOffer := 1827, employerId := 3, strikeOrLockoutInProgress := true, offeredAndAccepted := true, forPurposeOfReplacing := true, forAllOrPartOfDuration := true}], currentStrikeInProgress := true, currentOfferMade := true, currentOfferToReplace := true} == 0)

-- one occasion at 1826 days (P02): within five years
#guard (isProfessionalStrikebreaker {pastOccasions := [{daysBeforeCurrentOffer := 100, employerId := 1, strikeOrLockoutInProgress := true, offeredAndAccepted := true, forPurposeOfReplacing := true, forAllOrPartOfDuration := true}, {daysBeforeCurrentOffer := 200, employerId := 2, strikeOrLockoutInProgress := true, offeredAndAccepted := true, forPurposeOfReplacing := true, forAllOrPartOfDuration := true}, {daysBeforeCurrentOffer := 1826, employerId := 3, strikeOrLockoutInProgress := true, offeredAndAccepted := true, forPurposeOfReplacing := true, forAllOrPartOfDuration := true}], currentStrikeInProgress := true, currentOfferMade := true, currentOfferToReplace := true} == 1)

-- one occasion not accepted (P02): must be offered and accepted
#guard (isProfessionalStrikebreaker {pastOccasions := [{daysBeforeCurrentOffer := 100, employerId := 1, strikeOrLockoutInProgress := true, offeredAndAccepted := true, forPurposeOfReplacing := true, forAllOrPartOfDuration := true}, {daysBeforeCurrentOffer := 200, employerId := 2, strikeOrLockoutInProgress := true, offeredAndAccepted := true, forPurposeOfReplacing := true, forAllOrPartOfDuration := true}, {daysBeforeCurrentOffer := 300, employerId := 3, strikeOrLockoutInProgress := true, forPurposeOfReplacing := true, forAllOrPartOfDuration := true}], currentStrikeInProgress := true, currentOfferMade := true, currentOfferToReplace := true} == 0)

-- one occasion with no strike in progress (P02): strike must be in progress
#guard (isProfessionalStrikebreaker {pastOccasions := [{daysBeforeCurrentOffer := 100, employerId := 1, strikeOrLockoutInProgress := true, offeredAndAccepted := true, forPurposeOfReplacing := true, forAllOrPartOfDuration := true}, {daysBeforeCurrentOffer := 200, employerId := 2, strikeOrLockoutInProgress := true, offeredAndAccepted := true, forPurposeOfReplacing := true, forAllOrPartOfDuration := true}, {daysBeforeCurrentOffer := 300, employerId := 3, offeredAndAccepted := true, forPurposeOfReplacing := true, forAllOrPartOfDuration := true}], currentStrikeInProgress := true, currentOfferMade := true, currentOfferToReplace := true} == 0)

-- one occasion not for duration (P02 P05): must be for all or part of duration
#guard (isProfessionalStrikebreaker {pastOccasions := [{daysBeforeCurrentOffer := 100, employerId := 1, strikeOrLockoutInProgress := true, offeredAndAccepted := true, forPurposeOfReplacing := true, forAllOrPartOfDuration := true}, {daysBeforeCurrentOffer := 200, employerId := 2, strikeOrLockoutInProgress := true, offeredAndAccepted := true, forPurposeOfReplacing := true, forAllOrPartOfDuration := true}, {daysBeforeCurrentOffer := 300, employerId := 3, strikeOrLockoutInProgress := true, offeredAndAccepted := true, forPurposeOfReplacing := true}], currentStrikeInProgress := true, currentOfferMade := true, currentOfferToReplace := true} == 0)

-- four occasions, one not for replacing (P02 P04): three qualifying remain
#guard (isProfessionalStrikebreaker {pastOccasions := [{daysBeforeCurrentOffer := 100, employerId := 1, strikeOrLockoutInProgress := true, offeredAndAccepted := true, forPurposeOfReplacing := true, forAllOrPartOfDuration := true}, {daysBeforeCurrentOffer := 200, employerId := 2, strikeOrLockoutInProgress := true, offeredAndAccepted := true, forPurposeOfReplacing := true, forAllOrPartOfDuration := true}, {daysBeforeCurrentOffer := 300, employerId := 3, strikeOrLockoutInProgress := true, offeredAndAccepted := true, forPurposeOfReplacing := true, forAllOrPartOfDuration := true}, {daysBeforeCurrentOffer := 400, employerId := 4, strikeOrLockoutInProgress := true, offeredAndAccepted := true, forAllOrPartOfDuration := true}], currentStrikeInProgress := true, currentOfferMade := true, currentOfferToReplace := true} == 1)

-- three good at one employer, bad one at another (P02): employer 2 occasion was not accepted, so only one employer
#guard (isProfessionalStrikebreaker {pastOccasions := [{daysBeforeCurrentOffer := 100, employerId := 1, strikeOrLockoutInProgress := true, offeredAndAccepted := true, forPurposeOfReplacing := true, forAllOrPartOfDuration := true}, {daysBeforeCurrentOffer := 200, employerId := 1, strikeOrLockoutInProgress := true, offeredAndAccepted := true, forPurposeOfReplacing := true, forAllOrPartOfDuration := true}, {daysBeforeCurrentOffer := 300, employerId := 1, strikeOrLockoutInProgress := true, offeredAndAccepted := true, forPurposeOfReplacing := true, forAllOrPartOfDuration := true}, {daysBeforeCurrentOffer := 400, employerId := 2, strikeOrLockoutInProgress := true, forPurposeOfReplacing := true, forAllOrPartOfDuration := true}], currentStrikeInProgress := true, currentOfferMade := true, currentOfferToReplace := true} == 0)

-- no current strike (P03): strike must presently be in progress
#guard (isProfessionalStrikebreaker {pastOccasions := [{daysBeforeCurrentOffer := 100, employerId := 1, strikeOrLockoutInProgress := true, offeredAndAccepted := true, forPurposeOfReplacing := true, forAllOrPartOfDuration := true}, {daysBeforeCurrentOffer := 200, employerId := 2, strikeOrLockoutInProgress := true, offeredAndAccepted := true, forPurposeOfReplacing := true, forAllOrPartOfDuration := true}, {daysBeforeCurrentOffer := 300, employerId := 3, strikeOrLockoutInProgress := true, offeredAndAccepted := true, forPurposeOfReplacing := true, forAllOrPartOfDuration := true}], currentOfferMade := true, currentOfferToReplace := true} == 0)

-- no current offer (P03): must currently offer himself
#guard (isProfessionalStrikebreaker {pastOccasions := [{daysBeforeCurrentOffer := 100, employerId := 1, strikeOrLockoutInProgress := true, offeredAndAccepted := true, forPurposeOfReplacing := true, forAllOrPartOfDuration := true}, {daysBeforeCurrentOffer := 200, employerId := 2, strikeOrLockoutInProgress := true, offeredAndAccepted := true, forPurposeOfReplacing := true, forAllOrPartOfDuration := true}, {daysBeforeCurrentOffer := 300, employerId := 3, strikeOrLockoutInProgress := true, offeredAndAccepted := true, forPurposeOfReplacing := true, forAllOrPartOfDuration := true}], currentStrikeInProgress := true, currentOfferToReplace := true} == 0)

-- current offer not to replace (P03): current offer must be to replace
#guard (isProfessionalStrikebreaker {pastOccasions := [{daysBeforeCurrentOffer := 100, employerId := 1, strikeOrLockoutInProgress := true, offeredAndAccepted := true, forPurposeOfReplacing := true, forAllOrPartOfDuration := true}, {daysBeforeCurrentOffer := 200, employerId := 2, strikeOrLockoutInProgress := true, offeredAndAccepted := true, forPurposeOfReplacing := true, forAllOrPartOfDuration := true}, {daysBeforeCurrentOffer := 300, employerId := 3, strikeOrLockoutInProgress := true, offeredAndAccepted := true, forPurposeOfReplacing := true, forAllOrPartOfDuration := true}], currentStrikeInProgress := true, currentOfferMade := true} == 0)

-- immediate family of owner (P01): excluded
#guard (isProfessionalStrikebreaker {immediateFamilyOfOwner := true, pastOccasions := [{daysBeforeCurrentOffer := 100, employerId := 1, strikeOrLockoutInProgress := true, offeredAndAccepted := true, forPurposeOfReplacing := true, forAllOrPartOfDuration := true}, {daysBeforeCurrentOffer := 200, employerId := 2, strikeOrLockoutInProgress := true, offeredAndAccepted := true, forPurposeOfReplacing := true, forAllOrPartOfDuration := true}, {daysBeforeCurrentOffer := 300, employerId := 3, strikeOrLockoutInProgress := true, offeredAndAccepted := true, forPurposeOfReplacing := true, forAllOrPartOfDuration := true}], currentStrikeInProgress := true, currentOfferMade := true, currentOfferToReplace := true} == 0)

-- supervisor employed before strike (P01 P07): excluded supervisorial personnel
#guard (isProfessionalStrikebreaker {employedBeforeStrike := true, hasSupervisoryAuthority := true, pastOccasions := [{daysBeforeCurrentOffer := 100, employerId := 1, strikeOrLockoutInProgress := true, offeredAndAccepted := true, forPurposeOfReplacing := true, forAllOrPartOfDuration := true}, {daysBeforeCurrentOffer := 200, employerId := 2, strikeOrLockoutInProgress := true, offeredAndAccepted := true, forPurposeOfReplacing := true, forAllOrPartOfDuration := true}, {daysBeforeCurrentOffer := 300, employerId := 3, strikeOrLockoutInProgress := true, offeredAndAccepted := true, forPurposeOfReplacing := true, forAllOrPartOfDuration := true}], currentStrikeInProgress := true, currentOfferMade := true, currentOfferToReplace := true} == 0)

-- history of recommendation, employed before (P01 P07): supervisorial by history
#guard (isProfessionalStrikebreaker {employedBeforeStrike := true, historyOfEffectiveRecommendation := true, pastOccasions := [{daysBeforeCurrentOffer := 100, employerId := 1, strikeOrLockoutInProgress := true, offeredAndAccepted := true, forPurposeOfReplacing := true, forAllOrPartOfDuration := true}, {daysBeforeCurrentOffer := 200, employerId := 2, strikeOrLockoutInProgress := true, offeredAndAccepted := true, forPurposeOfReplacing := true, forAllOrPartOfDuration := true}, {daysBeforeCurrentOffer := 300, employerId := 3, strikeOrLockoutInProgress := true, offeredAndAccepted := true, forPurposeOfReplacing := true, forAllOrPartOfDuration := true}], currentStrikeInProgress := true, currentOfferMade := true, currentOfferToReplace := true} == 0)

-- supervisor not employed before strike (P01): exclusion needs prior employment
#guard (isProfessionalStrikebreaker {hasSupervisoryAuthority := true, pastOccasions := [{daysBeforeCurrentOffer := 100, employerId := 1, strikeOrLockoutInProgress := true, offeredAndAccepted := true, forPurposeOfReplacing := true, forAllOrPartOfDuration := true}, {daysBeforeCurrentOffer := 200, employerId := 2, strikeOrLockoutInProgress := true, offeredAndAccepted := true, forPurposeOfReplacing := true, forAllOrPartOfDuration := true}, {daysBeforeCurrentOffer := 300, employerId := 3, strikeOrLockoutInProgress := true, offeredAndAccepted := true, forPurposeOfReplacing := true, forAllOrPartOfDuration := true}], currentStrikeInProgress := true, currentOfferMade := true, currentOfferToReplace := true} == 1)

-- employed before but not supervisor (P01): exclusion needs supervisorial status
#guard (isProfessionalStrikebreaker {employedBeforeStrike := true, pastOccasions := [{daysBeforeCurrentOffer := 100, employerId := 1, strikeOrLockoutInProgress := true, offeredAndAccepted := true, forPurposeOfReplacing := true, forAllOrPartOfDuration := true}, {daysBeforeCurrentOffer := 200, employerId := 2, strikeOrLockoutInProgress := true, offeredAndAccepted := true, forPurposeOfReplacing := true, forAllOrPartOfDuration := true}, {daysBeforeCurrentOffer := 300, employerId := 3, strikeOrLockoutInProgress := true, offeredAndAccepted := true, forPurposeOfReplacing := true, forAllOrPartOfDuration := true}], currentStrikeInProgress := true, currentOfferMade := true, currentOfferToReplace := true} == 1)

end CaliforniaLaw.LAB.S1133

/-!
# Code of Civil Procedure § 416.20

Status: **passed**

## The law

Stats. 1977, Ch. 235. In force from between 1977-01-01 and 1979-01-01 (exact day not in files).

**P01** A summons may be served on a corporation that has forfeited its charter or right to do business, or has dissolved, by delivering a copy of the summons and of the complaint:

**P02** (a) To a person who is a trustee of the corporation and of its stockholders or members; or

**P03** (b) When authorized by any provision in Sections 2011 or 2114 of the Corporations Code (or Sections 3301 to 3303, inclusive, or Sections 6500 to 6504, inclusive, of the Corporations Code as in effect on December 31, 1976, with respect to corporations to which they remain
applicable), as provided by such provision.
-/

/-!
## Choices made where the text is open

- P02: "a person who is a trustee of the corporation and of its stockholders or members": whether this means one person holding both roles, or any trustee, is left to a court. I took the header fact as given.
- P03: Whether a delivery is "authorized" by the listed Corporations Code sections is decided outside this section; taken as a given fact.
- P01: "may be served" is read as permissive; other methods of service outside this section are not excluded.
-/

namespace CaliforniaLaw.CCP.S416_20

/-- Facts about delivery of summons to a defunct corporation. -/
structure Case where
  /-- The corporation has forfeited its charter or right to do business, or has dissolved (P01). -/
  corpDefunct : Bool := true
  /-- A copy of both the summons and the complaint was delivered (P01). -/
  deliveredSummonsAndComplaint : Bool := true
  /-- Delivered to a person who is a trustee of the corporation and of its stockholders or members (P02). -/
  toTrustee : Bool := false
  /-- Delivered in a manner authorized by Corporations Code 2011 or 2114 (or the 1976 sections 3301-3303, 6500-6504 where still applicable), as that provision provides (P03). -/
  authorizedByCorpCodeProvision : Bool := false
  deriving DecidableEq, Repr

/-- Whether service of the summons on the corporation is valid under this section (true = yes) (P01-P03). Does NOT cover other methods of service outside this section. -/
-- P01: "A summons may be served on a corporation that has forfeited its charter or right to do
-- business, or has dissolved, by delivering a copy of the summons and of the complaint:"
-- P02: "(a) To a person who is a trustee of the corporation and of its stockholders or members; or"
-- P03: "(b) When authorized by any provision in Sections 2011 or 2114 of the Corporations Code
-- (or ...), as provided by such provision."
def serviceValid (c : Case) : Bool :=
  c.corpDefunct && c.deliveredSummonsAndComplaint
    && (c.toTrustee || c.authorizedByCorpCodeProvision)

#guard serviceValid {} = false
#guard serviceValid { toTrustee := true } = true
#guard serviceValid { authorizedByCorpCodeProvision := true } = true
#guard serviceValid { toTrustee := true, authorizedByCorpCodeProvision := true } = true
#guard serviceValid { toTrustee := true, corpDefunct := false } = false
#guard serviceValid { toTrustee := true, deliveredSummonsAndComplaint := false } = false
#guard serviceValid { authorizedByCorpCodeProvision := true, corpDefunct := false } = false
#guard serviceValid { authorizedByCorpCodeProvision := true, deliveredSummonsAndComplaint := false } = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- no method used (P01): must be to trustee or as authorized
#guard (serviceValid {} == false)

-- to trustee (P01 P02): (a)
#guard (serviceValid {toTrustee := true} == true)

-- authorized by Corp Code (P01 P03): (b)
#guard (serviceValid {authorizedByCorpCodeProvision := true} == true)

-- both methods (P02 P03): either suffices
#guard (serviceValid {toTrustee := true, authorizedByCorpCodeProvision := true} == true)

-- trustee, corporation not defunct (P01): section applies only to forfeited or dissolved corporations
#guard (serviceValid {corpDefunct := false, toTrustee := true} == false)

-- authorized, corporation not defunct (P01): section applies only to defunct corporations
#guard (serviceValid {corpDefunct := false, authorizedByCorpCodeProvision := true} == false)

-- trustee, complaint not delivered (P01): copy of summons and complaint required
#guard (serviceValid {deliveredSummonsAndComplaint := false, toTrustee := true} == false)

-- authorized, not delivered (P01): delivery required
#guard (serviceValid {deliveredSummonsAndComplaint := false, authorizedByCorpCodeProvision := true} == false)

-- not defunct and no method (P01): nothing met
#guard (serviceValid {corpDefunct := false} == false)

-- trustee explicit (P01 P02): (a) satisfied
#guard (serviceValid {corpDefunct := true, deliveredSummonsAndComplaint := true, toTrustee := true, authorizedByCorpCodeProvision := false} == true)

-- all false (P01): nothing met
#guard (serviceValid {corpDefunct := false, deliveredSummonsAndComplaint := false} == false)

-- both methods but not delivered (P01): delivery of copies required
#guard (serviceValid {deliveredSummonsAndComplaint := false, toTrustee := true, authorizedByCorpCodeProvision := true} == false)

end CaliforniaLaw.CCP.S416_20

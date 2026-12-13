/-!
# Code of Civil Procedure § 488.120

Status: **passed**

## The law

Stats. 1982, Ch. 1198, Sec. 50. In force from 1983-07-01.

**P01** In any case where property has been levied upon and, pursuant to a levy, a copy of the writ of attachment and a notice of attachment are required by statute to be posted or to be served on or mailed to the defendant or other person, failure to post, serve, or mail the copy of the writ and the notice does not affect the attachment lien created by the levy.
-/

/-!
## Choices made where the text is open

- When notice was given properly (noticeFailed false), or no statute required notice, is the lien "unaffected"? The section only speaks to failure of required notice, so I return true only when levied, notice required and notice failed; other cases return false meaning this section says nothing.
- Property not levied upon (levied = false): no lien is created by a levy, so whether the result should be true or false is not settled by the section.
-/

/-!
## Points a checker marked as unclear or missing

- P01 - when no notice was statutorily required, the section does not speak; the code still reports the lien unaffected, which is consistent with the section never taking a lien away.
- P01 - without a levy there is no 'attachment lien created by the levy'; code returns false, a fair reading.
-/

namespace CaliforniaLaw.CCP.S488_120

/-- Facts about a levy under a writ of attachment. -/
structure Case where
  /-- P01: property has been levied upon. -/
  levied : Bool := true
  /-- P01: a statute requires the copy of the writ and notice of attachment to be posted, served or mailed. -/
  noticeRequired : Bool := true
  /-- P01: the copy of the writ and notice were not posted, served or mailed as required. -/
  noticeFailed : Bool := false
  deriving DecidableEq, Repr

/-- Whether the attachment lien created by the levy remains in effect despite the notice facts (P01).
Does NOT cover other defects in the levy or other remedies for failure to give notice. -/
/- P01: "In any case where property has been levied upon and, pursuant to a levy, a copy of the writ of attachment and a notice of attachment are required
   by statute to be posted or to be served on or mailed to the defendant or other person, failure to post, serve, or mail the copy of the writ and the notice
   does not affect the attachment lien created by the levy."
   Plainest reading: if there was a levy, the notice facts (required or not, failed or not) never take away the lien. Without a levy there is no lien
   created by a levy, so false. -/
def lienUnaffected (c : Case) : Bool :=
  c.levied

#guard lienUnaffected { levied := true, noticeRequired := true, noticeFailed := true } == true
#guard lienUnaffected { levied := true, noticeRequired := true, noticeFailed := false } == true
#guard lienUnaffected { levied := true, noticeRequired := false, noticeFailed := true } == true
#guard lienUnaffected { levied := true, noticeRequired := false, noticeFailed := false } == true
#guard lienUnaffected { levied := false, noticeRequired := true, noticeFailed := true } == false
#guard lienUnaffected { levied := false, noticeRequired := false, noticeFailed := false } == false
#guard lienUnaffected ({} : Case) == true
#guard lienUnaffected { noticeFailed := true } == true

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- notice given (P01): If even a failure to give notice leaves the lien unaffected, then giving notice properly leaves it unaffected too. The lien comes from the levy, not from the notice.
#guard (lienUnaffected {} == true)

-- notice failed (P01): failure to post, serve or mail does not affect the lien
#guard (lienUnaffected {noticeFailed := true} == true)

-- notice failed, all explicit (P01): failure does not affect the lien
#guard (lienUnaffected {levied := true, noticeRequired := true, noticeFailed := true} == true)

-- failure makes no difference (P01): The section says a failure makes no difference to the lien, so the result is the same whether or not the notice failed.
#guard (lienUnaffected {noticeFailed := true} == lienUnaffected {noticeFailed := false})

-- notice given, all explicit (P01): Property was levied on, notice was required, and notice was given. Nothing in the notice facts touches the lien the levy created.
#guard (lienUnaffected {levied := true, noticeRequired := true, noticeFailed := false} == true)

-- notice failed, decide form (P01): failure does not affect the lien
#guard (decide (lienUnaffected {noticeFailed := true} = true))

-- not required, not given (P01): When no notice is required, not giving one is no defect at all. If even a failure to give required notice cannot affect the lien, notice that was never required cannot affect it either.
#guard (lienUnaffected {noticeRequired := false, noticeFailed := true} == true)

-- not required, nothing failed (P01): Notice was not required and nothing failed, so no notice fact could touch the lien. The lien stands on the levy.
#guard (lienUnaffected {noticeRequired := false} == true)

-- required vs not required, failed (P01): A required notice that failed leaves the lien unaffected under the section. A situation with no requirement and no failure has no notice defect at all. Both come out the same: unaffected.
#guard (lienUnaffected {noticeRequired := true, noticeFailed := true} == lienUnaffected {noticeRequired := false, noticeFailed := false})

-- not negated (P01): lien stays
#guard (!(lienUnaffected {noticeFailed := true}) == false)

-- both outcomes true (P01): The lien is unaffected when notice failed, because the section says so. It is also unaffected when notice was given, so both are true.
#guard ((lienUnaffected {noticeFailed := true} && lienUnaffected {noticeFailed := false}) == true)

-- failed with levied explicit (P01): failure does not affect the lien
#guard (lienUnaffected {levied := true, noticeFailed := true} == true)

-- audit 1 case 0 (whole section): The section protects only a lien 'created by the levy.' With no levy, no such lien exists to remain in effect, so the section does not apply. The other side would point out that notice did not fail here, but that does not create a lien that never arose.
#guard (lienUnaffected { levied := false } == false)

end CaliforniaLaw.CCP.S488_120

/-!
# Code of Civil Procedure § 116.140

Status: **passed**

## The law

Stats. 1991, Ch. 915, Sec. 2 (SB 771, 1991-92 session). In force from 1992-01-01.

**P01** The following do not apply in small claims actions:

**P02** (a) Subdivision (a) of Section 1013 and subdivision (b) of Section 1005, on the extension of the time for taking action when notice is given by mail.

**P03** (b) Title 6.5 (commencing with Section 481.010) of Part 2, on the issuance of prejudgment attachments.
-/

/-!
## Points a checker marked as unclear or missing

- P02 excludes only subdivision (a) of 1013 and subdivision (b) of 1005. The model has no way to name other mail-extension provisions (other subdivisions, other service methods), but it also makes no claim about them, so nothing is answered wrongly.
-/

namespace CaliforniaLaw.CCP.S116_140

/-- The facts of one court action, for CCP 116.140 (P01-P03). -/
structure Case where
  /-- True if the action is a small claims action (P01). False if it is any other kind of civil action. -/
  isSmallClaimsAction : Bool := false
  deriving DecidableEq, Repr

/-- Whether this section removes the mail-notice time extension from the action (P01, P02):
    subdivision (a) of Section 1013 and subdivision (b) of Section 1005, which extend the time
    for taking action when notice is given by mail. `true` means this section says those
    provisions do NOT apply. `false` means this section does not exclude them; it does NOT say
    they do apply, nor how long any extension is. -/
-- P01: "The following do not apply in small claims actions:"
-- P02: "(a) Subdivision (a) of Section 1013 and subdivision (b) of Section 1005, on the
-- extension of the time for taking action when notice is given by mail."
def mailExtensionExcluded (c : Case) : Bool := c.isSmallClaimsAction

/-- Whether this section removes Title 6.5 (commencing with Section 481.010) of Part 2, on the
    issuance of prejudgment attachments, from the action (P01, P03). `true` means this section
    says those provisions do NOT apply, so no prejudgment attachment issues under that Title.
    `false` means this section does not exclude them; it does NOT say an attachment is
    available or should issue. -/
-- P01: "The following do not apply in small claims actions:"
-- P03: "(b) Title 6.5 (commencing with Section 481.010) of Part 2, on the issuance of
-- prejudgment attachments."
def prejudgmentAttachmentExcluded (c : Case) : Bool := c.isSmallClaimsAction

#guard mailExtensionExcluded { isSmallClaimsAction := true } = true
#guard mailExtensionExcluded { isSmallClaimsAction := false } = false
#guard prejudgmentAttachmentExcluded { isSmallClaimsAction := true } = true
#guard prejudgmentAttachmentExcluded { isSmallClaimsAction := false } = false
#guard mailExtensionExcluded {} = false
#guard prejudgmentAttachmentExcluded {} = false
#guard (mailExtensionExcluded { isSmallClaimsAction := true } && prejudgmentAttachmentExcluded { isSmallClaimsAction := true }) = true
#guard (mailExtensionExcluded { isSmallClaimsAction := false } || prejudgmentAttachmentExcluded { isSmallClaimsAction := false }) = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- small claims: mail extension excluded (P01 P02): P01+P02: CCP 1013(a) and 1005(b) do not apply in small claims actions
#guard (mailExtensionExcluded { isSmallClaimsAction := true } == true)

-- other civil action: mail extension not excluded (P01 P02): P01 limits the exclusion to small claims actions; this section says nothing excluding it elsewhere
#guard (mailExtensionExcluded { isSmallClaimsAction := false } == false)

-- default case (not small claims): mail extension not excluded (P01 P02): default isSmallClaimsAction is false, so the P01 exclusion does not reach it
#guard (mailExtensionExcluded ({} : Case) == false)

-- small claims: prejudgment attachment excluded (P01 P03): P01+P03: Title 6.5 on prejudgment attachments does not apply in small claims actions
#guard (prejudgmentAttachmentExcluded { isSmallClaimsAction := true } == true)

-- other civil action: prejudgment attachment not excluded (P01 P03): P01 limits the exclusion to small claims actions
#guard (prejudgmentAttachmentExcluded { isSmallClaimsAction := false } == false)

-- default case (not small claims): attachment not excluded (P01 P03): default isSmallClaimsAction is false
#guard (prejudgmentAttachmentExcluded ({} : Case) == false)

-- small claims: both exclusions apply together (P01 P02 P03): P01 lists both (a) and (b) as not applying in small claims actions; neither depends on the other
#guard ((mailExtensionExcluded { isSmallClaimsAction := true } && prejudgmentAttachmentExcluded { isSmallClaimsAction := true }) == true)

-- other civil action: neither exclusion applies (P01 P02 P03): outside small claims, P01 excludes neither item
#guard ((mailExtensionExcluded { isSmallClaimsAction := false } || prejudgmentAttachmentExcluded { isSmallClaimsAction := false }) == false)

-- both functions agree for small claims (P01 P02 P03): P01 applies one condition (small claims action) to both items
#guard (decide (mailExtensionExcluded { isSmallClaimsAction := true } = prejudgmentAttachmentExcluded { isSmallClaimsAction := true }))

-- both functions agree for other actions (P01 P02 P03): same single condition governs both items
#guard (decide (mailExtensionExcluded { isSmallClaimsAction := false } = prejudgmentAttachmentExcluded { isSmallClaimsAction := false }))

-- mail exclusion tracks small-claims flag exactly (P01 P02): the only fact deciding the P02 exclusion is whether the action is small claims
#guard ((mailExtensionExcluded { isSmallClaimsAction := true } != mailExtensionExcluded { isSmallClaimsAction := false }))

-- attachment exclusion tracks small-claims flag exactly (P01 P03): the only fact deciding the P03 exclusion is whether the action is small claims
#guard ((prejudgmentAttachmentExcluded { isSmallClaimsAction := true } != prejudgmentAttachmentExcluded { isSmallClaimsAction := false }))

end CaliforniaLaw.CCP.S116_140

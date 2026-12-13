/-!
# Code of Civil Procedure § 465

Status: **passed**

## The law

Stats. 1986, Ch. 953, Sec. 3. In force from between 1986-01-01 and 1988-01-01 (exact day not in files).

**P01** Except with leave of the court, all pleadings subsequent to the complaint, together with proof of service unless a summons need be issued, shall be filed with the clerk or judge, and copies thereof served upon the adverse party or his or her attorney.
-/

/-!
## Choices made where the text is open

- Does "unless a summons need be issued" excuse only the proof of service (my reading), or also the filing and service of copies?
- Does "except with leave of the court" excuse all requirements (my reading) or only some of them?
-/

/-!
## Points a checker marked as unclear or missing

- The code attaches 'unless a summons need be issued' only to proof of service, not to filing or service of copies. That is the natural grammatical reading.
-/

namespace CaliforniaLaw.CCP.S465

/-- Facts about filing and serving a pleading (CCP 465). -/
structure Case where
  /-- The paper is a pleading subsequent to the complaint (P01). -/
  subsequentToComplaint : Bool := true
  /-- The court granted leave excusing the filing and service requirements (P01). -/
  leaveOfCourt : Bool := false
  /-- The pleading was filed with the clerk or judge (P01). -/
  filedWithClerkOrJudge : Bool := false
  /-- A summons needs to be issued on the pleading (P01). -/
  summonsNeedBeIssued : Bool := false
  /-- Proof of service was filed with the pleading (P01). -/
  proofOfServiceFiled : Bool := false
  /-- Copies were served upon the adverse party or his or her attorney (P01). -/
  copiesServedOnAdverseParty : Bool := false
  deriving DecidableEq, Repr

/-- True if the pleading meets the filing and service requirements: it is not a pleading subsequent to the complaint, or leave of court was given, or it was filed with the clerk or judge, copies were served on the adverse party or attorney, and proof of service was filed unless a summons need be issued (P01). Does NOT cover timing. -/
-- "Except with leave of the court, all pleadings subsequent to the complaint, together with proof
-- of service unless a summons need be issued, shall be filed with the clerk or judge, and copies
-- thereof served upon the adverse party or his or her attorney."
-- "unless a summons need be issued" is read as attaching only to the proof of service.
def meetsFilingAndService (c : Case) : Bool :=
  !c.subsequentToComplaint || c.leaveOfCourt
    || (c.filedWithClerkOrJudge && c.copiesServedOnAdverseParty
        && (c.proofOfServiceFiled || c.summonsNeedBeIssued))

#guard meetsFilingAndService { subsequentToComplaint := false } = true
#guard meetsFilingAndService { leaveOfCourt := true } = true
#guard meetsFilingAndService { filedWithClerkOrJudge := true, copiesServedOnAdverseParty := true, proofOfServiceFiled := true } = true
#guard meetsFilingAndService { filedWithClerkOrJudge := true, copiesServedOnAdverseParty := true } = false
#guard meetsFilingAndService { filedWithClerkOrJudge := true, copiesServedOnAdverseParty := true, summonsNeedBeIssued := true } = true
#guard meetsFilingAndService { copiesServedOnAdverseParty := true, proofOfServiceFiled := true } = false
#guard meetsFilingAndService { filedWithClerkOrJudge := true, proofOfServiceFiled := true } = false
#guard meetsFilingAndService { summonsNeedBeIssued := true } = false
#guard meetsFilingAndService {} = false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- not subsequent pleading (P01): requirement applies only to pleadings subsequent to complaint
#guard (meetsFilingAndService {subsequentToComplaint := false} == true)

-- leave of court (P01): except with leave of the court
#guard (meetsFilingAndService {leaveOfCourt := true} == true)

-- leave, filed but not served (P01): leave excuses requirements
#guard (meetsFilingAndService {leaveOfCourt := true, filedWithClerkOrJudge := true} == true)

-- filed, served, proof (P01): all requirements met
#guard (meetsFilingAndService {filedWithClerkOrJudge := true, copiesServedOnAdverseParty := true, proofOfServiceFiled := true} == true)

-- filed, served, no proof, summons needed (P01): proof of service not required when summons need be issued
#guard (meetsFilingAndService {filedWithClerkOrJudge := true, copiesServedOnAdverseParty := true, summonsNeedBeIssued := true} == true)

-- filed, served, proof, summons needed (P01): all met
#guard (meetsFilingAndService {filedWithClerkOrJudge := true, copiesServedOnAdverseParty := true, proofOfServiceFiled := true, summonsNeedBeIssued := true} == true)

-- filed, served, no proof, no summons (P01): proof of service required
#guard (meetsFilingAndService {filedWithClerkOrJudge := true, copiesServedOnAdverseParty := true} == false)

-- not filed (P01): must be filed with clerk or judge
#guard (meetsFilingAndService {copiesServedOnAdverseParty := true, proofOfServiceFiled := true} == false)

-- not served (P01): copies must be served
#guard (meetsFilingAndService {filedWithClerkOrJudge := true, proofOfServiceFiled := true} == false)

-- nothing done (P01): subsequent pleading, no leave, nothing done
#guard (meetsFilingAndService {} == false)

-- summons needed, nothing else (P01): still must file and serve
#guard (meetsFilingAndService {summonsNeedBeIssued := true} == false)

-- filed only, summons needed (P01): copies must still be served
#guard (meetsFilingAndService {filedWithClerkOrJudge := true, summonsNeedBeIssued := true} == false)

end CaliforniaLaw.CCP.S465

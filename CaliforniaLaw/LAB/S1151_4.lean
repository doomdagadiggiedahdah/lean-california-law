/-!
# Labor Code § 1151.4

Status: **passed**

## The law

Stats. 1975, 3 Ex. Sess., Ch. 1. In force from between 1975-01-01 and 1977-01-01 (exact day not in files).

**P01** (a) Complaints, orders, and other process and papers of the board, its members, agents, or agency, may be served either personally or by registered mail or by telegraph, or by leaving a copy thereof at the principal office or place of business of the person required to be served.

**P02** The verified return by the individual so serving the same setting forth the manner of such service shall be proof of the same, and the return post office receipt or telegraph receipt therefor when registered and mailed or telegraphed as provided in this subdivision shall be proof of service of the same.

**P03** Witnesses summoned before the board, its members, agents, or agency, shall be paid the same fees and mileage that are paid witnesses in the courts of the state, and witnesses whose depositions are taken and the persons taking the same shall severally be entitled to the same fees as are paid for like services in the courts of the state.

**P04** (b) All process of any court to which application may be made under this part may be served in the county where the defendant or other person required to be served resides or may be found.
-/

/-!
## Choices made where the text is open

- P04 says court process "may be served in the county" where the person resides or is found. I read this as the only proper county. Could it just be permission, with other counties allowed by other law?
- P02: a verified return is treated as proof of service whatever the method; I did not check that the method was an authorized one. Should a return showing an unauthorized method fail?
- P02: the receipt counts only when the method is registered mail or telegraph; a receipt with another method does not prove service.
- P01 "registered mail": the header does not distinguish registered from certified mail.
- Header gap: none for P03 (witness fees); it is not modelled.
- Verified return where the method used was not one listed in P01 ("other"): whether a return of unauthorized service "proves" service is not clear.
- serviceProved for papers that are not board papers: P02 speaks only of board service.
- courtProcessCountyProper when the paper is not court process: the section says nothing.
-/

/-!
## Points a checker marked as unclear or missing

- P02's 'verified return by the individual so serving' arguably refers to service made by one of the P01 methods. serviceProved accepts a verified return even when the method is 'other'. It only says service is proved, not that it was valid, and validity is checked separately by boardServiceMethodAuthorized.
- Witness fees and mileage (P03) are not modeled.
-/

namespace CaliforniaLaw.LAB.S1151_4

/-- How a paper was served (P01). -/
inductive ServiceMethod where
  | personal
  | registeredMail
  | telegraph
  /-- Copy left at the principal office or place of business of the person to be served. -/
  | leftAtPrincipalOffice
  | other
  deriving DecidableEq, Repr

/-- Facts about service (LAB 1151.4). -/
structure Case where
  /-- The paper is a complaint, order or other process or paper of the board, its members, agents or agency (P01). -/
  isBoardPaper : Bool := true
  /-- The method of service used (P01). -/
  method : ServiceMethod := ServiceMethod.other
  /-- There is a verified return by the individual who served, stating the manner of service (P02). -/
  hasVerifiedReturn : Bool := false
  /-- There is a return post office receipt (registered mail) or telegraph receipt (P02). -/
  hasPostOrTelegraphReceipt : Bool := false
  /-- The paper is process of a court to which application is made under this part (P04). -/
  isCourtProcess : Bool := false
  /-- The service is made in the county where the defendant or person to be served resides or may be found (P04). -/
  servedInCountyWhereResidesOrFound : Bool := false
  deriving DecidableEq, Repr

/-- Whether the method used is an authorized way to serve a board paper (P01). Returns false for
non-board papers. Does NOT cover court process. -/
-- Law (a): "may be served either personally or by registered mail or by telegraph, or by leaving a copy thereof at the principal office or place of business of the person required to be served."
def boardServiceMethodAuthorized (c : Case) : Bool :=
  c.isBoardPaper &&
    (c.method == ServiceMethod.personal || c.method == ServiceMethod.registeredMail
      || c.method == ServiceMethod.telegraph || c.method == ServiceMethod.leftAtPrincipalOffice)

/-- Whether service of the board paper is proved by the documents on hand: verified return, or the
receipt when sent by registered mail or telegraph (P02). -/
-- Law (a): "The verified return by the individual so serving ... shall be proof of the same, and the return post office receipt or telegraph receipt therefor when registered and mailed or telegraphed ... shall be proof of service".
-- Plainest reading: the documents alone prove service; the method is not rechecked here.
def serviceProved (c : Case) : Bool :=
  c.isBoardPaper &&
    (c.hasVerifiedReturn
      || ((c.method == ServiceMethod.registeredMail || c.method == ServiceMethod.telegraph)
          && c.hasPostOrTelegraphReceipt))

/-- Whether service of court process is authorized in the county where it was made (P04). -/
-- Law (b): "All process of any court ... may be served in the county where the defendant or other person required to be served resides or may be found."
def courtProcessCountyProper (c : Case) : Bool :=
  c.isCourtProcess && c.servedInCountyWhereResidesOrFound

#guard boardServiceMethodAuthorized { method := ServiceMethod.personal }
#guard boardServiceMethodAuthorized { method := ServiceMethod.registeredMail }
#guard boardServiceMethodAuthorized { method := ServiceMethod.telegraph }
#guard boardServiceMethodAuthorized { method := ServiceMethod.leftAtPrincipalOffice }
#guard !(boardServiceMethodAuthorized { method := ServiceMethod.other })
#guard !(boardServiceMethodAuthorized { isBoardPaper := false, method := ServiceMethod.personal })
#guard serviceProved { hasVerifiedReturn := true }
#guard serviceProved { method := ServiceMethod.registeredMail, hasPostOrTelegraphReceipt := true }
#guard serviceProved { method := ServiceMethod.telegraph, hasPostOrTelegraphReceipt := true }
#guard !(serviceProved { method := ServiceMethod.personal, hasPostOrTelegraphReceipt := true })
#guard !(serviceProved { method := ServiceMethod.registeredMail })
#guard !(serviceProved { isBoardPaper := false, hasVerifiedReturn := true })
#guard courtProcessCountyProper { isCourtProcess := true, servedInCountyWhereResidesOrFound := true }
#guard !(courtProcessCountyProper { isCourtProcess := true })
#guard !(courtProcessCountyProper { servedInCountyWhereResidesOrFound := true })

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- personal service of board paper (P01): personally
#guard (boardServiceMethodAuthorized {method := ServiceMethod.personal} == true)

-- registered mail (P01): by registered mail
#guard (boardServiceMethodAuthorized {method := ServiceMethod.registeredMail} == true)

-- telegraph (P01): by telegraph
#guard (boardServiceMethodAuthorized {method := ServiceMethod.telegraph} == true)

-- left at principal office (P01): leaving a copy at principal office or place of business
#guard (boardServiceMethodAuthorized {method := ServiceMethod.leftAtPrincipalOffice} == true)

-- other method (P01): not a listed method
#guard (boardServiceMethodAuthorized {method := ServiceMethod.other} == false)

-- not a board paper (P01): function is false for non-board papers
#guard (boardServiceMethodAuthorized {isBoardPaper := false, method := ServiceMethod.personal} == false)

-- personal with verified return (P02): verified return is proof
#guard (serviceProved {method := ServiceMethod.personal, hasVerifiedReturn := true} == true)

-- left at office with verified return (P02): verified return is proof
#guard (serviceProved {method := ServiceMethod.leftAtPrincipalOffice, hasVerifiedReturn := true} == true)

-- registered mail with post office receipt (P02): return post office receipt when registered and mailed
#guard (serviceProved {method := ServiceMethod.registeredMail, hasPostOrTelegraphReceipt := true} == true)

-- telegraph with receipt (P02): telegraph receipt when telegraphed
#guard (serviceProved {method := ServiceMethod.telegraph, hasPostOrTelegraphReceipt := true} == true)

-- personal with only a receipt (P02): receipt is proof only when registered/mailed or telegraphed
#guard (serviceProved {method := ServiceMethod.personal, hasPostOrTelegraphReceipt := true} == false)

-- registered mail with no documents (P02): no return and no receipt
#guard (serviceProved {method := ServiceMethod.registeredMail} == false)

-- court process in county of residence (P04): may be served where defendant resides or may be found
#guard (courtProcessCountyProper {isCourtProcess := true, servedInCountyWhereResidesOrFound := true} == true)

-- court process elsewhere (P04): not the county the section authorizes
#guard (courtProcessCountyProper {isCourtProcess := true, servedInCountyWhereResidesOrFound := false} == false)

end CaliforniaLaw.LAB.S1151_4

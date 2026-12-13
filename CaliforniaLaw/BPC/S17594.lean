/-!
# Business and Professions Code § 17594

Status: **passed**

## The law

Stats. 2021, Ch. 615, Sec. 33 (AB 474, 2021-22 session). In force from 2023-01-01.

**P01** Any information regarding any California telephone number that appears on the “do not call” list in the possession of the Attorney General, whether obtained from the Federal Trade Commission or submitted to the Attorney General by a subscriber for inclusion in the “do not call” list, shall not be disclosed pursuant to a request made under Division 10 (commencing with Section 7920.000) of Title 1 of the Government Code and shall also be privileged under Section 1040 of the Evidence Code.

**P02** Notwithstanding the foregoing, nothing in this section prevents the Attorney General from providing a certificate stating whether a specific telephone number was on the “do not call” list that was effective on the specified date or range
of dates in response to:

**P03** (a) An inquiry from any law enforcement agency that is investigating, prosecuting, or responding to an allegation of a violation of this article.

**P04** (b) An inquiry from an individual who is investigating or litigating an alleged violation of this article and who seeks the certificate regarding the individual’s telephone number or to an inquiry from the person who is responding to the allegation.
-/

/-!
## Choices made where the text is open

- P02 "Notwithstanding the foregoing": if a Public Records Act request asks for a certificate, does P02 override the P01 withholding? I kept the two rules independent (withheld = listed number and records request), as the header describes; the certificate is not treated as "information on the list".
- P04 "who seeks the certificate regarding the individual's telephone number or to an inquiry from the person who is responding": I read "own number" as attaching only to the investigating or litigating individual, and the responding person as qualifying without that condition.
- P03: the law-enforcement inquiry has no own-number condition.
-/

/-!
## Points a checker marked as unclear or missing

- in P04, the person-responding route ('or to an inquiry from the person who is responding to the allegation') carries no own-number limit, and the code imposes none. That is a fair reading.
- the Evidence Code 1040 privilege in P01 is not tied to Public Records Act requests. The code merges it into one PRA-gated output, so the privilege outside PRA requests is not modeled.
- the model has no fact for whether the certificate is limited to stating whether a number was on the list on specified dates, rather than disclosing broader information.
-/

namespace CaliforniaLaw.BPC.S17594

/-- Facts about one request for "do not call" list information held by the Attorney General (BPC 17594). -/
structure Case where
  /-- P01: the information requested concerns a California telephone number on the "do not call" list in the Attorney General's possession (from the FTC or submitted by a subscriber). -/
  infoIsAboutListedCaliforniaNumber : Bool := false
  /-- P01: the request is made under the California Public Records Act (Government Code Division 10, Section 7920.000 ff.). -/
  requestIsPublicRecordsRequest : Bool := false
  /-- P02: the Attorney General is asked for a certificate stating whether a specific number was on the list on a specified date or range of dates. -/
  requestIsForCertificate : Bool := false
  /-- P03: the requester is a law enforcement agency. -/
  requesterIsLawEnforcementAgency : Bool := false
  /-- P03: that agency is investigating, prosecuting, or responding to an allegation of a violation of this article. -/
  agencyActingOnViolationOfArticle : Bool := false
  /-- P04: the requester is an individual investigating or litigating an alleged violation of this article. -/
  requesterIsIndividualInvestigatingOrLitigating : Bool := false
  /-- P04: the certificate sought is about the requesting individual's own telephone number. -/
  certificateIsForRequestersOwnNumber : Bool := false
  /-- P04: the requester is the person responding to the allegation of a violation of this article. -/
  requesterIsPersonRespondingToAllegation : Bool := false
  deriving DecidableEq, Repr

/-- 1 if the information must be withheld from a Public Records Act request and is privileged under Evidence Code 1040 (P01): the information is about a listed California number and the request is a public records request; 0 otherwise. Does not cover other kinds of requests or discovery. -/
/- "Any information regarding any California telephone number that appears on the "do not call" list
... shall not be disclosed pursuant to a request made under Division 10 ... of Title 1 of the
Government Code and shall also be privileged under Section 1040 of the Evidence Code." -/
def withheldFromPublicRecordsRequest (c : Case) : Nat :=
  if c.infoIsAboutListedCaliforniaNumber && c.requestIsPublicRecordsRequest then 1 else 0

/-- 1 if the Attorney General may provide a certificate (P02-P04): a certificate is requested and the requester is a law enforcement agency acting on a violation of this article, or an individual investigating or litigating a violation asking about their own number, or the person responding to the allegation; 0 otherwise. Does not say the Attorney General must provide it. -/
/- "nothing in this section prevents the Attorney General from providing a certificate ... in response to:
(a) An inquiry from any law enforcement agency that is investigating, prosecuting, or responding to
an allegation of a violation of this article. (b) An inquiry from an individual who is investigating
or litigating an alleged violation of this article and who seeks the certificate regarding the
individual's telephone number or to an inquiry from the person who is responding to the allegation." -/
def mayProvideCertificate (c : Case) : Nat :=
  if c.requestIsForCertificate &&
      ((c.requesterIsLawEnforcementAgency && c.agencyActingOnViolationOfArticle) ||
       (c.requesterIsIndividualInvestigatingOrLitigating && c.certificateIsForRequestersOwnNumber) ||
       c.requesterIsPersonRespondingToAllegation)
  then 1 else 0

-- Tests
#guard withheldFromPublicRecordsRequest { infoIsAboutListedCaliforniaNumber := true, requestIsPublicRecordsRequest := true } = 1
#guard withheldFromPublicRecordsRequest { infoIsAboutListedCaliforniaNumber := true, requestIsPublicRecordsRequest := false } = 0
#guard withheldFromPublicRecordsRequest { infoIsAboutListedCaliforniaNumber := false, requestIsPublicRecordsRequest := true } = 0
#guard withheldFromPublicRecordsRequest {} = 0
#guard mayProvideCertificate { requestIsForCertificate := true, requesterIsLawEnforcementAgency := true, agencyActingOnViolationOfArticle := true } = 1
#guard mayProvideCertificate { requestIsForCertificate := true, requesterIsLawEnforcementAgency := true, agencyActingOnViolationOfArticle := false } = 0
#guard mayProvideCertificate { requestIsForCertificate := true, requesterIsIndividualInvestigatingOrLitigating := true, certificateIsForRequestersOwnNumber := true } = 1
#guard mayProvideCertificate { requestIsForCertificate := true, requesterIsIndividualInvestigatingOrLitigating := true, certificateIsForRequestersOwnNumber := false } = 0
#guard mayProvideCertificate { requestIsForCertificate := true, requesterIsPersonRespondingToAllegation := true } = 1
#guard mayProvideCertificate { requestIsForCertificate := false, requesterIsPersonRespondingToAllegation := true } = 0
#guard mayProvideCertificate { requestIsForCertificate := true } = 0

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- PRA request for listed number info (P01): shall not be disclosed under the Public Records Act
#guard (withheldFromPublicRecordsRequest { infoIsAboutListedCaliforniaNumber := true, requestIsPublicRecordsRequest := true } == 1)

-- listed number info, not PRA (P01): function covers only PRA requests
#guard (withheldFromPublicRecordsRequest { infoIsAboutListedCaliforniaNumber := true, requestIsPublicRecordsRequest := false } == 0)

-- PRA request, not listed number info (P01): information not about a listed California number
#guard (withheldFromPublicRecordsRequest { infoIsAboutListedCaliforniaNumber := false, requestIsPublicRecordsRequest := true } == 0)

-- neither (P01): no condition met
#guard (withheldFromPublicRecordsRequest { infoIsAboutListedCaliforniaNumber := false } == 0)

-- PRA withheld even if requester is law enforcement (P01 P02 P03): P01 bar on PRA disclosure still applies
#guard (withheldFromPublicRecordsRequest { infoIsAboutListedCaliforniaNumber := true, requestIsPublicRecordsRequest := true, requestIsForCertificate := true, requesterIsLawEnforcementAgency := true, agencyActingOnViolationOfArticle := true } == 1)

-- certificate for law enforcement acting on violation (P02 P03): (a) law enforcement investigating violation
#guard (mayProvideCertificate { requestIsForCertificate := true, requesterIsLawEnforcementAgency := true, agencyActingOnViolationOfArticle := true } == 1)

-- law enforcement not acting on violation (P02 P03): (a) requires investigating, prosecuting or responding to violation of this article
#guard (mayProvideCertificate { requestIsForCertificate := true, requesterIsLawEnforcementAgency := true, agencyActingOnViolationOfArticle := false } == 0)

-- acting on violation but not law enforcement (P02 P03): (a) requires a law enforcement agency
#guard (mayProvideCertificate { requestIsForCertificate := true, requesterIsLawEnforcementAgency := false, agencyActingOnViolationOfArticle := true } == 0)

-- individual litigating, own number (P02 P04): (b) individual about own number
#guard (mayProvideCertificate { requestIsForCertificate := true, requesterIsIndividualInvestigatingOrLitigating := true, certificateIsForRequestersOwnNumber := true } == 1)

-- individual litigating, someone else's number (P02 P04): (b) certificate must be regarding the individual's telephone number
#guard (mayProvideCertificate { requestIsForCertificate := true, requesterIsIndividualInvestigatingOrLitigating := true, certificateIsForRequestersOwnNumber := false } == 0)

-- own number but not investigating (P02 P04): (b) requires individual investigating or litigating an alleged violation
#guard (mayProvideCertificate { requestIsForCertificate := true, requesterIsIndividualInvestigatingOrLitigating := false, certificateIsForRequestersOwnNumber := true } == 0)

-- person responding to allegation (P02 P04): (b) inquiry from the person responding to the allegation
#guard (mayProvideCertificate { requestIsForCertificate := true, requesterIsPersonRespondingToAllegation := true } == 1)

-- no certificate requested, law enforcement (P02 P03): P02 concerns providing a certificate
#guard (mayProvideCertificate { requestIsForCertificate := false, requesterIsLawEnforcementAgency := true, agencyActingOnViolationOfArticle := true } == 0)

-- no certificate requested, responder (P02 P04): P02 concerns providing a certificate
#guard (mayProvideCertificate { requestIsForCertificate := false, requesterIsPersonRespondingToAllegation := true } == 0)

-- certificate, no qualifying requester (P02): requester not in (a) or (b)
#guard (mayProvideCertificate { requestIsForCertificate := true } == 0)

-- certificate to law enforcement despite PRA and listed info (P01 P02 P03): notwithstanding the foregoing
#guard (mayProvideCertificate { infoIsAboutListedCaliforniaNumber := true, requestIsPublicRecordsRequest := true, requestIsForCertificate := true, requesterIsLawEnforcementAgency := true, agencyActingOnViolationOfArticle := true } == 1)

-- certificate to individual with listed number (P01 P02 P04): notwithstanding P01
#guard (mayProvideCertificate { infoIsAboutListedCaliforniaNumber := true, requestIsForCertificate := true, requesterIsIndividualInvestigatingOrLitigating := true, certificateIsForRequestersOwnNumber := true } == 1)

-- PRA request without listed info, not certificate (P01 P02): no certificate request
#guard (mayProvideCertificate { requestIsPublicRecordsRequest := true } == 0)

end CaliforniaLaw.BPC.S17594

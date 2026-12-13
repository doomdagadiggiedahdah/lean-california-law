/-!
# Commercial Code § 7508

Status: **passed**

## The law

Stats. 2006, Ch. 254, Sec. 49 (SB 1481, 2005-06 session). In force from 2007-01-01.

**P01** A collecting bank or other intermediary known to be entrusted with documents of title on behalf of another or with collection of a draft or other claim against delivery of documents warrants by the delivery of the documents only its own good faith and authority even if the collecting bank or other intermediary has purchased or made advances against the claim or draft to be collected.
-/

/-!
## Points a checker marked as unclear or missing

- When the section does not apply, the result is false, meaning this section does not limit the warranties. The section says nothing about what is warranted in that case, so this is a fair reading.
-/

namespace CaliforniaLaw.COM.S7508

/-- Facts about a bank or intermediary delivering documents (P01). -/
structure Case where
  /-- The party is a collecting bank or other intermediary (P01). -/
  isCollectingBankOrIntermediary : Bool := false
  /-- It is known to be entrusted with documents of title on behalf of another, or with collection of a draft or other claim against delivery of documents (P01). -/
  knownEntrusted : Bool := false
  /-- The warranty is by the delivery of the documents (P01). -/
  warrantyByDelivery : Bool := false
  /-- The bank purchased or made advances against the claim or draft (P01). Does not change the answer. -/
  purchasedOrAdvanced : Bool := false
  deriving DecidableEq, Repr

/-- True if by delivering the documents the party warrants only its own good faith and authority (P01), and no other warranty from the delivery. False if the section does not apply. -/
-- P01: "A collecting bank or other intermediary known to be entrusted with documents of title on behalf of
-- another or with collection of a draft or other claim against delivery of documents warrants by the delivery
-- of the documents only its own good faith and authority even if the collecting bank or other intermediary has
-- purchased or made advances against the claim or draft to be collected."
-- purchasedOrAdvanced is deliberately ignored ("even if").
def warrantsOnlyGoodFaithAndAuthority (c : Case) : Bool :=
  c.isCollectingBankOrIntermediary && c.knownEntrusted && c.warrantyByDelivery

#guard warrantsOnlyGoodFaithAndAuthority { isCollectingBankOrIntermediary := true, knownEntrusted := true, warrantyByDelivery := true } == true
#guard warrantsOnlyGoodFaithAndAuthority { isCollectingBankOrIntermediary := true, knownEntrusted := true, warrantyByDelivery := true, purchasedOrAdvanced := true } == true
#guard warrantsOnlyGoodFaithAndAuthority { knownEntrusted := true, warrantyByDelivery := true } == false
#guard warrantsOnlyGoodFaithAndAuthority { isCollectingBankOrIntermediary := true, warrantyByDelivery := true } == false
#guard warrantsOnlyGoodFaithAndAuthority { isCollectingBankOrIntermediary := true, knownEntrusted := true } == false
#guard warrantsOnlyGoodFaithAndAuthority {} == false
#guard warrantsOnlyGoodFaithAndAuthority { purchasedOrAdvanced := true } == false
#guard warrantsOnlyGoodFaithAndAuthority { isCollectingBankOrIntermediary := true, knownEntrusted := true, warrantyByDelivery := false, purchasedOrAdvanced := true } == false

/-!
## Known answers

Worked out from the law and the list of facts, without seeing the rule. Later checks may have added a few.
-/

-- entrusted collecting bank delivering (P01): warrants only its own good faith and authority
#guard (warrantsOnlyGoodFaithAndAuthority { isCollectingBankOrIntermediary := true, knownEntrusted := true, warrantyByDelivery := true } == true)

-- same, bank purchased or advanced (P01): even if it has purchased or made advances
#guard (warrantsOnlyGoodFaithAndAuthority { isCollectingBankOrIntermediary := true, knownEntrusted := true, warrantyByDelivery := true, purchasedOrAdvanced := true } == true)

-- purchase does not change the answer (P01): even if purchased or advanced
#guard (warrantsOnlyGoodFaithAndAuthority { isCollectingBankOrIntermediary := true, knownEntrusted := true, warrantyByDelivery := true } == warrantsOnlyGoodFaithAndAuthority { isCollectingBankOrIntermediary := true, knownEntrusted := true, warrantyByDelivery := true, purchasedOrAdvanced := true })

-- not a bank or intermediary (P01): section covers only collecting banks or intermediaries
#guard (warrantsOnlyGoodFaithAndAuthority { knownEntrusted := true, warrantyByDelivery := true } == false)

-- not known to be entrusted (P01): must be known to be entrusted
#guard (warrantsOnlyGoodFaithAndAuthority { isCollectingBankOrIntermediary := true, warrantyByDelivery := true } == false)

-- warranty not by delivery (P01): section covers the warranty made by delivery of the documents
#guard (warrantsOnlyGoodFaithAndAuthority { isCollectingBankOrIntermediary := true, knownEntrusted := true } == false)

-- nothing (P01): section does not apply
#guard (warrantsOnlyGoodFaithAndAuthority {} == false)

-- not a bank, purchased (P01): not a collecting bank or intermediary
#guard (warrantsOnlyGoodFaithAndAuthority { knownEntrusted := true, warrantyByDelivery := true, purchasedOrAdvanced := true } == false)

-- not known entrusted, purchased (P01): must be known to be entrusted
#guard (warrantsOnlyGoodFaithAndAuthority { isCollectingBankOrIntermediary := true, warrantyByDelivery := true, purchasedOrAdvanced := true } == false)

-- no delivery, purchased (P01): no warranty by delivery
#guard (warrantsOnlyGoodFaithAndAuthority { isCollectingBankOrIntermediary := true, knownEntrusted := true, purchasedOrAdvanced := true } == false)

-- only purchased (P01): section does not apply
#guard (warrantsOnlyGoodFaithAndAuthority { purchasedOrAdvanced := true } == false)

-- only bank (P01): not entrusted, no delivery
#guard (warrantsOnlyGoodFaithAndAuthority { isCollectingBankOrIntermediary := true } == false)

end CaliforniaLaw.COM.S7508

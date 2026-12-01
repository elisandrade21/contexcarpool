# PREVIEW (app v3, branch app-v3-preview). NOT part of the AINA paper: the paper covers rules.ru (R1-R8),
# rules_context.ru (R9-R13) and rules_settlement.ru (R14-R15) only. Those files are not edited, so their
# hashes, the counts and the timings reported in the paper stay reproducible.
#
# Context rules R16, R17, R18, R22, R23, R24 and R25 as SPARQL 1.1 Update operations, run on the passenger's device
# AFTER the published rules and queries. Same mould as R9-R13: they only assert wm:hasContextNote with a
# PROV-O record and never touch the score or the public order.
#   R16  arrives after the passenger's deadline                         -> wm:ArrivesAfterDeadline
#   R17  leaves after dark and the walk is longer than half the limit    -> wm:LongWalkAfterDark
#   R18  leaves after dark and the pickup point is lit (public data)     -> wm:LitPickup (positive remark only)
#   R22  fewer free seats than the size of the group                     -> wm:NotEnoughSeats
#   R23  pickup farther than the walk limit the passenger declared       -> wm:BeyondWalkLimit
#   R24  wait at the pickup longer than the maximum the passenger declared -> wm:WaitBeyondLimit
#   R25  reduced mobility declared and the pickup is more than 300 m away -> wm:WalkTooLongReducedMobility
# (R19-R21 of the plan, rain, needs and bus, are not in this preview.)
# HARD and SOFT constraints (after Arnaoutaki et al. 2021, doi 10.3390/su13158245). The rules only assert remarks; what the screen
# does with each remark is fixed and stated here so that it can be checked:
#   HARD (the passenger declared a limit and the ride breaks it: the ride is impossible for this passenger and is hidden):
#        R17, R22, R23, R24, R25.
#   SOFT (the ride is only worse: it keeps its public position and gets a label): R16. R18 is a positive label.
# R24: wait = minutes from the passenger's "now" to the departure, minus the minutes on foot to the pickup at 5 km/h (83.33 m/min,
# the speed of R12). It fires when that wait is longer than the declared maximum. A ride the passenger cannot reach on foot before
# it leaves has no wait and is left to R12. Declared walking and waiting limits: Tang et al. 2021, doi 10.1109/TITS.2019.2961170.
# R25: 300 m is an ILLUSTRATIVE threshold, our own choice. Declared reduced-mobility profile and maximum walking distance:
# Javadian Sabet et al. 2022, doi 10.3390/bdcc6040131; Siriaraya et al. 2020, doi 10.1109/ACCESS.2020.3011924.
# ILLUSTRATIVE thresholds, our own choices, no published value: "after dark" is a local departure
# between 18:00 and 05:00 (minute of day >= 1080 or < 300); the night factor is one half of the walk limit.
# Private terms (wm:DeviceContext, stay on the phone): wm:hasDeadlineMinute, wm:hasWalkLimitMetre, wm:hasPartySize,
# wm:hasMaxWaitMinute, wm:hasReducedMobility.
# Public terms (offer / pickup): wm:hasArrivalMinute, wm:hasDepartureMinuteOfDay, wm:isLit.
# MEETING POINT (preview with free origin and destination). The platform publishes the route of each driver. On the phone,
# wm:hasPickup of an offer is its meeting point: the point of that route closest to the passenger (or to the place the passenger
# chose to board at). It is plain geometry done by the app, not a rule (SPARQL 1.1 has no square root), and it never leaves the
# phone. No new rule was needed: what the meeting point changes on the screen goes through the rules that read wm:hasPickup,
# R9-R13 of the paper and R17, R23, R24, R25 here. wm:hasDepartureMinute is then the minute the car passes the meeting point.
# In the preview wm:isLit is SIMULATED by the app (hash of the offer id); no external service is asked.
# The terms are declared here, not in ridesharing.ttl, so that the ontology file of the paper is unchanged.
# Distances use xsd:double, for the reason given in rules_context.ru.

PREFIX wm:     <http://example.org/ridesharing#>
PREFIX prov:   <http://www.w3.org/ns/prov#>
PREFIX rdf:    <http://www.w3.org/1999/02/22-rdf-syntax-ns#>
PREFIX rdfs:   <http://www.w3.org/2000/01/rdf-schema#>
PREFIX owl:    <http://www.w3.org/2002/07/owl#>
PREFIX schema: <https://schema.org/>
PREFIX xsd:    <http://www.w3.org/2001/XMLSchema#>
INSERT DATA {
  wm:hasArrivalMinute        a owl:DatatypeProperty ; rdfs:domain wm:Travel ; rdfs:range xsd:integer .
  wm:hasDepartureMinuteOfDay a owl:DatatypeProperty ; rdfs:domain wm:Travel ; rdfs:range xsd:integer .
  wm:isLit                   a owl:DatatypeProperty ; rdfs:domain wm:Place ; rdfs:range xsd:boolean .
  wm:hasDeadlineMinute       a owl:DatatypeProperty ; rdfs:domain wm:DeviceContext ; rdfs:range xsd:integer .
  wm:hasWalkLimitMetre       a owl:DatatypeProperty ; rdfs:domain wm:DeviceContext ; rdfs:range xsd:decimal .
  wm:hasPartySize            a owl:DatatypeProperty ; rdfs:domain wm:DeviceContext ; rdfs:range xsd:integer .
  wm:hasMaxWaitMinute        a owl:DatatypeProperty ; rdfs:domain wm:DeviceContext ; rdfs:range xsd:integer .
  wm:hasReducedMobility      a owl:DatatypeProperty ; rdfs:domain wm:DeviceContext ; rdfs:range xsd:boolean .
  wm:ArrivesAfterDeadline a owl:NamedIndividual, wm:ContextNote ; rdfs:label "it arrives after your deadline"@en .
  wm:LongWalkAfterDark    a owl:NamedIndividual, wm:ContextNote ; rdfs:label "long walk to the pickup after dark"@en .
  wm:LitPickup            a owl:NamedIndividual, wm:ContextNote ; rdfs:label "the pickup point is lit"@en .
  wm:NotEnoughSeats       a owl:NamedIndividual, wm:ContextNote ; rdfs:label "not enough free seats for your group"@en .
  wm:BeyondWalkLimit      a owl:NamedIndividual, wm:ContextNote ; rdfs:label "the pickup is farther than you accept to walk"@en .
  wm:WaitBeyondLimit      a owl:NamedIndividual, wm:ContextNote ; rdfs:label "the wait at the pickup is longer than you accept"@en .
  wm:WalkTooLongReducedMobility a owl:NamedIndividual, wm:ContextNote ; rdfs:label "the walk to the pickup is too long for reduced mobility"@en .
  wm:R24 a owl:NamedIndividual, wm:Rule ; rdfs:label "R24"@en ; rdfs:comment "minutes to departure - minutes on foot to the pickup > declared maximum wait -> WaitBeyondLimit (preview, hard)"@en .
  wm:R25 a owl:NamedIndividual, wm:Rule ; rdfs:label "R25"@en ; rdfs:comment "reduced mobility declared and pickup distance > 300 m -> WalkTooLongReducedMobility (preview, hard)"@en .
  wm:R16 a owl:NamedIndividual, wm:Rule ; rdfs:label "R16"@en ; rdfs:comment "arrival minute > deadline minute -> ArrivesAfterDeadline (preview)"@en .
  wm:R17 a owl:NamedIndividual, wm:Rule ; rdfs:label "R17"@en ; rdfs:comment "departure after dark and pickup distance > half the walk limit -> LongWalkAfterDark (preview)"@en .
  wm:R18 a owl:NamedIndividual, wm:Rule ; rdfs:label "R18"@en ; rdfs:comment "departure after dark and lit pickup -> LitPickup (preview)"@en .
  wm:R22 a owl:NamedIndividual, wm:Rule ; rdfs:label "R22"@en ; rdfs:comment "free seats < party size -> NotEnoughSeats (preview)"@en .
  wm:R23 a owl:NamedIndividual, wm:Rule ; rdfs:label "R23"@en ; rdfs:comment "pickup distance > declared walk limit -> BeyondWalkLimit (preview)"@en .
} ;

# R16: arrives after the passenger's deadline
INSERT {
  ?a wm:hasContextNote wm:ArrivesAfterDeadline .
  ?f a wm:RuleFiring, prov:Activity ; prov:used ?a, ?c ; prov:qualifiedAssociation ?q .
  ?q a prov:Association ; prov:agent wm:Reasoner ; prov:hadPlan wm:R16 .
  ?e a wm:InferredFact, prov:Entity ; prov:wasGeneratedBy ?f ; prov:wasDerivedFrom ?a, ?c ; rdf:value wm:ArrivesAfterDeadline .
}
WHERE {
  ?c a wm:DeviceContext ; wm:hasDeadlineMinute ?dl .
  ?a a wm:Travel ; wm:hasArrivalMinute ?arr .
  FILTER(?arr > ?dl)
  BIND(IRI(CONCAT(STR(?a), "-R16-firing")) AS ?f)
  BIND(IRI(CONCAT(STR(?a), "-R16-association")) AS ?q)
  BIND(IRI(CONCAT(STR(?a), "-R16-fact")) AS ?e)
} ;

# R17: leaves after dark and the walk is longer than half the accepted limit
INSERT {
  ?a wm:hasContextNote wm:LongWalkAfterDark .
  ?f a wm:RuleFiring, prov:Activity ; prov:used ?a, ?c ; prov:qualifiedAssociation ?q .
  ?q a prov:Association ; prov:agent wm:Reasoner ; prov:hadPlan wm:R17 .
  ?e a wm:InferredFact, prov:Entity ; prov:wasGeneratedBy ?f ; prov:wasDerivedFrom ?a, ?c ; rdf:value wm:LongWalkAfterDark .
}
WHERE {
  ?c a wm:DeviceContext ; schema:latitude ?lat ; schema:longitude ?lon ;
     wm:hasCosLatitude ?cos ; wm:hasWalkLimitMetre ?lim .
  ?a a wm:Travel ; wm:hasDepartureMinuteOfDay ?m ; wm:hasPickup ?p .
  ?p schema:latitude ?plat ; schema:longitude ?plon .
  BIND(1.1132e5 * (xsd:double(?plat) - xsd:double(?lat)) AS ?dy)
  BIND(1.1132e5 * xsd:double(?cos) * (xsd:double(?plon) - xsd:double(?lon)) AS ?dx)
  BIND(?dx * ?dx + ?dy * ?dy AS ?d2)
  BIND(5.0e-1 * xsd:double(?lim) AS ?night)
  FILTER((?m >= 1080 || ?m < 300) && ?d2 > ?night * ?night)
  BIND(IRI(CONCAT(STR(?a), "-R17-firing")) AS ?f)
  BIND(IRI(CONCAT(STR(?a), "-R17-association")) AS ?q)
  BIND(IRI(CONCAT(STR(?a), "-R17-fact")) AS ?e)
} ;

# R18: leaves after dark and the pickup point is lit (positive remark; public data only)
INSERT {
  ?a wm:hasContextNote wm:LitPickup .
  ?f a wm:RuleFiring, prov:Activity ; prov:used ?a ; prov:qualifiedAssociation ?q .
  ?q a prov:Association ; prov:agent wm:Reasoner ; prov:hadPlan wm:R18 .
  ?e a wm:InferredFact, prov:Entity ; prov:wasGeneratedBy ?f ; prov:wasDerivedFrom ?a ; rdf:value wm:LitPickup .
}
WHERE {
  ?a a wm:Travel ; wm:hasDepartureMinuteOfDay ?m ; wm:hasPickup ?p .
  ?p wm:isLit true .
  FILTER(?m >= 1080 || ?m < 300)
  BIND(IRI(CONCAT(STR(?a), "-R18-firing")) AS ?f)
  BIND(IRI(CONCAT(STR(?a), "-R18-association")) AS ?q)
  BIND(IRI(CONCAT(STR(?a), "-R18-fact")) AS ?e)
} ;

# R22: fewer free seats than the size of the group
INSERT {
  ?a wm:hasContextNote wm:NotEnoughSeats .
  ?f a wm:RuleFiring, prov:Activity ; prov:used ?a, ?c ; prov:qualifiedAssociation ?q .
  ?q a prov:Association ; prov:agent wm:Reasoner ; prov:hadPlan wm:R22 .
  ?e a wm:InferredFact, prov:Entity ; prov:wasGeneratedBy ?f ; prov:wasDerivedFrom ?a, ?c ; rdf:value wm:NotEnoughSeats .
}
WHERE {
  ?c a wm:DeviceContext ; wm:hasPartySize ?n .
  ?a a wm:Travel ; wm:hasSeatsAvailable ?seats .
  FILTER(?seats < ?n)
  BIND(IRI(CONCAT(STR(?a), "-R22-firing")) AS ?f)
  BIND(IRI(CONCAT(STR(?a), "-R22-association")) AS ?q)
  BIND(IRI(CONCAT(STR(?a), "-R22-fact")) AS ?e)
} ;

# R23: pickup farther than the walk limit the passenger declared (replaces the JavaScript filter of app v2)
INSERT {
  ?a wm:hasContextNote wm:BeyondWalkLimit .
  ?f a wm:RuleFiring, prov:Activity ; prov:used ?a, ?c ; prov:qualifiedAssociation ?q .
  ?q a prov:Association ; prov:agent wm:Reasoner ; prov:hadPlan wm:R23 .
  ?e a wm:InferredFact, prov:Entity ; prov:wasGeneratedBy ?f ; prov:wasDerivedFrom ?a, ?c ; rdf:value wm:BeyondWalkLimit .
}
WHERE {
  ?c a wm:DeviceContext ; schema:latitude ?lat ; schema:longitude ?lon ;
     wm:hasCosLatitude ?cos ; wm:hasWalkLimitMetre ?lim .
  ?a a wm:Travel ; wm:hasPickup ?p .
  ?p schema:latitude ?plat ; schema:longitude ?plon .
  BIND(1.1132e5 * (xsd:double(?plat) - xsd:double(?lat)) AS ?dy)
  BIND(1.1132e5 * xsd:double(?cos) * (xsd:double(?plon) - xsd:double(?lon)) AS ?dx)
  BIND(?dx * ?dx + ?dy * ?dy AS ?d2)
  BIND(xsd:double(?lim) AS ?l)
  FILTER(?d2 > ?l * ?l)
  BIND(IRI(CONCAT(STR(?a), "-R23-firing")) AS ?f)
  BIND(IRI(CONCAT(STR(?a), "-R23-association")) AS ?q)
  BIND(IRI(CONCAT(STR(?a), "-R23-fact")) AS ?e)
} ;

# R24: the wait at the pickup is longer than the maximum the passenger declared (hard constraint)
INSERT {
  ?a wm:hasContextNote wm:WaitBeyondLimit .
  ?f a wm:RuleFiring, prov:Activity ; prov:used ?a, ?c ; prov:qualifiedAssociation ?q .
  ?q a prov:Association ; prov:agent wm:Reasoner ; prov:hadPlan wm:R24 .
  ?e a wm:InferredFact, prov:Entity ; prov:wasGeneratedBy ?f ; prov:wasDerivedFrom ?a, ?c ; rdf:value wm:WaitBeyondLimit .
}
WHERE {
  ?c a wm:DeviceContext ; schema:latitude ?lat ; schema:longitude ?lon ;
     wm:hasCosLatitude ?cos ; wm:hasNowMinute ?now ; wm:hasMaxWaitMinute ?w .
  ?a a wm:Travel ; wm:hasDepartureMinute ?dep ; wm:hasPickup ?p .
  ?p schema:latitude ?plat ; schema:longitude ?plon .
  BIND(1.1132e5 * (xsd:double(?plat) - xsd:double(?lat)) AS ?dy)
  BIND(1.1132e5 * xsd:double(?cos) * (xsd:double(?plon) - xsd:double(?lon)) AS ?dx)
  BIND(?dx * ?dx + ?dy * ?dy AS ?d2)
  BIND(?dep - ?now - ?w AS ?s)
  FILTER(?s > 0 && ?d2 < (8.333e1 * ?s) * (8.333e1 * ?s))
  BIND(IRI(CONCAT(STR(?a), "-R24-firing")) AS ?f)
  BIND(IRI(CONCAT(STR(?a), "-R24-association")) AS ?q)
  BIND(IRI(CONCAT(STR(?a), "-R24-fact")) AS ?e)
} ;

# R25: reduced mobility declared and the pickup is more than 300 m away (hard constraint; 300 m is illustrative)
INSERT {
  ?a wm:hasContextNote wm:WalkTooLongReducedMobility .
  ?f a wm:RuleFiring, prov:Activity ; prov:used ?a, ?c ; prov:qualifiedAssociation ?q .
  ?q a prov:Association ; prov:agent wm:Reasoner ; prov:hadPlan wm:R25 .
  ?e a wm:InferredFact, prov:Entity ; prov:wasGeneratedBy ?f ; prov:wasDerivedFrom ?a, ?c ; rdf:value wm:WalkTooLongReducedMobility .
}
WHERE {
  ?c a wm:DeviceContext ; schema:latitude ?lat ; schema:longitude ?lon ;
     wm:hasCosLatitude ?cos ; wm:hasReducedMobility true .
  ?a a wm:Travel ; wm:hasPickup ?p .
  ?p schema:latitude ?plat ; schema:longitude ?plon .
  BIND(1.1132e5 * (xsd:double(?plat) - xsd:double(?lat)) AS ?dy)
  BIND(1.1132e5 * xsd:double(?cos) * (xsd:double(?plon) - xsd:double(?lon)) AS ?dx)
  BIND(?dx * ?dx + ?dy * ?dy AS ?d2)
  FILTER(?d2 > 3.0e2 * 3.0e2)
  BIND(IRI(CONCAT(STR(?a), "-R25-firing")) AS ?f)
  BIND(IRI(CONCAT(STR(?a), "-R25-association")) AS ?q)
  BIND(IRI(CONCAT(STR(?a), "-R25-fact")) AS ?e)
}

library FHIRCommonTests

using FHIR version '4.0.1'

include FHIRHelpers version '4.0.2'
include FHIRCommon

codesystem "MedicationRequestCategory": 'http://terminology.hl7.org/CodeSystem/medicationrequest-category'

code "Community": 'community' from "MedicationRequestCategory" display 'Community'

context Patient

//* _01_ define fluent function toInterval(choice Choice<FHIR.dateTime, FHIR.Period, FHIR.Timing, FHIR.instant, FHIR.string, FHIR.Age, FHIR.Range>):
define _01_TestToInterval1:
  exists (
    [Condition] C
        where C.id = 'appendicitis-example'
          and C.onset.toInterval() = Interval[@2012-05-24T00:00:00+00:00, @2012-05-24T00:00:00+00:00]
  )

define _01_TestToInterval2:
  exists (
    [Condition] C
        where C.id = 'hc1'
          and C.onset.toInterval() = Interval[@2007-12-14T, @2007-12-14T]
  )

//* _02_ define fluent function hasStart(period Interval<DateTime>):
define _02_TestHasStart1:
  Patient.identifier.where(use = 'usual').single().period.hasStart() is true

define _02_TestHasStart2:
  Patient.name.where(use = 'maiden').single().period.hasStart() is false

define _02_TestHasStartClosed:
  Interval[@2020-01-01T, @2020-12-31T].hasStart() is true

define _02_TestHasStartOpen:
  Interval(@2019-12-31T, @2020-12-31T].hasStart() is true

define _02_TestHasStartClosedNull:
  Interval[null, @2020-12-31T].hasStart() is false

define _02_TestHasStartOpenNull:
  Interval(null, @2020-12-31T].hasStart() is false

define _02_TestHasStartMinimum:
  Interval[minimum DateTime, @2020-12-31T].hasStart() is false

define _02_TestHasStartNullPeriod:
  (null as Interval<DateTime>).hasStart() is false

//* _03_ define fluent function hasEnd(period Interval<DateTime>):
define _03_TestHasEnd1:
  Patient.identifier.where(use = 'usual').single().period.hasEnd() is false

define _03_TestHasEnd2:
  Patient.name.where(use = 'maiden').single().period.hasEnd() is true

define _03_TestHasEndClosed:
  Interval[@2020-01-01T, @2020-12-31T].hasEnd() is true

define _03_TestHasEndOpen:
  Interval[@2020-01-01T, @2021-01-01T).hasEnd() is true

define _03_TestHasEndClosedNull:
  Interval[@2020-01-01T, null].hasEnd() is false

define _03_TestHasEndOpenNull:
  Interval[@2020-01-01T, null).hasEnd() is false

define _03_TestHasEndMaximum:
  Interval[@2020-01-01T, maximum DateTime].hasEnd() is false

define _03_TestHasEndNullPeriod:
  (null as Interval<DateTime>).hasEnd() is false

//* _04_ define fluent function latest(choice Choice<FHIR.dateTime, FHIR.Period, FHIR.Age, FHIR.Range> ):
define private _04_TestLatest1:
  Patient.identifier.where(use = 'usual').single().period.latest() = @2001-05-06T

define _04_TestLatest2:
  Patient.name.where(use = 'maiden').single().period.latest() = @2002T

//* _05_ define fluent function earliest(choice Choice<FHIR.dateTime, FHIR.Period, FHIR.Age, FHIR.Range> ):
define _05_TestEarliest1:
  Patient.identifier.where(use = 'usual').single().period.earliest() = @2001-05-06T

define _05_TestEarliest2:
  Patient.name.where(use = 'maiden').single().period.earliest() = @2002T

//* _06_ define fluent function references(reference FHIR.Reference, resource FHIR.Resource):
// MedicationRequest/example medication references Medication/example
define _06_TestReferences:
  exists (
    [MedicationRequest] MR
      with [Medication] M such that MR.medication.references(M)
      where MR.id = 'example'
  )

//* _07_ define fluent function references(reference FHIR.Reference, resourceId String):
// MedicationRequest/example medication references Medication/example
define _07_TestReferences:
  exists (
    [MedicationRequest] MR
      with [Medication] M such that MR.medication.references(M.id)
      where MR.id = 'example'
  )

//* _08_ define fluent function references(references List<FHIR.Reference>, resource FHIR.Resource):
// Encounter/example diagnosis references Condition/appendicitis-example
define _08_TestReferences:
  exists (
    [Encounter] E
      with [Condition] C such that E.diagnosis.condition.references(C)
      where E.id = 'example'
  )

//* _09_ define fluent function references(references List<FHIR.Reference>, resourceId String):
// Encounter/example diagnosis references Condition/appendicitis-example
define _09_TestReferences:
  exists (
    [Encounter] E
      with [Condition] C such that E.diagnosis.condition.references(C.id)
      where E.id = 'example'
  )

//* _09A_ define fluent function resourceId(reference FHIR.Reference):
define _09A_TestResourceId:
  (FHIR.Reference { reference: FHIR.string { value: 'Condition/123' } }).resourceId() = '123'

define _09A_TestResourceIdVersionSpecific:
  (FHIR.Reference { reference: FHIR.string { value: 'Condition/123/_history/2' } }).resourceId() = '123'

define _09A_TestResourceIdAbsoluteVersionSpecific:
  (FHIR.Reference { reference: FHIR.string { value: 'http://example.org/fhir/Condition/123/_history/2' } }).resourceId() = '123'

define _09A_TestResourceIdNoReference:
  (FHIR.Reference { display: FHIR.string { value: 'No literal reference' } }).resourceId() is null

//* _09B_ references with version-specific references (https://hl7.org/fhir/R4/references.html#literal)
// A version-specific reference matches the resource id, not the version id
define _09B_TestVersionSpecificReference:
  (FHIR.Reference { reference: FHIR.string { value: 'Condition/123/_history/2' } }).references('123')

define _09B_TestVersionSpecificReferenceNotVersionId:
  not (FHIR.Reference { reference: FHIR.string { value: 'Condition/123/_history/2' } }).references('2')

define _09B_TestAbsoluteVersionSpecificReference:
  (FHIR.Reference { reference: FHIR.string { value: 'http://example.org/fhir/Condition/123/_history/2' } }).references('123')

define _09B_TestAbsoluteReference:
  (FHIR.Reference { reference: FHIR.string { value: 'http://example.org/fhir/Condition/123' } }).references('123')

define _09B_TestVersionSpecificReferenceResource:
  (FHIR.Reference { reference: FHIR.string { value: 'Condition/123/_history/2' } })
    .references(FHIR.Condition { id: FHIR.id { value: '123' } })

define _09B_TestVersionSpecificReferenceResourceNotVersionId:
  not (FHIR.Reference { reference: FHIR.string { value: 'Condition/123/_history/2' } })
    .references(FHIR.Condition { id: FHIR.id { value: '2' } })

define _09B_TestVersionSpecificReferenceList:
  {
    FHIR.Reference { reference: FHIR.string { value: 'Condition/456' } },
    FHIR.Reference { reference: FHIR.string { value: 'Condition/123/_history/2' } }
  }.references('123')

//* _09C_ define fluent function isContained(reference FHIR.Reference):
define _09C_TestIsContained:
  (FHIR.Reference { reference: FHIR.string { value: '#med2' } }).isContained()

define _09C_TestIsContainedNotContained:
  not (FHIR.Reference { reference: FHIR.string { value: 'Medication/med2' } }).isContained()

// A reference of # alone is a reference to the containing resource, not to a contained resource
define _09C_TestIsContainedContainer:
  not (FHIR.Reference { reference: FHIR.string { value: '#' } }).isContained()

//* _09D_ resourceId and references with contained references (https://hl7.org/fhir/R4/references.html#contained)
define _09D_TestResourceIdContained:
  (FHIR.Reference { reference: FHIR.string { value: '#med2' } }).resourceId() = 'med2'

// MedicationRequest/uscore-mo2 medication references the contained Medication med2
define _09D_TestReferencesContained:
  exists (
    [MedicationRequest] MR
      where MR.id = 'uscore-mo2'
        and exists (MR.contained C where (MR.medication as FHIR.Reference).references(C))
  )

//* _10_ define fluent function includesCode(codeList List<CodeableConcept>, code Concept):
// MedicationRequest/negation-example category includesCode community
define _10_TestIncludesCode:
  exists (
    [MedicationRequest] MR
      where MR.id = 'negation-example'
        and MR.category.includesCode("Community")
  )

//* _11_ define fluent function codeOptions(code CodeableConcept):
// MedicationRequest/negation-example medication codeOptions = 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.117.1.7.1.201'
define _11_TestCodeOptions:
  exists (
    [MedicationRequest] MR
      where MR.id = 'negation-example'
        and MR.medication.codeOptions() = 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.117.1.7.1.201'
  )

//* _12_ define fluent function url(canonical FHIR.canonical):
define _12_TestGetCanonicalURLFromVersionless: (FHIR.canonical { value: 'http://example.org/ValueSet/ABC' }).url() = 'http://example.org/ValueSet/ABC'
define _12_TestGetCanonicalURLFromVersioned: (FHIR.canonical { value: 'http://example.org/ValueSet/ABC|123' }).url() = 'http://example.org/ValueSet/ABC'

//* _13_ define fluent function version(canonical FHIR.canonical):
define _13_TestGetCanonicalVersionFromVersionless: (FHIR.canonical { value: 'http://example.org/ValueSet/ABC' }).version() is null
define _13_TestGetCanonicalVersionFromVersioned: (FHIR.canonical { value: 'http://example.org/ValueSet/ABC|123' }).version() = '123'

//* _13A_ define fluent function toValueSet(canonical FHIR.canonical):
define _13A_TestToValueSetVersionless:
  ((FHIR.canonical { value: 'http://example.org/ValueSet/ABC' }).toValueSet()) VS
    return VS.id = 'http://example.org/ValueSet/ABC'
      and VS.version is null

define _13A_TestToValueSetVersioned:
  ((FHIR.canonical { value: 'http://example.org/ValueSet/ABC|123' }).toValueSet()) VS
    return VS.id = 'http://example.org/ValueSet/ABC'
      and VS.version = '123'

//* _13B_ define fluent function toActivityExtent(codeableConcept FHIR.CodeableConcept):
// MedicationRequest/negation-example medication uses the codeOptions extension, so the extent is the value set
define _13B_TestToActivityExtentValueSet:
  exists (
    [MedicationRequest] MR
      where MR.id = 'negation-example'
        and ((MR.medication as FHIR.CodeableConcept).toActivityExtent() as System.ValueSet).id
          = 'http://cts.nlm.nih.gov/fhir/ValueSet/2.16.840.1.113883.3.117.1.7.1.201'
  )

// A CodeableConcept without the codeOptions extension is its own extent
define _13B_TestToActivityExtentCodeableConcept:
  (FHIR.CodeableConcept { text: FHIR.string { value: 'Aspirin' } }).toActivityExtent() is FHIR.CodeableConcept

//* _14_ define fluent function exts(domainResource DomainResource, url String):
define _14_TestExts:
  exists (Patient.exts('http://hl7.org/fhir/StructureDefinition/patient-interpreterRequired'))

//* _15_ define fluent function ext(domainResource DomainResource, url String):
define _15_TestExt:
  Patient.ext('http://hl7.org/fhir/StructureDefinition/patient-interpreterRequired') is not null

//* _16_ define fluent function exts(element Element, url String):
define _16_TestExts:
  exists (Patient.birthDate.exts('http://hl7.org/fhir/StructureDefinition/patient-birthTime'))

//* _17_ define fluent function ext(element Element, url String):
define _17_TestExt:
  Patient.birthDate.ext('http://hl7.org/fhir/StructureDefinition/patient-birthTime') is not null

//* _18_ define fluent function modifierExts(domainResource DomainResource, url String):
define _18_TestModifierExts:
  exists (
    [Task] C
        where C.id = 'negation-example'
        and exists (C.modifierExts('http://hl7.org/fhir/StructureDefinition/request-doNotPerform'))
  )    

//* _19_ define fluent function modifierExt(domainResource DomainResource, url String):
define _19_TestModifierExt:
  exists (
    [Task] C
        where C.id = 'negation-example'
        and C.modifierExt('http://hl7.org/fhir/StructureDefinition/request-doNotPerform') is not null
  )    

// TODO: Need modifier extension on backbond element examples
//* _20_ define fluent function modifierExts(element BackboneElement, url String):
//* _21_ define fluent function modifierExt(element BackboneElement, url String):

// TODO: Failing in Java engine: https://github.com/cqframework/clinical_quality_language/issues/1559
//* _21A_ define fluent function birthTime(patient Patient):
define _21A_TestBirthTime:
  Patient.birthTime() = @1974-12-25T14:35:45-05:00

// TODO: Failing in Java engine: https://github.com/cqframework/clinical_quality_language/issues/1559
//* _21B_ define fluent function birthDateTime(patient Patient):
define _21B_TestBirthDateTime:
  Patient.birthDateTime() = @1974-12-25T14:35:45-05:00

//* _22_ define fluent function hasCategory(condition FHIR.Condition, category Code):
define _22_TestHasCategory:
  exists (
    [Condition] C
      where C.id = 'example'
        and C.hasCategory(FHIRCommon."problem-list-item")
  )

//* _23_ define fluent function isProblemListItem(condition FHIR.Condition):
define _23_TestIsProblemListItem:
  exists (
    [Condition] C
      where C.id = 'example'
        and C.isProblemListItem()
  )

//* _24_ define fluent function isEncounterDiagnosis(condition FHIR.Condition):
define _24_TestIsEncounterDiagnosis:
  exists (
    [Condition] C
      where C.id = 'appendicitis-example'
        and C.isEncounterDiagnosis()
  )

//* _24A_ define fluent function assertedDate(condition FHIR.Condition):
define _24A_TestAssertedDate1:
  exists (
    [Condition] C
      where C.id = 'asserted-example'
        and C.assertedDate() = @2010-03-01T09:00:00+00:00
  )

define _24A_TestAssertedDate2:
  exists (
    [Condition] C
      where C.id = 'example'
        and C.assertedDate() is null
  )

//* _25_ define fluent function abatementInterval(condition Condition):
define _25_TestAbatementInterval:
  exists (
    [Condition] C
      where C.id = 'example'
        and end of C.abatementInterval() is null
  )

//* _26_ define fluent function prevalenceInterval(condition Condition):
define _26_TestPrevalenceInterval:
  exists (
    [Condition] C
      where C.id = 'example'
       and C.prevalenceInterval() = Interval[@2012-05-24T00:00:00+00:00, null]
  )

//* _26A_ define fluent function prevalencePeriod(condition Condition):
// Condition/example is active with no abatement, so the period is ongoing (closed, null end)
define _26A_TestPrevalencePeriod:
  exists (
    [Condition] C
      where C.id = 'example'
       and C.prevalencePeriod() = Interval[@2012-05-24T00:00:00+00:00, null]
  )

//* _26B_ define function Period(start System.DateTime, end System.DateTime, isActive System.Boolean):
define _26B_TestPeriodInactive:
  FHIRCommon.Period(@2024-01-01T, @2024-02-01T, false) = Interval[@2024-01-01T, @2024-02-01T]

// An active period ignores the given end and is ongoing (closed, null end)
define _26B_TestPeriodActive:
  end of FHIRCommon.Period(@2024-01-01T, @2024-02-01T, true) = maximum DateTime

define _26B_TestPeriodActiveNoEnd:
  end of FHIRCommon.Period(@2024-01-01T, null, true) = maximum DateTime

// An inactive period with no end has an unknown ending boundary (open, null end)
define _26B_TestPeriodInactiveNoEnd:
  (FHIRCommon.Period(@2024-01-01T, null, false)) P
    return start of P = @2024-01-01T
      and P.highClosed is false
      and end of P is null

//* _26C_ define fluent function relevantDate(condition FHIR.Condition):
define _26C_TestRelevantDate1:
  exists (
    [Condition] C
      where C.id = 'example'
        and C.relevantDate() = @2012-05-24T00:00:00+00:00
  )

define _26C_TestRelevantDate2:
  exists (
    [Condition] C
      where C.id = 'hc1'
        and C.relevantDate() = @2007-12-14T
  )

// Condition/asserted-example has no onset, so the relevant date is the asserted date (which takes precedence over the later recorded date)
define _26C_TestRelevantDate3:
  exists (
    [Condition] C
      where C.id = 'asserted-example'
        and C.relevantDate() = @2010-03-01T09:00:00+00:00
  )

//* _26D_ define fluent function relevantPeriod(condition FHIR.Condition):
define _26D_TestRelevantPeriod1:
  exists (
    [Condition] C
      where C.id = 'example'
        and C.relevantPeriod() = Interval[@2012-05-24T00:00:00+00:00, null]
  )

define _26D_TestRelevantPeriod2:
  exists (
    [Condition] C
      where C.id = 'hc1'
        and start of C.relevantPeriod() = @2007-12-14T
        and end of C.relevantPeriod() = maximum DateTime
  )

define _26D_TestRelevantPeriod3:
  exists (
    [Condition] C
      where C.id = 'asserted-example'
        and C.relevantPeriod() = Interval[@2010-03-01T09:00:00+00:00, null]
  )

//* _27_ define fluent function isActive(condition FHIR.Condition):
define _27_TestIsActive:
  exists (
    [Condition] C
      where C.id = 'example'
        and C.isActive()
  )
    
//* _28_ define fluent function active(conditions List<FHIR.Condition>):
define _28_TestActive:
  exists (
    [Condition] C
      where C.id = 'example'
  ).active()

//* _28A_ define fluent function isVerified(condition FHIR.Condition):
define _28A_TestIsVerified:
  exists (
    [Condition] C
      where C.id = 'example'
        and C.isVerified()
  )

//* _28B_ define fluent function verified(conditions List<FHIR.Condition>):
define _28B_TestVerified:
  exists (
    [Condition] C
      where C.id = 'example'
  ).verified()

//* _29_ define fluent function isUnconfirmed(condition FHIR.Condition):
define _29_TestIsUnconfirmed:
  not exists (
    [Condition] C
      where C.id = 'example'
        and C.isUnconfirmed()
  ) 

//* _30_ define fluent function unconfirmed(conditions List<FHIR.Condition>):
define _30_TestUncomfirmed:
  not exists (
    [Condition] C
      where C.id = 'example'
  ).unconfirmed()

//* _31_ define fluent function isProvisional(condition FHIR.Condition):
define _31_TestIsProvisional:
  not exists (
    [Condition] C
      where C.id = 'example'
        and C.isProvisional()
  ) 

//* _32_ define fluent function provisional(conditions List<FHIR.Condition>):
define _32_TestProvisional:
  not exists (
    [Condition] C
      where C.id = 'example'
  ).provisional()

//* _33_ define fluent function isDifferential(condition FHIR.Condition):
define _33_TestIsDifferential:
  not exists (
    [Condition] C
      where C.id = 'example'
        and C.isDifferential()
  ) 

//* _34_ define fluent function differential(conditions List<FHIR.Condition>):
define _34_TestDifferential:
  not exists (
    [Condition] C
      where C.id = 'example'
  ).differential() 

//* _35_ define fluent function isConfirmed(condition FHIR.Condition):
define _35_TestIsConfirmed:
  exists (
    [Condition] C
      where C.id = 'example'
        and C.isConfirmed()
  ) 

//* _36_ define fluent function confirmed(conditions List<FHIR.Condition>):
define _36_TestConfirmed:
  exists (
    [Condition] C
      where C.id = 'example'
  ).confirmed() 

//* _37_ define fluent function isRefuted(condition FHIR.Condition):
define _37_TestIsRefuted:
  not exists (
    [Condition] C
      where C.id = 'example'
        and C.isRefuted()
  ) 

//* _38_ define fluent function refuted(conditions List<FHIR.Condition>):
define _38_TestRefuted:
  not exists (
    [Condition] C
      where C.id = 'example'
  ).refuted() 

//* _38A_ define fluent function abatement(allergyIntolerance FHIR.AllergyIntolerance):
define _38A_TestAbatement:
  not exists (
    [AllergyIntolerance] A
      where A.id = 'example'
        and A.abatement() is not null
  )

//* _38B_ define fluent function resolutionAge(allergyIntolerance FHIR.AllergyIntolerance):
define _38B_TestResolutionAge:
  not exists (
    [AllergyIntolerance] A
      where A.id = 'example'
        and A.resolutionAge() is not null
  )

//* _38BA_ define fluent function assertedDate(allergyIntolerance FHIR.AllergyIntolerance):
define _38BA_TestAssertedDate1:
  exists (
    [AllergyIntolerance] A
      where A.id = 'asserted-example'
        and A.assertedDate() = @2013-06-01T08:00:00+00:00
  )

define _38BA_TestAssertedDate2:
  exists (
    [AllergyIntolerance] A
      where A.id = 'example'
        and A.assertedDate() is null
  )

//* _38C_ define fluent function abatementInterval(allergyIntolerance AllergyIntolerance):
define _38C_TestAbatementInterval:
  exists (
    [AllergyIntolerance] A
      where A.id = 'example'
        and A.abatementInterval() is null
  )

//* _38D_ define fluent function prevalenceInterval(allergyIntolerance AllergyIntolerance):
define _38D_TestPrevalenceInterval:
  exists (
    [AllergyIntolerance] A
      where A.id = 'example'
        and A.prevalenceInterval() starts before @2015
  )

//* _38E_ define fluent function prevalencePeriod(allergyIntolerance AllergyIntolerance):
// AllergyIntolerance/example is active with onset 2004 and no abatement, so the period is ongoing
define _38E_TestPrevalencePeriod:
  exists (
    [AllergyIntolerance] A
      where A.id = 'example'
        and A.prevalencePeriod() starts before @2015
        and end of A.prevalencePeriod() = maximum DateTime
  )

//* _38F_ define fluent function relevantDate(allergyIntolerance FHIR.AllergyIntolerance):
// AllergyIntolerance/example has an onset, so the relevant date is the onset
define _38F_TestRelevantDate1:
  exists (
    [AllergyIntolerance] A
      where A.id = 'example'
        and A.relevantDate() = @2004T
  )

// AllergyIntolerance/example-refuted has no onset or asserted date, so the relevant date is the recorded date
define _38F_TestRelevantDate2:
  exists (
    [AllergyIntolerance] A
      where A.id = 'example-refuted'
        and A.relevantDate() = @2014-10-09T14:58:00+11:00
  )

// AllergyIntolerance/asserted-example has no onset, so the relevant date is the asserted date (which takes precedence over the later recorded date)
define _38F_TestRelevantDate3:
  exists (
    [AllergyIntolerance] A
      where A.id = 'asserted-example'
        and A.relevantDate() = @2013-06-01T08:00:00+00:00
  )

//* _38G_ define fluent function relevantPeriod(allergyIntolerance FHIR.AllergyIntolerance):
define _38G_TestRelevantPeriod1:
  exists (
    [AllergyIntolerance] A
      where A.id = 'example'
        and start of A.relevantPeriod() = @2004T
        and end of A.relevantPeriod() = maximum DateTime
  )

// AllergyIntolerance/example-refuted is inactive with no abatement, so the ending boundary is unknown (open, null end)
define _38G_TestRelevantPeriod2:
  exists (
    [AllergyIntolerance] A
      where A.id = 'example-refuted'
        and start of A.relevantPeriod() = @2014-10-09T14:58:00+11:00
        and A.relevantPeriod().highClosed is false
        and end of A.relevantPeriod() is null
  )

// AllergyIntolerance/asserted-example is inactive with no abatement, so the period starts at the asserted date with an unknown ending boundary
define _38G_TestRelevantPeriod3:
  exists (
    [AllergyIntolerance] A
      where A.id = 'asserted-example'
        and start of A.relevantPeriod() = @2013-06-01T08:00:00+00:00
        and A.relevantPeriod().highClosed is false
        and end of A.relevantPeriod() is null
  )

//* _39_ define fluent function isActive(allergyIntolerance FHIR.AllergyIntolerance):
define _39_TestIsActive:
  exists (
    [AllergyIntolerance] A
      where A.id = 'example'
        and A.isActive()
  )

//* _40_ define fluent function active(allergyIntolerances List<FHIR.AllergyIntolerance>):
define _40_TestActive:
  exists (
    [AllergyIntolerance] A
      where A.id = 'example'
  ).active()

//* _41_ define fluent function isInactive(allergyIntolerance FHIR.AllergyIntolerance):
define _41_TestIsInactive:
  exists (
    [AllergyIntolerance] A
      where A.id = 'example-refuted'
        and A.isInactive()
  )

//* _42_ define fluent function inactive(allergyIntolerances List<FHIR.AllergyIntolerance>):
define _42_TestInactive:
  exists (
    [AllergyIntolerance] A
      where A.id = 'example-refuted'
  ).inactive()
  
//* _43_ define fluent function isResolved(allergyIntolerance FHIR.AllergyIntolerance):
define _43_TestIsResolved:
  not exists (
    [AllergyIntolerance] A
      where A.id = 'example'
        and A.isResolved()
  )

//* _44_ define fluent function resolved(allergyIntolerances List<FHIR.AllergyIntolerance>):
define _44_TestResolved:
  not exists (
    [AllergyIntolerance] A
      where A.id = 'example'
  ).resolved()

//* _44A_ define fluent function isVerified(allergyIntolerance FHIR.AllergyIntolerance):
define _44A_TestIsVerified:
  exists (
    [AllergyIntolerance] A
      where A.id = 'example'
        and A.isVerified()
  )

//* _44B_ define fluent function verified(allergyIntolerances List<FHIR.AllergyIntolerance>):
define _44B_TestVerified:
  exists (
    [AllergyIntolerance] C
      where C.id = 'example'
  ).verified()

//* _45_ define fluent function isConfirmed(allergyIntolerance FHIR.AllergyIntolerance):
define _45_TestIsConfirmed:
  exists (
    [AllergyIntolerance] A
      where A.id = 'example'
        and A.isConfirmed()
  )

//* _46_ define fluent function confirmed(allergyIntolerances List<FHIR.AllergyIntolerance>):
define _46_TestConfirmed:
  exists (
    [AllergyIntolerance] A
      where A.id = 'example'
  ).confirmed()

//* _47_ define fluent function isUnconfirmed(allergyIntolerance FHIR.AllergyIntolerance):
define _47_TestIsUnconfirmed:
  not exists (
    [AllergyIntolerance] A
      where A.id = 'example'
        and A.isUnconfirmed()
  )

//* _48_ define fluent function unconfirmed(allergyIntolerance FHIR.AllergyIntolerance):
define _48_TestUnconfirmed:
  not exists (
    [AllergyIntolerance] A
      where A.id = 'example'
  ).unconfirmed()

//* _49_ define fluent function isRefuted(allergyIntolerance FHIR.AllergyIntolerance):
define _49_TestIsRefuted:
  not exists (
    [AllergyIntolerance] A
      where A.id = 'example-refuted'
        and A.isRefuted()
  )

//* _50_ define fluent function refuted(allergyIntolerances FHIR.AllergyIntolerance):
define _50_TestRefuted:
  not exists (
    [AllergyIntolerance] A
      where A.id = 'example'
  ).refuted()

//* _51_ define fluent function hasCategory(observation FHIR.Observation, category Code):
define _51_TestHasCategory:
  exists (
    [Observation] O
      where O.id = 'some-day-smoker'
        and O.hasCategory(FHIRCommon."social-history")
  )

//* _52_ define fluent function isSocialHistory(observation FHIR.Observation):
define _52_TestIsSocialHistory:
  exists (
    [Observation] O
      where O.id = 'some-day-smoker'
        and O.isSocialHistory()
  )

//* _53_ define fluent function isVitalSign(observation FHIR.Observation):
define _53_TestIsVitalSign:
  exists (
    [Observation] O
      where O.id = 'temperature'
        and O.isVitalSign()
  )

//* _54_ define fluent function isImaging(observation FHIR.Observation):
define _54_TestIsImaging:
  not exists (
    [Observation] O
      where O.isImaging()
  )

//* _55_ define fluent function isLaboratory(observation FHIR.Observation):
define _55_TestIsLaboratory:
  exists (
    [Observation] O
      where O.id = 'blood-glucose'
        and O.isLaboratory()
  )

//* _56_ define fluent function isProcedure(observation FHIR.Observation):
define _56_TestIsProcedure:
  not exists (
    [Observation] O
      where O.id = 'example'
        and O.isProcedure()
  )

//* _57_ define fluent function isSurvey(observation FHIR.Observation):
define _57_TestIsSurvey:
  not exists (
    [Observation] O
      where O.id = 'example'
        and O.isSurvey()
  )
    
//* _58_ define fluent function isExam(observation FHIR.Observation):
define _58_TestIsExam:
  not exists (
    [Observation] O
      where O.id = 'example'
        and O.isExam()
  )
    
//* _59_ define fluent function isTherapy(observation FHIR.Observation):
define _59_TestIsTherapy:
  not exists (
    [Observation] O
      where O.id = 'example'
        and O.isTherapy()
  )
    
//* _60_ define fluent function isActivity(observation FHIR.Observation):
define _60_TestIsActivity:
  not exists (
    [Observation] O
      where O.id = 'example'
        and O.isActivity()
  )
    
//* _61_ define fluent function isResulted(observation FHIR.Observation):
define _61_TestIsResulted:
  exists (
    [Observation] O
      where O.id = 'example'
        and O.isResulted()
  )    

//* _62_ define fluent function resulted(observations List<FHIR.Observation>):
define _62_TestResulted:
  exists (
    [Observation] O
      where O.id = 'example'
  ).resulted()
    
//* _63_ define fluent function isFinal(observation FHIR.Observation):
define _63_TestIsFinal:
  exists (
    [Observation] O
      where O.id = 'example'
        and O.isFinal()
  )

//* _64_ define fluent function final(observations List<FHIR.Observation>):
define _64_TestFinal:
  exists (
    [Observation] O
      where O.id = 'example'
  ).final()
    
//* _65_ define fluent function isAmended(observation FHIR.Observation):
define _65_TestIsAmended:
  not exists (
    [Observation] O
      where O.id = 'example'
        and O.isAmended()
  )
    
//* _66_ define fluent function amended(observations List<FHIR.Observation>):
define _66_TestAmended:
  not exists (
    [Observation] O
      where O.id = 'example'
  ).amended()
    
//* _67_ define fluent function isCorrected(observation FHIR.Observation):
define _67_TestIsCorrected:
  not exists (
    [Observation] O
      where O.id = 'example'
        and O.isCorrected()
  )
    
//* _68_ define fluent function corrected(observations List<FHIR.Observation>):
define _68_TestCorrected:
  not exists (
    [Observation] O
      where O.id = 'example'
  ).corrected()
    
//* _72_ define fluent function mostRecent(conditions List<Condition>):
define _72_TestMostRecent:
  ([Condition]).mostRecent().id = 'example'

//* _73_ define fluent function mostRecent(observations List<FHIR.Observation>):
define _73_TestMostRecent:
  ([Observation]).mostRecent().id = 'some-day-smoker'

//* _73A_ define fluent function mostRecent(procedures List<FHIR.Procedure>):
define _73A_TestMostRecent:
  ([Procedure]).mostRecent().id = 'defib-implant'

//* _75_ define fluent function mostRecent(serviceRequests List<FHIR.ServiceRequest>):
define _75_TestMostRecent:
  ([ServiceRequest]).mostRecent().id = 'appropriateness-example'

// Requests that have not been rejected, used by the _75A_ to _75D_ tests
define "Not Rejected CommunicationRequests": ([CommunicationRequest]).notRejected()
define "Not Rejected DeviceRequests": ([DeviceRequest]).notRejected()
define "Not Rejected MedicationRequests": ([MedicationRequest]).notRejected()
define "Not Rejected ServiceRequests": ([ServiceRequest]).notRejected()
define "Not Rejected RequestGroups": ([RequestGroup]).notRejected()

//* _75A_ define fluent function notRejected(communicationRequests List<FHIR.CommunicationRequest>):
define _75A_TestNotRejected:
  exists ([CommunicationRequest] R where R.id = 'rejected-example')
    and not exists ("Not Rejected CommunicationRequests" R where R.id = 'rejected-example')

//* _75B_ define fluent function notRejected(deviceRequests List<FHIR.DeviceRequest>):
define _75B_TestNotRejected:
  exists ([DeviceRequest] R where R.id = 'rejected-example')
    and not exists ("Not Rejected DeviceRequests" R where R.id = 'rejected-example')
    and exists ("Not Rejected DeviceRequests" R where R.id = 'example')
    // A contained rejected Task that is not a fulfillment Task does not reject the request
    and exists ("Not Rejected DeviceRequests" R where R.id = 'contained-approve-rejected-example')

//* _75C_ define fluent function notRejected(medicationRequests List<FHIR.MedicationRequest>):
// MedicationRequest/example has a fulfillment Task that is completed, not rejected, so it is not filtered
define _75C_TestNotRejected:
  exists ([MedicationRequest] R where R.id = 'rejected-example')
    and not exists ("Not Rejected MedicationRequests" R where R.id = 'rejected-example')
    // A contained rejected fulfillment Task rejects the request
    and exists ([MedicationRequest] R where R.id = 'contained-rejected-example')
    and not exists ("Not Rejected MedicationRequests" R where R.id = 'contained-rejected-example')
    and exists ("Not Rejected MedicationRequests" R where R.id = 'example')
    and Count("Not Rejected MedicationRequests") = Count([MedicationRequest]) - 2

//* _75D_ define fluent function notRejected(serviceRequests List<FHIR.ServiceRequest>):
// ServiceRequest/example has a rejected Task that is not a fulfillment Task, so it is not filtered
define _75D_TestNotRejected:
  exists ([ServiceRequest] R where R.id = 'rejected-example')
    and not exists ("Not Rejected ServiceRequests" R where R.id = 'rejected-example')
    and exists ("Not Rejected ServiceRequests" R where R.id = 'example')
    // A contained fulfillment Task that is not rejected does not reject the request
    and exists ("Not Rejected ServiceRequests" R where R.id = 'contained-completed-example')
    and Count("Not Rejected ServiceRequests") = Count([ServiceRequest]) - 1

//* _75F_ define fluent function notRejected(requestGroups List<FHIR.RequestGroup>):
define _75F_TestNotRejected:
  exists ([RequestGroup] R where R.id = 'rejected-example')
    and not exists ("Not Rejected RequestGroups" R where R.id = 'rejected-example')
    and not exists ("Not Rejected RequestGroups" R where R.id = 'contained-rejected-example')
    and exists ("Not Rejected RequestGroups" R where R.id = 'not-rejected-example')
    and Count("Not Rejected RequestGroups") = Count([RequestGroup]) - 2

//* _75E_ define fluent function fulfillmentTasks(medicationRequest FHIR.MedicationRequest) (and the other request types):
// Separate fulfillment Tasks whose focus is the request (verifying the type of the request, since the test data reuses
// ids across request types), and fulfillment Tasks contained within the request
define function "Task Statuses"(tasks List<FHIR.Task>):
  tasks T return all T.status.value

define _75E_TestFulfillmentTasks:
  "Task Statuses"((singleton from ([MedicationRequest] R where R.id = 'rejected-example')).fulfillmentTasks()) = { 'rejected' }
    and "Task Statuses"((singleton from ([MedicationRequest] R where R.id = 'example')).fulfillmentTasks()) = { 'completed' }
    and "Task Statuses"((singleton from ([MedicationRequest] R where R.id = 'contained-rejected-example')).fulfillmentTasks()) = { 'rejected' }
    and "Task Statuses"((singleton from ([ServiceRequest] R where R.id = 'contained-completed-example')).fulfillmentTasks()) = { 'completed' }
    and "Task Statuses"((singleton from ([CommunicationRequest] R where R.id = 'rejected-example')).fulfillmentTasks()) = { 'rejected' }
    and "Task Statuses"((singleton from ([RequestGroup] R where R.id = 'rejected-example')).fulfillmentTasks()) = { 'rejected' }
    and "Task Statuses"((singleton from ([RequestGroup] R where R.id = 'contained-rejected-example')).fulfillmentTasks()) = { 'rejected' }
    and not exists (singleton from ([RequestGroup] R where R.id = 'not-rejected-example')).fulfillmentTasks()
    and not exists (singleton from ([DeviceRequest] R where R.id = 'contained-approve-rejected-example')).fulfillmentTasks()
    and not exists (singleton from ([ServiceRequest] R where R.id = 'example')).fulfillmentTasks()

//* _75G_ define fluent function isRejected(medicationRequest FHIR.MedicationRequest) (and the other request types):
define _75G_TestIsRejected:
  (singleton from ([MedicationRequest] R where R.id = 'rejected-example')).isRejected()
    and (singleton from ([MedicationRequest] R where R.id = 'contained-rejected-example')).isRejected()
    and not (singleton from ([MedicationRequest] R where R.id = 'example')).isRejected()
    and (singleton from ([RequestGroup] R where R.id = 'rejected-example')).isRejected()
    and not (singleton from ([RequestGroup] R where R.id = 'not-rejected-example')).isRejected()
    and not (singleton from ([ServiceRequest] R where R.id = 'contained-completed-example')).isRejected()
    and not (singleton from ([DeviceRequest] R where R.id = 'contained-approve-rejected-example')).isRejected()

//* _76_ define fluent function toDayNumbers(period Interval<DateTime>):
define _76_TestToDayNumbers:
  (Interval[@2024-01-01, @2024-01-10]).toDayNumbers() = { 1, 2, 3, 4, 5, 6, 7, 8, 9 }

//* _77_ define fluent function daysInPeriod(period Interval<DateTime>):
// NOTE: This test should result in true, but daysInPeriod is returning 
// Interval<Date> so the result of the comparison is null
// See https://github.com/cqframework/clinical_quality_language/issues/1882
define _77_TestDaysInPeriod:
  (Interval[@2024-01-01, @2024-01-10]).daysInPeriod() =
  {
    Tuple {
      "dayIndex": 1,
      "dayPeriod": Interval[@2024-01-01T00:00:00.000, @2024-01-02T00:00:00.000)
    }, Tuple {
      "dayIndex": 2,
      "dayPeriod": Interval[@2024-01-02T00:00:00.000, @2024-01-03T00:00:00.000)
    }, Tuple {
      "dayIndex": 3,
      "dayPeriod": Interval[@2024-01-03T00:00:00.000, @2024-01-04T00:00:00.000)
    }, Tuple {
      "dayIndex": 4,
      "dayPeriod": Interval[@2024-01-04T00:00:00.000, @2024-01-05T00:00:00.000)
    }, Tuple {
      "dayIndex": 5,
      "dayPeriod": Interval[@2024-01-05T00:00:00.000, @2024-01-06T00:00:00.000)
    }, Tuple {
      "dayIndex": 6,
      "dayPeriod": Interval[@2024-01-06T00:00:00.000, @2024-01-07T00:00:00.000)
    }, Tuple {
      "dayIndex": 7,
      "dayPeriod": Interval[@2024-01-07T00:00:00.000, @2024-01-08T00:00:00.000)
    }, Tuple {
      "dayIndex": 8,
      "dayPeriod": Interval[@2024-01-08T00:00:00.000, @2024-01-09T00:00:00.000)
    }, Tuple {
      "dayIndex": 9,
      "dayPeriod": Interval[@2024-01-09T00:00:00.000, @2024-01-10T00:00:00.000)
    }  
  }

//* _77A_ define fluent function daysInPeriod(period Interval<DateTime>):
// This is a debug test for _77_ above, can be deleted once that issue is resolved
define _77A_TestDaysInPeriod2:
  (Interval[@2024-01-01, @2024-01-10]).daysInPeriod()

//* _77B_ define fluent function daysInPeriod(period Interval<DateTime>):
// This is a debug test for _77_ above, can be deleted once that issue is resolved
define _77B_TestDaysInPeriod3:
  (Interval[@2024-01-01T00:00:00.000, @2024-01-10T00:00:00.000]).daysInPeriod()

//* _78_ Temporal accessors: define fluent function relevantPeriod(...) and authorDateTime(...)
define _78A_TestRelevantPeriodEncounter:
  (singleton from ([Encounter] E where E.id = 'example-1')).relevantPeriod()
    = Interval[@2015-11-01T17:00:14-05:00, @2015-11-01T18:00:14-05:00]

define _78B_TestRelevantPeriodObservation:
  (singleton from ([Observation] O where O.id = 'example')).relevantPeriod()
      = Interval[@2013-04-02T10:30:10+01:00, @2013-04-05T10:30:10+01:00]
    and (singleton from ([Observation] O where O.id = 'blood-glucose')).relevantPeriod()
      = Interval[@2005-07-05T, @2005-07-05T]

define _78C_TestRelevantPeriodProcedure:
  (singleton from ([Procedure] P where P.id = 'example')).relevantPeriod()
      = Interval[@2013-04-05T09:20:00-04:00, @2013-04-05T10:30:00-04:00]
    and (singleton from ([Procedure] P where P.id = 'rehab')).relevantPeriod()
      = Interval[@2002-05-23T, @2002-05-23T]

define _78D_TestRelevantPeriodDiagnosticReport:
  (singleton from ([DiagnosticReport] D where D.id = 'cbc')).relevantPeriod()
    = Interval[@2005-07-05T, @2005-07-05T]

define _78E_TestRelevantPeriodImmunization:
  (singleton from ([Immunization] I where I.id = 'example')).relevantPeriod()
    = Interval[@2013-01-01T, @2013-01-01T]

define _78F_TestRelevantPeriodServiceRequest:
  (singleton from ([ServiceRequest] S where S.id = 'example')).relevantPeriod()
    = Interval[@2013-04-05T, @2013-04-05T]

// DeviceRequest/negation-example has no occurrence
define _78G_TestRelevantPeriodDeviceRequest:
  (singleton from ([DeviceRequest] D where D.id = 'negation-example')).relevantPeriod() is null

define _78H_TestAuthorDateTime:
  (singleton from ([AllergyIntolerance] A where A.id = 'example')).authorDateTime() = @2014-10-09T14:58:00+11:00
    and (singleton from ([Condition] C where C.id = 'example')).authorDateTime() = @2012-05-24T00:00:00+00:00
    and (singleton from ([Observation] O where O.id = 'example')).authorDateTime() = @2013-04-03T15:30:10+01:00
    and (singleton from ([DiagnosticReport] D where D.id = 'cbc')).authorDateTime() = @2005-07-06T11:45:33+11:00
    and (singleton from ([Immunization] I where I.id = 'example')).authorDateTime() = @2013-01-10T
    and (singleton from ([ServiceRequest] S where S.id = 'example')).authorDateTime() = @2013-04-04T
    and (singleton from ([DeviceRequest] D where D.id = 'negation-example')).authorDateTime() = @2016-04-05T09:20:00-04:00
    and (singleton from ([MedicationRequest] M where M.id = 'example')).authorDateTime() = @2015-03-25T19:32:52-05:00

//* _79_ define fluent function absentReason(element Element):
// Condition/absent-onset-example has an onset with a data-absent-reason of asked-declined, and no value
define "Absent Onset Condition": singleton from ([Condition] C where C.id = 'absent-onset-example')

define _79A_TestAbsentReason:
  ("Absent Onset Condition".onset as FHIR.dateTime).absentReason() = 'asked-declined'

// The element is present, but its value (and so its conversion to a CQL value) is null
define _79B_TestAbsentReasonValueIsNull:
  "Absent Onset Condition".onset is not null
    and ("Absent Onset Condition".onset as FHIR.dateTime).value is null

// An element without a data-absent-reason (including a code-typed element) has no absent reason
define _79C_TestNoAbsentReason:
  Patient.birthDate.absentReason() is null
    and Patient.gender.absentReason() is null

//* _79D_ define fluent function absentReason(elements List<Element>):
define _79D_TestAbsentReasonList:
  ({ "Absent Onset Condition".onset as FHIR.dateTime, Patient.birthDate }).absentReason() = { 'asked-declined' }

library FHIRCommonTests

using FHIR version '4.0.1'

include FHIRHelpers version '4.0.2'
include FHIRCommon version '3.0.0'

codesystem "MedicationRequestCategory": 'http://terminology.hl7.org/CodeSystem/medicationrequest-category'

code "Community": 'community' from "MedicationRequestCategory" display 'Community'

context Patient

//* _00A_ define fluent function whenTurned(patient FHIR.Patient, age System.Quantity):
define _00A_TestWhenTurned:
  Patient.whenTurned(50 years) same day as @2024-12-25

//* _00B_ define fluent function whenAged(patient FHIR.Patient, age System.Quantity):
define _00B_TestWhenAged:
  (Patient.whenAged(50 years)) P
    return start of P same day as @2024-12-25 and end of P same day as @2025-12-24 and not (P.highClosed)

//* _00C_ define fluent function whenAged(patient FHIR.Patient, ageRange Interval<System.Quantity>):
define _00C_TestWhenAgedRange:
  (Patient.whenAged(Interval[50 years, 51 years])) P
    return start of P same day as @2024-12-25 and end of P same day as @2026-12-24

// A range with no high value (e.g. 50 years or older) has no end, so any later date is in the interval
define _00D_TestWhenAgedRangeNoHigh:
  (Patient.whenAged(Interval[50 years, null])) P
    return start of P same day as @2024-12-25
      and P.highClosed
      and P.high is null
      and @2100-01-01T00:00:00.000Z in P

// A range with no low value (e.g. under 18 years) has no start, so any earlier date is in the interval
define _00E_TestWhenAgedRangeNoLow:
  (Patient.whenAged(Interval[null, 17 years])) P
    return end of P same day as @1992-12-24
      and P.lowClosed
      and P.low is null
      and @1900-01-01T00:00:00.000Z in P

define _00F_TestWhenAgedRangeNull:
  Patient.whenAged(null as Interval<System.Quantity>) is null

//* _01_ define fluent function toInterval(choice Choice<FHIR.date, FHIR.dateTime, FHIR.Period, FHIR.Timing, FHIR.instant, FHIR.string, FHIR.Age, FHIR.Range>):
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

define _01_TestToIntervalAge:
  (FHIR.Age { value: FHIR.decimal { value: 50.0 }, unit: FHIR.string { value: 'years' }, system: FHIR.uri { value: 'http://unitsofmeasure.org' }, code: FHIR.code { value: 'a' } }).toInterval()
    = Patient.whenAged(50 years)

define _01_TestToIntervalRange:
  (FHIR.Range {
    low: FHIR.SimpleQuantity { value: FHIR.decimal { value: 50.0 }, unit: FHIR.string { value: 'years' }, system: FHIR.uri { value: 'http://unitsofmeasure.org' }, code: FHIR.code { value: 'a' } },
    high: FHIR.SimpleQuantity { value: FHIR.decimal { value: 51.0 }, unit: FHIR.string { value: 'years' }, system: FHIR.uri { value: 'http://unitsofmeasure.org' }, code: FHIR.code { value: 'a' } }
  }).toInterval()
    = Patient.whenAged(Interval[50 years, 51 years])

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

//* _03A_ define fluent function startOfDay(dateTime DateTime):
define _03A_TestStartOfDay:
  @2024-01-10T20:30:15.250-05:00.startOfDay() = @2024-01-10T00:00:00.000-05:00
    and @2024-01-10T00:00:00.000Z.startOfDay() = @2024-01-10T00:00:00.000Z

// The date is taken in the value's own timezone offset
define _03A_TestStartOfDayOffset:
  @2024-01-11T03:00:00.000Z.startOfDay() = @2024-01-11T00:00:00.000Z
    and @2024-01-10T22:00:00.000-05:00.startOfDay() = @2024-01-10T00:00:00.000-05:00

// The precision of the given value is preserved, so the comparison is certain
define _03A_TestStartOfDayPrecision:
  @2024-01-10T20:30-05:00.startOfDay() = @2024-01-10T00:00-05:00
    and @2024-01-10T20-05:00.startOfDay() = @2024-01-10T00-05:00
    and @2024-01-10T.startOfDay() = @2024-01-10T
    and @2024-01T.startOfDay() = @2024-01T

define _03A_TestStartOfDayNull:
  (null as DateTime).startOfDay() is null

//* _03B_ define fluent function endOfDay(dateTime DateTime):
define _03B_TestEndOfDay:
  @2024-01-10T20:30:15.250-05:00.endOfDay() = @2024-01-10T23:59:59.999-05:00
    and @2024-01-10T23:59:59.999Z.endOfDay() = @2024-01-10T23:59:59.999Z

define _03B_TestEndOfDayPrecision:
  @2024-01-10T20:30-05:00.endOfDay() = @2024-01-10T23:59-05:00
    and @2024-01-10T.endOfDay() = @2024-01-10T

// The start and end of the day cover the whole date
define _03B_TestWholeDay:
  Interval[@2024-01-10T20:30:00.000-05:00.startOfDay(), @2024-01-10T20:30:00.000-05:00.endOfDay()]
    = Interval[@2024-01-10T00:00:00.000-05:00, @2024-01-11T00:00:00.000-05:00)
    and @2024-01-10T23:59:59.999-05:00 during Interval[@2024-01-10T20:30:00.000-05:00.startOfDay(), @2024-01-10T20:30:00.000-05:00.endOfDay()]

define _03B_TestEndOfDayNull:
  (null as DateTime).endOfDay() is null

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

// TODO: Need modifier extension on backbone element examples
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

// _22_ through _26A_, _26C_ through _50_, _72_, and the Condition and AllergyIntolerance authorDateTime tests
// moved to ConditionCommonTests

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

// _51_ through _68_, _73_, _78B_, _78D_, and the Observation and DiagnosticReport authorDateTime tests moved to
// ObservationCommonTests

// _73A_ and _75_ (Procedure and ServiceRequest mostRecent) moved to ServiceCommonTests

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
define function TaskStatuses(tasks List<FHIR.Task>):
  tasks T return all T.status.value

define _75E_TestFulfillmentTasks:
  TaskStatuses((singleton from ([MedicationRequest] R where R.id = 'rejected-example')).fulfillmentTasks()) = { 'rejected' }
    and TaskStatuses((singleton from ([MedicationRequest] R where R.id = 'example')).fulfillmentTasks()) = { 'completed' }
    and TaskStatuses((singleton from ([MedicationRequest] R where R.id = 'contained-rejected-example')).fulfillmentTasks()) = { 'rejected' }
    and TaskStatuses((singleton from ([ServiceRequest] R where R.id = 'contained-completed-example')).fulfillmentTasks()) = { 'completed' }
    and TaskStatuses((singleton from ([CommunicationRequest] R where R.id = 'rejected-example')).fulfillmentTasks()) = { 'rejected' }
    and TaskStatuses((singleton from ([RequestGroup] R where R.id = 'rejected-example')).fulfillmentTasks()) = { 'rejected' }
    and TaskStatuses((singleton from ([RequestGroup] R where R.id = 'contained-rejected-example')).fulfillmentTasks()) = { 'rejected' }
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

// A final period of less than 24 hours is not included
define _76A_TestToDayNumbersPartialDay:
  Interval[@2024-01-10T20:00:00.000Z, @2024-01-13T08:00:00.000Z].toDayNumbers() = { 1, 2 }
    and Interval[@2024-01-10T20:00:00.000Z, @2024-01-12T20:00:00.000Z].toDayNumbers() = { 1, 2 }

// FHIR-59689: an interval of less than 24 hours has no complete days (previously an invalid interval error)
define _76B_TestToDayNumbersLessThanOneDay:
  not exists Interval[@2024-01-10T20:00:00.000Z, @2024-01-11T08:00:00.000Z].toDayNumbers()
    and not exists Interval[@2024-01-10T20:00:00.000Z, @2024-01-10T20:00:00.000Z].toDayNumbers()
    and Interval[@2024-01-10T20:00:00.000Z, @2024-01-11T08:00:00.000Z].toDayNumbers() is not null

// FHIR-59691: 20:00-05:00 to 00:30Z two days later is 23.5 elapsed hours, although the recorded clock values are 28.5
// hours apart, so there is no complete day (previously an invalid interval error)
define _76C_TestToDayNumbersOffsets:
  not exists Interval[@2024-01-10T20:00:00.000-05:00, @2024-01-12T00:30:00.000Z].toDayNumbers()
    and Interval[@2024-01-10T20:00:00.000-05:00, @2024-01-12T02:00:00.000Z].toDayNumbers() = { 1 }

// An interval without both a start and an end (e.g. an encounter in progress) has no day numbers
define _76D_TestToDayNumbersNoEnd:
  Interval[@2024-01-10T20:00:00.000Z, null).toDayNumbers() is null
    and Interval[@2024-01-10T20:00:00.000Z, null].toDayNumbers() is null
    and Interval[null, @2024-01-10T20:00:00.000Z].toDayNumbers() is null
    and (null as Interval<DateTime>).toDayNumbers() is null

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

// Each day is a complete 24-hour period from the start of the interval, and a final partial day is not included
define _77C_TestDaysInPeriodPartialDay:
  ((Interval[@2024-01-10T20:00:00.000Z, @2024-01-13T08:00:00.000Z].daysInPeriod()) D
    return Tuple { dayIndex: D.dayIndex, dayPeriod: D.dayPeriod })
  = {
    Tuple { dayIndex: 1, dayPeriod: Interval[@2024-01-10T20:00:00.000Z, @2024-01-11T20:00:00.000Z) },
    Tuple { dayIndex: 2, dayPeriod: Interval[@2024-01-11T20:00:00.000Z, @2024-01-12T20:00:00.000Z) }
  }

// FHIR-59691: no day has an empty (invalid) period, including when the start and end have different timezone offsets
define _77D_TestDaysInPeriodOffsets:
  not exists Interval[@2024-01-10T20:00:00.000-05:00, @2024-01-12T00:30:00.000Z].daysInPeriod()
    and ((Interval[@2024-01-10T20:00:00.000-05:00, @2024-01-12T02:00:00.000Z].daysInPeriod()) D return D.dayPeriod)
      = { Interval[@2024-01-10T20:00:00.000-05:00, @2024-01-11T20:00:00.000-05:00) }

define _77E_TestDaysInPeriodLessThanOneDay:
  not exists Interval[@2024-01-10T20:00:00.000Z, @2024-01-11T08:00:00.000Z].daysInPeriod()

define _77F_TestDaysInPeriodNoEnd:
  Interval[@2024-01-10T20:00:00.000Z, null).daysInPeriod() is null

//* _77A_ define fluent function daysInPeriod(period Interval<DateTime>):
// This is a debug test for _77_ above, can be deleted once that issue is resolved
define _77A_TestDaysInPeriod2:
  (Interval[@2024-01-01, @2024-01-10]).daysInPeriod()

//* _77B_ define fluent function daysInPeriod(period Interval<DateTime>):
// This is a debug test for _77_ above, can be deleted once that issue is resolved
define _77B_TestDaysInPeriod3:
  (Interval[@2024-01-01T00:00:00.000, @2024-01-10T00:00:00.000]).daysInPeriod()

//* _78_ Temporal accessors: the relevantPeriod() and authorDateTime() functions are now defined in the area libraries,
// and their tests moved to the corresponding test libraries: _78A_ to EncounterCommonTests; _78B_, _78D_, and the
// Observation and DiagnosticReport authorDateTime tests to ObservationCommonTests; _78C_, _78F_, _78G_, and the
// ServiceRequest and DeviceRequest authorDateTime tests to ServiceCommonTests; the Condition and AllergyIntolerance tests
// to ConditionCommonTests; and _78E_ and the Immunization and MedicationRequest authorDateTime tests to
// MedicationCommonTests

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

//* _80_ FHIRHelpers: conversions that honor the time-precision and quantity-precision extensions
// The ToDateTime(dateTime), ToTime(time), and ToDecimal(decimal) conversions (and so the implicit conversions, getValue(),
// ToValue(), and ToQuantity(), which use them) honor the precision given by a time-precision or quantity-precision
// extension on the primitive. Each test compares using equivalence (~), which is false when the precisions differ.
define function TimePrecision(precision String):
  FHIR.Extension {
    url: FHIR.uri { value: 'http://hl7.org/fhir/StructureDefinition/time-precision' },
    value: FHIR.code { value: precision }
  }

define function QuantityPrecision(precision Integer):
  FHIR.Extension {
    url: FHIR.uri { value: 'http://hl7.org/fhir/StructureDefinition/quantity-precision' },
    value: FHIR.integer { value: precision }
  }

//* _80A_ define function ToDateTime(value dateTime):
define _80A_TestToDateTimeNoPrecision:
  FHIRHelpers.ToDateTime(FHIR.dateTime { value: @2014-02-01T10:30:15.250Z }) ~ @2014-02-01T10:30:15.250Z

define _80A_TestToDateTimeMillisecondPrecision:
  FHIRHelpers.ToDateTime(FHIR.dateTime { value: @2014-02-01T10:30:15.250Z, extension: { TimePrecision('ms') } }) ~ @2014-02-01T10:30:15.250Z

define _80A_TestToDateTimeSecondPrecision:
  FHIRHelpers.ToDateTime(FHIR.dateTime { value: @2014-02-01T10:30:15.250Z, extension: { TimePrecision('s') } }) ~ @2014-02-01T10:30:15Z

define _80A_TestToDateTimeMinutePrecision:
  FHIRHelpers.ToDateTime(FHIR.dateTime { value: @2014-02-01T10:30:00Z, extension: { TimePrecision('min') } }) ~ @2014-02-01T10:30Z
    and not (FHIRHelpers.ToDateTime(FHIR.dateTime { value: @2014-02-01T10:30:00Z, extension: { TimePrecision('min') } }) ~ @2014-02-01T10:30:00Z)

define _80A_TestToDateTimeHourPrecision:
  FHIRHelpers.ToDateTime(FHIR.dateTime { value: @2014-02-01T10:00:00Z, extension: { TimePrecision('h') } }) ~ @2014-02-01T10Z

define _80A_TestToDateTimeDayPrecision:
  (FHIRHelpers.ToDateTime(FHIR.dateTime { value: @2014-02-01T00:00:00Z, extension: { TimePrecision('d') } })) D
    return year from D = 2014 and month from D = 2 and day from D = 1 and hour from D is null

define _80A_TestToDateTimeMonthPrecision:
  (FHIRHelpers.ToDateTime(FHIR.dateTime { value: @2014-02-01T00:00:00Z, extension: { TimePrecision('mo') } })) D
    return year from D = 2014 and month from D = 2 and day from D is null

define _80A_TestToDateTimeYearPrecision:
  (FHIRHelpers.ToDateTime(FHIR.dateTime { value: @2014-02-01T00:00:00Z, extension: { TimePrecision('a') } })) D
    return year from D = 2014 and month from D is null

// A precision that is not a valid precision for a dateTime (wk is not in the time-duration-units value set) results in null
define _80A_TestToDateTimeInvalidPrecision:
  FHIRHelpers.ToDateTime(FHIR.dateTime { value: @2014-02-01T10:30:15Z, extension: { TimePrecision('wk') } }) is null

// The implicit conversion uses ToDateTime
define _80A_TestToDateTimeImplicit:
  (FHIR.dateTime { value: @2014-02-01T10:30:00Z, extension: { TimePrecision('min') } }) ~ @2014-02-01T10:30Z

//* _80B_ define function ToTime(value time):
define _80B_TestToTimeNoPrecision:
  FHIRHelpers.ToTime(FHIR.time { value: @T10:30:15 }) ~ @T10:30:15

define _80B_TestToTimeSecondPrecision:
  FHIRHelpers.ToTime(FHIR.time { value: @T10:30:15.250, extension: { TimePrecision('s') } }) ~ @T10:30:15

define _80B_TestToTimeMinutePrecision:
  FHIRHelpers.ToTime(FHIR.time { value: @T10:30:00, extension: { TimePrecision('min') } }) ~ @T10:30
    and not (FHIRHelpers.ToTime(FHIR.time { value: @T10:30:00, extension: { TimePrecision('min') } }) ~ @T10:30:00)

define _80B_TestToTimeHourPrecision:
  FHIRHelpers.ToTime(FHIR.time { value: @T10:00:00, extension: { TimePrecision('h') } }) ~ @T10

define _80B_TestToTimeImplicit:
  (FHIR.time { value: @T10:30:00, extension: { TimePrecision('min') } }) ~ @T10:30

//* _80C_ define function ToDecimal(value decimal):
// ToString shows the precision of the decimal (6.3 with a precision of 2 is 6.30)
define _80C_TestToDecimalNoPrecision:
  ToString(FHIRHelpers.ToDecimal(FHIR.decimal { value: 6.3 })) = '6.3'

define _80C_TestToDecimalIncreasesPrecision:
  ToString(FHIRHelpers.ToDecimal(FHIR.decimal { value: 6.3, extension: { QuantityPrecision(2) } })) = '6.30'

define _80C_TestToDecimalRoundsToPrecision:
  FHIRHelpers.ToDecimal(FHIR.decimal { value: 3.14159, extension: { QuantityPrecision(2) } }) = 3.14

define _80C_TestToDecimalImplicit:
  ToString(FHIR.decimal { value: 6.3, extension: { QuantityPrecision(2) } }) = '6.30'

//* _80D_ define function ToQuantity(quantity FHIR.Quantity) (and ToQuantityIgnoringComparator):
define "Quantity With Precision":
  FHIR.Quantity {
    value: FHIR.decimal { value: 6.3, extension: { QuantityPrecision(2) } },
    unit: FHIR.string { value: 'mmol/L' },
    system: FHIR.uri { value: 'http://unitsofmeasure.org' },
    code: FHIR.code { value: 'mmol/L' }
  }

define _80D_TestToQuantity:
  (FHIRHelpers.ToQuantity("Quantity With Precision")) Q
    return ToString(Q.value) = '6.30' and Q.unit = 'mmol/L'

define _80D_TestToQuantityIgnoringComparator:
  (FHIRHelpers.ToQuantityIgnoringComparator("Quantity With Precision")) Q
    return ToString(Q.value) = '6.30' and Q.unit = 'mmol/L'

//* _80E_ define function getValue(primitive dateTime/time/decimal) and ToValue(value Choice<...>):
define _80E_TestGetValueDateTime:
  FHIRHelpers.getValue(FHIR.dateTime { value: @2014-02-01T10:30:00Z, extension: { TimePrecision('min') } }) ~ @2014-02-01T10:30Z

define _80E_TestGetValueTime:
  FHIRHelpers.getValue(FHIR.time { value: @T10:30:00, extension: { TimePrecision('min') } }) ~ @T10:30

define _80E_TestGetValueDecimal:
  ToString(FHIRHelpers.getValue(FHIR.decimal { value: 6.3, extension: { QuantityPrecision(2) } })) = '6.30'

define _80E_TestToValueDateTime:
  FHIRHelpers.ToValue(FHIR.dateTime { value: @2014-02-01T10:30:00Z, extension: { TimePrecision('min') } }) ~ @2014-02-01T10:30Z

define _80E_TestToValueTime:
  FHIRHelpers.ToValue(FHIR.time { value: @T10:30:00, extension: { TimePrecision('min') } }) ~ @T10:30

define _80E_TestToValueDecimal:
  ToString(FHIRHelpers.ToValue(FHIR.decimal { value: 6.3, extension: { QuantityPrecision(2) } }) as Decimal) = '6.30'

//* _80G_ define function ToDateTime(value instant):
define _80G_TestToDateTimeInstantNoPrecision:
  FHIRHelpers.ToDateTime(FHIR.instant { value: @2014-02-01T10:30:15.250Z }) ~ @2014-02-01T10:30:15.250Z

define _80G_TestToDateTimeInstantMinutePrecision:
  FHIRHelpers.ToDateTime(FHIR.instant { value: @2014-02-01T10:30:00.000Z, extension: { TimePrecision('min') } }) ~ @2014-02-01T10:30Z

define _80G_TestInstantImplicit:
  (FHIR.instant { value: @2014-02-01T10:30:00.000Z, extension: { TimePrecision('min') } }) ~ @2014-02-01T10:30Z

define _80G_TestGetValueInstant:
  FHIRHelpers.getValue(FHIR.instant { value: @2014-02-01T10:30:00.000Z, extension: { TimePrecision('min') } }) ~ @2014-02-01T10:30Z

define _80G_TestToValueInstant:
  FHIRHelpers.ToValue(FHIR.instant { value: @2014-02-01T10:30:00.000Z, extension: { TimePrecision('min') } }) ~ @2014-02-01T10:30Z

//* _80H_ define function ToInterval(period FHIR.Period):
define _80H_TestToIntervalPeriodPrecision:
  FHIRHelpers.ToInterval(FHIR.Period {
    start: FHIR.dateTime { value: @2014-02-01T00:00:00Z, extension: { TimePrecision('d') } },
    end: FHIR.dateTime { value: @2014-02-03T10:30:00Z, extension: { TimePrecision('min') } }
  }) ~ Interval[DateTime(2014, 2, 1, null, null, null, null, 0), @2014-02-03T10:30Z]

define _80H_TestToIntervalPeriodOpenStart:
  FHIRHelpers.ToInterval(FHIR.Period {
    end: FHIR.dateTime { value: @2014-02-03T10:30:00Z, extension: { TimePrecision('min') } }
  }) ~ Interval(null, @2014-02-03T10:30Z]

define _80H_TestPeriodImplicit:
  (FHIR.Period {
    start: FHIR.dateTime { value: @2014-02-01T10:00:00Z, extension: { TimePrecision('h') } },
    end: FHIR.dateTime { value: @2014-02-03T10:30:00Z, extension: { TimePrecision('min') } }
  }) ~ Interval[@2014-02-01T10Z, @2014-02-03T10:30Z]

// Interval boundaries (see the Interval Boundaries topic of the type mapping): a missing Period.start is an open null
// boundary, a missing Period.end is a closed null boundary, and a Period.end with a data-absent-reason (and no value)
// is an open null boundary
define DataAbsentReasonUnknown:
  FHIR.Extension {
    url: FHIR.uri { value: 'http://hl7.org/fhir/StructureDefinition/data-absent-reason' },
    value: FHIR.code { value: 'unknown' }
  }

define _80H_TestToIntervalPeriodNoEnd:
  (FHIRHelpers.ToInterval(FHIR.Period {
    start: FHIR.dateTime { value: @2014-02-01T10:30:00.000Z }
  })) P
    return P.low ~ @2014-02-01T10:30:00.000Z and P.lowClosed and P.high is null and P.highClosed

define _80H_TestToIntervalPeriodEndUnknown:
  (FHIRHelpers.ToInterval(FHIR.Period {
    start: FHIR.dateTime { value: @2014-02-01T10:30:00.000Z },
    end: FHIR.dateTime { extension: { DataAbsentReasonUnknown } }
  })) P
    return P.low ~ @2014-02-01T10:30:00.000Z and P.lowClosed and P.high is null and P.highClosed is false

define _80H_TestToIntervalPeriodStartUnknown:
  (FHIRHelpers.ToInterval(FHIR.Period {
    start: FHIR.dateTime { extension: { DataAbsentReasonUnknown } },
    end: FHIR.dateTime { value: @2014-02-03T10:30:00.000Z }
  })) P
    return P.low is null and P.lowClosed is false and P.high ~ @2014-02-03T10:30:00.000Z and P.highClosed

// An interval whose boundaries are both null is not itself null. Note: the CQL engine (5.5.0) incorrectly evaluates an
// interval selector whose boundaries are both null as null, so this test fails with that engine
define _80H_TestToIntervalPeriodBothUnknown:
  (FHIRHelpers.ToInterval(FHIR.Period {
    end: FHIR.dateTime { extension: { DataAbsentReasonUnknown } }
  })) P
    return P is not null and P.low is null and P.lowClosed is false and P.high is null and P.highClosed is false

//* _80I_ define function ToInterval(range FHIR.Range):
// The boundaries of a Range are inclusive, and a missing low or high is an open null (unknown) boundary
define function MgQuantity(value Decimal):
  FHIR.SimpleQuantity { value: FHIR.decimal { value: value }, unit: FHIR.string { value: 'mg' }, system: FHIR.uri { value: 'http://unitsofmeasure.org' }, code: FHIR.code { value: 'mg' } }

define _80I_TestToIntervalRange:
  FHIRHelpers.ToInterval(FHIR.Range { low: MgQuantity(10.0), high: MgQuantity(100.0) }) ~ Interval[10.0 'mg', 100.0 'mg']

define _80I_TestToIntervalRangeNoHigh:
  (FHIRHelpers.ToInterval(FHIR.Range { low: MgQuantity(10.0) })) R
    return R.low ~ 10.0 'mg' and R.lowClosed and R.high is null and R.highClosed is false

define _80I_TestToIntervalRangeNoLow:
  (FHIRHelpers.ToInterval(FHIR.Range { high: MgQuantity(100.0) })) R
    return R.low is null and R.lowClosed is false and R.high ~ 100.0 'mg' and R.highClosed

// An interval whose boundaries are both null is not itself null. Note: the CQL engine (5.5.0) incorrectly evaluates an
// interval selector whose boundaries are both null as null, so this test fails with that engine
define _80I_TestToIntervalRangeNoBoundaries:
  (FHIRHelpers.ToInterval(FHIR.Range { id: null })) R
    return R is not null and R.low is null and R.lowClosed is false and R.high is null and R.highClosed is false

define _80I_TestToIntervalRangeNull:
  FHIRHelpers.ToInterval(null as FHIR.Range) is null

//* _80F_ Precision extensions in resource data
// Observation/precision-example has an effectiveDateTime of 2014-02-01T10:00:00Z with a time-precision of min, and a
// valueQuantity of 6.3 mmol/L with a quantity-precision of 2
define "Precision Observation": singleton from ([Observation] O where O.id = 'precision-example')

define _80F_TestEffectiveDateTimePrecision:
  "Precision Observation".effective ~ @2014-02-01T10:00Z

define _80F_TestValueQuantityPrecision:
  ("Precision Observation".value as FHIR.Quantity) Q
    return ToString(Q.value) = '6.30' and Q.unit = 'mmol/L'

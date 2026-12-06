/*
@description: Common terminologies and functions used in FHIR-based CQL artifacts
@comment: Functions that are specific to particular areas of the FHIR information model are defined in libraries
aligned with the patterns topics of this implementation guide: PatientCommon (patient age, name, deceased, and sex
parameter for clinical use), EncounterCommon (encounters), ConditionCommon (conditions and allergies and
intolerances), ObservationCommon (observations and diagnostic reports), ServiceCommon (procedures, service
requests, and devices), MedicationCommon (medication and immunization resources), and ClaimCommon and
ClaimElements (financial resources). Functions previously defined in FHIRCommon have moved to these libraries (see
https://jira.hl7.org/browse/FHIR-60026 and https://jira.hl7.org/browse/FHIR-58912).
*/
library FHIRCommon version '3.0.0'

using FHIR version '4.0.1'

include FHIRHelpers version '4.0.2'

codesystem "LOINC": 'http://loinc.org'
codesystem "SNOMEDCT": 'http://snomed.info/sct'
codesystem "ICD10CM": 'http://hl7.org/fhir/sid/icd-10-cm'
codesystem "RequestIntent": 'http://hl7.org/fhir/request-intent'
codesystem "TaskCodeSystem": 'http://hl7.org/fhir/CodeSystem/task-code'

//Task codes
code "Fulfill": 'fulfill' from "TaskCodeSystem" display 'Fulfill the focal request'

context Patient

/*
@description: Returns the date when the given patient turned the given age
*/
define fluent function whenTurned(patient FHIR.Patient, age System.Quantity):
  case
    when age.unit in { 'year', 'years' } then ToDateTime(patient.birthDate) + age
    else patient.birthDateTime() + age
  end

/*
@description: Returns the interval of time during which the patient was the given age
*/
define fluent function whenAged(patient FHIR.Patient, age System.Quantity):
  case
    when age.unit in { 'year', 'years' } then Interval[ToDateTime(patient.birthDate) + age, ToDateTime(patient.birthDate) + age + 1 year)
    when age.unit in { 'month', 'months' } then Interval[patient.birthDateTime() + age, patient.birthDateTime() + age + 1 month)
    when age.unit in { 'week', 'weeks' } then Interval[patient.birthDateTime() + age, patient.birthDateTime() + age + 1 week)
    when age.unit in { 'day', 'days' } then Interval[patient.birthDateTime() + age, patient.birthDateTime() + age + 1 day)
    else null
  end

/*
@description: Returns the interval of time during which the patient was aged in the given range
@comment: If the range has no high value (e.g. 65 years or older), the resulting interval has no end (i.e. it is
closed and unbounded at the end), and if the range has no low value, the resulting interval has no start.
*/
define fluent function whenAged(patient FHIR.Patient, ageRange Interval<System.Quantity>):
  if ageRange is null then null
  else if ageRange.high is null then Interval[patient.whenAged(ageRange.low).low, null]
  else Interval[patient.whenAged(ageRange.low).low, patient.whenAged(ageRange.high).high)

/*
@description: Normalizes a value that is a choice of timing-valued types to an equivalent interval
@comment: Normalizes a choice type of FHIR.date, FHIR.dateTime, FHIR.Period, FHIR.Timing, FHIR.instant, FHIR.string, FHIR.Age, or FHIR.Range types
to an equivalent interval. This selection of choice types is a superset of the majority of choice types that are used as possible
representations for timing-valued elements in FHIR, allowing this function to be used across any resource.

The input can be provided as a date, dateTime, Period, Timing, instant, string, Age, or Range.
The intent of this function is to provide a clear and concise mechanism to treat single
elements that have multiple possible representations as intervals so that logic doesn't have to account
for the variability. More complex calculations (such as medication request period or dispense period
calculation) need specific guidance and consideration. That guidance may make use of this function, but
the focus of this function is on single element calculations where the semantics are unambiguous.
If the input is a date, the result is a DateTime Interval beginning and ending on that date, converted to a DateTime.
If the input is a dateTime, the result is a DateTime Interval beginning and ending on that dateTime.
If the input is a Period, the result is a DateTime Interval.
If the input is a Timing, an error is raised indicating a single interval cannot be computed from a Timing.
If the input is an instant, the result is a DateTime Interval beginning and ending on that instant.
If the input is a string, an error is raised indicating a single interval cannot be computed from a string.
If the input is an Age, the result is the interval during which the patient was that age.
If the input is a Range, the result is the interval during which the patient was the low age to the high age in the range.

NOTE: Due to the
complexity of determining a single interval from a Timing or String type, this function will throw a run-time exception if it is used
with a Timing or String.
*/
define fluent function toInterval(choice Choice<FHIR.date, FHIR.dateTime, FHIR.Period, FHIR.Timing, FHIR.instant, FHIR.string, FHIR.Age, FHIR.Range>):
  case
    when choice is FHIR.date then
      Interval[ToDateTime(FHIRHelpers.ToDate(choice as FHIR.date)), ToDateTime(FHIRHelpers.ToDate(choice as FHIR.date))]
    when choice is FHIR.dateTime then
      Interval[FHIRHelpers.ToDateTime(choice as FHIR.dateTime), FHIRHelpers.ToDateTime(choice as FHIR.dateTime)]
    when choice is FHIR.Period then
      FHIRHelpers.ToInterval(choice as FHIR.Period)
    when choice is FHIR.instant then
      Interval[FHIRHelpers.ToDateTime(choice as FHIR.instant), FHIRHelpers.ToDateTime(choice as FHIR.instant)]
    when choice is FHIR.Age then
      Patient.whenAged(FHIRHelpers.ToQuantity(choice as FHIR.Age))
    when choice is FHIR.Range then
      Patient.whenAged(FHIRHelpers.ToInterval(choice as FHIR.Range))
    when choice is FHIR.Timing then
      Message(null as Interval<DateTime>, true, 'NOT_IMPLEMENTED', 'Error', 'Calculation of an interval from a Timing value is not supported')
    when choice is FHIR.string then
      Message(null as Interval<DateTime>, true, 'NOT_IMPLEMENTED', 'Error', 'Calculation of an interval from a String value is not supported')
    else
      null as Interval<DateTime>
  end

/*
@description: Given an interval, returns true if the interval has a starting boundary specified
(i.e. the starting boundary of the interval is not null, and the start of the interval is not the minimum DateTime value)
*/
define fluent function hasStart(period Interval<DateTime>):
  not (
    period.low is null
      or start of period = minimum DateTime
  )

/*
@description: Given an interval, returns true if the interval has an ending boundary specified
(i.e. the ending boundary of the interval is not null, and the end of the interval is not the maximum DateTime value)
*/
define fluent function hasEnd(period Interval<DateTime>):
  not (
    period.high is null
      or end of period = maximum DateTime
  )

/*
@description: Returns midnight at the start of the date of the given date time, with the precision and timezone offset
of the given date time
@comment: The date is the date of the given value in its own timezone offset, so the result is midnight where the value
was recorded, not where the logic is evaluated. Preserving the precision of the given date time ensures that comparing
the result with date times at that precision does not produce an uncertain result. A date time with less than day
precision is returned unchanged, and a null date time returns null. For example, `@2024-01-10T20:30:00.000-05:00.startOfDay()` is
`@2024-01-10T00:00:00.000-05:00`, and `@2024-01-10T20:30-05:00.startOfDay()` is `@2024-01-10T00:00-05:00`.
*/
define fluent function startOfDay(dateTime DateTime):
  if dateTime is null then null
  else DateTime(
    year from dateTime,
    month from dateTime,
    day from dateTime,
    if hour from dateTime is not null then 0 else null,
    if minute from dateTime is not null then 0 else null,
    if second from dateTime is not null then 0 else null,
    if millisecond from dateTime is not null then 0 else null,
    timezoneoffset from dateTime
  )

/*
@description: Returns the last instant of the date of the given date time, at the precision and with the timezone offset
of the given date time
@comment: The date is the date of the given value in its own timezone offset (see `startOfDay()`). The result is the
latest value on that date at the precision of the given date time, so that `Interval[dateTime.startOfDay(),
dateTime.endOfDay()]` covers the whole date. A date time with less than day precision is returned unchanged, and a null date time returns
null. For
example, `@2024-01-10T20:30:00.000-05:00.endOfDay()` is `@2024-01-10T23:59:59.999-05:00`, and
`@2024-01-10T20:30-05:00.endOfDay()` is `@2024-01-10T23:59-05:00`.
*/
define fluent function endOfDay(dateTime DateTime):
  if dateTime is null then null
  else DateTime(
    year from dateTime,
    month from dateTime,
    day from dateTime,
    if hour from dateTime is not null then 23 else null,
    if minute from dateTime is not null then 59 else null,
    if second from dateTime is not null then 59 else null,
    if millisecond from dateTime is not null then 999 else null,
    timezoneoffset from dateTime
  )

/*
@description: Returns the end of the given timing value (normalized to an interval using `toInterval()`) if the interval has an
ending boundary specified, otherwise, returns the start
*/
define fluent function latest(choice Choice<FHIR.dateTime, FHIR.Period, FHIR.Age, FHIR.Range>):
  (choice.toInterval()) period
    return
      if (period.hasEnd()) then end of period
      else start of period

/*
@description: Returns the start of the given timing value (normalized to an interval using `toInterval()`) if the interval has a
starting boundary specified, otherwise, returns the end
*/
define fluent function earliest(choice Choice<FHIR.dateTime, FHIR.Period, FHIR.Age, FHIR.Range>):
  (choice.toInterval()) period
    return
      if (period.hasStart()) then start of period
      else end of period

/*
@description: Returns the resource id from the given segments of a literal reference
@comment: If the reference is version-specific (i.e. the second-to-last segment is `_history`), the resource
id is the segment before `_history`; otherwise, the resource id is the last segment.
*/
define private function ReferenceIdFromSegments(segments List<String>):
  if segments[Count(segments) - 2] = '_history' then segments[Count(segments) - 3]
  else Last(segments)

/*
@description: Returns true if the given reference is to a contained resource
@comment: A reference to a contained resource is a local reference consisting of `#` followed by the id of the
contained resource (e.g. `#med2`); see [Contained Resources](https://hl7.org/fhir/R4/references.html#contained).
Note that a reference of `#` alone is a reference from a contained resource to its containing resource, not a
reference to a contained resource.
*/
define fluent function isContained(reference FHIR.Reference):
  StartsWith(reference.reference, '#')
    and reference.reference != '#'

/*
@description: Returns the resource id of the given reference
@comment: Returns the resource id from the literal reference (`reference.reference`), accounting for
version-specific references (e.g. the resource id of `Condition/123/_history/2` is `123`), relative and
absolute references (see [Literal References](https://hl7.org/fhir/R4/references.html#literal)), and references to
contained resources (e.g. the resource id of `#med2` is `med2`).
NOTE: This function returns only the resource id, not the type of the referenced resource, and it is not
always possible to verify the type of the referenced resource from the reference (e.g. contained references
such as `#abc`, or `urn:uuid` references), so care should be taken to ensure that resource references resolve
to resources of the correct type.
*/
define fluent function resourceId(reference FHIR.Reference):
  if reference.isContained() then Substring(reference.reference, 1)
  else ReferenceIdFromSegments(Split(reference.reference, '/'))

/*
@description: Returns true if the given reference is to the given resource
@comment: Returns true if the `id` element of the given resource exactly equals the resource id of the given
reference. For version-specific references (e.g. `Condition/123/_history/2`), the resource id is the segment
before `_history`, not the version id.
NOTE: This function assumes resources from the same source server.
NOTE: For references to contained resources (e.g. `#med2`), the resource id is the id of the contained
resource, which is only unique within the containing resource, so a contained reference should only be compared
with the contained resources of the resource that has the reference.
NOTE: This function compares only the resource id, not the type of the referenced resource, and it is not
always possible to verify the type of the referenced resource from the reference (e.g. contained references
such as `#abc`, or `urn:uuid` references), so care should be taken to ensure that resource references resolve
to resources of the correct type.
*/
define fluent function references(reference FHIR.Reference, resource FHIR.Resource):
  resource.id = reference.resourceId()

/*
@description: Returns true if the given reference is to the given resourceId
@comment: Returns true if the `resourceId` parameter exactly equals the resource id of the given reference.
For version-specific references (e.g. `Condition/123/_history/2`), the resource id is the segment before
`_history`, not the version id.
NOTE: This function assumes resources from the same source server.
NOTE: For references to contained resources (e.g. `#med2`), the resource id is the id of the contained
resource, which is only unique within the containing resource, so a contained reference should only be compared
with the contained resources of the resource that has the reference.
NOTE: This function compares only the resource id, not the type of the referenced resource, and it is not
always possible to verify the type of the referenced resource from the reference (e.g. contained references
such as `#abc`, or `urn:uuid` references), so care should be taken to ensure that resource references resolve
to resources of the correct type.
*/
define fluent function references(reference FHIR.Reference, resourceId String):
  resourceId = reference.resourceId()

/*
@description: Returns true if any of the given references are to the given resource
@comment: Returns true if the `id` element of the given resource exactly equals the resource id of any of the
given references, accounting for version-specific and contained references.
NOTE: This function assumes resources from the same source server.
NOTE: For references to contained resources (e.g. `#med2`), the resource id is the id of the contained
resource, which is only unique within the containing resource, so a contained reference should only be compared
with the contained resources of the resource that has the reference.
NOTE: This function compares only the resource id, not the type of the referenced resource, and it is not
always possible to verify the type of the referenced resource from the reference (e.g. contained references
such as `#abc`, or `urn:uuid` references), so care should be taken to ensure that resource references resolve
to resources of the correct type.
*/
define fluent function references(references List<FHIR.Reference>, resource FHIR.Resource):
  exists (references R where R.references(resource))

/*
@description: Returns true if any of the given references are to the given resourceId
@comment: Returns true if the `resourceId` parameter exactly equals the resource id of any of the given
references, accounting for version-specific and contained references.
NOTE: This function assumes resources from the same source server.
NOTE: For references to contained resources (e.g. `#med2`), the resource id is the id of the contained
resource, which is only unique within the containing resource, so a contained reference should only be compared
with the contained resources of the resource that has the reference.
NOTE: This function compares only the resource id, not the type of the referenced resource, and it is not
always possible to verify the type of the referenced resource from the reference (e.g. contained references
such as `#abc`, or `urn:uuid` references), so care should be taken to ensure that resource references resolve
to resources of the correct type.
*/
define fluent function references(references List<FHIR.Reference>, resourceId String):
  exists (references R where R.references(resourceId))

/*
@description: Returns true if the given code is in the given codeList
@comment: Returns true if the `code` is equivalent to any of the codes in the given `codeList`, false otherwise.
*/
define fluent function includesCode(codeList List<CodeableConcept>, code Concept):
  exists (codeList C where C ~ code)

/*
@description: Returns the canonical reference to the ValueSet referred to by the codeOptions extension, if present
@comment: This function is usable on any CodeableConcept, and looks for the [codeOptions](https://hl7.org/fhir/extensions/StructureDefinition-codeOptions.html)
extension, returning the canonical reference to the ValueSet identifying the set of possible codes for the activity.
@seealso: [Activity Extent](https://hl7.org/fhir/uv/cql/patterns.html#activity-extent)
*/
define fluent function codeOptions(code CodeableConcept):
  (code.ext('http://hl7.org/fhir/StructureDefinition/codeOptions').value as canonical)

/*
@description: Returns the url portion of the given canonical reference (as a string)
@comment: This function returns the url portion of the given canonical reference (i.e. everything up to but not including the version pipe (`|`) and version).
If the canonical reference does not have a version, this function returns the canonical reference.
For example, given the canonical reference `http://example.org/ValueSet/ABC|123`, this function returns `http://example.org/ValueSet/ABC`.
*/
define fluent function url(canonical FHIR.canonical):
  Split(canonical, '|').first()

/*
@description: Returns the version portion of the given canonical reference (as a string)
@comment: This function returns the version portion of the given canonical reference (i.e. everything after the version pipe (`|`), if present).
If the canonical reference does not have a version, this function returns `null`.
For example, given the canonical reference `http://example.org/ValueSet/ABC|123`, this function returns `123`.
*/
define fluent function version(canonical FHIR.canonical):
  Split(canonical, '|').skip(1).first()

/*
@description: Returns the System.ValueSet instance with the url and version (if present) of the given canonical reference
@comment: This function returns the CQL ValueSet representation of the given canonical reference to a value set,
with the `id` set to the url portion of the canonical reference, and the `version` set to the version portion of the
canonical reference, if present.
For example, given the canonical reference `http://example.org/ValueSet/ABC|123`, this function returns
`ValueSet { id: 'http://example.org/ValueSet/ABC', version: '123' }`.
*/
define fluent function toValueSet(canonical FHIR.canonical):
  System.ValueSet {
    id: canonical.url(),
    version: canonical.version()
  }

/*
@description: Returns the extent of the activity described by the given CodeableConcept, either the CodeableConcept, or a ValueSet
@comment: If the given CodeableConcept has a [codeOptions](https://hl7.org/fhir/extensions/StructureDefinition-codeOptions.html)
extension, this function returns the value set it references (as a CQL ValueSet), indicating that the activity may be any
of the codes in the value set. Otherwise, this function returns the CodeableConcept.
@seealso: [Activity Extent](https://hl7.org/fhir/uv/cql/patterns.html#activity-extent)
*/
define fluent function toActivityExtent(codeableConcept FHIR.CodeableConcept):
  if codeableConcept.codeOptions() is not null
    then codeableConcept.codeOptions().toValueSet()
    else codeableConcept

/*
@description: Returns any extensions defined on the given resource with the specified url
*/
define fluent function exts(domainResource DomainResource, url String):
  domainResource.extension E
    where E.url = url
    return E

/*
@description: Returns the single extension (if present) on the given resource with the specified url.
@comment: This function uses singleton from to ensure that a run-time exception is thrown if there
is more than one extension on the given resource with the specified url.
*/
define fluent function ext(domainResource DomainResource, url String):
  singleton from domainResource.exts(url)

/*
@description: Returns any extensions defined on the given element with the specified url.
*/
define fluent function exts(element Element, url String):
  element.extension E
    where E.url = url
    return E

/*
@description: Returns the single extension (if present) on the given element with the specified url.
@comment: This function uses singleton from to ensure that a run-time exception is thrown if there
is more than one extension on the given element with the specified url.
*/
define fluent function ext(element Element, url String):
  singleton from element.exts(url)

/*
@description: Returns the data absent reason for the given element, if present, null otherwise
@comment: Returns the code of the [data-absent-reason](http://hl7.org/fhir/StructureDefinition/data-absent-reason)
extension on the given element, if present (e.g. `unknown`, `asked-unknown`, `asked-declined`, `not-asked`, or `masked`),
and null otherwise. Note that an element with a data-absent-reason extension and no value is present, but has a null
value, so the result of accessing the element is not null, but the result of converting it to a CQL value is null.
CQL treats all such values as unknown, so logic that needs to distinguish the reason that a value is missing must test
the reason explicitly using this function (see [Missing Information](https://hl7.org/fhir/uv/cql/patterns.html#missing-information)).
*/
define fluent function absentReason(element Element):
  (element.ext('http://hl7.org/fhir/StructureDefinition/data-absent-reason').value as FHIR.code).value

/*
@description: Returns the data absent reasons for the given elements, for use with repeating elements
@comment: Returns the code of the data-absent-reason extension on each of the given elements that has one
(see the absentReason function for a single element).
*/
define fluent function absentReason(elements List<Element>):
  elements E
    where E.absentReason() is not null
    return E.absentReason()

/*
@description: Returns any modifier extensions defined on the given resource with the specified url.
*/
define fluent function modifierExts(domainResource DomainResource, url String):
  domainResource.modifierExtension E
    where E.url = url
    return E

/*
@description: Returns the single modifier extension (if present) on the given resource with the specified url.
@comment: This function uses singleton from to ensure that a run-time exception is thrown if there
is more than one extension on the given resource with the specified url.
*/
define fluent function modifierExt(domainResource DomainResource, url String):
  singleton from domainResource.modifierExts(url)

/*
@description: Returns any modifier extensions defined on the given element with the specified url.
*/
define fluent function modifierExts(element BackboneElement, url String):
  element.modifierExtension E
    where E.url = url
    return E

/*
@description: Returns the single modifier extension (if present) on the given element with the specified url.
@comment: This function uses singleton from to ensure that a run-time exception is thrown if there
is more than one extension on the given element with the specified url.
*/
define fluent function modifierExt(element BackboneElement, url String):
  singleton from element.modifierExts(url)

/*
@description: Returns the birthTime of the patient, if present
@comment: This function returns the value of the birthTime extension, if present, null otherwise.
*/
define fluent function birthTime(patient Patient):
  patient.birthDate.ext('http://hl7.org/fhir/StructureDefinition/patient-birthTime').value as dateTime

/*
@description: Returns the birth date (and time if present) (as a DateTime)
@comment: This function returns the birthTime of the patient, if present, else the birthDate of the patient as a DateTime
*/
define fluent function birthDateTime(patient Patient):
  Coalesce(patient.birthTime().value, patient.birthDate.toDateTime())

/*
@description: Returns a DateTime interval from start to end, with active (i.e. ongoing) semantics 
as determined by the active parameter.
@comment: The interval returned will be closed unless isActive is false and the end date is null.
These semantics ensure that an unknown ending boundary is preserved. 

Note that the CQL Interval that this function returns differs from the 
FHIR.Period datatype in that CQL intervals may have open boundaries while 
a FHIR.Period always has closed boundaries.

As well, if isActive is true, the end date is ignored, as an "active" period is one that is ongoing.
*/
define function Period(start System.DateTime, end System.DateTime, isActive System.Boolean):
  if isActive or end is not null then
    Interval[start, if isActive then null else end]
  else
    Interval[start, null)

/*
@description: Returns true if the given reference is to a resource of the given type with the given id
@comment: The reference may be relative or absolute, and may be version-specific. Unlike the references functions,
this function verifies the type of the referenced resource from the reference, so contained and `urn:uuid` references
are not matched.
*/
define private fluent function isReferenceTo(reference FHIR.Reference, resourceType String, resourceId String):
  reference.resourceId() = resourceId
    and (
      StartsWith(reference.reference, resourceType + '/')
        or PositionOf('/' + resourceType + '/', reference.reference) >= 0
    )

/*
@description: Returns the fulfillment Tasks for the given request, of the given resource type
*/
define private function FulfillmentTasks(request DomainResource, resourceType String):
  ([Task: "Fulfill"] T where T.focus.isReferenceTo(resourceType, request.id))
    union (
      (request.contained C where C is FHIR.Task return C as FHIR.Task) T
        where T.code ~ "Fulfill"
    )

/*
@description: Returns the fulfillment Tasks for the given communication request, i.e. the Tasks with a code of `fulfill` whose focus
is the request, together with any Tasks with a code of `fulfill` that are contained within the request
@comment: Fulfillment Tasks are used to track the fulfillment of a request, including its rejection by the performer
(see [Rejected Requests](https://hl7.org/fhir/uv/cql/patterns.html#rejected-requests)). A source system that does not
track fulfillment independently of the request may surface fulfillment information using one or more Tasks contained
within the request (see [Request Pattern](https://hl7.org/fhir/R4/request.html)). A separate Task is identified by a
focus that references the request, including its type (so a relative, absolute, or version-specific reference). The
focus of a contained fulfillment Task, if specified, references its containing request, so contained Tasks are
identified by their code alone. Note that this function retrieves Task resources, and so introduces a data requirement
for fulfillment Tasks.
*/
define fluent function fulfillmentTasks(communicationRequest FHIR.CommunicationRequest):
  FulfillmentTasks(communicationRequest, 'CommunicationRequest')

/*
@description: Returns the fulfillment Tasks for the given device request, i.e. the Tasks with a code of `fulfill` whose focus
is the request, together with any Tasks with a code of `fulfill` that are contained within the request
@comment: Fulfillment Tasks are used to track the fulfillment of a request, including its rejection by the performer
(see [Rejected Requests](https://hl7.org/fhir/uv/cql/patterns.html#rejected-requests)). A source system that does not
track fulfillment independently of the request may surface fulfillment information using one or more Tasks contained
within the request (see [Request Pattern](https://hl7.org/fhir/R4/request.html)). A separate Task is identified by a
focus that references the request, including its type (so a relative, absolute, or version-specific reference). The
focus of a contained fulfillment Task, if specified, references its containing request, so contained Tasks are
identified by their code alone. Note that this function retrieves Task resources, and so introduces a data requirement
for fulfillment Tasks.
*/
define fluent function fulfillmentTasks(deviceRequest FHIR.DeviceRequest):
  FulfillmentTasks(deviceRequest, 'DeviceRequest')

/*
@description: Returns the fulfillment Tasks for the given medication request, i.e. the Tasks with a code of `fulfill` whose focus
is the request, together with any Tasks with a code of `fulfill` that are contained within the request
@comment: Fulfillment Tasks are used to track the fulfillment of a request, including its rejection by the performer
(see [Rejected Requests](https://hl7.org/fhir/uv/cql/patterns.html#rejected-requests)). A source system that does not
track fulfillment independently of the request may surface fulfillment information using one or more Tasks contained
within the request (see [Request Pattern](https://hl7.org/fhir/R4/request.html)). A separate Task is identified by a
focus that references the request, including its type (so a relative, absolute, or version-specific reference). The
focus of a contained fulfillment Task, if specified, references its containing request, so contained Tasks are
identified by their code alone. Note that this function retrieves Task resources, and so introduces a data requirement
for fulfillment Tasks.
*/
define fluent function fulfillmentTasks(medicationRequest FHIR.MedicationRequest):
  FulfillmentTasks(medicationRequest, 'MedicationRequest')

/*
@description: Returns the fulfillment Tasks for the given request group, i.e. the Tasks with a code of `fulfill` whose focus
is the request, together with any Tasks with a code of `fulfill` that are contained within the request
@comment: Fulfillment Tasks are used to track the fulfillment of a request, including its rejection by the performer
(see [Rejected Requests](https://hl7.org/fhir/uv/cql/patterns.html#rejected-requests)). A source system that does not
track fulfillment independently of the request may surface fulfillment information using one or more Tasks contained
within the request (see [Request Pattern](https://hl7.org/fhir/R4/request.html)). A separate Task is identified by a
focus that references the request, including its type (so a relative, absolute, or version-specific reference). The
focus of a contained fulfillment Task, if specified, references its containing request, so contained Tasks are
identified by their code alone. Note that this function retrieves Task resources, and so introduces a data requirement
for fulfillment Tasks.
*/
define fluent function fulfillmentTasks(requestGroup FHIR.RequestGroup):
  FulfillmentTasks(requestGroup, 'RequestGroup')

/*
@description: Returns the fulfillment Tasks for the given service request, i.e. the Tasks with a code of `fulfill` whose focus
is the request, together with any Tasks with a code of `fulfill` that are contained within the request
@comment: Fulfillment Tasks are used to track the fulfillment of a request, including its rejection by the performer
(see [Rejected Requests](https://hl7.org/fhir/uv/cql/patterns.html#rejected-requests)). A source system that does not
track fulfillment independently of the request may surface fulfillment information using one or more Tasks contained
within the request (see [Request Pattern](https://hl7.org/fhir/R4/request.html)). A separate Task is identified by a
focus that references the request, including its type (so a relative, absolute, or version-specific reference). The
focus of a contained fulfillment Task, if specified, references its containing request, so contained Tasks are
identified by their code alone. Note that this function retrieves Task resources, and so introduces a data requirement
for fulfillment Tasks.
*/
define fluent function fulfillmentTasks(serviceRequest FHIR.ServiceRequest):
  FulfillmentTasks(serviceRequest, 'ServiceRequest')

/*
@description: Returns true if the given communication request has been rejected, i.e. it has a fulfillment Task (either a separate
Task whose focus is the request, or a Task contained within the request) with a status of rejected
@comment: See the fulfillmentTasks function. Note that this function retrieves Task resources, and so introduces a
data requirement for fulfillment Tasks.
*/
define fluent function isRejected(communicationRequest FHIR.CommunicationRequest):
  exists ((communicationRequest.fulfillmentTasks()) T where T.status = 'rejected')

/*
@description: Returns the communication requests in the given list that have not been rejected, i.e. that do not have a
fulfillment Task (either a separate Task whose focus is the request, or a Task contained within the request) with a
status of rejected
@comment: A request may be rejected by the performer using a Task with a code of `fulfill` and a status of
`rejected` (see [Rejected Requests](https://hl7.org/fhir/uv/cql/patterns.html#rejected-requests)). The fulfillment
Task may be a separate resource whose focus is the request, or it may be contained within the request. Because such
a rejection may be associated with any request, logic that is looking for a positive request should ensure that the
request has not been rejected. Note that this function retrieves Task resources, and so introduces a data requirement
for fulfillment Tasks.
*/
define fluent function notRejected(communicationRequests List<FHIR.CommunicationRequest>):
  communicationRequests R
    where not R.isRejected()

/*
@description: Returns true if the given device request has been rejected, i.e. it has a fulfillment Task (either a separate
Task whose focus is the request, or a Task contained within the request) with a status of rejected
@comment: See the fulfillmentTasks function. Note that this function retrieves Task resources, and so introduces a
data requirement for fulfillment Tasks.
*/
define fluent function isRejected(deviceRequest FHIR.DeviceRequest):
  exists ((deviceRequest.fulfillmentTasks()) T where T.status = 'rejected')

/*
@description: Returns the device requests in the given list that have not been rejected, i.e. that do not have a
fulfillment Task (either a separate Task whose focus is the request, or a Task contained within the request) with a
status of rejected
@comment: A request may be rejected by the performer using a Task with a code of `fulfill` and a status of
`rejected` (see [Rejected Requests](https://hl7.org/fhir/uv/cql/patterns.html#rejected-requests)). The fulfillment
Task may be a separate resource whose focus is the request, or it may be contained within the request. Because such
a rejection may be associated with any request, logic that is looking for a positive request should ensure that the
request has not been rejected. Note that this function retrieves Task resources, and so introduces a data requirement
for fulfillment Tasks.
*/
define fluent function notRejected(deviceRequests List<FHIR.DeviceRequest>):
  deviceRequests R
    where not R.isRejected()

/*
@description: Returns true if the given medication request has been rejected, i.e. it has a fulfillment Task (either a separate
Task whose focus is the request, or a Task contained within the request) with a status of rejected
@comment: See the fulfillmentTasks function. Note that this function retrieves Task resources, and so introduces a
data requirement for fulfillment Tasks.
*/
define fluent function isRejected(medicationRequest FHIR.MedicationRequest):
  exists ((medicationRequest.fulfillmentTasks()) T where T.status = 'rejected')

/*
@description: Returns the medication requests in the given list that have not been rejected, i.e. that do not have a
fulfillment Task (either a separate Task whose focus is the request, or a Task contained within the request) with a
status of rejected
@comment: A request may be rejected by the performer using a Task with a code of `fulfill` and a status of
`rejected` (see [Rejected Requests](https://hl7.org/fhir/uv/cql/patterns.html#rejected-requests)). The fulfillment
Task may be a separate resource whose focus is the request, or it may be contained within the request. Because such
a rejection may be associated with any request, logic that is looking for a positive request should ensure that the
request has not been rejected. Note that this function retrieves Task resources, and so introduces a data requirement
for fulfillment Tasks.
*/
define fluent function notRejected(medicationRequests List<FHIR.MedicationRequest>):
  medicationRequests R
    where not R.isRejected()

/*
@description: Returns true if the given request group has been rejected, i.e. it has a fulfillment Task (either a separate
Task whose focus is the request, or a Task contained within the request) with a status of rejected
@comment: See the fulfillmentTasks function. Note that this function retrieves Task resources, and so introduces a
data requirement for fulfillment Tasks.
*/
define fluent function isRejected(requestGroup FHIR.RequestGroup):
  exists ((requestGroup.fulfillmentTasks()) T where T.status = 'rejected')

/*
@description: Returns the request groups in the given list that have not been rejected, i.e. that do not have a
fulfillment Task (either a separate Task whose focus is the request, or a Task contained within the request) with a
status of rejected
@comment: A request may be rejected by the performer using a Task with a code of `fulfill` and a status of
`rejected` (see [Rejected Requests](https://hl7.org/fhir/uv/cql/patterns.html#rejected-requests)). The fulfillment
Task may be a separate resource whose focus is the request, or it may be contained within the request. Because such
a rejection may be associated with any request, logic that is looking for a positive request should ensure that the
request has not been rejected. Note that this function retrieves Task resources, and so introduces a data requirement
for fulfillment Tasks.
*/
define fluent function notRejected(requestGroups List<FHIR.RequestGroup>):
  requestGroups R
    where not R.isRejected()

/*
@description: Returns true if the given service request has been rejected, i.e. it has a fulfillment Task (either a separate
Task whose focus is the request, or a Task contained within the request) with a status of rejected
@comment: See the fulfillmentTasks function. Note that this function retrieves Task resources, and so introduces a
data requirement for fulfillment Tasks.
*/
define fluent function isRejected(serviceRequest FHIR.ServiceRequest):
  exists ((serviceRequest.fulfillmentTasks()) T where T.status = 'rejected')

/*
@description: Returns the service requests in the given list that have not been rejected, i.e. that do not have a
fulfillment Task (either a separate Task whose focus is the request, or a Task contained within the request) with a
status of rejected
@comment: A request may be rejected by the performer using a Task with a code of `fulfill` and a status of
`rejected` (see [Rejected Requests](https://hl7.org/fhir/uv/cql/patterns.html#rejected-requests)). The fulfillment
Task may be a separate resource whose focus is the request, or it may be contained within the request. Because such
a rejection may be associated with any request, logic that is looking for a positive request should ensure that the
request has not been rejected. Note that this function retrieves Task resources, and so introduces a data requirement
for fulfillment Tasks.
*/
define fluent function notRejected(serviceRequests List<FHIR.ServiceRequest>):
  serviceRequests R
    where not R.isRejected()

/*
@description: Returns the day numbers of the complete 24-hour periods in the given interval, i.e. a list of integers
from 1 to the number of complete 24-hour periods from the start of the interval
@comment: Days are 24-hour periods counted from the start of the interval, not calendar days (for calendar days, see the
EncounterCommon hospital day functions). A final period of less than 24 hours is not included, so an interval shorter
than 24 hours results in an empty list. A period is complete when 24 hours have elapsed, so the result is the same
when the start and end of the interval have different timezone offsets (for example, across a daylight saving change).
See `daysInPeriod()` for the periods themselves. If the interval is null, or does not have both a start and an end (see
`hasStart()` and `hasEnd()`), for example an encounter that is still in progress, the result is null.
*/
define fluent function toDayNumbers(period Interval<DateTime>):
  if not period.hasStart() or not period.hasEnd() then null
  else if duration in days between start of period and end of period < 1 then List<Integer>{}
  else
    ( expand { Interval[1, duration in days between start of period and end of period] } ) DayNumber
      where start of period + (24 hours * end of DayNumber) <= end of period
      return end of DayNumber

/*
@description: Returns the complete 24-hour periods in the given interval, each with its day number (starting at 1)
@comment: Each period is closed at the beginning and open at the end, so day N is
`Interval[start of period + 24 hours * (N - 1), start of period + 24 hours * N)`. Days are 24-hour periods counted
from the start of the interval, not calendar days (for calendar days, see the EncounterCommon hospital day
functions). A final period of less than 24 hours is not included, so an interval shorter than 24 hours results in an
empty list, and an interval without both a start and an end results in null (see `toDayNumbers()`).
*/
define fluent function daysInPeriod(period Interval<DateTime>):
  ( period.toDayNumbers() ) DayIndex
    return Tuple {
      dayIndex: DayIndex,
      dayPeriod: Interval[start of period + (24 hours * (DayIndex - 1)), start of period + (24 hours * DayIndex))
    }

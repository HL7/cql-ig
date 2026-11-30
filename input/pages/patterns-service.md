{:toc}

{: #patterns-service}

This topic provides patterns for accessing services and devices in CQL. FHIR defines several resources to represent the proposal, planning, ordering, and performance of services for a patient, principally the [ServiceRequest](https://hl7.org/fhir/R4/servicerequest.html) resource, for requested services, and the [Procedure](https://hl7.org/fhir/R4/procedure.html) resource, for services performed. Devices intended for use by a patient are represented using the [DeviceRequest](https://hl7.org/fhir/R4/devicerequest.html), [Device](https://hl7.org/fhir/R4/device.html), and [DeviceUseStatement](https://hl7.org/fhir/R4/deviceusestatement.html) resources.

The functions used in the examples below are defined in the [ServiceCommon](Library-ServiceCommon.html) library, which content IGs can use by including it, together with the [FHIRCommon](Library-FHIRCommon.html) library. One example also uses the DiagnosticReport `resulted()` function defined in the [ObservationCommon](Library-ObservationCommon.html) library (see [Information in Multiple Resources](#service-information-in-multiple-resources)):

```cql
using FHIR version '4.0.1'

include hl7.fhir.uv.cql.FHIRHelpers version '4.0.2' called FHIRHelpers
include hl7.fhir.uv.cql.FHIRCommon version '3.0.0' called FHIRCommon
include hl7.fhir.uv.cql.ServiceCommon version '3.0.0' called ServiceCommon
include hl7.fhir.uv.cql.ObservationCommon version '3.0.0' called ObservationCommon
```

|Quick Reference||
|---|---|
|Libraries|[ServiceCommon](Library-ServiceCommon.html), [ObservationCommon](Library-ObservationCommon.html), [FHIRCommon](Library-FHIRCommon.html), using the subset of the [standard include block](patterns.html#standard-include-block) shown above|
|Main functions|ServiceCommon: `relevantPeriod()`, `authorDateTime()`, `isCompleted()` and `completed()`, `isOrderIntent()` and `orderIntent()`, `doNotPerform()` (DeviceRequest), `mostRecent()`; ObservationCommon: `resulted()`; FHIRCommon: `references()`, `isRejected()`|
|See also|[Patterns](patterns.html) (including the [Roadmap](patterns.html#roadmap)), [Conventions](conventions.html), [Library Reference](reference.html#shared-library-index)|
{: .grid}

> NOTE: The Procedure, ServiceRequest, and DeviceRequest temporal accessors, and the Procedure and ServiceRequest `mostRecent()` functions, were defined in FHIRCommon in previous versions of this implementation guide, and are now defined in ServiceCommon. The fulfillment and rejection functions (`fulfillmentTasks()`, `isRejected()`, and `notRejected()`) apply to requests generally, and remain in FHIRCommon.

### Modifier Elements
{: #service-modifier-elements}

The ServiceRequest resource defines `status`, `intent`, and `doNotPerform` as [modifier elements](patterns.html#modifier-elements), the DeviceRequest resource defines `status` and `intent` (together with the `doNotPerform` extension described below), and the Procedure, Device, and DeviceUseStatement resources define `status`. Where a profile does not fix the value of these elements, logic should account for every value they may take, as in the examples below.

Note that unlike ServiceRequest, the DeviceRequest resource in FHIR R4 does not have a `doNotPerform` element (the element was added in FHIR R5). A device request that is asking for a device not to be provided is represented in R4 using the [DeviceRequest.doNotPerform](http://hl7.org/fhir/5.0/StructureDefinition/extension-DeviceRequest.doNotPerform) cross-version [modifier extension](patterns.html#modifier-extensions), and the ServiceCommon library defines a `.doNotPerform()` function for DeviceRequest that returns its value (see [Requested Devices](#requested-devices)).

### Requested Services
{: #requested-services}

The ServiceRequest resource represents a proposal, plan, or order for a service to be performed, such as a diagnostic test, a procedure, a referral, or a consultation. The `intent` element distinguishes an order from a proposal or plan, and the ServiceCommon library defines the following functions:

* `.isOrderIntent()` and `.orderIntent()`: An intent of `order`, `original-order`, `reflex-order`, `filler-order`, or `instance-order`

The `status` element indicates whether the request is `active`, `on-hold`, `completed`, `revoked`, `entered-in-error`, or still a `draft`, and the appropriate statuses depend on the intent of the logic. Because `doNotPerform` is a modifier element, logic should also ensure that a request is not a prohibition. Note that systems commonly omit the `doNotPerform` element unless it is true, so the test should be `doNotPerform is not true`, rather than `doNotPerform = false` (see [Missing Information](patterns.html#missing-information)):

```cql
define "Colonoscopy Orders":
  [ServiceRequest: "Colonoscopy"] SR
    where SR.isOrderIntent()
      and SR.status in { 'active', 'completed', 'on-hold' }
      and SR.doNotPerform is not true
```

A request may also be rejected by the performer, which is represented with a fulfillment Task rather than on the request itself, so logic that is concerned with requests that were accepted should exclude rejected requests using the FHIRCommon `isRejected()` or `notRejected()` functions (see [Rejected Requests](patterns.html#rejected-requests)):

```cql
define "Colonoscopy Orders Not Rejected":
  "Colonoscopy Orders" SR
    where not SR.isRejected()
```

The ServiceCommon library defines the [temporal accessors](patterns.html#temporal-accessors) for ServiceRequest:

* `.relevantPeriod()`: The `occurrence` element (when the service is to be performed), as an interval
* `.authorDateTime()`: The `authoredOn` element (when the request was made)

The library also defines a `.mostRecent()` function for a list of service requests, which returns the most recently authored request (see [Most Recent Functions](conventions.html#most-recent-functions)). Note that the time a service was requested and the time it was (or is to be) performed are different questions, and the appropriate element depends on the intent of the logic.

### Procedures Performed
{: #procedures-performed}

The Procedure resource represents an action that is being, or was, performed on or for a patient, including surgical procedures, diagnostic procedures, counseling, and education. The ServiceCommon library defines the following functions:

* `.isCompleted()` and `.completed()`: A status of `completed`
* `.relevantPeriod()`: The `performed` element, as an interval
* `.mostRecent()`: For a list of procedures, the procedure with the latest start of the `performed` element

Note that the Procedure resource in FHIR R4 has no element corresponding to when the procedure was recorded, so no `authorDateTime()` function is defined for Procedure.

```cql
define "Colonoscopy Performed In Last 10 Years":
  [Procedure: "Colonoscopy"] P
    where P.isCompleted()
      and P.relevantPeriod() ends 10 years or less on or before end of "Measurement Period"

define "Most Recent Colonoscopy":
  "Colonoscopy Performed In Last 10 Years".mostRecent()
```

A procedure that was performed to fulfill a request references the request using the `basedOn` element, so logic that needs to establish that an order was fulfilled can use the `references()` function (see [References](patterns.html#references)):

```cql
define "Colonoscopy Orders Fulfilled":
  "Colonoscopy Orders" SR
    with [Procedure: "Colonoscopy"] P
      such that P.basedOn.references(SR)
        and P.isCompleted()
```

A procedure that was not performed is represented with a status of `not-done`, and the reason it was not performed in the `statusReason` element (see [Negation in FHIR](patterns.html#negation-in-fhir), and [Activity Extent](patterns.html#activity-extent) for documenting that a class of procedures was not performed):

```cql
define "Colonoscopy Not Performed":
  [Procedure: "Colonoscopy"] P
    where P.status = 'not-done'
      and P.statusReason in "Patient Declined"
```

#### Procedure Priority
{: #procedure-priority}

The Procedure resource does not have a `priority` element. Where the priority of a procedure is significant, it may be determined from the type of the procedure (the `code` element), or from the `priority` element of the request the procedure fulfills:

```cql
define "Urgent Appendectomies":
  [Procedure: "Appendectomy"] P
    with [ServiceRequest: "Appendectomy"] SR
      such that P.basedOn.references(SR)
        and SR.priority in { 'urgent', 'asap', 'stat' }
```

### Information in Multiple Resources
{: #service-information-in-multiple-resources}

Information about a service may be spread across several resources, and not every resource is present for every service. For example, an imaging procedure may be represented by the order (ServiceRequest), the procedure performed (Procedure), the study (ImagingStudy), the report (DiagnosticReport), and any measurements taken (Observation). Logic should consider how much evidence the intent of the logic requires. If the intent is only that the procedure was performed, the order and the procedure may suffice:

```cql
define "Abdominal CT Performed":
  exists ([Procedure: "Abdominal CT"] P where P.isCompleted())
    or exists ([ServiceRequest: "Abdominal CT"] SR where SR.isOrderIntent() and SR.status = 'completed')
```

If the intent is that the results of the procedure are available, the diagnostic report is the next level of evidence (using the ObservationCommon `resulted()` function, see [Diagnostic Reports](patterns-observation.html#diagnostic-reports)):

```cql
define "Abdominal CT Reported":
  exists (([DiagnosticReport: "Abdominal CT"]).resulted())
```

### Devices
{: #devices}

Devices intended for use by a patient, such as canes, glucose meters, and CPAP machines, are represented using the DeviceRequest resource, for the proposal, planning, or ordering of a device, the Device resource, for the device itself, and the DeviceUseStatement resource, for a record of the use of a device by a patient. Devices used by clinicians in performing a service, or managed as facility resources, such as infusion pumps, are generally not represented with these resources: a request for a service performed using such a device is a ServiceRequest, and its performance is a Procedure.

#### Requested Devices
{: #requested-devices}

As with ServiceRequest, the `intent` of a DeviceRequest distinguishes an order from a proposal or plan, and the ServiceCommon library defines the following functions for DeviceRequest:

* `.isOrderIntent()` and `.orderIntent()`: An intent of `order`, `original-order`, `reflex-order`, `filler-order`, or `instance-order`
* `.doNotPerform()`: The value of the `DeviceRequest.doNotPerform` cross-version modifier extension
* `.relevantPeriod()`: The `occurrence` element (when the device is to be used), as an interval
* `.authorDateTime()`: The `authoredOn` element (when the request was made)

```cql
define "CPAP Orders":
  [DeviceRequest: "CPAP"] DR
    where DR.isOrderIntent()
      and DR.status in { 'active', 'completed', 'on-hold' }
      and DR.doNotPerform() is not true
      and not DR.isRejected()
```

As with the ServiceRequest `doNotPerform` element, systems commonly omit the extension unless its value is true, so the result of the `doNotPerform()` function should be tested with `is not true` (for requests to provide a device) or `is true` (for prohibitions), rather than compared with `false`. A prohibition, together with the reason for it, is a different statement from the rejection of a request (see [Prohibited Activities](patterns.html#prohibited-activities)):

```cql
define "CPAP Prohibited":
  [DeviceRequest: "CPAP"] DR
    where DR.status = 'active'
      and DR.doNotPerform() is true
      and DR.reasonCode in "Medical Reason"
```

Note that the `code` element of DeviceRequest may be a code or a reference to a Device resource. As with the medication resources (see [Accessing Medications with Terminology](patterns-medications.html#accessing-medications-with-terminology)), logic should filter device requests using the terminology filter of the retrieve, which relies on the system providing data surfacing the code of a referenced device.

#### Devices in Use
{: #devices-in-use}

Where the intent of the logic is that a device is in use, rather than ordered, the Device resource can be used, characterized by the `type` element:

```cql
define "CPAP Devices":
  [Device: "CPAP"] D
    where D.status = 'active'
```

The DeviceUseStatement resource records the use of a device by a patient, including the period over which it was used, and references the device used with the `device` element. The ServiceCommon library defines the temporal accessors for DeviceUseStatement:

* `.relevantPeriod()`: The `timing` element (when the device was used), as an interval
* `.authorDateTime()`: The `recordedOn` element

```cql
define "CPAP Use During Measurement Period":
  [DeviceUseStatement] S
    with [Device: "CPAP"] D
      such that S.device.references(D)
    where S.status in { 'active', 'completed' }
      and S.relevantPeriod() overlaps "Measurement Period"
```

Note that the DeviceUseStatement resource in FHIR R4 identifies the device only with the `device` reference, and does not have a code element of its own. Although the FHIR ModelInfo declares a primary code path of `device.code`, that path traverses a reference, so the device type cannot reliably be filtered with terminology in the retrieve, and is instead determined from the referenced Device, as in the example above. Note also that the `timing` element may be a `Timing`, from which a single interval cannot be determined, in which case `relevantPeriod()` results in an error (see [Interval Calculations](patterns.html#interval-calculations)).

### Communication
{: #communication}

The [Communication](https://hl7.org/fhir/R4/communication.html) resource records that information was conveyed from a sender to a recipient, such as a notification to a provider of an abnormal result, or the provision of information to a patient. The `topic` element identifies the subject of the communication, and is the primary code path for the retrieve, and the `status` element is a modifier element (with a status of `not-done` documenting that a communication did not occur; see [Negation in FHIR](patterns.html#negation-in-fhir)):

```cql
define "Abnormal Result Communicated":
  [Communication: "Abnormal Laboratory Result Notification"] C
    where C.status = 'completed'
      and C.received during "Measurement Period"
```

The Communication resource has two timing elements, `sent` and `received`, which may differ (for example, for a message that is sent and later read), and logic should use the element appropriate to its intent: `sent` where the question is whether the sender acted, and `received` where the question is whether the recipient was informed.

Note the distinctions between Communication and related resources:

* A [CommunicationRequest](https://hl7.org/fhir/R4/communicationrequest.html) is a request for a communication to occur, which may be fulfilled by a Communication (referencing the request with its `basedOn` element), or rejected (see [Rejected Requests](patterns.html#rejected-requests)).
* Where the communication is itself a clinical intervention, such as patient education or counseling that is intended to change the patient's understanding or behavior, it is typically represented as a [Procedure](#procedures-performed), rather than as a Communication.

### Resources Without a Primary Code Path
{: #resources-without-a-primary-code-path}

Some resources do not have a single element that identifies the kind of resource, and so the FHIR ModelInfo does not declare a primary code path for them. For example, a [NutritionOrder](https://hl7.org/fhir/R4/nutritionorder.html) may specify an oral diet, a supplement, or an enteral formula, each with its own type element, and an [ImmunizationRecommendation](https://hl7.org/fhir/R4/immunizationrecommendation.html) identifies the vaccine within each of its repeating recommendations (see [Immunization Recommendations](patterns-medications.html#immunization-recommendations)). A retrieve of these resources cannot specify a terminology filter, so the resources must be filtered in the logic:

```cql
define "Oral Diet Orders":
  [NutritionOrder] O
    where O.status in { 'active', 'completed' }
      and exists (O.oralDiet.type T where T in "Oral Diet Types")
```

Note that because the terminology criteria are not part of the retrieve, they are not included in the data requirements of the artifact as code filters, so a system providing data must provide all resources of the type for the patient (see [Authoring for Retrievability](patterns.html#authoring-for-retrievability)).

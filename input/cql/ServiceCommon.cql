/*
@description: Common terminologies and functions used in FHIR-based CQL artifacts to access services and devices
@comment: Functions for accessing information about the Procedure, ServiceRequest, DeviceRequest, and DeviceUseStatement
resources, aligned with the [Service and Device Patterns](https://hl7.org/fhir/uv/cql/patterns-service.html) topic of
this implementation guide. The Procedure, ServiceRequest, and DeviceRequest temporal accessors and the Procedure and ServiceRequest
`mostRecent()` functions were defined in FHIRCommon in previous versions of this implementation guide (see
https://jira.hl7.org/browse/FHIR-60026). The fulfillment and rejection functions for requests (`fulfillmentTasks()`,
`isRejected()`, and `notRejected()`) apply to requests generally, and remain in FHIRCommon.
*/
library ServiceCommon version '3.0.0'

using FHIR version '4.0.1'

include FHIRHelpers version '4.0.2'
include FHIRCommon version '3.0.0'

codesystem "EventStatusCodes": 'http://hl7.org/fhir/event-status'

// Procedure Status Codes
code "procedure-completed": 'completed' from "EventStatusCodes" display 'Completed'

context Patient

/*
 * Procedure
 */

/*
@description: Returns the clinically relevant period for the given procedure, i.e. the `performed` element as an interval
@comment: Returns the `performed` element of the procedure, normalized to an `Interval<DateTime>` using the `toInterval()`
function.
As with `toInterval()`, a run-time error is raised if the element is a string, because a single interval cannot be determined from it.
See the [Temporal Accessors](https://hl7.org/fhir/uv/cql/patterns.html#temporal-accessors) discussion for more
information on the use of temporal accessor functions, and to provide feedback on this pattern.
*/
define fluent function relevantPeriod(procedure FHIR.Procedure):
  procedure.performed.toInterval()

/*
@description: Returns the most recent Procedure by the start of performed.toInterval()
*/
define fluent function mostRecent(procedures List<FHIR.Procedure>):
  Last(
    procedures P
      sort by start of performed.toInterval()
  )

/*
@description: Returns true if the given procedure has a status of completed
*/
define fluent function isCompleted(procedure FHIR.Procedure):
  procedure.status ~ "procedure-completed".code

/*
@description: Returns procedures in the given list with a status of completed
*/
define fluent function completed(procedures List<FHIR.Procedure>):
  procedures P
    where P.isCompleted()

/*
 * ServiceRequest
 */

/*
@description: Returns the clinically relevant period for the given service request, i.e. the `occurrence` element as an interval
@comment: Returns the `occurrence` element of the service request, normalized to an `Interval<DateTime>` using the `toInterval()`
function.
As with `toInterval()`, a run-time error is raised if the element is a Timing, because a single interval cannot be determined from it.
See the [Temporal Accessors](https://hl7.org/fhir/uv/cql/patterns.html#temporal-accessors) discussion for more
information on the use of temporal accessor functions, and to provide feedback on this pattern.
*/
define fluent function relevantPeriod(serviceRequest FHIR.ServiceRequest):
  serviceRequest.occurrence.toInterval()

/*
@description: Returns when the given service request was authored, i.e. the `authoredOn` element
@comment: Returns the `authoredOn` element of the service request as a `DateTime`.
See the [Temporal Accessors](https://hl7.org/fhir/uv/cql/patterns.html#temporal-accessors) discussion for more
information on the use of temporal accessor functions, and to provide feedback on this pattern.
*/
define fluent function authorDateTime(serviceRequest FHIR.ServiceRequest):
  serviceRequest.authoredOn.value

/*
@description: Returns the most recent ServiceRequest by authoredOn
*/
define fluent function mostRecent(serviceRequests List<FHIR.ServiceRequest>):
  Last(
    serviceRequests SR
      sort by authoredOn.value
  )

/*
@description: Returns true if the given service request has any of the order intents, i.e. order, original-order,
reflex-order, filler-order, or instance-order
@comment: Service requests with an intent of proposal or plan are not orders, and an intent of option is only used
within a RequestGroup (see [RequestIntent](https://hl7.org/fhir/R4/valueset-request-intent.html)).
*/
define fluent function isOrderIntent(serviceRequest FHIR.ServiceRequest):
  serviceRequest.intent.value in { 'order', 'original-order', 'reflex-order', 'filler-order', 'instance-order' }

/*
@description: Returns service requests in the given list that have any of the order intents, i.e. order, original-order,
reflex-order, filler-order, or instance-order
*/
define fluent function orderIntent(serviceRequests List<FHIR.ServiceRequest>):
  serviceRequests S
    where S.isOrderIntent()

/*
 * DeviceRequest
 */

/*
@description: Returns the clinically relevant period for the given device request, i.e. the `occurrence` element as an interval
@comment: Returns the `occurrence` element of the device request, normalized to an `Interval<DateTime>` using the `toInterval()`
function.
As with `toInterval()`, a run-time error is raised if the element is a Timing, because a single interval cannot be determined from it.
See the [Temporal Accessors](https://hl7.org/fhir/uv/cql/patterns.html#temporal-accessors) discussion for more
information on the use of temporal accessor functions, and to provide feedback on this pattern.
*/
define fluent function relevantPeriod(deviceRequest FHIR.DeviceRequest):
  deviceRequest.occurrence.toInterval()

/*
@description: Returns when the given device request was authored, i.e. the `authoredOn` element
@comment: Returns the `authoredOn` element of the device request as a `DateTime`.
See the [Temporal Accessors](https://hl7.org/fhir/uv/cql/patterns.html#temporal-accessors) discussion for more
information on the use of temporal accessor functions, and to provide feedback on this pattern.
*/
define fluent function authorDateTime(deviceRequest FHIR.DeviceRequest):
  deviceRequest.authoredOn.value

/*
@description: Returns the value of the doNotPerform modifier extension of the given device request, i.e. whether the
request is asking for the device not to be provided
@comment: The DeviceRequest resource in FHIR R4 does not have a `doNotPerform` element (it was added in FHIR R5), so
this function returns the value of the
[DeviceRequest.doNotPerform](http://hl7.org/fhir/5.0/StructureDefinition/extension-DeviceRequest.doNotPerform)
cross-version modifier extension. As with the ServiceRequest `doNotPerform` element, systems commonly omit the
extension unless its value is true, so the result should be tested with `is not true` or `is true`, rather than
compared with `false`.
*/
define fluent function doNotPerform(deviceRequest FHIR.DeviceRequest):
  (deviceRequest.modifierExt('http://hl7.org/fhir/5.0/StructureDefinition/extension-DeviceRequest.doNotPerform').value as FHIR.boolean).value

/*
@description: Returns true if the given device request has any of the order intents, i.e. order, original-order,
reflex-order, filler-order, or instance-order
@comment: Device requests with an intent of proposal or plan are not orders, and an intent of option is only used
within a RequestGroup (see [RequestIntent](https://hl7.org/fhir/R4/valueset-request-intent.html)).
*/
define fluent function isOrderIntent(deviceRequest FHIR.DeviceRequest):
  deviceRequest.intent.value in { 'order', 'original-order', 'reflex-order', 'filler-order', 'instance-order' }

/*
@description: Returns device requests in the given list that have any of the order intents, i.e. order, original-order,
reflex-order, filler-order, or instance-order
*/
define fluent function orderIntent(deviceRequests List<FHIR.DeviceRequest>):
  deviceRequests D
    where D.isOrderIntent()

/*
 * DeviceUseStatement
 */

/*
@description: Returns the clinically relevant period for the given device use statement, i.e. the `timing` element as
an interval
@comment: Returns the `timing` element of the device use statement (the period over which the device was or is being
used), normalized to an `Interval<DateTime>` using the `toInterval()` function.
As with `toInterval()`, a run-time error is raised if the element is a Timing, because a single interval cannot be determined from it.
See the [Temporal Accessors](https://hl7.org/fhir/uv/cql/patterns.html#temporal-accessors) discussion for more
information on the use of temporal accessor functions, and to provide feedback on this pattern.
*/
define fluent function relevantPeriod(deviceUseStatement FHIR.DeviceUseStatement):
  deviceUseStatement.timing.toInterval()

/*
@description: Returns when the given device use statement was authored, i.e. the `recordedOn` element
@comment: Returns the `recordedOn` element of the device use statement as a `DateTime`.
See the [Temporal Accessors](https://hl7.org/fhir/uv/cql/patterns.html#temporal-accessors) discussion for more
information on the use of temporal accessor functions, and to provide feedback on this pattern.
*/
define fluent function authorDateTime(deviceUseStatement FHIR.DeviceUseStatement):
  deviceUseStatement.recordedOn.value

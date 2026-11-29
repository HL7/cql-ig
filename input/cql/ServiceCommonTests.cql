/*
@description: Tests for the ServiceCommon library
@comment: Each test expression is named with the number of the test and evaluates to `true` when the test passes.
Numbered tests were defined in FHIRCommonTests before the functions moved to ServiceCommon, and keep their numbers;
tests named `Test...` are for functions added in ServiceCommon. The test data is in
`input/tests/library/ServiceCommonTests/example/` (see the README there).
*/
library ServiceCommonTests

using FHIR version '4.0.1'

include FHIRHelpers version '4.0.2'
include FHIRCommon version '3.0.0'
include ServiceCommon version '3.0.0'

context Patient

/*
 * Procedure
 */

//* _73A_ define fluent function mostRecent(procedures List<FHIR.Procedure>):
define _73A_TestMostRecent:
  ([Procedure]).mostRecent().id = 'defib-implant'

//* _78C_ define fluent function relevantPeriod(procedure FHIR.Procedure):
define _78C_TestRelevantPeriodProcedure:
  (singleton from ([Procedure] P where P.id = 'example')).relevantPeriod()
      = Interval[@2013-04-05T09:20:00-04:00, @2013-04-05T10:30:00-04:00]
    and (singleton from ([Procedure] P where P.id = 'rehab')).relevantPeriod()
      = Interval[@2002-05-23T, @2002-05-23T]

// Procedure/negation-example has a status of not-done
define TestProcedureIsCompleted:
  (singleton from ([Procedure] P where P.id = 'example')).isCompleted()
    and not (singleton from ([Procedure] P where P.id = 'negation-example')).isCompleted()

define TestProcedureCompleted:
  ((([Procedure]).completed()) P return P.id.value sort asc)
    = { 'defib-implant', 'example', 'rehab' }

/*
 * ServiceRequest
 */

//* _75_ define fluent function mostRecent(serviceRequests List<FHIR.ServiceRequest>):
define _75_TestMostRecent:
  ([ServiceRequest]).mostRecent().id = 'appropriateness-example'

//* _78F_ define fluent function relevantPeriod(serviceRequest FHIR.ServiceRequest):
define _78F_TestRelevantPeriodServiceRequest:
  (singleton from ([ServiceRequest] S where S.id = 'example')).relevantPeriod()
    = Interval[@2013-04-05T, @2013-04-05T]

//* _78H_ define fluent function authorDateTime(serviceRequest FHIR.ServiceRequest):
define _78H_TestAuthorDateTimeServiceRequest:
  (singleton from ([ServiceRequest] S where S.id = 'example')).authorDateTime() = @2013-04-04T

// ServiceRequest/proposal-example has an intent of proposal
define TestServiceRequestIsOrderIntent:
  (singleton from ([ServiceRequest] S where S.id = 'example')).isOrderIntent()
    and not (singleton from ([ServiceRequest] S where S.id = 'proposal-example')).isOrderIntent()

define TestServiceRequestOrderIntent:
  Count(([ServiceRequest]).orderIntent()) = Count([ServiceRequest]) - 1
    and not exists ((([ServiceRequest]).orderIntent()) S where S.id = 'proposal-example')

/*
 * DeviceRequest
 */

// DeviceRequest/negation-example has no occurrence
//* _78G_ define fluent function relevantPeriod(deviceRequest FHIR.DeviceRequest):
define _78G_TestRelevantPeriodDeviceRequest:
  (singleton from ([DeviceRequest] D where D.id = 'negation-example')).relevantPeriod() is null

//* _78H_ define fluent function authorDateTime(deviceRequest FHIR.DeviceRequest):
define _78H_TestAuthorDateTimeDeviceRequest:
  (singleton from ([DeviceRequest] D where D.id = 'negation-example')).authorDateTime() = @2016-04-05T09:20:00-04:00

// DeviceRequest/donotperform-example has the doNotPerform modifier extension with a value of true, and
// DeviceRequest/example has no doNotPerform extension
define TestDeviceRequestDoNotPerform:
  (singleton from ([DeviceRequest] D where D.id = 'donotperform-example')).doNotPerform() is true
    and (singleton from ([DeviceRequest] D where D.id = 'example')).doNotPerform() is null

// DeviceRequest/example has an intent of original-order, and DeviceRequest/plan-example an intent of plan
define TestDeviceRequestIsOrderIntent:
  (singleton from ([DeviceRequest] D where D.id = 'example')).isOrderIntent()
    and not (singleton from ([DeviceRequest] D where D.id = 'plan-example')).isOrderIntent()

define TestDeviceRequestOrderIntent:
  Count(([DeviceRequest]).orderIntent()) = Count([DeviceRequest]) - 1
    and not exists ((([DeviceRequest]).orderIntent()) D where D.id = 'plan-example')

/*
 * DeviceUseStatement
 */

// DeviceUseStatement/example has no timing or recordedOn
define TestDeviceUseStatementRelevantPeriod:
  (singleton from ([DeviceUseStatement] D where D.id = 'timing-example')).relevantPeriod()
      = Interval[@2024-01-01T00:00:00Z, @2024-06-30T00:00:00Z]
    and (singleton from ([DeviceUseStatement] D where D.id = 'example')).relevantPeriod() is null

define TestDeviceUseStatementAuthorDateTime:
  (singleton from ([DeviceUseStatement] D where D.id = 'timing-example')).authorDateTime() = @2024-01-02T10:00:00Z
    and (singleton from ([DeviceUseStatement] D where D.id = 'example')).authorDateTime() is null

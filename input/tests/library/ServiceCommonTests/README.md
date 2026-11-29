# ServiceCommonTests test cases

Test data for the `ServiceCommonTests` CQL library, evaluated by the CQL VS Code extension
(`CQL: Execute`). The `example` folder is a single patient context (`Patient/example`).

Most of the resources are a copy of the Procedure, ServiceRequest, DeviceRequest, DeviceUseStatement, and Patient
resources from the FHIRCommonTests `example` test case, where the tests numbered `_73A_`, `_75_`, and `_78_` were
defined before the Procedure, ServiceRequest, and DeviceRequest functions moved from FHIRCommon to ServiceCommon.
The following synthetic resources were added for the functions added in ServiceCommon:

| Resource | Data | Used for |
|----------|------|----------|
| `ServiceRequest/proposal-example` | A service request with an intent of `proposal` | ServiceRequest `isOrderIntent` and `orderIntent` |
| `DeviceRequest/plan-example` | A device request with an intent of `plan` | DeviceRequest `isOrderIntent` and `orderIntent` |
| `DeviceRequest/donotperform-example` | A device request with the R5 `DeviceRequest.doNotPerform` cross-version modifier extension, with a value of `true` | DeviceRequest `doNotPerform` |
| `DeviceUseStatement/timing-example` | A device use statement with a `timingPeriod` and a `recordedOn` | DeviceUseStatement `relevantPeriod` and `authorDateTime` |

The copied `Procedure/negation-example` (with a status of `not-done`) is used for the Procedure `isCompleted` and
`completed` tests, and the copied `DeviceUseStatement/example` has no `timing` or `recordedOn`. The copied requests
also reference the fulfillment Tasks used by the FHIRCommonTests rejection tests, which are not copied, because the
fulfillment and rejection functions remain in FHIRCommon.

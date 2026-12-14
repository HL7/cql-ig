{:toc}

{: #changes}

This page details changes made in each version of the Using CQL with FHIR Implementation Guide.

### STU3 Publication (version 3.0.0)

#### Summary of Changes

This section summarizes the changes in STU3 (including the changes made for the STU3 ballot) from the perspectives of authors of CQL-based knowledge artifacts and of implementers of CQL evaluation and FHIR-based services. The detailed changes follow the summary.

##### For Authors

* **FHIRCommon is being refactored into area libraries (not compatible).** The Patient, Encounter, Condition and AllergyIntolerance, Observation and DiagnosticReport, Procedure and request, Medication and Immunization, and Claim and Coverage functions and code declarations have moved from FHIRCommon to [PatientCommon](Library-PatientCommon.html), [EncounterCommon](Library-EncounterCommon.html), [ConditionCommon](Library-ConditionCommon.html), [ObservationCommon](Library-ObservationCommon.html), [ServiceCommon](Library-ServiceCommon.html), [MedicationCommon](Library-MedicationCommon.html), and [ClaimCommon](Library-ClaimCommon.html). Logic that uses the moved declarations needs to include the area library and reference them through it (see the [Standard Include Block](patterns.html#standard-include-block)), and the Condition clinical and verification status codes are renamed with a `condition-` prefix (e.g. `"condition-active"`). The [Library Reference](reference.html) indexes every library and declaration.
* **New patterns topics** for [Patients](patterns-patient.html), [Encounters](patterns-encounter.html) (including hospitalization and hospital days), [Conditions and Allergies](patterns-condition.html), [Observations](patterns-observation.html), [Services and Devices](patterns-service.html), [Medications](patterns-medications.html), and [Claims](patterns-claims.html), each with the functions of its area library.
* **New functions**, including [temporal accessors](patterns.html#temporal-accessors) (`relevantPeriod()`, `relevantDate()`, `authorDateTime()`), status, category, and intent functions for most clinical resources, [rejected request](patterns.html#rejected-requests) functions (`notRejected()`, `isRejected()`, `fulfillmentTasks()`), [reference](patterns.html#references) functions that handle contained and version-specific references, [terminology functions](patterns.html#terminology-functions) (`toValueSet()`, `toActivityExtent()`), [missing information](patterns.html#missing-information) functions (`absentReason()`), age functions, and [interval calculations](patterns.html#interval-calculations) (`startOfDay()`, `endOfDay()`).
* **A [Conventions](conventions.html) topic** brings together the formatting conventions, the naming requirements and best practices (including [function names](using-cql.html#function-names) and code declaration names), the organization of logic into layers (Concepts, Common, Elements, Inferences, and Artifacts), and when to define fluent, item-level, and list-level functions. Each conformance requirement now indicates whether it is FHIR-specific or general to CQL, and the `called` clause for included libraries is now a **SHOULD**.
* **More authoring guidance** on missing information and data-absent-reasons, [precision extensions](patterns.html#precision-extensions), post-coordinated expressions, the CQL 2.0 `~in` and `~contains` operators, date and time values and timezone offsets, [concept maps and code system supplements](patterns.html#concept-maps-and-code-system-supplements), and [authoring for retrievability](patterns.html#authoring-for-retrievability), with an end-to-end [Worked Example](worked-example.html).
* **Corrected behavior** of the FHIRCommon `daysInPeriod()` and `toDayNumbers()` functions and the PatientCommon name functions. Results for some inputs differ from those of the previous versions.

##### For Implementers

* **FHIRHelpers 4.0.2** supersedes the FHIRHelpers content built into the CQL-to-ELM translator, adds the `getValue()` functions, and honors the time-precision and quantity-precision extensions in its conversions, so the precision of converted values can differ from 4.0.1 ([Precision Extensions](patterns.html#precision-extensions)). Its ToInterval conversions treat a missing Range boundary, and a Period start or end with no value, as unknown ([Interval Boundaries](conformance.html#interval-boundaries)), so the boundaries of converted intervals can differ from 4.0.1.
* **The FHIR ModelInfo** corrects the primary code paths of ClaimResponse, Communication, ImagingStudy, and MeasureReport, removes the primary code paths that were incorrectly declared on data types, and is documented in full on [FHIR ModelInfo](fhir-modelinfo.html), with corrected [settings](Parameters-fhir-modelinfo-settings.html). Retrieves of the corrected types filter on a different element.
* **Cohort definitions** are new: [CQLGroupDefinition](cohort-definitions.html), CQLGroupResult, Group/$evaluate, evaluated resources, subject groups, and a CQL Cohort Evaluation Service capability statement.
* **Operations** adopt the CRMI endpoint patterns, carry endpoint headers such as credentials in `Endpoint.header`, return messages on successful evaluation, support namespace resolution and a translator parameter, and include error-handling guidance ([Operations](operations.html)). A capability statement for services that support only $cql is added ([Capabilities](capabilities.html)).
* **The CQL-to-FHIR type mapping** adds Integer, Decimal, Long, and Time intervals, empty strings, and empty lists and tuples, corrects the Long mapping, and notes how the precision extensions apply ([FHIR Type Mapping](conformance.html#fhir-type-mapping)).
* **Library resources** require a single context and a canonical that matches the base of the implementation guide, surface the namespace, recommend the cqf-cqlOptions extension and a version manifest for production use, and can describe parameter constraints, expression selectivity, and related requirements in data requirements ([Conformance](conformance.html)).
* **A [Conformance Requirements Index](requirements.html)** lists every requirement, with a checklist for evaluation engines.

#### Non-Compatible Changes

* [FHIR-60026](https://jira.hl7.org/browse/FHIR-60026): Began refactoring FHIRCommon into libraries aligned with the patterns pages:
    * PatientCommon: added the PatientCommon library, moved the age functions (ageInYears, ageInYearsAt, ageInMonths, ageInMonthsAt, ageInDays, ageInDaysAt), the sexParameterForClinicalUse functions, and the Birthdate and Dead code declarations from FHIRCommon to PatientCommon, added name, officialName, usualName, and isDeceased functions, and added a [Patient Patterns](patterns-patient.html) topic
    * EncounterCommon: added the EncounterCommon library, moved the diagnosis role and location role code declarations and the Encounter relevantPeriod function from FHIRCommon to EncounterCommon, added lengthInDays, lengthOfStay, isReasonForVisit, isDiagnosisFor, diagnoses, principalDiagnosis, principalProcedure, locationsOfType, hospitalizationPeriods, hospitalization, hospitalizationEncounters, hospitalizationLengthOfStay, hospitalDays, hospitalDay, and hospitalDayNumber functions, deprecated the "billing" diagnosis role code, which duplicates the "Billing" code, and added an [Encounter Patterns](patterns-encounter.html) topic, with a [Hospital Days](patterns-encounter.html#hospital-days) section
    * FHIRCommon: added startOfDay and endOfDay functions to FHIRCommon, described in [Interval Calculations](patterns.html#interval-calculations)
    * ConditionCommon: added the ConditionCommon library, moved the Condition and AllergyIntolerance functions (hasCategory, isProblemListItem, isEncounterDiagnosis, assertedDate, abatement, resolutionAge, abatementInterval, prevalenceInterval, prevalencePeriod, relevantDate, relevantPeriod, authorDateTime, the clinical and verification status functions and their list forms, and the Condition overload of mostRecent) and their code declarations from FHIRCommon to ConditionCommon, renamed the Condition clinical and verification status codes with a `condition-` prefix (e.g. "condition-active", rather than "active"), so that they do not share names with the status functions, added isRecurrence, recurrence, isRelapse, relapse, isInactive, inactive, isRemission, remission, isResolved, and resolved functions for Condition, removed the unreachable boolean abatement branches from the abatementInterval functions, and added a [Condition and Allergy Patterns](patterns-condition.html) topic
    * ObservationCommon: added the ObservationCommon library, moved the Observation category and status functions and their code declarations, the Observation overload of mostRecent, and the Observation and DiagnosticReport relevantPeriod and authorDateTime functions from FHIRCommon to ObservationCommon, added hasInterpretation, isPositive, positive, isNegative, negative, component, systolic, and diastolic functions for Observation and DiagnosticReport status code declarations and isResulted, resulted, and results functions for DiagnosticReport, and added an [Observation Patterns](patterns-observation.html) topic
    * ServiceCommon: added the ServiceCommon library, moved the Procedure, ServiceRequest, and DeviceRequest relevantPeriod and authorDateTime functions and the Procedure and ServiceRequest overloads of mostRecent from FHIRCommon to ServiceCommon, added a "procedure-completed" code declaration and isCompleted and completed functions for Procedure, isOrderIntent and orderIntent functions for ServiceRequest and DeviceRequest, a doNotPerform function for DeviceRequest (using the R5 DeviceRequest.doNotPerform cross-version extension), and relevantPeriod and authorDateTime functions for DeviceUseStatement, and added a [Service and Device Patterns](patterns-service.html) topic
    * MedicationCommon and ClaimCommon: moved the Immunization relevantPeriod and authorDateTime functions and the MedicationRequest authorDateTime function from FHIRCommon to MedicationCommon, added Immunization status functions (isCompleted, completed, isNotDone, isEnteredInError) to MedicationCommon and Coverage status functions (isActive, active, isCancelled, isDraft, isEnteredInError) to ClaimCommon
    * Patterns pages: added an [Immunizations](patterns-medications.html#immunizations) section to Medication Patterns, [Clinical Versus Billing Representations](patterns-claims.html#clinical-versus-billing-representations) and [Coverage](patterns-claims.html#coverage) sections and a billed services example to Claim Patterns, [Communication](patterns-service.html#communication) and [Resources Without a Primary Code Path](patterns-service.html#resources-without-a-primary-code-path) sections to Service and Device Patterns, a table of negation use cases, a caution on contradictory activity extents, and a Communication example to [Negation in FHIR](patterns.html#negation-in-fhir), and a DeviceUseStatement row to the [Temporal Accessors](patterns.html#temporal-accessors) table, and changed the [Accessing Data](patterns.html#accessing-data) example to use base FHIR
    * Library Reference: added a [Library Reference](reference.html) topic indexing the libraries and their declarations
* [FHIR-58912](https://jira.hl7.org/browse/FHIR-58912): Added the MedicationCommon library, and moved the MedicationRequest category functions (hasCategory, isCommunity, isDischarge), their code declarations, and the MedicationRequest overload of mostRecent from FHIRCommon to MedicationCommon, and added a [Medication Patterns](patterns-medications.html) topic

#### Compatible, Substantive Changes

* [FHIR-57654](https://jira.hl7.org/browse/FHIR-57654): Added a Concept Maps and Code System Supplements section to the Patterns page, with examples (adapted from the CRMI implementation guide) of a concept map used to determine the expected encounter class for an encounter type, a code system supplement used to configure the conversion factors of an MME calculation, and code system supplements that provide the ingredient strengths of RxNorm clinical drugs and the genus and species classification of SNOMED CT organisms, and a TerminologyResourcesExample library illustrating their use in CQL ([here](patterns.html#concept-maps-and-code-system-supplements))
* [FHIR-60083](https://jira.hl7.org/browse/FHIR-60083): Updated the FHIRHelpers ToDateTime (for dateTime and instant), ToTime, and ToDecimal conversions (and the getValue, ToValue, ToInterval (Period), ToQuantity, and ToQuantityIgnoringComparator functions that use them) to honor the precision given by the time-precision and quantity-precision extensions, described in [Precision Extensions](patterns.html#precision-extensions), with a note in the [CQL-to-FHIR type mapping](conformance.html#conformance-requirement-4-3) that a quantity-precision extension on a Quantity element itself is ignored
* [FHIR-59195](https://jira.hl7.org/browse/FHIR-59195): Added guidance to the Missing Information pattern on considering the impact of missing information, the representation of CQL null with a data-absent-reason of unknown, and the use of other data-absent-reasons, added absentReason() functions to FHIRCommon, and corrected the data-absent-reason extension url in the Null Boolean type mapping example ([here](patterns.html#missing-information))
* [FHIR-58206](https://jira.hl7.org/browse/FHIR-58206): Added relevantPeriod() and authorDateTime() temporal accessor functions to FHIRCommon for several resource types (subsequently moved to ConditionCommon, EncounterCommon, ObservationCommon, ServiceCommon, and MedicationCommon by FHIR-60026), and a Temporal Accessors section describing the pattern, with worked examples, a discussion of its advantages and disadvantages, and an STU Note requesting feedback ([here](patterns.html#temporal-accessors))
* [FHIR-58205](https://jira.hl7.org/browse/FHIR-58205): Added best practices for library organization (Concepts, Common, Elements, Inferences, and Artifacts layers), for when to define fluent functions (including not duplicating CQL capabilities such as timing phrases), and for item-level and list-level functions; refactored the list-level functions in FHIRCommon, MedicationCommon, and ClaimCommon to be defined in terms of the corresponding item-level functions, and added isRejected functions for requests to FHIRCommon ([here](conventions.html#library-organization))
* [FHIR-59149](https://jira.hl7.org/browse/FHIR-59149): Added fulfillmentTasks functions to FHIRCommon that return both separate and contained fulfillment Tasks for a request (verifying the type of the request for separate Tasks), updated the notRejected functions to account for contained Tasks, added RequestGroup support to both, and updated the Rejected Requests examples ([here](patterns.html#rejected-requests))
* [FHIR-59146](https://jira.hl7.org/browse/FHIR-59146): Added notRejected functions for CommunicationRequest, DeviceRequest, MedicationRequest, and ServiceRequest to FHIRCommon, with guidance on their use, and an STU Note requesting feedback on the use of Task to represent the rejection of requests ([here](patterns.html#rejected-requests))
* [FHIR-58911](https://jira.hl7.org/browse/FHIR-58911): Added the informative ClaimCommon and ClaimElements libraries, promoting the universally applicable aspects of the ClaimCommon and ClaimElements libraries from the CMS FHIR Quality Measure Development implementation guide, and added a [Claim Patterns](patterns-claims.html) topic; each ClaimElements element (including Claim Diagnosis and Claim Procedure) carries the claim it came from in its `claim` element
* [FHIR-59254](https://jira.hl7.org/browse/FHIR-59254): Expanded the FHIR ModelInfo documentation to list the retrievable types (with base types, labels, and primary code paths), non-retrievable types, contexts, context relationships, and implicit conversions defined in the model, corrected the primary code paths of ClaimResponse (type), Communication (topic), ImagingStudy (procedureCode), and MeasureReport (type) in the FHIR ModelInfo, and updated the FHIR-ModelInfo Library to load its content from the ModelInfo source in the implementation guide ([here](fhir-modelinfo.html))
* [FHIR-59103](https://jira.hl7.org/browse/FHIR-59103): Added an Architectural Guidance topic to the Integrating menu, promoting the architectural guidance from the US CQL implementation guide on data access, effective data requirements, terminology, and performant data access ([here](architectural-guidance.html))
* [FHIR-59076](https://jira.hl7.org/browse/FHIR-59076): Added a Conventions topic to the Authoring menu that references the formatting conventions published in the CQL specification, summarizes the naming conformance requirements, and incorporates the naming best practices from the US CQL implementation guide ([here](conventions.html))
* [FHIR-59223](https://jira.hl7.org/browse/FHIR-59223): Clarified that profiles of complex and primitive types are not retrievable in Derived and Profile-informed ModelInfo, and corrected a typo ([here](using-modelinfo.html#derived-modelinfo))
* [FHIR-59099](https://jira.hl7.org/browse/FHIR-59099): Added an Expression Selectivity section documenting the use of the cql-selectivity extension to support performant evaluation of cohort definitions, and removed the erroneous `total` code from the selectivity-form code system ([here](conformance.html#expression-selectivity))
* [FHIR-59100](https://jira.hl7.org/browse/FHIR-59100): Added a Cohort Definitions page documenting the use of CQLGroupDefinition, CQLGroupResult, Group/$evaluate, and the characteristicExpression and cql-evaluatedResource extensions, with conformance requirements for cohort definition and evaluation, added a CQL Cohort Evaluation Service capability statement, and added a context declaration to the ANCCohort example library ([here](cohort-definitions.html))
* [FHIR-59196](https://jira.hl7.org/browse/FHIR-59196): Added a Dependency Management section and Conformance Requirement 4.8, recommending the use of a version manifest for production usage of CQL-based artifacts ([here](conformance.html#dependency-management))
* [FHIR-59200](https://jira.hl7.org/browse/FHIR-59200): Recommended the cqf-cqlOptions extension for Library resources that include CQL, and summarized the information needed for complete computable and executable packages ([here](conformance.html#library-resources)) and ([here](using-elm.html#translation-to-elm))
* [FHIR-59072](https://jira.hl7.org/browse/FHIR-59072): Added toValueSet and toActivityExtent functions to FHIRCommon, and a Terminology Functions section to the Patterns page ([here](patterns.html#terminology-functions))
* [FHIR-59965](https://jira.hl7.org/browse/FHIR-59965): Added support for contained resource references to FHIRCommon, including an isContained function, and support for contained references in the resourceId and references functions
* [FHIR-59966](https://jira.hl7.org/browse/FHIR-59966): Updated the FHIRCommon references functions to correctly handle version-specific references, and added a resourceId function to return the resource id of a reference
* [FHIR-59895](https://jira.hl7.org/browse/FHIR-59895): Added mapping for empty string values using the cqf-isEmptyString extension ([here](conformance.html#fhir-type-mapping))
* [FHIR-52832](https://jira.hl7.org/browse/FHIR-52832): Added a CQL Expression Evaluation Service capability statement that supports only the $cql operation ([here](capabilities.html))
* [FHIR-59174](https://jira.hl7.org/browse/FHIR-59174): Referenced the CQL 2.0 parameter constraint capability, and described the use of the targetConstraint extension to represent parameter constraints in the Library resource ([here](conformance.html#parameter-constraints))
* [FHIR-59708](https://jira.hl7.org/browse/FHIR-59708): Added prevalencePeriod, relevantDate, and relevantPeriod functions for Condition and AllergyIntolerance to FHIRCommon, and deprecated prevalenceInterval (subsequently moved to ConditionCommon by FHIR-60026)
* [FHIR-60195](https://jira.hl7.org/browse/FHIR-60195): Described the representation of an empty list nested in a list (e.g. `{ { } }`), as a single part named `element` with the cqf-isEmptyList extension, distinct from the representation of an empty list of lists (`{ }`), and added a `CQLListEmptyListExample` to the type mapping example ([here](conformance.html#example-nested-empty-lists))
* [FHIR-60145](https://jira.hl7.org/browse/FHIR-60145): Clarified how the open, closed, and null boundaries of CQL intervals are represented in FHIR Period and Range values (and RatioRange values in R5 and above) in the FHIR type mapping ([here](conformance.html#interval-boundaries)), and updated the FHIRHelpers ToInterval functions to match: a Range with no low or high value now converts to an interval with an open (unknown) boundary, rather than a closed (unbounded) one, a Period with no start value (including a start with a data-absent-reason) converts to an interval with an open start, and a Period whose end has a data-absent-reason (and no value) converts to an interval with an open end

#### Non-Substantive Changes

* [FHIR-60043](https://jira.hl7.org/browse/FHIR-60043): Documented the naming convention for functions: function names are PascalCased, so that they can be invoked without quotes, and fluent function names are camelCased ([here](using-cql.html#function-names)), and updated the hospital days example and the functions of the test libraries to follow it
* [FHIR-59095](https://jira.hl7.org/browse/FHIR-59095): Relaxed the requirement to use a `called` clause for included libraries to a SHOULD (Conformance Requirement 2.3, item 2), and documented that the unqualified library name is used as the local identifier when no `called` clause is provided ([here](using-cql.html#nested-libraries))
* [FHIR-59073](https://jira.hl7.org/browse/FHIR-59073): Documented the FHIRCommon extension functions (ext, exts, modifierExt, and modifierExts) in the Extensions pattern ([here](patterns.html#extensions))
* [FHIR-59101](https://jira.hl7.org/browse/FHIR-59101): Reviewed the conformance requirements throughout the implementation guide and indicated for each whether it is a FHIR-specific requirement, a general CQL requirement, a FHIR-specific best practice, or a general CQL best practice, identifying the general requirements and best practices as candidates for inclusion in the CQL specification ([here](using-cql.html))
* [FHIR-59197](https://jira.hl7.org/browse/FHIR-59197): Clarified that the requirement to include code system displays in the narrative representation of direct-reference codes is subject to the licensing and distribution terms of the terminology publisher, permitting a locally authored label and an indication that the authoritative display must be resolved using a licensed terminology service ([here](using-cql.html#code-representation-in-narrative))
* [FHIR-58895](https://jira.hl7.org/browse/FHIR-58895): Added a References topic to the FHIR Patterns discussion describing the FHIRHelpers and FHIRCommon reference functions, with guidance on temporal relationships, business identifiers, and the use of resolve() ([here](patterns.html#references))
* [FHIR-59097](https://jira.hl7.org/browse/FHIR-59097): Added an Errors and Messages section to the Architectural Guidance topic describing the sources of errors and messages, where they surface in the $cql, Library/$evaluate, and Group/$evaluate operations, how errors interact with population-level evaluation, and authoring considerations ([here](architectural-guidance.html#errors-and-messages))
* [FHIR-59059](https://jira.hl7.org/browse/FHIR-59059): Updated the complex extension examples to use the patient-animal extension, which can appear at most once, rather than the repeating citizenship extension, and noted that `singleton from` is only appropriate for extensions that cannot repeat ([here](patterns.html#extensions))
* [FHIR-59057](https://jira.hl7.org/browse/FHIR-59057): Clarified that because identifiers are case-sensitive in CQL, alias and argument names that differ from other identifiers only in case do not result in name hiding, and corrected the quoted data type name in the example ([here](using-cql.html#aliases-and-argument-names))
* [FHIR-59096](https://jira.hl7.org/browse/FHIR-59096): Added an end-to-end [Worked Example](worked-example.html) connecting the ANC cohort examples, from the CQL library and its Library resource, through the cohort definition, its data requirements and FHIR query patterns, and a Group/$evaluate request, to the cohort result and a Library/$evaluate result; added a Measurement Period parameter and version to the ANCCohort example library
* [FHIR-59056](https://jira.hl7.org/browse/FHIR-59056): Clarified when library-level identifiers should be quoted identifiers, and noted that library-level identifiers become parameter names when a library is used in a FHIR operation such as Library/$evaluate ([here](using-cql.html#library-level-identifiers))
* [FHIR-59098](https://jira.hl7.org/browse/FHIR-59098): Added an Authoring for Retrievability section describing how authoring choices affect the coverage of the FHIR query patterns for an artifact's data requirements, cross-linked from FHIR Query Patterns ([here](patterns.html#authoring-for-retrievability))
* [FHIR-59061](https://jira.hl7.org/browse/FHIR-59061): Referenced the CQL 2.0 `~in` and `~contains` operators in the Use of Terminologies discussion, noting that some engines may not yet support CQL 2.0 ([here](patterns.html#use-of-terminologies))
* [FHIR-59071](https://jira.hl7.org/browse/FHIR-59071): Added an Interval Calculations section documenting the FHIRCommon interval helper functions (toInterval, earliest, latest, hasStart, and hasEnd) ([here](patterns.html#interval-calculations))
* [FHIR-59956](https://jira.hl7.org/browse/FHIR-59956): Added guidance on the use of post-coordinated expressions, including normalized forms defined by code systems, and the need for terminology support where comparison or membership testing requires inferencing ([here](patterns.html#post-coordinated-expressions))
* [FHIR-50989](https://jira.hl7.org/browse/FHIR-50989): Indicated for each conformance requirement in the Using CQL topic whether it is a FHIR-specific requirement or an authoring convention (a CQL best practice that is a candidate for inclusion in the CQL specification), with the rationale for each, and restated the data type and element name requirements (2.14 and 2.15) in terms of matching the names in the model ([here](using-cql.html))
* [FHIR-55466](https://jira.hl7.org/browse/FHIR-55466): Documented that headers required to access endpoints passed to the $cql, Library/$evaluate, and Group/$evaluate operations, such as authorization credentials, are provided using the `header` element of the Endpoint ([here](operations.html#endpoint-security))
* [FHIR-58804](https://jira.hl7.org/browse/FHIR-58804): Corrected the code representation in narrative example to quote the display value and use the code system name from the Example library ([here](using-cql.html#code-representation-in-narrative))
* [FHIR-59063](https://jira.hl7.org/browse/FHIR-59063): Added the CQL 2.0 `~contains` operator and the FHIRCommon `includesCode` function as alternatives for testing multi-cardinality CodeableConcept elements against a direct-reference code ([here](patterns.html#codeableconcept))
* [FHIR-59060](https://jira.hl7.org/browse/FHIR-59060): Corrected a typo in the Extensions pattern discussion ([here](patterns.html#extensions))
* [FHIR-59221](https://jira.hl7.org/browse/FHIR-59221): Reworked the polymorphic elements query pattern example so that the query patterns do not overlap, and added guidance on avoiding redundant query patterns ([here](query-patterns.html#multiple-query-patterns))
* [FHIR-58807](https://jira.hl7.org/browse/FHIR-58807): Corrected the Library-level Identifiers example to match the definition in the Example library it references ([here](using-cql.html#library-level-identifiers))
* [FHIR-59707](https://jira.hl7.org/browse/FHIR-59707): Updated the FHIRCommon hasStart and hasEnd functions to test the boundaries of the interval directly
* [FHIR-59135](https://jira.hl7.org/browse/FHIR-59135): Updated the Code Options and Negation Rationale examples to use the toActivityExtent function, and clarified that a CQL ValueSet is identified by its canonical URL ([here](patterns.html#activity-extent))
* [FHIR-59199](https://jira.hl7.org/browse/FHIR-59199): Referred to CRMI requirements for value set expansions used by production artifacts in the Terminology filters discussion ([here](query-patterns.html#constructing-a-query-pattern))
* [FHIR-59198](https://jira.hl7.org/browse/FHIR-59198): Added a Terminology Transformations section referring to CRMI guidance for declaring and managing terminology transformation dependencies such as ConceptMaps ([here](conformance.html#terminology-transformations))
* [FHIR-59807](https://jira.hl7.org/browse/FHIR-59807): Noted that `System.Any` maps to `FHIR.Base` in R5 and above in the FHIR type mapping ([here](conformance.html#fhir-type-mapping))
* [FHIR-60194](https://jira.hl7.org/browse/FHIR-60194): Corrected the cqf-cqlType values for tuple types in the type mapping and operation examples to use the CQL type specifier syntax (e.g. `Tuple { X System.Integer, Y System.Integer }`, rather than `Tuple{X:System.Integer,Y:System.Integer}`)
* [FHIR-59062](https://jira.hl7.org/browse/FHIR-59062): Corrected the reference to String-based Membership Testing in the Code pattern discussion
* QA: Versioned FHIRHelpers as 4.0.2 (rather than 4.0.2-ballot), and clarified that 4.0.2 supersedes the FHIRHelpers content built into the CQL-to-ELM translator, and that applications that do not need the `getValue()` functions may continue to use 4.0.1 ([here](using-modelinfo.html))
* QA: Corrected the PatientCommon officialName, usualName, and name functions to compare name periods with the current date and time, rather than the current date (which could give an unknown result for a period beginning or ending today), documented that the temporal accessor functions raise a run-time error for string and Timing values, added tests for the FHIRCommon whenTurned and whenAged functions and for Age and Range values in toInterval, and corrected typos in the library descriptions
* QA: Corrected the [FHIR ModelInfo Settings](Parameters-fhir-modelinfo-settings.html) to match the published FHIR ModelInfo (the patient class, birth date property, and target qualifier settings, and the labels and primary code paths of several types, including the missing types that have a primary code path), and removed the primary code paths the FHIR ModelInfo incorrectly declared for the Coding, Quantity, Timing, and UsageContext data types
* QA: Added a [Conformance Requirements Index](requirements.html) with an evaluation engine checklist, moved [FHIR Query Patterns](query-patterns.html) to its own page, added a parameter summary, error handling guidance, and Group/$evaluate and $resolve-namespace examples to [Operations](operations.html), described the supported CQL versions on [Capabilities](capabilities.html), and added a roadmap, a standard include block, and quick references to the [Patterns](patterns.html) pages, and documented the `mostRecent()` sort keys and code naming conventions in [Conventions](conventions.html)
* QA: Fixed the FHIRCommon whenAged function to return an interval with no end for an age range with no high value (e.g. 65 years or older), rather than an interval with an unknown end, and the toDayNumbers and daysInPeriod functions to return null for an interval that does not have both a start and an end (e.g. an encounter in progress), rather than attempting to expand an unbounded interval; updated the ConditionCommon isInactive and inactive functions for AllergyIntolerance to include the resolved clinical status, consistent with the Condition functions ([here](patterns-condition.html#clinical-status))
* QA: Corrected the context relationships of the FHIR ModelInfo whose related key elements were fragments of FHIRPath expressions (AuditEvent, Basic, DeviceRequest, Encounter, EpisodeOfCare, Invoice, MeasureReport, Person, and Provenance), removed duplicate context relationships for Claim and ExplanationOfBenefit, and clarified that related key elements are compartment search parameter or element names ([here](fhir-modelinfo.html#context-relationships))
* QA: Removed the cqf-cqlOptions slice from the CQLGroupDefinition profile (the extension applies only to Library, so the options are specified on the referenced Library), clarified that a cohort definition references a library only if its membership criteria use one (Conformance Requirement 7.1, item 3), corrected the Group/$evaluate response example to return the Group itself, and declared Library/$evaluate as a Library operation in the CQL Evaluation Service capability statement ([here](cohort-definitions.html))
* QA: Publication review corrections: represented the targetConstraint `key` as an `id` in the parameter constraint examples, noted that FHIRHelpers 4.0.2 honors the precision extensions in its conversions, restated Conformance Requirement 2.7, item 3 in terms of the `version` clause of the value set declaration, noted the function naming exception for fluent functions in Conformance Requirement 2.13, corrected the rendering of the items of Conformance Requirement 4.3, added the `payor` relationship to the Coverage query pattern example and qualified query pattern coverage rule 3, aligned the ANCCohort examples with the library and the include conventions, corrected the display of the FHIRCommon `"Fulfill"` code, and corrected examples, extension definitions, operation documentation, and typographical errors
* [FHIR-59689](https://jira.hl7.org/browse/FHIR-59689): Fixed the FHIRCommon toDayNumbers function to return an empty list, rather than an invalid interval, for an interval of less than 24 hours, and clarified that its days are complete 24-hour periods from the start of the interval, not calendar days
* [FHIR-59691](https://jira.hl7.org/browse/FHIR-59691): Fixed the FHIRCommon daysInPeriod function so that every day is a complete 24-hour period, rather than an invalid empty interval for a final partial day, including when the start and end of the interval have different timezone offsets, and updated toDayNumbers to count only complete 24-hour periods of elapsed time

### STU3 Ballot (version 3.0.0-ballot)

#### Compatible, Substantive Changes

* [FHIR-44779](https://jira.hl7.org/browse/FHIR-44779): Added support for relatedRequirements in data requirements
* [FHIR-48655](https://jira.hl7.org/browse/FHIR-48655): Adopted CRMI artifactEndpointConfigurable patterns for operations throughout
* [FHIR-50831](https://jira.hl7.org/browse/FHIR-50831): Required single context libraries
* [FHIR-51076](https://jira.hl7.org/browse/FHIR-51076): Specified how messages are returned on successful execution
* [FHIR-51084](https://jira.hl7.org/browse/FHIR-51084): Added support for Integer Intervals
* [FHIR-51454](https://jira.hl7.org/browse/FHIR-51454): Identifiers should be usable as "code" values
* [FHIR-51539](https://jira.hl7.org/browse/FHIR-51539): Add a resolve namespace capability
* [FHIR-52834](https://jira.hl7.org/browse/FHIR-52834): Require Library resources to match IG base canonical
* [FHIR-53031](https://jira.hl7.org/browse/FHIR-53031): Surface namespace in the library resource
* [FHIR-53435](https://jira.hl7.org/browse/FHIR-53435): Allow for date values in toInterval
* [FHIR-53463](https://jira.hl7.org/browse/FHIR-53463): Consider defining age fluent functions
* [FHIR-53580](https://jira.hl7.org/browse/FHIR-53580): Add translator parameter
* [FHIR-55977](https://jira.hl7.org/browse/FHIR-55977): Support Time Intervals
* [FHIR-56046](https://jira.hl7.org/browse/FHIR-56046): Provide timezone evaluation guidance
* [FHIR-56226](https://jira.hl7.org/browse/FHIR-56226): Add mapping for Intervals of Integer, Decimal, and Long
* [FHIR-56396](https://jira.hl7.org/browse/FHIR-56396): Define CQLGroupDefinition and $evaluate operation
* [FHIR-56426](https://jira.hl7.org/browse/FHIR-56426): Support describing the selectivity of an expression
* [FHIR-57261](https://jira.hl7.org/browse/FHIR-57261): Add evaluatedResource references to Group result
* [FHIR-57264](https://jira.hl7.org/browse/FHIR-57264): Document that type specifiers must be fully qualified
* [FHIR-57487](https://jira.hl7.org/browse/FHIR-57487): Add assertedDate for Condition and AllergyIntolerance
* [FHIR-57488](https://jira.hl7.org/browse/FHIR-57488): Document use of .getValue() vs .value
* [FHIR-57875](https://jira.hl7.org/browse/FHIR-57875): Add fluent function for patient SPCU extension
* [FHIR-58069](https://jira.hl7.org/browse/FHIR-58069): Add support for subjectGroup

#### Non-Substantive Changes

* [FHIR-45518](https://jira.hl7.org/browse/FHIR-45518): Add example dependencies on IPS and QICore
* [FHIR-51191](https://jira.hl7.org/browse/FHIR-51191): Document the need to check for no rejected tasks on a positive request
* [FHIR-52862](https://jira.hl7.org/browse/FHIR-52862): Clarify parameters in $cql operation
* [FHIR-52863](https://jira.hl7.org/browse/FHIR-52863): Add data-absent-reason documentation
* [FHIR-53026](https://jira.hl7.org/browse/FHIR-53026): Provide guidance on behavior of FHIR Quantity with respect to calendar units
* [FHIR-53146](https://jira.hl7.org/browse/FHIR-53146): Add best-practice discussion on use of date and time values
* [FHIR-53147](https://jira.hl7.org/browse/FHIR-53147): Add general language about writing CQL against FHIR
* [FHIR-53198](https://jira.hl7.org/browse/FHIR-53198): Clarify namespace is implied by the containing IG
* [FHIR-53575](https://jira.hl7.org/browse/FHIR-53575): Document best practices for date/time values
* [FHIR-56174](https://jira.hl7.org/browse/FHIR-56174): Allow isEmptyList, isEmptyTuple, and cqlType in Extension
* [FHIR-56227](https://jira.hl7.org/browse/FHIR-56227): Correct mapping of Long to String as only the string (not an L)
* [FHIR-56266](https://jira.hl7.org/browse/FHIR-56266): Clarify that cqf-cqlType extension must be provided on list and tuple types
* [FHIR-56804](https://jira.hl7.org/browse/FHIR-56804): Provide guidance on how to interpret a data requirement in terms of a FHIR API request
* [FHIR-57260](https://jira.hl7.org/browse/FHIR-57260): Reference precision extensions in the evaluation result profile
* [FHIR-57614](https://jira.hl7.org/browse/FHIR-57614): Alias Naming

### STU2 Publication (version 2.0.0)

#### Non-Compatible Changes

* [FHIR-50821](https://jira.hl7.org/browse/FHIR-50821): Added support for inline libraries in Library/$evaluate
* [FHIR-49606](https://jira.hl7.org/browse/FHIR-49606): Required version in narrative if present in the CQL/ELM media type
* [FHIR-49603](https://jira.hl7.org/browse/FHIR-49603): Clarified library versioning conformance requirement

#### Compatible, Substantive Changes

* [FHIR-50721](https://jira.hl7.org/browse/FHIR-50721): Incorporated USCoreCommon functions that are not USCore specific
* [FHIR-50473](https://jira.hl7.org/browse/FHIR-50473): Added mapping for BackboneElement and Extension and documented with examples
* [FHIR-50215](https://jira.hl7.org/browse/FHIR-50215): Added guidance on the use of the cqf-libraryAlias extension
* [FHIR-50172](https://jira.hl7.org/browse/FHIR-50172): Added precision to the mapping of quantity, decimal, and date/time values
* [FHIR-50050](https://jira.hl7.org/browse/FHIR-50050): Added includePrivate to the Library/$evaluate operation
* [FHIR-48683](https://jira.hl7.org/browse/FHIR-48683): Added support for parameter constraints
* [FHIR-48618](https://jira.hl7.org/browse/FHIR-48618): Added support for empty tuples
* [FHIR-48365](https://jira.hl7.org/browse/FHIR-48365): Added ModelInfo settings outside the context of a StructureDefinition
* [FHIR-46559](https://jira.hl7.org/browse/FHIR-46559): Include child library expression results in Library/$evaluate

#### Non-Substantive Changes

* [FHIR-49740](https://jira.hl7.org/browse/FHIR-49740): Clarified ability for in-line expressions to reference declarations in libraries in context
* [FHIR-49626](https://jira.hl7.org/browse/FHIR-49626): Corrected label of changes page
* [FHIR-49625](https://jira.hl7.org/browse/FHIR-49625): Submitted "Plain Language Summary about this Guide"
* [FHIR-49605](https://jira.hl7.org/browse/FHIR-49605): Provided rationale for best-practice, rather than requirement, for version declaration in media types
* [FHIR-49604](https://jira.hl7.org/browse/FHIR-49604): Added rationale and language to library-level identifiers conformance requirement
* [FHIR-49475](https://jira.hl7.org/browse/FHIR-49475): Explain USCore-ModelInfo
* [FHIR-49379](https://jira.hl7.org/browse/FHIR-49379): Clarified representation in narrative sections for code systems, values sets, and codes
* [FHIR-49378](https://jira.hl7.org/browse/FHIR-49378): Corrected mistaken lettering in conformance requirements
* [FHIR-49317](https://jira.hl7.org/browse/FHIR-49317): Punctuation, Spelling, Spacing corrections
* [FHIR-49316](https://jira.hl7.org/browse/FHIR-49316): Clarified release language
* [FHIR-49315](https://jira.hl7.org/browse/FHIR-49315): Clarified terminology-valued types and elements
* [FHIR-49314](https://jira.hl7.org/browse/FHIR-49314): Corrected label of changes page
* [FHIR-49195](https://jira.hl7.org/browse/FHIR-49195): Clarified how profile names are constructed in ModelInfo
* [FHIR-49150](https://jira.hl7.org/browse/FHIR-49150): Updated examples and conventions for fluent function use
* [FHIR-49138](https://jira.hl7.org/browse/FHIR-49138): Updated SNOMED CT version in example
* [FHIR-49103](https://jira.hl7.org/browse/FHIR-49103): Added guidance regarding contains as a terminological operator
* [FHIR-49076](https://jira.hl7.org/browse/FHIR-49076): Corrected links to historical IGs that include previously released material
* [FHIR-48647](https://jira.hl7.org/browse/FHIR-48647): Clarified top-level expression mapping for parameters and data requirements
* [FHIR-45598](https://jira.hl7.org/browse/FHIR-45598): Clarified activity extent description and examples


### STU2 Ballot (version 2.0.0-ballot)

* [FHIR-48919](https://jira.hl7.org/browse/FHIR-48919): Updated discussion of negation to address rejected proposals use case and added activity extent discussion. Applied ([here](patterns.html#negation-in-fhir))
* [FHIR-48819](https://jira.hl7.org/browse/FHIR-48819): Documented fluent function naming convention. Applied ([here](using-cql.html#fluent-functions))
* [FHIR-48814](https://jira.hl7.org/browse/FHIR-48814): Updated examples that did not follow naming conventions. Applied ([here](using-cql.html))
* [FHIR-48641](https://jira.hl7.org/browse/FHIR-48641): Added FHIRHelpers and FHIRCommon libraries. Applied ([here](reference.html))
* [FHIR-48529](https://jira.hl7.org/browse/FHIR-48529): Noted difference in precision between CQL and FHIR date/time types. Applied ([here](conformance.html#fhir-type-mapping))
* [FHIR-48332](https://jira.hl7.org/browse/FHIR-48332): Noted Long mapping to integer64 is only available in R5 and above. Applied ([here](conformance.html#fhir-type-mapping))
* [FHIR-46423](https://jira.hl7.org/browse/FHIR-46423): Added guidance on library name length. Applied ([here](conformance.html#library-name-and-url))
* [FHIR-46112](https://jira.hl7.org/browse/FHIR-46112): Clarified mapping for lists of lists. Applied ([here](conformance.html#fhir-type-mapping))
* [FHIR-45580](https://jira.hl7.org/browse/FHIR-45580): Expanded guidance on use of terminologies. Applied ([here](patterns.html#use-of-terminologies))
* [FHIR-45579](https://jira.hl7.org/browse/FHIR-45579): Updated missing information example to improve flow. Applied ([here](patterns.html#missing-information))

### STU1 Publication (version 1.0.0)

The following changes were made as a result of comments received in the 1.0.0-ballot

> NOTE: This changelist is inclusive of changes published in the 1.0.0-snapshot version

#### Non-Compatible Changes

* [FHIR-43914](https://jira.hl7.org/browse/FHIR-43914): Simplified representation of CQL Options in Parameters Applied ([here](using-elm.html#specifying-translator-options))
* [FHIR-43908](https://jira.hl7.org/browse/FHIR-43908): Created CQL Options profile Applied ([here](StructureDefinition-cql-options.html))
* [FHIR-43762](https://jira.hl7.org/browse/FHIR-43762): CQL CQL Operation: Clarify return ([Applied here](OperationDefinition-cql-cql.html))

#### Compatible, Substantive Changes

* [FHIR-43885](https://jira.hl7.org/browse/FHIR-43885): A Conformance Requirement that SHOULD be followed is confusing Applied ([here](using-elm.html#elm-suitability))
* [FHIR-43780](https://jira.hl7.org/browse/FHIR-43780): Relax prohibition against string-based membership testing Applied ([here](using-cql.html#conformance-requirement-2-10))
* [FHIR-43698](https://jira.hl7.org/browse/FHIR-43698): Conformance requirement 2.10 - provide example Applied ([here](using-cql.html#conformance-requirement-2-10))

#### Non-Substantive Changes

* [FHIR-45296](https://jira.hl7.org/browse/FHIR-45296): QA review fixes
* [FHIR-45273](https://jira.hl7.org/browse/FHIR-45273): Added guidance on using expressions in artifacts (Applied [here](conformance.html#using-expressions))
* [FHIR-44666](https://jira.hl7.org/browse/FHIR-44666): Documented ModelInfo usage
* [FHIR-44551](https://jira.hl7.org/browse/FHIR-44551): Added examples of using CQL parameters (Applied [here](operations.html#examples))
* [FHIR-44548](https://jira.hl7.org/browse/FHIR-44548): Large number of technical corrections Applied ([here](using-cql.html#conformance-requirement-2-2)), ([here](using-cql.html#element-names)), ([here](conformance.html#conformance-requirement-4-4)), ([here](profiles.html)), and ([here](extensions.html))
* [FHIR-44541](https://jira.hl7.org/browse/FHIR-44541): Attributes versus Elements ([Applied here](using-cql.html#conformance-requirement-2-15))
* [FHIR-44512](https://jira.hl7.org/browse/FHIR-44512): add link to cqf-notDoneValueSet ([Applied here](patterns.html#negation-rationale))
* [FHIR-44113](https://jira.hl7.org/browse/FHIR-44113): Consider updating examples to align with Conformance Requirement 2.14 Applied ([here](patterns.html#presence)), ([here](patterns.html#absence)), and ([here](patterns.html#negation-rationale))
* [FHIR-44099](https://jira.hl7.org/browse/FHIR-44099): FHIR version of code structure does not include the term "using" Applied ([here](using-cql.html#code-representation-in-narrative))
* [FHIR-44091](https://jira.hl7.org/browse/FHIR-44091): Missing period ([Applied here](using-cql.html#conformance-requirement-2-10))
* [FHIR-44090](https://jira.hl7.org/browse/FHIR-44090): Consider including the terminology operators link ([Applied here](using-cql.html#conformance-requirement-2-9))
* [FHIR-44089](https://jira.hl7.org/browse/FHIR-44089): Value set is written 5 different ways Changes applied in the whole section ([here](using-cql.html#value-sets))
* [FHIR-44087](https://jira.hl7.org/browse/FHIR-44087): Missing periods ([Applied here](using-cql.html#conformance-requirement-2-6))
* [FHIR-44086](https://jira.hl7.org/browse/FHIR-44086): Confusing Terminology Applied ([here](using-cql.html#data-model))
* [FHIR-44082](https://jira.hl7.org/browse/FHIR-44082): Incomplete Sentence Applied ([here](using-cql.html#conformance-requirement-2-3))
* [FHIR-44079](https://jira.hl7.org/browse/FHIR-44079): Missing period ([Applied here](using-cql.html#conformance-requirement-2-2))
* [FHIR-44077](https://jira.hl7.org/browse/FHIR-44077): Too many spaces before colon ([Applied here](using-cql.html#conformance-requirement-2-2))
* [FHIR-44075](https://jira.hl7.org/browse/FHIR-44075): Conflicting information about underscores Applied ([here](using-cql.html#conformance-requirement-2-1))
* [FHIR-44073](https://jira.hl7.org/browse/FHIR-44073): Incorporated ModelInfo guidance from QICore Applied ([here](using-modelinfo.html))
* [FHIR-44072](https://jira.hl7.org/browse/FHIR-44072): Incorporated Patterns guidance from QICore Applied ([here](patterns.html))
* [FHIR-44071](https://jira.hl7.org/browse/FHIR-44071): Updated negation guidance ([here](patterns.html))
* [FHIR-44069](https://jira.hl7.org/browse/FHIR-44069): "When" should be lower case Applied ([here](using-cql.html#libraries))
* [FHIR-44066](https://jira.hl7.org/browse/FHIR-44066): Should Health Level 7 be upper class Applied ([here](index.html#references))
* [FHIR-44065](https://jira.hl7.org/browse/FHIR-44065): Misspelling of "Explain" in Status: Summary Applied ([here](changes.html))
* [FHIR-44063](https://jira.hl7.org/browse/FHIR-44063): Consider adding an acronyms page Applied ([here](using-cql.html)), ([here](index.html)), ([here](profiles.html)), and ([here](extensions.html))
* [FHIR-44061](https://jira.hl7.org/browse/FHIR-44061): Removed multiple periods in banner
* [FHIR-44059](https://jira.hl7.org/browse/FHIR-44059): Additional documentation on scope and purpose ([Applied here](index.html#summary))
* [FHIR-43931](https://jira.hl7.org/browse/FHIR-43931): Fixed incomplete sentence
* [FHIR-43915](https://jira.hl7.org/browse/FHIR-43915): Clarify double-braces / context in FHIR Query Pattern extension Applied ([here](extensions.html#cql-related-extensions))
* [FHIR-43901](https://jira.hl7.org/browse/FHIR-43901): Created new ModelInfoSettings profile (Applied [here](StructureDefinition-cql-modelinfosettings.html))
* [FHIR-43886](https://jira.hl7.org/browse/FHIR-43886): CQL Library Evaluate: return parameter doesn't always return all expressions ([Applied here](OperationDefinition-cql-library-evaluate.html))
* [FHIR-43882](https://jira.hl7.org/browse/FHIR-43882): Added additional details to 2.18.2 to note profiles are StructureDefinitions with derivation set to constraint
* [FHIR-43881](https://jira.hl7.org/browse/FHIR-43881): Typos: package, csn Applied ([here](using-elm.html#conformance-requirement-5-1))
* [FHIR-43877](https://jira.hl7.org/browse/FHIR-43877): Conflict in Mime Type version guidance and Library profiles Applied ([here](Library-ANCCohort.html)), ([here](Library-ELMExample.html)), ([here](StructureDefinition-elm-json-library.html)), ([here](StructureDefinition-elm-xml-library.html)), and ([here](CapabilityStatement-cql-evaluation-service.html))
* [FHIR-43795](https://jira.hl7.org/browse/FHIR-43795): Clarified Tuple and List type representation (Applied [here](conformance.html#fhir-type-mapping))
* [FHIR-43794](https://jira.hl7.org/browse/FHIR-43794): Clarified top-level expressions can return tuples and lists (Applied [here](conformance.html#fhir-type-mapping))
* [FHIR-43793](https://jira.hl7.org/browse/FHIR-43793): Clarify FHIR Type Mapping for List and Tuple types (Applied [here](conformance.html#fhir-type-mapping))
* [FHIR-43789](https://jira.hl7.org/browse/FHIR-43789): Fixed a typo in 2.14
* [FHIR-43787](https://jira.hl7.org/browse/FHIR-43787): Added Link to and example usage of cqf-notDoneValueSet (Applied [here](patterns.html#negation-rationale))
* [FHIR-43786](https://jira.hl7.org/browse/FHIR-43786): Clarified data type names section (Applied [here](using-cql.html#data-type-names))
* [FHIR-43785](https://jira.hl7.org/browse/FHIR-43785): Define or Replace "Initial Case" ([Applied here](using-cql.html#conformance-requirement-2-13))
* [FHIR-43783](https://jira.hl7.org/browse/FHIR-43783): Clarify purpose of "Representation in Narrative" section Applied ([here](using-cql.html#valueset-representation-in-narrative))
* [FHIR-43777](https://jira.hl7.org/browse/FHIR-43777): Convert text link to hyperlink ([Applied here](using-cql.html#conformance-requirement-2-9))
* [FHIR-43774](https://jira.hl7.org/browse/FHIR-43774): Fixed incomplete sentence in nested libraries ([Applied here](using-cql.html#nested-libraries))
* [FHIR-43765](https://jira.hl7.org/browse/FHIR-43765): Clarified terminologies are examples only ([Applied here](terminology.html))
* [FHIR-43764](https://jira.hl7.org/browse/FHIR-43764): Clarified description of prefetchData.data ([Applied here](OperationDefinition-cql-library-evaluate.html))
* [FHIR-43763](https://jira.hl7.org/browse/FHIR-43763): Clarified description of prefetchData.key ([Applied here](OperationDefinition-cql-library-evaluate.html))
* [FHIR-43760](https://jira.hl7.org/browse/FHIR-43760): Clarified description of prefetchData.data ([Applied here](OperationDefinition-cql-cql.html))
* [FHIR-43759](https://jira.hl7.org/browse/FHIR-43759): Clarified description of prefetchData.key ([Applied here](OperationDefinition-cql-cql.html))
* [FHIR-43758](https://jira.hl7.org/browse/FHIR-43758): Added binding to CQL Access Modifier ([Applied here](extensions.html))
* [FHIR-43755](https://jira.hl7.org/browse/FHIR-43755): Added guidance on absence of isRetrievable extension ([Applied here](extensions.html))
* [FHIR-43754](https://jira.hl7.org/browse/FHIR-43754): Added guidance on absence of isIncluded extension ([Applied here](extensions.html))
* [FHIR-43752](https://jira.hl7.org/browse/FHIR-43752): Added missing extension references ([Applied here](extensions.html))
* [FHIR-43747](https://jira.hl7.org/browse/FHIR-43747): Added a dependency slice to relatedArtifact in the CQLModule profile
* [FHIR-43742](https://jira.hl7.org/browse/FHIR-43742): Consider tightening ELM Library profile requirements w/ invariants Applied ([here](StructureDefinition-elm-json-library.html), [here](StructureDefinition-elm-xml-library.html))
* [FHIR-43741](https://jira.hl7.org/browse/FHIR-43741): CQL Module: Consider using invariant to require parameters have defaultValue or cqlType ([Applied here](StructureDefinition-cql-module-definitions.html))
* [FHIR-43740](https://jira.hl7.org/browse/FHIR-43740): CQL Module: Clarify inputParameters extension vs Library.parameter element ([Applied here](StructureDefinition-cql-module-definitions.html))
* [FHIR-43739](https://jira.hl7.org/browse/FHIR-43739): Tightened CQLModelInfo profile ([Applied here](StructureDefinition-cql-modelinfo.html))
* [FHIR-43738](https://jira.hl7.org/browse/FHIR-43738): Tightened CQLLibrary profile ([Applied here](StructureDefinition-cql-library.html))
* [FHIR-43737](https://jira.hl7.org/browse/FHIR-43737): Clarify use of data absent reason codes in CQL Evaluation Result Applied ([here](StructureDefinition-cql-parameters.html))
* [FHIR-43734](https://jira.hl7.org/browse/FHIR-43734): Mismatch between CQL Capability Statement profile and example Applied ([here](StructureDefinition-cql-capabilitystatement.html))
* [FHIR-43733](https://jira.hl7.org/browse/FHIR-43733): Typo: A library profiles Applied ([here](profiles.html#profiles))
* [FHIR-43732](https://jira.hl7.org/browse/FHIR-43732): Incorrect reference to CRMI IG Applied ([here](conformance.html#conformance-requirement-4-7))
* [FHIR-43731](https://jira.hl7.org/browse/FHIR-43731): Page listing does not match menu Applied ([here](index.html#how-to-read-this-guide)) and in menu.xml
* [FHIR-43703](https://jira.hl7.org/browse/FHIR-43703): Updated example in Concepts to include a code from another system
* [FHIR-43666](https://jira.hl7.org/browse/FHIR-43666): Fixed incomplete sentence
* [FHIR-43665](https://jira.hl7.org/browse/FHIR-43665): Clarified conformance requirement 1.1 (Applied [here](conformance.html#conformance-requirement-4-7))
* [FHIR-43582](https://jira.hl7.org/browse/FHIR-43582): Added -version to the CQL naming convention conformance requirement 2.18
* [FHIR-43581](https://jira.hl7.org/browse/FHIR-43581): Clarified negation guidance
* [FHIR-43480](https://jira.hl7.org/browse/FHIR-43480): Typo in Conformance Requirement 2.17
* [FHIR-43479](https://jira.hl7.org/browse/FHIR-43479): Removed quotes from parameters in the example in 2.8
* [FHIR-43439](https://jira.hl7.org/browse/FHIR-43439): Clarified human readable representation of codes
* [FHIR-43436](https://jira.hl7.org/browse/FHIR-43436): Finished sentence on 2.1.2 
* [FHIR-43425](https://jira.hl7.org/browse/FHIR-43425): Fixed reference to CRMI
* [FHIR-43418](https://jira.hl7.org/browse/FHIR-43418): Typo fixes on using CQL page
* [FHIR-43340](https://jira.hl7.org/browse/FHIR-43340): Clarified modelInfoSettings

### Initial STU 1 Ballot Changes (version 1.0.0-ballot)

This is the first ballot of this implementation guide in this form, but the content has been balloted and published in multiple prior implementation guides, including:

* [Clinical Guidelines](https://hl7.org/fhir/uv/cpg/libraries.html)
* [Quality Measures](https://hl7.org/fhir/us/cqfmeasures/using-cql.html)
* [Canonical Resource Management Infrastructure](https://hl7.org/fhir/uv/crmi/2023Sep/using-cql.html)

The following changes were made as a result of ballot comments received in the September 2023 ballot of the Canonical Resource Management Infrastructure IG. One of those comments was the suggestion to break this CQL-specific content out into its own implementation guide; this IG is the result of that change.

* [FHIR-43076](https://jira.hl7.org/browse/FHIR-43076): Use a dataAbsentReason extension to indicate missing results
* [FHIR-43075](https://jira.hl7.org/browse/FHIR-43075): Add guidance on missing information
* [FHIR-42921](https://jira.hl7.org/browse/FHIR-42921): Consider requiring the use of a SignatureLevel higher than none
* [FHIR-42574](https://jira.hl7.org/browse/FHIR-42574): Libraries are not required for CQL
* [FHIR-42573](https://jira.hl7.org/browse/FHIR-42573): Explaining conformance requirement 4.12
* [FHIR-42571](https://jira.hl7.org/browse/FHIR-42571): Representation in a Library needs clarification
* [FHIR-42570](https://jira.hl7.org/browse/FHIR-42570): Code URI expectation inconsistent
* [FHIR-42569](https://jira.hl7.org/browse/FHIR-42569): What is "knowledge artifact CQL"?
* [FHIR-42568](https://jira.hl7.org/browse/FHIR-42568): Why so much discussion about VSAC in an international spec?
* [FHIR-42567](https://jira.hl7.org/browse/FHIR-42567): Use a value set avoiding OIDs
* [FHIR-42566](https://jira.hl7.org/browse/FHIR-42566): Update location of code system URIs
* [FHIR-42565](https://jira.hl7.org/browse/FHIR-42565): How is the association between a namespace and URI established?
* [FHIR-42562](https://jira.hl7.org/browse/FHIR-42562): Put versioning stuff together
* [FHIR-42561](https://jira.hl7.org/browse/FHIR-42561): Explain identifier rules
* [FHIR-42560](https://jira.hl7.org/browse/FHIR-42560): Better explain library declarations
* [FHIR-42559](https://jira.hl7.org/browse/FHIR-42559): Clarify language around CQL artifacts
* [FHIR-41869](https://jira.hl7.org/browse/FHIR-41869): No content in this ModelInfo section of Using CQL
* [FHIR-41868](https://jira.hl7.org/browse/FHIR-41868): Provide more context in examples

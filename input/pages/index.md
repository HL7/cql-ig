

{:toc}

Where possible, new content will be highlighted with green text and background, and modified content with brown text and a yellow background. Use the "Highlight text changes?" option in the page header to turn highlighting on or off.
{:.new-content}

{: #using-cql-with-fhir-implementation-guide}

### Summary
{: #summary}

[Clinical Quality Language (CQL)](https://cql.hl7.org) is a clinically-focused query language that can be used to express logic in a broad range of healthcare use cases, including clinical decision and cognitive support, public health and quality reporting, computable clinical guidelines, research trial eligibility, and many others. Several implementation guides have been published that include conformance criteria related to the use of CQL in these contexts. This implementation guide is the result of extracting common aspects of that support to a universal realm, broadly applicable implementation guide that supports the use of CQL with Fast Healthcare Interoperability Resources (FHIR). Future versions of those implementation guides should consider referencing the conformance and guidance established here.

Much of the content in this implementation guide has been balloted, published, reviewed, implemented, and refined over many years as part of [Quality Measure Implementation Guide (STU4 and prior)](https://hl7.org/fhir/us/cqfmeasures/STU4), [FHIR Clinical Guidelines (STU1)](https://hl7.org/fhir/uv/cpg/STU1), [Quality Improvement Profile (QI-Core) (STU6 and prior)](https://hl7.org/fhir/us/qicore/STU6), and the [Canonical Resource Management Infrastructure IG (STU1)](https://hl7.org/fhir/uv/crmi/STU1).

Some of the conformance language and requirements described in this implementation guide, particularly around the use of terminology, may be applicable more broadly. We propose the inclusion of appropriate conformance requirements and guidance in a future version of the CQL specification.

### Scope of Use

The intent of this implementation guide is to support the use of CQL with FHIR in general. It is a universal realm specification and is intended to be broadly applicable to any use case that involves libraries or expressions of CQL evaluating against FHIR resources, including:

* Library profiles to support packaging of CQL (and compiled CQL, or Expression Logical Model (ELM)) as FHIR Library resources
* Evaluation support profiles to facilitate the representation of structured information about a logic library, as well as the result of evaluating a logic library
* {:.modified-content} CQL Evaluation Service, CQL Expression Evaluation Service, and CQL Cohort Evaluation Service capability statements
* Operations to support evaluation of CQL expressions ([$cql](OperationDefinition-cql-cql.html)) and CQL libraries ([Library/$evaluate](OperationDefinition-cql-library-evaluate.html))
* {:.new-content} Cohort definition profiles (CQLGroupDefinition and CQLGroupResult) and the [Group/$evaluate](OperationDefinition-cql-group-evaluate.html) operation to support the use of CQL to define and evaluate cohorts ([Cohort Definitions](cohort-definitions.html))
* Model Information (ModelInfo)-related profiles to facilitate configuration of ModelInfo for FHIR implementation guides
* {:.new-content} Authoring guidance, including conformance requirements, conventions, and patterns for accessing FHIR data with CQL, with resource-specific patterns for patients, encounters, conditions and allergies, observations, services and devices, medications, and claims
* {:.modified-content} Universally applicable CQL Artifacts for use with FHIR, including FHIR-ModelInfo, FHIRHelpers, FHIRCommon, PatientCommon, EncounterCommon, ConditionCommon, ObservationCommon, ServiceCommon, MedicationCommon, ClaimCommon, and ClaimElements

### How to read this Guide
{: #how-to-read-this-guide}

#### Target Audiences

This implementation guide is targeted at two main audiences:

1. **Authors**: Persons involved in the development of CQL-based FHIR Knowledge Artifacts that are authoring CQL, either directly or with tooling assistance
2. **Integrators**: Persons involved in the development of systems that support authoring, publishing, distributing, and implementing CQL-based FHIR Knowledge Artifacts

This Guide is divided into several pages which are listed at the top of each
page in the menu bar:
-  **[Home](index.html)**: Summary and background information on Using CQL with FHIR.
-  **Authoring**:
    -  **[Using CQL](using-cql.html)**: Conformance requirements for using Clinical Quality Language as part of authoring FHIR Knowledge Artifacts.
    -  **[Patterns](patterns.html)**: Patterns and guidance for using Clinical Quality Language as part of authoring FHIR Knowledge Artifacts.
    -  {:.new-content} **[Patient Patterns](patterns-patient.html)**: Patterns for accessing information about the patient, including age, birth date and time, gender, sex parameters for clinical use, deceased, and name.
    -  {:.new-content} **[Encounter Patterns](patterns-encounter.html)**: Patterns for accessing information about encounters, including status and period, class and type, length of stay, reason for visit, diagnoses, admission and discharge, locations, and grouping encounters into hospitalizations.
    -  {:.new-content} **[Condition and Allergy Patterns](patterns-condition.html)**: Patterns for accessing information about conditions and allergies and intolerances, including category, clinical and verification status, onset, abatement, and prevalence, diagnosis date, and history of a condition.
    -  {:.new-content} **[Observation Patterns](patterns-observation.html)**: Patterns for accessing observations and diagnostic reports, including status, category, values, components, interpretation, timing, specimen collection time, and the results of a diagnostic report.
    -  {:.new-content} **[Service and Device Patterns](patterns-service.html)**: Patterns for accessing requested services, procedures performed, and devices, including status, intent, and prohibition, rejected requests, fulfillment of a request, procedure priority, information in multiple resources, requested devices, devices in use, communication, and resources without a primary code path.
    -  {:.new-content} **[Medication Patterns](patterns-medications.html)**: Patterns for accessing the FHIR medication and immunization resources, including ordering, administering, and dispensing medications and their negated forms, and immunizations performed, not done, and recommended.
    -  {:.new-content} **[Claim Patterns](patterns-claims.html)**: Patterns for using claim information, including claim status, use, and type, institutional and professional claims, flattening claim items to consider diagnoses and procedures, relating claim information to an encounter, clinical versus billing representations, billed services, and coverage.
    -  {:.new-content} **[Conventions](conventions.html)**: Formatting and naming conventions and best practices for authoring Clinical Quality Language.
-  **Integrating**:
    -  **[Conformance](conformance.html)**: Conformance requirements for integrating Clinical Quality Language as part of systems that support authoring, publishing, distribution, and implementing FHIR Knowledge Artifacts.
    -  {:.new-content} **[FHIR Query Patterns](query-patterns.html)**: Construction, coverage, and consumption of FHIR query patterns for the data requirements of CQL-based artifacts.
    -  **[Using ELM](using-elm.html)**: Conformance requirements for the use of Expression Logical Model (ELM) artifacts.
    -  **[Using ModelInfo](using-modelinfo.html)**: Conformance requirements for the use of ModelInfo.
    -  {:.new-content} **[Cohort Definitions](cohort-definitions.html)**: Conformance requirements for the use of CQL to define cohorts, and the evaluation of cohort definitions.
    -  {:.new-content} **[Conformance Requirements Index](requirements.html)**: Index of every conformance requirement in this implementation guide, with the actors each applies to, and a checklist for implementers of evaluation engines.
    -  {:.new-content} **[Architectural Guidance](architectural-guidance.html)**: Architectural guidance for implementers of systems that evaluate CQL-based knowledge artifacts, including data access, terminology, and performance considerations.
    -  {:.new-content} **[Worked Example](worked-example.html)**: An end-to-end example, from a CQL library, through the FHIR Library resource, a cohort definition, its data requirements and query patterns, and evaluation with Group/$evaluate, to the cohort result.
-  **CQL Artifacts**:
    -  {:.new-content} **[Library Reference](reference.html)**: Index of the libraries published by this implementation guide, and of the declarations they define, with links to the topics that discuss them
    -  **[FHIR ModelInfo](fhir-modelinfo.html)**: Description of the contents of the base FHIR ModelInfo
    -  **[FHIRHelpers](Library-FHIRHelpers.html)**: Conversion functions used to simplify access to FHIR data types
    -  **[FHIRCommon](Library-FHIRCommon.html)**: Library of common functions and declarations for use in FHIR artifacts
    -  {:.new-content} **[PatientCommon](Library-PatientCommon.html)**: Library of age, name, deceased, and sex parameter for clinical use functions for the FHIR Patient resource
    -  {:.new-content} **[EncounterCommon](Library-EncounterCommon.html)**: Library of length of stay, reason for visit, diagnosis, location, and hospitalization functions for the FHIR Encounter resource
    -  {:.new-content} **[ConditionCommon](Library-ConditionCommon.html)**: Library of category, clinical status, verification status, prevalence, and relevant date functions for the FHIR Condition and AllergyIntolerance resources
    -  {:.new-content} **[ObservationCommon](Library-ObservationCommon.html)**: Library of category, status, interpretation, component, and result functions for the FHIR Observation and DiagnosticReport resources
    -  {:.new-content} **[ServiceCommon](Library-ServiceCommon.html)**: Library of temporal accessor, status, intent, and selection functions for the FHIR Procedure, ServiceRequest, DeviceRequest, and DeviceUseStatement resources
    -  {:.new-content} **[MedicationCommon](Library-MedicationCommon.html)**: Library of status, intent, category, selection, and temporal accessor functions for the FHIR medication and immunization resources
    -  {:.new-content} **[ClaimCommon](Library-ClaimCommon.html)**: Library of status, use, and type functions for the FHIR Claim and ExplanationOfBenefit resources, and type functions for claim diagnoses and procedures, and status functions for the FHIR Coverage resource
    -  {:.new-content} **[ClaimElements](Library-ClaimElements.html)**: Library of element expressions that flatten the items, diagnoses, and procedures of FHIR Claim resources, and a function to relate claim information to an encounter
-  **FHIR Artifacts**: 
    -  **[Profiles](profiles.html)**: List of profiles defined for use by knowledge artifacts.
    -  **[Extensions](extensions.html)**: List of extensions defined and used by knowledge artifacts.
    -  **[Operations](operations.html)**: The operations defined for evaluating CQL ($cql, Library/$evaluate, and Group/$evaluate), and for resolving CQL namespaces.
    -  **[Capabilities](capabilities.html)**: Capability statements for services that evaluate CQL expressions, libraries, and cohort definitions.
    -  **[Terminology](terminology.html)**: List of CodeSystems and ValueSets.
    -  **[Artifacts Summary](artifacts.html)**: List of the FHIR artifacts defined as part of this implementation guide.
-  **[Downloads](downloads.html)**: Links to downloadable artifacts for implementations.
-  **[Changes](changes.html)**: Changes made in each version of the Using CQL with FHIR Implementation Guide.

### Acknowledgements

This Implementation Guide was made possible by the thoughtful contributions of the following people and organizations:

* Brian Kaney, Vermonster - Editor
* Bryant Austin, Smile Digital Health - Contributor
* Clinical Quality Information (CQI) Work Group
* Michael Holck, ICF - Contributor
* Ewout Kramer, Firely - Contributor
* Carl Leitner - Contributor
* Rob McClure, Md Partners - Contributor
* Evan Muchasak, NCQA - Contributor
* Rob Reynolds, Smile Digital Health - Contributor
* Brenin Rhodes, Smile Digital Health - Contributor
* Bryn Rhodes, Smile Digital Health - Editor
* Derek Ritz - Contributor
* Chris Schuler, Smile Digital Health - Contributor
* Jennifer Seeman, ICF - Contributor
* Adam Stevenson, Smile Digital Health - Contributor

In addition, the editors would like to thank the many reviewers that provided detailed and insightful comments as part of balloting and preparation of this content, including Chris Moesel, Lloyd McKenzie, Jonathan Percival, Yan Heras, Paul Denning, Juliet Rubini, Angela Flanagan, Isaac Vetter, and many others.

### References
{: #references}

Health Level Seven. Clinical Quality Framework - HL7 Clinical Decision Support Work Group Confluence Page. [Online]. Available from: [https://confluence.hl7.org/display/CQIWC/Clinical Quality Framework](https://confluence.hl7.org/display/CQIWC/Clinical%20Quality%20Framework) [Accessed 11 October 2019].

Health Level Seven. Clinical Quality Language. [Online]. Available from: [https://cql.hl7.org](https://cql.hl7.org) [Accessed October 2023].

Health Level Seven. FHIR Clinical Guidelines. [Online]. Available from: [https://hl7.org/fhir/uv/cpg](https://hl7.org/fhir/uv/cpg) [Accessed October 2023].

Health Level Seven. Canonical Resource Management Infrastructure. [Online]. Available from: [https://hl7.org/fhir/uv/crmi](https://hl7.org/fhir/uv/crmi) [Accessed May 2024].

Health Level Seven. Quality Measure Implementation Guide. [Online]. Available from: [https://hl7.org/fhir/us/cqfmeasures](https://hl7.org/fhir/us/cqfmeasures) [Accessed October 2023].

Health Level Seven. HL7 Cross-Paradigm Specification: Representing Negatives. [Online]. Available from: [https://www.hl7.org/implement/standards/product_brief.cfm?product_id=592](https://www.hl7.org/implement/standards/product_brief.cfm?product_id=592) [Accessed March 2024].

Health Level Seven. FHIR Quality Profile. [Online]. Available from: [https://hl7.org/fhir/us/qicore](https://hl7.org/fhir/us/qicore) [Accessed March 2024].

Health Level Seven. US Core. [Online]. Available from: [https://hl7.org/fhir/us/core](https://hl7.org/fhir/us/core) [Accessed March 2024].

### Dependencies

{% lang-fragment dependency-table-short.xhtml %}

### Cross Version Analysis

{% lang-fragment cross-version-analysis.xhtml %}

### Global Profiles

{% lang-fragment globals-table.xhtml %}

### Intellectual Property Statements

{% lang-fragment ip-statements.xhtml %}

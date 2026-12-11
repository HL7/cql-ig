{:toc}

{: #using-elm}

This topic specifies conformance requirements for the use of Expression Logical Model (ELM) content as part of FHIR Knowledge Artifacts.

### Translation to ELM
{: #translation-to-elm}

Tooling exists to support translation of CQL to ELM for distribution in XML or JSON formats. These distributions can be
included with knowledge artifacts to facilitate implementation. Translator tooling applies to both measure and decision
support development, and has several options available to make use of different data models in different environments. The options are defined by the [CQL Options](StructureDefinition-cql-options.html) profile, which is the definition of each option, its allowed values, and its default, and the use of the options is described in the following sections.

For ELM content to be evaluated consistently in different environments, an executable package needs to identify the versions of, and the dependencies on, everything that was used to produce the ELM, and that can affect the results of evaluating it. The following table summarizes the information needed to support a complete executable package, and where the requirements for each are specified:
{:.new-content}

|Information|Requirements|
|----|----|
|CQL/ELM version|[Conformance Requirement 4.6 (Specifying CQL Version)](conformance.html#conformance-requirement-4-6)|
|Translator name and version used to produce the ELM|The `translator` and `translatorVersion` parameters of the [CQL Options](StructureDefinition-cql-options.html) referenced by the `cqf-cqlOptions` extension, see [Conformance Requirement 5.3 (Specifying Translator Options)](#conformance-requirement-5-3), and [Conformance Requirement 5.4 (ELM Suitability)](#conformance-requirement-5-4)|
|Translator options used to produce the ELM|[Conformance Requirements 5.2 (Recommended Translator Options)](#conformance-requirement-5-2), [5.3 (Specifying Translator Options)](#conformance-requirement-5-3), and [5.4 (ELM Suitability)](#conformance-requirement-5-4)|
|FHIR version|The version of the data model declaration, see [Conformance Requirement 2.5 (CQL Using FHIR-based Data Models)](using-cql.html#conformance-requirement-2-5)|
|Profile and implementation guide package versions|The namespace and version of the ModelInfo for the implementation guide, see [Conformance Requirement 6.1 (ModelInfo Libraries)](using-modelinfo.html#conformance-requirement-6-1)|
|ModelInfo canonical URL and version|[Conformance Requirements 4.5 (Related Artifacts)](conformance.html#conformance-requirement-4-5) and [6.1 (ModelInfo Libraries)](using-modelinfo.html#conformance-requirement-6-1)|
|ModelInfo generation approach and settings|[Derived ModelInfo](using-modelinfo.html#derived-modelinfo), [Profile-informed ModelInfo](using-modelinfo.html#profile-informed-modelinfo), and [ModelInfo Settings](using-modelinfo.html#modelinfo-settings)|
|Generated ELM|[Conformance Requirement 5.1 (ELM Libraries)](#conformance-requirement-5-1)|
|Source CQL (optional, to link the ELM back to the source CQL)|[Conformance Requirements 5.1 (ELM Libraries)](#conformance-requirement-5-1) and [5.2 (Recommended Translator Options)](#conformance-requirement-5-2) (the `EnableAnnotations` and `EnableLocators` options)|
|Dependency manifest|[Conformance Requirement 4.5 (Related Artifacts)](conformance.html#conformance-requirement-4-5), and the [Version Manifest](https://hl7.org/fhir/uv/crmi/version-manifest.html) topic of the Canonical Resource Management Infrastructure (CRMI) implementation guide|
|Test data with expected results|The [Testing](https://hl7.org/fhir/uv/crmi/testing.html) topic of the CRMI implementation guide|
{: .grid .new-content}

Before evaluating ELM, evaluating environments need to determine whether the ELM is suitable for use in that environment, as described in [ELM Suitability](#elm-suitability). It is recommended that evaluating environments not silently substitute a different ModelInfo or translator configuration than the one used to produce the ELM. If such a substitution is made (e.g. re-translating the source CQL with different translator options), it is recommended that the substitution be recorded, for example, in the results of the evaluation.
{:.new-content}

**Conformance Requirement 5.1 (ELM Libraries):** [<img src="conformance.png" width="20" class="self-link" height="20"/>](#conformance-requirement-5-1)
{: #conformance-requirement-5-1}

_FHIR-specific requirement (items 1 and 2):_ These requirements describe the distribution of ELM in FHIR Library resources. _General CQL requirement (item 3):_ The logical equivalence of ELM to the CQL from which it was translated is applicable to all CQL usage. This is a candidate for inclusion in the CQL specification (see [Conventions](conventions.html)).
{:.new-content}

1. Compiled ELM **MAY** be distributed either independently, or in combination with the source CQL
2. Libraries that include ELM **SHALL** conform to either the [ELMJSONLibrary](StructureDefinition-elm-json-library.html) or [ELMXMLLibrary](StructureDefinition-elm-xml-library.html) (or both)
3. Compiled ELM **SHALL** be logically equivalent to the source CQL

**Conformance Requirement 5.2 (Recommended Translator Options):** [<img src="conformance.png" width="20" class="self-link" height="20"/>](#conformance-requirement-5-2)
{: #conformance-requirement-5-2}

_FHIR-specific best practice:_ These options are recommended for the development of knowledge artifacts with FHIR.
{:.new-content}

For knowledge artifact development with FHIR, the following options are recommended:

| Option | Description | Recommendation |
|----|----|----|
| EnableAnnotations | This instructs the translator to include the source CQL as an annotation within the ELM. | This option **SHOULD** be used to ensure that the distributed ELM could be linked back to the source CQL. |
| EnableLocators | This instructs the translator to include line number and character information for each ELM node. | This option **SHOULD** be used to ensure that distributed ELM could be tied directly to the input source CQL. |
| DisableListDemotion | This instructs the translator to disallow demotion of list-valued expressions to singletons. The list demotion feature of CQL is used to enable functionality related to use with FHIRPath. | This option **SHOULD** be used with knowledge artifacts to ensure list demotion does not occur unexpectedly. |
| DisableListPromotion | This instructs the translator to disallow promotion of singletons to list-valued expressions. The list promotion feature of CQL is used to enable functionality related to use with FHIRPath. | This option **SHOULD** be used with knowledge artifacts to ensure list promotion does not occur unexpectedly. |
| DisableMethodInvocation | This instructs the translator to disallow method-style invocation. The method-style invocation feature of CQL is used to enable functionality related to use with FHIRPath. | This option **SHOULD NOT** be used with FHIR-based knowledge artifacts because it prevents the use of the fluent functions feature of CQL 1.5, which can be used to significantly improve readability of knowledge artifact logic, especially when accessing extensions. |
| EnableDateRangeOptimization | This instructs the translator to optimize date range filters by moving them inside retrieve expressions. | This feature **MAY** be used with knowledge artifacts. |
| EnableResultTypes | This instructs the translator to include inferred result types in the output ELM. | This feature **MAY** be used with knowledge artifacts. |
| EnableDetailedErrors | This instructs the translator to include detailed error information. By default, the translator only reports root-cause errors. | This feature **SHOULD NOT** be used with knowledge artifacts. |
| DisableListTraversal | This instructs the translator to disallow traversal of list-valued expressions. With knowledge artifacts, disabling this feature would prevent a useful capability. | This feature **SHOULD NOT** be used with knowledge artifacts. |
| SignatureLevel | This setting controls whether the `signature` element of a FunctionRef will be populated. | The SignatureLevel **SHOULD** be `Overloads` or `All` to ensure signature information is present. |
{: .grid }

The options in this table, and in the requirements below, are named as they are in the [CQL Options](StructureDefinition-cql-options.html) profile, with an initial upper-case letter (for example, the EnableAnnotations option is the `enableAnnotations` parameter). See the profile for the complete definition of each option, including its allowed values and its default.
{:.new-content}

#### Specifying Translator Options
{: #specifying-translator-options}

The FHIR Extensions Pack defines the [cqlOptions]({{site.data.fhir.ver.ext}}/StructureDefinition-cqf-cqlOptions.html) extension to support defining the expected translator options used with a given Library, or set of Libraries. When this extension is not used, the recommended options above **SHOULD** be used. When this extension is present on a Library, it **SHALL** be used to provide options to the translator when translating CQL for that library. When this extension is present in an asset collection or implementation guide, it **SHALL** be used to provide options to the translator unless the options are provided directly by the library.

**Conformance Requirement 5.3 (Specifying Translator Options):** [<img src="conformance.png" width="20" class="self-link" height="20"/>](#conformance-requirement-5-3)
{: #conformance-requirement-5-3}

_FHIR-specific requirement and best practice:_ These requirements describe how translator options are specified for CQL and ELM libraries represented as FHIR Library resources.
{:.new-content}

1. Translator options **SHOULD** be provided in a [CQLLibrary](StructureDefinition-cql-library.html), [ELMJSONLibrary](StructureDefinition-elm-json-library.html), or [ELMXMLLibrary](StructureDefinition-elm-xml-library.html)
2. Translator options specified in a Library take precedence over options defined in an asset collection or implementation guide
3. If no translator options are provided, the recommended options above **SHOULD** be used
4. If translator options are provided in a CQLLibrary, ELMJSONLibrary, or ELMXMLLibrary, the options **SHALL** be consistent with the translator options reported by the ELM content

The `cqlOptions` extension references a contained `Parameters` resource conforming to the [CQL Options](StructureDefinition-cql-options.html) profile, which contains a parameter for each option specified, as well as `translator` and `translatorVersion` parameters that indicate the translator, and the version of the translator, used to produce the ELM. For example:

```json
{
  "resourceType": "Library",
  "id": "FHIRCommon",
  "meta": {
    "profile": [ "http://hl7.org/fhir/uv/cql/StructureDefinition/cql-library" ]
  },
  "contained": [ {
    "resourceType": "Parameters",
    "id": "options",
    "meta": {
      "profile": [ "http://hl7.org/fhir/uv/cql/StructureDefinition/cql-options" ]
    },
    "parameter": [ {
      "name": "translator",
      "valueString": "https://github.com/cqframework/clinical_quality_language"
    }, {
      "name": "translatorVersion",
      "valueString": "3.9.0"
    }, {
      "name": "enableAnnotations",
      "valueBoolean": true
    }, {
      "name": "enableLocators",
      "valueBoolean": true
    }, {
      "name": "disableListDemotion",
      "valueBoolean": true
    }, {
      "name": "disableListPromotion",
      "valueBoolean": true
    }, {
      "name": "format",
      "valueString": "XML"
    }, {
      "name": "format",
      "valueString": "JSON"
    }, {
      "name": "analyzeDataRequirements",
      "valueBoolean": true
    }, {
      "name": "collapseDataRequirements",
      "valueBoolean": true
    }, {
      "name": "compatibilityLevel",
      "valueString": "1.5"
    }, {
      "name": "enableCqlOnly",
      "valueBoolean": false
    }, {
      "name": "errorLevel",
      "valueString": "Info"
    }, {
      "name": "signatureLevel",
      "valueString": "Overloads"
    }, {
      "name": "validateUnits",
      "valueBoolean": true
    }, {
      "name": "verifyOnly",
      "valueBoolean": false
    } ]
  } ],
  "extension": [ {
    "url": "http://hl7.org/fhir/StructureDefinition/cqf-cqlOptions",
    "valueReference": {
      "reference": "#options"
    }
  } ],
  "url": "http://hl7.org/fhir/uv/cql/Library/FHIRCommon",
  "version": "3.0.0",
  "name": "FHIRCommon",
  ...
}
```

#### ELM Suitability
{: #elm-suitability}

Because certain translator options impact language features and functionality, translated ELM may not be suitable for use in all contexts if the options used to produce the ELM are inconsistent with the options in use in the evaluating environment. The suitability of ELM for use in a given environment is determined as described in the following requirements:

**Conformance Requirement 5.4 (ELM Suitability):** [<img src="conformance.png" width="20" class="self-link" height="20"/>](#conformance-requirement-5-4)
{: #conformance-requirement-5-4}

_General CQL requirement (and best practice, item 4):_ The suitability of ELM for use in an evaluation environment, based on the options used to translate it, is applicable to all ELM usage. This is a candidate for inclusion in the CQL specification (see [Conventions](conventions.html)).
{:.new-content}

1. If the library has function overloads (i.e. function definitions with the same name and different argument lists), the ELM **SHALL** have been translated with a SignatureLevel of `Overloads` or `All`
2. If the evaluation environment or the ELM translator options have a compatibility level set, the compatibility level of the environment **SHALL** be consistent with the compatibility level used to produce the ELM
3. If the ELM has a compatibility level set, the version of the translator used in the evaluation environment **SHALL** support that compatibility level
4. The translator version used to produce the ELM **SHOULD** be consistent with the translator version used in the evaluation environment
5. The translator options used in the evaluation environment **SHALL** be consistent with the translator options used to produce the ELM for at least the following options:
    * DisableListTraversal
    * DisableListDemotion
    * DisableListPromotion
    * EnableIntervalDemotion
    * EnableIntervalPromotion
    * DisableMethodInvocation
    * RequireFromKeyword
    * SignatureLevel
6. For authoring environments, the following additional translator options **MAY** be used to determine suitability of available ELM:
    * EnableAnnotations
    * EnableLocators
    * EnableResultTypes


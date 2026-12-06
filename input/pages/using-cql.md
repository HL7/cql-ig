{:toc}

{: #using-cql}

This topic specifies conformance requirements for the use of Clinical Quality Language (CQL) with Fast Healthcare Interoperability Resources (FHIR), whether that be as in-line expressions in expression-valued elements, or in CQL libraries contained in FHIR Library resources.

The conformance requirements in this topic fall into four categories, and each conformance requirement (or, where it combines categories, each item) indicates which category it belongs to:
{:.new-content}

* {:.new-content} _FHIR-specific requirements_ follow from the use of CQL with FHIR, for example from the way CQL libraries are packaged in FHIR Library resources, or the way CQL references FHIR data models and terminology.
* {:.new-content} _General CQL requirements_ are not specific to FHIR, and apply to all CQL usage.
* {:.new-content} _FHIR-specific best practices_ are recommendations for the use of CQL with FHIR.
* {:.new-content} _General CQL best practices_ are recommendations for authoring CQL that are not specific to FHIR, and apply to all CQL usage.

General CQL requirements and best practices are included in this implementation guide to promote consistent, readable, and shareable CQL in FHIR-based knowledge artifacts, and are candidates for inclusion in the CQL specification; see also the [Conventions](conventions.html) topic.
{:.new-content}

### Libraries
{: #libraries}

Declarations in CQL are packaged in containers called _libraries_ which provide a unit for the definition, distribution, and versioning of CQL logic. The following conformance requirements and guidance apply when libraries of CQL are used with FHIR knowledge artifacts.

**Conformance Requirement 2.1 (Library Declaration):** [<img src="conformance.png" width="20" class="self-link" height="20"/>](#conformance-requirement-2-1)
{: #conformance-requirement-2-1}

_FHIR-specific requirement:_ The library name identifies the FHIR Library resource that contains the library: it is used as the `name` of the Library resource and the last segment of its `url` (see [Conformance Requirement 4.2](conformance.html#conformance-requirement-4-2)), and typically as its `id`, which cannot contain underscores.
{:.new-content}

  1. Any CQL library used by a FHIR artifact **SHALL** contain a [library declaration.](https://cql.hl7.org/02-authorsguide.html#library)
  2. The library identifier **SHALL** be a valid un-quoted identifier and **SHALL NOT** contain underscores. The library identifier **SHALL** only contain alphanumeric characters.

> The example in the Author's Guide from the above library declaration link is not following the "Using CQL With FHIR" convention of prohibiting underscores in library names.

For example:

```cql
library EXM146
```

This declaration specifies the name of the library as `EXM146`. See the discussion on [Library Resources](conformance.html#library-resources) for more information on library naming conventions.

#### Library Versioning
{: #library-versioning}

This Implementation Guide (IG) recommends [Semantic Versioning](https://semver.org) be used to version libraries used within knowledge artifacts to help track and manage dependencies.

**Conformance Requirement 2.2 (Library Versioning):** [<img src="conformance.png" width="20" class="self-link" height="20"/>](#conformance-requirement-2-2)
{: #conformance-requirement-2-2}

_FHIR-specific requirement (items 1, 3, and 4):_ The library version is the version of the FHIR Library resource that contains the library, and is used in versioned canonical references to the library. _General CQL best practice (item 2):_ A consistent versioning scheme for libraries is applicable to all CQL usage. This is a candidate for inclusion in the CQL specification (see [Conventions](conventions.html)).
{:.new-content}

  1. The library declaration in the CQL source **NEED NOT** specify a version, since version can be provided as part of the translation and publishing process.
  2. The library version **SHOULD** follow the convention:
       `<major>.<minor>.<patch>`
  3. For artifacts in draft status, a version is not required, the versioning scheme **NEED NOT** apply, and there is no expectation that artifact contents are stable.
  4. When an artifact moves to active status, a version is required in either the CQL source, the translated ELM (if included), or the containing FHIR Library resources.

There are three main types of changes that can be made to a library:

  1. A library can be changed in a way that would alter the public use of its components.
  2. A library can be changed by adding new components or functionality but without changing the way that existing components are used.
  3. A library can be changed in a way that does not change existing components or add new components, but only corrects or improves the originally intended functionality.

By exposing version numbers that identify all three types of changes, libraries can be versioned in a way that makes
clear when a change will impact usage, versus when a change can potentially be safely incorporated as an update. The
first type of change will be referred to as a "major" change, and will require incrementing the "major version
number". The second type of change will be referred to as a "minor" change, and will only require incrementing the
"minor version number". And finally, the third type of change will be referred to as a "patch", and will only require
incrementing the "patch version number". Version numbers for CQL libraries can then be represented as:

```
<major>.<minor>.<patch>
```

For example:

```cql
library EXM146 version '1.0.0'
```

This would indicate the first major version of the EXM146 library. A minor change could be released by incrementing the
minor version:

```cql
library EXM146 version '1.1.0'
```

And a major change could be released by incrementing the major version, and resetting the minor and patch versions:

```cql
library EXM146 version '2.0.0'
```

Snippet 2-1: Library line from EXM146.cql, the second major version.

Minor changes are expected to retain backwards-compatibility, but may introduce new features and functionality, while patch changes
are expected to retain forward and backwards-compatibility, and may only be used to fix issues.

Note that when CQL libraries are included as part of larger groupings of artifacts (such as quality measures or computable guidelines), the version of the library is specified along with all the other artifacts in the larger group. For more guidance on versioning these artifacts as a group, refer to the [Versioning](https://hl7.org/fhir/uv/crmi/artifact-lifecycle.html#artifact-versioning) topic in the Canonical Resource Management Infrastructure (CRMI) implementation guide.

#### Nested Libraries
{: #nested-libraries}

CQL allows libraries to re-use logic already defined in other libraries. This is accomplished by utilizing the
include declaration as in Snippet 2-2.

```cql
include Common version '2.0.0' called Common
```

Snippet 2-2: Nested library within EXM146.cql

The set of all CQL libraries used as part of a knowledge artifact must adhere to Conformance Requirement 2.3.

**Conformance Requirement 2.3 (Nested Libraries):** [<img src="conformance.png" width="20" class="self-link" height="20"/>](#conformance-requirement-2-3)
{: #conformance-requirement-2-3}

_FHIR-specific best practice and requirement (item 1):_ FHIR resources reference CQL expressions by name, qualified by the name of the library, or the alias declared with the `cqf-libraryAlias` extension. _General CQL best practice (items 2 and 3):_ The consistent use of `called` aliases for included libraries is applicable to all CQL usage. This is a candidate for inclusion in the CQL specification (see [Conventions](conventions.html)).
{:.new-content}

1. CQL libraries **SHOULD** be structured such that all CQL expressions referenced from a single FHIR resource are
contained within a single library.
    * If an artifact makes use of multiple libraries, expression references in that artifact **SHALL** be qualified with the `name` of the library (i.e. `library-name.expression-identifier`), or with the `alias` of the library as specified using the `cqf-libraryAlias` extension.
2. {:.modified-content} CQL libraries **SHOULD** use a `called` clause for all included libraries
3. The `called`-alias for an included library **SHOULD** be consistent for usages across libraries

The recommendation that CQL libraries be structured such that all references to expressions from a FHIR artifact are to a single Library is a simplification to ensure that expression references from FHIR artifacts do not require qualified expressions (as they would if multiple libraries were referenced). However, there are valid use cases for allowing multiple libraries to be referenced, such as modular questionnaires, and dependent library references. When an artifact uses multiple libraries, all expressions within the artifact SHALL be qualified.

If an include declaration does not have a `called` clause, the unqualified name of the included library is used as its local identifier, and declarations in the included library are referenced throughout the including library using that name. For example, given the following include declaration, declarations in FHIRCommon are referenced as `FHIRCommon."Example"` (see [Libraries](https://cql.hl7.org/03-developersguide.html#libraries) in the CQL specification):
{:.new-content}

```cql
include hl7.fhir.uv.cql.FHIRCommon version '3.0.0'
```
{:.new-content}

Using a `called` clause makes the local identifier explicit, and allows a shorter or more meaningful identifier to be used, which is why it is recommended.
{:.new-content}

#### Library Namespaces
{: #library-namespaces}

CQL allows libraries to define a namespace that can be used to organize libraries across different groups of users.
Within a namespace, library names are required to be unique. Across namespaces, the same library name may be reused.
For example, OrganizationA and OrganizationB can both define a library named `Common`, so long as they use different
namespaces. For example, consider the following library declaration:

```cql
library CMS.Common version '2.0.0'
```

This example declares a library named Common in the CMS namespace. Per the [CQL specification](https://cql.hl7.org/04-logicalspecification.html#versionedidentifier), the namespace for a
library is included in the ELM in the `Library.identifier` element, along with a Uniform Resource Identifier (URI) that provides a globally unique, stable identifier for the namespace.
For example, the URI for the CMS namespace might be `https://ecqi.healthit.gov/ecqm/measures`.

Note that this is a URI that may or may not correspond to a reachable web address (a Uniform Resource Locator (URL)). The important aspect is not
the addressability, but the uniqueness, ensuring that library name collisions cannot occur.

**Conformance Requirement 2.4 (Library Namespaces):** [<img src="conformance.png" width="20" class="self-link" height="20"/>](#conformance-requirement-2-4)
{: #conformance-requirement-2-4}

_General CQL best practice (item 1):_ The use of namespaces is applicable to all CQL libraries. This is a candidate for inclusion in the CQL specification (see [Conventions](conventions.html)). _FHIR-specific requirement (items 2 and 3):_ The CQL namespace corresponds to the canonical base of the implementation guide, and to the root of the `url` of the Library resource that contains the library.
{:.new-content}

1. CQL libraries **SHOULD** use namespaces.
2. When a namespace is not declared, the library **SHALL** be considered to be part of a namespace as determined by the authoring environment. In FHIR-based artifacts this is typically the namespace implied by the implementation guide. See [Library Name and URL](conformance.html#conformance-requirement-4-2).
3. The root of the CQL namespace **SHALL** match the root of the url of the Library resource housing the CQL library.

In addition, because the namespace of a library functions as part of the globally unique identifier for the library, changing the namespace of the library results in a different artifact.

### Data Model
{: #data-model}

CQL can be used with any data model(s). To be used with FHIR, CQL requires model information. To facilitate use with any FHIR content, this implementation guide publishes a general-purpose [FHIR ModelInfo](fhir-modelinfo.html), together with the [FHIRHelpers](Library-FHIRHelpers.html) library. However, CQL may also be used with implementation-guide specific model information (i.e. structures based on the profile definitions in an IG).

**Conformance Requirement 2.5 (CQL Using FHIR-based Data Models):** [<img src="conformance.png" width="20" class="self-link" height="20"/>](#conformance-requirement-2-5)
{: #conformance-requirement-2-5}

_FHIR-specific requirement (item 2):_ The version of a FHIR-based model determines the version of FHIR, and the ModelInfo, that the library is written against, and therefore the data the library expects and the packages it depends on. _FHIR-specific best practice (item 1):_ Item 1 is a recommendation rather than a requirement because knowledge artifacts may also use libraries that do not declare a data model (using only CQL System types), to which the FHIR-specific requirements of this implementation guide do not apply.
{:.new-content}

1. All libraries and CQL expressions used directly or indirectly within a knowledge artifact **SHOULD** use FHIR-based data models.
2. Data Model declarations **SHALL** include a version declaration.

For example:

```cql
using FHIR version '4.0.1'
```

Snippet 2-3: Data Model line from [Example.cql](Library-Example.html#cql-content)

#### Context Declarations
{: #context-declarations}

CQL supports a `context` declaration that allows expressions to be evaluated with respect to a particular context, as defined by the data model being used. For FHIR-based models, the most common context is the `Patient` context, which is roughly analogous to the `Patient` compartment, but the FHIR ModelInfo defines a context for each `CompartmentDefinition` in the base specification.

**Conformance Requirement 2.5.1 (Context Declarations):** [<img src="conformance.png" width="20" class="self-link" height="20"/>](#conformance-requirement-2-5-1)
{: #conformance-requirement-2-5-1}

_FHIR-specific requirement:_ A single context allows the subject of an evaluation (such as the `subject` parameter of the [Library/$evaluate](OperationDefinition-cql-library-evaluate.html) operation) to be determined unambiguously, so that the library can be packaged and evaluated consistently. Items 3 and 4 describe how CQL determines the context, and are included for reference.
{:.new-content}

1. Libraries that use FHIR-based models **SHALL** specify at most one context declaration
2. If present, the context declaration **SHALL** be the first statement declaration in the library (i.e. the first declaration after the library declaration and any usings, includes, code systems, value sets, codes, concepts, and parameters).
3. If not specified, the context is determined by
    * The default context, as specified by the first using declaration that defines a default context
    * The `Unfiltered` context, indicating that expressions in the library are not expressed from the perspective of a particular context
4. When multiple models are in use, the context declaration resolves to the first matching context reference in the order of the using declarations.

For more information, see the [Retrieve Context](https://cql.hl7.org/02-authorsguide.html#retrieve-context) discussion in the CQL specification, as well as [Conformance Requirement 4.1 (Library Resources)](conformance.html#conformance-requirement-4-1).

### Code Systems
{: #code-systems}

Conformance Requirement 2.6 describes how to specify a code system within a CQL library.

**Conformance Requirement 2.6 (Code System Specification):** [<img src="conformance.png" width="20" class="self-link" height="20"/>](#conformance-requirement-2-6)
{: #conformance-requirement-2-6}

_FHIR-specific requirement:_ Code systems are identified in FHIR by canonical URL, so that references to them can be resolved consistently, for example by FHIR terminology services.
{:.new-content}

1. Within CQL, the identifier of any code system reference **SHALL** be specified using a URI for the code system.
2. The URI **SHALL** be the canonical URL for the code system.
3. The Code System declaration **MAY** include a version, consistent with the URI specification for FHIR and the code system.

For example, the following CQL `codesystem` declaration establishes `"SNOMED CT:20250301"` as the local identifier for the code system with url `http://snomed.info/sct` and version `http://snomed.info/sct/731000124108/version/20250301`:

```cql
codesystem "SNOMED CT:20250301": 'http://snomed.info/sct'
  version 'http://snomed.info/sct/731000124108/version/20250301'
```

Snippet 2-4: codesystem definition line from [Example.cql](Library-Example.html#cql-content).

The canonical URL for a code system is a globally unique, stable, version-independent identifier for the code system.
The [HL7 Terminology (THO) site](https://terminology.hl7.org) defines canonical URLs for most common code systems.

The local identifier for the code system ("SNOMED CT:20250301" in this case) should include the friendly name of the code system
and optionally, an indication of the version, separated with a colon.

Version information for code systems is not required to be included in knowledge artifacts; terminology versioning information may be
specified externally. However, if versioning information is included, it must be done in accordance with the terminology
usage specified by FHIR.

If no version is specified, then the default behavior for a FHIR terminology server is to use the most recent code
system version available on the server.

#### Representation in Narrative
{: #codesystem-representation-in-narrative}

When code systems are used within knowledge artifacts, if the artifact includes narrative (Human-readable, such as the narrative in the `text` element of a resource), it **SHALL** include a representation of at least the following information for each code system:

* The local identifier for the code system.
* The external identifier for the code system.
* The version of the code system, if specified.

For example, the code system declaration from Snippet 2-4 `"SNOMED CT:20250301"` could be represented in the narrative HTML of the library resource as:

```html
"SNOMED CT:20250301": "SNOMED CT" (http://snomed.info/sct, version http://snomed.info/sct/731000124108/version/20250301)
```

### Value Sets
{: #value-sets}

Conformance Requirement 2.7 describes how to specify a value set within a CQL library.

**Conformance Requirement 2.7 (Value Set Specification):** [<img src="conformance.png" width="20" class="self-link" height="20"/>](#conformance-requirement-2-7)
{: #conformance-requirement-2-7}

_FHIR-specific requirement:_ Value sets are identified in FHIR by canonical URL, so that references to them can be resolved consistently, for example by FHIR terminology services.
{:.new-content}

1. Within CQL, the identifier of any value set reference **SHALL** be specified using a URI for the value set.
2. The URI **SHALL** be the canonical URL for the value set
3. {:.modified-content} The value set declaration **MAY** include a version, using the `version` clause of the declaration, rather than the URI (see [Conformance Requirement 2.8](#conformance-requirement-2-8))

For example, the following `valueset` declaration establishes the local identifier `"Absent or Unknown Allergies - IPS"` for the value set with url `http://hl7.org/fhir/uv/ips/ValueSet/absent-or-unknown-allergies-uv-ips`:

```cql
valueset "Absent or Unknown Allergies - IPS": 'http://hl7.org/fhir/uv/ips/ValueSet/absent-or-unknown-allergies-uv-ips'
```

Snippet 2-5: Value set declaration for a value set defined in the International Patient Summary.

The canonical URL for a value set is typically defined by the value set author, though it may be provided by the
publisher as well. For example, value sets defined in the International Patient Summary have a base URL of `http://hl7.org/fhir/uv/ips/`.
This base is then used to construct the canonical URL for the value set (in the same way as any FHIR URL) using the resource type
(`ValueSet` in this case) and a unique identifier for the value set within that url (typically the same as the value set id in
the implementation guide). Note that the _canonical URL_ is a globally unique, stable, version-independent identifier for the
value set. See [Canonical URLs](https://hl7.org/fhir/R4/references.html#canonical) in the base FHIR specification for more information.

The local identifier for the value set within CQL **SHOULD** be the same as the `title` of the value set. However, because the title of the value set is not
necessarily unique, it is possible to reference multiple value sets with the same title, but different identifiers.
When this happens in a CQL library, the local identifier **SHOULD** be the title of the value set with a qualifying suffix to
preserve the value set title as a human-readable reference, but still allow unique reference within the CQL library.

For example:

```cql
valueset "Acute Pharyngitis (1)": 'http://example.org/fhir/ValueSet/acute-pharyngitis-snomed'
valueset "Acute Pharyngitis (2)": 'http://example.org/fhir/ValueSet/acute-pharyngitis-icd'
```

Note carefully that although this URL may be resolvable for some terminology implementations, this is not necessarily the
case. This use of a canonical URL can be resolved as a search by the `url` element:

```
GET fhir/ValueSet?url=http://example.org/fhir/ValueSet/acute-pharyngitis-snomed
```

> A note about usage of the term value set in this documentation: "Value set", with two words, regardless of case, is the human-readable spelling. "ValueSet", with one word and in PascalCase, is the FHIR Type. "valueset", with one word and all lower case, is the proper spelling for use within CQL statements and expressions.

#### Value Set Version
{: #value-set-version}

Version information for value sets is not required to be included in knowledge artifacts; terminology versioning information may be
specified externally. However, if versioning information is included, it must be done in accordance with the terminology
usage specified by FHIR.

Conformance Requirement 2.8 describes how to specify a value set, including the definition version to be used.

**Conformance Requirement 2.8 (Value Set Specification Including Version):** [<img src="conformance.png" width="20" class="self-link" height="20"/>](#conformance-requirement-2-8)
{: #conformance-requirement-2-8}

_FHIR-specific requirement:_ The version of a value set declaration corresponds to the `version` of the FHIR ValueSet, and is used in a versioned canonical reference to the value set.
{:.new-content}

1. When specifying the definition version of a value set to be used in a CQL library, use the `version` clause of the value set declaration

For example:

```cql
valueset "Encounter Inpatient SNOMEDCT Value Set":
   'http://example.org/fhir/ValueSet/encounter-inpatient' version '20160929'
```

Snippet 2-6: valueset definition from [Example.cql](Library-Example.html#cql-content).

This is a _version specific value set reference_, and can be resolved as a search by the `url` and `version` elements:

```
GET fhir/ValueSet?url=http://example.org/fhir/ValueSet/encounter-inpatient&version=20160929
```

#### Value Set Expansion

It is important to maintain the distinction between the _definition_ of a value set and the _expansion_ of a value set. The searches
described in previous sections all retrieve the definition of a value set. For the purposes of local evaluation, implementations may
wish to retrieve the _expansion_ of a value set, or the set of all codes that are defined to be in the value set by the _definition_.

Because the definition of a value set can, and often does, include codes from a code system based on properties of that code system, the
expansion of a value set is sensitive to the versions of the code systems used in the definition. This means that in general, the expansion
of a value set is version-specific, and care must be taken to ensure that version considerations are taken into account when using the
results of an expansion.

**Conformance Requirement 2.9 (Value Set Expansion):** [<img src="conformance.png" width="20" class="self-link" height="20"/>](#conformance-requirement-2-9)
{: #conformance-requirement-2-9}

_General CQL best practice:_ Using the membership operation allows evaluation environments to use terminology services, rather than requiring value sets to be expanded in the logic. This is a candidate for inclusion in the CQL specification (see [Conventions](conventions.html)).
{:.new-content}

1. Value set membership testing **SHOULD** use the terminology membership operation in CQL (`in(ValueSet)`), as opposed to requiring computation on the lists of codes in a value set.  See the [Terminology Operators](https://cql.hl7.org/02-authorsguide.html#terminology-operators) section of the CQL specification for more information.

For example, rather than combining multiple value sets using a `union`, separate membership tests in each value set **SHOULD** be used. For more information, see the [Value Set Expansion](https://hl7.org/fhir/R4/valueset.html#expansion) topic in the base FHIR specification.

#### Representation in Narrative
{: #valueset-representation-in-narrative}

When value sets are used within knowledge artifacts, if the artifact includes narrative (Human-readable), it **SHALL** include a representation of at least the following information for each value set:

* The local identifier for the value set.
* The external identifier for the value set.
* The version of the value set, if specified.

For example, the value set declaration from Snippet 2-6 `"Encounter Inpatient SNOMEDCT Value Set"` could be represented in the narrative HTML for a library resource as:

```html
"Encounter Inpatient SNOMEDCT Value Set" (http://example.org/fhir/ValueSet/encounter-inpatient, version 20160929)
```

#### String-based Membership Testing
{: #string-based-membership-testing}

Although CQL allows the use of strings as input to membership testing in value sets, this capability should not be used with FHIR-based models as it can lead to incorrect matching if the code system is not considered.

**Conformance Requirement 2.10 (String-based Membership Testing):** [<img src="conformance.png" width="20" class="self-link" height="20"/>](#conformance-requirement-2-10)
{: #conformance-requirement-2-10}

_FHIR-specific best practice:_ String-valued FHIR elements, such as elements of type `code`, carry codes without a code system, so membership tests against them cannot be represented in the data requirements of the artifact, or resolved by FHIR terminology services.
{:.new-content}

1. String-based membership testing **SHOULD NOT** be used in CQL libraries.

For example, given a value set named `"Administrative Gender"`, the following CQL expression is not recommended:

```cql
'female' in "Administrative Gender"
```

This is because there is no code system associated with the string `'female'` so the comparison to codes in the value set is only partial. There are use cases for this, such as when comparing a string-valued element in FHIR, for example:

```cql
First(Patient.address).state in "New England States"
```

In this case, because the `state` element is string-valued, there is no straightforward way to associate a system, and the string-based membership testing is simpler than requiring the construction of a `Code` value. However, care should be taken with this usage to ensure the string values do not match codes from an unexpected system. Furthermore, if the element being tested is terminology-valued, terminology membership testing **SHOULD** be used.

### Codes
{: #codes}

When direct-reference codes are represented within CQL, the logical identifier **SHALL NOT** be a URI. Instead,
the logical identifier **SHOULD** be the description of the code from the code system.

**Conformance Requirement 2.11 (Direct Referenced Codes):** [<img src="conformance.png" width="20" class="self-link" height="20"/>](#conformance-requirement-2-11)
{: #conformance-requirement-2-11}

_General CQL requirement (item 1) and best practice (item 2):_ Using the description of the code as the identifier, rather than a URI, keeps direct-reference code declarations readable and consistent with the terminology. This is a candidate for inclusion in the CQL specification (see [Conventions](conventions.html)).
{:.new-content}

1. When direct-reference codes are represented within CQL, the logical identifier:
    1. **SHALL NOT** be a URI.
    2. **SHOULD** be the description of the code from the code system (see below).

```cql
code "Venous foot pump, device (physical object)": '442023007' from "SNOMED CT"
```

Snippet 2-7: code definition from [Example.cql](Library-Example.html#cql-content).

Note that for direct-reference code usage, the local identifier (in Snippet 2-7 the local identifier is "Venous foot pump,
device (physical object)") **SHOULD** be the same as the description of the code within the terminology in order to avoid
conflicting with any usage or license agreements with the referenced terminologies, but can be different to allow for
potential naming conflicts, as well as simplification of longer names when appropriate.

However, where the licensing and distribution terms of the terminology publisher do not permit the descriptions of codes to be reproduced in openly distributed artifacts (for example, CPT), the local identifier, and the `display` of the code declaration, if specified, should be a locally authored label, rather than the description from the terminology.
{:.new-content}

CQL supports both version-specific and version-independent specification of and comparison to direct-reference codes. The best practice is for artifact authors to use version-independent direct-reference codes and comparisons unless there is a specific reason not to (such as the code is retired in the current version). Even in the case that version-specific direct-reference codes are required, best practice is still to use the equivalent (~) operator in CQL for the comparison (again, unless there is a specific reason to do version-specific comparison).

#### Representation in Narrative
{: #code-representation-in-narrative}

When direct-reference codes are used within knowledge artifacts, if the artifact includes narrative (Human-readable), it **SHALL** include a representation of at least the following information for each direct-reference code:

* The local identifier for the code within the code system.
* The external identifier for the code system.
* The version of the code system, if specified.
* {:.modified-content} The display value from the code system, subject to the licensing and distribution terms of the terminology publisher (see below).

The requirement to include the display value from the code system is subject to the licensing and distribution terms of the authoritative publisher of the terminology. Some terminologies (for example, CPT) require a license, and their terms may not permit the descriptions of codes to be reproduced in artifacts that are distributed openly. When the terms of the terminology publisher do not permit the display to be distributed with the artifact, the narrative **MAY** instead include:
{:.new-content}

* {:.new-content} A locally authored short label for the code (or a licensed display, where the terms of the terminology publisher permit), and
* {:.new-content} An indication that the authoritative display must be resolved using an appropriately licensed terminology service.

In this case, the artifact is not required to reproduce the protected descriptions of codes. Note that the code, the code system canonical URL, and the version of the code system, if specified, are still required.
{:.new-content}

For example, the `"Venous foot pump, device (physical object)"` code declaration could be represented in the narrative HTML for a library resource as:

```html
code "Venous foot pump, device (physical object)": '442023007' from "SNOMED CT" (http://snomed.info/sct) display 'Venous foot pump, device (physical object)'
```
{:.modified-content}

For a code from a terminology whose terms do not permit the display to be distributed, such as a code from CPT declared with a locally authored label, the narrative could instead be represented as:
{:.new-content}

```html
code "Established Patient Office Visit": '99213' from "CPT" (http://www.ama-assn.org/go/cpt) display 'Established Patient Office Visit (local label; the authoritative display is available from a licensed CPT terminology service)'
```
{:.new-content}

### UCUM Best Practices
{: #ucum-best-practices}

Although the Unified Code for Units of Measure (UCUM) is a code system, it requires specific handling for two reasons. First, it is a grammar-based code system with an effectively infinite number of codes, so membership tests must be performed computationally, rather than just by checking for existence of a code in a list; and second, because UCUM codes are so commonly used as part of quantity values, healthcare contexts typically provide direct mechanisms for using UCUM codes.

For these reasons, within quality artifacts in general, and quality measures specifically, UCUM codes **SHOULD** make use of the direct mechanisms wherever possible. In CQL logic, this means using UCUM units directly, either as the unit of a `Quantity` literal (e.g. `25 'kg/m2'`) or as a string when testing the unit of a quantity value, rather than declaring UCUM codes as direct-reference codes as is recommended when using codes from other code systems. For example, when accessing a Body Mass Index (BMI) observation in CQL:

```cql
define "BMI In Measurement Period":
  [Observation: "BMI"] BMIObservation
    where BMIObservation.status in {'final', 'amended', 'corrected'}
      and BMIObservation.effective during "Measurement Period"
      and BMIObservation.value is not null
      and BMIObservation.value.code = 'kg/m2'
```

Notice the use of the UCUM code directly, as opposed to declaring a CQL code for the unit:

```cql
// Anti-pattern illustrating inappropriate use of code system and code declarations for UCUM
codesystem UCUM: 'http://unitsofmeasure.org'
code "kg/m2": 'kg/m2' from UCUM

define "BMI In Measurement Period":
  [Observation: "BMI"] BMIObservation
    where BMIObservation.status in {'final', 'amended', 'corrected'}
      and BMIObservation.effective during "Measurement Period"
      and BMIObservation.value is not null
      and BMIObservation.value.code = "kg/m2"
// Anti-pattern illustrating inappropriate use of code system and code declarations for UCUM
```

### Concepts
{: #concepts}

In addition to codes, CQL supports a concept construct, which is defined as a set of codes that are all _about_ the same concept, (e.g. the same concept represented in different code systems, or the same concept from the same code system represented at different levels of detail), but CQL itself will make no attempt to ensure that is the case. Concepts should never be used as a surrogate for proper value set definition. In other words, the Concept declaration should not be used to define sets of codes for membership testing.

**Conformance Requirement 2.12 (Concepts):** [<img src="conformance.png" width="20" class="self-link" height="20"/>](#conformance-requirement-2-12)
{: #conformance-requirement-2-12}

_General CQL requirement:_ Value sets, rather than concepts, are the appropriate construct for grouping codes with different meanings. This is a candidate for inclusion in the CQL specification (see [Conventions](conventions.html)).
{:.new-content}

1. The CQL concept construct **MAY** be used.
2. The CQL concept construct **SHALL NOT** be used as a surrogate for value set definition.

The following example illustrates appropriate usage of the Concept construct to establish a "Tiredness" concept that has both a context-specific and a standardized representation:

```cql
codesystem "Antenatal Care Concepts": 'http://example.org/fhir/CodeSystem/anc-codes-example'
codesystem "ICD-11": 'http://id.who.int/icd/release/11/mms'

code "Tiredness Code": 'ANC.B5.DE40' from "Antenatal Care Concepts" display 'Tiredness'
code "MB22.7": 'MB22.7' from "ICD-11" display 'Tiredness'

concept "Tiredness": { "Tiredness Code", "MB22.7" } display 'Tiredness'
```

As an example of an anti-pattern for Concept usage, consider the following:

```cql
// Anti-pattern illustrating inappropriate use of the Concept construct
codesystem "Condition Clinical Status Codes": 'http://terminology.hl7.org/CodeSystem/condition-clinical'
code "Active": 'active' from "Condition Clinical Status Codes" display 'Active'
code "Recurrence": 'recurrence' from "Condition Clinical Status Codes" display 'Recurrence'
code "Relapse": 'relapse' from "Condition Clinical Status Codes" display 'Relapse'
concept "Active Condition Statuses": { "Active", "Recurrence", "Relapse" } display 'Active Condition Statuses'
// Anti-pattern illustrating inappropriate use of the Concept construct
```

This usage of concept includes multiple concepts with different meanings from the same code system. Instead, a value set **SHOULD** be used for this purpose as it provides more flexibility and maintainability for this use case.

### Library-level Identifiers
{: #library-level-identifiers}

A "library-level identifier" is the identifier used to name any expression, function, parameter, code system, 
value set, concept, or code defined in the CQL library. The library name specified in the library declaration, 
the data model names, and any referenced external library names are not considered "library-level identifiers" 
for the purposes of this conformance requirement. 

It is critical that library-level identifiers have descriptive and meaningful names, avoid the use of abbreviations,
and as much as possible, clearly and concisely communicate the intent of the declaration. These best-practices help 
ensure that:
* Common logic can be effectively shared, reducing the overall development effort
* Logic can be quickly and easily understood, facilitating accurate communication of intent and reducing maintenance and review effort

As an example of a library that makes use of these best-practices, consider the [USCoreElements](https://hl7.org/fhir/us/cql/Library-USCoreElements.html) library.

See the [Conventions](conventions.html) topic for additional formatting and naming best practices, including the [Formatting Conventions](https://cql.hl7.org/14-g-formattingconventions.html) published in the CQL specification.
{:.new-content}

Conformance Requirement 2.13 captures these best-practices for Library-level identifiers in a CQL library. Note that this conformance requirement is characterized as a best-practice (i.e. a **SHOULD**) only because it is not possible to computably enforce it as a **SHALL**.

**Conformance Requirement 2.13 (Library-level Identifiers):** [<img src="conformance.png" width="20" class="self-link" height="20"/>](#conformance-requirement-2-13)
{: #conformance-requirement-2-13}

_General CQL best practice:_ These naming best practices help ensure that logic can be shared and understood. These are candidates for inclusion in the CQL specification (see [Conventions](conventions.html)).
{:.new-content}

1. Library-level identifiers in CQL:
    1. **SHOULD** Have descriptive, meaningful names
    2. **SHOULD** Avoid abbreviations
    3. {:.modified-content} **SHOULD** Use quoted identifiers for identifiers that are not valid unquoted identifiers (i.e. identifiers that contain spaces or characters other than letters, digits, and underscores, that begin with a digit, or that are CQL keywords)
        1. {:.new-content} **MAY** Use quoted or unquoted identifiers for identifiers that are valid unquoted identifiers (i.e. identifiers that contain only letters, digits, and underscores, and that do not begin with a digit or match a CQL keyword)
    4. **SHOULD** Use Initial Case (function names use Initial Case without spaces, i.e. PascalCase, and fluent function names are an exception, using camelCase; see [Function Names](#function-names))
    5. **MAY** Include spaces
    6. To enable the use of identifiers as codes in code systems:
        1. **SHOULD** have no leading or trailing whitespace
        2. **SHOULD** have no whitespace other than single spaces

> NOTE: **Initial Case** is defined as the first letter of every word is capitalized (e.g. "Blood Pressure Observations Within 30 Days") (as opposed to Title Case, which traditionally does not capitalize conjunctions and prepositions, e.g. "Blood Pressure Observations within 30 Days")

> NOTE: Quoting does not change an identifier: `"Numerator"` and `Numerator` are the same identifier, and either form can be used to reference the declaration. Note also that library-level identifiers of expressions and parameters become the names of parameters in input parameters and evaluation results when the library is used in a FHIR operation such as [Library/$evaluate](OperationDefinition-cql-library-evaluate.html) (e.g. the result of the expression in the example below is returned as a parameter named `Blood Pressure Observations Within 30 Days`), so these best practices for library-level identifiers also determine how the inputs and results of the library appear in those operations.
{:.new-content}

For example:

```cql
define "Blood Pressure Observations Within 30 Days":
  [Observation: "Blood Pressure"] O
    where O.status = 'final'
      and (
        (O.effective as dateTime).value 30 days or less before Today()
          or (O.effective as Period) starts 30 days or less before Today()
      )
```
{:.modified-content}

Snippet 2-8: Expression definition from [Example.cql](Library-Example.html#cql-content).
{:.modified-content}

`"Blood Pressure Observations Within 30 Days"` is the library-level identifier in this example.
{:.modified-content}

#### Function Names
{: #function-names .new-content}

Function names are library-level identifiers, but because a function is invoked by name with an argument list, the convention for function names is that they are PascalCased, i.e. Initial Case with no spaces, so that they are valid unquoted identifiers and can be invoked without quotes (e.g. `ToInterval(period)`, rather than `"To Interval"(period)`). Function names, like other library-level identifiers, are descriptive, and the names of functions that are not fluent generally begin with a verb to distinguish them from expression definitions (see [Naming Best Practices](conventions.html#naming-best-practices)). For example:
{:.new-content}

```cql
define function CountHospitalDaysDuringMeasurementPeriod(encounter Encounter):
  (encounter.hospitalization("Hospital Encounters")) Hospitalization
    let duringPeriod: Hospitalization intersect "Measurement Period"
    return Hospitalization.hospitalDayNumber(end of duringPeriod)
      - Hospitalization.hospitalDayNumber(start of duringPeriod) + 1
```
{:.new-content}

This function is invoked as `CountHospitalDaysDuringMeasurementPeriod(Encounter)` (see [Hospital Days](patterns-encounter.html#hospital-days) for more information on this example). The names of fluent functions follow a different convention, described in the next section.
{:.new-content}

#### Fluent Functions
{: #fluent-functions}

Because fluent functions are invoked using _dot-invocation_, they follow the naming convention for elements, rather than library-level identifiers: the names of fluent functions are camelCased (e.g. `toInterval`, `interpreterRequired`). For example:

```cql
define fluent function interpreterRequired(patient Patient):
  (singleton from (
    patient.extension E where E.url = 'http://hl7.org/fhir/StructureDefinition/patient-interpreterRequired'
  )).value as FHIR.boolean
```

This function is invoked as `Patient.interpreterRequired()` (see [Extensions](patterns.html#extensions) for more information on this example).

### Data Type Names
{: #data-type-names}

A "data type" in CQL refers to any named type used within CQL expressions. They may be primitive types, such as the
system-defined "Integer" and "DateTime", or they may be model-defined types such as "Encounter" or "Medication". For
FHIR-based knowledge artifacts using model information based on implementation guides (such as the QI-Core profiles),
these will be the author-friendly identifiers for the profile.

**Conformance Requirement 2.14 (Data Type Names):** [<img src="conformance.png" width="20" class="self-link" height="20"/>](#conformance-requirement-2-14)
{: #conformance-requirement-2-14}

_FHIR-specific requirement (item 1):_ Data type names are defined by the FHIR-based model, either the [FHIR ModelInfo](fhir-modelinfo.html), or ModelInfo derived from FHIR profiles, and CQL identifiers are case-sensitive. _General CQL requirement (item 2):_ Avoiding unnecessary quoting of data type names is applicable to all CQL usage. This is a candidate for inclusion in the CQL specification (see [Conventions](conventions.html)).
{:.new-content}

1. Data type names referenced in CQL:
    1. {:.modified-content} **SHALL** be referenced as named in the model, including case (FHIR type names use PascalCase, e.g. `Procedure` or `MedicationRequest`)
    2. **SHALL NOT** use quoted identifiers (unless required because the name of the type in the model contains spaces or is otherwise not a valid identifier without quoting)

For example:

```cql
define "Flexible Sigmoidoscopy Performed":
  [Procedure: "Flexible Sigmoidoscopy"] FlexibleSigmoidoscopy
    where FlexibleSigmoidoscopy.status = 'completed'
      and FlexibleSigmoidoscopy.performed.toInterval() ends 5 years or less on or before end of "Measurement Period"
```
{:.modified-content}

Snippet 2-9: Expression definition from [Example.cql](Library-Example.html#cql-content).

The `Procedure` is the name of the model data type (FHIR resource type) in this example.

### Element Names
{: #element-names}

**Conformance Requirement 2.15 (Element Names):** [<img src="conformance.png" width="20" class="self-link" height="20"/>](#conformance-requirement-2-15)
{: #conformance-requirement-2-15}

_General CQL requirement (item 1):_ Avoiding unnecessary quoting of element names is applicable to all CQL usage. This is a candidate for inclusion in the CQL specification (see [Conventions](conventions.html)). _FHIR-specific requirement (item 2):_ Element names are defined by the FHIR-based model, and CQL identifiers are case-sensitive.
{:.new-content}

1. Data model elements referenced in the CQL:
    1. **SHALL NOT** use quoted identifiers (unless required due to the element name in the model not being a valid identifier in CQL)
    2. {:.modified-content} **SHALL** be referenced as named in the model, including case (FHIR element names use camelCase, e.g. `authoredOn`)

Examples of elements conforming to Conformance Requirement 2.15 are given below. For a full list of valid elements, refer to an appropriate data model specification such as QI-Core.

Note: When FHIR and FHIR IGs are used as the data model, the term "element" is synonymous with "attribute". Some data models, such as QDM, use the term "attribute".

```cql
period
authoredOn
result
```

### Aliases and Argument Names
{: #aliases-and-argument-names}

Aliases are used in CQL to reference items within the scope of a query. When defining a function, argument names
are used to create scoped identifiers that refer to the function inputs. Both aliases and argument names conform to
Conformance Requirement 2.16.

**Conformance Requirement 2.16 (Aliases and Argument Names):** [<img src="conformance.png" width="20" class="self-link" height="20"/>](#conformance-requirement-2-16)
{: #conformance-requirement-2-16}

_General CQL requirement (item 1) and best practice (items 2 to 5):_ These naming best practices distinguish aliases and argument names from library-level identifiers, data type names, and element names. These are candidates for inclusion in the CQL specification (see [Conventions](conventions.html)).
{:.new-content}

1. Aliases and argument names referenced in the CQL:
    1. **SHALL NOT** Use quoted identifiers
    2. **SHOULD** Use PascalCase for alias names
    3. **SHOULD** Use camelCase for argument names
    4. **SHOULD** Use descriptive names (rather than abbreviations)
    5. **SHOULD NOT** be named the same as other identifiers in the scope of the artifact

For example:

```cql
define "Valid Encounters During Measurement Period":
    "Valid Encounters" QualifyingEncounter
        where QualifyingEncounter.period during "Measurement Period"

define fluent function stayTimeInMinutes(encounter Encounter):
    duration in minutes of encounter.period
```
{:.modified-content}

> NOTE: Identifiers in CQL are case-sensitive, so names that differ only in case are different identifiers. In the example above, the argument name `encounter` is a different identifier from the `Encounter` type introduced by the FHIR model, so its use does not result in name hiding, and is consistent with the best practice that aliases and argument names not be named the same as other identifiers in the scope of the artifact.
{:.new-content}


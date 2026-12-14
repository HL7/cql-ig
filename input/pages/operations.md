{:toc}

{: #operations}

### Index

<table class="grid">
  <tr><th>Operation</th><th>Description</th></tr>
{% lang-fragment table-operationdefinitions.xhtml %}
</table>

### Parameters
{: #parameters .new-content}

The following table summarizes the parameters of the operations defined in this implementation guide, and which operations take each parameter. Each cell gives the type and cardinality of the parameter for that operation, and a dash (&mdash;) indicates that the operation does not take the parameter. The OperationDefinitions listed above are the authoritative definitions of these parameters, and include the full documentation of each parameter.
{:.new-content}

|Parameter|Use|[$cql](OperationDefinition-cql-cql.html)|[Library/$evaluate](OperationDefinition-cql-library-evaluate.html)|[Group/$evaluate](OperationDefinition-cql-group-evaluate.html)|[$resolve-namespace](OperationDefinition-cql-resolve-namespace.html)|
|---|---|---|---|---|---|
|`url`|in|&mdash;|canonical 0..1|canonical 0..1|&mdash;|
|`library`|in|(parts) 0..* <sup>1</sup>|Library 0..1|&mdash;|&mdash;|
|`group`|in|&mdash;|&mdash;|Group 0..1|&mdash;|
|`name`|in|&mdash;|&mdash;|&mdash;|string 1..1|
|`subject`|in|string 0..1|string 0..1|string 0..1|&mdash;|
|`subjectGroup`|in|&mdash;|&mdash;|Group 0..1|&mdash;|
|`expression`|in|string 1..1|string 0..*|&mdash;|&mdash;|
|`includePrivate`|in|&mdash;|boolean 0..1|&mdash;|&mdash;|
|`parameters`|in|Parameters 0..1|Parameters 0..1|Parameters 0..1|&mdash;|
|`useServerData`|in|boolean 0..1|boolean 0..1|&mdash;|&mdash;|
|`data`|in|Bundle 0..1|Bundle 0..1|&mdash;|&mdash;|
|`prefetchData`|in|(parts) 0..* <sup>2</sup>|(parts) 0..* <sup>2</sup>|&mdash;|&mdash;|
|`dataEndpoint`|in|Endpoint 0..1|Endpoint 0..1|&mdash;|&mdash;|
|`contentEndpoint` (deprecated <sup>3</sup>)|in|Endpoint 0..1|Endpoint 0..1|&mdash;|&mdash;|
|`terminologyEndpoint` (deprecated <sup>3</sup>)|in|Endpoint 0..1|Endpoint 0..1|&mdash;|&mdash;|
|`artifactEndpointConfiguration`|in|(parts) 0..* <sup>4</sup>|(parts) 0..* <sup>4</sup>|(parts) 0..* <sup>4</sup>|&mdash;|
|`timestamp`|in|dateTime 0..1|dateTime 0..1|dateTime 0..1|&mdash;|
|`return`|out|Any 1..*|Parameters 1..1|Group 1..1|uri 1..1|
|`_messages`|out|OperationOutcome 0..1|&mdash; <sup>5</sup>|&mdash; <sup>6</sup>|&mdash;|
{: .grid .new-content}

Notes:
{:.new-content}

1. {:.new-content} The `library` parameter of $cql has the parts `url` (canonical, 1..1) and `name` (string, 0..1), and identifies a library to be included and made available to the expression by name. The `library` parameter of Library/$evaluate is a Library resource to be evaluated, provided as an input.
2. {:.new-content} The `prefetchData` parameter has the parts `key` (string, 0..1), `descriptor` (DataRequirement, 0..1), and `data` (Bundle, 0..1).
3. {:.new-content} The `contentEndpoint` and `terminologyEndpoint` parameters are deprecated; use the `artifactEndpointConfiguration` parameter instead.
4. {:.new-content} The `artifactEndpointConfiguration` parameter has the parts `artifactRoute` (uri, 0..1), `endpointUri` (uri, 0..1), and `endpoint` (Endpoint, 0..1), where `endpointUri` and `endpoint` are exclusive.
5. {:.new-content} Library/$evaluate does not define a `_messages` output parameter. Instead, messages are returned as a `_messages` parameter within the Parameters resource returned as the `return` output parameter (see [Errors and Messages](#errors-and-messages)).
6. {:.new-content} Group/$evaluate returns messages within the resulting Group, using the [cqf-messages]({{site.data.fhir.ver.ext}}/StructureDefinition-cqf-messages.html) extension (see [Conformance Requirement 7.3](cohort-definitions.html#conformance-requirement-7-3)).

Because the `return` parameter of Library/$evaluate and Group/$evaluate is a single resource, the response to these operations is the resource itself (a Parameters resource and a Group resource, respectively), following the usual FHIR conventions for [operation responses](https://hl7.org/fhir/R4/operations.html#response). The response to $cql, and to $resolve-namespace, is a Parameters resource containing the `return` parameter (and, for $cql, the `_messages` parameter, if present).
{:.new-content}

### Endpoint Security
{: #endpoint-security .new-content}

The [$cql](OperationDefinition-cql-cql.html), [Library/$evaluate](OperationDefinition-cql-library-evaluate.html), and [Group/$evaluate](OperationDefinition-cql-group-evaluate.html) operations allow the client to identify other endpoints that the server uses during evaluation. All three operations support the `endpoint` part of the `artifactEndpointConfiguration` parameter, and the $cql and Library/$evaluate operations also support the `dataEndpoint` parameter (as well as the deprecated `contentEndpoint` and `terminologyEndpoint` parameters). These endpoints may require the server to authenticate, or to be authorized, in order to access them.
{:.new-content}

These operations do not define a separate mechanism for passing credentials. Instead, any headers required to access an endpoint, such as an `Authorization` header carrying a bearer token, are provided using the [header]({{site.data.fhir.path}}endpoint-definitions.html#Endpoint.header) element of the [Endpoint]({{site.data.fhir.path}}endpoint.html) resource passed in the parameter, and the server includes those headers in the requests it makes to that endpoint. Each `header` is a single HTTP header, given as the header name and value separated by a colon (e.g. `Authorization: Bearer <token>`). Because the `endpointUri` part of `artifactEndpointConfiguration` provides only an address, clients that need to supply headers for an artifact endpoint use the `endpoint` part instead.
{:.new-content}

For example, the following `dataEndpoint` parameter identifies a FHIR server that requires a bearer token:
{:.new-content}

```json
{
  "name": "dataEndpoint",
  "resource": {
    "resourceType": "Endpoint",
    "status": "active",
    "connectionType": {
      "system": "http://terminology.hl7.org/CodeSystem/endpoint-connection-type",
      "code": "hl7-fhir-rest"
    },
    "payloadType": [{
      "coding": [{
        "system": "http://terminology.hl7.org/CodeSystem/endpoint-payload-type",
        "code": "any"
      }]
    }],
    "address": "https://fhir.example.org/r4",
    "header": [
      "Authorization: Bearer <token>"
    ]
  }
}
```
{:.new-content}

Because these headers carry credentials for another system, implementers should treat them as sensitive information, for example by making operation requests that include them over a secure connection, by not persisting or logging them, and by using credentials that are short-lived and limited to the access required for the evaluation.
{:.new-content}

### Errors and Messages
{: #errors-and-messages .new-content}

As described in [Where Errors and Messages Surface](architectural-guidance.html#where-errors-and-messages-surface), an error that stops evaluation means that the $cql or Library/$evaluate operation cannot return a result, so the operation fails, and the response is an OperationOutcome describing the error. For example, evaluating the expression `singleton from PE."Blood Glucose Observations"` using the $cql operation, with the same inputs as in the [Expression Referencing a Library](#expression-referencing-a-library) example below, results in a run-time error, because the list has four elements. The response is an OperationOutcome such as the [CQL Evaluation Error Example](OperationOutcome-cql-evaluation-error-example.html):
{:.new-content}

```json
{
  "resourceType": "OperationOutcome",
  "issue": [{
    "severity": "error",
    "code": "processing",
    "details": {
      "text": "Evaluation of the expression failed with a run-time error: the argument to singleton from has more than one element."
    },
    "diagnostics": "Expression: singleton from PE.\"Blood Glucose Observations\"; Library: http://hl7.org/fhir/uv/cql/Library/ParameterExample (included as PE); Subject: Patient/example"
  }]
}
```
{:.new-content}

The HTTP status code returned with the OperationOutcome of a failed operation (a 4xx or 5xx status) follows the usual FHIR conventions, and is not defined by this implementation guide.
{:.new-content}

Messages that do not stop evaluation are returned with the result as an OperationOutcome. For $cql, the OperationOutcome is returned in the `_messages` output parameter, alongside the `return` parameter:
{:.new-content}

```json
{
  "resourceType": "Parameters",
  "parameter": [{
    "name": "return",
    "valueInteger": 4
  }, {
    "name": "_messages",
    "resource": {
      "resourceType": "OperationOutcome",
      "issue": [{
        "severity": "warning",
        "code": "informational",
        "details": {
          "text": "..."
        }
      }]
    }
  }]
}
```
{:.new-content}

For Library/$evaluate, the response is the Parameters resource that contains the results of the evaluation, and the OperationOutcome is returned as a `_messages` parameter within that Parameters resource, alongside the parameters for each expression result:
{:.new-content}

```json
{
  "resourceType": "Parameters",
  "parameter": [{
    "name": "Blood Glucose Observations",
    "resource": {
      "resourceType": "Observation",
      ...
    }
  }, {
    "name": "_messages",
    "resource": {
      "resourceType": "OperationOutcome",
      "issue": [{
        "severity": "warning",
        "code": "informational",
        "details": {
          "text": "..."
        }
      }]
    }
  }]
}
```
{:.new-content}

Note that if the library defines an expression named `_messages`, the result of that expression is not overwritten, and the messages for the evaluation cannot be retrieved in that case. For Group/$evaluate, messages are returned in the resulting Group using the `cqf-messages` extension.
{:.new-content}

### Resolving Namespaces
{: #resolving-namespaces .new-content}

CQL libraries can be declared within a namespace (see [Library Namespaces](using-cql.html#library-namespaces)), and references to libraries in other namespaces use the namespace name (for example, `hl7.fhir.uv.cql`). In FHIR, libraries are identified by canonical URL, which is constructed from the namespace URI (for example, `http://hl7.org/fhir/uv/cql`) and the library name (see [Conformance Requirement 4.2](conformance.html#conformance-requirement-4-2)). The [$resolve-namespace](OperationDefinition-cql-resolve-namespace.html) operation allows a client to resolve a namespace name to the corresponding namespace URI, so that the canonical URL of a library can be determined. For libraries published in FHIR NPM packages, the namespace name is the package id, and the namespace URI is the canonical base of the package.
{:.new-content}

Two extensions defined in this implementation guide surface the namespace of a CQL library on the Library resource that contains it:
{:.new-content}

* {:.new-content} [CQL Namespace](StructureDefinition-cql-namespace.html) (`cql-namespace`, a `string`): the CQL namespace name of the library (e.g. `hl7.fhir.uv.cql`)
* {:.new-content} [CQL Namespace URI](StructureDefinition-cql-namespaceUri.html) (`cql-namespaceUri`, a `uri`): the CQL namespace URI of the library (e.g. `http://hl7.org/fhir/uv/cql`)

For example, the [FHIRCommon](Library-FHIRCommon.html) library published in this implementation guide includes:
{:.new-content}

```json
"extension": [{
  "url": "http://hl7.org/fhir/uv/cql/StructureDefinition/cql-namespace",
  "valueString": "hl7.fhir.uv.cql"
}, {
  "url": "http://hl7.org/fhir/uv/cql/StructureDefinition/cql-namespaceUri",
  "valueUri": "http://hl7.org/fhir/uv/cql"
}]
```
{:.new-content}

These extensions make the namespace of a library available without parsing the CQL content, and are one way that a repository could populate the mapping of namespace names to namespace URIs that the $resolve-namespace operation uses. A package feed is another way to populate this mapping, and a repository could provide other ways as well.
{:.new-content}

### Examples

#### $cql

##### Simple Expression

This example just evaluates the expression `2 + 2`:

```
POST [base]/$cql

{
  "resourceType": "Parameters",
  "parameter": [{
    "name": "expression",
    "valueString": "2 + 2"
  }]
}
```

The expected response for this operation is:

```
HTTP/1.1 200 OK

{
  "resourceType": "Parameters",
  "parameter": [{
    "name": "return",
    "valueInteger": 4
  }]
}
```

##### Expression With Parameters

This example evaluates the expression `2 + X` where `X` is a parameter passed in the `parameters` parameter with the value of 2:

```
POST [base]/$cql

{
  "resourceType": "Parameters",
  "parameter": [{
    "name": "expression",
    "valueString": "2 + X"
  }, {
    "name": "parameters",
    "resource": {
      "resourceType": "Parameters",
      "parameter": [{
        "name": "X",
        "valueInteger": 2
      }]
    }
  }]
}
```

The expected response for this operation is:

```
HTTP/1.1 200 OK

{
  "resourceType": "Parameters",
  "parameter": [{
    "name": "return",
    "valueInteger": 4
  }]
}
```

##### Expression Referencing a Library
{: #expression-referencing-a-library}

This example evaluates the expression `Count(PE."Blood Glucose Observations")`, where `"Blood Glucose Observations"` is defined in the `ParameterExample` library and made available to the expression through the `library` parameter:

```
POST [base]/$cql

{
  "resourceType": "Parameters",
  "parameter": [{
    "name": "expression",
    "valueString": "Count(PE.\"Blood Glucose Observations\")"
  }, {
    "name": "subject",
    "valueString": "Patient/example"
  }, {
    "name": "parameters",
    "resource": {
      "resourceType": "Parameters",
      "parameter": [{
        "name": "GlucoseThreshold",
        "valueQuantity": {
          "value": 8.0,
          "code": "mg/dL",
          "system": "http://unitsofmeasure.org"
        }
      }]
    }
  }, {
    "name": "library",
    "part": [{
      "name": "url",
      "valueCanonical": "http://hl7.org/fhir/uv/cql/Library/ParameterExample"
    }, {
      "name": "name",
      "valueString": "PE"
    }]
  }]
}
```

The expected response for this operation is (assuming a Patient with id `example` and 4 Blood Glucose Observations over 8.0 'mg/dL'):

```
HTTP/1.1 200 OK

{
  "resourceType": "Parameters",
  "parameter": [{
    "name": "return",
    "valueInteger": 4
  }]
}
```

NOTE: The parameter name may be qualified by the identifier used for the library to explicitly indicate that the parameter value should only be bound to the parameter in that library, for example:

```json
  }, {
    "name": "parameters",
    "resource": {
      "resourceType": "Parameters",
      "parameter": [{
        "name": "PE.GlucoseThreshold",
        "valueQuantity": {
          "value": 8.0,
          "code": "mg/dL",
          "system": "http://unitsofmeasure.org"
        }
      }]
    }
  }, {
```

The local identifier `PE` is specified by the `library.name` part.

#### Library/$evaluate

This example evaluates the `ParameterExample` library

```
POST [base]/Library/ParameterExample/$evaluate

{
  "resourceType": "Parameters",
  "parameter": [{
    "name": "subject",
    "valueString": "Patient/example"
  }, {
    "name": "parameters",
    "resource": {
      "resourceType": "Parameters",
      "parameter": [{
        "name": "GlucoseThreshold",
        "valueQuantity": {
          "value": 8.0,
          "code": "mg/dL",
          "system": "http://unitsofmeasure.org"
        }
      }]
    }
  }]
}
```

The expected response for this operation is (assuming a Patient with id `example` and 4 Blood Glucose Observations over 8.0 'mg/dL'):

```
HTTP/1.1 200 OK

{
  "resourceType": "Parameters",
  "parameter": [{
    "name": "Blood Glucose Observations",
    "resource": {
      "resourceType": "Observation",
      "id": "observation-1",
      ...
    }
  }, {
    "name": "Blood Glucose Observations",
    "resource": {
      "resourceType": "Observation",
      "id": "observation-2",
      ...
    }
  }, {
    "name": "Blood Glucose Observations",
    "resource": {
      "resourceType": "Observation",
      "id": "observation-3",
      ...
    }
  }, {
    "name": "Blood Glucose Observations",
    "resource": {
      "resourceType": "Observation",
      "id": "observation-4",
      ...
    }
  }]
}
```

NOTE: The parameter name may be qualified by the library name to explicitly indicate that the parameter value should only be bound to the parameter in that library, for example:

```json
  }, {
    "name": "parameters",
    "resource": {
      "resourceType": "Parameters",
      "parameter": [{
        "name": "ParameterExample.GlucoseThreshold",
        "valueQuantity": {
          "value": 8.0,
          "code": "mg/dL",
          "system": "http://unitsofmeasure.org"
        }
      }]
    }
  }, {
```

##### List, Tuple, and Null Results
{: #list-tuple-and-null-results .new-content}

This example evaluates selected expressions of the [TypeMappingExample](Library-TypeMappingExample.html) library, illustrating how list, tuple, and null results are represented in the result, following the [FHIR Type Mapping](conformance.html#fhir-type-mapping):
{:.new-content}

```cql
define CQLListExample: { 1, 2, 3, 4, 5 }
define CQLTupleExample: { X: 1, Y: 1 }
define CQLBooleanNullExample: null as Boolean
define CQLIntegerIntervalExample: Interval[5, 10]
```
{:.new-content}

```
POST [base]/Library/TypeMappingExample/$evaluate

{
  "resourceType": "Parameters",
  "parameter": [{
    "name": "subject",
    "valueString": "Patient/example"
  }, {
    "name": "expression",
    "valueString": "CQLListExample"
  }, {
    "name": "expression",
    "valueString": "CQLTupleExample"
  }, {
    "name": "expression",
    "valueString": "CQLBooleanNullExample"
  }, {
    "name": "expression",
    "valueString": "CQLIntegerIntervalExample"
  }]
}
```
{:.new-content}

The response is the [Library Evaluation Result Example](Parameters-cql-library-evaluate-result-example.html), a Parameters resource conforming to the [CQLParameters](StructureDefinition-cql-parameters.html) profile, in which:
{:.new-content}

* {:.new-content} the list result (`CQLListExample`) is represented by repeating the parameter once for each element of the list, with the `cqf-cqlType` extension (`List<System.Integer>`) on the first parameter;
* {:.new-content} the tuple result (`CQLTupleExample`) is represented as a parameter with a part for each element of the tuple, and with the `cqf-cqlType` extension (`Tuple { X System.Integer, Y System.Integer }`), because the CQL type of a value represented using parts cannot be inferred from the FHIR type;
* {:.new-content} the null result (`CQLBooleanNullExample`) is represented as a parameter with the `data-absent-reason` extension, with a code of `unknown`, on the `value` element. Because the FHIR type of the value (`boolean`) maps to the CQL type of the result (`System.Boolean`), the `cqf-cqlType` extension is not required, although it may be included, as in the [Null Boolean](conformance.html#example-null-boolean) example;
* {:.new-content} the interval result (`CQLIntegerIntervalExample`) is represented as a `Range`, with the `cqf-cqlType` extension (`Interval<System.Integer>`), because a `Range` can represent intervals of several CQL point types.

```json
{
  "resourceType": "Parameters",
  "meta": {
    "profile": [ "http://hl7.org/fhir/uv/cql/StructureDefinition/cql-parameters" ]
  },
  "parameter": [{
    "extension": [{
      "url": "http://hl7.org/fhir/StructureDefinition/cqf-cqlType",
      "valueString": "List<System.Integer>"
    }],
    "name": "CQLListExample",
    "valueInteger": 1
  }, {
    "name": "CQLListExample",
    "valueInteger": 2
  }, {
    "name": "CQLListExample",
    "valueInteger": 3
  }, {
    "name": "CQLListExample",
    "valueInteger": 4
  }, {
    "name": "CQLListExample",
    "valueInteger": 5
  }, {
    "extension": [{
      "url": "http://hl7.org/fhir/StructureDefinition/cqf-cqlType",
      "valueString": "Tuple { X System.Integer, Y System.Integer }"
    }],
    "name": "CQLTupleExample",
    "part": [{
      "name": "X",
      "valueInteger": 1
    }, {
      "name": "Y",
      "valueInteger": 1
    }]
  }, {
    "name": "CQLBooleanNullExample",
    "_valueBoolean": {
      "extension": [{
        "url": "http://hl7.org/fhir/StructureDefinition/data-absent-reason",
        "valueCode": "unknown"
      }]
    }
  }, {
    "extension": [{
      "url": "http://hl7.org/fhir/StructureDefinition/cqf-cqlType",
      "valueString": "Interval<System.Integer>"
    }],
    "name": "CQLIntegerIntervalExample",
    "valueRange": {
      "low": { "value": 5 },
      "high": { "value": 10 }
    }
  }]
}
```
{:.new-content}

For a null result whose CQL type cannot be inferred from the FHIR type, the `cqf-cqlType` extension is included together with the `data-absent-reason` extension. For example, a null `Interval<System.Integer>` result is represented as:
{:.new-content}

```json
{
  "extension": [{
    "url": "http://hl7.org/fhir/StructureDefinition/cqf-cqlType",
    "valueString": "Interval<System.Integer>"
  }],
  "name": "NullIntegerIntervalExample",
  "valueRange": {
    "extension": [{
      "url": "http://hl7.org/fhir/StructureDefinition/data-absent-reason",
      "valueCode": "unknown"
    }]
  }
}
```
{:.new-content}

For the complete set of type mappings, see the [Type Mapping Evaluation Result Example](Parameters-cql-typemappingexampleresult.html).
{:.new-content}

#### Group/$evaluate
{: #group-evaluate-example .new-content}

This example evaluates the [ANC Cohort Definition](Group-ANCCohortDefinition.html) for a single patient, using the [ANC Cohort Evaluation Request](Parameters-anc-cohort-evaluate-request.html) to provide a value for the `Measurement Period` parameter of the [ANCCohort](Library-ANCCohort.html) library (see the [Worked Example](worked-example.html) for a complete description):
{:.new-content}

```
POST [base]/Group/ANCCohortDefinition/$evaluate

{
  "resourceType": "Parameters",
  "parameter": [{
    "name": "subject",
    "valueString": "Patient/example"
  }, {
    "name": "parameters",
    "resource": {
      "resourceType": "Parameters",
      "meta": {
        "profile": [ "http://hl7.org/fhir/uv/cql/StructureDefinition/cql-parameters" ]
      },
      "parameter": [{
        "name": "Measurement Period",
        "valuePeriod": {
          "start": "2013-01-01T00:00:00.000Z",
          "end": "2013-12-31T23:59:59.999Z"
        }
      }]
    }
  }]
}
```
{:.new-content}

Because the `return` parameter of Group/$evaluate is a single Group resource, the response is the resulting Group itself, an actual Group conforming to the [CQLGroupResult](StructureDefinition-cql-groupresult.html) profile, such as the [ANC Cohort](Group-ANCCohort.html):
{:.new-content}

```
HTTP/1.1 200 OK

{
  "resourceType": "Group",
  "meta": {
    "profile": [ "http://hl7.org/fhir/uv/cql/StructureDefinition/cql-groupresult" ]
  },
  "extension": [{
    "url": "http://hl7.org/fhir/StructureDefinition/workflow-generatedFrom",
    "_valueCanonical": {
      "extension": [{
        "url": "http://hl7.org/fhir/StructureDefinition/artifact-uriReference",
        "valueUri": "http://hl7.org/fhir/uv/cql/Group/ANCCohortDefinition"
      }]
    }
  }],
  "active": true,
  "type": "person",
  "actual": true,
  "code": {
    "coding": [{
      "system": "http://hl7.org/fhir/resource-types",
      "code": "Patient",
      "display": "Patient"
    }]
  },
  "name": "ANCCohort",
  "member": [{
    "entity": {
      "extension": [{
        "url": "http://hl7.org/fhir/uv/cql/StructureDefinition/cql-evaluatedResource",
        "valueReference": {
          "reference": "Observation/anc-b4-de1-example"
        }
      }],
      "reference": "Patient/example"
    }
  }]
}
```
{:.new-content}

#### $resolve-namespace
{: #resolve-namespace-example .new-content}

This example resolves the namespace name of this implementation guide, `hl7.fhir.uv.cql`, to its namespace URI (see [Resolving Namespaces](#resolving-namespaces)). Because the operation does not affect state, it can be invoked using `GET`:
{:.new-content}

```
GET [base]/$resolve-namespace?name=hl7.fhir.uv.cql
```
{:.new-content}

Because the `return` parameter of $resolve-namespace is not a resource, the response is a Parameters resource:
{:.new-content}

```
HTTP/1.1 200 OK

{
  "resourceType": "Parameters",
  "parameter": [{
    "name": "return",
    "valueUri": "http://hl7.org/fhir/uv/cql"
  }]
}
```
{:.new-content}

The canonical URL of a library in the namespace is then constructed from the namespace URI and the library name, for example, `http://hl7.org/fhir/uv/cql/Library/FHIRCommon` for the FHIRCommon library.
{:.new-content}


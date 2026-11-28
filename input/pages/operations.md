{:toc}

{: #operations}

### Index

<table class="grid">
  <tr><th>Operation</th><th>Description</th></tr>
{% lang-fragment table-operationdefinitions.xhtml %}
</table>

### Endpoint Security
{: #endpoint-security .new-content}

The [$cql](OperationDefinition-cql-cql.html), [Library/$evaluate](OperationDefinition-cql-library-evaluate.html), and [Group/$evaluate](OperationDefinition-cql-group-evaluate.html) operations allow the client to identify other endpoints that the server uses during evaluation, such as the `dataEndpoint` parameter, and the `endpoint` part of the `artifactEndpointConfiguration` parameter (as well as the deprecated `contentEndpoint` and `terminologyEndpoint` parameters). These endpoints may require the server to authenticate, or to be authorized, in order to access them.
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


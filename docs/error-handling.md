### Listado de código de error
Listado de códigos de error. Presta especial atención a que no todos los códigos de error deben recibir el mismo tratamiento por parte de tu aplicación. Ante un error de password incorrecto no debes reintentar la llamada con los mismos parámetros, pero ante un error que te indique que la entidad está en mantenimiento sí puedes reintentarlo. Pide una sesión técnica con nuestro equipo para resolver cualquier duda sobre la gestión de errores.
### Endpoint
`GET /error-codes/`
### Query parameters
- `lang` (string)
	- Default: `"es"`
	- Enum: `"es"`, `"en"`
	- Descripción: *Response language*
---
### Responses
### `200` Error codes with their description, possible cause, and how to proceed
**Content-Type:** `application/json`
**Schema:** Array de objetos
Cada elemento incluye:
- `code` (integer, **required**) — *Error code*
- `description` (string, **required**) — *Error description*
- `possible_reasons` (string, **required**) — *Possible causes of the error*
- `how_to_proceed` (string, **required**) — *How to act when this error code is obtained*
**Ejemplo (response sample):**
```json
[{"code":2,"description":"Incorrect call","possible_reasons":"Some of the required parameters have not been sent or have been sent in an incorrect format","how_to_proceed":"The text received in \"message\" will detail the reason for the error. For example, \"The parameter \\\"api_key\\\" is mandatory\"."}]
```
---
### `400` error
**Content-Type:** `application/json`
**Schema:** objeto con la siguiente estructura:
- `success` (boolean, **required**)
- `error` (object, **required**) *(error-detail)*
	- `code` (integer `<unsigned>`, **required**)
		*The code indicates the error family. For example, from 2000 to 2999 indicate login problems. Each error code should be treated differently. For example, if the code indicates 'incorrect login', the call should not be retried; if the code indicates 'entity under maintenance' it can be retried later. You can get the complete list in the error-codes method.*
	- `message` (string, **required**)
		*Text in the entity's language. It is safe to show to the user and in many cases will help them correct the error*
- `statistics` (object, **required**) *(statistics)*
	- `SESSION` (string, **required**)
		*Always save this value, whether the connection is correct or not. It is necessary to obtain support*
	- `execution_time` (number, **required**)
		*Duration of execution*
	- `warnings` (array of objects)
		*Indicates warnings, not problems, found during information extraction. It is relevant to store them to improve support*
		- `code` (integer `<unsigned>`)
			*You can get the complete list in the error-codes method.*
		- `message` (string)
			*Text describing the warning*
		- `product_type` (string)
			Enum: `"user_information"`, `"accounts"`, `"portfolios"`, `"bonds"`, `"cards"`, `"receipts"`, `"loans"`, `"deposits"`, `"leases"`, `"factoring"`, `"confirming"`, `"properties"`, `"invoices"`, `"files"`, `"contracts"`, `"unknown"`
			*When retrieving what type of product the warning has been generated for*
- `operation_id` (string)
	*The value will be indicated when the API has been invoked through the Widget provided by Wealth Reader. *
- `token` (string)
	*The value is indicated when credentials are tokenized for the first time*

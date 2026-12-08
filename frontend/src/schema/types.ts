/** The subset of JSON Schema that s2i_schema:json_schema/1 produces. */
export interface JsonSchema {
  type?: "object" | "array" | "string" | "integer" | "number" | "boolean";
  properties?: Record<string, JsonSchema>;
  required?: string[];
  /** Field order of the Erlang spec (JSON objects are unordered). */
  "x-order"?: string[];
  additionalProperties?: boolean | JsonSchema;
  propertyNames?: { pattern?: string };
  minProperties?: number;
  items?: JsonSchema;
  minItems?: number;
  uniqueItems?: boolean;
  oneOf?: JsonSchema[];
  discriminator?: { propertyName: string };
  enum?: (string | number)[];
  const?: string | number;
  default?: unknown;
  minimum?: number;
  maximum?: number;
  minLength?: number;
  maxLength?: number;
  pattern?: string;
  /** "oid" / "oid-template": numeric OID fields, shown with their MIB names. */
  format?: string;
  description?: string;
  writeOnly?: boolean;
  $ref?: string;
  /** The value names another entity or a part of the profile (drop-down). */
  "x-ref"?: string;
  /** Unit of a number, e.g. "ms". */
  "x-unit"?: string;
  /** Display names of `enum` values; a value left out is shown as is. */
  "x-enum-labels"?: Record<string, string>;
}

/** Defined names per `x-ref` kind; a kind left out is entered as text. */
export type RefOptions = Partial<Record<string, string[]>>;

export type Path = (string | number)[];

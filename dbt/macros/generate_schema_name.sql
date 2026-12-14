-- Unified schema naming macro.
-- Keeps explicit bronze/silver/gold/staging/intermediate/marts schema names
-- instead of prefixing them with the profile target schema.
-- Models without a custom schema use the target schema.
{% macro generate_schema_name(custom_schema_name, node) -%}
    {%- set default_schema = target.schema -%}
    {%- if custom_schema_name is none -%}
        {{ default_schema }}
    {%- else -%}
        {{ custom_schema_name | trim }}
    {%- endif -%}
{%- endmacro %}

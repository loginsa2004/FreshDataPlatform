-- Backward-compatible internal-request view over the canonical postings fact.
{{ config(materialized='view') }}

select
    posting_sk as aanvraag_sk,
    date_sk,
    company_sk,
    role_sk,
    unit_sk,
    location_sk,
    posting_id as aanvraag_id,
    source,
    date_received
from {{ ref('fact_job_postings') }}
where posting_type = 'internal_request'

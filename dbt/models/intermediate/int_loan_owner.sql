-- Licensed to the Apache Software Foundation (ASF) under one or more
-- contributor license agreements. See the NOTICE file distributed with
-- this work for additional information regarding copyright ownership.
-- The ASF licenses this file to You under the Apache License, Version 2.0
-- (the "License"); you may not use this file except in compliance with
-- the License. You may obtain a copy of the License at
--
--     http://www.apache.org/licenses/LICENSE-2.0
--
-- Unless required by applicable law or agreed to in writing, software
-- distributed under the License is distributed on an "AS IS" BASIS,
-- WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
-- See the License for the specific language governing permissions and
-- limitations under the License.

{{
    config(
        materialized='view'
    )
}}

select
    l.source_id,
    l.tenant_id,
    l.loan_id,
    l.client_id,
    coalesce(c.client_hash, g.group_hash) as client_hash,
    coalesce(c.office_id, g.office_id) as office_id
from {{ ref('stg_m_loan') }} as l
left join {{ ref('stg_m_client') }} as c
    on
        l.source_id = c.source_id
        and l.tenant_id = c.tenant_id
        and l.client_id = c.client_id
left join {{ ref('stg_m_group') }} as g
    on
        l.client_id is null
        and l.source_id = g.source_id
        and l.tenant_id = g.tenant_id
        and l.group_id = g.group_id
where coalesce(c.office_id, g.office_id) is not null

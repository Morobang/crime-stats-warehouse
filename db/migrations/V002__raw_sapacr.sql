-- One column per CSV column, all text, same names and order as the file header.
-- Types, NULLs and decimal commas ("23,8712") are dealt with in the transform, not here.

CREATE TABLE raw.sapacr (
    source_row             integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY, -- 1 = first data row in the file
    year                   text,
    station                text,
    loc_mn                 text,
    dc_mn                  text,
    longitude              text,
    latitude               text,
    dui                    text,
    drug_crime             text,
    illegal_firearms       text,
    malicious_damage       text,
    arson                  text,
    bank_robbery           text,
    burglary_nonres        text,
    burglary_res           text,
    carjacking             text,
    truck_hijacking        text,
    commercial_crime       text,
    common_assault         text,
    assault_gbh            text,
    robbery_nonres         text,
    robbery_res            text,
    cash_transit_robbery   text,
    aggr_robbery           text,
    common_robbery         text,
    murder                 text,
    attempted_murder       text,
    attempted_sexoff       text,
    rape                   text,
    sexual_assault         text,
    police_detected_sexoff text,
    contact_sexoff         text,
    sexual_offences        text,
    kidnapping             text,
    shoplifting            text,
    stock_theft            text,
    vehicle_theft          text,
    theft_from_vehicle     text,
    other_theft            text
);

COMMENT ON TABLE raw.sapacr IS
  'SAPS Annual Crime Records 2005-2026 v1.5, loaded verbatim. One row per station per financial year. '
  'Source: https://doi.org/10.25828/5MAW-4H90';

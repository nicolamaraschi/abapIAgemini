@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Test Limitazioni CDS'
define view entity Z_TEST_CDS_LIMITAZIONI
  as select from sflight
{
    key carrid,
    key connid,
    key fldate,
    planetype,
    " Tentativo di divisione (non supportato)"
    cast( seatsmax / 2 as abap.dec(5,2) ) as HalfSeatsMax,
    " Tentativo di decimale letterale in espressione (non supportato)"
    cast( seatsmax * 0.5 as abap.dec(5,2) ) as HalfSeatsMaxDecimal
}
/*
  Tentativo di subquery in FROM (non supportato)
  as select from (
    select
      carrid,
      connid,
      fldate
    from sflight
  ) as subquery
{
    key carrid,
    key connid,
    key fldate
}
*/
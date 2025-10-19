@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Test di attivazione su CDS esistente'
DEFINE VIEW ENTITY Z_TEST_2
  AS SELECT FROM sflight
{
  key carrid,
  key connid,
  key fldate,
  planetype,
  price
}.

@AbapCatalog.sqlViewName: 'ZGEM_V_CALIB_05'
@VDM.viewType: #BASIC
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CDS di Test Semplice per Attivazione'
DEFINE VIEW ENTITY Z_TEST_CALIB_05
  AS SELECT FROM sflight
{
  key carrid,
  key connid,
  key fldate,
  planetype,
  price
}

@AbapCatalog.sqlViewName: 'ZGEM_V_CALIB_04'
@VDM.viewType: #COMPOSITE
@Analytics.dataCategory: #CUBE
@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: 'Calibrazione CDS Avanzata - Root View'
@ObjectModel.representativeKey: 'SalesOrder'
DEFINE ROOT VIEW ENTITY Z_TEST_CALIB_04
  WITH PARAMETERS
    p_target_currency : abap.cuky
AS SELECT FROM I_SalesOrder
{
  key SalesOrder,

  composition [0..*] of Z_GEMINI_CALIB_ITEM as _Items,
  association [0..1] to I_Currency as _Currency on $projection.TransactionCurrency = _Currency.Currency,
  association [0..1] to Z_GEMINI_CALIB_SOTEXT as _SalesOrderText on $projection.SalesOrder = _SalesOrderText.SalesOrder,

  SalesOrderType,
  @UI.lineItem: [{ position: 20 }]
  @ObjectModel.text.association: '_SalesOrderText'
  SalesOrganization,

  @Semantics.amount.currencyCode: 'TransactionCurrency'
  @Aggregation.default: #SUM
  TotalNetAmount,
  TransactionCurrency,

  currency_conversion(
    amount                   => TotalNetAmount,
    source_currency          => TransactionCurrency,
    target_currency          => $parameters.p_target_currency,
    exchange_rate_date       => CreationDate,
    error_handling           => 'SET_TO_NULL'
  ) as TargetCurrencyAmount,

  case DocumentIsIncompletionStatus
    when 'A' then 'Incompleto'
    when 'B' then 'Parz. Incompleto'
    else 'Completo'
  end                                as IncompletionStatusText,

  $session.user as LastChangedByUser
}

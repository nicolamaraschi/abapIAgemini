@AbapCatalog.sqlViewName: 'Z_TEST_CALIB_02_SQL'
@AbapCatalog.compiler.compareFilter: true
@AbapCatalog.preserveKey: true
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CDS di Calibrazione 02 - CUBE Analitico'

@VDM.viewType: #COMPOSITE
@Analytics.dataCategory: #CUBE

DEFINE VIEW ENTITY Z_TEST_CALIB_02
  WITH PARAMETERS
    p_target_currency : abap.cuky(5)
AS SELECT FROM I_PurchaseOrderItem
{
  // --- DIMENSIONI (Chiavi per l'analisi) ---
  key PurchaseOrder,
  key PurchaseOrderItem,

      @ObjectModel.foreignKey.association: '_PurchaseOrder'
      _PurchaseOrder, // Espone l'associazione per navigare alla testata

      @ObjectModel.foreignKey.association: '_Material'
      Material,
      _Material,

      @ObjectModel.foreignKey.association: '_Plant'
      Plant,


  // --- MISURE (Valori da aggregare) ---

  // Misura 1: Quantità netta dell'ordine
  @Semantics.quantity.unitOfMeasure: 'PurchaseOrderQuantityUnit'
  @Aggregation.default: #SUM
  OrderQuantity,
  PurchaseOrderQuantityUnit,

  // Misura 2: Valore netto in valuta originale
  @Semantics.amount.currencyCode: 'DocumentCurrency'
  @Aggregation.default: #SUM
  NetAmount,
  DocumentCurrency,

  // --- MISURA CALCOLATA CON FUNZIONE AVANZATA ---

  // Misura 3: Valore netto convertito nella valuta target
  /*
    Test della funzione CURRENCY_CONVERSION, un elemento chiave
    per le CDS analitiche globali.
    Verifichiamo anche la gestione degli errori con 'SET_TO_NULL'.
  */
  @Semantics.amount.currencyCode: 'TargetCurrencyForConv'
  @Aggregation.default: #SUM
  currency_conversion(
    amount                   => NetAmount,
    source_currency          => DocumentCurrency,
    target_currency          => $parameters.p_target_currency,
    exchange_rate_date       => _PurchaseOrder.CreationDate,
    error_handling           => 'SET_TO_NULL'
  )                          as ConvertedNetAmount,

  // Campo ausiliario per referenziare la valuta target
  $parameters.p_target_currency as TargetCurrencyForConv

}

@AbapCatalog.sqlViewName: 'Z_TEST_CALIB_01_SQL'
@AbapCatalog.compiler.compareFilter: true
@AbapCatalog.preserveKey: true
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CDS di Calibrazione per Test Avanzati'

@VDM.viewType: #CONSUMPTION
@Analytics.dataCategory: #DIMENSION
@ObjectModel.representativeKey: 'PurchaseOrder'

DEFINE VIEW ENTITY Z_TEST_CALIB_01
  WITH PARAMETERS
    p_company_code : abap.char(4)
AS SELECT FROM I_PurchaseOrder
{

  // --- SEZIONE CHIAVI E ASSOCIAZIONI ---
  key PurchaseOrder,

      // Associazione a item (Composition)
      /*
      Test della capacità di definire una composizione
      verso un'entità figlio, come descritto in conoscenzaCds.json
      */
  composition [0..*] of I_PurchaseOrderItem as _Item,

      // Associazione al fornitore (Foreign Key)
      /*
      Test della definizione di un'associazione standard e
      del suo collegamento semantico tramite annotazione.
      */
  @ObjectModel.foreignKey.association: '_Supplier'
  Supplier,
  _Supplier,

      // Associazione alla valuta con path expression
      /*
      Test dell'accesso a campi di un'entità associata
      e dell'uso di annotazioni semantiche per valuta.
      */
  @Semantics.currencyCode: true
  Currency,
  _Currency.Decimals as CurrencyDecimals,


  // --- SEZIONE CAMPI CALCOLATI E LOGICA ---

  // Test di una espressione CASE complessa
  case PurchaseOrderType
    when 'NB'  then 'Standard'
    when 'FO'  then 'Framework'
    else 'Other'
  end                                  as PurchaseOrderTypeDescription,

  // Test dell'operatore CAST e di un letterale tipizzato
  cast( 'A' as abap.char(1) )          as StaticIndicator,

  // Test di una variabile di sessione
  $session.system_language             as SystemLanguage,

  // Test di un parametro nella proiezione
  $parameters.p_company_code           as RequestedCompanyCode,


  // --- SEZIONE ANNOTAZIONI UI ---

  @UI.lineItem: [{ position: 10 }]
  @UI.selectionField: [{ position: 10 }]
  CompanyCode,

  @UI.lineItem: [{ position: 20 }]
  PurchaseOrderType,

  @UI.lineItem: [{ position: 30 }]
  CreationDate

}
WHERE
      CompanyCode = $parameters.p_company_code
  AND IsInternalPurchaseOrder = ''

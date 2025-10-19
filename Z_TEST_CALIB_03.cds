@AbapCatalog.sqlViewName: 'Z_TEST_CALIB_03_SQL'
@AbapCatalog.compiler.compareFilter: true
@AbapCatalog.preserveKey: true
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CDS di Calibrazione 03 - UNION e Path Expressions'

@VDM.viewType: #CONSUMPTION

DEFINE VIEW ENTITY Z_TEST_CALIB_03
AS
  // --- PRIMO RAMO DELLA UNION: Clienti ---
  SELECT FROM I_BusinessPartner
  {
    key BusinessPartner,

        // Campo calcolato per identificare l'origine del dato
        cast('CUSTOMER' as abap.char(10)) as PartnerSource,

        BusinessPartnerName,
        BusinessPartnerUUID,
        CreationDate
  }
  // Filtra solo i Business Partner che hanno il ruolo 'Cliente'
  WHERE
    _PartnerRole.BusinessPartnerRole = 'FLCU01'

  UNION ALL

  // --- SECONDO RAMO DELLA UNION: Fornitori ---
  SELECT FROM I_BusinessPartner
  {
    key BusinessPartner,

        // Stesso campo calcolato per mantenere la struttura
        cast('VENDOR' as abap.char(10)) as PartnerSource,

        BusinessPartnerName,
        BusinessPartnerUUID,
        CreationDate
  }
  // Filtra solo i Business Partner che hanno il ruolo 'Fornitore'
  WHERE
    _PartnerRole.BusinessPartnerRole = 'FLVN01'

@AbapCatalog.sqlViewName: 'Z_V_SIMPLE_FLIGHT'
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Vista CDS Semplice su SFLIGHT'

define view entity Z_MIA_CDS_TEST
  as select from sflight
{
  key carrid    as CarrierId,
  key connid    as ConnectionId,
  key fldate    as FlightDate,
      planetype as PlaneType,
      seatsmax  as MaximumSeats,
      seatsocc  as OccupiedSeats
}
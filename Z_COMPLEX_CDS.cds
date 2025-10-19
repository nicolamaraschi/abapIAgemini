@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CDS View Complessa di Test'
define view entity Z_COMPLEX_CDS
  with parameters
    p_min_seats : abap.int4,
    p_target_currency : abap.cuky
  as select from sflight as Flight
    inner join spfli as Connection on Flight.carrid = Connection.carrid
                                 and Flight.connid = Connection.connid
    left outer join scarr as Carrier on Flight.carrid = Carrier.carrid
{
  key Flight.carrid,
  key Flight.connid,
  key Flight.fldate,

  Flight.planetype,
  Flight.price,
  Flight.currency,
  Flight.seatsocc,
  Flight.seatsmax,

  Connection.cityfrom,
  Connection.cityto,
  Connection.deptime,
  Connection.arrtime,

  Carrier.carrname,

  // Variabili di sessione
  $session.client as Client,
  $session.system_language as SystemLanguage,

  // Espressione CASE per lo stato del volo
  case
    when Flight.cancelled = 'X' then 'CANCELED'
    when Flight.fldate < $session.system_date then 'COMPLETED'
    else 'SCHEDULED'
  end as FlightStatus,

  // Calcolo del ricavo totale (test divisione e decimali)
  cast( Flight.price * Flight.seatsocc as abap.dec(15,2) ) as TotalRevenue,
  cast( Flight.seatsocc / Flight.seatsmax as abap.dec(5,2) ) as OccupancyRate,
  cast( Flight.seatsocc * 0.5 as abap.dec(5,2) ) as HalfSeats,

  // Funzione di conversione valuta (potenziale fonte di errori)
  currency_conversion(
    amount            => Flight.price,
    source_currency   => Flight.currency,
    target_currency   => $parameters.p_target_currency,
    exchange_rate_date => $session.system_date,
    error_handling    => #SET_TO_NULL
  ) as ConvertedPrice,

  // Aggregazioni (da testare con GROUP BY)
  sum( Flight.price * Flight.seatsocc ) as SumTotalRevenue,
  count( distinct Flight.carrid ) as DistinctCarriers,
  avg( cast( Flight.seatsocc as abap.dec(5,2) ) / cast( Flight.seatsmax as abap.dec(5,2) ) ) as AvgOccupancyRate

}
where Flight.seatsmax > $parameters.p_min_seats
group by
  Flight.carrid,
  Flight.connid,
  Flight.fldate,
  Flight.planetype,
  Flight.price,
  Flight.currency,
  Flight.seatsocc,
  Flight.seatsmax,
  Flight.cancelled,
  Connection.cityfrom,
  Connection.cityto,
  Connection.deptime,
  Connection.arrtime,
  Carrier.carrname

union all

select from sflight as SimpleFlight
{
  key SimpleFlight.carrid,
  key SimpleFlight.connid,
  key SimpleFlight.fldate,

  SimpleFlight.planetype,
  SimpleFlight.price,
  SimpleFlight.currency,
  SimpleFlight.seatsocc,
  SimpleFlight.seatsmax,

  '' as cityfrom,
  '' as cityto,
  '' as deptime,
  '' as arrtime,

  '' as carrname,

  $session.client as Client,
  $session.system_language as SystemLanguage,

  'SIMPLIFIED' as FlightStatus,

  cast( SimpleFlight.price * SimpleFlight.seatsocc as abap.dec(15,2) ) as TotalRevenue,
  cast( SimpleFlight.seatsocc / SimpleFlight.seatsmax as abap.dec(5,2) ) as OccupancyRate,
  cast( SimpleFlight.seatsocc * 0.5 as abap.dec(5,2) ) as HalfSeats,

  currency_conversion(
    amount            => SimpleFlight.price,
    source_currency   => SimpleFlight.currency,
    target_currency   => $parameters.p_target_currency,
    exchange_rate_date => $session.system_date,
    error_handling    => #SET_TO_NULL
  ) as ConvertedPrice,

  0 as SumTotalRevenue,
  0 as DistinctCarriers,
  0 as AvgOccupancyRate
}
where SimpleFlight.carrid = 'LH'

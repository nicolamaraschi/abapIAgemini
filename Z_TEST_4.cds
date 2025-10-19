@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Test Associazioni Complesse'
@Metadata.ignorePropagatedAnnotations: true
define view entity Z_TEST_4
  as select from sflight as Flight
    association [1..1] to spfli as _Connection on $projection.carrid = _Connection.carrid
                                             and $projection.connid = _Connection.connid
    association [1..1] to scarr as _Carrier on $projection.carrid = _Carrier.carrid
    association [0..*] to sbook as _Bookings on $projection.carrid = _Bookings.carrid
                                           and $projection.connid = _Bookings.connid
                                           and $projection.fldate = _Bookings.fldate
{
  key Flight.carrid,
  key Flight.connid,
  key Flight.fldate,

  Flight.planetype,
  //Flight.price,
  Flight.currency,
  Flight.seatsocc,
  Flight.seatsmax,

  // Campi dalla prima associazione (spfli)
  _Connection.cityfrom,
  _Connection.cityto,
  _Connection.deptime,
  _Connection.arrtime,

  // Campi dalla seconda associazione (scarr)
  _Carrier.carrname
}
group by
  Flight.carrid,
  Flight.connid,
  Flight.fldate,
  Flight.planetype,
  Flight.price,
  Flight.currency,
  Flight.seatsocc,
  Flight.seatsmax,
  _Connection.cityfrom,
  _Connection.cityto,
  _Connection.deptime,
  _Connection.arrtime,
  _Carrier.carrname
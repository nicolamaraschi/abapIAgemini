REPORT z_test_inline_advanced.

CLASS lcl_event_handler DEFINITION DEFERRED.

"&---------------------------------------------------------------------*
"& Test di Field Catalog Dinamico e ALV Avanzato
"& Questo report testa due classi locali:
"& 1. lcl_fieldcat_factory: Usa RTTI per creare un field catalog
"&    automaticamente, gestendo sia campi del dizionario che locali.
"& 2. lcl_advanced_alv_wrapper: Incapsula CL_SALV_TABLE per mostrare
"&    funzionalità avanzate come bottoni custom, hotspot e icone.
"&---------------------------------------------------------------------*

"&---------------------------------------------------------------------*
"& Definizione Struttura Dati Mista
"&---------------------------------------------------------------------*
TYPES:
  BEGIN OF ty_s_output,
    " Campo dal dizionario
    carrid         TYPE s_carr_id,
    " Campo locale
    status_icon    TYPE icon-id,
    " Altro campo dal dizionario
    connid         TYPE s_conn_id,
    " Altro campo locale calcolato
    flight_info    TYPE string,
    " Campo con tipo non esistente nel dizionario per testare il factory
    non_dict_field TYPE c LENGTH 10,
  END OF ty_s_output.

TYPES: ty_t_output TYPE STANDARD TABLE OF ty_s_output WITH EMPTY KEY.

"&---------------------------------------------------------------------*
"& Classe 1: Wrapper per ALV Avanzato
"&---------------------------------------------------------------------*
CLASS lcl_advanced_alv_wrapper DEFINITION FINAL.
  PUBLIC SECTION.
    METHODS:
      constructor
        IMPORTING
          it_data TYPE ty_t_output,
      set_column_as_hotspot
        IMPORTING
          iv_fieldname TYPE lvc_fname,
      set_column_as_icon
        IMPORTING
          iv_fieldname TYPE lvc_fname,
      add_custom_button
        IMPORTING
          iv_function_code TYPE salv_de_function
          iv_text          TYPE string,
      register_events
        IMPORTING
          io_event_handler TYPE REF TO lcl_event_handler,
      display.

  PRIVATE SECTION:
    DATA: go_alv TYPE REF TO cl_salv_table.
ENDCLASS.

CLASS lcl_advanced_alv_wrapper IMPLEMENTATION.
  METHOD constructor.
    TRY.
        cl_salv_table=>factory(
          IMPORTING
            r_salv_table = me->go_alv
          CHANGING
            t_table      = it_data ).
      CATCH cx_salv_msg.
        " Gestione errore
    ENDTRY.
  ENDMETHOD.

  METHOD set_column_as_hotspot.
    DATA(lo_column) = go_alv->get_columns( )->get_column( iv_fieldname ).
    lo_column->set_cell_type( if_salv_c_cell_type=>hotspot ).
  ENDMETHOD.

  METHOD set_column_as_icon.
    DATA(lo_column) = go_alv->get_columns( )->get_column( iv_fieldname ).
    lo_column->set_cell_type( if_salv_c_cell_type=>icon ).
  ENDMETHOD.

  METHOD add_custom_button.
    go_alv->get_functions( )->add_function(
      name     = iv_function_code
      text     = iv_text
      position = if_salv_c_function_position=>right_of_salv_functions ).
  ENDMETHOD.

  METHOD register_events.
    SET HANDLER io_event_handler->on_link_click FOR go_alv->get_event( ).
    SET HANDLER io_event_handler->on_user_command FOR go_alv->get_event( ).
  ENDMETHOD.

  METHOD display.
    go_alv->display( ).
  ENDMETHOD.
ENDCLASS.

"&---------------------------------------------------------------------*
"& Classe 3: Gestore degli Eventi ALV
"&---------------------------------------------------------------------*
CLASS lcl_event_handler DEFINITION FINAL.
  PUBLIC SECTION.
    METHODS:
      on_link_click
        FOR EVENT link_click OF cl_salv_events_table
        IMPORTING
          row
          column,
      on_user_command
        FOR EVENT added_function OF cl_salv_events_table
        IMPORTING
          e_salv_function.
ENDCLASS.

CLASS lcl_event_handler IMPLEMENTATION.
  METHOD on_link_click.
    MESSAGE |Click su Hotspot: Riga { row }, Colonna { column }| TYPE 'S'.
  ENDMETHOD.

  METHOD on_user_command.
    CASE e_salv_function.
      WHEN 'MY_FUNC'.
        MESSAGE 'Hai premuto il pulsante personalizzato!' TYPE 'S'.
      WHEN OTHERS.
    ENDCASE.
  ENDMETHOD.
ENDCLASS.


"&---------------------------------------------------------------------*
"& Blocco Principale di Esecuzione
"&---------------------------------------------------------------------*
START-OF-SELECTION.
  " 1. Preparazione Dati
  DATA(lt_data) = VALUE ty_t_output(
    ( carrid = 'AA' connid = '0017' status_icon = '@0A@' flight_info = 'Volo American Airlines 17' non_dict_field = 'Valore 1' )
    ( carrid = 'LH' connid = '0400' status_icon = '@0B@' flight_info = 'Volo Lufthansa 400'   non_dict_field = 'Valore 2' )
    ( carrid = 'SQ' connid = '0026' status_icon = '@0C@' flight_info = 'Volo Singapore 26'    non_dict_field = 'Valore 3' )
  ).

  " 2. Creazione ALV
  DATA(lo_alv) = NEW lcl_advanced_alv_wrapper( lt_data ).

  " 3. Configurazione Avanzata
  lo_alv->set_column_as_icon( 'STATUS_ICON' ).
  lo_alv->set_column_as_hotspot( 'CARRID' ).
  lo_alv->add_custom_button( iv_function_code = 'MY_FUNC' iv_text = 'Bottone Custom' ).

  " 4. Registrazione Eventi
  DATA(lo_event_handler) = NEW lcl_event_handler( ).
  lo_alv->register_events( lo_event_handler ).

  " 5. Visualizzazione
  lo_alv->display( ).
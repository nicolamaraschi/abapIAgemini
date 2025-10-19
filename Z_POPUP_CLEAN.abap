*&---------------------------------------------------------------------*
*& Report Z_POPUP_CLEAN (Versione Corretta e Verificata)
*&---------------------------------------------------------------------*
*& AUTORE: Gemini Assistant
*& SCOPO: Report-documentazione sull'uso avanzato di CL_SALV_TABLE.
*&---------------------------------------------------------------------*

REPORT z_popup_clean.

*----------------------------------------------------------------------*
*       DEFINIZIONI GLOBALI
*----------------------------------------------------------------------*
TYPES: BEGIN OF ty_s_feature,
         feature     TYPE string,
         description TYPE string,
       END OF ty_s_feature.

DATA: gt_sflight TYPE STANDARD TABLE OF sflight.

*----------------------------------------------------------------------*
*       CLASSE PRINCIPALE DEL REPORT (CONTROLLER)
*----------------------------------------------------------------------*
CLASS lcl_controller DEFINITION FINAL.
  PUBLIC SECTION.
    METHODS run.
    DATA: mt_features TYPE STANDARD TABLE OF ty_s_feature. " Reso PUBLIC
    METHODS display_details_alv " Reso PUBLIC
      IMPORTING
        iv_feature_key TYPE string.

  PRIVATE SECTION.
    METHODS prepare_main_data.
    METHODS display_main_alv.
ENDCLASS.

*----------------------------------------------------------------------*
*       CLASSE PER LA GESTIONE DEGLI EVENTI ALV
*----------------------------------------------------------------------*
CLASS lcl_event_handler DEFINITION FINAL.
  PUBLIC SECTION.
    DATA: mo_controller TYPE REF TO lcl_controller.
    METHODS handle_double_click
      FOR EVENT double_click OF cl_salv_events_table
      IMPORTING row column.
ENDCLASS.

CLASS lcl_event_handler IMPLEMENTATION.
  METHOD handle_double_click.
    DATA: ls_feature TYPE ty_s_feature.
    READ TABLE mo_controller->mt_features INTO ls_feature INDEX row.
    IF sy-subrc = 0.
      mo_controller->display_details_alv( ls_feature-feature ).
    ENDIF.
  ENDMETHOD.
ENDCLASS.

CLASS lcl_controller IMPLEMENTATION.
  METHOD run.
    prepare_main_data( ).
    display_main_alv( ).
  ENDMETHOD.

  METHOD prepare_main_data.
    mt_features = VALUE #(
      ( feature = 'Titolo e Intestazione' description = 'Imposta un titolo e un''intestazione per l''ALV.' )
      ( feature = 'Personalizzazione Colonne' description = 'Rinomina, nasconde e ottimizza le colonne.' )
      ( feature = 'Ordinamento (Sorting)' description = 'Imposta un ordinamento di default su una o più colonne.' )
      ( feature = 'Aggregazioni' description = 'Calcola il totale o la media di una colonna numerica.' )
      ( feature = 'Gestione Eventi' description = 'Reagisce al doppio click (meccanismo di questo report).' )
    ).
  ENDMETHOD.

  METHOD display_main_alv.
    DATA: lo_alv_main      TYPE REF TO cl_salv_table,
          lo_event_handler TYPE REF TO lcl_event_handler.

    TRY.
        cl_salv_table=>factory(
          IMPORTING r_salv_table = lo_alv_main
          CHANGING  t_table      = me->mt_features ).
      CATCH cx_salv_msg.
        MESSAGE 'Errore creazione ALV principale.' TYPE 'E'. LEAVE PROGRAM.
    ENDTRY.

    lo_alv_main->get_display_settings( )->set_list_header( 'Documentazione Funzionalità CL_SALV_TABLE' ).
    lo_alv_main->get_columns( )->set_optimize( if_salv_c_bool_sap=>true ).

    CREATE OBJECT lo_event_handler.
    lo_event_handler->mo_controller = me.
    SET HANDLER lo_event_handler->handle_double_click FOR lo_alv_main->get_event( ).

    lo_alv_main->display( ).
  ENDMETHOD.

  METHOD display_details_alv.
    DATA: lo_alv_sflight TYPE REF TO cl_salv_table.

    IF gt_sflight IS INITIAL.
      SELECT * FROM sflight INTO TABLE @gt_sflight UP TO 100 ROWS.
      IF sy-subrc <> 0.
        MESSAGE 'Nessun dato trovato in SFLIGHT.' TYPE 'I'. RETURN.
      ENDIF.
    ENDIF.

    TRY.
        cl_salv_table=>factory(
          IMPORTING r_salv_table = lo_alv_sflight
          CHANGING  t_table      = gt_sflight ).
      CATCH cx_salv_msg.
        MESSAGE 'Errore creazione ALV di esempio.' TYPE 'E'. RETURN.
    ENDTRY.

    DATA(lo_display) = lo_alv_sflight->get_display_settings( ).
    DATA(lo_cols)    = lo_alv_sflight->get_columns( ).
    DATA(lo_sorts)   = lo_alv_sflight->get_sorts( ).
    DATA(lo_aggs)    = lo_alv_sflight->get_aggregations( ).

    lo_cols->set_optimize( if_salv_c_bool_sap=>true ).

    CASE iv_feature_key.
      WHEN 'Titolo e Intestazione'.
        lo_display->set_list_header( 'Esempio: Titolo e Intestazione' ).
        DATA(lo_header_grid) = NEW cl_salv_form_layout_grid( ).
        lo_header_grid->create_header_information( row = 1 column = 1 text = 'Dati di Volo SFLIGHT' ).
        lo_alv_sflight->set_top_of_list( lo_header_grid ).

      WHEN 'Personalizzazione Colonne'.
        lo_display->set_list_header( 'Esempio: Colonne Personalizzate' ).
        lo_cols->get_column( 'MANDT' )->set_visible( if_salv_c_bool_sap=>false ).
        lo_cols->get_column( 'CONNID' )->set_visible( if_salv_c_bool_sap=>false ).
        lo_cols->get_column( 'PLANETYPE' )->set_long_text( 'Tipo Aereo' ).

      WHEN 'Ordinamento (Sorting)'.
        lo_display->set_list_header( 'Esempio: Dati Ordinati' ).
        lo_sorts->add_sort( columnname = 'CARRID' sequence = if_salv_c_sort=>sort_up ).

      WHEN 'Aggregazioni'.
        lo_display->set_list_header( 'Esempio: Aggregazione' ).
        lo_aggs->add_aggregation( columnname = 'SEATSOCC' ). " Correzione qui

      WHEN 'Gestione Eventi'.
         MESSAGE 'Doppio click gestito. Chiudere per tornare al sommario.' TYPE 'I'.

    ENDCASE.

    lo_alv_sflight->set_screen_popup(
      start_column = 10 end_column = 120
      start_line = 5 end_line = 25 ).

    lo_alv_sflight->display( ).
  ENDMETHOD.
ENDCLASS.

*----------------------------------------------------------------------*
*       PUNTO DI INIZIO ESECUZIONE
*----------------------------------------------------------------------*
START-OF-SELECTION.
  NEW lcl_controller( )->run( ).
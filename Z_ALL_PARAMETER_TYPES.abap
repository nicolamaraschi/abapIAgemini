*&---------------------------------------------------------------------*
*& Report Z_ALL_PARAMETER_TYPES
*&---------------------------------------------------------------------*
*& AUTORE: Gemini Assistant
*& SCOPO: Dimostra tutti i tipi di parametri e select-options
*&        utilizzabili nella schermata di selezione SAP GUI.
*&---------------------------------------------------------------------*

REPORT z_all_parameter_types.

* Dichiarazione delle tabelle del dizionario dati per le SELECT-OPTIONS
TABLES: marc, mara, t001, kna1.

*----------------------------------------------------------------------*
*       1. PARAMETRI (Campi di input singoli)
*----------------------------------------------------------------------*
SELECTION-SCREEN BEGIN OF BLOCK b1 WITH FRAME TITLE TEXT-T01.

  PARAMETERS:
    p_char   TYPE char20 DEFAULT 'Test Carattere' OBLIGATORY, " Carattere, obbligatorio, valore di default
    p_numc   TYPE numc10 DEFAULT '12345',                     " Numerico
    p_date   TYPE sy-datum DEFAULT sy-datum,                   " Data, default data corrente
    p_time   TYPE sy-uzeit DEFAULT sy-uzeit,                   " Ora, default ora corrente
    p_int    TYPE i DEFAULT 100,                               " Intero
    p_fltp   TYPE p DECIMALS 2 DEFAULT '123.45',              " Virgola mobile (corretto)

*   Checkbox e Radio Buttons
    p_check  AS CHECKBOX DEFAULT 'X',                          " Checkbox (selezionato di default)
    p_radio1 RADIOBUTTON GROUP rbg1 DEFAULT 'X',               " Radio button 1 (default selezionato)
    p_radio2 RADIOBUTTON GROUP rbg1,                           " Radio button 2
    p_radio3 RADIOBUTTON GROUP rbg1,                           " Radio button 3

*   Parametri Speciali
    p_pass   TYPE char20,                                       " Campo password (visibilità dinamica)
    p_lower  TYPE char20 LOWER CASE DEFAULT 'test minuscolo',  " Permette input in minuscolo
    p_f4mat  TYPE matnr MATCHCODE OBJECT mat1,                 " F4-help standard per Codice Materiale
    p_f4cust TYPE char10.                                      " F4-help personalizzata (implementata in AT SELECTION-SCREEN)

SELECTION-SCREEN END OF BLOCK b1.

*----------------------------------------------------------------------*
*       2. SELECT-OPTIONS (Intervalli e selezioni multiple)
*----------------------------------------------------------------------*
SELECTION-SCREEN BEGIN OF BLOCK b2 WITH FRAME TITLE TEXT-T02.

SELECT-OPTIONS:
  s_werks FOR marc-werks,                                   " Select-option standard per Stabilimento
  s_matnr FOR mara-matnr MATCHCODE OBJECT mat1,             " Select-option con F4-help per Materiale
  s_bukrs FOR t001-bukrs NO-EXTENSION,                      " Nessun pulsante 'selezione multipla'
  s_kunnr FOR kna1-kunnr NO INTERVALS.                      " Nessun campo per intervalli (solo singolo valore/multiplo)

SELECTION-SCREEN END OF BLOCK b2.

*----------------------------------------------------------------------*
*       3. BLOCCHI E TAB (Per una migliore organizzazione della schermata)
*----------------------------------------------------------------------*
* SELECTION-SCREEN BEGIN OF TABBED BLOCK tabblk FOR 10 LINES.
*   SELECTION-SCREEN TAB (20) tab1 USER-COMMAND tab1_cmd TITLE text-017.
*   SELECTION-SCREEN TAB (20) tab2 USER-COMMAND tab2_cmd TITLE text-018.
* SELECTION-SCREEN END OF TABBED BLOCK tabblk.

*----------------------------------------------------------------------*
*       EVENTI DELLA SELECTION-SCREEN
*----------------------------------------------------------------------*

*   F4-help personalizzata per P_F4CUST
AT SELECTION-SCREEN ON VALUE-REQUEST FOR p_f4cust.
  PERFORM f4_for_p_f4cust.

*   Modifica dinamica degli elementi della schermata (es: nascondi/mostra campo password)
AT SELECTION-SCREEN OUTPUT.
  LOOP AT SCREEN.
    IF screen-name = 'P_PASS'.
      IF p_check = 'X'.
        screen-invisible = '0'. " Mostra campo password
      ELSE.
        screen-invisible = '1'. " Nascondi campo password
      ENDIF.
      MODIFY SCREEN.
    ENDIF.
  ENDLOOP.

*----------------------------------------------------------------------*
*       INIZIALIZZAZIONE E PUNTO DI INIZIO ESECUZIONE
*----------------------------------------------------------------------*
INITIALIZATION.
  " Imposta valori di default per select-options
  s_werks-sign   = 'I'.
  s_werks-option = 'EQ'.
  s_werks-low    = '1000'.
  APPEND s_werks.

  s_werks-sign   = 'I'.
  s_werks-option = 'EQ'.
  s_werks-low    = '2000'.
  APPEND s_werks.

START-OF-SELECTION.
  " Visualizza i valori selezionati (per dimostrazione)
  WRITE: / '--- Valori Selezionati ---'.
  SKIP.

  WRITE: / 'Parametri:'.
  WRITE: / '  P_CHAR:', p_char.
  WRITE: / '  P_NUMC:', p_numc.
  WRITE: / '  P_DATE:', p_date.
  WRITE: / '  P_TIME:', p_time.
  WRITE: / '  P_INT:', p_int.
  WRITE: / '  P_FLTP:', p_fltp.
  WRITE: / '  P_CHECK (Checkbox):', p_check.
  WRITE: / '  Radio Button Group 1:'.
  IF p_radio1 = 'X'. WRITE: / '    Opzione 1 selezionata'. ENDIF.
  IF p_radio2 = 'X'. WRITE: / '    Opzione 2 selezionata'. ENDIF.
  IF p_radio3 = 'X'. WRITE: / '    Opzione 3 selezionata'. ENDIF.
  WRITE: / '  P_PASS (Password): (valore nascosto)'.
  WRITE: / '  P_LOWER (Minuscolo):', p_lower.
  WRITE: / '  P_F4MAT (F4 Materiale):', p_f4mat.
  WRITE: / '  P_F4CUST (F4 Personalizzata):', p_f4cust.

  SKIP.
  WRITE: / 'Select-Options:'.
  WRITE: / '  S_WERKS (Stabilimento): '.
  LOOP AT s_werks.
    WRITE: / '    SIGN:', s_werks-sign, 'OPTION:', s_werks-option, 'LOW:', s_werks-low, 'HIGH:', s_werks-high.
  ENDLOOP.
  WRITE: / '  S_MATNR (Materiale): '.
  LOOP AT s_matnr.
    WRITE: / '    SIGN:', s_matnr-sign, 'OPTION:', s_matnr-option, 'LOW:', s_matnr-low, 'HIGH:', s_matnr-high.
  ENDLOOP.
  WRITE: / '  S_BUKRS (Società - No Extension): '.
  LOOP AT s_bukrs.
    WRITE: / '    SIGN:', s_bukrs-sign, 'OPTION:', s_bukrs-option, 'LOW:', s_bukrs-low, 'HIGH:', s_bukrs-high.
  ENDLOOP.
  WRITE: / '  S_KUNNR (Cliente - No Intervals): '.
  LOOP AT s_kunnr.
    WRITE: / '    SIGN:', s_kunnr-sign, 'OPTION:', s_kunnr-option, 'LOW:', s_kunnr-low, 'HIGH:', s_kunnr-high.
  ENDLOOP.

*----------------------------------------------------------------------*
*       SUBROUTINE PER F4-HELP PERSONALIZZATA
*----------------------------------------------------------------------*
FORM f4_for_p_f4cust.
  TYPES: BEGIN OF ty_value,
           value TYPE char10,
         END OF ty_value.

  DATA: lt_return_tab TYPE STANDARD TABLE OF ddshretval,
        ls_return_tab TYPE ddshretval,
        lt_values     TYPE STANDARD TABLE OF ty_value,
        ls_value      LIKE LINE OF lt_values.

  " Valori di esempio per la F4-help personalizzata
  lt_values = VALUE #( ( value = 'VALORE_A' )
                       ( value = 'VALORE_B' )
                       ( value = 'VALORE_C' )
                       ( value = 'VALORE_D' ) ).

  CALL FUNCTION 'F4IF_INT_TABLE_VALUE_REQUEST'
    EXPORTING
      ddic_structure  = ' '
      retfield        = 'VALUE' " Nome campo nella nostra struttura
      dynprofield     = 'P_F4CUST'
      value_org       = 'S'
    TABLES
      value_tab       = lt_values
      return_tab      = lt_return_tab
    EXCEPTIONS
      parameter_error = 1
      no_values_found = 2
      OTHERS          = 3.

  IF sy-subrc = 0.
    READ TABLE lt_return_tab INTO ls_return_tab INDEX 1.
    IF sy-subrc = 0.
      p_f4cust = ls_return_tab-fieldval.
    ENDIF.
  ENDIF.
ENDFORM.
from pyrfc import Connection, RFCError

# --- Configurazione ---
config = {
    'user': 'ACADEMY', 'passwd': 'Nicola2025!', 'ashost': '10.0.98.20',
    'sysnr': '17', 'client': '050', 'lang': 'IT'
}

NOME_DEL_REPORT = 'FP_CHECK_DESTINATION_SERVICE'

def esegui_test(connessione, descrizione_test, parametri):
    """Funzione helper per eseguire un singolo test e stampare i risultati."""
    print(f"\n--- {descrizione_test} ---")
    print(f"Esecuzione report: {NOME_DEL_REPORT}...")

    try:
        result = connessione.call('Z_ESEGUI_REPORT_RFC',
                                  IV_NOME_REPORT=NOME_DEL_REPORT,
                                  IT_PARAMETRI=parametri)

        print("Risultato:")
        if result['ET_RETURN']:
            for msg in result['ET_RETURN']:
                print(f"  Tipo: {msg['TYPE']}, Messaggio: {msg['MESSAGE']}")
        else:
            print("  Nessun messaggio strutturato restituito.")

    except RFCError as e:
        print(f"  ERRORE DURANTE LA CHIAMATA: {e}")

try:
    print("Tentativo di connessione al sistema SAP...")
    with Connection(**config) as conn:
        print("Connessione riuscita!")

        # TEST 1: Esecuzione SENZA il flag p_wdest
        parametri_senza_flag = [
            {'SELNAME': 'P_DEST', 'KIND': 'P', 'LOW': 'ADS'}
        ]
        esegui_test(conn, "TEST 1: Esecuzione standard (senza flag)", parametri_senza_flag)

        # TEST 2: Esecuzione CON il flag p_wdest impostato a 'X'
        parametri_con_flag = [
            {'SELNAME': 'P_DEST', 'KIND': 'P', 'LOW': 'ADS'},
            {'SELNAME': 'P_WDEST', 'KIND': 'P', 'LOW': 'X'}
        ]
        esegui_test(conn, "TEST 2: Esecuzione con flag P_WDEST attivo", parametri_con_flag)

except RFCError as e:
    print(f"\n--- Errore di Connessione --- \n{e}")

print("\nScript terminato.")
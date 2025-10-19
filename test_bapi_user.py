import time
from pyrfc import Connection, RFCError

# --- Configurazione della connessione SAP ---
config = {
    'user': 'ACADEMY', 
    'passwd': 'Nicola2025!', 
    'ashost': '10.0.98.20',
    'sysnr': '17', 
    'client': '050', 
    'lang': 'IT'
}

# --- Dati per i job ---
JOB1_NOME = 'ADS_CHECK_PY'
JOB1_REPORT = 'FP_CHECK_DESTINATION_SERVICE'
JOB1_VARIANTE = 'Z_ADS_TEST'

JOB2_NOME = 'ADS_LOG_READER_PY'
JOB2_REPORT = 'RSBTCDLD' # Report standard per leggere i log dei job

try:
    print("Tentativo di connessione al sistema SAP...")
    with Connection(**config) as conn:
        print("✅ Connessione riuscita!")
        
        # === PARTE 1: ESECUZIONE DEL JOB DI TEST ADS (JOB A) ===
        
        print(f"\n--- INIZIO JOB 1: {JOB1_NOME} ---")
        conn.call('BAPI_XMI_LOGON', EXTCOMPANY='PYRFC_SCRIPT', EXTPRODUCT='ADS_CHECKER', INTERFACE='XBP', VERSION='3.0')
        
        print(f"1a. Creazione del job '{JOB1_NOME}'...")
        job1_open_res = conn.call('BAPI_XBP_JOB_OPEN', JOBNAME=JOB1_NOME, EXTERNAL_USER_NAME=config['user'])
        job1_id = job1_open_res['JOBCOUNT']
        print(f"    -> Job 1 creato con ID: {job1_id}")

        # Aggiungiamo lo step SENZA parametri di stampa, tanto verrebbero ignorati
        print(f"1b. Aggiunta step per il report '{JOB1_REPORT}'...")
        conn.call('BAPI_XBP_JOB_ADD_ABAP_STEP',
                  JOBNAME=JOB1_NOME, JOBCOUNT=job1_id, EXTERNAL_USER_NAME=config['user'],
                  ABAP_PROGRAM_NAME=JOB1_REPORT, ABAP_VARIANT_NAME=JOB1_VARIANTE)
        print("    -> Step aggiunto.")

        conn.call('BAPI_XBP_JOB_CLOSE', JOBNAME=JOB1_NOME, JOBCOUNT=job1_id, EXTERNAL_USER_NAME=config['user'])
        conn.call('BAPI_XBP_JOB_START_IMMEDIATELY', JOBNAME=JOB1_NOME, JOBCOUNT=job1_id, EXTERNAL_USER_NAME=config['user'])
        print("1c. Job 1 avviato. Attesa del completamento...")

        job1_status = ''
        for _ in range(15):
            time.sleep(2)
            status_res = conn.call('BAPI_XBP_JOB_STATUS_GET', JOBNAME=JOB1_NOME, JOBCOUNT=job1_id, EXTERNAL_USER_NAME=config['user'])
            job1_status = status_res['STATUS']
            if job1_status in ('F', 'A'): break
        
        if job1_status != 'F':
            raise Exception(f"Il Job 1 (test ADS) non è terminato correttamente. Stato finale: {job1_status}")
        
        print(f"✅ Job 1 terminato con successo. Il suo log è pronto per essere letto dal Job 2.")

        # === PARTE 2: ESECUZIONE DEL JOB LETTORE DI LOG (JOB B) ===
        
        print(f"\n--- INIZIO JOB 2: {JOB2_NOME} ---")
        
        print(f"2a. Creazione del job '{JOB2_NOME}'...")
        job2_open_res = conn.call('BAPI_XBP_JOB_OPEN', JOBNAME=JOB2_NOME, EXTERNAL_USER_NAME=config['user'])
        job2_id = job2_open_res['JOBCOUNT']
        print(f"    -> Job 2 creato con ID: {job2_id}")

        # Parametri di selezione per RSBTCDLD: gli diciamo di leggere il log del Job 1
        selection_params = [
            {'SELNAME': 'JOBNAME', 'KIND': 'S', 'SIGN': 'I', 'OPTION': 'EQ', 'LOW': JOB1_NOME},
            {'SELNAME': 'JOBCOUNT', 'KIND': 'S', 'SIGN': 'I', 'OPTION': 'EQ', 'LOW': job1_id}
        ]
        
        # Parametri di stampa CORRETTI per forzare lo spool del Job 2
        print_params = {'DESTIN': 'LP01', 'PRINTIMM': 'X', 'RELEASE': ' ', 'COPIES': '1', 'PRIARCMODE': '1'}
        
        print(f"2b. Aggiunta step per '{JOB2_REPORT}' per leggere il log del job {job1_id}...")
        conn.call('BAPI_XBP_JOB_ADD_ABAP_STEP',
                  JOBNAME=JOB2_NOME, JOBCOUNT=job2_id, EXTERNAL_USER_NAME=config['user'],
                  ABAP_PROGRAM_NAME=JOB2_REPORT,
                  PRINT_PARAMETERS=print_params,
                  SELINFO=selection_params) # Passiamo dinamicamente i parametri di selezione
        print("    -> Step aggiunto con parametri e forzatura spool.")

        conn.call('BAPI_XBP_JOB_CLOSE', JOBNAME=JOB2_NOME, JOBCOUNT=job2_id, EXTERNAL_USER_NAME=config['user'])
        conn.call('BAPI_XBP_JOB_START_IMMEDIATELY', JOBNAME=JOB2_NOME, JOBCOUNT=job2_id, EXTERNAL_USER_NAME=config['user'])
        print("2c. Job 2 avviato. Attesa del completamento...")

        job2_status = ''
        for _ in range(15):
            time.sleep(2)
            status_res = conn.call('BAPI_XBP_JOB_STATUS_GET', JOBNAME=JOB2_NOME, JOBCOUNT=job2_id, EXTERNAL_USER_NAME=config['user'])
            job2_status = status_res['STATUS']
            if job2_status in ('F', 'A'): break

        if job2_status != 'F':
            raise Exception(f"Il Job 2 (lettore di log) non è terminato correttamente. Stato finale: {job2_status}")
            
        print("✅ Job 2 terminato con successo. Ora leggiamo il suo spool.")
        
        # === PARTE 3: LETTURA DEL RISULTATO FINALE ===

        print("\n--- ANALISI RISULTATO ---")
        spool_list_res = conn.call('BAPI_XBP_JOB_SPOOLLIST_READ', JOBNAME=JOB2_NOME, JOBCOUNT=job2_id, EXTERNAL_USER_NAME=config['user'])
        if not spool_list_res['SPOOL_LIST']:
            raise Exception("Il Job 2 è terminato ma inspiegabilmente non ha prodotto uno spool.")
        
        spool_id = spool_list_res['SPOOL_LIST'][0]['SPOOL_ID']
        print(f"Trovato Spool ID del Job 2: {spool_id}")

        spool_read_res = conn.call('RSPO_RETURN_SPOOLJOB', RQIDENT=spool_id)
        output_text = "".join([line['LINE'] for line in spool_read_res['BUFFER']]).strip()
        
        print("\n--- Risultato del Programma (dal Log del Job 1 letto dal Job 2) ---")
        print(output_text)
        
        if "ADS: Version" in output_text and "successfully" in output_text:
            print("\n[FINALE]: ✅ Successo! La connessione ADS funziona correttamente.")
        else:
            print("\n[FINALE]: ❌ Fallimento! Controllare l'output per i dettagli dell'errore.")
        print("----------------------------------------------------------------")

except RFCError as e:
    print(f"\n--- ERRORE RFC --- \n{e}")
except Exception as e:
    print(f"\n--- ERRORE DI LOGICA --- \n{e}")

print("\nScript terminato.")
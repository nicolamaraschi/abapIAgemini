# Strumento da Riga di Comando per Sviluppo ABAP

Questo strumento permette di interagire con un sistema SAP direttamente dal terminale per eseguire operazioni comuni di sviluppo come compilare codice, creare oggetti e scaricare il codice sorgente di Function Module.

## Descrizione del Progetto

Lo strumento `abap-tool.js` è un'interfaccia da riga di comando che semplifica lo sviluppo ABAP, consentendo agli sviluppatori di:
- Compilare e verificare la sintassi di codice ABAP e CDS
- Creare nuovi oggetti ABAP nel sistema SAP
- Scaricare e visualizzare il codice sorgente di Function Module e BAPI
- Creare e gestire include ABAP
- Salvare e attivare oggetti direttamente dal terminale

Questo approccio permette di integrare lo sviluppo ABAP in moderni flussi di lavoro basati su terminale, migliorando l'efficienza e consentendo l'automazione di processi ripetitivi.

## Prerequisiti

- **Node.js**: Necessario per eseguire lo script.
- **Gemini CLI** (opzionale): Consigliato per generare il codice ABAP da validare.
- **Sistema SAP** con accesso ADT (ABAP Development Tools).

## Setup

1. **Crea una cartella di progetto** e aprila nel terminale.
2. **Inizializza il progetto Node.js**:
   ```bash
   npm init -y
   ```
3. **Installa la libreria ADT**:
   ```bash
   npm install abap-adt-api
   ```
4. **Crea il file .env** per le credenziali:
   ```
   ADT_HOST=https://tuo_host.sap:44300
   ADT_USER=TUO_UTENTE_SAP
   ADT_PASS=TUA_PASSWORD_SAP
   ADT_CLIENT=TUO_CLIENT_SAP
   ```
5. **Crea lo script**: Crea un file chiamato `abap-tool.js` con il codice fornito.

## Struttura del Progetto

- `abap-tool.js`: Script principale con tutte le funzionalità di interazione con SAP
- `debug-tool.js`: Script opzionale per il debug da riga di comando
- `.env`: File di configurazione con le credenziali SAP
- File di calibrazione (opzionali):
  - `istruzioni_compiler.json`: Regole di sintassi e pattern obbligatori
  - `conoscenzaTabelle.json`: Dizionario dati di riferimento
  - `calibrazione campi corretti.json`: Regole specifiche per i campi

## Funzionalità Principali

### Compilazione di Codice (`compile`)

Controlla la sintassi di un file ABAP o CDS. Lo script rileva automaticamente il tipo di oggetto.

**Uso:**
```bash
node abap-tool.js compile <percorso_del_file>
```

**Esempi:**
```bash
# Compila un report ABAP
node abap-tool.js compile Z_TEST_INLINE_ADVANCED.abap

# Compila una CDS View
node abap-tool.js compile Z_TEST_CALIB_02.cds
```

### Creazione di Include (`create-include`)

Crea un nuovo include, lo aggiunge al report specificato e attiva entrambi gli oggetti.

**Uso:**
```bash
node abap-tool.js create-include <file_report.abap> <nome_nuovo_include>
```

**Esempio:**
```bash
node abap-tool.js create-include Z_TEST2.abap Z_TEST2_INCLUDE
```

### Download Codice Sorgente (`get-source`)

Scarica e mostra il codice sorgente di una BAPI o di un Function Module, conoscendo il suo gruppo funzioni.

**Uso:**
```bash
node abap-tool.js get-source <gruppo_funzioni> <nome_bapi_o_fm>
```

**Esempio:**
```bash
# Scarica il codice di BAPI_BANK_CREATE
node abap-tool.js get-source 1011 BAPI_BANK_CREATE
```

### Creazione di Oggetti (`create-object`)

Crea un nuovo oggetto ABAP nel pacchetto di sviluppo.

**Uso:**
```bash
node abap-tool.js create-object <tipo> <nome> "<descrizione>" [trasporto]
```

**Esempio:**
```bash
# Crea un nuovo report
node abap-tool.js create-object PROG/P Z_NUOVO_REPORT "Mio nuovo report"

# Crea una CDS View (richiede trasporto)
node abap-tool.js create-object DDLS/DF Z_MIA_CDS "Test CDS View" S4TK906329
```

### Salvataggio File (`save-file`)

Salva il contenuto di un file locale su un oggetto SAP esistente.

**Uso:**
```bash
node abap-tool.js save-file <file> [trasporto]
```

**Esempio:**
```bash
# Salva un file ABAP
node abap-tool.js save-file Z_MIO_REPORT.abap

# Salva una CDS View (richiede trasporto)
node abap-tool.js save-file Z_MIA_CDS.cds S4TK906329
```

### Attivazione Oggetti (`activate-file`)

Attiva un oggetto esistente basandosi sul suo file locale.

**Uso:**
```bash
node abap-tool.js activate-file <file>
```

**Esempio:**
```bash
node abap-tool.js activate-file Z_MIO_REPORT.abap
```

## Workflow per CDS View

Le CDS View richiedono un workflow specifico e l'uso obbligatorio della richiesta di trasporto:

1. **Creazione dell'Oggetto CDS**:
   ```bash
   node abap-tool.js create-object DDLS/DF Z_MIA_CDS "Test CDS View" S4TK906329
   ```

2. **Generazione del Codice Sorgente e Salvataggio Locale**:
   Creare il file `Z_MIA_CDS.cds` con il codice della CDS.

3. **Caricamento del Codice**:
   ```bash
   node abap-tool.js save-file Z_MIA_CDS.cds S4TK906329
   ```

4. **Attivazione**:
   ```bash
   node abap-tool.js activate-file Z_MIA_CDS.cds
   ```

## Funzionalità di Debug (Opzionale)

Per utilizzare le funzionalità di debug, è disponibile lo script `debug-tool.js` che permette di:

1. **Impostare breakpoint**:
   ```bash
   node debug-tool.js set-breakpoint <nome_report> <numero_riga>
   ```

2. **Mettersi in ascolto di sessioni di debug**:
   ```bash
   node debug-tool.js listen
   ```

## Esempio di Flusso di Lavoro Completo

1. **Genera il codice con Gemini** (opzionale):
   ```bash
   echo "scrivi un report abap che mostra tutti i voli da Roma" | gemini > Z_VOLI_ROMA.abap
   ```

2. **Compila il codice**:
   ```bash
   node abap-tool.js compile Z_VOLI_ROMA.abap
   ```

3. **Crea l'oggetto nel sistema SAP**:
   ```bash
   node abap-tool.js create-object PROG/P Z_VOLI_ROMA "Report voli da Roma"
   ```

4. **Salva il codice**:
   ```bash
   node abap-tool.js save-file Z_VOLI_ROMA.abap
   ```

5. **Attiva l'oggetto**:
   ```bash
   node abap-tool.js activate-file Z_VOLI_ROMA.abap
   ```

## Regole e Convenzioni di Codice

Il progetto segue specifiche regole di codifica ABAP:

1. **Lingua e Nomenclatura**: 
   - Commenti esclusivamente in italiano
   - Nomi di elementi in italiano, chiari e descrittivi

2. **Convenzioni di Prefissi**:
   - `p_` per parametri
   - `so_` per select-options
   - `lt_` per tabelle locali
   - `ls_` per strutture locali
   - `gv_` per variabili globali
   - `gc_` per costanti globali

3. **Struttura del Programma**:
   - Programma principale come contenitore per gli INCLUDE
   - INCLUDE separato per dati globali (`Z_NOME_PROGRAMMA_TOP`)
   - INCLUDE separati per logiche applicative

## Risoluzione Problemi

Se incontri problemi durante l'utilizzo dello strumento:

1. **Verifica le credenziali SAP** nel file `.env`
2. **Controlla la connessione** al sistema SAP
3. **Esamina attentamente i messaggi di errore** restituiti dallo script
4. **Assicurati che l'oggetto esista** nel sistema SAP prima di salvarlo o attivarlo

Per problemi con le CDS View, assicurati di:
- Usare sempre il trasporto corretto
- Seguire il workflow completo
- Verificare che le tabelle referenziate esistano

## Note Tecniche

- Lo strumento utilizza la libreria `abap-adt-api` per comunicare con il backend SAP
- Le credenziali vengono gestite tramite variabili d'ambiente per maggiore sicurezza
- La rilevazione automatica del tipo di oggetto avviene analizzando il contenuto del file
- Per le CDS View è sempre necessario specificare un numero di trasporto
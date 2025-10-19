Certamente\! Ecco il file `README.md` aggiornato con tutti i comandi finali e funzionanti che abbiamo sviluppato insieme.

Ho rimosso le sezioni `inspect-bapi` e `inspect-class` che non funzionavano a causa della configurazione del tuo sistema e ho aggiunto il nuovo comando `get-source` che abbiamo creato come soluzione.

-----

# Strumento da Riga di Comando per Sviluppo ABAP

Questo strumento permette di interagire con un sistema SAP direttamente dal terminale per eseguire operazioni comuni di sviluppo come compilare codice, creare oggetti e scaricare il codice sorgente di Function Module.

## Prerequisiti

  - **Node.js**: Necessario per eseguire lo script.
  - **Gemini CLI**: Consigliato per generare il codice ABAP da validare.

## Setup

1.  **Crea una cartella di progetto** e aprila nel terminale.
2.  **Inizializza il progetto Node.js**:
    ```bash
    npm init -y
    ```
3.  **Installa la libreria ADT**:
    ```bash
    npm install abap-adt-api
    ```
4.  **Crea lo script**: Crea un file chiamato `abap-tool.js` e incolla il codice finale che ti ho fornito.

## Configurazione

Prima di usare lo script, **devi modificare la sezione di configurazione** all'interno del file `abap-tool.js` con i dati del tuo sistema SAP:

```javascript
// --- CONFIGURAZIONE: MODIFICA QUESTI VALORI ---
const ADT_HOST = "https://tuo_host.sap:44300";
const ADT_USER = "TUO_UTENTE_SAP";
const ADT_PASS = "TUA_PASSWORD_SAP";
const ADT_CLIENT = "TUO_CLIENT_SAP";
const PARENT_PACKAGE = "Z_TUO_PACCHETTO";
// --- FINE CONFIGURAZIONE ---
```

## Utilizzo

Lo strumento si usa con il comando `node abap-tool.js` (o `node compile.js` se non lo hai rinominato) seguito da un comando specifico e le sue opzioni.

### `compile`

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

-----

### `create-include`

Crea un nuovo include, lo aggiunge al report specificato e attiva entrambi gli oggetti.

**Uso:**

```bash
node abap-tool.js create-include <file_report.abap> <nome_nuovo_include>
```

**Esempio:**

```bash
node abap-tool.js create-include Z_TEST2.abap Z_TEST2_INCLUDE
```

-----

### `get-source`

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

## Esempio di Flusso di Lavoro con Gemini CLI

1.  **Genera il codice con Gemini**:

    ```bash
    echo "scrivi un report abap chiamato Z_GEMINI_REPORT che mostra tutti i voli da Roma" | gemini > Z_GEMINI_REPORT.abap
    ```

2.  **Compila il codice generato**:

    ```bash
    node abap-tool.js compile Z_GEMINI_REPORT.abap
    ```
require('dotenv').config();
// abap-tool.js (versione 9.0 - Supporto per Trasporto opzionale)
const { ADTClient, createSSLConfig, session_types, isAdtError, objectPath } = require("abap-adt-api");
const fs = require('fs');
const path = require('path');
const util = require('util');

// --- CONFIGURAZIONE: I TUOI DATI SONO GIÀ QUI ---
const ADT_HOST = process.env.ADT_HOST;
const ADT_USER = process.env.ADT_USER;
const ADT_PASS = process.env.ADT_PASS;
const ADT_CLIENT = process.env.ADT_CLIENT;
const PARENT_PACKAGE = "Z_NM_PACCHETTO";
// --- FINE CONFIGURAZIONE ---

function printUsage() {
    console.log(`
Uso: node abap-tool.js <comando> [opzioni]

Comandi:
  compile <file>                        - Compila il codice ABAP o CDS.
  get-source <gruppo> <fm>                - Scarica il codice sorgente di un Function Module.
  create-object <tipo> <nome> "<desc>" [tr] - Crea un oggetto (puoi fornire un n. di trasporto opzionale).
  save-file <file> [tr]                 - Salva un file su SAP (puoi fornire un n. di trasporto opzionale).
  activate-file <file>                    - Attiva un oggetto.
    `);
}

function getObjectInfoFromFile(filePath) {
    const abapCode = fs.readFileSync(filePath, 'utf8');
    let objectName, objectUri, objectType;
    const reportMatch = abapCode.match(/REPORT\s+([a-zA-Z0-9_]+)\./i);
    const cdsMatch = abapCode.match(/DEFINE\s+VIEW\s+(?:ENTITY\s+)?([a-zA-Z0-9_]+)/i);

    if (reportMatch) {
        objectName = reportMatch[1].toUpperCase();
        objectType = "PROG/P";
        objectUri = `/sap/bc/adt/programs/programs/${objectName.toLowerCase()}`;
    } else if (cdsMatch) {
        objectName = cdsMatch[1].toUpperCase();
        objectType = "DDLS/DF";
        objectUri = `/sap/bc/adt/ddic/ddl/sources/${objectName.toLowerCase()}`;
    } else {
        throw new Error("Impossibile determinare il tipo di oggetto dal file.");
    }
    const sourceUri = `${objectUri}/source/main`;
    return { objectName, objectUri, sourceUri, abapCode, objectType };
}

async function handleSyntaxCheck(client, filePath) {
    const { objectName, objectUri, sourceUri, abapCode } = getObjectInfoFromFile(filePath);
    console.log(`Compilazione in corso per '${objectName}'...`);
    const results = await client.syntaxCheck(objectUri, sourceUri, abapCode);
    if (results.length === 0) {
        console.log("✅ Compilazione completata. Nessun errore di sintassi!");
    } else {
        console.error("❌ Trovati errori di sintassi:");
        results.forEach(e => console.log(`- Riga ${e.line}, Colonna ${e.offset}: [${e.severity}] ${e.text}`));
    }
}

async function handleGetSource(client, functionGroup, fmName) {
    console.log(`Recupero del codice sorgente per '${fmName.toUpperCase()}'...`);
    const fmUri = `/sap/bc/adt/functions/groups/${functionGroup.toLowerCase()}/fmodules/${fmName.toLowerCase()}`;
    const structure = await client.objectStructure(fmUri);
    const sourcePath = ADTClient.mainInclude(structure);
    if (!sourcePath) throw new Error("Impossibile determinare il percorso del codice sorgente.");
    console.log(`Trovato percorso del sorgente: ${sourcePath}\n`);
    const sourceCode = await client.getObjectSource(sourcePath);
    console.log("--- INIZIO CODICE SORGENTE ---");
    console.log(sourceCode);
    console.log("--- FINE CODICE SORGENTE ---");
}

async function handleCreateObject(client, objType, objName, description, transport) {
    console.log(`Creazione dell'oggetto '${objName}' di tipo '${objType}'...`);
    if (transport) {
        console.log(`  > Utilizzo della richiesta di trasporto: ${transport}`);
    }
    
    await client.createObject({
        objtype: objType, name: objName, parentName: PARENT_PACKAGE,
        description: description, parentPath: `/sap/bc/adt/packages/${PARENT_PACKAGE.toLowerCase()}`,
        transport: transport // Passiamo il TR
    });
    console.log("✅ Oggetto creato con successo in stato inattivo.");
    
    console.log(`Attivazione di '${objName}'...`);
    const newObjectUri = objectPath(objType, objName, PARENT_PACKAGE);
    const activationResult = await client.activate(objName, newObjectUri);
    if (activationResult.success) {
        console.log("✅ Oggetto attivato con successo!");
    } else {
        console.error("❌ Attivazione fallita. L'oggetto contiene errori.");
        activationResult.messages.forEach(m => console.log(` - ${m.shortText}`));
    }
}

async function handleActivateFile(client, filePath) {
    const { objectName, objectUri } = getObjectInfoFromFile(filePath);
    console.log(`Attivazione dell'oggetto '${objectName}' in corso...`);
    const activationResult = await client.activate(objectName, objectUri);
    if (activationResult.success) {
        console.log("✅ Oggetto attivato con successo!");
    } else {
        console.error("❌ Attivazione fallita. Controlla che non ci siano errori di sintassi.");
        activationResult.messages.forEach(m => console.log(` - [${m.type}] ${m.shortText}`));
    }
}

async function handleSaveFile(client, filePath, transport) {
    const { objectName, objectUri, sourceUri, abapCode } = getObjectInfoFromFile(filePath);
    console.log(`Salvataggio del codice per '${objectName}' sul sistema SAP...`);
     if (transport) {
        console.log(`  > Utilizzo della richiesta di trasporto: ${transport}`);
    }

    client.stateful = session_types.stateful;
    console.log("  - Acquisizione del lock sull'oggetto...");
    const lockHandle = await client.lock(objectUri);
    console.log(`  - Lock acquisito (${lockHandle.LOCK_HANDLE}). Invio del nuovo codice sorgente...`);
    await client.setObjectSource(sourceUri, abapCode, lockHandle.LOCK_HANDLE, transport); // Passiamo il TR
    console.log("  - Rilascio del lock...");
    await client.unLock(objectUri, lockHandle.LOCK_HANDLE);
    console.log("\n✅ Codice salvato con successo sul server.");
    console.log("ℹ️  L'oggetto è ora in stato INATTIVO. Usa 'activate-file' per attivarlo.");
}


async function main() {
    const args = process.argv.slice(2);
    const command = args[0];

    if (!command) {
        printUsage();
        return;
    }

    const client = new ADTClient(ADT_HOST, ADT_USER, ADT_PASS, ADT_CLIENT, "", createSSLConfig(true));
    try {
        switch (command) {
            case 'compile':
                if (!args[1]) throw new Error("Specifica un file da compilare.");
                await handleSyntaxCheck(client, args[1]);
                break;
            case 'get-source':
                if (!args[1] || !args[2]) throw new Error("Specifica Gruppo Funzioni e Function Module.");
                await handleGetSource(client, args[1], args[2]);
                break;
            case 'create-object':
                if (!args[1] || !args[2] || !args[3]) throw new Error("Uso: create-object <tipo> <nome> \"<descrizione>\" [trasporto]");
                await handleCreateObject(client, args[1].toUpperCase(), args[2].toUpperCase(), args[3], args[4]); // args[4] è il trasporto opzionale
                break;
            case 'save-file':
                if (!args[1]) throw new Error("Specifica un file da salvare.");
                await handleSaveFile(client, args[1], args[2]); // args[2] è il trasporto opzionale
                break;
            case 'activate-file':
                if (!args[1]) throw new Error("Specifica un file da attivare.");
                await handleActivateFile(client, args[1]);
                break;
            default:
                console.error(`\nComando '${command}' non riconosciuto.`);
                printUsage();
                break;
        }
    } catch (error) {
        console.error("\n❌ Si è verificato un errore:", error.message);
    } finally {
        if (client.isStateful) await client.dropSession();
    }
}

main();
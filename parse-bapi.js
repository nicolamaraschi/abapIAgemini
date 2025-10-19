// parse-bapi.js (versione 2.1 - Parsing Corretto per le Tabelle)
const { ADTClient, createSSLConfig } = require("abap-adt-api");
const util = require('util');

// --- CONFIGURAZIONE: I TUOI DATI SONO GIÀ QUI ---
require('dotenv').config();
const { AdtClient } = require("abap-adt-api");

const ADT_HOST = process.env.ADT_HOST;
const ADT_USER = process.env.ADT_USER;
const ADT_PASS = process.env.ADT_PASS;
const ADT_CLIENT = process.env.ADT_CLIENT;
// --- FINE CONFIGURAZIONE ---

/**
 * Analizza il codice sorgente di un Function Module per estrarre i parametri.
 * @param {string} sourceCode - Il codice sorgente ABAP.
 */
function parseFunctionModuleInterface(sourceCode) {
    console.log("\n--- Analisi dell'Interfaccia della BAPI ---");

    const sections = {
        IMPORTING: [],
        EXPORTING: [],
        CHANGING: [],
        TABLES: [],
        EXCEPTIONS: [],
    };

    const interfaceBlockMatch = sourceCode.match(/(FUNCTION[\s\S]*?)ENDFUNCTION/i);
    if (!interfaceBlockMatch) {
        console.log("Blocco FUNCTION...ENDFUNCTION non trovato.");
        return;
    }
    const interfaceBlock = interfaceBlockMatch[1];
    
    // Regex per catturare i blocchi di sezioni (IMPORTING, EXPORTING, etc.)
    const sectionRegex = /(IMPORTING|EXPORTING|CHANGING|TABLES|EXCEPTIONS)([\s\S]*?)(?=\."|\s*(?:IMPORTING|EXPORTING|CHANGING|TABLES|EXCEPTIONS|ENDFUNCTION))/gi;
    let match;

    while ((match = sectionRegex.exec(interfaceBlock)) !== null) {
        const sectionName = match[1].trim().toUpperCase();
        const paramsText = match[2];

        // Regex diverse per i diversi tipi di sezioni
        const paramRegex = /^\s*"?\s*(?:VALUE\()?(.*?)\)?\s+(?:TYPE|LIKE)\s+(.*?)(?:\s+DEFAULT.*|\s+OPTIONAL.*)?\s*$/gm;
        const tableRegex = /^\s*([A-Z0-9_]+)\s+(?:TYPE|LIKE)\s+(.*?)\s*$/gm; // Regex specifica per le tabelle
        const exceptionRegex = /^\s*([A-Z0-9_]+)\s*$/gm;

        let currentRegex;
        if (sectionName === 'TABLES') {
            currentRegex = tableRegex;
        } else if (sectionName === 'EXCEPTIONS') {
            currentRegex = exceptionRegex;
        } else {
            currentRegex = paramRegex;
        }
        
        let paramMatch;
        while ((paramMatch = currentRegex.exec(paramsText)) !== null) {
            // paramMatch[1] è il nome, paramMatch[2] è il tipo (se esiste)
            if (paramMatch[1]) {
                 sections[sectionName].push({ name: paramMatch[1].trim(), type: (paramMatch[2] || '').trim().replace(/\.$/, '') });
            }
        }
    }

    // Stampa i risultati
    let found = false;
    for (const section in sections) {
        if (sections[section].length > 0) {
            found = true;
            console.log(`\n  ${section}:`);
            sections[section].forEach(param => {
                const typePart = param.type ? `TYPE ${param.type}` : '';
                console.log(`    - ${param.name.padEnd(30)} ${typePart}`);
            });
        }
    }
    if (!found) console.log("Nessun parametro trovato nella firma della funzione.");
}


async function main() {
    const args = process.argv.slice(2);
    const functionGroup = args[0];
    const fmName = args[1];

    if (!functionGroup || !fmName) {
        console.log("\nUso: node parse-bapi.js <GRUPPO_FUNZIONI> <NOME_BAPI>\n");
        console.log("Esempio: node parse-bapi.js BUBA_3 BAPI_BUPA_CREATE_FROM_DATA");
        return;
    }

    const client = new ADTClient(ADT_HOST, ADT_USER, ADT_PASS, ADT_CLIENT, "", createSSLConfig(true));
    console.log(`Recupero del codice sorgente per '${fmName.toUpperCase()}'...`);

    try {
        const fmUri = `/sap/bc/adt/functions/groups/${functionGroup.toLowerCase()}/fmodules/${fmName.toLowerCase()}`;
        const structure = await client.objectStructure(fmUri);
        const sourcePath = ADTClient.mainInclude(structure);

        if (!sourcePath) throw new Error("Impossibile determinare il percorso del codice sorgente.");
        
        const sourceCode = await client.getObjectSource(sourcePath);
        
        parseFunctionModuleInterface(sourceCode);

    } catch (error) {
        console.error("\n❌ Si è verificato un errore critico. Dettagli:", util.inspect(error, { depth: null, colors: true }));
    }
}

main();
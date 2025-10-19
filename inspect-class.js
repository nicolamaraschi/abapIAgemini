// inspect-class.js (Versione Stabile con solo funzioni verificate)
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
 * Funzione ricorsiva per trovare tutti i metodi, anche quelli annidati,
 * basata sulla struttura dati confermata dal tuo log di debug.
 */
function findAllMethods(components) {
    let methods = [];
    if (!components) return methods;
    for (const component of components) {
        // Filtra per i tipi di oggetto che rappresentano metodi
        if (component["adtcore:type"] && (component["adtcore:type"].includes("METH") || component["adtcore:type"].includes("CLAS/O"))) {
            methods.push(component);
        }
        // "Scava" nei sotto-componenti se esistono
        if (component.components && component.components.length > 0) {
            methods = methods.concat(findAllMethods(component.components));
        }
    }
    return methods;
}

function printUsage() {
    console.log(`
Uso: node inspect-class.js <comando> <nome_classe>

Comandi Funzionanti:
  list-methods <nome_classe>        - Elenca i metodi della classe.
  get-class-source <nome_classe>    - Mostra il codice sorgente (definition + implementation) della classe.
    `);
}

async function handleListMethods(client, classUri, className) {
    const componentsResult = await client.classComponents(classUri);
    const allMethods = findAllMethods(componentsResult.components);
    if (allMethods.length === 0) {
        throw new Error("Nessun metodo trovato. La risposta del server, anche se valida, potrebbe essere incompleta.");
    }
    
    console.log(`\n--- Metodi Trovati in ${className.toUpperCase()} ---`);
    allMethods.forEach(method => {
        // Pulisce il nome del metodo in caso provenga da un'interfaccia (es. IF_SALV~METHOD)
        const cleanName = method["adtcore:name"].split('~').pop();
        console.log(`- ${cleanName} (${method.visibility || 'public'})`);
    });
}

async function handleGetClassSource(client, classUri, className) {
    const sourceUrl = `${classUri}/source/main`;
    console.log(`\nRecupero del codice sorgente per la classe: ${className.toUpperCase()} da ${sourceUrl}`);
    
    const sourceCode = await client.getObjectSource(sourceUrl);
    
    console.log("\n--- INIZIO CODICE SORGENTE CLASSE ---");
    console.log(sourceCode);
    console.log("--- FINE CODICE SORGENTE CLASSE ---");
}


async function main() {
    const args = process.argv.slice(2);
    const command = args[0];
    const className = args[1];

    if (!command || !className) {
        printUsage();
        return;
    }

    const client = new ADTClient(ADT_HOST, ADT_USER, ADT_PASS, ADT_CLIENT, "", createSSLConfig(true));
    
    try {
        const classUri = `/sap/bc/adt/oo/classes/${className.toLowerCase()}`;

        switch(command) {
            case 'list-methods':
                await handleListMethods(client, classUri, className);
                break;
            
            case 'get-class-source':
                await handleGetClassSource(client, classUri, className);
                break;
                
            default:
                console.error(`\nComando '${command}' non riconosciuto.`);
                printUsage();
                break;
        }
    } catch (error) {
        console.error("\n❌ Si è verificato un errore:", error.message);
    }
}

main();
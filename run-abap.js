// run-abap.js - Esegue una classe ABAP che implementa if_oo_adt_classrun
require('dotenv').config();
const { ADTClient, createSSLConfig } = require("abap-adt-api");

// --- CONFIGURAZIONE: I TUOI DATI SONO GIÀ QUI (ereditati da abap-tool.js) ---
const ADT_HOST = process.env.ADT_HOST;
const ADT_USER = process.env.ADT_USER;
const ADT_PASS = process.env.ADT_PASS;
const ADT_CLIENT = process.env.ADT_CLIENT;
// --- FINE CONFIGURAZIONE ---

function printUsage() {
    console.log(`
Uso: node run-abap.js <nome_classe>

Esegue una classe ABAP che implementa l'interfaccia 'if_oo_adt_classrun'
e stampa l'output della console.

Esempio:
  node run-abap.js ZAPIADT_TESTCASE_CONSOLE
    `);
}

async function handleRunClass(client, className) {
    console.log(`Esecuzione della classe '${className}' in corso...`);
    
    // Esegui la classe e ottieni l'output
    const output = await client.runClass(className);

    // Stampa l'output sul terminale
    console.log("\n--- Risultato del Programma ABAP ---");
    console.log(output);
    console.log("------------------------------------");
}

async function main() {
    const args = process.argv.slice(2);
    const className = args[0];

    if (!className) {
        printUsage();
        return;
    }

    // Le credenziali sono definite in cima al file
    const client = new ADTClient(ADT_HOST, ADT_USER, ADT_PASS, ADT_CLIENT, "", createSSLConfig(true));
    
    try {
        // 1. Esegui il login in modo esplicito
        await client.login();
        console.log("✅ Login al sistema SAP effettuato.");

        // 2. Esegui la classe
        await handleRunClass(client, className.toUpperCase());

    } catch (error) {
        console.error("\n❌ Si è verificato un errore:", error.message);
        if (error.response && error.response.body) {
            console.error("Dettagli dall'errore:", error.response.body);
        }
    } finally {
        // 3. Esegui il logout alla fine
        if (client.loggedin) {
            await client.logout();
            console.log("\n✅ Logout effettuato.");
        }
        console.log("Esecuzione terminata.");
    }
}
main();

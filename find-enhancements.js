// find-enhancements-debug.js (Versione per Debugger)
const { ADTClient, createSSLConfig } = require("abap-adt-api");
const util = require('util');

// --- CONFIGURAZIONE ---
require('dotenv').config();
const { AdtClient } = require("abap-adt-api");

const ADT_HOST = process.env.ADT_HOST;
const ADT_USER = process.env.ADT_USER;
const ADT_PASS = process.env.ADT_PASS;
const ADT_CLIENT = process.env.ADT_CLIENT;
// --- FINE CONFIGURAZIONE ---

async function main() {
    const objectType = 'ENHS';
    const searchPattern = 'Z*';

    const client = new ADTClient(ADT_HOST, ADT_USER, ADT_PASS, ADT_CLIENT, "", createSSLConfig(true));
    console.log(`Ricerca di oggetti di tipo '${objectType}' con pattern '${searchPattern}'...`);

    try {
        const options = {
            url: "/sap/bc/adt/repository/informationsystem/search",
            method: "GET",
            qs: {
                operation: "quickSearch",
                query: searchPattern,
                objectType: objectType.toUpperCase(),
                maxResults: 100,
                ris_request_type: "QUICK_SEARCH"
            },
            headers: { Accept: "application/*" }
        };

        // ****** METTI IL BREAKPOINT QUI SOTTO! ******
        debugger; // Questa riga ferma il debugger

        console.log("Sto per inviare la richiesta al server...");
        const response = await client.httpClient.request(options);

        // Se arriviamo qui, ha funzionato.
        console.log("Risposta ricevuta con successo!", response.body);

    } catch (error) {
        console.error("\n❌ Si è verificato un errore:", error.message);
        console.error(util.inspect(error, { depth: null, colors: true }));
    }
}

main();
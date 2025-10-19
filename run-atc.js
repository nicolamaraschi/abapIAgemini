// run-atc.js (versione Stabile - basata sulla tua logica funzionante)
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

async function main() {
    const objectName = process.argv[2];

    if (!objectName) {
        console.log("\nUso: node run-atc.js <nome_report_o_classe>\n");
        console.log("Esempio: node run-atc.js Z_TEST2");
        return;
    }

    const client = new ADTClient(ADT_HOST, ADT_USER, ADT_PASS, ADT_CLIENT, "", createSSLConfig(true));
    console.log(`Avvio del controllo ATC per l'oggetto '${objectName.toUpperCase()}'...`);

    try {
        console.log("Passo 1: Preparazione...");
        
        // Torniamo al metodo stabile: costruiamo l'URI manualmente.
        // Prima proviamo a vedere se è un report, poi se è una classe.
        let objectUri = `/sap/bc/adt/programs/programs/${objectName.toLowerCase()}`;
        try {
            await client.objectStructure(objectUri);
            console.log(`  > Oggetto trovato come Report. URI: ${objectUri}`);
        } catch (error) {
            // Se non è un report, proviamo a vedere se è una classe
            objectUri = `/sap/bc/adt/oo/classes/${objectName.toLowerCase()}`;
            // Facciamo un secondo controllo per essere sicuri che esista come classe
            await client.objectStructure(objectUri);
            console.log(`  > Oggetto trovato come Classe. URI: ${objectUri}`);
        }

        // Recuperiamo la variante di controllo ATC
        const customizing = await client.atcCustomizing();
        const variantEntry = customizing.properties.find(p => p.name === "systemCheckVariant");
        if (!variantEntry || !variantEntry.value) throw new Error("Impossibile trovare la variante ATC di sistema.");
        const variantName = variantEntry.value;
        console.log(`  > Utilizzo della variante ATC: ${variantName}`);
        
        console.log("\nPasso 2: Esecuzione della scansione ATC in corso...");
        const atcRun = await client.createAtcRun(variantName.toString(), objectUri);
        const runId = atcRun.id;
        console.log(`  > Scansione avviata con ID: ${runId}`);

        console.log("\nPasso 3: Recupero dei risultati...");
        const worklist = await client.atcWorklists(runId);

        if (!worklist.objects || worklist.objects.length === 0 || worklist.objects[0].findings.length === 0) {
            console.log("\n✅ Controllo ATC completato. Nessun problema trovato!");
            return;
        }

        const findings = worklist.objects[0].findings;
        console.error(`\n❌ Trovati ${findings.length} problemi ATC:`);
        findings.forEach(finding => {
            const location = finding.location.range.start;
            console.log(`- Priorità ${finding.priority} | Riga ${location.line}: ${finding.checkTitle}`);
            console.log(`  -> ${finding.messageTitle}`);
        });

    } catch (error) {
        console.error("\n❌ Si è verificato un errore durante il controllo ATC:", error.message);
    }
}

main();
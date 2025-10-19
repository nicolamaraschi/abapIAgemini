// inspect-ddic.js (versione 3.0 - Navigazione Robusta)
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
        console.log("\nUso: node inspect-ddic.js <nome_tabella_o_struttura>\n");
        console.log("Esempio per una tabella: node inspect-ddic.js SFLIGHT");
        console.log("Esempio per una struttura: node inspect-ddic.js BAPIRET2");
        return;
    }

    const client = new ADTClient(ADT_HOST, ADT_USER, ADT_PASS, ADT_CLIENT, "", createSSLConfig(true));
    console.log(`Ispezione dell'oggetto DDIC '${objectName.toUpperCase()}'...`);

    try {
        let structureInfo = await client.ddicElement(objectName.toUpperCase());
        let fields = structureInfo.children;
        const objectType = structureInfo.type === 'TABL/DT' ? 'Tabella' : 'Struttura';
        
        // CORREZIONE DEFINITIVA: Se ddicElement non restituisce i campi (come per le strutture)
        // usiamo nodeContents, che è il metodo di navigazione generico.
        if (fields.length === 0) {
            console.log("La struttura iniziale è vuota, tento di espandere i componenti tramite navigazione...");
            
            // Per le strutture, l'URI corretto per la navigazione è diverso da quello per ddicElement
            const navigationUri = `/sap/bc/adt/ddic/structures/${objectName.toLowerCase()}`;
            const components = await client.nodeContents("STRT/DS", objectName.toUpperCase(), undefined, navigationUri);
            
            // Adattiamo l'output di nodeContents a quello che ci serve
            fields = components.nodes.map(node => ({
                name: node.OBJECT_NAME,
                properties: {
                    elementProps: {
                        ddicIsKey: false, // Le strutture non hanno chiavi
                        ddicDataElement: node.TECH_NAME, // Spesso l'elemento dati è nel nome tecnico
                        ddicDataType: node.OBJECT_TYPE.split('/')[1], // Es. STRT/DTF -> DTF
                        ddicLength: 0 // Questa info non è disponibile qui, ma è un compromesso accettabile
                    }
                }
            }));
        }

        if (!fields || fields.length === 0) {
            throw new Error(`Impossibile recuperare i campi per l'oggetto '${objectName}'.`);
        }

        console.log(`\n--- Campi della ${objectType}: ${objectName.toUpperCase()} ---`);
        console.log("CHIAVE | NOME CAMPO".padEnd(30) + "| ELEMENTO DATI".padEnd(30) + "| TIPO");
        console.log("-".repeat(80));

        fields.forEach(field => {
            const props = field.properties.elementProps;
            if (props) {
                const isKey = props.ddicIsKey ? '  ✅   ' : '       ';
                const fieldName = field.name.padEnd(23);
                const dataElement = (props.ddicDataElement || '').padEnd(28);
                const typeInfo = props.ddicDataType;
                console.log(`${isKey}| ${fieldName}| ${dataElement}| ${typeInfo}`);
            }
        });

    } catch (error) {
        console.error("\n❌ Si è verificato un errore:", error.message);
    }
}

main();
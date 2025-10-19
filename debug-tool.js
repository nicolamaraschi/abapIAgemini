require('dotenv').config();
// debug-tool.js (Debugger ABAP da Riga di Comando)
const { ADTClient, createSSLConfig } = require("abap-adt-api");
const util = require('util');
const readline = require('readline');

// --- CONFIGURAZIONE: I TUOI DATI SONO GIÀ QUI ---
const ADT_HOST = process.env.ADT_HOST;
const ADT_USER = process.env.ADT_USER;
const ADT_PASS = process.env.ADT_PASS;
const ADT_CLIENT = process.env.ADT_CLIENT;

// Questi ID sono necessari per il protocollo di debug.
// Puoi lasciarli così, verranno generati casualmente se non presenti.
const TERMINAL_ID = "GEMINI-CLI-TERMINAL";
const IDE_ID = "GEMINI-CLI-IDE";
// --- FINE CONFIGURAZIONE ---

// Funzione per l'interfaccia interattiva
const rl = readline.createInterface({
  input: process.stdin,
  output: process.stdout
});

const ask = (query) => new Promise(resolve => rl.question(query, resolve));


async function handleSetBreakpoint(client, reportName, lineNumber) {
    const reportUri = `/sap/bc/adt/programs/programs/${reportName.toLowerCase()}/source/main#start=${lineNumber}`;
    console.log(`Impostazione del breakpoint per ${reportName} alla riga ${lineNumber}...`);

    // La funzione per impostare i breakpoint si trova in debugger.ts
    //
    const result = await client.debuggerSetBreakpoints(
        "user", // Modalità di debug
        TERMINAL_ID,
        IDE_ID,
        "gemini-cli-client", // Un ID client a nostra scelta
        [reportUri], // Array di URI dove impostare i breakpoint
        client.username.toUpperCase()
    );

    if (result && result.length > 0 && result[0].uri) {
        console.log("✅ Breakpoint impostato con successo!");
    } else {
        console.error("❌ Errore durante l'impostazione del breakpoint. Risposta del server:", result);
    }
}

async function handleListen(client) {
    console.log("▶️  Inizio ascolto per sessioni di debug... (questo comando rimarrà in attesa)");
    console.log("   1. Vai nella SAP GUI.");
    console.log("   2. Esegui il programma per cui hai impostato il breakpoint.");
    console.log("   3. Attendi che il debugger si attivi qui nel terminale.");

    // La funzione per mettersi in ascolto si trova in debugger.ts
    //
    const debuggee = await client.debuggerListen(
        "user",
        TERMINAL_ID,
        IDE_ID,
        client.username.toUpperCase()
    );

    if (!debuggee || typeof debuggee.DEBUGGEE_ID === 'undefined') {
        console.error("\n❌ Ascolto terminato senza aver agganciato un processo di debug.");
        return;
    }
    
    console.log(`\n🔴 BREAKPOINT RAGGIUNTO!`);
    console.log(`   - Oggetto: ${debuggee.NAME} (Riga: ${debuggee.LINE_CURR})`);
    
    // Ci agganciamo al processo di debug
    await client.debuggerAttach("user", debuggee.DEBUGGEE_ID, client.username.toUpperCase());

    // Inizia la sessione interattiva
    let inDebug = true;
    while (inDebug) {
        const command = await ask('DEBUG> ');
        switch (command.toLowerCase()) {
            case 'vars':
                const vars = await client.debuggerVariables([]);
                console.log(vars.map(v => `${v.NAME} = ${v.VALUE}`).join('\n'));
                break;
            case 'stack':
                const stack = await client.debuggerStackTrace();
                console.log(stack.stack.map(s => `Lvl ${s.stackPosition}: ${s.programName} - ${s.eventName}`).join('\n'));
                break;
            case 'so': // Step Over
                await client.debuggerStep('stepOver');
                console.log("Stepped over.");
                break;
            case 'co': // Continue
                await client.debuggerStep('stepContinue');
                console.log("Continuing execution...");
                break;
            case 'quit':
                inDebug = false;
                await client.debuggerStep('terminateDebuggee');
                console.log("Sessione di debug terminata.");
                break;
            default:
                console.log("Comandi disponibili: vars, stack, so (step over), co (continue), quit");
                break;
        }
    }
}


async function main() {
    const args = process.argv.slice(2);
    const command = args[0];

    const client = new ADTClient(ADT_HOST, ADT_USER, ADT_PASS, ADT_CLIENT, "", createSSLConfig(true));

    try {
        switch (command) {
            case 'set-breakpoint':
                if (!args[1] || !args[2]) throw new Error("Uso: set-breakpoint <nome_report> <numero_riga>");
                await handleSetBreakpoint(client, args[1].toUpperCase(), parseInt(args[2], 10));
                break;
            case 'listen':
                await handleListen(client);
                break;
            default:
                console.log(`
Uso: node debug-tool.js <comando> [opzioni]

Comandi:
  set-breakpoint <nome_report> <riga>   Imposta un breakpoint in un report.
  listen                                Si mette in ascolto per una sessione di debug.
                `);
                break;
        }
    } catch (error) {
        console.error("\n❌ Si è verificato un errore:", error.message);
        console.error(util.inspect(error, { depth: null }));
    } finally {
        rl.close();
    }
}

main();
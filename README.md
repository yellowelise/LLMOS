# LLMOS

**Qwen2.5 0.5B e Gemma 4 E4B sono pronti per la chat offline al primo avvio.** LLMOS porta sul tuo PC un ambiente Debian con una console in italiano. Puoi avviarlo da USB, scaricare altri modelli da Hugging Face in base al tuo hardware o aprire un agente di coding direttamente nella cartella del progetto.

`R2.6.0` · `Debian Live 13.8` · `x86-64` · `BIOS e UEFI` · `CPU e NVIDIA CUDA`

> [!WARNING]
> **LLMOS è un progetto sperimentale. Puoi cancellare definitivamente un intero disco, inclusi il sistema operativo e tutti i tuoi dati.** Scrivere l’immagine sul dispositivo sbagliato, scegliere il partizionamento guidato dell’intero disco o formattare la partizione sbagliata può cancellare un HDD, un SSD o una chiavetta. Prima di procedere, verifica di avere una copia recuperabile dei dati su un altro supporto. Se hai dubbi su quale disco o partizione scegliere, annulla. Per la prima prova puoi avviare la ISO in una macchina virtuale con il solo lettore ottico virtuale.
>
> Nei limiti consentiti dalla legge, l’autore declina ogni responsabilità per perdita di dati o altri danni derivanti da usi impropri del progetto, errori di partizionamento o installazione sul dispositivo sbagliato.

[Costruisci la ISO](#ricostruire-la-iso) · [Prova la live](#primo-avvio) · [Scegli il motore](#scelta-del-motore) · [Prepara il dual boot](#installazione-accanto-a-windows-o-linux) · [Consulta i collaudi](#collaudo-r2)

[![Avvio UEFI di LLMOS R2.5 con le opzioni Console AI, Live NVIDIA e installazione](branding/avvio.png)](branding/avvio.png)

## Cosa puoi fare con LLMOS

### Browser nella R2.6.0

Dal menu principale scegli **2 · Apri browser** per avviare Firefox ESR in italiano. La sessione grafica usa JWM e si apre solo su richiesta. Per navigare sul web collega il PC alla rete. Dalla voce **Rete** della console puoi configurare il Wi-Fi prima di aprire Firefox.

Scegli **Apri console LLMOS** nella barra in basso per aprire la chat accanto al browser. Per portare un testo da Firefox alla chat, copialo con **Ctrl+C**, passa alla console con **Alt+Tab** e incollalo con **Maiusc+Ins**. Il pulsante **Firefox** apre un’altra finestra. **Torna alla console** chiude l’intera sessione grafica, comprese le chat aperte al suo interno, e riporta al menu testuale. Sulla live il profilo del browser è temporaneo come gli altri file nella home.

### Chat offline nella R2.5.6

Nelle chat sulla console Linux, anche in QEMU, premi **PagSu** per rileggere una risposta lunga. Usa **PagSu** e **PagGiù** per scorrere e **Esc** per tornare al messaggio corrente. Puoi rileggere le righe precedenti anche durante la generazione.

La chat offline usa llama.cpp b12864. In **Chat locale → llama.cpp** puoi scegliere fra tre Qwen e cinque Gemma 4. Qwen2.5 0.5B e Gemma 4 E4B funzionano offline già al primo avvio. Il menu mostra prima i modelli **Pronto offline**, poi quelli **Da scaricare** con la dimensione dei pesi. Lo stato si aggiorna quando riapri il menu dopo un download o il collegamento di una cartella condivisa.

La console mostra un menu alla volta. La schermata principale indica il progetto attivo e la voce **Hardware** lascia visibili i risultati finché premi Invio.

[![Menu principale della R2.5 con il progetto «quaderno» selezionato](branding/r2.5-console.png)](branding/r2.5-console.png)

In chat, quando invii un messaggio, lo schermo si ridisegna. Sotto **Tu** resta la domanda e sotto **Assistente** compare la risposta. Il modello conserva il contesto dei turni precedenti. Nelle chat con LocalAI, con i provider remoti e con i motori Python, usa `/nuova` per azzerare la conversazione o `/esci` per uscire. Con llama.cpp usa Ctrl+C per interrompere.

Su un sistema installato puoi aggiornare alla **console 2.6.0**. Se usi un binario llama.cpp compilato per CUDA, esegui di nuovo `sudo llmos-setup cuda` dopo l’aggiornamento per usare il motore aggiornato anche su GPU. [Aggiornare la console](#aggiornamenti)

### Novità della R2.4

- **Unsloth da USB.** La stessa ISO offre due profili nei menu BIOS e UEFI. Scegli **LLMOS Live / Console AI** per la chat offline con llama.cpp e Gemma 4 E4B, oppure **LLMOS Live NVIDIA / Unsloth e CUDA** per usare una GPU NVIDIA compatibile. Il profilo NVIDIA include il driver. Il primo avvio di Unsloth richiede Internet per scaricare il runtime e i pesi. [Prima chat con Unsloth](#prima-chat-con-unsloth)
- **Scelta dei pesi.** In **Chat locale → Unsloth Inference** puoi provare il Qwen proposto a 4 bit, scegliere una revisione dal catalogo Hugging Face o aprire un adattatore LoRA locale con il suo modello base.
- **Ritorno al menu da llama.cpp.** Quando esci dalla chat, la console ripristina le impostazioni del terminale. Puoi tornare a digitare e vedere i caratteri inseriti anche dopo un’interruzione con Ctrl+C.

### Funzioni della console

| Se vuoi… | Cosa trovi |
| --- | --- |
| **Chattare offline** | llama.cpp, Qwen2.5 0.5B Q4_K_M e Gemma 4 E4B QAT Q4_0 sono già nella live. Puoi fare la prima domanda anche su un PC con sola CPU e rete scollegata. |
| **Sfruttare il tuo hardware** | La console legge RAM e VRAM libere e suggerisce una taglia del catalogo integrato. Su NVIDIA compatibili puoi usare Unsloth dalla live USB o compilare llama.cpp con CUDA sul sistema installato. |
| **Esplorare Hugging Face dal terminale** | Imposti famiglia, taglia, lingua e ordinamento, poi scegli modello e variante da elenchi numerati. Per i GGUF puoi filtrare anche per quantizzazione e dimensione del file. |
| **Cambiare motore** | Lo stesso menu offre llama.cpp, AirLLM, LocalAI, TensorRT-LLM, ExLlamaV3 e Unsloth Inference. I cinque motori opzionali si preparano al primo utilizzo e hanno requisiti diversi. |
| **Usare un servizio remoto** | Apri una chat su OpenRouter, Regolo.ai o OpenAI con la tua chiave. Per Codex CLI puoi accedere con un account ChatGPT abilitato tramite codice dispositivo. |
| **Scrivere codice e portarlo con te** | OpenCode, Codex, Claude Code, Gemini CLI e la shell si aprono nel progetto scelto. Il volume USB exFAT conserva i file ed è leggibile anche da Windows e Linux. |
| **Lavorare su Debian da console** | APT, systemd, Ethernet e Wi-Fi con NetworkManager, caratteri Terminus 16×32 e menu in italiano. Con `llmos-update` gestisci aggiornamenti di sistema, client, console e motori opzionali. |
| **Scegliere come avviarlo** | Provalo in VM, portalo su USB o installalo accanto a Windows o Linux con partizionamento manuale. Menu BIOS/UEFI e installazione hanno una grafica dedicata. |

## Primo avvio

**Prima prova in VM.** Dopo aver [costruito la ISO](#ricostruire-la-iso), su un host con QEMU installato puoi avviare la console con 10 GiB di RAM e la rete virtuale attiva per provare Firefox. Per la chat offline seleziona **LLMOS Live / Console AI → Chat locale → llama.cpp**, poi una delle prime due voci contrassegnate **Pronto offline**.

```sh
qemu-system-x86_64 -m 10240 -smp 2 -nic user,model=virtio-net-pci -boot d -cdrom dist/LLMOS-13.8-r2.6.0-live-amd64.iso
```

Questa conversazione è stata catturata nella live R2.5 avviata in QEMU con la rete scollegata. La risposta arriva dal Qwen incluso in quella versione.

[![Chat offline con llama.cpp e Qwen 0.5B: alla domanda su come tradurre «buonanotte» in inglese, il modello risponde «Goodnight.»](branding/r2.5-chat-offline.png)](branding/r2.5-chat-offline.png)

Su Windows puoi scrivere la ISO con Rufus. Seleziona una chiavetta da almeno 16 GB che puoi cancellare, scegli la ISO e, se richiesto, usa la modalità immagine DD. Al riavvio seleziona la chiavetta dal menu di boot del PC. In una macchina virtuale puoi montare direttamente la ISO come lettore ottico.

1. Verifica la ISO usando il file SHA-256 in `dist/`. Su Windows usa `Get-FileHash .\dist\LLMOS-13.8-r2.6.0-live-amd64.iso`. Su Linux esegui `sha256sum -c LLMOS-13.8-r2.6.0-live-amd64.iso.sha256` dalla directory `dist`.
2. Collega la ISO a una VM oppure scrivila come immagine disco su una chiavetta da almeno 16 GB. La scrittura sostituisce il contenuto della chiavetta.
3. Dal menu firmware avvia il supporto. **LLMOS Live / Console AI** apre l'ambiente temporaneo. Seleziona **Chat locale → llama.cpp** e poi **Gemma 4 E4B**. Per tornare alla shell premi Invio nel menu. Digita `llmos` per riaprirlo.
4. **Rete** apre `nmtui` per Ethernet e Wi-Fi. La disponibilità del Wi-Fi dipende dal driver e dal firmware della scheda. Per controllare la connessione usa `nmcli device status`. Per aggiornare il sistema installato usa `sudo apt update && sudo apt upgrade`.

## Chiavetta e progetti

L’immagine R2 contiene già una partizione **LLMOSDATA** da 2 GiB, formattata in exFAT e leggibile da Windows e Linux. Scrivi la ISO come immagine disco completa. Copiare il file ISO sulla chiavetta o avviarlo con un gestore multiboot non espone la partizione inclusa. In una VM collega l’immagine come **disco USB scrivibile** per usare i progetti. Il lettore CD virtuale serve per provare la live in sola lettura.

Scegli **Scegli o crea progetto → Crea progetto**. OpenCode, Codex, Claude Code, Gemini CLI e la shell aperta dal menu lavorano nella cartella scelta. Dopo aver spento LLMOS troverai gli stessi file su un altro computer in `LLMOSDATA/Progetti/<nome>`. Sul sistema installato, se la chiavetta è scollegata, i progetti vanno in `~/Progetti`. In live l’uso di una cartella temporanea richiede conferma. Il volume exFAT è adatto a codice e documenti condivisi. Per ambienti virtuali, link simbolici e file con permessi Unix usa il filesystem Linux. La scrittura di una nuova immagine **cancella anche LLMOSDATA**. Copia prima i progetti su un altro disco.

Dalla R2.1 la console usa la variante Terminus 16×32 che include i mezzi blocchi `▀` e `▄` del logo e del bordo di OpenCode. Su una live R2 già avviata puoi correggere la sessione dalla shell con `sudo setfont -C /dev/tty1 /usr/share/consolefonts/Vietnamese-Terminus32x16.psf.gz`. Alla riaccensione la live usa il font della sua immagine. Sul sistema installato il pacchetto console 2.0.1 applica la correzione anche agli avvii successivi.

### Apri il progetto con un modello locale

Questa voce è disponibile nella console 2.3.0. Su un sistema già installato puoi applicare il [pacchetto di aggiornamento](#aggiornamenti). Per includerla in una nuova chiavetta, [ricostruisci la ISO](#ricostruire-la-iso) dai sorgenti aggiornati.

1. Nel menu scegli **Apri il progetto con un modello locale**, oppure esegui `llmos opencode-locale` dalla shell. Seleziona la cartella del progetto e un GGUF Instruct adatto al codice. Puoi usare un file già presente su disco. OpenCode usa un contesto di 16 384 token, quindi richiede più memoria rispetto alle stime per la chat a 2048 token.
2. Al primo utilizzo prepara LocalAI, il backend llama-cpp e i pesi con Internet disponibile. Per riutilizzarli offline dopo un riavvio della live, conserva il motore su un filesystem Linux persistente tramite `XDG_DATA_HOME` e il GGUF su un volume accessibile. Riapri la console con gli stessi percorsi.
3. LLMOS avvia il server su `127.0.0.1` e apre OpenCode nel progetto con il modello scelto. Per una prima prova, allega un piccolo file del progetto con `@nomefile` e chiedi «Spiegami questa funzione». La capacità di usare strumenti e modificare file dipende dal modello.

Con `/exit` chiudi OpenCode e torni alla scelta del progetto. Puoi riaprire il client o cambiare cartella usando il server già avviato. **Arresta il server** oppure Invio libera le risorse di LocalAI. La configurazione vale per questa sessione. La voce **OpenCode** apre il client con le tue impostazioni abituali.

## Installazione accanto a Windows o Linux

Salva i dati importanti. Su un PC con BitLocker conserva la chiave di ripristino prima di cambiare partizioni o ordine di avvio. Dal sistema principale riduci il suo volume e lascia spazio **non allocato**. Come riferimento, predisponi almeno 24 GiB per sistema e modelli, di più per il toolkit CUDA e modelli grandi.

Avvia la USB nella stessa modalità firmware del sistema principale. Scegli **Installa LLMOS / Partizionamento manuale**. Nel programma di installazione seleziona **Manuale**, crea una partizione ext4 nello spazio libero, montala su `/` e abilita la formattazione soltanto per la nuova partizione. In UEFI assegna la ESP esistente a `/boot/efi` e lasciala senza formattazione. Se ospita già un altro Debian con la stessa directory `EFI/debian`, usa una ESP separata per LLMOS su un secondo disco per mantenere entrambi i caricatori indipendenti. In modalità BIOS GRUB installa il proprio codice di avvio sul disco scelto.

Controlla nel riepilogo disco, partizioni da formattare e punti di mount prima della conferma. Dopo il riavvio entra con l'utente creato. GRUB usa os-prober per i sistemi rilevabili. Su UEFI le voci firmware esistenti sono un'altra via per avviare il sistema principale. [Manuale di installazione Debian](https://www.debian.org/releases/trixie/amd64/)

## Modelli locali

`llmos hardware` legge RAM disponibile e, se il driver è attivo, VRAM libera con `nvidia-smi`. La console consiglia il modello più grande del catalogo compatibile con la stima, privilegiando la GPU quando il motore CUDA è installato. Le soglie includono margine per un contesto di 2048 token e sono indicative. Si può scegliere un altro modello o aprire un GGUF compatibile con llama.cpp b12864.

| Modello GGUF | Pesi | RAM libera stimata su CPU | VRAM libera stimata su CUDA |
| --- | ---: | ---: | ---: |
| Qwen2.5 0.5B Q4_K_M, incluso | 398 MB | 0,9 GiB | 0,9 GiB |
| Qwen2.5 3B Q4_K_M | 1,93 GB | 3,5 GiB | 3,1 GiB |
| Qwen2.5 7B Q4_K_M | 4,68 GB | 7 GiB | 6,1 GiB |
| Gemma 4 E2B QAT Q4_0 | 3,35 GB | 5 GiB | 4,5 GiB |
| Gemma 4 E4B QAT Q4_0, incluso | 5,15 GB | 7,5 GiB | 6,5 GiB |
| Gemma 4 12B QAT Q4_0 | 6,98 GB | 10 GiB | 8,5 GiB |
| Gemma 4 26B-A4B QAT Q4_0 | 14,44 GB | 18 GiB | 16,5 GiB |
| Gemma 4 31B QAT Q4_0 | 17,65 GB | 22 GiB | 20,5 GiB |

I preset Gemma 4 usano i GGUF instruction-tuned ufficiali di Google per la chat testuale. La console riconosce i file del catalogo presenti nella cache o nelle condivisioni montate dal nome e dalla dimensione. Per i modelli mancanti propone il download dalla revisione fissata su Hugging Face, controlla lo spazio e verifica SHA-256 prima di renderli disponibili. Il percorso predefinito è `~/.local/share/llmos/models`. In live i dati di sessione si perdono al riavvio. Per conservare i pesi su un volume già montato e scrivibile usa per esempio `LLMOS_MODEL_DIR=/mnt/modelli llmos`. Il Qwen 0.5B incluso usa la quantizzazione di bartowski. Gemma 4 E4B è distribuito da Google DeepMind con licenza Apache 2.0. [GGUF ufficiale di E4B](https://huggingface.co/google/gemma-4-E4B-it-qat-q4_0-gguf) [GGUF di Qwen 0.5B](https://huggingface.co/bartowski/Qwen2.5-0.5B-Instruct-GGUF) · [llama.cpp](https://github.com/ggml-org/llama.cpp)

### Scelta del motore

| Scegli il motore di inferenza | Scegli il modello per la memoria disponibile |
| :---: | :---: |
| [![I sei motori locali, da llama.cpp a Unsloth Inference](branding/r2.5-motori.png)](branding/r2.5-motori.png) | [![Con 3,4 GiB di RAM libera, LLMOS consiglia il Qwen 0.5B già presente nella live](branding/r2.5-modelli.png)](branding/r2.5-modelli.png) |

Da **Chat locale** (oppure `llmos locale`) scegli il motore, poi **Cerca su Hugging Face**. Seleziona **Mostra risultati** per vedere subito i modelli pubblici. Per affinare la ricerca, scegli per numero famiglia, numero massimo di parametri, lingua dichiarata e ordinamento. La parola chiave libera è facoltativa. I filtri usano i metadati pubblicati dagli autori. [API del catalogo Hugging Face](https://huggingface.co/docs/hub/en/api)

Con **llama.cpp** e **LocalAI** puoi anche impostare la quantizzazione e la dimensione massima del singolo GGUF. Questi due filtri si applicano alla lista dei file del repository selezionato. LLMOS mostra la dimensione prima del download e verifica SHA-256. La voce **GGUF disponibili offline** elenca i modelli a file singolo nella cache locale e nelle condivisioni QEMU montate con 9p o virtiofs, anche in sola lettura. Cerca i file nella radice di ogni condivisione e nelle sottocartelle di `hub`. Se la condivisione è montata direttamente su una cartella chiamata `hub`, ne esplora anche le sottocartelle. I download continuano a usare la cache indicata sopra. Con **ExLlamaV3** scegli il ramo dei pesi da una lista numerata. Con **AirLLM**, **TensorRT-LLM** e **Unsloth Inference** scegli il checkpoint e confermi l’avvio. Il motore deve supportare l’architettura scelta.

Per esempio, per trovare un piccolo Qwen quantizzato scegli **Famiglia → Qwen**, **Numero di parametri → Fino a 1B**, **Quantizzazione dei file → Q4_K_M**, poi **Mostra risultati**. Seleziona un repository e il file con il suo numero. Puoi cambiare pagina o tornare ai filtri prima di scaricare. I modelli predefiniti, le stime hardware del catalogo GGUF incluso e l’inserimento manuale rimangono disponibili.

<details>
<summary>Vedi il catalogo Hugging Face nella console</summary>

[![Catalogo Hugging Face nella console di LLMOS](branding/catalogo-hugging-face.png)](branding/catalogo-hugging-face.png)

</details>

| Motore | Modelli e avvio |
| --- | --- |
| llama.cpp | GGUF. La versione CPU, Qwen2.5 0.5B e Gemma 4 E4B sono nella ISO. Per NVIDIA usa la procedura CUDA qui sotto. |
| AirLLM | Checkpoint Hugging Face. Carica un livello per volta e conserva gli shard su disco. LLMOS prepara PyTorch per CUDA se rileva NVIDIA, oppure la versione CPU. Il primo avvio prepara PyTorch e richiede spazio anche per gli shard. |
| LocalAI | Server locale su `127.0.0.1` con endpoint compatibile OpenAI. Usa lo stesso GGUF della console. La prima esecuzione scarica LocalAI e il backend llama-cpp scelto dal suo catalogo per l’hardware rilevato. |
| TensorRT-LLM | Modelli compatibili con NVIDIA LLM API. La console prepara Docker e NVIDIA Container Toolkit sul sistema installato, quindi avvia il container ufficiale 1.3.0. Il solo download amd64 è circa 17,6 GB, oltre allo spazio per l’estrazione e i pesi. Occorrono GPU e driver supportati dalla release. |
| ExLlamaV3 | Pesi EXL3, GPU NVIDIA, PyTorch 2.8 e wheel CUDA 12.8. La scelta predefinita usa Qwen3 0.6B a 4 bit per peso. Puoi indicare una diversa revisione del repository. |
| Unsloth Inference | Chat su GPU NVIDIA con checkpoint Transformers o adattatori LoRA compatibili. Il modello proposto è Qwen2.5-0.5B-Instruct a 4 bit. |

Per i motori opzionali usa preferibilmente il sistema installato. Qui le installazioni utente rimangono in `~/.local/share/llmos` e i download Hugging Face nella cache dell’utente. Le credenziali dei client restano nella home Linux. Apri solo modelli di cui conosci l’origine, in particolare con AirLLM, che supporta codice personalizzato del repository. [AirLLM](https://github.com/lyogavin/airllm) · [LocalAI](https://localai.io/) · [TensorRT-LLM](https://github.com/NVIDIA/TensorRT-LLM) · [GPU supportate da NVIDIA](https://nvidia.github.io/TensorRT-LLM/supported-hardware.html) · [ExLlamaV3](https://github.com/turboderp-org/exllamav3)

#### Prima chat con Unsloth

1. Avvia la USB e scegli **LLMOS Live NVIDIA / Unsloth e CUDA**. Il profilo carica il driver NVIDIA open 620.70.10 per GPU compatibili (Turing e successive). Apri la shell ed esegui `nvidia-smi -L`. Dovresti vedere il nome della GPU. Se la scheda non compare, controlla anche lo stato di Secure Boot. I moduli della live sono firmati con una chiave di build che il PC potrebbe non riconoscere.
2. Scegli dove conservare runtime e pesi. In live, il comando `llmos` usa per impostazione predefinita la RAM e i download si perdono al riavvio. Se hai già montato un volume Linux scrivibile in `/mnt/ai`, avvia invece `XDG_DATA_HOME=/mnt/ai/dati XDG_CACHE_HOME=/mnt/ai/cache HF_HOME=/mnt/ai/hf llmos`. Usa gli stessi percorsi nelle sessioni successive. Nella prova il runtime ha occupato circa 7,6 GiB e i pesi del modello proposto 457 MB. Prevedi spazio anche per i file temporanei.
3. Scegli **Chat locale → Unsloth Inference → Usa il modello proposto** e conferma l’installazione. Al primo avvio servono una connessione Internet e un driver compatibile con PyTorch CUDA 12.8. Quando compare `tu ›`, scrivi la prima domanda.

La chat conserva la conversazione in un contesto di 2048 token, con 192 token riservati alla risposta. Digita `/nuova` per ricominciare quando il contesto è pieno o `/esci` per tornare al menu. [Inferenza nativa Unsloth](https://unsloth.ai/docs/basics/inference-and-deployment/unsloth-inference)

### Usare un GGUF tramite API locale

Da **Chat locale → LocalAI**, seleziona uno dei GGUF inclusi e conferma il download del motore al primo avvio. Quando compare il prompt della chat, lascia la sessione aperta. La riga `LocalAI` mostra l’URL di base, completo di porta e di `/v1`. Puoi usarlo da un secondo terminale sullo stesso PC con un client compatibile con le Chat Completions. Il nome del modello da indicare al client è `llmos`, qualunque GGUF tu abbia selezionato.

Per inviare la prima richiesta, esegui questi comandi in Bash e incolla l’URL mostrato dalla console quando richiesto.

```bash
read -r -p 'URL LocalAI (incluso /v1): ' base
curl --fail-with-body "${base%/}/chat/completions" \
  -H 'Content-Type: application/json' \
  -d '{"model":"llmos","messages":[{"role":"user","content":"Quanto fa 2 + 2?"}]}'
```

Trovi la risposta nel campo `choices[0].message.content`. Quando esci dalla chat LLMOS, la console arresta il server. Alla sessione successiva controlla di nuovo l’URL perché la porta può cambiare.

### Accelerazione NVIDIA

Sul sistema installato, con Internet disponibile, esegui `sudo llmos-setup cuda`. Il comando installa intestazioni del kernel, driver DKMS e toolkit Debian, quindi compila il backend per la GPU presente. Se richiede il riavvio, riavvia e ripeti il comando. Con Secure Boot e modulo DKMS bloccato, importa la chiave pubblica generata da DKMS con `sudo mokutil --import /var/lib/dkms/mok.pub`, completa la registrazione nel menu MOK al riavvio e verifica `nvidia-smi`. La compatibilità dipende dalla generazione della GPU e dal driver/toolkit disponibili in Debian 13. Con driver e toolkit compatibili già configurati si può adattare la compilazione in `llmos-setup`. [Driver Debian](https://wiki.debian.org/NvidiaGraphicsDrivers) · [Build CUDA di llama.cpp](https://github.com/ggml-org/llama.cpp/blob/b12864/docs/build.md)

### Provider remoti e Codex

Scegli **OpenRouter**, **Regolo.ai** oppure **OpenAI** e inserisci l'ID di un modello abilitato alle Chat Completions nel tuo account. La conversazione viene inviata solo al provider scelto. La chiave viene letta senza eco per la sessione, oppure da `OPENROUTER_API_KEY`, `REGOLO_API_KEY` o `OPENAI_API_KEY`. Il comando `/esci` chiude la chat. [OpenRouter](https://openrouter.ai/docs/quickstart) · [Regolo.ai](https://docs.regolo.ai/getting-started/quick-start/) · [OpenAI API](https://platform.openai.com/docs/api-reference/chat/create)

### Client per i progetti

![OpenCode avviato nella console di LLMOS](branding/opencode-console.png)

La ISO include OpenCode (`opencode`), Codex (`codex`), Claude Code (`claude`) e Gemini CLI (`gemini`). Avviali dal menu per scegliere il progetto, oppure esegui il comando ufficiale dalla sua cartella. Usa un utente normale. OpenCode offre la configurazione del provider dal client. Codex avvia il login con codice dispositivo per l’account ChatGPT abilitato. Claude Code e Gemini CLI gestiscono la propria autenticazione. Per Gemini puoi impostare `GEMINI_API_KEY` in una sessione priva di browser. Le quote dipendono dal tuo account e dal provider configurato nel singolo client. [OpenCode](https://opencode.ai/docs/) · [Codex](https://developers.openai.com/codex/auth/) · [Claude Code](https://code.claude.com/docs/en/setup) · [Gemini CLI](https://geminicli.com/docs/get-started/authentication/)

## Aggiornamenti

Apri **Aggiornamenti** o digita `llmos-update`. La voce **Debian** aggiorna i pacchetti APT sul sistema installato. **Quattro client AI** installa le versioni correnti in una directory utente e le attiva dopo aver verificato tutti e quattro gli eseguibili. Dalla shell riapri la sessione di login dopo il primo aggiornamento. **Console LLMOS** applica un pacchetto di rilascio locale con `llmos-update console /percorso/llmos-console_2.6.0_amd64.deb`. Su un’installazione R1 usa direttamente `sudo apt install ./llmos-console_2.6.0_amd64.deb` dalla directory del pacchetto. Per aggiungere la partizione progetti a una vecchia chiavetta occorre scrivere l’immagine R2. Dopo un aggiornamento della console, la voce **Motori opzionali installati** (`llmos-update motori`) riapplica le ricette fissate nel pacchetto per i runtime utente già presenti. TensorRT-LLM usa la versione del container indicata dalla console. Per ricompilare llama.cpp con CUDA esegui `sudo llmos-setup cuda`.

## Ricostruire la ISO

Il repository pubblico contiene i sorgenti e la ricetta per generare la ISO. Serve Debian 13 amd64 o Debian 13 in WSL2, una connessione Internet e circa 60 GiB di spazio temporaneo su filesystem Linux. La build può essere avviata da un checkout su NTFS. Le estrazioni, i device e i mount del chroot usano `/var/tmp`.

```sh
sudo apt update
sudo apt install git build-essential cmake xorriso squashfs-tools cpio curl ca-certificates python3-pil fonts-dejavu-core util-linux grub-pc-bin grub-common exfatprogs zstd
git clone https://github.com/yellowelise/LLMOS.git
cd LLMOS
sudo bash scripts/build.sh
(cd dist && sha256sum -c LLMOS-13.8-r2.6.0-live-amd64.iso.sha256)
```

Per cambiare la capacità del volume progetti imposta ad esempio `sudo env LLMOS_DATA_MIB=8192 bash scripts/build.sh`. La ISO cresce della dimensione scelta. Il risultato e il checksum sono in `dist/`. La build standard produce la ISO e il suo checksum. Il profilo NVIDIA aggiunge un secondo filesystem compresso con driver e moduli compilati per il kernel della live. La build confronta gli input con digest fissati nella ricetta e riusa la cache in `/var/cache/llmos`. Se Debian ha archiviato la point release, imposta `DEBIAN_IMAGE_MIRROR` sulla directory `amd64/iso-hybrid` del suo archivio. I pacchetti di rete sono risolti dai repository Debian al momento della build. La grafica originale per LLMOS è in `branding/reactor.png`, il tema GRUB e la variante BIOS sono composti da `scripts/artwork.py`.

## Collaudo R2

La ISO R2.6.0 collaudata pesa **10,91 GB** e include Firefox ESR, Qwen2.5 0.5B e Gemma 4 E4B. In QEMU con 10 GiB di RAM abbiamo aperto il sito Debian in Firefox, copiato il suo indirizzo nella console e avviato Gemma su CPU con il browser aperto. Dopo il ritorno al menu testuale abbiamo verificato dalla shell che Firefox, JWM e Xorg si fossero chiusi.

La R2.5.6 è stata provata in QEMU con 10 GiB di RAM e rete scollegata. Il menu di llama.cpp mostrava Qwen2.5 0.5B e Gemma 4 E4B come **Pronto offline** e gli altri sei modelli come **Da scaricare**. Entrambi i modelli inclusi hanno generato una risposta su CPU. Alla domanda «quanto fa due più due», Gemma ha risposto «quattro» e Qwen ha risposto erroneamente «2».

La ISO R2.5 è stata avviata in QEMU con la rete scollegata. Dal menu principale è stata aperta la schermata Hardware, poi la chat con llama.cpp e il Qwen 0.5B incluso. Dopo l’invio della domanda, la schermata mostrava il modello, la domanda e la risposta. In una prova da terminale con l’output reindirizzato, la console ha prodotto testo privo di sequenze di controllo dello schermo.

Le prove dei motori qui sotto sono state eseguite su Debian 13 in WSL2.

| Motore | Configurazione della prova | Risultato osservato |
| --- | --- | --- |
| Unsloth Inference 2026.11.12 | GeForce RTX 4060 da 8 GB, PyTorch 2.8.0, CUDA 12.8 | Chat a più turni con il modello proposto, selezione di una revisione dal catalogo e caricamento di un adattatore LoRA locale. Verificati anche `/nuova`, `/esci` e il ritorno al menu Hardware. |
| AirLLM ed ExLlamaV3 | GeForce RTX 4060 da 8 GB | Entrambi i motori hanno completato una chat. |
| LocalAI | Qwen2.5-0.5B-Instruct Q4_K_M incluso nella ISO | Il server ha restituito una risposta attraverso la propria API HTTP. |
| OpenCode 2.4.2 con LocalAI | Qwen2.5-7B-Instruct Q4_K_M, RTX 4060 da 8 GB, sola rete di loopback | Il modello ha spiegato un file Python allegato. In una seconda sessione, con un utente senza privilegi, ha applicato una modifica verificata rileggendo il file. Dal menu interattivo sono stati verificati anche l’avvio di OpenCode, l’uscita con `/exit` e l’arresto del server. |
| TensorRT-LLM 1.3.0 | Manifest del container per amd64 | Verificata la disponibilità del manifest. La generazione resta da collaudare su una GPU supportata. [Hardware elencato da NVIDIA](https://nvidia.github.io/TensorRT-LLM/supported-hardware.html) |

In una macchina virtuale UEFI, il menu ha creato un progetto sul volume USB exFAT. Il suo file è risultato leggibile dopo spegnimento e avvio dalla stessa chiavetta virtuale. Tutti e quattro i client hanno restituito versione e guida nella live. È stata eseguita anche la procedura di aggiornamento dei quattro client come utente normale. L’accesso ai servizi cloud richiede le proprie credenziali.

## Verifiche della base R1

La live ha sostenuto una conversazione su CPU in QEMU con la scheda di rete rimossa. Una seconda sessione ha raggiunto il mirror Debian via Ethernet virtuale. Le prove di installazione BIOS e UEFI su dischi virtuali hanno mantenuto il contenuto di una partizione ext4 preesistente, verificato con SHA-256. Nella prova UEFI l'installer ha utilizzato una seconda ESP nello spazio libero e il firmware ha avviato il GRUB installato con il tema LLMOS.

In Debian sotto WSL2, il backend compilato con CUDA 12.4 ha caricato sulla GeForce RTX 4060 da 8 GB tutti i 29 livelli di Qwen2.5-7B-Instruct Q4_K_M e ha generato una risposta. Per ripetere la prova, scegli il 7B in **Chat locale → llama.cpp**. Se hai già scaricato il GGUF, seleziona **Apri un altro file GGUF** e indica il percorso sul tuo volume. [Quantizzazione 7B verificata](https://huggingface.co/bartowski/Qwen2.5-7B-Instruct-GGUF/tree/8911e8a47f92bac19d6f5c64a2e2095bd2f7d031)

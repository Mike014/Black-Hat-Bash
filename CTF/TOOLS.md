# Toolset CTF — WSL Debian

Elenco dei tool installati nel mio ambiente di lavoro (WSL Debian) con una breve
descrizione di cosa fa ciascuno e un esempio d'uso tipico nei CTF.

> Ambiente: **WSL Debian** · i binari di sistema stanno in `/usr/bin`, i tool
> installati con `pip --user` / venv in `~/.local/bin`.

---

## Recon & Web

| Tool | Cosa fa | Esempio |
|------|---------|---------|
| **nmap** | Port scanner e service/version detection. Mappa host, porte aperte, servizi, OS. | `nmap -sC -sV -p- 10.10.10.10` |
| **gobuster** | Brute-force di directory/file, DNS e vhost su web server. Veloce (Go). | `gobuster dir -u http://t -w wordlist.txt` |
| **ffuf** | Fuzzer web generico: directory, parametri, vhost, header. Molto flessibile. | `ffuf -u http://t/FUZZ -w wl.txt` |
| **wfuzz** | Fuzzer web (predecessore di ffuf), utile per parametri e payload complessi. | `wfuzz -w wl.txt http://t/FUZZ` |
| **nikto** | Scanner di vulnerabilità web: misconfig, file pericolosi, versioni note. | `nikto -h http://t` |
| **dirsearch** | Brute-force di percorsi web con wordlist integrate ed estensioni. | `dirsearch -u http://t -e php,txt` |
| **whatweb** | Fingerprinting di tecnologie web (CMS, framework, server, JS lib). | `whatweb http://t` |
| **sqlmap** | Rilevamento e sfruttamento automatico di SQL injection; dump di DB. | `sqlmap -u "http://t/?id=1" --dbs` |

## Brute-force & Cracking

| Tool | Cosa fa | Esempio |
|------|---------|---------|
| **john** (John the Ripper) | Cracking di hash **offline** (shadow, zip, pdf, ecc.). Auto-detect del formato, regole. | `john --wordlist=rockyou.txt hash.txt` |
| **hashcat** | Cracking di hash ad alte prestazioni (GPU/CPU). Enorme catalogo di modalità. | `hashcat -m 500 hash.txt rockyou.txt` |
| **hydra** | Brute-force di login **di rete** (SSH, FTP, HTTP form, RDP, SMB...). | `hydra -l user -P wl.txt ssh://t` |
| **medusa** | Brute-force di login di rete, alternativa a hydra, modulare e parallela. | `medusa -h t -u user -P wl.txt -M ssh` |

> Helper comuni di john: `unshadow passwd shadow > h.txt`, `zip2john`, `pdf2john`,
> `ssh2john`. Modalità hashcat utili: `-m 0` MD5, `-m 500` md5crypt (`$1$`),
> `-m 1800` sha512crypt (`$6$`), `-m 22000` WPA/WPA2.

## Network & Traffico

| Tool | Cosa fa | Esempio |
|------|---------|---------|
| **nc** (netcat) | "Coltellino svizzero" TCP/UDP: connessioni, listener, reverse shell, interazione con servizi. | `nc host 1337` |
| **tcpdump** | Cattura e analisi pacchetti da CLI; salva/legge `.pcap`. | `tcpdump -i eth0 -w cap.pcap` |
| **curl** | Client HTTP(S) per API, header, cookie, upload, ispezione risposte. | `curl -s -H 'X: 1' http://t` |
| **wget** | Download di file/pagine, mirroring ricorsivo. | `wget https://host/file` |
| **openssl** | Crypto da CLI: cifrari, hash, certificati, client TLS. | `openssl s_client -connect t:443` |

## Reversing & Binary

| Tool | Cosa fa | Esempio |
|------|---------|---------|
| **gdb** | Debugger per binari (step, breakpoint, memoria, registri). | `gdb ./bin` |
| **objdump** | Disassembla e ispeziona sezioni di ELF/oggetti. | `objdump -d ./bin` |
| **readelf** | Legge header, sezioni, simboli e segmenti di file ELF. | `readelf -a ./bin` |
| **gcc** | Compilatore C/C++; utile per PoC ed exploit. | `gcc exp.c -o exp` |
| **strings** | Estrae stringhe stampabili da file binari (flag, URL, credenziali). | `strings -n 8 file` |
| **xxd** | Hex dump e conversione hex↔binario; patch manuale di byte. | `xxd file \| head` |

## Forensics & Stego

| Tool | Cosa fa | Esempio |
|------|---------|---------|
| **binwalk** | Analisi/estrazione firmware: trova e carva filesystem, archivi, immagini dentro dump. | `binwalk -e dump.bin` |
| **jefferson** | Estrae filesystem **JFFS2** (partizioni config di router/IoT). Lo chiama binwalk. | `jefferson -d out img.jffs2` |
| **exiftool** | Legge/modifica metadati di immagini e documenti (spesso nascondono indizi/flag). | `exiftool foto.jpg` |
| **steghide** | Nasconde/estrae dati in JPEG/WAV/BMP (steganografia con passphrase). | `steghide extract -sf img.jpg` |

## Linguaggi & Utility

| Tool | Cosa fa |
|------|---------|
| **python3** | Scripting, exploit, client socket, automazione (la mia scelta principale per i solver). |
| **ruby** | Scripting; base di molti tool offensivi (Metasploit). |
| **perl** | Scripting legacy, ancora usato da diversi tool. |
| **go** | Linguaggio di molti tool moderni (ffuf, gobuster); utile per compilarne altri. |
| **git** | Versionamento; clone di PoC/exploit e gestione dei writeup. |
| **jq** | Parsing/manipolazione di JSON da CLI (API, output di tool). |

---

## Wordlist

- `/usr/share/wordlists/` — **da popolare** (rockyou, SecLists non ancora presenti).
- Necessarie per: `john`/`hashcat` (cracking), `hydra`/`medusa` (brute-force login),
  `ffuf`/`gobuster`/`dirsearch` (fuzzing web).

## Note

- In WSL si può operare come root senza password con `wsl -u root` (comodo per `apt`).
- `jefferson` è installato in un venv e linkato in `~/.local/bin/jefferson`.
- Mancano ancora (eventuali aggiunte future): `volatility` (memory forensics),
  `tshark` (pcap CLI), `radare2`/`ghidra` (reversing), `zsteg`/`outguess` (stego).

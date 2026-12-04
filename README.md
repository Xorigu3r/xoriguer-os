# Xoriguer OS

Sistema operatiu Xoriguer, basat en **[Bazzite](https://bazzite.gg)** (Fedora Atomic, pensat per jugar).
Té aspecte de Windows 11 (barra a baix amb les icones al centre), els colors Blau pissarra de la marca
i el falcó Xoriguer al botó d'inici i al fons de pantalla.

- **Jocs:** Steam, Proton, Lutris, GameMode i HDR, i els controladors d'AMD, Intel i NVIDIA, tot de sèrie (ve de Bazzite).
- **Segur:** el sistema és *immutable*. Les actualitzacions s'apliquen senceres o no s'apliquen,
  i si alguna cosa va malament, en reiniciar es pot triar la versió anterior.
- **Sempre al dia:** GitHub torna a construir la imatge cada dia i els ordinadors l'agafen sols.

## Com funciona

```
Aquest repositori ──(GitHub Actions, cada dia)──► ghcr.io/xorigu3r/<variant>:latest ──► els ordinadors s'hi actualitzen sols
```

## Variants (segons la targeta gràfica)

| Variant | Per a | Base | Instal·la primer |
|---|---|---|---|
| `xoriguer-os` | AMD i Intel | `bazzite` | Bazzite KDE |
| `xoriguer-os-nvidia` | NVIDIA GTX 16xx, RTX 20xx i posteriors | `bazzite-nvidia-open` | Bazzite KDE NVIDIA |
| `xoriguer-os-nvidia-antiga` | NVIDIA GTX 900 (com la GTX 970) i GTX 10xx | `bazzite-nvidia` (controlador 580) | Bazzite KDE NVIDIA (antigues) |

Totes tres tenen el mateix aspecte, les mateixes apps i el mateix aprimament.
Les variants NVIDIA també treuen les eines d'AMD i de portàtils.

| Fitxer | Què fa |
|---|---|
| `Containerfile` | Parteix de Bazzite i hi aplica `build_files/build.sh` |
| `build_files/build.sh` | Copia els fitxers propis i posa el tema i el nom «Xoriguer OS» |
| `build_files/aprima.sh` | Versió lleugera: treu paquets i serveis que sobren (Android, eines AMD i de portàtils, indexador, Steam a l'inici) |
| `build_files/system_files/` | Fitxers que van tal qual al sistema (tema, colors, fons, icones, primer inici) |
| `disk_config/iso.toml` | Configuració de l'instal·lador de la ISO |
| `eines/genera_imatges.py` | Torna a fer el fons i les icones a partir de `LOGOS-XORIGUER` |
| `.github/workflows/` | `construeix.yml` (la imatge, cada dia) i `iso.yml` (la ISO, a mà) |

## Posar-lo en marxa (un sol cop)

1. Puja aquesta carpeta a un repositori de GitHub anomenat `xoriguer-os`.
2. A la pestanya **Actions**, espera que acabi «Construeix Xoriguer OS» (uns 15–25 min).
3. A GitHub → el teu perfil → **Packages** → cada variant (`xoriguer-os`, `xoriguer-os-nvidia`,
   `xoriguer-os-nvidia-antiga`) → *Package settings* → **Change visibility → Public**.
   Sense això, els ordinadors no poden descarregar les actualitzacions.

### Signatura (opcional, recomanada)

Garanteix que els ordinadors només acceptin imatges fetes per tu:

```
cosign generate-key-pair
```

Afegeix el contingut de `cosign.key` com a secret `SIGNING_SECRET` del repositori (Settings → Secrets → Actions)
i puja `cosign.pub` al repositori. **No pugis mai `cosign.key`** (ja és al `.gitignore`).

## Instal·lar-lo en un ordinador

**Opció A — la més fiable:** instal·la [Bazzite](https://bazzite.gg) (edició KDE, la que toca per a la teva
targeta segons la taula de variants) i després, en una terminal, passa a la variant equivalent. Per exemple, amb una GTX 970:

```
sudo bootc switch ghcr.io/xorigu3r/xoriguer-os-nvidia-antiga:latest
```

En reiniciar ja és Xoriguer OS.

**Opció B — ISO pròpia:** Actions → **Fes la ISO** → *Run workflow* → tria la variant. La ISO es baixa dels *artifacts* de l'execució
i es grava en un USB amb [Fedora Media Writer](https://fedoraproject.org/workstation/download) o Rufus.

> Prova-ho sempre primer en una màquina virtual (VirtualBox o Hyper-V) abans de fer-ho en un ordinador de debò.

## Ordres útils (dins de Xoriguer OS)

| Ordre | Què fa |
|---|---|
| `ujust xoriguer-tema` | Torna a posar l'aspecte de Xoriguer OS |
| `ujust xoriguer-versio` | Diu quina versió està en marxa |
| `ujust update` | Actualitza ara (normalment ho fa sol) |
| `sudo bootc rollback` | Torna a la versió anterior |

## Pendent

- Pantalla d'arrencada (Plymouth) amb el falcó. Cal refer l'initramfs; es farà quan la resta s'hagi provat.
- Apps Xoriguer per a escriptori (Tauri) en un repositori propi; ara hi ha un accés directe a xoriguer.dev.
- Provar les variants AMD/Intel i NVIDIA moderna en un ordinador real (només es pot provar la NVIDIA antiga).

## Fortnite a Linux

Fortnite funciona a Linux (beta des del 2/12/2026, i Epic l'ha provat a Bazzite), però el sistema antitrampes
**a Linux** demana coses que a Windows no calen. S'han d'activar a la BIOS:
Arrencada segura (Secure Boot), TPM 2.0 (a Intel es diu PTT) i IOMMU (VT-d a Intel, AMD-Vi a AMD).
Abans d'activar l'arrencada segura, comprova a `msinfo32` que «Modo de BIOS» digui **UEFI**.

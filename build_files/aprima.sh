#!/usr/bin/bash
# Xoriguer OS «lleuger»: treu de Bazzite el que no fa falta. A les variants NVIDIA
# també treu les eines d'AMD i de portàtils; a la d'AMD/Intel les deixa. La llista surt dels scripts de construcció de Bazzite
# (github.com/ublue-os/bazzite, build_files/bazzite/07-install-packages.sh i 12-finalize.sh).
# S'executa des de build.sh, dins de la construcció de la imatge.
set -euxo pipefail

### 1. Paquets que sobren (sobretot ocupen disc; no tenen res en marxa)
SOBREN=(
    waydroid                                   # apps d'Android dins Linux
    cockpit-networkmanager cockpit-podman cockpit-system cockpit-files cockpit-storaged  # administració per web
    stress-ng f3                               # proves d'estrès i de memòries USB
    krdc                                       # client d'escriptori remot
)
if [[ "${IMATGE:-}" == *nvidia* ]]; then
    SOBREN+=(
        rocm-opencl rocm-clinfo rocm-smi amdsmi    # càlcul en targetes AMD (aquí hi ha NVIDIA)
        ryzenadj                                   # energia de portàtils Ryzen
        fw-fanctrl framework-system                # eines dels portàtils Framework
    )
fi
TREURE=()
for p in "${SOBREN[@]}"; do
    rpm -q "$p" >/dev/null 2>&1 && TREURE+=("$p")
done
if [ "${#TREURE[@]}" -gt 0 ]; then
    dnf5 -y remove "${TREURE[@]}"
fi

# Seguretat: si en treure alguna cosa s'hagués endut l'escriptori o Steam, para la construcció
for imprescindible in plasma-workspace kwin dolphin steam; do
    rpm -q "$imprescindible" >/dev/null || { echo "ERROR: s'ha perdut $imprescindible"; exit 1; }
done

### 2. Coses que s'engegaven soles i gasten memòria
# Steam ja no s'obre en entrar (uns 400 MB menys); s'obre en clicar-hi
rm -f /etc/skel/.config/autostart/steam.desktop
# KDE Connect (enllaç amb el mòbil): fora de l'inici
rm -f /etc/xdg/autostart/org.kde.kdeconnect.daemon.desktop

# Serveis que un PC de sobretaula no necessita
for s in ModemManager.service NetworkManager-wait-online.service; do
    systemctl disable "$s" 2>/dev/null || true
done

### 3. Indexador de fitxers de KDE (Baloo): apagat. Gasta disc i processador sense parar
kwriteconfig6 --file /etc/xdg/baloofilerc --group "Basic Settings" --key "Indexing-Enabled" false

### 4. Animacions al doble de velocitat: l'escriptori respon més ràpid
kwriteconfig6 --file /etc/xdg/kdeglobals --group KDE --key AnimationDurationFactor 0.5

#!/usr/bin/bash
# Personalitza Bazzite per convertir-lo en Xoriguer OS.
# S'executa DINS de la construcció de la imatge (Containerfile), mai en un ordinador.
set -euxo pipefail

LNF=dev.xoriguer.os.desktop
export IMATGE="${IMATGE:-xoriguer-os}"   # variant que es construeix (la passa el Containerfile)

### 1. Fitxers propis (tema, fons, icones, primer inici, ordres ujust)
cp -a /ctx/system_files/. /
chmod 0755 /usr/libexec/xoriguer-primer-inici

# Ordres «ujust xoriguer-...»: s'afegeixen al fitxer que ujust ja carrega, sense esborrar-ne res
{ echo; cat /usr/share/ublue-os/just/xoriguer.just; } >>/usr/share/ublue-os/just/60-custom.just
rm /usr/share/ublue-os/just/xoriguer.just

### 2. Versió lleugera: treu el que sobra (els jocs —Steam, Lutris, Proton— es queden)
bash /ctx/aprima.sh

### 3. Tema per defecte per als usuaris nous: aspecte Windows + paleta Blau pissarra
escriu_kdeglobals() {
    local f="$1"
    mkdir -p "$(dirname "$f")"
    touch "$f"
    kwriteconfig6 --file "$f" --group KDE     --key LookAndFeelPackage "$LNF"
    kwriteconfig6 --file "$f" --group General --key ColorScheme XoriguerPissarra
    kwriteconfig6 --file "$f" --group Icons   --key Theme breeze-dark
}
escriu_kdeglobals /etc/xdg/kdeglobals
# Fedora/Bazzite també guarden valors per defecte aquí: si existeix, el sobreescrivim
if [ -f /usr/share/kde-settings/kde-profile/default/xdg/kdeglobals ]; then
    escriu_kdeglobals /usr/share/kde-settings/kde-profile/default/xdg/kdeglobals
fi
kwriteconfig6 --file /etc/xdg/plasmarc --group Theme --key name breeze-dark

### 3b. Aspecte modern
FONS=/usr/share/wallpapers/XoriguerOS/contents/images/3840x2160.png

# Lletra Inter (la de moltes apps modernes; neta i molt llegible a qualsevol mida)
dnf5 -y install rsms-inter-fonts
QT_FONT=",-1,5,400,0,0,0,0,0,0,0,0,0,0,1"
kwriteconfig6 --file /etc/xdg/kdeglobals --group General --key font                 "Inter,10${QT_FONT}"
kwriteconfig6 --file /etc/xdg/kdeglobals --group General --key menuFont             "Inter,10${QT_FONT}"
kwriteconfig6 --file /etc/xdg/kdeglobals --group General --key toolBarFont          "Inter,10${QT_FONT}"
kwriteconfig6 --file /etc/xdg/kdeglobals --group General --key smallestReadableFont "Inter,8${QT_FONT}"
kwriteconfig6 --file /etc/xdg/kdeglobals --group WM      --key activeFont           "Inter,10,-1,5,600,0,0,0,0,0,0,0,0,0,0,1"

# Color d'accent taronja de la marca (botons, seleccions, interruptors)
kwriteconfig6 --file /etc/xdg/kdeglobals --group General --key AccentColor 255,168,46
kwriteconfig6 --file /etc/xdg/kdeglobals --group General --key LastUsedCustomAccentColor 255,168,46

# Pantalla d'inici de sessió (Plasma Login) i de bloqueig amb el fons Xoriguer
if [ -f /usr/lib/plasmalogin/defaults.conf ]; then
    sed -i -E "s#^(Image|PreviewImage)=.*#\1=file://${FONS}#" /usr/lib/plasmalogin/defaults.conf
fi
kwriteconfig6 --file /etc/xdg/kscreenlockerrc \
    --group Greeter --group Wallpaper --group org.kde.image --group General --key Image "file://${FONS}"

### 4. Nom del sistema (sense tocar ID=bazzite, que fan servir les eines d'actualització)
sed -i \
    -e 's/^PRETTY_NAME=.*/PRETTY_NAME="Xoriguer OS"/' \
    -e 's/^NAME=.*/NAME="Xoriguer OS"/' \
    -e 's|^HOME_URL=.*|HOME_URL="https://xoriguer.dev"|' \
    /usr/lib/os-release

# Les eines de Universal Blue (ujust rebase, etc.) llegeixen aquí quina imatge és la del sistema
INFO=/usr/share/ublue-os/image-info.json
if [ -f "$INFO" ]; then
    jq --arg nom "$IMATGE" '."image-name" = $nom
        | ."image-vendor" = "xorigu3r"
        | ."image-tag" = "latest"
        | ."image-ref" = ("ostree-unverified-registry:docker://ghcr.io/xorigu3r/" + $nom)' \
        "$INFO" > /tmp/image-info.json
    mv /tmp/image-info.json "$INFO"
fi

### 5. Icones: refresca la memòria cau perquè surti el falcó al botó d'inici
gtk-update-icon-cache -f /usr/share/icons/hicolor || true

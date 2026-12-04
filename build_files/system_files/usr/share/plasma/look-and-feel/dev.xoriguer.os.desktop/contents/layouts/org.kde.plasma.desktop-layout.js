// Disposició de l'escriptori de Xoriguer OS, a l'estil de Windows 11:
// una sola barra a baix, botó d'inici + apps al centre, rellotge i safata a la dreta.

var FONS = "file:///usr/share/wallpapers/XoriguerOS/contents/images/3840x2160.png";

// Escriptori: fons de pantalla propi
var escriptoris = desktopsForActivity(currentActivity());
for (var i = 0; i < escriptoris.length; i++) {
    var d = escriptoris[i];
    d.wallpaperPlugin = "org.kde.image";
    d.currentConfigGroup = ["Wallpaper", "org.kde.image", "General"];
    d.writeConfig("Image", FONS);
}

// Barra de tasques
var barra = new Panel;
barra.location = "bottom";
barra.height = 2 * Math.floor(gridUnit * 2.6 / 2);
try { barra.floating = false; } catch (e) { /* Plasma antic: no té barres flotants */ }

// L'espai elàstic de cada costat deixa les icones centrades, com a Windows 11
barra.addWidget("org.kde.plasma.panelspacer");

var inici = barra.addWidget("org.kde.plasma.kickoff");
inici.currentConfigGroup = ["General"];
inici.writeConfig("icon", "xoriguer-os");
inici.writeConfig("favoritesPortedToKAstats", true);
inici.writeConfig("favoritesDisplay", 0);       // preferits en graella, com el menú d'inici de Windows 11
inici.writeConfig("applicationsDisplay", 1);    // totes les apps en llista

var tasques = barra.addWidget("org.kde.plasma.icontasks");
tasques.currentConfigGroup = ["General"];
tasques.writeConfig("launchers", [
    "applications:org.kde.dolphin.desktop",
    "applications:org.mozilla.firefox.desktop",
    "applications:steam.desktop",
    "applications:dev.xoriguer.web.desktop"
]);

barra.addWidget("org.kde.plasma.panelspacer");

barra.addWidget("org.kde.plasma.systemtray");

var rellotge = barra.addWidget("org.kde.plasma.digitalclock");
rellotge.currentConfigGroup = ["Appearance"];
rellotge.writeConfig("showDate", true);
rellotge.writeConfig("dateDisplayFormat", "BelowTime");

barra.addWidget("org.kde.plasma.showdesktop");

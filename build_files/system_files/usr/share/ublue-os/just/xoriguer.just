# Ordres pròpies de Xoriguer OS (s'executen amb «ujust <nom>»)

# Torna a posar l'aspecte de Xoriguer OS (barra tipus Windows, colors i fons)
xoriguer-tema:
    /usr/libexec/xoriguer-primer-inici --forca

# Mostra quina versió de Xoriguer OS està en marxa
xoriguer-versio:
    rpm-ostree status --booted

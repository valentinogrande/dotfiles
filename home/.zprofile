# En modo server (server.target activo) los logins interactivos (tty / ssh)
# arrancan en bash en vez de zsh, que es más liviano.
# Para forzar zsh igual: `zsh` a mano, o NO_BASH=1 en el entorno.
if [[ -o interactive && -z $NO_BASH ]] && systemctl is-active -q server.target 2>/dev/null; then
  exec bash -l
fi

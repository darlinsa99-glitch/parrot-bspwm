# ls con iconos (lsd). Para usar el ls original: \ls
if command -v lsd > /dev/null; then
	alias ls='lsd'
	alias l='lsd -F' # lsd no admite la opcion -C del alias habitual "ls -CF"
fi

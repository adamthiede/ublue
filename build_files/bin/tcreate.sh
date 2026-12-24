#!/bin/sh
# creates a toolbox alias for a command in your ~/.local/bin dir
# makes a lot of assumptions
LBIN="$HOME/.local/bin"
BIN="$1"
BIN_PATH="$(toolbox run -- which $BIN)"
[ -z $BIN_PATH ] && exit 1
[ -f $LBIN/$BIN ] && echo "$LBIN/$BIN already exists." && exit 0
echo -e "#!/bin/sh\ntoolbox run -- $BIN_PATH \$@" > $LBIN/$BIN
chmod 755 $LBIN/$BIN

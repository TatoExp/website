log() {
    gum log -s --time TimeOnly --level info "$1" ${@:2}
}
logd() {
    gum log -s --time TimeOnly --level debug "$1" ${@:2}
}
error() {
    gum log -s --time TimeOnly --level error "$1" ${@:2}
    exit 1
}

ID=`id -u`
if [ $ID -ne 0 ]; then
   error "This command must be run as root."
fi

ARCHIVE=$(gum file --padding="2 1" --header="Select tar file" $(pwd)) || error "Error selecting tar file" code $?
ARCHIVE_NAME=$(basename $ARCHIVE) || error "Error getting tar basename" code $?

if [ ! -f $ARCHIVE ]; then
    error "File not found!" file $ARCHIVE
fi

DIR_NAME=${ARCHIVE_NAME%.gz}
DIR_NAME=${DIR_NAME%.tar}
DIR_NAME=/usr/share/$DIR_NAME
mkdir -p $DIR_NAME || error "Error creating dir $DIR_NAME" code $?
log "Extracting to temp dir" file $ARCHIVE dir $DIR_NAME
gum spin --spinner meter --title "Extracting..." -- tar -xf $ARCHIVE -C $DIR_NAME || error "Error extracting" code $?
log Extracted

BIN=$(gum file --padding="2 1" --header="Pick the bin to add to path." $DIR_NAME) || error "Error selecting bin" code $?
BIN_NAME=$(basename "$BIN") || error "Error getting bin basename" code $?

if ! gum confirm "Use bin name '$BIN_NAME'?" </dev/tty; then
    BIN_NAME=$(gum input --placeholder "Enter bin name..."</dev/tty;) || error "Error when prompting bin name" code $?
fi

log "Adding bin to path..." bin $BIN_NAME
ln -s "$BIN" "/usr/bin/$BIN_NAME" || error "Error creating symlink to bin" code $?
log "Added bin to path" bin $BIN_NAME
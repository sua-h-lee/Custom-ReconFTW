function start_func() {
    printf "[%s] START %s: %s\n" "$(date +'%H:%M:%S')" "$1" "$2" | tee -a "$LOGFILE"
}

function end_func() {
    printf "[%s] END   %s: %s\n" "$(date +'%H:%M:%S')" "$2" "$1" | tee -a "$LOGFILE"
}

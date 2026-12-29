function start() {
    dir="${SCRIPTPATH}/Recon/$domain"
    mkdir -p "$dir"/{.log,.tmp/fuzzing,webs,screenshots,fuzzing}
    cd "$dir" || exit 1
    LOGFILE="${dir}/.log/$(date +'%Y-%m-%d_%H-%M-%S').txt"
    printf "%s\n" "$url" >webs/webs_all.txt
    CHROME_SCOPED="${dir}/.tmp/chrome-scoped.sh"
    printf '#!/bin/sh\nexec "%s" --host-resolver-rules="MAP * ~NOTFOUND, EXCLUDE %s" "$@"\n' \
        "$CHROME_BIN" "$domain" >"$CHROME_SCOPED"
    chmod +x "$CHROME_SCOPED"
}

function recon() {
    fuzz &      # ffuf와 katana를 동시에 실행
    urlchecks &
    wait
    merge_urls
    screenshot
    param_discovery
}

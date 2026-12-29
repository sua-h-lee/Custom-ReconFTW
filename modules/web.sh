function screenshot() {
    start_func "${FUNCNAME[0]}" "Web Screenshots"
    gowitness scan file -f webs/urls_all.txt -s screenshots -t "$GOWITNESS_THREADS" --chrome-path "$CHROME_SCOPED" \
        --write-db 2>>"$LOGFILE" >/dev/null
    end_func "Results are saved in $domain/screenshots" "${FUNCNAME[0]}"
}

function fuzz() {
    start_func "${FUNCNAME[0]}" "Web Directory Fuzzing"
    while read -r url; do
        name=$(sed -E 's#^https?://##; s#[/:]#_#g' <<<"$url")
        ffuf -u "$url/FUZZ" -w "$fuzz_wordlist" -o "$dir/.tmp/fuzzing/$name.json" -of json \
            -rate "$FFUF_RATELIMIT" -t "$FFUF_THREADS" 2>>"$LOGFILE" >/dev/null </dev/null
    done <webs/webs_all.txt
    find "$dir/.tmp/fuzzing/" -type f -name "*.json" | while read -r json_file; do
        jq -r 'try .results[] | "\(.status) \(.length) \(.url)"' "$json_file" \
            | sort -k1 \
            | anew -q "$dir/fuzzing/$(basename "${json_file%.json}").txt"
    done
    end_func "Results are saved in $domain/fuzzing/*subdomain*.txt" "${FUNCNAME[0]}"
}

function urlchecks() {
    start_func "${FUNCNAME[0]}" "URL Extraction"
    # 범위: -fs fqdn(입력 호스트 안에서만), -dr(다른 호스트로 리다이렉트 안 따라감) / 속도: -rl -c -p
    katana -list webs/webs_all.txt -j -o .tmp/katana.jsonl \
        -fs fqdn -dr -rl "$KATANA_RATELIMIT" -c "$KATANA_THREADS" -p "$KATANA_PARALLELISM" \
        </dev/null >/dev/null 2>>"$LOGFILE"
    # 헤드리스: 브라우저로 JS를 실행해 호출되는 경로까지 수집. -scp는 대상 호스트 외 DNS를 막은 Chrome (범위)
    katana -list webs/webs_all.txt -j -o .tmp/katana_headless.jsonl -hl -scp "$CHROME_SCOPED" \
        -fs fqdn -dr -rl "$KATANA_RATELIMIT" -c "$KATANA_THREADS" -p "$KATANA_PARALLELISM" \
        </dev/null >/dev/null 2>>"$LOGFILE"
    cat .tmp/katana.jsonl .tmp/katana_headless.jsonl | jq -r '.request.endpoint' \
        | filter_in_scope_urls "$domain" \
        | anew -q webs/url_extract.txt
    end_func "Results are saved in $domain/webs/url_extract.txt" "${FUNCNAME[0]}"
}

function merge_urls() {
    start_func "${FUNCNAME[0]}" "Merge ffuf + katana URLs"
    # 사이트 첫 주소 + ffuf가 찾은 경로 + katana가 모은 URL을 합치고 범위 필터 후 중복 제거
    { cat webs/webs_all.txt; awk '{print $3}' fuzzing/*.txt 2>/dev/null; cat webs/url_extract.txt; } \
        | filter_in_scope_urls "$domain" | anew -q webs/urls_all.txt
    end_func "Results are saved in $domain/webs/urls_all.txt" "${FUNCNAME[0]}"
}

function param_discovery() {
    start_func "${FUNCNAME[0]}" "Parameter discovery (arjun)"
    local input_file="webs/urls_all.txt"
    if [[ ${PARAM_MAX_URLS:-0} -gt 0 ]]; then
        head -n "$PARAM_MAX_URLS" "$input_file" >.tmp/arjun_input_limited.txt
        input_file=".tmp/arjun_input_limited.txt"
    fi
    : >.tmp/arjun.txt
    arjun -i "$input_file" -t "$ARJUN_THREADS" --rate-limit "$ARJUN_RATELIMIT" --disable-redirects -oT .tmp/arjun.txt 2>>"$LOGFILE" >/dev/null
    grep -aEo 'https?://[^ ]+' .tmp/arjun.txt | sed 's/^/URL: /' | anew -q webs/params_discovered.txt
    grep -aEo '([?&][A-Za-z0-9_.-]+)=' .tmp/arjun.txt \
        | sed -E 's/^[?&]//; s/=.*$//' \
        | sed 's/^/PARAM: /' | sort -u | anew -q webs/params_discovered.txt
    end_func "Results are saved in webs/params_discovered.txt" "${FUNCNAME[0]}"
}

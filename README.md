# Custom-ReconFTW

[reconFTW](https://github.com/six2dez/reconftw)를 줄여서 만든 웹 정찰 스크립트입니다.
URL 하나를 넣으면 경로를 모으고, 화면을 캡처하고, 숨은 파라미터를 찾습니다.

## 흐름
```
ffuf (경로 추측) ─┐
                  ├─ 합치기 + 범위 필터 + 중복 제거 → gowitness (캡처) → Arjun (파라미터)
katana (크롤링) ──┘
```
- **범위**: 입력한 호스트 밖으로 요청을 보내지 않습니다 (katana `-fs fqdn -dr`, 헤드리스 Chrome DNS 차단).
- **속도**: 도구별 초당 10건 이하, 동시 연결 2개 이하 (`reconftw.cfg`).

## 필요한 도구
ffuf, katana, gowitness, arjun, anew, jq, python3, Google Chrome

### macOS
```bash
# Go 설치 필요
brew install ffuf jq
go install github.com/projectdiscovery/katana/cmd/katana@latest
go install github.com/sensepost/gowitness@latest
go install github.com/tomnomnom/anew@latest
pipx install arjun
```

### Windows (WSL2)
bash 스크립트라서 Windows에서 바로 실행되지 않습니다. **WSL2(Ubuntu)** 안에서 실행하세요.

1. PowerShell(관리자)에서 WSL 설치 후 재부팅
   ```powershell
   wsl --install
   ```
2. Ubuntu 터미널에서 도구 설치
   ```bash
   sudo apt update && sudo apt install -y jq python3 pipx git wget
   # Go: https://go.dev/doc/install 의 Linux 설치 방법대로 설치
   echo 'export PATH=$PATH:/usr/local/go/bin:$HOME/go/bin:$HOME/.local/bin' >> ~/.bashrc && source ~/.bashrc

   go install github.com/ffuf/ffuf/v2@latest
   go install github.com/projectdiscovery/katana/cmd/katana@latest
   go install github.com/sensepost/gowitness@latest
   go install github.com/tomnomnom/anew@latest
   pipx install arjun

   # Chrome (WSL 안에 Linux용으로 설치)
   wget https://dl.google.com/linux/direct/google-chrome-stable_current_amd64.deb
   sudo apt install -y ./google-chrome-stable_current_amd64.deb
   ```
3. `reconftw.cfg`의 Chrome 경로 변경
   ```bash
   CHROME_BIN="/usr/bin/google-chrome"
   ```
4. **WSL 안에서** 클론하세요 (`~/` 아래). Windows용 Git으로 클론하면 줄바꿈(CRLF) 때문에 스크립트가 실행되지 않습니다.
   ```bash
   cd ~ && git clone https://github.com/sua-h-lee/Custom-ReconFTW.git
   ```

macOS에서도 Chrome 경로가 다르면 `reconftw.cfg`의 `CHROME_BIN`을 수정하세요.

## 사용법
```bash
cd Custom-ReconFTW
./reconftw.sh -u https://대상호스트        # 전체 실행
./reconftw.sh -u http://127.0.0.1:3000 -t  # 테스트 모드 (단어 600개, Arjun은 URL 5개만)
```

## 결과 (`Recon/<호스트>/`)
| 파일 | 내용 |
|---|---|
| `fuzzing/*.txt` | ffuf 결과 (`상태코드 크기 URL`) |
| `webs/url_extract.txt` | katana 결과 |
| `webs/urls_all.txt` | 합친 전체 URL |
| `screenshots/`, `gowitness.sqlite3` | 캡처. 해당 폴더에서 `gowitness report server` 실행 후 http://127.0.0.1:7171 |
| `webs/params_discovered.txt` | Arjun이 찾은 파라미터 |

## 주의
- **허가받은 대상에만 실행하세요.**
- 가짜 URL을 거르지 않습니다. 없는 경로에도 200을 주는 사이트(SPA)는 ffuf 결과가 크게 늘어나 gowitness·Arjun이 매우 오래 걸립니다. ffuf 결과에서 같은 크기의 200이 대량으로 나오면 확인 후 진행하세요.
- `Recon/`은 `.gitignore`로 제외되어 있습니다. 결과를 커밋하지 마세요.

## License
MIT (원본 reconFTW © six2dez)

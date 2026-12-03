# Evidence for the cloud-classification plan (2026-12-03, ollama 0.40.19, this Mac)

## READ 1: ollama list
Command: `ollama list`
```
NAME                   ID              SIZE    MODIFIED    
glm-5.3-flash:cloud    3e780905abc0    -       10 days ago    
```

## READ 2: local /api/tags
Command: `curl -sS http://127.0.0.1:11434/api/tags`
```
{"models":[{"name":"glm-5.3-flash:cloud","model":"glm-5.3-flash:cloud","remote_model":"glm-5.3-flash","remote_host":"https://ollama.com","modified_at":"2026-11-22T19:17:39.443150764+01:00","size":317,"digest":"3e780905abc0e7240dd1489935ec1e3c7fcf1854a6f4e7f8688f9bb0bdacb1a5","details":{"parent_model":"","format":"","family":"","families":null,"parameter_size":"321B","quantization_level":"FP8","context_length":1048576,"embedding_length":4096},"capabilities":["completion","thinking","tools","vision"]}]}
```

## READ 3: ollama's docs, read 2026-12-03 by a fetch agent (docs.ollama.com/cloud/models.md, api.md)
Quoted: "In the Ollama app, CLI, official libraries, or local API, use the `:cloud` name, such as `gemma4:cloud`." For direct requests: "Use the name returned by this list, such as `gemma4:31b`." Example body: {"model": "gemma4:31b", ...} to https://ollama.com/api/chat. No "-cloud" name appears on those pages.

## READ 4: the code at 4b50930f
`is_cloud_ollama_tag`: `case "$1" in *:cloud|*:120b|*:405b|*:480b) return 0 ;; *) return 1 ;; esac`. Auto-detect: `grep ':cloud$'` over `ollama list` names. `--local-only` also refuses a non-loopback OLLAMA_HOST (line 646-662).

## READ 5: ollama's source and library page, read 2026-12-03 by a fetch agent (api/types.go, server/routes.go, cmd/cmd.go on main; ollama.com/library/gpt-oss/tags)
- api/types.go, ListModelResponse: `RemoteModel string json:"remote_model,omitempty"`, `RemoteHost string json:"remote_host,omitempty"`.
- server/routes.go: the server's remote test is `if m.Config.RemoteHost != "" && m.Config.RemoteModel != ""`; GetModelInfo copies both from the model's config. Where listModels fills them: not found (another file).
- cmd/cmd.go ListHandler: `if m.RemoteModel != "" { size = "-" } else { size = format.HumanBytes(m.Size)`.
- CopyHandler refuses only an explicit cloud-source name (`if srcRef.Source == modelSourceCloud`); whether CopyModel keeps the remote fields: not found.
- A PullHandler comment: the server rewrites `:cloud` names into "the legacy-style suffixes `:<tag>-cloud` and `:cloud`".
- ollama.com/library/gpt-oss/tags lists `gpt-oss:20b-cloud` and `gpt-oss:120b-cloud` (no size, 128K), beside `latest`, `20b` (14GB) and `120b` (65GB).

## READ 6: measurements on 2026-12-03 (this Mac, ollama 0.40.19; the maintainer allowed each)
- `curl 127.0.0.1:11434/api/version`: `{"version":"0.40.19"}`
- `ollama cp glm-5.3-flash:cloud probe-alias`: exit 1, `Error: source "glm-5.3-flash:cloud" is invalid`; `ollama list` afterwards unchanged.
- After `ollama pull qwen2.5:0.5b`, `/api/tags` (one reply, both rows):
```
{"models":[{"name":"qwen2.5:0.5b","model":"qwen2.5:0.5b","modified_at":"2026-12-03T15:47:08.833946013+01:00","size":397821319,"digest":"a8b0c51577010a279d933d14c2a8ab4b268079d44c5c8830c0a93900f1827c67","details":{"parent_model":"","format":"gguf","family":"qwen2","families":["qwen2"],"parameter_size":"494.03M","quantization_level":"Q4_K_M","context_length":32768,"embedding_length":896,"runner":"ggml"},"capabilities":["completion","tools"]},{"name":"glm-5.3-flash:cloud","model":"glm-5.3-flash:cloud","remote_model":"glm-5.3-flash","remote_host":"https://ollama.com","modified_at":"2026-11-22T19:17:39.443150764+01:00","size":317,"digest":"3e780905abc0e7240dd1489935ec1e3c7fcf1854a6f4e7f8688f9bb0bdacb1a5","details":{"parent_model":"","format":"","family":"","families":null,"parameter_size":"321B","quantization_level":"FP8","context_length":1048576,"embedding_length":4096},"capabilities":["completion","thinking","tools","vision"]}]}
```
- `ollama list` then:
```
NAME                   ID              SIZE      MODIFIED               
qwen2.5:0.5b           a8b0c5157701    397 MB    Less than a second ago    
glm-5.3-flash:cloud    3e780905abc0    -         10 days ago               
```
- `printf hi | ollama run probe-missing-zz9:1b`: exit 1, "pulling manifest" spinner, then `Error: pull model manifest: file does not exist`.
- The model was removed again (`ollama rm qwen2.5:0.5b`: "deleted").
- ollama.com with the key (never printed): `GET /api/tags` lists 26 models, among them `gpt-oss:20b` and `gpt-oss:120b`; `POST /api/chat` with model `gpt-oss:120b` and with `gpt-oss:120b-cloud`, prompt "Reply with the one word ok.", stream off: both `done: true`, content `ok`, model echoed as sent, prompt_eval_count 74.
- The maintainer, 2026-12-03, on a daemon version the check was not tested on: "Refuse".

## READ 7: ollama's OLLAMA_HOST rule, envconfig/config.go Host() on main, read 2026-12-03 by a fetch agent
`defaultPort := "11434"`; `scheme, hostport, ok := strings.Cut(s, "://")`; no "://": `scheme, hostport = "http", s`; `case scheme == "http": defaultPort = "80"`; `case scheme == "https": defaultPort = "443"`; `host, port, err := net.SplitHostPort(hostport)`, on error `host, port = "127.0.0.1", defaultPort` then `host = hostport` if non-empty. So: "localhost" -> http://localhost:11434; "http://localhost" -> :80; "https://localhost" -> :443; "127.0.0.1:8080" -> :8080; unset -> http://127.0.0.1:11434. Special case: "ollama.com" -> https://ollama.com:443. (main branch; a release tag may differ.)

## READ 8: OLLAMA_HOST on this Mac, and ollama's source at the v0.40.19 tag (2026-12-03)

Measured on this Mac, ollama 0.40.19, `ollama ps` with a 10 s limit, one run per value:

```
OLLAMA_HOST=<unset>      exit 0
OLLAMA_HOST=localhost    exit 0
OLLAMA_HOST=127.0.0.1    exit 0
OLLAMA_HOST=http://localhost exit 1 Error: timed out waiting for server to start
OLLAMA_HOST=https://localhost exit 1 Error: timed out waiting for server to start
OLLAMA_HOST=localhost:11434 exit 0
OLLAMA_HOST=http://localhost:11434 exit 0
```

So the daemon on 11434 is reached with no scheme or with an explicit port, and not with `http://` or
`https://` and no port. This agrees with the rule of READ 7 (80 and 443); the ports that were tried
are not shown by the output, only that 11434 was not.

Read by a fetch agent at https://raw.githubusercontent.com/ollama/ollama/v0.40.19/ (the tag exists):

- `envconfig/config.go` `Host()`: `defaultPort := "11434"`; `case scheme == "http": defaultPort = "80"`;
  `case scheme == "https": defaultPort = "443"`; no scheme gives `scheme, hostport = "http", s`; the
  exact value `ollama.com` gives `"https", "ollama.com:443"`; unset gives `127.0.0.1` and the default
  port. Same rule as READ 7 (main).
- `server/routes.go` `ListHandler` calls `listModels`, in `server/model_list.go`, which sets on each row
  `RemoteModel: cfg.RemoteModel,` and `RemoteHost: cfg.RemoteHost,`, where `cfg` is the model's config
  blob read from its manifest. A manifest with no config digest gives neither field; a config that
  cannot be read or decoded leaves the model out of the list ("failed to describe model").
- `CopyHandler`: `if srcRef.Source == modelSourceCloud {` … `"source %q is invalid"` (400). It checks
  the reference, not the config: a local model whose config holds a remote host is copied.

# Wealth Reader — Agent Docs (Context7)
Este repositorio contiene documentación “lista para agentes” (LLM-friendly) para integrar Wealth Reader:
- Playbook (resumen operativo)
- Guías (iframe frontend/backend + OAuth backend) en formato Markdown
- Ejemplos (curl/bash) y payloads de `wr_conf`
> Nota: el OpenAPI se indexa **por separado** en Context7 como “OpenAPI specification”.<br>Aquí solo alojamos (opcionalmente) el fichero para tener una URL estable (raw) y versionarlo.
---
## Estructura sugerida
```plain text
wealthreader-agent-docs/
├─ context7.json
├─ README.md
├─ docs/
│  ├─ PLAYBOOK.md
│  ├─ iframe-frontend.md
│  ├─ iframe-backend.md
│  ├─ oauth-backend.md
│  ├─ error-handling.md
│  └─ faq.md
├─ openapi/
│  └─ openapi.json
└─ examples/
   ├─ curl/
   │  ├─ domains_add.sh
   │  └─ entities_fetch.sh
   └─ payloads/
      └─ wr_conf.example.json
```
## Cómo usarlo con Context7 (recomendado)
### A) Indexar el repo (playbook + guías)
1. Sube este repositorio a GitHub (público o privado).
2. En Context7 → “Add Library” → pega la URL del repo.
3. Asegúrate de que `context7.json` existe para controlar qué se indexa.
### B) Indexar OpenAPI como OpenAPI spec (por URL)
Context7 pide una URL accesible por HTTPS para `openapi.json`.
Si lo alojas en GitHub, usa la URL “raw”:
- Ejemplo (RAW):
  `https://raw.githubusercontent.com/<OWNER>/<REPO>/main/openapi/openapi.json`
En Context7 → “Add Library” → “OpenAPI specification” → pega esa URL.
---
## `context7.json` (ejemplo)
Este ejemplo evita indexar `openapi/` y carpetas típicas de ruido.
```json
{"$schema":"https://context7.com/schema/context7.json","projectTitle":"Wealth Reader – Agent Docs","description":"Playbook y guías (iframe + OAuth) para que agentes LLM integren Wealth Reader correctamente.","excludeFolders":["openapi","node_modules","dist","build","coverage",".git",".github"],"excludeFiles":["openapi.json"],"rules":["Distingue flujos: iframe/widget vs OAuth. No inventes pasos; usa la guía correcta.","No reintentes errores de credenciales; reintenta solo temporales (p.ej. mantenimiento).","Rangos grandes de fechas pueden disparar 2FA/OTP y tardar más; adapta UX y expectativas."]}
```
---
## Seguridad
- NO subas `api_key` reales ni tokens reales.
- Trata `api_key` y `token` como secretos.
- Sanitiza logs y ejemplos (usa `MOCKDATA` o placeholders).
---
## Ejemplos incluidos
- `examples/curl/domains_add.sh` → registra dominio + callback.
- `examples/curl/entities_fetch.sh` → refresca datos vía `/entities/`.
- `examples/payloads/wr_conf.example.json` → plantilla de configuración del Widget.
---
## Fuentes
- API Reference: [https://www.wealthreader.com/api-reference/es/](https://www.wealthreader.com/api-reference/es/)
- Guías iframe/OAuth: [https://docs-es.wealthreader.com/](https://docs-es.wealthreader.com/)

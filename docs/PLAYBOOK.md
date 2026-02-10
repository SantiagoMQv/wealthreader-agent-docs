# Wealth Reader — Agent Playbook (Widget/Iframe + API + OAuth)

Este documento es un resumen operativo (para agentes LLM y devs) para integrar y operar Wealth Reader sin tener que releer toda la documentación.

> Objetivo: que el agente pueda decidir **qué flujo usar**, **qué parámetros elegir**, **cómo refrescar**, y **cómo reaccionar ante errores**.

---

## Conceptos clave (glosario rápido)

- **api_key**: identifica a tu cliente en Wealth Reader (secreto).
- **operation_id**: ID generado por tu sistema para correlacionar la ejecución (no secreto).
- **token**: credencial custodiada por Wealth Reader asociada a una conexión del usuario. Se usa para refrescos posteriores.
- **entity_code** (`code`): identificador de la entidad/banco (p. ej. `caixabank`).
- **Widget (iframe)**: resuelve selección de banco, credenciales, OTP/2FA y pantallas intermedias.
- **Callback (backend)**: endpoint tuyo al que el Widget envía los datos obtenidos (respuesta mínima `{"status":"ok"}`).
- **/entities/** (API): endpoint síncrono para recuperar datos (y refrescar) usando `token`.

---

## Flujos soportados (elige 1)

### A) Widget / Iframe (recomendado para “conectar un banco”)
**Cuándo usarlo**
- Necesitas conectar por primera vez una entidad y no quieres manejar UX de login/OTP/2FA.

**Flujo end-to-end**
1. **Frontend**: cargas el iframe del Widget con `wr_conf` (incluye `operation_id`).
2. **Usuario**: elige banco, introduce credenciales, resuelve OTP/2FA si aparece.
3. **Widget**:
   - envía la **respuesta completa al callback backend** (tu endpoint),
   - y envía un **mensaje al frontend** indicando fin del flujo (para cerrar modal / redirigir).
4. **Backend**: persiste datos y guarda el `token` asociado (para refrescos posteriores).
5. **Refresco posterior**: llama a API `/entities/` con `api_key + code + token + filtros`.

---

### B) OAuth (si tu caso requiere OAuth)
**Cuándo usarlo**
- Tu integración requiere el flujo OAuth con challenge (PKCE-like) y servidor de tokens de Wealth Reader.

**Flujo de alto nivel**
1. Autoriza dominio con `access_type=oauth` en `/domains/`.
2. Generas `nonce`, `state`, `code_verifier`, `challenge_code` y `wr_conf` (hex).
3. Rediriges al usuario a `https://oauth.wealthreader.com/oauth2/` con esos parámetros.
4. Recibes en tu callback `nonce` y `code`.
5. Intercambias en `https://oauth.wealthreader.com/token/` usando `grant_type=authorization_code`, `redirect_uri`, `code`, `code_verifier`.
6. Obtienes token/respuesta y continúas como corresponda.

---

## Configuración del Widget (`wr_conf`) — defaults recomendados

### Campos mínimos
- `operation_id` (**obligatorio**)
- `entities_to_display` (array; `[]` = todas)
- `wait_full_response` (default `true`)

### `wait_full_response` (recomendación)
- **Recomendado: `true`**
  - Obtienes activos + transacciones en la respuesta completa.
- `false` solo si quieres UX “instantánea” y te conformas con listado de productos **sin transacciones**.
  - Nota: si `wait_full_response=false`, parámetros como `date_from` no aplican.

### `date_from` y la “regla de 89 días”
- `date_from` = fecha AAAA-MM-DD desde la que pedir transacciones (solo si `wait_full_response=true`).
- **Regla práctica**:
  - Si el rango solicitado implica **más de 89 días** (especialmente en bancos europeos), es probable que el banco solicite **autenticación adicional (2FA)** y el proceso pueda tardar **varios minutos**.
- Recomendación operativa:
  - Para primera conexión: usa `date_from` con rango corto si tu UX lo permite.
  - Si necesitas histórico largo, asume mayor latencia y prepara UX (loading, mensajes, reintentos guiados).

### `product_types` (recomendación)
- En Widget: usa `product_types` para limitar el volumen cuando sea posible.
- Ejemplo: `"accounts,portfolios,cards"`.
- Si no se especifica, se recupera todo lo asociado a tu `api_key`.

### Recuperación de token invalidado (muy importante)
- `token` (opcional en `wr_conf`): si lo aportas, el widget **preselecciona** el banco asociado y pide login.
- Útil cuando el token se invalida por:
  - cambio de contraseña,
  - o desafío 2FA pendiente.

---

## Backend callback (contrato mínimo)

Tu endpoint de callback:
- debe aceptar la carga enviada por el Widget,
- debe responder **siempre** (en éxito) con:

```json
{ "status": "ok" }
```

**Recomendación de persistencia**

- Guarda:
    - `operation_id`
    - `token`
    - `entity_code`
    - timestamps y estado del flujo
    - (opcional) payload completo (cifrado/seguro), o derivado normalizado

---

## Refrescos posteriores: usar API `/entities/`

Cuando ya tienes `token` + `code`, refresca con:

- `POST https://api.wealthreader.com/entities/`
- `Content-Type: application/x-www-form-urlencoded`
- Campos típicos:
    - `api_key` (obligatorio)
    - `code` (entity_code)
    - `token`
    - `product_types` (opcional)
    - `date_from` (opcional)
    - `only_balances` (opcional; si solo quieres saldos)

**Estrategia recomendada**

- “Refresh light”: `only_balances=true` si solo necesitas saldos.
- “Refresh full”: `only_balances=false` y usa `date_from` razonable.

---

## Política de errores y reintentos (para agentes LLM)

Regla general: **no todos los errores se tratan igual**.

### Clasificación práctica

- **No reintentar (requiere acción del usuario o cambio de input)**
    - credenciales incorrectas / password incorrecto,
    - parámetros inválidos (400 por formato),
    - falta de permisos (401 por `api_key` incorrecta).
- **Reintentar con backoff (errores temporales)**
    - entidad en mantenimiento,
    - fallos transitorios/timeout,
    - errores temporales de red.

### Buenas prácticas de retry

- Backoff exponencial con jitter.
- Límite duro de reintentos.
- Si el error sugiere que el token necesita re-login: deriva al Widget con `wr_conf.token=<token>` para que el usuario recupere acceso.

---

## Guardrails para agentes LLM (muy recomendado)

- No pedir nunca credenciales bancarias al usuario; el login ocurre en el Widget.
- No usar endpoints “Advanced” salvo indicación explícita.
- No loguear `api_key` ni `token` en texto plano.
- Antes de llamar a la API, valida:
    - `api_key` presente
    - `token` presente (para refrescos)
    - `code` (entity_code) válido
    - `date_from` en formato correcto
- Preferir `product_types` explícito para limitar volumen.

---

## Recetas rápidas

### Registrar dominio + callback (Widget)

1. Define tu callback y publícalo (HTTPS).
2. Llama a `/domains/` con `method=add`, `tokenize=1`, `domain`, `url_callback`, `access_type=widget`.

### Conectar banco (Widget)

1. Genera `operation_id`.
2. Construye `wr_conf` y carga el iframe.
3. Espera:
    - callback backend con datos,
    - mensaje “flow completed” en frontend.

### Refrescar datos (API)

1. Obtén `token` + `code` guardados.
2. Llama a `/entities/` con filtros (product_types, date_from).
3. Interpreta errores según política (retry vs re-login).

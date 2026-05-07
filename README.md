# Mini Translate

A lightweight KDE Plasma 6 translation widget that lives in your system tray.

Click the icon, type text, get translations. Supports multiple translation sources including OpenAI-compatible APIs.

## Features

- System tray widget - always accessible
- Multiple translation sources (Google Translate, OpenAI-compatible APIs, etc.)
- GET & POST request support with custom headers and body templates
- `{{text}}`, `{{target}}`, `{{source}}` placeholders in request body
- JSON result path extraction (e.g. `choices[0].message.content`)
- Auto-translate on Enter / on Paste (configurable)
- Translation history (SQLite, up to 200 entries)
- 14 languages supported
- Stop button to cancel in-progress requests

## Screenshots

<!-- TODO: Add screenshots -->
<!-- ![Main UI](screenshots/main.png) -->
<!-- ![Settings](screenshots/settings.png) -->

## Requirements

- KDE Plasma 6.x
- Qt 6.x

## Installation

### Quick Install

```bash
git clone https://github.com/YOUR_USERNAME/mini-translate.git
cd mini-translate/linux-kde
chmod +x install.sh
./install.sh
```

### Manual Install

```bash
kpackagetool6 -t Plasma/Applet -i package
```

Then add "Mini Translate" to your system tray panel.

### Upgrade

```bash
kpackagetool6 -t Plasma/Applet -u package
```

Then restart Plasma:

```bash
systemctl --user restart plasma-plasmashell
```

### Uninstall

```bash
kpackagetool6 -t Plasma/Applet -r mini-translate
```

## Configuration

Right-click the tray icon → Configure Mini Translate

### Translation Sources

| Field | Description |
|-------|-------------|
| Name | Display name for this source |
| Enabled | Whether this source is active |
| URL | API endpoint URL |
| POST | Check for POST requests, uncheck for GET |
| Content-Type | Request content type (POST only) |
| Body | Request body template (POST only) |
| Headers | Extra headers as JSON |
| Result Path | JSON path to extract translation from response |

### Placeholders

Use these in URL and Body fields:

| Placeholder | Replaced with |
|-------------|---------------|
| `{{text}}` | Input text (JSON-escaped for POST body) |
| `{{text_url}}` | Input text (URL-encoded for GET queries) |
| `{{target}}` | Target language code |
| `{{source}}` | Source language code |

### Result Path Syntax

| Path | Extracts |
|------|----------|
| `choices[0].message.content` | OpenAI-compatible response |
| `[0][*][0]` | Google Translate response |
| `data.translations[0].translatedText` | Nested object path |

### Example: OpenAI-Compatible API

```
URL:     https://api.example.com/v1/chat/completions
Method:  POST
Content-Type: application/json
Body:    {"model":"gpt-4o-mini","messages":[{"role":"user","content":"Translate to {{target}}: {{text}}"}],"stream":false,"max_tokens":1000,"temperature":0.1}
Headers: {"Authorization": "Bearer YOUR_API_KEY"}
Path:    choices[0].message.content
```

### Example: Google Translate

```
URL:     https://translate.googleapis.com/translate_a/single?client=gtx&sl=auto&tl={{target}}&dt=t&q={{text_url}}
Method:  GET
Path:    [0][*][0]
```

### Behavior Settings

- **Auto-translate on Enter** - Press Enter to translate (Shift+Enter for newline)
- **Auto-translate on Paste** - Automatically translate after pasting text

## Languages

Auto Detect, Chinese, English, Japanese, Korean, French, German, Spanish, Russian, Portuguese, Italian, Arabic, Vietnamese, Thai

## Notes

- `stream: true` in request body is automatically converted to `stream: false` because QML's XMLHttpRequest does not support streaming responses
- Special characters in `{{text}}` are automatically JSON-escaped for POST bodies
- `{{text_url}}` should be used in GET URLs for proper URL encoding

## License

GPL-3.0-or-later
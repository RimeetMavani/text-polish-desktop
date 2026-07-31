# AI Rewriter

A premium, lightweight, system-wide AI-powered text rewriter built with **Tauri v2** and **Rust**. 

Select text in any application (web browser, text editor, chat client, etc.), hit a configured keyboard shortcut, and let the AI rewrite it in place. The transformed text is automatically copied to your clipboard, ready to be pasted.

---

## 🚀 Key Features

*   **Zero-Click Text Capture**: Uses virtual keystroke simulation and a clipboard sentinel polling mechanism to capture the selected text instantly.
*   **Failover-Enabled Provider Chain**: Configures multiple AI providers (Anthropic, OpenAI, Google Gemini, and OpenAI-compatible endpoints like Groq, Ollama, DeepSeek, or OpenRouter) with customizable priority orders. If one fails, it automatically tries the next.
*   **Cooldown System**: Restricts failing providers for 2 minutes to prevent lag during subsequent shortcut triggers.
*   **Custom Rewrite Styles**: Creates custom rules (e.g., *Grammar Fix*, *Professional Polish*, *Summarize*) with specific system prompts, and registers them dynamically as global OS hotkeys.
*   **Tray-First UI**: Runs quietly in the system tray. Close the settings window, and it remains active in the background. Access settings or exit anytime from the tray context menu.
*   **Privacy Centric**: All API keys and settings are stored locally on your machine in the OS-native app config folder (`config.json`). No external servers are involved.

---

## 🛠️ How It Works (Under the Hood)

When you trigger a registered shortcut (e.g., `Ctrl` + `Alt` + `G`):

```mermaid
sequenceDiagram
    participant User as User / OS
    participant App as AI Rewriter (Rust Engine)
    participant OS_Clip as OS Clipboard
    participant AI as AI Provider (API)
    
    User->>App: Press Global Shortcut
    Note over App: Lock: set busy=true
    App->>OS_Clip: Store old clipboard state & write Sentinel Value
    Note over App: Release keyboard modifiers (Alt, Shift)
    App->>User: Simulate Ctrl+C
    loop Every 50ms (max 1s)
        App->>OS_Clip: Poll clipboard value
    end
    Note over App: Selection captured successfully
    App->>AI: Send prompt + selection (failover chain)
    AI-->>App: Return transformed text
    App->>OS_Clip: Write transformed text to clipboard
    App->>User: Show system notification ("Done")
    Note over App: Unlock: set busy=false
    User->>User: Press Ctrl+V to paste
```

1.  **Selection Capture**: The engine writes a Unicode sentinel (`\u{200B}__AI_REWRITER_SENTINEL__\u{200B}`) to your clipboard, releases keyboard modifiers, and simulates a `Ctrl+C` keystroke. It polls the clipboard until the sentinel is overwritten (indicating text was selected and copied).
2.  **API Fallback Routing**: The captured text is dispatched to your configured AI provider. If the request fails (e.g. rate limits or server errors), the provider goes on a 2-minute cooldown, and the engine automatically falls back to your next priority provider.
3.  **Output Paste**: Once the AI returns the response, the text is written to your clipboard and a desktop notification is shown.

---

## 📂 Project Structure

```text
├── src/
│   └── index.html           # Settings interface (HTML/JS/Vanilla CSS)
├── src-tauri/
│   ├── src/
│   │   ├── main.rs          # Tauri app setup, tray icon, global shortcuts, command routing
│   │   ├── config.rs        # App settings management & local file persistency
│   │   ├── engine.rs        # Shortcut workflow, keystroke simulation, selection capture loop
│   │   └── providers.rs     # API clients (Anthropic, OpenAI, Gemini, Custom HTTP parser)
│   ├── Cargo.toml           # Backend dependencies (arboard, enigo, reqwest, serde)
│   └── tauri.conf.json      # Tauri application bundle parameters
├── RUN-AI-REWRITER.bat      # Development runner helper
├── BUILD-INSTALLER.bat      # Native production installer build script
└── package.json             # NPM build scripts and dependencies
```

---

## ⚙️ Development and Build

### Prerequisites
*   [Node.js](https://nodejs.org/) (for frontend bundling tools)
*   [Rust & Cargo](https://www.rust-lang.org/) (for compiling the Tauri app)

### Run in Development Mode
You can start the app in debug/development mode with hot-reloading:
```bash
npm install
npm run dev
```
Alternatively, on Windows, double-click **`RUN-AI-REWRITER.bat`**. It will automatically detect or download Rust (via `winget`), install dependencies, and spin up the Tauri development server.

### Build Production Installer
To bundle the application into a standalone Windows installer (`.exe`):
```bash
npm run build
```
Alternatively, double-click **`BUILD-INSTALLER.bat`**. The built installer will be generated inside:
`src-tauri/target/release/bundle/nsis/`

---

## 🔧 Configuration

All settings are managed via the GUI interface, which opens automatically upon launching the application.

1.  **Add a Provider**: Set up your credentials.
    *   **Anthropic**: Needs a model name like `claude-3-5-sonnet-20241022` and an API key.
    *   **OpenAI**: Needs a model name like `gpt-4o` and an API key.
    *   **Google Gemini**: Needs a model name like `gemini-1.5-pro` and an API key.
    *   **OpenAI-Compatible**: Use this for services like **Groq**, **DeepSeek**, **OpenRouter**, or local **Ollama** servers. Specify the custom base URL (e.g., `http://localhost:11434/v1` for Ollama).
2.  **Add a Style**:
    *   Define a unique name (e.g., *Sarcastic Tone*).
    *   Bind it to a shortcut (e.g., `ctrl+alt+s`).
    *   Select a preferred provider or let it default to the priority order list.
    *   Write the system prompt instructions.
3.  **Click Save Settings**: The shortcuts are registered instantly across the system.

# quectel-pi-ai-assistant

Voice AI assistant for the Quectel Pi. It uses Gemini Live, the Pi microphone,
and its speaker.

## Run

Set the Gemini API key and start the assistant:

```bash
export GEMINI_API_KEY="your-api-key"
python app.py
```

## Start automatically at boot

On the Quectel Pi, from an ADB root shell, run the setup script from the project
directory. It creates the Python virtual environment, installs requirements,
prompts for the Gemini API key, and installs/enables a systemd service that runs
as `m2`. Enter the key at that hidden prompt during the first setup; it is saved
with restricted permissions to `/home/m2/.config/quectel-pi-ai-assistant/service.env`
(not in the project):

```bash
cd /home/m2/Downloads/quectel-pi-ai-assistant
bash setup_service.sh
```

To change the key later, edit `/home/m2/.config/quectel-pi-ai-assistant/service.env`
and run `systemctl restart quectel-pi-ai-assistant`. The installer prints these
instructions when setup completes.

Check the service and its logs with:

```bash
systemctl status quectel-pi-ai-assistant
journalctl -u quectel-pi-ai-assistant -f
```

Stop it or disable startup with:

```bash
systemctl disable --now quectel-pi-ai-assistant
```

## Create a reminder

Speak naturally, for example:

> "Remind me tomorrow at 8 AM to start my morning workout."

Gemini calls the local `create_reminder` tool. Reminders are stored in SQLite at
`~/.quectel-pi-ai-assistant/reminders.db` and are spoken aloud when due.

## To-dos and notes

Use natural requests such as:

- "Add buy groceries to my to-do list."
- "What's on my to-do list?"
- "Mark buy groceries as done."
- "Take a note: the workshop starts at 9 AM."
- "Find my note about the workshop."

To-dos and notes are stored locally in the same SQLite database. The assistant
can list and complete to-dos, and list or search saved notes.

## Current information

The assistant has dedicated current-weather and recent-news tools. Ask, for
example, "What's the weather in Paris?" or "What's the latest news about AI?"
Weather is provided by Open-Meteo and headlines by BBC News RSS feeds; both use
Python's standard library and do not require separate API keys. The general
DuckDuckGo Instant Answer tool remains available for other queries but is not
full web search and may return no results. Traffic data is not currently
supported.

## Tests

Run the test suite from the project root:

```bash
python -m unittest discover -v
```
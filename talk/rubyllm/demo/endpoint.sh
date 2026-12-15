# Source in a fresh shell before starting Rails. Inject the key via your secret store.
: "${ACTIVEAGENTS_API_KEY:?Set the workspace key first}"
export OTEL_TRACES_EXPORTER=otlp
export OTEL_EXPORTER_OTLP_TRACES_ENDPOINT=\
"https://api.activeagents.ai/v1/traces"
export OTEL_EXPORTER_OTLP_TRACES_HEADERS=\
"Authorization=Bearer%20${ACTIVEAGENTS_API_KEY}"

use laravel::{Application, http::client};
use opentelemetry::trace::TraceContextExt;
use serde_json::{Value, json};
use tracing::{Instrument, Span, field::Empty, info_span};
use tracing_opentelemetry::OpenTelemetrySpanExt;

const MODEL: &str = "llama3.2:latest";
const ISSUE: &str = "Checkout returns 500 when a gift card covers the full total";
const INSTRUCTION: &str = "Triage this issue. Reply with exactly one component: auth, checkout, or search.";
type Error = Box<dyn std::error::Error>;

async fn classify(model_url: &str, capture: bool) -> Result<String, Error> {
    let messages = json!([
        {"role": "system", "content": INSTRUCTION},
        {"role": "user", "content": ISSUE}
    ]);
    let span = if capture {
        info_span!("chat", gen_ai.operation.name = "chat", gen_ai.provider.name = "ollama",
            gen_ai.request.model = MODEL, gen_ai.input.messages = %messages,
            gen_ai.output.messages = Empty, gen_ai.usage.input_tokens = Empty,
            gen_ai.usage.output_tokens = Empty, otel.status_code = Empty)
    } else {
        Span::none()
    };
    let result = async {
        let response = client::post(model_url)
            .json(json!({"model": MODEL, "messages": messages, "stream": false,
                "options": {"num_predict": 24, "temperature": 0}}))
            .await?;
        if !response.successful() {
            return Err(format!("Ollama returned HTTP {}", response.status()).into());
        }
        let body: Value = response.json()?;
        let answer = body["message"]["content"].as_str().ok_or("missing model answer")?;
        let output = json!([{"role": "assistant", "parts": [{"type": "text", "content": answer}]}]);
        span.record("gen_ai.output.messages", output.to_string());
        span.record("gen_ai.usage.input_tokens", body["prompt_eval_count"].as_i64());
        span.record("gen_ai.usage.output_tokens", body["eval_count"].as_i64());
        Ok(answer.to_owned())
    }.instrument(span.clone()).await;
    span.record("otel.status_code", if result.is_ok() { "OK" } else { "ERROR" });
    result
}

#[tokio::main]
async fn main() -> Result<(), Error> {
    let capture = match std::env::args().nth(1).as_deref() {
        None => true,
        Some("--http-only") => false,
        _ => return Err("usage: tracker-trace [--http-only]".into()),
    };
    let model_url = std::env::var("OLLAMA_CHAT_URL")
        .unwrap_or_else(|_| "http://127.0.0.1:11434/api/chat".into());
    let app = Application::configure().create();
    let logs = app.init_logging()?;
    let root = if capture {
        info_span!("invoke_agent IssueTriage", gen_ai.operation.name = "invoke_agent",
            gen_ai.agent.name = "IssueTriage", otel.status_code = Empty)
    } else {
        info_span!("triage")
    };
    let trace_id = root.context().span().span_context().trace_id();
    let answer = app.scope(async || classify(&model_url, capture).await)
        .instrument(root.clone()).await;
    root.record("otel.status_code", if answer.is_ok() { "OK" } else { "ERROR" });
    drop(root);
    drop(logs); // Flush the batch before anyone looks up its trace ID.
    println!("trace_id={trace_id} answer={}", answer?);
    Ok(())
}

# The talk: From agent traces to agent evals

**Latest rehearsal** · [From RubyLLM traces to Rails tests](rubyllm/README.md) includes the editable [Keynote deck](rubyllm/SF-Ruby.key), an offline browser version, presenter notes and the RubyLLM demo.

## Original walkthrough

The slides for the SF Ruby meetup talk this app was built for (December 15,
at Sentry). The demo they stage is the four-part runbook in the
[repository README](../README.md).

Open `slides.html` in a browser. Arrow keys or a click move through the
deck, a slide's click steps play first, and `N` shows the speaker notes.

## What is here

| Path | What it is |
|---|---|
| `slides.html` | The whole deck as one page, built from the files below |
| `deck/deck.json` | The deck's index: title, slide order, sections, typefaces |
| `deck/deck.css` | The styles every slide shares |
| `deck/slides/` | One HTML fragment per slide, speaker notes in its `<aside>` |
| `assets/` | The mascot and the screenshots, taken from real runs of this app |
| `build.rb` | Rebuilds `slides.html` after a slide is edited: `ruby talk/build.rb` |

The deck is authored as a Claude slides artifact, and `deck/` is that
artifact's source. Images there are stored with the artifact and referenced
by id (`/_blob/...`); `build.rb` maps each id to its file in `assets/`. The
page it builds is a plain reading and presenting copy: it lays the slides
out with the same CSS but is not the artifact's own viewer, so spacing can
differ slightly.

## Before presenting

- `[Your name]` on the cover and `[Your name] · [where to find you]` on the
  last slide are placeholders.
- The evaluation screenshots show the dashboard as of Active Agent 1.10.
- The figures on "One small tool, measured" and "It looked right. It was
  wrong." come from rehearsal runs through OpenRouter, recorded in the
  repository README. Measure again on the day's models.

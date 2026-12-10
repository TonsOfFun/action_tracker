#!/usr/bin/env ruby
# frozen_string_literal: true

# Builds talk/slides.html, a single page that shows the deck in a browser,
# from the deck's source files in talk/deck. Run it after editing a slide:
#
#   ruby talk/build.rb
#
# The deck is authored as a Claude slides artifact: one HTML fragment per
# slide, shared CSS, and an index that orders them. Images there are stored
# with the artifact and referenced by id; ASSETS maps each id to its copy in
# talk/assets.
require "json"

ROOT = __dir__
ASSETS = {
  "eadbd4b154fde8e3c8114197d6834e8f" => "assets/mascot.png",
  "f87392555400addc728361223770445d" => "assets/tracker-interface.png",
  "2b30b26d90f3e9d2631a6d1a778e0fca" => "assets/trace.png",
  "b75c0ef3ff6e4cb55f01767356f3f498" => "assets/evaluation-report.png",
  "36820e69a4a7c2268b63c9f16c9267a6" => "assets/scenario-page.png"
}.freeze

deck = JSON.parse(File.read(File.join(ROOT, "deck/deck.json"), encoding: "UTF-8"))
css = File.read(File.join(ROOT, "deck/deck.css"), encoding: "UTF-8")
fonts = deck.fetch("faces").values.map { |face| face["href"] }.compact.uniq

slides = deck.fetch("order").map do |id|
  html = File.read(File.join(ROOT, "deck/slides/#{id}.html"), encoding: "UTF-8")
  html.gsub(%r{/_blob/(\h+)}) { ASSETS.fetch(Regexp.last_match(1)) }
end

File.write(File.join(ROOT, "slides.html"), <<~HTML, encoding: "UTF-8")
  <!doctype html>
  <html lang="en">
  <head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>#{deck.fetch("title")}</title>
  #{fonts.map { |href| %(<link rel="stylesheet" href="#{href}">) }.join("\n")}
  <style>
  * { margin: 0; box-sizing: content-box; }
  html, body { height: 100%; background: #111; overflow: hidden; }
  #stage { position: absolute; left: 50%; top: 50%; width: 1920px; height: 1080px; transform-origin: center; }
  section { position: absolute; inset: 0; width: 1664px; height: 824px; overflow: hidden; visibility: hidden; }
  section.current { visibility: visible; }
  section > aside { display: none; }
  body.notes section.current > aside { display: block; position: absolute; left: 0; right: 0; bottom: 0; padding: 24px 128px;
    background: rgba(17, 17, 17, 0.92); color: #f5e6d3; font: 26px/1.4 Inter, Arial, sans-serif; }
  x-connector { display: block; height: 4px; background: currentColor; }
  #{css}
  </style>
  </head>
  <body>
  <div id="stage">
  #{slides.join("\n")}
  </div>
  <script>
  // Arrow keys or a click move through the deck; a slide's click steps
  // (class "fragment") are shown first. N shows the speaker notes.
  const slides = [...document.querySelectorAll("section")]
  let index = Math.max(0, slides.findIndex(slide => "#" + slide.id === location.hash))
  const show = () => {
    slides.forEach((slide, i) => slide.classList.toggle("current", i === index))
    history.replaceState(null, "", "#" + slides[index].id)
  }
  const pending = () => [...slides[index].querySelectorAll(".fragment:not(.visible)")]
  const forward = () => {
    const waiting = pending()
    if (waiting.length) {
      const step = waiting[0].dataset.fragmentIndex
      waiting.filter(el => el.dataset.fragmentIndex === step).forEach(el => el.classList.add("visible"))
    } else if (index < slides.length - 1) { index += 1; show() }
  }
  const back = () => {
    slides[index].querySelectorAll(".fragment").forEach(el => el.classList.remove("visible"))
    if (index > 0) { index -= 1; show() }
  }
  const fit = () => {
    const scale = Math.min(innerWidth / 1920, innerHeight / 1080)
    document.getElementById("stage").style.transform = `translate(-50%, -50%) scale(${scale})`
  }
  addEventListener("keydown", event => {
    if (["ArrowRight", "ArrowDown", " ", "PageDown"].includes(event.key)) forward()
    if (["ArrowLeft", "ArrowUp", "PageUp"].includes(event.key)) back()
    if (event.key.toLowerCase() === "n") document.body.classList.toggle("notes")
  })
  addEventListener("click", forward)
  addEventListener("resize", fit)
  fit(); show()
  </script>
  </body>
  </html>
HTML

puts "Wrote talk/slides.html: #{slides.size} slides."

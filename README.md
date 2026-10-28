# A2I and personal presentations with Touying

An A2I theme for **Touying 0.8.0** and Typst 0.15.1 or later. It preserves the Beamer template's Oxford blue, logos, title artwork, and 16:9 format. Touying handles headings, slides, reveals, and numbering.

An alternative **personal theme** uses the same slide layout and commands, with warm cream paper (`#f7f4eb`), charcoal ink (`#343633`), fine drawing-sheet rules, and short datum ticks. Text uses Routed Gothic, paired with Lete Sans Math. Inline code and code blocks use Iosevka. Strong text uses a muted teal accent because Routed Gothic has no bold face.

## Local files

Fonts, artwork, presentation media, reference PDFs, generated output, and ZIP archives are ignored by Git. After cloning, restore `assets/`, presentation images and `assets/` directories, and any reference `papers/` from a separate copy before compiling the affected slides.

For the personal theme, place [Routed Gothic](https://github.com/dse/routed-gothic) regular and italic and [Lete Sans Math](https://github.com/abccsss/LeteSansMath) regular and bold in `fonts/`, together with their SIL Open Font Licenses. Create the export directories before compiling:

```sh
mkdir -p output/pdf output/html
```

## Start a personal presentation

Copy the personal starter and point Typst at the local fonts:

```sh
cp -R presentations/personal-starter presentations/my-personal-talk
typst watch --root . --font-path fonts presentations/my-personal-talk/starter.typ output/pdf/my-personal-talk.pdf
```

The starter includes a title, a reveal, two columns with equations and a footnote, and a charcoal closing slide. Preview it with:

```sh
typst compile --root . --font-path fonts presentations/personal-starter/starter.typ output/pdf/personal-starter.pdf
```

Use `/personal.typ` instead of `/a2i.typ`, and `personal-theme` instead of `a2i-theme`:

```typst
#import "@preview/touying:0.8.0": *
#import "/personal.typ": personal-theme, title-slide, focus-slide

#show: personal-theme.with(
  config-info(
    title: [Your presentation title],
    author: [Your name],
    date: [October 2026],
  ),
)

#title-slide()

== Your first slide

The first idea.

#focus-slide[Questions?]
```

The default font sizes, 320 × 180 mm pages, margins, slide numbering, reveals, and `title-slide` / `focus-slide` arguments follow the A2I theme. The personal title slide uses a wider text area and accepts the same optional `subtitle` and `institution` metadata. Override the typefaces with `font:`, `math-font:`, and `code-font:` in `personal-theme.with(...)`, or the corresponding `--input 'font=...'`, `--input 'math-font=...'`, and `--input 'code-font=...'` options for the starter. Add `--input handout=true` to compile a handout.

Keep local copies of the text and math font files and their licenses in `fonts/`, and load them with `--font-path fonts`. Code uses the installed Iosevka font, available on macOS with `brew install --cask font-iosevka`. On a machine without Iosevka, set `code-font: "DejaVu Sans Mono"` to use Typst's bundled code font. In the web app, upload `personal.typ`, `personal-style.typ`, `slide-subtitles.typ`, `auto-fit.typ`, the font files, and your presentation folder, and either supply Iosevka or override `code-font`. Set the Typst project root to this repository when using an editor.

## Start a presentation

Each presentation and its images live together under `presentations/`. Copy the starter folder from the repository root:

```sh
cp -R presentations/starter presentations/my-talk
typst watch --root . presentations/my-talk/starter.typ output/pdf/my-talk.pdf
```

Edit the copied source. You can rename the file; its imports and local images will still work.

```typst
#import "@preview/touying:0.8.0": *
#import "/a2i.typ": a2i-theme, title-slide, focus-slide

#show: a2i-theme.with(
  font: "Charter",
  config-info(
    title: [Your presentation title],
    author: [Your name],
    institution: [Applied Artificial Intelligence Lab],
    date: [October 2026],
  ),
)

#title-slide()

== Your first slide

The first idea.

#pause

The next idea, revealed on a click.

== Another slide

- First point
- Second point

#focus-slide[Questions?]
```

Use `== Heading` to start a slide. Top-level `= Section` headings organise the deck; `=== Subheading` headings belong inside a slide. The title slide is explicit: call `#title-slide()` after configuring the metadata.

## Compile and present

Run commands from the repository root:

```sh
typst compile --root . presentations/starter/starter.typ output/pdf/starter.pdf
typst compile --root . presentations/example/example.typ output/pdf/example.pdf
typst compile --root . presentations/rg-wm-hallucinations/starter.typ output/pdf/rg-wm-hallucinations.pdf
```

`--root .` allows presentations to import the shared theme as `/a2i.typ`. Set your editor's Typst project root to this repository too. In the web app, upload the shared theme files, `assets/`, and the presentation folders while preserving their structure.

For browser presentation with animated GIFs, use the Touying exporter to create HTML. From the repository root:

```sh
touying compile presentations/supervision-meetings/starter.typ --root . --font-paths fonts --format html --output output/html/supervision-meetings.html
```

Or, from `presentations/supervision-meetings/`:

```sh
touying compile starter.typ --root ../.. --font-paths ../../fonts --format html --output ../../output/html/supervision-meetings.html
```

Open `output/html/supervision-meetings.html` in a browser. The HTML embeds the slide images, including GIF animations. Keep `--root` pointed at the repository: without it, Touying looks for `/personal.typ` inside the presentation folder and fails with `file not found`. The exporter's font option is `--font-paths` (plural), unlike the Typst CLI's `--font-path`.

All package imports use Typst's normal cache. To download Touying and its dependencies initially, run this in a regular terminal:

```sh
typst eval '{ import "@preview/touying:0.8.0"; "Touying ready" }'
```

Typst downloads published packages on demand. There are no vendored package sources or custom package paths. See [Typst's package documentation](https://github.com/typst/packages#downloads).

The web app detects the 16:9 pages automatically. Use **Present** or **View > Present**; built-in presentation mode requires Typst Pro. See [presentation mode](https://typst.app/docs/web-app/presentation-mode/).

## Reveals and handouts

Use Touying's `#pause`, `#uncover("2-")[...]`, `#only("2")[...]`, or `#item-by-item[...]` directly. Pauses produce additional PDF pages; the displayed slide number stays the same across reveal steps.

The supplied sources read an optional `handout` input:

```sh
typst compile --root . presentations/starter/starter.typ output/pdf/starter-handout.pdf --input handout=true
```

For a new source, enable the same option by adding this argument to `a2i-theme.with(...)`:

```typst
config-common(handout: sys.inputs.at("handout", default: "false") == "true"),
```

Handout mode keeps the final reveal of each slide by default. The starter has five presentation pages and four handout pages. Its two numbered content slides are numbered 1 and 2; title and focus slides hide and freeze the slide counter. Footnotes follow Touying's default of restarting on each slide.

See Touying's [reveal documentation](https://touying-typ.github.io/docs/tutorials/dynamic/simple) and [handout mode](https://touying-typ.github.io/docs/tutorials/dynamic/handout).

## Typography and layouts

Both themes support an optional subtitle beneath the slide heading and above the header rule. Add `slide-subtitle` to your theme import, then use it immediately after the slide heading:

```typst
#import "/personal.typ": personal-theme, title-slide, focus-slide, slide-subtitle

// After your theme setup:
== Progress since last meeting
#slide-subtitle[World model training]

Your slide content.
```

For A2I, import `slide-subtitle` from `/a2i.typ` instead. Subtitles use the theme's text font at 15pt, in muted grey or blue-grey. They repeat across reveals and are omitted on slides without a `slide-subtitle` call. The header rule and content margins stay in place. Ordinary `=== Subheading` headings still appear inside the slide body. When using an explicit `#slide[...]` wrapper, put the `#slide-subtitle[...]` call inside that wrapper.

Change the title-slide font size directly:

```typst
#title-slide(title-size: 30pt)
```

The default is 36pt. The title accepts ordinary styled Typst content, and `config-info` also supports an optional `subtitle`.

Body text defaults to 20pt. **Both themes automatically shrink overflowing slide content to fit.** Write ordinary `== Heading` slides as before; no fitting wrapper is needed. Text and equations shrink and reflow, and images scale down while keeping their bottom-centre alignment. Content that already fits retains its normal size. Headers, slide subtitles, footnote entries, title slides and focus slides keep their own sizing.

Disable automatic fitting for a whole deck with `auto-fit: false` in `a2i-theme.with(...)` or `personal-theme.with(...)`. To disable it for one slide:

```typst
== A slide with a fixed layout

#slide(config: config-common(auto-fit: false))[
  Your content.
]
```

You can still set a preferred body size for an individual slide. Automatic fitting only shrinks it further when needed:

```typst
== A dense slide

#slide(setting: body => text(size: 18pt, body))[
  Your content.
]
```

For columns, write `#cols[Left][Right]`, or use `#slide(composer: (3fr, 2fr))[Left][Right]` when you want unequal widths. Ordinary Typst lists, equations, images, and footnotes work inside slides.

Both themes align images at `center + bottom` by default within their layout container. This applies to slide content; the A2I header logo and title artwork keep their own positioning. To change the alignment on an individual slide, scope a show rule around its content:

```typst
== A slide with images at the top

#[
  #show image: align.with(center + top)
  #image("photo.jpg", height: 65mm)
]
```

Content starts below the header and stays anchored across reveals. Automatically fitted slides use the available body height to choose their size. Touying's separate overflow detector is disabled for these slides because its unbounded measurement conflicts with fitting. It remains enabled when automatic fitting is disabled. Absolutely positioned title/focus layouts do not use flow-based overflow detection.

Charter is the default font and must be available on the compiling system. The verified portable alternative is **Libertinus Serif**, bundled with Typst. All supplied sources read a font input:

```sh
typst compile --root . presentations/starter/starter.typ output/pdf/starter.pdf --input 'font=Libertinus Serif'
```

You can also set `font: "Libertinus Serif"` in the theme configuration. Math uses the bundled New Computer Modern Math font. Run `typst fonts` to see local families; web font availability is separate.

To finish with a photograph, construct the image beside your presentation and pass it through Touying's standard page configuration:

```typst
#focus-slide(config: config-page(
  background: image("photo.jpg", width: 100%, height: 100%, fit: "cover"),
))[Thank you!]
```

## Files and checks

- `a2i.typ` defines the Touying theme and its A2I title/focus layouts.
- `a2i-brand.typ` contains the colours, dimensions, typography, and visual components.
- `personal.typ` and `personal-style.typ` define the alternative personal theme.
- `slide-subtitles.typ` provides optional header subtitles for both themes.
- `auto-fit.typ` fits overflowing slide bodies while preserving header and image alignment.
- `fonts/` holds local copies of the personal theme's text and math fonts with their licenses (ignored by Git).
- `presentations/starter/` is the folder to copy for new presentations.
- `presentations/personal-starter/` is the folder to copy for personal presentations.
- `presentations/example/` preserves all eight slides of the original December 2021 Beamer example.
- `presentations/rg-wm-hallucinations/` contains the migrated research presentation.

GOALS is removed from the working title artwork. The original `beamer.zip` is retained separately.

Once the local fonts and assets are restored, run `python3 scripts/check.py` to compile the presentations with default and portable fonts, check handouts and 16:9 pagination, test both copied starters, and verify reveal numbering, equation counters, footnotes, subtitles, and stable content placement in both themes. Fitting checks cover dense and sparse slides, image centring, columns and a per-slide opt-out. Personal defaults also compile with system fonts disabled to check the local fonts. No package files are modified.

The theme uses the [Touying theme API](https://touying-typ.github.io/docs/tutorials/build-your-own-theme). The old `a2i.with(...)`, positional `slide("Title")[...]`, and `closing-slide()` API has been replaced by the configuration and heading syntax above.

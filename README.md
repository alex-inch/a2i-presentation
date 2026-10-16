# A2I presentations with Touying

An A2I theme for **Touying 0.8.0** and Typst 0.15.1 or later. It preserves the Beamer template's Oxford blue, logos, title artwork, and 16:9 format. Touying handles headings, slides, reveals, and numbering.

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

Change the title-slide font size directly:

```typst
#title-slide(title-size: 30pt)
```

The default is 36pt. The title accepts ordinary styled Typst content, and `config-info` also supports an optional `subtitle`.

Body text defaults to 20pt. For an individual dense slide, use Touying's standard `slide` function with a setting:

```typst
== A dense slide

#slide(setting: body => text(size: 18pt, body))[
  Your content.
]
```

For columns, write `#cols[Left][Right]`, or use `#slide(composer: (3fr, 2fr))[Left][Right]` when you want unequal widths. Ordinary Typst lists, equations, images, and footnotes work inside slides.

Content starts below the header and stays anchored across reveals. Touying's overflow detection is enabled for content slides; split an overfull slide or reduce its content before changing the font size. Absolutely positioned title/focus layouts do not use flow-based overflow detection.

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
- `presentations/starter/` is the folder to copy for new presentations.
- `presentations/example/` preserves all eight slides of the original December 2021 Beamer example.
- `presentations/rg-wm-hallucinations/` contains the migrated research presentation.

GOALS is removed from the working title artwork. The original `beamer.zip` is retained separately.

Run `python3 scripts/check.py` to compile the presentations with default and portable fonts, check handouts and 16:9 pagination, test a copied starter, and verify reveal numbering, equation counters, footnotes, and stable content placement. No package files are modified.

The theme uses the [Touying theme API](https://touying-typ.github.io/docs/tutorials/build-your-own-theme). The old `a2i.with(...)`, positional `slide("Title")[...]`, and `closing-slide()` API has been replaced by the configuration and heading syntax above.

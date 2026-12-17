# ipeaplot 2.0.0

Version 2 is a rewrite of the package. The functions of version 1 were removed
or replaced; code written for version 1 will not run (see "Migrating from version 1" below).
The standards now come from two sources: the Ipea Editorial Manual and the
variations identified in 2,830 charts published by Ipea between 2024 and 2026.

  * Requires 'ggplot2' >= 4.0.0 and R >= 4.1.0. Dependencies on 'paletteer', 'ggthemes', 'rlang' and 'checkmate' were dropped; 'systemfonts' was added.
  * New `ipea_style()` and `ipea_styles()`: the specification of each editorial style. `"ipea"` (the default) is a generic style with what is common to all publications; `"td"`, `"nt"`, `"livro"` and `"relatorio"` follow *Texto para Discussao*, *Nota Tecnica*, books and reports.
  * New `ipea_colors()`: the palettes are now fixed sets of colours, in the order used in the legends of the publications, instead of interpolated ramps. `type = "sequential"` gives a ramp from dark to light for ordered or continuous data.
  * `ipea_pal()` now takes a style (`ipea_pal("td")`) instead of a palette name.
  * `scale_colour_ipea()` and `scale_fill_ipea()` were rewritten, with explicit discrete (`_d`) and continuous (`_c`) versions. They no longer guess the type of the data nor change the guides of the plot.
  * New `ipea_font()`: returns the first font family installed among Frutiger, Helvetica and Arial, or the default sans-serif font of the system.
  * `theme_ipea()` was rewritten as a pure theme: it no longer adds scales nor changes layers, so it can be added at any point of the plot. Using the theme system of 'ggplot2' 4.0, it also carries the palette of the style and the defaults of the layers (1.5 pt lines, 2 mm circles as markers, bars filled with the first colour of the palette, 6 pt data labels). New arguments: `style`, `frame` (`"full"`, `"axes"`, `"none"`), `grid` (`"horizontal"`, `"vertical"`, `"both"`, `"none"`), `legend_position` and `family`. The arguments of version 1 (`axis_lines`, `grid.adjust`, `x_breaks`, `expand_y_limit`, `x_text_angle`, ...) were removed.
  * Markers of line charts are now circles, as in the publications, instead of squares.
  * The legend has no title and follows the Editorial Manual: 2 mm keys, 1 mm between key and text, 4 mm between entries.
  * New `label_ipea()`: number labels with a dot for thousands and a comma for decimals; years get no separator.
  * New `scale_x_ipea_continuous()` and `scale_y_ipea_continuous()`: continuous axes with the Ipea number format. `flush = TRUE` makes bars sit on the axis line.
  * New `scale_x_ipea_discrete()` and `scale_y_ipea_discrete()`: category axes with the ticks between the categories, as the Editorial Manual asks for bar charts.
  * New `draw_key_ipea_line()`: 4 mm wide line sample for legends.
  * New `save_ipea()`, which replaces `save_ipeaplot()`: saves the plot with the width of the style (164 mm, 124 mm for books or 144 mm for reports), in millimetres. The default format is now SVG, written with 'svglite' and with every text kept editable, as the Ipea Editorial asks; EPS, PDF, PNG, JPG and TIFF are also available. The format can come from the file extension. `ipea_style()` gained the default `height` of each style.
  * `save_ipea()` works on macOS without XQuartz, where the Cairo devices of R cannot be opened: PDF files are written with the Quartz device and EPS files with `postscript()`, limited to the standard PostScript fonts such as Helvetica.
  * New `geom_line_ipea()` and `geom_point_ipea()`: lines and points that use the first colour of the style when no colour is mapped; the line draws the 4 mm sample in the legend.
  * New `geom_text_ipea()`, which replaces `ipea_label_size()`: 6 pt data labels, with numbers already in the Ipea format. `where` places them above the bars or points, to the right of horizontal bars, or inside the bars, with a colour that contrasts with the fill.
  * `ipea_contrast_color()` now returns `"white"` or the ink colour of the styles (`"#231F20"`) instead of `"black"`.
  * New `scale_fill_ipea_highlight()` and `scale_colour_ipea_highlight()`: paint one or more categories with the highlight colour of the style and the others with its first colour.
  * New `labs_ipea()`: optional title block (numbering, title in bold and unit) and footer (`Fonte:`, `Elaboracao`, `Nota:`, `Obs.:`) inside the image, for figures that travel alone. The title block needs the 'marquee' package. Not meant for files sent to the Ipea Editorial, which asks for titles and sources in the text of the document.
  * New `ipea_lang()`: sets the language of the figures (`"pt"`, the default, `"en"` or `"es"`). The language decides the number format (`10.000,5` in Portuguese and Spanish, `10,000.5` in English) and the fixed words of `labs_ipea()` (`Fonte:`, `Source:`, `Fuente:` and so on). `label_ipea()`, the axis and colour scales, `geom_text_ipea()` and `labs_ipea()` gained a `lang` argument to change it in a single call. `decimal.mark` now defaults to `NULL` (follow the language) and still wins when given.
  * New README and a new vignette, *Introdução ao ipeaplot*, with three charts reproduced from Ipea publications.
  * New vignette *Livro de receitas: doze gráficos publicados pelo Ipea* (`cookbook`), written from scratch: twelve charts from Ipea publications of 2024 and 2025 redone with the package, each with the reference to the publication and the complete code. It replaces the cookbook of version 1. The larger data sets of the recipes are in `inst/extdata/cookbook`.
  * New `check_ipea()`: examines a finished plot and lists what departs from the standard (text sizes, line widths, colours outside the palette, bars that do not sit on the axis, number format, among others), with the function that fixes each item. It returns a data frame and does not change the plot.
  * Fixes after reproducing thirteen figures from Ipea publications: the legend key of bars is now a 2 mm square (it was drawn 1.8 mm wide and stretched to the height of the text); the line sample in the legend is now 4 mm wide (it was 3.2 mm); the dashed line type now has dashes and gaps of two line widths (`"22"`), as in the publications, instead of one; with `flush = TRUE` and an upper limit in `limits`, the axis now ends exactly at the limit; the highlight colour of the `"livro"` style is now the second colour of the palette (`"#0097C1"`); `check_ipea()` no longer counts the categories of a highlight scale as series and accepts the cross marker (shape 3).
  * `geom_text_ipea()` no longer lets the plotting area clip the labels: the label of the tallest or longest bar was cut when the axis left less than about 2.5 mm above it. It now runs over the frame instead. To make that rare, `flush = TRUE` now leaves 10% of room at the upper end of the axis (it was 5%), unless the upper limit is given.
  * New style `"relatorio"`, for reports: the palette of the books on a 144 mm page. `"livro"` now refers to books only (124 mm).
  * New `ipea_linewidth()`, `ipea_fontsize()` and `ipea_pointsize()`: convert the units of the Editorial Manual (points for lines and text, millimetres for markers) to the units of 'ggplot2', for layers that are not part of the package, such as a reference line or an annotation.
  * Fixes after reproducing fifteen more figures: the right margin of the plot is now 5 mm (it was 3 mm), so that the last label of an axis that ends at its limit, such as `100.000`, is no longer cut at the edge of the figure; `check_ipea()` now reports hollow bars (white, with an outline), which the publications use to tell two series apart, as a note instead of two warnings.
  * Fix: the colour bar of `scale_colour_ipea_c()` and `scale_fill_ipea_c()` was about 1 cm long and its labels overlapped, because it took its length from the 2 mm legend key of `theme_ipea()`. The continuous scales now bring their own colour bar, 40 mm long and 3 mm thick, along the legend; the new argument `guide` replaces it. Discrete legends do not change. `check_ipea()` has a new item, `colourbar`, which warns when a plot still has a short colour bar, as happens with `theme_ipea()` and a continuous colour without one of these scales. `check_ipea()` also no longer opens a graphics device of its own: outside an interactive session it used to leave a file `Rplots.pdf` in the working directory.
  * Known limitations: there is no data table under the chart, no two-level category axis, no partial frame with the top line, and no separators between categories.


## Migrating from version 1

Code written for version 1 does not run in version 2. To keep using version 1, install it from CRAN and do not update from GitHub.

| Version 1 | Version 2 |
|---|---|
| `theme_ipea()` adds scales and changes layers | `theme_ipea()` only sets the theme; axes are formatted with `scale_x_ipea_*()` and `scale_y_ipea_*()` |
| `theme_ipea(axis_lines = "half")` | `theme_ipea(frame = "axes")` (`"full"` and `"none"` also exist) |
| `theme_ipea(legend.position = "right")` | `theme_ipea(legend_position = "right")` |
| `theme_ipea(x_breaks = , y_breaks = )` | `breaks` in `scale_x_ipea_continuous()` and `scale_y_ipea_continuous()` |
| `theme_ipea(expand_x_limit = , expand_y_limit = )` | `flush = TRUE` or `expand` in the axis scales |
| `theme_ipea(x_text_angle = 90)` | `scale_x_ipea_discrete(angle = 90)` |
| `theme_ipea(grid.adjust = "vertical")` | `theme_ipea(grid = "vertical")` |
| thousands and decimal marks set inside `theme_ipea()` | `scale_*_ipea_continuous()`, `label_ipea()`, or `ipea_lang()` for the whole session |
| `scale_color_ipea(palette = "Blue")`, `scale_fill_ipea(palette = "Green")` | `scale_colour_ipea(style = "td")`, `scale_fill_ipea(style = "livro")`; with `theme_ipea("td")` and a mapped colour, no colour scale is needed |
| palettes `"TD"` and `"NT"` | styles `"td"` and `"nt"` |
| `ipea_pal(palette = )` | `ipea_pal(style)`; `ipea_colors()` returns the colours themselves |
| `save_ipeaplot(plot, file.name = "fig", format = c("png", "pdf"))`, in inches | `save_ipea("fig", plot, format = c("png", "pdf"))`; the default format is now SVG and the size is in millimetres |
| `geom_text(size = ipea_label_size())` | `geom_text_ipea()` |
| `ipea_contrast_color()` returns `"black"` or `"white"` | returns `"#231F20"` or `"white"`; `geom_text_ipea(where = "inside")` applies it |
| square markers in line charts | circles, as in the publications; use `shape = 15` for squares |
| fonts with 'showtext' and 'sysfonts' | `ipea_font()`, with 'systemfonts' |
| 'ggplot2' >= 3.4 | 'ggplot2' >= 4.0.0 |

Not carried over: the diverging and the named sequential palettes of version 1 (`"Red-Blue"`, `"Orange"`, `"Viridis"` and others). Version 2 has one qualitative and one sequential palette per editorial style.


# ipeaplot 1.0.0
  * `theme_ipea()`: axis/tick/border/gridlines now render at exactly 0.5pt, axis and legend text at exactly 7pt, and axis labels are spaced 1mm from ticks, matching the Ipea Editorial Manual guidelines.
  * New function `ipea_label_size()`: converts a point size (default 6pt) to the mm `size` used by `geom_text()`/`geom_label()`, for labeling values on bars/lines per the editorial guidelines.
  * Fixed `save_ipeaplot()` errors ("unused argument") when `use_cairo = FALSE` on `pdf`/`eps` formats.
  * Fixed `save_ipeaplot()` silently reporting success when a Cairo-based device fails to write a file; it now errors with a clear message.
  * New palettes `"NT"` and `"TD"`, based on the cover, section-title and chart colours of two Ipea editorial series (Nota Tecnica and Texto para Discussao). `scale_color_ipea()`/`scale_fill_ipea()` switch automatically to their qualitative 12-colour variant for discrete data.
  * Fixed a color-accuracy bug in `ipea_palette()` affecting every palette: an incorrect string offset silently forced the low nibble of the blue channel to `F` in all generated colours.
  * `theme_ipea()`: default `legend.position` changed from `"right"` to `"bottom"`, matching the Ipea Editorial Manual guidelines.
  * `theme_ipea()`: `geom_point()` layers in line charts (i.e. plots that also have a `geom_line()`/`geom_path()`/`geom_step()` layer) now default to a solid square marker (`shape = 15`), per the Ipea Editorial Manual guidelines. Does not affect scatter plots or a shape already set by the user.
  * New function `ipea_contrast_color()`: given one or more fill/background colours, returns `"white"` or `"black"`, whichever is more readable, for labels drawn over bars/points per the editorial guidelines.
  * Fixed `theme_ipea()`: x-axis category labels could collide with the x-axis title whenever some categories wrapped onto two lines (via `"\n"`) and others didn't (a mix of single- and multi-line labels on the same axis) — a stray `vjust = -1` on `axis.text.x` misaligned single-line labels.

# ipeaplot 0.5.4
  * Fixed the vignette to address issues with geobr.

# ipeaplot 0.5.3
  * Minor fix for ipeaplot vignette build error

# ipeaplot 0.5.2
  * Minor change to intro vignette to fix conflict with geobr v2.0.0

# ipeaplot 0.5.1
  * Minor fixes

# ipeaplot 0.5.0
  * New function `save_ipeaplot()`: a unified function to save plots in multiple formats (vector formats such as .eps and .pdf, and raster formats such as .png and .jpg), with defaults that make it easy to use.
    
# ipeaplot 0.4.1
  * Palette 'Pink'.
  * Fixed: Adjust breaks logic to address issue #60
  * Fixed: Issue with categorical data on the Y-axis, addressed in issue #61.
    
# ipeaplot 0.4.0
  * The Frutiger family has been replaced by the default sans-serif font in titles and labels.
  * New function `save_pdf()`

# ipeaplot 0.3.1

Release of **ipeaplot** v0.3.1 on CRAN with the following functions:

  * `theme_ipea()`
  * `scale_color_ipea()`
  * `scale_fill_ipea()`
  * `save_eps()`
  


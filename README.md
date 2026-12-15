[![CRAN/METACRAN Version](https://www.r-pkg.org/badges/version/ipeaplot)](https://CRAN.R-project.org/package=ipeaplot)
[![CRAN/METACRAN Total downloads](https://cranlogs.r-pkg.org/badges/grand-total/ipeaplot?color=green)](https://CRAN.R-project.org/package=ipeaplot)
[![rcmdcheck](https://github.com/ipeadata-lab/ipeaplot/workflows/R-CMD-check/badge.svg)](https://github.com/ipeadata-lab/ipeaplot/actions)

# ipeaplot: gráficos no padrão editorial do Ipea

<img align="right" src="man/figures/ipeaplot.png?raw=true" alt="logo" width="140">

Os gráficos das publicações do Instituto de Pesquisa Econômica Aplicada (Ipea) seguem um padrão definido pelo Editorial da Casa: tamanho do texto, espessura das linhas, paleta de cada série, formato dos números. O ipeaplot é um pacote em R que aplica esse padrão a gráficos feitos com o [ggplot2](https://ggplot2.tidyverse.org/), para que o técnico entregue a figura já no formato em que será publicada.

As regras do pacote vêm de duas fontes: o [Manual Editorial do Ipea](https://www.ipea.gov.br/manualeditorial/padroes/padroes-grafico-visuais/ilustracoes-pi.html) e as variações identificadas em 2.830 gráficos publicados pelo Instituto entre 2024 e 2026, em livros, relatórios, Textos para Discussão e Notas Técnicas.

A versão 2 é uma reescrita do pacote. O código escrito para a versão 1, portanto, não roda na versão 2; a seção [Versão 1](#versão-1) indica as mudanças e como permanecer na versão anterior.

# Instalação

A versão 2 está em desenvolvimento e é instalada a partir do GitHub. Exige o `ggplot2` na versão 4.0.0 ou mais recente.

```r
# install.packages("remotes")
remotes::install_github("ipeadata-lab/ipeaplot")
```

No CRAN, a versão disponível ainda é a 1.

```r
install.packages("ipeaplot")
```

# Demonstração

O exemplo abaixo parte de um gráfico de barras com os padrões do `ggplot2` e chega ao padrão do Ipea com cinco acréscimos: os rótulos de dados, uma escala para cada eixo, a retirada dos títulos dos eixos e o tema.

```r
library(ggplot2)
library(ipeaplot)

uf <- data.frame(
  uf    = c("Acre", "Bahia", "Ceará", "Goiás", "Pará", "Piauí"),
  valor = c(12512, 33140, 21730, 18210, 27950, 9400)
)

# gráfico com os padrões do ggplot2
p <- ggplot(uf, aes(uf, valor)) +
  geom_col()

# o mesmo gráfico no padrão do Ipea
p_ipea <- p +
  geom_text_ipea(aes(label = valor)) +
  scale_x_ipea_discrete() +
  scale_y_ipea_continuous(flush = TRUE) +
  labs(x = NULL, y = NULL) +
  theme_ipea()
```

Na figura, o gráfico original está à esquerda e a versão no padrão do Ipea, à direita.

<img src="man/figures/figura_read_me.png?raw=true" alt="Gráfico de barras antes e depois do ipeaplot" width="100%">

Em seguida, o gráfico pode ser conferido e gravado. A função `check_ipea()` lista o que foge do padrão, e `save_ipea()` grava o arquivo com a largura da publicação (164 mm, no exemplo), em SVG e com o texto editável.

```r
check_ipea(p_ipea)
save_ipea("grafico.svg", p_ipea)
```

# Funções

As funções do pacote se distribuem em oito grupos.

| Finalidade | Funções |
|---|---|
| Aparência geral do gráfico | `theme_ipea()` |
| Estilo da publicação e cores | `ipea_style()`, `ipea_colors()`, `scale_colour_ipea()`, `scale_fill_ipea()`, `scale_fill_ipea_highlight()` |
| Eixos e formato dos números | `scale_x_ipea_continuous()`, `scale_y_ipea_continuous()`, `scale_x_ipea_discrete()`, `scale_y_ipea_discrete()`, `label_ipea()` |
| Linhas, pontos e rótulos de dados | `geom_line_ipea()`, `geom_point_ipea()`, `geom_text_ipea()` |
| Título e rodapé na imagem, idioma e fonte | `labs_ipea()`, `ipea_lang()`, `ipea_font()` |
| Verificação | `check_ipea()` |
| Medidas do Manual em outras camadas | `ipea_linewidth()`, `ipea_fontsize()`, `ipea_pointsize()` |
| Gravação do arquivo | `save_ipea()` |

São cinco os estilos disponíveis: `"td"` (Texto para Discussão), `"nt"` (Nota Técnica), `"livro"` (livros), `"relatorio"` (relatórios) e `"ipea"`, o padrão, que traz apenas o que é comum a todos.

A vinheta [Introdução ao ipeaplot](https://ipeadata-lab.github.io/ipeaplot/articles/intro_ipeaplot.html) apresenta cada função e reproduz três gráficos publicados pelo Instituto em 2024. O [livro de receitas](https://ipeadata-lab.github.io/ipeaplot/articles/cookbook.html) traz outros doze gráficos de publicações do Ipea, de barras, de linhas e de tipos combinados, cada um com o código completo.

# Fonte e formato do arquivo

As publicações do Ipea são compostas em Frutiger, fonte paga que não vem instalada nos computadores. O pacote usa a Frutiger quando ela está disponível; na falta dela, recorre à Helvetica, à Arial ou à fonte sem serifa padrão do sistema, nessa ordem.

O Editorial pede os gráficos em arquivo vetorial editável (EPS, AI ou SVG), com o texto mantido como texto, o que permite a troca da fonte no momento da edição. Por isso, `save_ipea()` grava em SVG, a menos que outro formato seja pedido. O título, a fonte dos dados e as notas não entram na imagem enviada ao Editorial: vão no texto do documento.

O pacote trata de gráficos de barras, de linhas, de dispersão e das combinações entre eles. Mapas e gráficos de pizza não têm funções próprias.

# Versão 1

As funções da versão 1 foram removidas ou tiveram os argumentos alterados. As principais mudanças estão na tabela abaixo; a lista completa está no [NEWS.md](NEWS.md).

| Versão 1 | Versão 2 |
|---|---|
| `theme_ipea(axis_lines = , x_breaks = , ...)` | `theme_ipea(style = , frame = , grid = )`, com os eixos tratados pelas escalas |
| `scale_color_ipea(palette = "Blue")` | `scale_colour_ipea(style = "td")`, ou apenas `theme_ipea("td")` |
| `ipea_pal(palette = "Green")` | `ipea_pal("livro")`, ou `ipea_colors("livro")` para as cores |
| `save_ipeaplot()` | `save_ipea()` |
| `ipea_label_size()` | `geom_text_ipea()` |

Quem preferir permanecer na versão 1 deve instalá-la pelo CRAN e não atualizar o pacote pelo GitHub.

# Equipe

<img align="right" src="https://github.com/ipeadata-lab/ipeaplot/blob/master/man/figures/ipea.png?raw=true" alt="ipea" width="300">

O pacote **ipeaplot** é desenvolvido pela equipe da Coordenação-Geral de Ciência de Dados e Tecnologia da Informação (CGDTI) do Instituto de Pesquisa Econômica Aplicada (Ipea).

# Outros pacotes semelhantes
- UNHCR\'s [unhcrthemes](https://github.com/unhcr-dataviz/unhcrthemes)
- BBC\'s [bbplot](https://github.com/bbc/bbplot)

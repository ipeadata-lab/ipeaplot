test_that("Frutiger is preferred whenever it is installed", {
  expect_equal(ipea_pick_font(c("Arial", "Helvetica", "Frutiger LT Pro")), "Frutiger LT Pro")
  expect_equal(ipea_pick_font(c("Frutiger LT Std", "Helvetica")), "Frutiger LT Std")
  # nome conhecido tem prioridade sobre outras familias Frutiger
  expect_equal(ipea_pick_font(c("Frutiger Next", "Frutiger LT Pro")), "Frutiger LT Pro")
  # qualquer familia que comece por "Frutiger" serve
  expect_equal(ipea_pick_font(c("Arial", "Frutiger Neue LT Pro")), "Frutiger Neue LT Pro")
  # a comparacao nao depende de maiusculas e devolve o nome como esta instalado
  expect_equal(ipea_pick_font(c("frutiger lt pro", "Arial")), "frutiger lt pro")
})

test_that("Helvetica comes next, then Arial, then the system sans", {
  expect_equal(ipea_pick_font(c("Arial", "Helvetica", "Times New Roman")), "Helvetica")
  expect_equal(ipea_pick_font(c("Arial", "Helvetica Neue")), "Helvetica Neue")
  expect_equal(ipea_pick_font(c("Helvetica Neue", "Helvetica")), "Helvetica")
  expect_equal(ipea_pick_font(c("Arial", "Calibri")), "Arial")
  expect_equal(ipea_pick_font(c("DejaVu Sans", "Liberation Sans")), "sans")
  expect_equal(ipea_pick_font(character(0)), "sans")
  expect_equal(ipea_pick_font(c(NA, "Arial")), "Arial")
})

test_that("similar names are not mistaken for the fonts of the standard", {
  expect_equal(ipea_pick_font(c("Arial Narrow", "Helvetica World")), "sans")
  expect_equal(ipea_pick_font(c("Neue Frutiger", "Arial")), "Arial")
})

test_that("ipea_font() returns one installed family, or 'sans'", {
  f <- ipea_font(refresh = TRUE)
  expect_type(f, "character")
  expect_length(f, 1)
  instaladas <- systemfonts::system_fonts()$family
  expect_true(f == "sans" || f %in% instaladas)
  # o resultado fica guardado na sessao
  expect_identical(ipea_font(), f)
})

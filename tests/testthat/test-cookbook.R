test_that("the data files of the cookbook vignette come with the package", {
  pasta <- system.file("extdata", "cookbook", package = "ipeaplot")
  expect_true(nzchar(pasta))
  arquivos <- c("termos_de_troca.csv", "contribuicao_pib_uf.csv",
                "domicilios_unipessoais.csv", "saldos_comerciais.csv")
  expect_true(all(file.exists(file.path(pasta, arquivos))))
  termos <- utils::read.csv(file.path(pasta, "termos_de_troca.csv"), encoding = "UTF-8")
  expect_named(termos, c("ano", "pais", "indice"))
  expect_equal(nrow(termos), 126)
  uf <- utils::read.csv(file.path(pasta, "domicilios_unipessoais.csv"), encoding = "UTF-8")
  expect_equal(nrow(uf), 27)
  expect_true(all(uf$minimo <= uf$valor & uf$valor <= uf$maximo))
})

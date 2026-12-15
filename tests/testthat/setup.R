# Abre um dispositivo grafico nulo durante os testes, para que montar graficos
# nao crie um arquivo Rplots.pdf na pasta de testes.
grDevices::pdf(NULL)
withr::defer(grDevices::dev.off(), testthat::teardown_env())

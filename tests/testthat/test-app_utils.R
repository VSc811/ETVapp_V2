testthat::test_that(
  desc = "Test that laply_base and ldply_base works",
  code = {
    lst <- list(a = 1:3, b = 4:6, c = 7:9)
    test1 <- laply_base(lst, function(x) x[1:2], .drop = FALSE)
    test2 <- ldply_base(lst, function(x) x[1:2])

    testthat::expect_true(is.matrix(test1))
    testthat::expect_true(is.data.frame(test2))
    testthat::expect_equal(nrow(test1), length(lst))
    testthat::expect_equal(nrow(test2), length(lst))
    testthat::expect_equal(ncol(test1), 2)
    testthat::expect_equal(ncol(test2), 2)
    testthat::expect_null(colnames(test1), 2)
    testthat::expect_equal(colnames(test2), c("1", "2"))
  }
)

testthat::test_that(
  desc = "Test that str_sort_num works",
  code = {
    x <- paste0("File", c(20, 1, 9, 11, 32, 100))
    testthat::expect_equal(str_sort_num(x), c("File1", "File9", "File11", "File20", "File32", "File100"))
    if (nzchar(Sys.getlocale("LC_COLLATE")) && Sys.getlocale("LC_COLLATE")=="German_Germany.utf8") {
      x <- c("Z1", x, "a", "Z10", "z1", "z2")
      test1 <- str_sort_num(x)
      x <- c("b1_3", "b2_1_3", x)
      test2 <- str_sort_num(x)

      testthat::expect_equal(test1[1], "a")
      testthat::expect_equal(test2[2], "b1_3")
    }
  }
)

testthat::test_that(
  desc = "Test that calc functions works",
  code = {
    N_sp <- calc_N_sp(1, 2, 3, 4, 5)

    testthat::expect_true(is.numeric(N_sp))
    testthat::expect_equal(N_sp, 0.83, tolerance = 0.01)

    amae <- calc_analyte_mass_as_element(7, 6, 99, 1, 3, 2, 1)

    testthat::expect_true(is.numeric(amae))
    testthat::expect_equal(amae, 0.70, tolerance = 0.01)

    mb_imp <- ETVapp::ETVapp_testdata[["oIDMS"]][["Massbias"]]
    mb_peaks <- get_isoratio(mb_imp, iso1_col = "117Sn", iso2_col = "122Sn",
                 PPmethod = "Peak (manual)", peak_start = 70, peak_end = 105)
    mb_values <- calc_massbias(mb_peaks[,"R_m"], As_iso1 = 7.68, As_iso2 = 4.63)

    testthat::expect_true(is.numeric(mb_values))
    testthat::expect_equal(length(mb_values), length(mb_imp))
    testthat::expect_equal(mb_values[1], (7.68 / 4.63) / mb_peaks[1, "R_m"])
    testthat::expect_null(calc_massbias(1, 1, "test"))

    mf <- calc_massflow(x = 2, n_trans = 16.64236, As_iso1 = 7.68, As_iso2 = 4.36, Asp_iso1 = 91.06, Asp_iso2 = 0.08, V_fl = 0.0075, c_sp = 19581.71, DF = 20)

    testthat::expect_true(is.numeric(mf))
    testthat::expect_equal(mf, 178.023, tolerance = 0.01)

    set.seed(0)
    df <- data.frame(x=1:5, y=sort(runif(5)))
    out1 <- calc_cali_mod(df = df, wf = "ExtCal", ExtCal_unit = "pg")
    out2 <- calc_cali_mod(df = df, wf = "ExtGasCal", ExtGasCal_unit = "mL/min")
    out3 <- calc_cali_mod(df = df, wf = "oIDMS")

    testthat::expect_true(is.data.frame(out1))
    testthat::expect_equal(ncol(out1), 5)
    testthat::expect_equal(colnames(out1), c("Slope [cts/pg]", "Slope error [cts/pg]", "Intercept [cts]", "Intercept error [cts]", "R square "))
    testthat::expect_equal(out1[,c(3)], 0.06, tolerance = 0.01)

    testthat::expect_true(is.data.frame(out2))
    testthat::expect_equal(ncol(out2), 5)
    testthat::expect_equal(colnames(out2), c("Slope [cps s/\u00b5g]", "Slope error [cps s/\u00b5g]", "Intercept [cps]", "Intercept error [cps]", "R square "))
    testthat::expect_equal(out1[,c(1)], 0.18, tolerance = 0.01)

    testthat::expect_true(is.data.frame(out3))
    testthat::expect_equal(ncol(out3), 5)
    testthat::expect_equal(colnames(out3), c("Slope [cps L/\u00b5g]", "Slope error [cps L/\u00b5g]", "Intercept [cps]", "Intercept error [cps]", "R square "))

    sp_data <- ETVapp::ETVapp_testdata[["oIDMS"]][["sp_particle"]][[1]]
    n_trans <- calc_transeff(sp_data, int_col = "197Au", LFD = 20000, cali_slope = 1500,
                            V_fl = 0.0075, part_mat = "Au", dia_part = 60)

    testthat::expect_true(is.data.frame(n_trans))
    testthat::expect_equal(ncol(n_trans), 4)
    testthat::expect_equal(colnames(n_trans), c("Signal response [cps*L/\u00b5g]", "Detected particle number [/min]", "Detected particle mass [fg]", "Calculated trans_eff [%]"))
    testthat::expect_equal(n_trans[,4], 14.2, tolerance = 0.01)
  }
)

testthat::test_that(
  desc = "Test that additional functions works",
  code = {
    iso1 <- get_iso_info(x="198Hg")
    iso2 <- get_iso_info(x="X_32S_corr")
    iso3 <- get_iso_info(x="15S")
    iso4 <- get_iso_info(x="32S", info = "abundance")

    testthat::expect_true(is.numeric(iso1))
    testthat::expect_equal(iso1, 197.999)
    testthat::expect_true(is.numeric(iso2))
    testthat::expect_equal(iso2, 31.995)
    testthat::expect_true(is.numeric(iso3))
    testthat::expect_equal(iso3, 0)
    testthat::expect_true(is.numeric(iso4))
    testthat::expect_equal(iso4, 2)

    set.seed(0)
    df <- data.frame(x=1:5, y=sort(runif(5)))
    df2 <- limit_digits(df, n=3, cols=2)

    testthat::expect_equal(df2[1,2], 0.266)
  }
)

testthat::test_that(
  desc = "Test that app_utils messages work",
  code = {
    testthat::expect_message(calc_analyte_mass_as_element(R_m = 0.7, K = 1, Asp_iso1 = 0.99, Asp_iso2 = 0.01, As_iso1 = 0.5, As_iso2 = 0.4, N_sp = 1))
    testthat::expect_error(calc_analyte_mass_as_element(R_m = "test", K = 1, Asp_iso1 = 0.99, Asp_iso2 = 0.01, As_iso1 = 0.5, As_iso2 = 0.4, N_sp = 1))
    testthat::expect_error(calc_analyte_mass_as_element(R_m = 0.7, K = 1, Asp_iso1 = 0.99, Asp_iso2 = 0.01, As_iso1 = 0.5, As_iso2 = 0, N_sp = 1))
    testthat::expect_error(calc_analyte_mass_as_element(K = 1, Asp_iso1 = 0.99, Asp_iso2 = 0.01, As_iso1 = 0.5, As_iso2 = 0, N_sp = 1))

    testthat::expect_error(calc_N_sp(1, 2, 3, 4, "test"))

    testthat::expect_message(calc_massbias(NULL, 1, 2))
    testthat::expect_message(calc_massbias(1, 1, "test"))

    testthat::expect_message(calc_massflow(1:10))

    testthat::expect_error(calc_cali_mod(data.frame(x=1, y=2)))
    testthat::expect_error(calc_cali_mod(data.frame(x=1:5, y=c(seq(2,8,2), NA))))

    testthat::expect_message(ensure_that(3 < 2, opt = "message"))
    testthat::expect_warning(ensure_that(3 < 2, opt = "warn"))
    testthat::expect_error(ensure_that(3 < 2, opt = "stop"))
    testthat::expect_error(ensure_that(3 < 2, opt = "test"))

    testthat::expect_error(limit_digits(data.frame(x=1:5, y=seq(0.123, 4.123, 1)), n=2, cols=3))
  }
)



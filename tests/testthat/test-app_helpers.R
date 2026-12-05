testthat::test_that(
  desc = "Test that blcorr_col works",
  code = {
    df <- ETVapp::ETVapp_testdata[["ExtGasCal"]][["Samples"]][[1]]
    test1 <- blcorr_col(df = df, nm = "13C")
    test2 <- blcorr_col(df = df, nm = "13C", BLmethod = "none")
    test3 <- blcorr_col(df = df, nm = 2, amend = "_BLcorr")
    test4 <- blcorr_col(df = df, nm = 3, rval = "baseline", amend = "_BL")

    testthat::expect_true(is.data.frame(test1))
    testthat::expect_equal(ncol(test1), 4)
    testthat::expect_equal(test1[1,"13C"], 585306.5, tolerance = 0.1)

    testthat::expect_true(is.data.frame(test2))
    testthat::expect_equal(ncol(test2), 4)
    testthat::expect_equal(test2[1,"13C"], df[1,"13C"])

    testthat::expect_true(is.data.frame(test3))
    testthat::expect_equal(ncol(test3), 5)
    testthat::expect_equal(colnames(test3)[5],"13C_BLcorr")
    testthat::expect_equal(test3[1,"13C_BLcorr"], test1[1,"13C"])

    testthat::expect_true(is.data.frame(test4))
    testthat::expect_equal(ncol(test4), 5)
    testthat::expect_equal(colnames(test4)[5],"80Se_BL")
    testthat::expect_equal(test4[1,2], df[1,2])
  }
)

testthat::test_that(
  desc = "Test that scale_col works",
  code = {
    df <- ETVapp::ETVapp_testdata[["oIDMS"]][["Samples"]][[1]]
    test1 <- scale_col(df = df, nm = "117Sn", std = "80Se")
    test2 <- scale_col(df = df, nm = "117Sn", std = "80Se", amend = "_scaled")
    test3 <- scale_col(df = df, nm = 2, std = 4, amend = "_scaled")

    testthat::expect_true(is.data.frame(test1))
    testthat::expect_equal(ncol(test1), 7)
    testthat::expect_equal(test1[,"117Sn"], df[,"117Sn"] * mean(df[,"80Se"]) / df[,"80Se"])

    testthat::expect_true(is.data.frame(test2))
    testthat::expect_equal(ncol(test2), 8)
    testthat::expect_equal(colnames(test2)[8],"117Sn_scaled")
    testthat::expect_equal(test2[,"117Sn_scaled"], test2[,"117Sn"] * mean(test2[,"80Se"]) / test2[,"80Se"])

    testthat::expect_equal(test2, test3)
  }
)

testthat::test_that(
  desc = "Test that smooth_col works",
  code = {
    df <- ETVapp::ETVapp_testdata[["oIDMS"]][["Samples"]][[1]]
    test1 <- smooth_col(df = df, nm = "125Te", fl = 149)
    test2 <- smooth_col(df = df, nm = 7, fl = 149)
    test3 <- smooth_col(df = df, nm = "125Te", fl = 149, amend = "_smoothed")

    testthat::expect_true(is.data.frame(test1))
    testthat::expect_equal(ncol(test1), 7)
    testthat::expect_equal(test1[1,"125Te"], 216.7, tolerance = 0.1)
    testthat::expect_equal(test1, test2)

    testthat::expect_true(is.data.frame(test3))
    testthat::expect_equal(ncol(test3), 8)
    testthat::expect_equal(colnames(test3)[8], "125Te_smoothed")
    testthat::expect_equal(test3[,"125Te_smoothed"], test1[,"125Te"])
    testthat::expect_equal(test3[,"125Te"], df[,"125Te"])
  }
)

testthat::test_that(
  desc = "Test that other app_helpers functions works",
  code = {
    raw_data <- ETVapp::ETVapp_testdata[["oIDMS"]][["Samples"]][[1]]
    df <- process_data(raw_data, c1 = "117Sn", c2 = "80Se", fl = 7)
    peaks1 <- get_peak(df[,c(1,2)], peak_start = 80, peak_end = 130, PPmethod = "Peak (manual)")
    peaks2 <- get_peak(df[,c(1,2)], PPmethod = "Peak (height)", minpeakheight = 5*10^6)
    peaks3 <- get_peak(df[,c(1,2)], peak_start = 80, peak_end = 130, PPmethod = "mean signal")

    testthat::expect_invisible(check_Time_col(raw_data))

    testthat::expect_true(is.data.frame(peaks1))
    testthat::expect_equal(ncol(peaks1), 5)
    testthat::expect_equal(colnames(peaks1), c("Peakheight", "Peakstart", "Peakend", "Start_corr", "End_corr"))
    testthat::expect_equal(peaks1[,2], 427)
    testthat::expect_equal(peaks1[,3], 692)
    testthat::expect_equal(peaks1[,4], 427 - 50)
    testthat::expect_equal(peaks1[,5], 692 + 50)

    testthat::expect_true(is.data.frame(peaks2))
    testthat::expect_equal(ncol(peaks2), 5)
    testthat::expect_equal(colnames(peaks2), c("Peakheight", "Peakstart", "Peakend", "Start_corr", "End_corr"))
    testthat::expect_equal(peaks2[,2], 388)
    testthat::expect_equal(peaks2[,3], 562)
    testthat::expect_equal(peaks2[,4], 388 - 50)
    testthat::expect_equal(peaks2[,5], 562 + 50)

    testthat::expect_true(is.data.frame(peaks3))
    testthat::expect_equal(ncol(peaks3), 4)
    testthat::expect_equal(colnames(peaks3), c("Isotope", "Start [s]", "End [s]", "Mean Signal [cps]"))
    testthat::expect_equal(peaks3[,1], "117Sn")
    testthat::expect_equal(peaks3[,2], 80)
    testthat::expect_equal(peaks3[,3], 130)
    testthat::expect_equal(peaks3[,4], 2428744, tolerance = 1)

    x1 <- paste("File123_conc", c(3, 21, 101), "endtext", sep="_")
    x2 <- paste("File", c(3, 21, 101), "endtext1", sep="_")
    x3 <- c("a5b5", "c3d4", "e5f5")
    x4 <- c("abc", "def", "ghi")
    test1 <- extract_unique_number(x=x1)
    test2 <- extract_unique_number(x=x2)
    test3 <- extract_unique_number(x=x3)
    test4 <- extract_unique_number(x=x4)

    testthat::expect_true(is.numeric(test1))
    testthat::expect_equal(test1, c(3, 21, 101))
    testthat::expect_true(is.numeric(test2))
    testthat::expect_equal(test2, test1)
    testthat::expect_equal(test3, NULL)
    testthat::expect_equal(test4, NULL)
  }
)


testthat::test_that(
  desc = "Test that app_helpers messages work",
  code = {
    df <- ETVapp::ETVapp_testdata[["oIDMS"]][["Samples"]][[1]]
    dft <- df[, -c(1)]
    test1 <- data.frame(x=1:5, y=rep("test", 5), z=seq(2,10,2))
    test2 <- data.frame(x=1:5, y=seq(2,10,2), z=rep("test", 5))
    x <- c(1)

    testthat::expect_message(blcorr_col(df = df, nm = "117Sn", deg = 0))
    testthat::expect_message(blcorr_col(df = df, nm = "117Sn", BLmethod = "none"))

    testthat::expect_message(scale_col(df = df), "should indicate")
    testthat::expect_message(scale_col(df = df, nm = "117Sn", std = NULL))

    testthat::expect_message(smooth_col(df = df, nm = 2, fl = 0, amend = "_smoothed"))

    testthat::expect_error(check_iso_cols(x))
    testthat::expect_error(check_iso_cols(df, "113Cd", "111Cd"))
    testthat::expect_error(check_iso_cols(test1, "y", "z"))
    testthat::expect_error(check_iso_cols(test2, "y", "z"))
    testthat::expect_warning(check_iso_cols(df, "117Sn", "117Sn"))
    testthat::expect_message(check_iso_cols(df, "117Sn", "80Se"))

    testthat::expect_error(check_Time_col(x))
    testthat::expect_message(check_Time_col(dft))

    testthat::expect_error(check_std_info(1:10))
    testthat::expect_error(check_std_info(c("a", "B"), n = 2))
    testthat::expect_error(check_std_info(c(-1, 2), n = 2))

    testthat::expect_error(check_peak_boundaries("a", 10, time))
    testthat::expect_error(check_peak_boundaries(2, "B", time))
    testthat::expect_error(check_peak_boundaries(2, 1, time))
    testthat::expect_error(check_peak_boundaries(0, 2, df[,"Time"]))
    testthat::expect_error(check_peak_boundaries(1, 200, df[,"Time"]))

    testthat::expect_error(get_peak(df, PPmethod = "Peak (height)", minpeakheight = "a"))
    testthat::expect_error(get_peak(df, PPmethod = "Peak (height)", minpeakheight = 10e+07))
    testthat::expect_error(get_peak(df, peak_start = 130, peak_end = 80, PPmethod = "Peak (manual)"))
    testthat::expect_error(get_peak(df, peak_start = "a", peak_end = 130, PPmethod = "mean signal"))
  }
)

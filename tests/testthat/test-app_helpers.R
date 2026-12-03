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
    testthat::expect_equal(ncol(test2), 5)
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
  desc = "Test that other functions works",
  code = {
    raw_data <- ETVapp::ETVapp_testdata[["oIDMS"]][["Samples"]][[1]]
    test <- check_Time_col(raw_data)
    testthat::expect_true(is.character(test))

    df <- process_data(raw_data, c1 = "117Sn", c2 = "80Se", fl = 7)
    peaks <- get_peak(df, peak_start = 80, peak_end = 130, PPmethod = "Peak (manual)")

    testthat::expect_true(is.data.frame(peaks))
    testthat::expect_equal(ncol(peaks), 5)
    testthat::expect_equal(colnames(peaks)[4], "Start_corr")
    testthat::expect_equal(colnames(peaks)[5], "End_corr")
    testthat::expect_equal(peaks[,2], 427)
    testthat::expect_equal(peaks[,3], 692)

    x <- paste("File123_conc", c(3, 21, 101), "endtext", sep="_")
    test <- extract_unique_number(x=x)

    testthat::expect_true(is.numeric(test))
    testthat::expect_equal(test, c(3, 21, 101))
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

    testthat::expect_error(check_std_info(1:10))
    testthat::expect_error(check_std_info(c("a", "B"), n = 2))
    testthat::expect_error(check_std_info(c(-1, 2), n = 2))
    testthat::expect_error(check_peak_boundaries("a", 10, time))
    testthat::expect_error(check_peak_boundaries(2, "B", time))
    testthat::expect_error(get_peak(df, PPmethod = "Peak (height)", minpeakheight = "a"))
    testthat::expect_error(get_peak(df, PPmethod = "Peak (height)", minpeakheight = 10e+07))
  }
)

skip_on_cran()

test_that("message for no plan", {
  curent_plan <- attr(future::plan(), "call")

  withr::defer(withr::with_package("future", rlang::eval_bare(curent_plan)))

  future::plan(future::sequential)

  expect_message(check_unparallelized(), "not set up to run background processes")
})

test_that("message for single core", {
  withr::local_options(
    "parallelly.availableCores.custom" = function() 1
  )
  expect_message(check_unparallelized(), "not set up to run background processes")
})

test_that("message for single-worker multisession plan", {
  old_plan <- future::plan(future::multisession, workers = 1)
  withr::defer(future::plan(old_plan))
  withr::local_options(
    "parallelly.availableCores.custom" = function() 2
  )

  expect_message(
    check_unparallelized(fn = "future_xmap"),
    'future::plan\\("multisession"\\)'
  )
})

test_that("no message for multi-worker plan with single local core", {
  old_plan <- future::plan(future::multisession, workers = 2)
  withr::defer(future::plan(old_plan))
  withr::local_options(
    "parallelly.availableCores.custom" = function() 1
  )

  expect_no_message(check_unparallelized())
})

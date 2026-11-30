#' Reorder an x or y axis within facets
#'
#' Reorder a column before plotting with faceting, such that the values are
#' ordered within each facet. This requires two functions: `reorder_within`
#' applied to the column, then either `scale_x_reordered` or
#' `scale_y_reordered` added to the plot.
#' This is implemented as a bit of a hack: it appends ___ and then the facet
#' at the end of each string.
#'
#' @param x Vector to reorder.
#' @param by Vector of the same length, to use for reordering.
#' @param within Vector or list of vectors of the same length that will later
#' be used for faceting. A list of vectors will be used to facet within multiple
#' variables.
#' @param fun Function to perform within each subset to determine the resulting
#' ordering. By default, mean.
#' @param labels Function to transform the labels of
#' [ggplot2::scale_x_discrete()], by default `reorder_func`.
#' @param sep Separator to distinguish `x` and `within`, as a single string.
#' It is matched literally, not as a regular expression. Values of `x` must not
#' contain `sep`, because `reorder_func()` cuts each label at the first `sep`;
#' `reorder_within()` warns if they do. Set `sep` to another string in that case.
#' `reorder_func()` removes everything from the first `sep` onward, including a
#' trailing `sep` with nothing after it (as made by an empty `within` value).
#' @param ... In `reorder_within` arguments passed on to
#' [reorder()]. In the scale functions, extra arguments passed on to
#' [ggplot2::scale_x_discrete()] or [ggplot2::scale_y_discrete()].
#'
#' @source "Ordering categories within ggplot2 Facets" by Tyler Rinker:
#' <https://trinkerrstuff.wordpress.com/2016/12/23/ordering-categories-within-ggplot2-facets/>
#'
#' @examplesIf rlang::is_installed(c("stopwords", "tidyr"))
#'
#' library(tidyr)
#' library(ggplot2)
#'
#' iris_gathered <- gather(iris, metric, value, -Species)
#'
#' # reordering doesn't work within each facet (see Sepal.Width):
#' ggplot(iris_gathered, aes(reorder(Species, value), value)) +
#'   geom_boxplot() +
#'   facet_wrap(~ metric)
#'
#' # reorder_within and scale_x_reordered work.
#' # (Note that you need to set scales = "free_x" in the facet)
#' ggplot(iris_gathered, aes(reorder_within(Species, value, metric), value)) +
#'   geom_boxplot() +
#'   scale_x_reordered() +
#'   facet_wrap(~ metric, scales = "free_x")
#'
#' # to reorder within multiple variables, set within to the list of
#' # facet variables.
#' ggplot(mtcars, aes(reorder_within(carb, mpg, list(vs, am)), mpg)) +
#'   geom_boxplot() +
#'   scale_x_reordered() +
#'   facet_wrap(vs ~ am, scales = "free_x")
#'
#' @importFrom lifecycle deprecated
#' @export
reorder_within <- function(x, by, within, fun = mean, sep = "___", ...) {
  if (!is.list(within)) {
    within <- list(within)
  }

  check_sep(sep)
  x_chr <- as.character(x)
  if (nzchar(sep) && any(grepl(sep, x_chr, fixed = TRUE))) {
    cli::cli_warn(c(
      "Some values of {.arg x} contain {.arg sep} ({.val {sep}}).",
      "i" = "Their labels will be cut short by {.fn reorder_func}.",
      "i" = "Use a different {.arg sep}."
    ))
  }

  new_x <- do.call(paste, c(list(x, sep = sep), within))
  missing <- Reduce(`|`, lapply(within, is.na), is.na(x))
  new_x[missing] <- NA_character_
  stats::reorder(new_x, by, FUN = fun, ...)
}

#' @rdname reorder_within
#' @export
scale_x_reordered <- function(..., labels = reorder_func, sep = deprecated()) {
  if (lifecycle::is_present(sep)) {
    lifecycle::deprecate_warn(
      "0.3.3",
      "scale_x_reordered(sep = )",
      "reorder_func(sep = )"
    )
  }

  ggplot2::scale_x_discrete(labels = labels, ...)
}

#' @rdname reorder_within
#' @export
scale_y_reordered <- function(..., labels = reorder_func, sep = deprecated()) {
  if (lifecycle::is_present(sep)) {
    lifecycle::deprecate_warn(
      "0.3.3",
      "scale_y_reordered(sep = )",
      "reorder_func(sep = )"
    )
  }

  ggplot2::scale_y_discrete(labels = labels, ...)
}

#' @rdname reorder_within
#' @export
reorder_func <- function(x, sep = "___") {
  check_sep(sep)
  x <- as.character(x)
  if (!nzchar(sep)) {
    return(x)
  }
  pos <- regexpr(sep, x, fixed = TRUE)
  matched <- !is.na(pos) & pos > 0L
  x[matched] <- substr(x[matched], 1L, pos[matched] - 1L)
  x
}

check_sep <- function(sep, call = rlang::caller_env()) {
  if (!is.character(sep) || length(sep) != 1 || is.na(sep)) {
    cli::cli_abort(
      "{.arg sep} must be a single string, not {.obj_type_friendly {sep}}.",
      call = call
    )
  }
  invisible(sep)
}

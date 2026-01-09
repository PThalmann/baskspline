#' @import basksim
#'
#' @importFrom methods setGeneric
#' @importFrom methods setMethod
#'
#' @export

#' @title Weighting via Monotonic Splines
#'
#' @param design An object of class \code{Basket} created by
#'   \code{setupOneStageBasket} or \code{setupTwoStageBasket}.
#' @param ... Further arguments.
#'
#' @details \code{weights_spline} calculates the weights based on monotonic
#' splines. First, an interpolating spline is defined by the user, identical
#' to the interpolating splines available in \code{\link{stats::splinefun}}.
#' As such, more than two knots have to be specified via the arguments
#' \code{weightknots} and \code{diffknots}, which have to be vectors of
#' matching lengths. Values of corresponding positions within the vectors
#' form the knots used for interpolation.
#' The weight for two baskets i and j is then found by calculating the
#' difference in response rates for binary outcomes and applying the
#' interpolating spline.
#'
#' The \code{clamplim} argument determines specific lower and upper bounds,
#' respectively. If a method for interpolation results in values outside these
#' bounds, they will be set to the given bound. The default is a lower bound
#' of 0 and an upper bound of 1.
#'
#'
#'
#' The function is generally not called by the user but passed to another
#' function such as \code{\link{toer}} and \code{\link{pow}} to specify
#' how the weights are calculated.
#'
#' @return A matrix including the weights of all possible pairwise outcomes.
#' @export
#'
#' @examples
#' design <- baskexact::setupOneStageBasket(k = 3, p0 = 0.2)
#' baskexact::toer(design, n = 15, lambda = 0.99, weight_fun = weights_spline)
#'


methods::setGeneric("weights_spline",
           function(design, ...) standardGeneric("weights_spline")
)

#' @describeIn weights_spline Weights for a single-stage basket
#'   design based on monotonic splines.
#'
#' @param weights_spline Using splines for weighting whenever weighting is used
#' in baskexact, e.g. \code{toer}, \code{pow} or \code{ecd}.
#'
#' @param design An object of class \code{Basket} created by
#'   \code{setupOneStageBasket} or \code{setupTwoStageBasket}.
#'
#' @param n The sample size per basket.
#'
#' @param diffknots A vector of length k. Determines the levels of difference
#' at which the corresponding weights, specified in the vector
#' \code{weightknots}, are used.
#'
#' @param weightknots A vector of length k. Determines the weights for sharing
#' at the corresponding level of difference specified in the vector
#' \code{diffknots}.
#'
#' @param splinemethod The method used for interpolating between the knots
#' defined by \code{diffknots} and \code{weightknots}. Possible methods are
#' identical to the ones implemented in \code{stats::splinefun}, namely
#' "fmm", "periodic", "natural", "monoH.FC" and "hyman".
#'
#' @param clamplim A vector of length two. Determines the lower bound and
#'  upper bound used for clamping.
#'
#'
#'



setup_spline <- function(k,
                         p0,
                         diffknots,
                         weightknots,
                         splinemethod = c("monoH.FC", "fmm", "periodic", "natural", "hyman"),
                         clamplim = c(0,1),) {

  if (length(diffknots) != length(weightknots))
    stop("Diffknots and weightknots must be vectors of same length!")

  if (length(clamplim) != 2)
    stop("Vector clamplim has to be of lenght 2!")

  if(max(clamplim) == min(clamplim))
    stop("Values of clamplim have to be different!")

  if(min(clamplim < 0 | max(clamplim) > 1))
    stop("Arguments of clamplim out of range! (0 =< clamplim =< 1)")

  structure(
    list(k = k,
         p0 = p0,
         diffknots = diffknots,
         weightknots = weightknots,
         splinemethod = splinemethod,
         clamplim = clamplim),
    class = "spline"
  )
}






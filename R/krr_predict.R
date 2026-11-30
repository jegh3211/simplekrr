#' KRR 모형을 이용한 예측
#'
#' @description
#' [krr_fit()]으로 적합한 `"krr"` 객체에 대한 `predict()`의 S3 메서드.
#' 새로운 데이터 \eqn{x}에 대해 \eqn{\hat{f}(x) = k(x, X)^T \hat{\alpha}}를 계산한다.
#'
#' @param object [krr_fit()]이 반환한 `"krr"` 클래스 객체.
#' @param newdata 예측할 새로운 데이터. 학습 데이터와 열 개수가 같은 행렬이며,
#'   1차원 입력이면 벡터도 가능하다. 생략하면 학습 데이터의 적합값을 돌려준다.
#' @param ... 다른 메서드와의 호환을 위한 추가 인자 (사용하지 않음).
#'
#' @return `newdata`의 각 행에 대한 예측값 벡터.
#'
#' @examples
#' set.seed(1)
#' X = matrix(runif(100, -1, 1), ncol = 1)
#' y = sin(2 * pi * X[, 1]) + rnorm(100, sd = 0.1)
#' fit = krr_fit(X, y, rho = 10, lambda = 1e-3)
#' predict(fit, c(-0.5, 0, 0.5))
#'
#' @rdname predict
#' @importFrom stats predict
#' @export
predict.krr = function(object, newdata, ...) {
  if (missing(newdata)) return(object$fitted)

  newdata = as.matrix(newdata)
  if (ncol(newdata) != ncol(object$X)) {
    stop("newdata must have the same number of columns as the training X.")
  }

  K_new = kernel_matrix(newdata, object$X, object$rho)   # 새 점 x 학습 점
  as.vector(K_new %*% object$alpha)
}

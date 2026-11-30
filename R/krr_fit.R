# 두 행렬의 각 행 쌍에 대한 Gaussian kernel 행렬 (패키지 내부용)
kernel_matrix = function(X1, X2, rho = 1) {
  X1 = as.matrix(X1)
  X2 = as.matrix(X2)
  K = matrix(0, nrow(X1), nrow(X2))
  for (i in 1:nrow(X1)) {
    for (j in 1:nrow(X2)) {
      K[i, j] = exp(-rho * sum((X1[i, ] - X2[j, ])^2))
    }
  }
  K
}


#' Kernel Ridge Regression 적합
#'
#' @description
#' Gaussian kernel \eqn{k(x, x') = \exp(-\rho ||x - x'||^2)}을 이용한
#' Kernel Ridge Regression (KRR)을 적합한다.
#' 학습 데이터의 커널 행렬 \eqn{K}로부터
#' \eqn{\hat{\alpha} = (K + \lambda I)^{-1} y}를 계산하여
#' `"krr"` 클래스 객체로 반환한다.
#'
#' @param X n x p 설명변수 행렬. 벡터를 넣으면 1열 행렬로 바꾼다.
#' @param y 길이 n의 반응변수 벡터.
#' @param rho Gaussian kernel의 모수 (양수). 클수록 커널 폭이 좁아진다.
#' @param lambda penalty 모수 (양수). 클수록 추정 함수가 매끄러워진다.
#'
#' @return `"krr"` 클래스의 리스트:
#' * `alpha`: 추정된 계수 벡터 (길이 n)
#' * `X`, `y`: 학습 데이터
#' * `rho`, `lambda`: 사용한 모수
#' * `fitted`: 학습 데이터에서의 적합값
#'
#' @examples
#' set.seed(1)
#' X = matrix(runif(100, -1, 1), ncol = 1)
#' y = sin(2 * pi * X[, 1]) + rnorm(100, sd = 0.1)
#' fit = krr_fit(X, y, rho = 10, lambda = 1e-3)
#' head(fit$alpha)
#'
#' @rdname fit
#' @export
krr_fit = function(X, y, rho = 1, lambda = 1e-4) {
  X = as.matrix(X)
  y = as.numeric(y)
  n = nrow(X)

  if (length(y) != n) stop("nrow(X) and length(y) must be the same.")
  if (rho <= 0) stop("rho must be positive.")
  if (lambda <= 0) stop("lambda must be positive.")

  K = kernel_matrix(X, X, rho)
  alpha = solve(K + lambda * diag(n), y)   # (K + lambda I)^{-1} y

  obj = list(alpha = as.vector(alpha), X = X, y = y,
             rho = rho, lambda = lambda,
             fitted = as.vector(K %*% alpha))
  class(obj) = "krr"
  obj
}

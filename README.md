
# simplekrr

`simplekrr`는 Gaussian kernel을 이용한 Kernel Ridge Regression (KRR)을
적합하고 예측하는 간단한 R 패키지입니다.

- Gaussian kernel: $k(x, x') = \exp(-\rho \lVert x - x' \rVert^2)$
- 계수 추정: $\hat\alpha = (K + \lambda I_n)^{-1} y$
- 예측: $\hat f(x) = k(x, X)^\top \hat\alpha$

| 함수 | 설명 |
|----|----|
| `krr_fit(X, y, rho, lambda)` | KRR을 적합하여 $\hat\alpha$를 구하고 `"krr"` 객체를 반환 |
| `predict(object, newdata)` | `"krr"` 객체에 대한 S3 메서드. 새 데이터의 예측값 계산 |

## 설치

``` r
# install.packages("devtools")
devtools::install_github("jegh3211/simplekrr")
```

## 사용 예시

### 1. 데이터 시뮬레이션

$x \sim \text{Unif}(-1, 1)$, $y = \sin(2\pi x) + \varepsilon$,
$\varepsilon \sim N(0, 0.1^2)$로 데이터를 생성합니다.

``` r
library(simplekrr)

set.seed(1)
n = 100
X = matrix(runif(n, -1, 1), ncol = 1)
ftrue = function(x) sin(2 * pi * x)
y = ftrue(X[, 1]) + rnorm(n, sd = 0.1)
```

### 2. 적합

``` r
fit = krr_fit(X, y, rho = 10, lambda = 1e-3)
class(fit)
#> [1] "krr"
head(fit$alpha)
#> [1]   89.026061  -61.853927    4.677449 -103.593933  161.500478  199.931574
```

### 3. 예측

``` r
x_new = c(-0.5, -0.25, 0, 0.25, 0.5)
data.frame(x = x_new, true = ftrue(x_new), pred = predict(fit, x_new))
#>       x          true        pred
#> 1 -0.50 -1.224606e-16 -0.03708098
#> 2 -0.25 -1.000000e+00 -0.99639787
#> 3  0.00  0.000000e+00  0.03990577
#> 4  0.25  1.000000e+00  0.99367758
#> 5  0.50  1.224606e-16 -0.02351217
```

### 4. 시각화

``` r
grid = seq(-1, 1, length.out = 300)
plot(X[, 1], y, pch = 16, col = "gray60", xlab = "x", ylab = "y",
     main = "KRR fit (rho = 10, lambda = 0.001)")
lines(grid, ftrue(grid), col = "blue", lwd = 2, lty = 2)
lines(grid, predict(fit, grid), col = "red", lwd = 2)
legend("topright", c("data", "true f", "KRR fit"),
       col = c("gray60", "blue", "red"), pch = c(16, NA, NA),
       lty = c(NA, 2, 1), lwd = c(NA, 2, 2), bty = "n")
```

![](man/figures/README-plot-1.png)<!-- -->

참 함수와의 RMSE:

``` r
sqrt(mean((predict(fit, grid) - ftrue(grid))^2))
#> [1] 0.03665783
```


;; title: AgeingPopulation
;; version: 1.0.0
;; summary: Synthetic assets smart contract for senior care and elderly services industry exposure
;; description: This contract manages synthetic assets that track the performance of the elderly care sector,
;; allowing users to mint, burn, and trade exposure to senior care and elderly services industry metrics.

;; traits
;;

;; token definitions
(define-fungible-token ageing-population-token)

;; constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_NOT_AUTHORIZED (err u401))
(define-constant ERR_INSUFFICIENT_BALANCE (err u402))
(define-constant ERR_INVALID_AMOUNT (err u403))
(define-constant ERR_INVALID_PRICE (err u404))
(define-constant ERR_PAUSED (err u405))

;; Minimum collateral ratio (150%)
(define-constant MIN_COLLATERAL_RATIO u150)

;; Base fee in basis points (0.1% = 10 basis points)
(define-constant BASE_FEE_BP u10)

;; data vars
(define-data-var contract-paused bool false)
(define-data-var oracle-price uint u10000) ;; Price in micro-units (1.0000 = 10000)
(define-data-var total-collateral uint u0)
(define-data-var fee-collector principal CONTRACT_OWNER)

;; data maps
(define-map user-collateral principal uint)
(define-map user-debt principal uint)
(define-map authorized-oracles principal bool)

;; public functions

;; Initialize the contract (called once by deployer)
(define-public (initialize)
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_NOT_AUTHORIZED)
    (map-set authorized-oracles CONTRACT_OWNER true)
    (ok true)
  )
)

;; Mint synthetic tokens by depositing STX as collateral
(define-public (mint-tokens (collateral-amount uint) (tokens-to-mint uint))
  (let (
    (current-price (var-get oracle-price))
    (required-collateral (/ (* tokens-to-mint current-price MIN_COLLATERAL_RATIO) u10000))
    (user-current-collateral (default-to u0 (map-get? user-collateral tx-sender)))
    (user-current-debt (default-to u0 (map-get? user-debt tx-sender)))
    (fee-amount (/ (* tokens-to-mint BASE_FEE_BP) u10000))
  )
    (asserts! (not (var-get contract-paused)) ERR_PAUSED)
    (asserts! (> collateral-amount u0) ERR_INVALID_AMOUNT)
    (asserts! (> tokens-to-mint u0) ERR_INVALID_AMOUNT)
    (asserts! (>= collateral-amount required-collateral) ERR_INSUFFICIENT_BALANCE)

    ;; Transfer STX collateral from user
    (try! (stx-transfer? collateral-amount tx-sender (as-contract tx-sender)))

    ;; Mint tokens to user (minus fee)
    (try! (ft-mint? ageing-population-token (- tokens-to-mint fee-amount) tx-sender))

    ;; Mint fee tokens to fee collector
    (try! (ft-mint? ageing-population-token fee-amount (var-get fee-collector)))

    ;; Update user collateral and debt
    (map-set user-collateral tx-sender (+ user-current-collateral collateral-amount))
    (map-set user-debt tx-sender (+ user-current-debt tokens-to-mint))

    ;; Update total collateral
    (var-set total-collateral (+ (var-get total-collateral) collateral-amount))

    (ok tokens-to-mint)
  )
)

;; Burn synthetic tokens to withdraw STX collateral
(define-public (burn-tokens (tokens-to-burn uint))
  (let (
    (current-price (var-get oracle-price))
    (user-current-collateral (default-to u0 (map-get? user-collateral tx-sender)))
    (user-current-debt (default-to u0 (map-get? user-debt tx-sender)))
    (collateral-to-return (/ (* tokens-to-burn current-price) u10000))
    (fee-amount (/ (* tokens-to-burn BASE_FEE_BP) u10000))
    (net-collateral-return (- collateral-to-return fee-amount))
  )
    (asserts! (not (var-get contract-paused)) ERR_PAUSED)
    (asserts! (> tokens-to-burn u0) ERR_INVALID_AMOUNT)
    (asserts! (<= tokens-to-burn user-current-debt) ERR_INSUFFICIENT_BALANCE)
    (asserts! (<= collateral-to-return user-current-collateral) ERR_INSUFFICIENT_BALANCE)

    ;; Burn tokens from user
    (try! (ft-burn? ageing-population-token tokens-to-burn tx-sender))

    ;; Return STX collateral to user (minus fee)
    (try! (as-contract (stx-transfer? net-collateral-return tx-sender tx-sender)))

    ;; Transfer fee to fee collector
    (try! (as-contract (stx-transfer? fee-amount (var-get fee-collector) tx-sender)))

    ;; Update user collateral and debt
    (map-set user-collateral tx-sender (- user-current-collateral collateral-to-return))
    (map-set user-debt tx-sender (- user-current-debt tokens-to-burn))

    ;; Update total collateral
    (var-set total-collateral (- (var-get total-collateral) collateral-to-return))

    (ok net-collateral-return)
  )
)

;; Update oracle price (only authorized oracles)
(define-public (update-price (new-price uint))
  (begin
    (asserts! (default-to false (map-get? authorized-oracles tx-sender)) ERR_NOT_AUTHORIZED)
    (asserts! (> new-price u0) ERR_INVALID_PRICE)
    (var-set oracle-price new-price)
    (ok true)
  )
)

;; Add authorized oracle (only contract owner)
(define-public (add-oracle (oracle principal))
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_NOT_AUTHORIZED)
    (map-set authorized-oracles oracle true)
    (ok true)
  )
)

;; Remove authorized oracle (only contract owner)
(define-public (remove-oracle (oracle principal))
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_NOT_AUTHORIZED)
    (map-delete authorized-oracles oracle)
    (ok true)
  )
)

;; Pause/unpause contract (only contract owner)
(define-public (set-paused (paused bool))
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_NOT_AUTHORIZED)
    (var-set contract-paused paused)
    (ok true)
  )
)

;; Update fee collector (only contract owner)
(define-public (set-fee-collector (new-collector principal))
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_NOT_AUTHORIZED)
    (var-set fee-collector new-collector)
    (ok true)
  )
)

;; read only functions

;; Get current oracle price
(define-read-only (get-price)
  (var-get oracle-price)
)

;; Get user collateral balance
(define-read-only (get-user-collateral (user principal))
  (default-to u0 (map-get? user-collateral user))
)

;; Get user debt balance
(define-read-only (get-user-debt (user principal))
  (default-to u0 (map-get? user-debt user))
)

;; Get user collateral ratio
(define-read-only (get-collateral-ratio (user principal))
  (let (
    (collateral (default-to u0 (map-get? user-collateral user)))
    (debt (default-to u0 (map-get? user-debt user)))
    (current-price (var-get oracle-price))
  )
    (if (is-eq debt u0)
      u0
      (/ (* collateral u10000) (* debt current-price))
    )
  )
)

;; Check if user position is healthy (above minimum collateral ratio)
(define-read-only (is-position-healthy (user principal))
  (>= (get-collateral-ratio user) MIN_COLLATERAL_RATIO)
)

;; Get total supply of synthetic tokens
(define-read-only (get-total-supply)
  (ft-get-supply ageing-population-token)
)

;; Get user token balance
(define-read-only (get-balance (user principal))
  (ft-get-balance ageing-population-token user)
)

;; Check if oracle is authorized
(define-read-only (is-oracle-authorized (oracle principal))
  (default-to false (map-get? authorized-oracles oracle))
)

;; Get contract status
(define-read-only (get-contract-info)
  {
    paused: (var-get contract-paused),
    oracle-price: (var-get oracle-price),
    total-collateral: (var-get total-collateral),
    total-supply: (ft-get-supply ageing-population-token),
    fee-collector: (var-get fee-collector)
  }
)

;; private functions

;; Calculate required collateral for a given debt amount
(define-private (calculate-required-collateral (debt-amount uint))
  (/ (* debt-amount (var-get oracle-price) MIN_COLLATERAL_RATIO) u10000)
)

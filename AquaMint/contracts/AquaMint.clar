;; AquaMint - Water-themed NFT Contract
;; A smart contract for minting unique water-themed digital collectibles

;; Define the NFT
(define-non-fungible-token aqua-nft uint)

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-token-owner (err u101))
(define-constant err-listing-not-found (err u102))
(define-constant err-wrong-commission (err u103))
(define-constant err-nft-mint-failed (err u104))
(define-constant err-nft-not-found (err u105))
(define-constant err-sender-equals-recipient (err u106))
(define-constant err-invalid-token-id (err u107))
(define-constant err-max-supply-reached (err u108))
(define-constant err-insufficient-funds (err u109))

;; Data vars
(define-data-var last-token-id uint u0)
(define-data-var max-supply uint u10000)
(define-data-var mint-price uint u1000000) ;; 1 STX in microSTX
(define-data-var minting-enabled bool true)
(define-data-var base-token-uri (string-utf8 256) u"https://aquamint.io/metadata/")

;; Data maps
(define-map token-count principal uint)
(define-map aqua-types uint (string-ascii 32))
(define-map token-metadata uint {
    name: (string-utf8 64),
    description: (string-utf8 256),
    image: (string-utf8 256),
    aqua-type: (string-ascii 32),
    rarity: (string-ascii 16),
    minted-at: uint
})

;; Marketplace maps
(define-map market uint {
    price: uint,
    commission: principal
})

;; Initialize aqua types
(map-set aqua-types u1 "Ocean")
(map-set aqua-types u2 "River")
(map-set aqua-types u3 "Lake")
(map-set aqua-types u4 "Waterfall")
(map-set aqua-types u5 "Spring")
(map-set aqua-types u6 "Glacier")
(map-set aqua-types u7 "Rain")
(map-set aqua-types u8 "Mist")

;; Private functions
(define-private (is-sender-owner (token-id uint))
    (let ((owner (unwrap! (nft-get-owner? aqua-nft token-id) false)))
        (is-eq tx-sender owner)))

(define-private (generate-aqua-type (token-id uint))
    (let ((random-seed (+ token-id stacks-block-height)))
        (+ (mod random-seed u8) u1)))

(define-private (generate-rarity (token-id uint))
    (let ((random-seed (+ (* token-id u13) stacks-block-height)))
        (let ((rarity-roll (mod random-seed u100)))
            (if (< rarity-roll u5) "Legendary"
                (if (< rarity-roll u15) "Epic"
                    (if (< rarity-roll u35) "Rare"
                        "Common"))))))

;; Read-only functions
(define-read-only (get-last-token-id)
    (ok (var-get last-token-id)))

(define-read-only (get-token-uri (token-id uint))
    (ok (some (var-get base-token-uri))))

(define-read-only (get-owner (token-id uint))
    (ok (nft-get-owner? aqua-nft token-id)))

(define-read-only (get-token-metadata (token-id uint))
    (map-get? token-metadata token-id))

(define-read-only (get-user-token-count (user principal))
    (default-to u0 (map-get? token-count user)))

(define-read-only (get-mint-price)
    (ok (var-get mint-price)))

(define-read-only (get-max-supply)
    (ok (var-get max-supply)))

(define-read-only (is-minting-enabled)
    (ok (var-get minting-enabled)))

(define-read-only (get-market-listing (token-id uint))
    (map-get? market token-id))

(define-read-only (get-aqua-type-name (type-id uint))
    (map-get? aqua-types type-id))

;; Public functions
(define-public (mint (recipient principal))
    (let (
        (token-id (+ (var-get last-token-id) u1))
        (current-supply (var-get last-token-id))
        (max-tokens (var-get max-supply))
        (mint-cost (var-get mint-price))
        (aqua-type-id (generate-aqua-type token-id))
        (aqua-type-name (unwrap! (map-get? aqua-types aqua-type-id) err-invalid-token-id))
        (rarity (generate-rarity token-id))
    )
        (asserts! (var-get minting-enabled) err-nft-mint-failed)
        (asserts! (< current-supply max-tokens) err-max-supply-reached)
        (asserts! (>= (stx-get-balance tx-sender) mint-cost) err-insufficient-funds)
        
        ;; Transfer STX payment to contract owner
        (try! (stx-transfer? mint-cost tx-sender contract-owner))
        
        ;; Mint the NFT
        (try! (nft-mint? aqua-nft token-id recipient))
        
        ;; Update last token id
        (var-set last-token-id token-id)
        
        ;; Update user token count
        (map-set token-count recipient (+ (get-user-token-count recipient) u1))
        
        ;; Set token metadata
        (map-set token-metadata token-id {
            name: u"AquaMint NFT",
            description: u"A unique water-themed digital collectible from the AquaMint collection",
            image: u"https://aquamint.io/images/default.png",
            aqua-type: aqua-type-name,
            rarity: rarity,
            minted-at: stacks-block-height
        })
        
        (ok token-id)))

(define-public (transfer (token-id uint) (sender principal) (recipient principal))
    (begin
        (asserts! (is-eq tx-sender sender) err-not-token-owner)
        (asserts! (not (is-eq sender recipient)) err-sender-equals-recipient)
        (try! (nft-transfer? aqua-nft token-id sender recipient))
        
        ;; Update token counts
        (map-set token-count sender (- (get-user-token-count sender) u1))
        (map-set token-count recipient (+ (get-user-token-count recipient) u1))
        
        (ok true)))

(define-public (list-in-ustx (token-id uint) (price uint) (commission principal))
    (let ((listing {price: price, commission: commission}))
        (asserts! (is-sender-owner token-id) err-not-token-owner)
        (map-set market token-id listing)
        (ok true)))

(define-public (unlist-in-ustx (token-id uint))
    (begin
        (asserts! (is-sender-owner token-id) err-not-token-owner)
        (map-delete market token-id)
        (ok true)))

(define-public (buy-in-ustx (token-id uint) (commission principal))
    (let (
        (owner (unwrap! (nft-get-owner? aqua-nft token-id) err-nft-not-found))
        (listing (unwrap! (map-get? market token-id) err-listing-not-found))
        (price (get price listing))
        (market-commission (get commission listing))
    )
        (asserts! (is-eq commission market-commission) err-wrong-commission)
        (asserts! (not (is-eq tx-sender owner)) err-sender-equals-recipient)
        
        ;; Transfer STX to owner
        (try! (stx-transfer? price tx-sender owner))
        
        ;; Transfer NFT to buyer
        (try! (nft-transfer? aqua-nft token-id owner tx-sender))
        
        ;; Update token counts
        (map-set token-count owner (- (get-user-token-count owner) u1))
        (map-set token-count tx-sender (+ (get-user-token-count tx-sender) u1))
        
        ;; Remove listing
        (map-delete market token-id)
        
        (ok true)))

;; Admin functions
(define-public (set-mint-price (new-price uint))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (var-set mint-price new-price)
        (ok true)))

(define-public (set-max-supply (new-max uint))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (>= new-max (var-get last-token-id)) err-invalid-token-id)
        (var-set max-supply new-max)
        (ok true)))

(define-public (toggle-minting)
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (var-set minting-enabled (not (var-get minting-enabled)))
        (ok (var-get minting-enabled))))

(define-public (set-base-uri (new-base-uri (string-utf8 256)))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (var-set base-token-uri new-base-uri)
        (ok true)))

(define-public (withdraw-funds)
    (let ((contract-balance (stx-get-balance (as-contract tx-sender))))
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (try! (as-contract (stx-transfer? contract-balance tx-sender contract-owner)))
        (ok contract-balance)))

(define-public (update-token-metadata (token-id uint) (name (string-utf8 64)) (description (string-utf8 256)) (image (string-utf8 256)))
    (let ((existing-metadata (unwrap! (map-get? token-metadata token-id) err-nft-not-found)))
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (map-set token-metadata token-id {
            name: name,
            description: description,
            image: image,
            aqua-type: (get aqua-type existing-metadata),
            rarity: (get rarity existing-metadata),
            minted-at: (get minted-at existing-metadata)
        })
        (ok true)))
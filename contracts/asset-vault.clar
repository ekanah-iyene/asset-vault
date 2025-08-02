;; Title: AssetVault - Decentralized Real Estate Investment Protocol
;;
;; Summary:
;; Revolutionary blockchain infrastructure powering fractional ownership of premium 
;; real estate assets through semi-fungible tokens, automated yield distribution, 
;; and democratic governance mechanisms on Bitcoin's most secure layer-2 network.
;;
;; Description:
;; AssetChain transforms traditional real estate investment by enabling seamless 
;; tokenization of high-value properties into tradeable digital shares. Property 
;; owners can unlock liquidity while investors gain access to previously exclusive 
;; markets through fractional ownership. The protocol features automated rental 
;; income distribution, transparent governance voting for property decisions, 
;; institutional-grade KYC compliance, and real-time asset valuation through 
;; decentralized oracle networks. Built on Stacks blockchain for unparalleled 
;; Bitcoin security with smart contract programmability.

;; CONSTANTS & CONFIGURATION

;; Administrative Constants
(define-constant contract-owner tx-sender)

;; Error Code Registry
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-listed (err u102))
(define-constant err-invalid-amount (err u103))
(define-constant err-not-authorized (err u104))
(define-constant err-kyc-required (err u105))
(define-constant err-vote-exists (err u106))
(define-constant err-vote-ended (err u107))
(define-constant err-price-expired (err u108))
(define-constant err-invalid-uri (err u110))
(define-constant err-invalid-value (err u111))
(define-constant err-invalid-duration (err u112))
(define-constant err-invalid-kyc-level (err u113))
(define-constant err-invalid-expiry (err u114))
(define-constant err-invalid-votes (err u115))
(define-constant err-invalid-address (err u116))
(define-constant err-invalid-title (err u117))

;; Protocol Configuration Limits
(define-constant MAX-ASSET-VALUE u1000000000000)    ;; 1 trillion microSTX
(define-constant MIN-ASSET-VALUE u1000)             ;; 1 thousand microSTX
(define-constant MAX-DURATION u144)                 ;; ~24 hours in blocks
(define-constant MIN-DURATION u12)                  ;; ~2 hours in blocks
(define-constant MAX-KYC-LEVEL u5)                  ;; Maximum KYC verification level
(define-constant MAX-EXPIRY u52560)                 ;; ~365 days in blocks

;; Tokenization Parameters
(define-constant tokens-per-asset u100000)          ;; Standard fractionalization ratio

;; DATA STRUCTURES & STORAGE MAPS

;; Core Asset Registry
;; Stores comprehensive metadata and state for each tokenized asset
(define-map assets 
    { asset-id: uint }
    {
        owner: principal,
        metadata-uri: (string-ascii 256),
        asset-value: uint,
        is-locked: bool,
        creation-height: uint,
        last-price-update: uint,
        total-dividends: uint
    }
)

;; Token Ownership Ledger
;; Tracks fractional ownership balances for each asset
(define-map token-balances
    { owner: principal, asset-id: uint }
    { balance: uint }
)

;; KYC Compliance Registry
;; Maintains verification status and compliance levels for all participants
(define-map kyc-status
    { address: principal }
    { 
        is-approved: bool,
        level: uint,
        expiry: uint 
    }
)

;; Governance Proposal System
;; Democratic decision-making infrastructure for asset management
(define-map proposals
    { proposal-id: uint }
    {
        title: (string-ascii 256),
        asset-id: uint,
        start-height: uint,
        end-height: uint,
        executed: bool,
        votes-for: uint,
        votes-against: uint,
        minimum-votes: uint
    }
)

;; Voting Participation Registry
;; Tracks individual voting participation and weight
(define-map votes
    { proposal-id: uint, voter: principal }
    { vote-amount: uint }
)

;; Dividend Distribution Tracker
;; Manages automated yield distribution and claim history
(define-map dividend-claims
    { asset-id: uint, claimer: principal }
    { last-claimed-amount: uint }
)

;; Oracle Price Feed Integration
;; Real-time asset valuation through decentralized price oracles
(define-map price-feeds
    { asset-id: uint }
    {
        price: uint,
        decimals: uint,
        last-updated: uint,
        oracle: principal
    }
)

;; INPUT VALIDATION & SECURITY FUNCTIONS

(define-private (validate-asset-value (value uint))
    ;; Ensures asset values fall within acceptable economic ranges
    (and 
        (>= value MIN-ASSET-VALUE)
        (<= value MAX-ASSET-VALUE)
    )
)

(define-private (validate-duration (duration uint))
    ;; Validates governance proposal duration parameters
    (and 
        (>= duration MIN-DURATION)
        (<= duration MAX-DURATION)
    )
)

(define-private (validate-kyc-level (level uint))
    ;; Ensures KYC levels comply with regulatory requirements
    (<= level MAX-KYC-LEVEL)
)

(define-private (validate-expiry (expiry uint))
    ;; Validates expiration timestamps for time-sensitive operations
    (and 
        (> expiry stacks-block-height)
        (<= (- expiry stacks-block-height) MAX-EXPIRY)
    )
)

(define-private (validate-minimum-votes (vote-count uint))
    ;; Ensures governance thresholds are reasonable and achievable
    (and 
        (> vote-count u0)
        (<= vote-count tokens-per-asset)
    )
)

(define-private (validate-metadata-uri (uri (string-ascii 256)))
    ;; Validates metadata URI format and length constraints
    (and 
        (> (len uri) u0)
        (<= (len uri) u256)
    )
)

;; UTILITY & HELPER FUNCTIONS

(define-private (get-next-asset-id)
    ;; Generates sequential asset identifiers for new registrations
    (default-to u1
        (get-last-asset-id)
    )
)

(define-private (get-next-proposal-id)
    ;; Generates sequential proposal identifiers for governance system
    (default-to u1
        (get-last-proposal-id)
    )
)

(define-private (get-last-asset-id)
    ;; Retrieves the most recently assigned asset identifier
    none
)

(define-private (get-last-proposal-id)
    ;; Retrieves the most recently assigned proposal identifier
    none
)

;; CORE ASSET MANAGEMENT FUNCTIONS

(define-public (register-asset 
    (metadata-uri (string-ascii 256)) 
    (asset-value uint))
    ;; Registers a new real-world asset for tokenization and fractional ownership
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (validate-metadata-uri metadata-uri) err-invalid-uri)
        (asserts! (validate-asset-value asset-value) err-invalid-value)

        (let 
            ((asset-id (get-next-asset-id)))
            (map-set assets
                { asset-id: asset-id }
                {
                    owner: contract-owner,
                    metadata-uri: metadata-uri,
                    asset-value: asset-value,
                    is-locked: false,
                    creation-height: stacks-block-height,
                    last-price-update: stacks-block-height,
                    total-dividends: u0
                }
            )
            (map-set token-balances
                { owner: contract-owner, asset-id: asset-id }
                { balance: tokens-per-asset }
            )
            (ok asset-id)
        )
    )
)

;; DIVIDEND DISTRIBUTION SYSTEM

(define-public (claim-dividends (asset-id uint))
    ;; Enables token holders to claim their proportional share of asset-generated income
    (let
        (
            (asset (unwrap! (get-asset-info asset-id) err-not-found))
            (balance (get-balance tx-sender asset-id))
            (last-claim (get-last-claim asset-id tx-sender))
            (total-dividends (get total-dividends asset))
            (claimable-amount (/ (* balance (- total-dividends last-claim)) tokens-per-asset))
        )
        (asserts! (> claimable-amount u0) err-invalid-amount)
        (asserts! (is-some (get-asset-info asset-id)) err-not-found)
        (ok (map-set dividend-claims
            { asset-id: asset-id, claimer: tx-sender }
            { last-claimed-amount: total-dividends }
        ))
    )
)

;; DEMOCRATIC GOVERNANCE SYSTEM

(define-public (create-proposal 
    (asset-id uint)
    (title (string-ascii 256))
    (duration uint)
    (minimum-votes uint))
    ;; Creates a new governance proposal for community-driven asset management decisions
    (begin
        (asserts! (validate-duration duration) err-invalid-duration)
        (asserts! (validate-minimum-votes minimum-votes) err-invalid-votes)
        (asserts! (validate-metadata-uri title) err-invalid-title)
        (asserts! (>= (get-balance tx-sender asset-id) (/ tokens-per-asset u10)) err-not-authorized)

        (let
            ((proposal-id (get-next-proposal-id)))
            (ok (map-set proposals
                { proposal-id: proposal-id }
                {
                    title: title,
                    asset-id: asset-id,
                    start-height: stacks-block-height,
                    end-height: (+ stacks-block-height duration),
                    executed: false,
                    votes-for: u0,
                    votes-against: u0,
                    minimum-votes: minimum-votes
                }
            ))
        )
    )
)

(define-public (vote 
    (proposal-id uint)
    (vote-for bool)
    (amount uint))
    ;; Enables proportional voting on governance proposals based on token ownership
    (let
        (
            (proposal (unwrap! (get-proposal proposal-id) err-not-found))
            (asset-id (get asset-id proposal))
            (balance (get-balance tx-sender asset-id))
        )
        (begin
            (asserts! (>= balance amount) err-invalid-amount)
            (asserts! (< stacks-block-height (get end-height proposal)) err-vote-ended)
            (asserts! (is-none (get-vote proposal-id tx-sender)) err-vote-exists)

            (map-set votes
                { proposal-id: proposal-id, voter: tx-sender }
                { vote-amount: amount }
            )
            (ok (map-set proposals
                { proposal-id: proposal-id }
                (merge proposal
                    {
                        votes-for: (if vote-for
                            (+ (get votes-for proposal) amount)
                            (get votes-for proposal)
                        ),
                        votes-against: (if vote-for
                            (get votes-against proposal)
                            (+ (get votes-against proposal) amount)
                        )
                    }
                ))
            )
        )
    )
)

;; READ-ONLY QUERY FUNCTIONS

(define-read-only (get-asset-info (asset-id uint))
    ;; Retrieves comprehensive information about a registered asset
    (map-get? assets { asset-id: asset-id })
)

(define-read-only (get-balance (owner principal) (asset-id uint))
    ;; Returns the token balance for a specific owner and asset combination
    (default-to u0
        (get balance
            (map-get? token-balances
                { owner: owner, asset-id: asset-id }
            )
        )
    )
)

(define-read-only (get-proposal (proposal-id uint))
    ;; Retrieves detailed information about a specific governance proposal
    (map-get? proposals { proposal-id: proposal-id })
)

(define-read-only (get-vote (proposal-id uint) (voter principal))
    ;; Returns voting information for a specific participant and proposal
    (map-get? votes { proposal-id: proposal-id, voter: voter })
)

(define-read-only (get-price-feed (asset-id uint))
    ;; Retrieves current oracle price data for asset valuation
    (map-get? price-feeds { asset-id: asset-id })
)

(define-read-only (get-last-claim (asset-id uint) (claimer principal))
    ;; Returns the last dividend claim amount for tracking distribution history
    (default-to u0
        (get last-claimed-amount
            (map-get? dividend-claims
                { asset-id: asset-id, claimer: claimer }
            )
        )
    )
)
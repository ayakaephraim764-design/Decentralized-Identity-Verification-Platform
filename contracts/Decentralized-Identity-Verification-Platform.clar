(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-expired (err u104))
(define-constant err-invalid-verifier (err u105))
(define-constant err-not-verified (err u106))
(define-constant err-already-revoked (err u107))

(define-map identities
    principal
    {
        name: (string-ascii 100),
        created-at: uint,
        verified: bool,
        verification-count: uint,
        revoked: bool
    }
)

(define-map verifiers
    principal
    {
        approved: bool,
        verifications-performed: uint,
        reputation-score: uint,
        added-at: uint
    }
)

(define-map verifications
    { identity: principal, verifier: principal }
    {
        verified-at: uint,
        expiry: uint,
        credential-type: (string-ascii 50),
        revoked: bool
    }
)

(define-map credential-types
    (string-ascii 50)
    {
        active: bool,
        verification-duration: uint,
        required-verifications: uint
    }
)

(define-data-var total-identities uint u0)
(define-data-var total-verifiers uint u0)
(define-data-var total-verifications uint u0)

(define-public (register-identity (name (string-ascii 100)))
    (let
        (
            (caller tx-sender)
        )
        (asserts! (is-none (map-get? identities caller)) err-already-exists)
        (map-set identities caller {
            name: name,
            created-at: stacks-block-height,
            verified: false,
            verification-count: u0,
            revoked: false
        })
        (var-set total-identities (+ (var-get total-identities) u1))
        (ok true)
    )
)

(define-public (add-verifier (verifier principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (is-none (map-get? verifiers verifier)) err-already-exists)
        (map-set verifiers verifier {
            approved: true,
            verifications-performed: u0,
            reputation-score: u100,
            added-at: stacks-block-height
        })
        (var-set total-verifiers (+ (var-get total-verifiers) u1))
        (ok true)
    )
)

(define-public (remove-verifier (verifier principal))
    (let
        (
            (verifier-data (unwrap! (map-get? verifiers verifier) err-not-found))
        )
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (map-set verifiers verifier (merge verifier-data { approved: false }))
        (ok true)
    )
)

(define-public (add-credential-type (credential-type (string-ascii 50)) (duration uint) (required-verifications uint))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (map-set credential-types credential-type {
            active: true,
            verification-duration: duration,
            required-verifications: required-verifications
        })
        (ok true)
    )
)

(define-public (verify-identity (identity principal) (credential-type (string-ascii 50)))
    (let
        (
            (caller tx-sender)
            (verifier-data (unwrap! (map-get? verifiers caller) err-invalid-verifier))
            (identity-data (unwrap! (map-get? identities identity) err-not-found))
            (credential-data (unwrap! (map-get? credential-types credential-type) err-not-found))
        )
        (asserts! (get approved verifier-data) err-unauthorized)
        (asserts! (not (get revoked identity-data)) err-already-revoked)
        (asserts! (get active credential-data) err-not-found)
        (map-set verifications { identity: identity, verifier: caller } {
            verified-at: stacks-block-height,
            expiry: (+ stacks-block-height (get verification-duration credential-data)),
            credential-type: credential-type,
            revoked: false
        })
        (map-set identities identity (merge identity-data {
            verified: true,
            verification-count: (+ (get verification-count identity-data) u1)
        }))
        (map-set verifiers caller (merge verifier-data {
            verifications-performed: (+ (get verifications-performed verifier-data) u1),
            reputation-score: (+ (get reputation-score verifier-data) u10)
        }))
        (var-set total-verifications (+ (var-get total-verifications) u1))
        (ok true)
    )
)

(define-public (revoke-verification (identity principal) (verifier principal))
    (let
        (
            (caller tx-sender)
            (verification-data (unwrap! (map-get? verifications { identity: identity, verifier: verifier }) err-not-found))
        )
        (asserts! (or (is-eq caller contract-owner) (is-eq caller verifier)) err-unauthorized)
        (asserts! (not (get revoked verification-data)) err-already-revoked)
        (map-set verifications { identity: identity, verifier: verifier } (merge verification-data { revoked: true }))
        (ok true)
    )
)

(define-public (revoke-identity (identity principal))
    (let
        (
            (identity-data (unwrap! (map-get? identities identity) err-not-found))
        )
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (not (get revoked identity-data)) err-already-revoked)
        (map-set identities identity (merge identity-data { revoked: true, verified: false }))
        (ok true)
    )
)

(define-read-only (get-identity (identity principal))
    (ok (map-get? identities identity))
)

(define-read-only (get-verifier (verifier principal))
    (ok (map-get? verifiers verifier))
)

(define-read-only (get-verification (identity principal) (verifier principal))
    (ok (map-get? verifications { identity: identity, verifier: verifier }))
)

(define-read-only (get-credential-type (credential-type (string-ascii 50)))
    (ok (map-get? credential-types credential-type))
)

(define-read-only (is-verification-valid (identity principal) (verifier principal))
    (match (map-get? verifications { identity: identity, verifier: verifier })
        verification-data
            (ok (and
                (not (get revoked verification-data))
                (< stacks-block-height (get expiry verification-data))
            ))
        (ok false)
    )
)

(define-read-only (get-total-identities)
    (ok (var-get total-identities))
)

(define-read-only (get-total-verifiers)
    (ok (var-get total-verifiers))
)

(define-read-only (get-total-verifications)
    (ok (var-get total-verifications))
)

(define-read-only (is-identity-verified (identity principal))
    (match (map-get? identities identity)
        identity-data
            (ok (and
                (get verified identity-data)
                (not (get revoked identity-data))
            ))
        (ok false)
    )
)

(define-read-only (get-verifier-reputation (verifier principal))
    (match (map-get? verifiers verifier)
        verifier-data
            (ok (some (get reputation-score verifier-data)))
        (ok none)
    )
)


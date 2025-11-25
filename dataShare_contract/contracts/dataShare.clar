;; title: dataShare
;; version: 1.0.0
;; summary: Manages ownership tokens for scientific datasets with derivative minting and collaboration governance
;; description: A smart contract for managing dataset ownership NFTs, allowing researchers to mint
;;              data derivatives and govern collaboration access rights on-chain.

;; traits
;; Define SIP-009 NFT trait inline
(define-trait sip009-nft-trait
    (
        ;; Last token ID, limited to uint range
        (get-last-token-id () (response uint uint))

        ;; URI for metadata associated with the token
        (get-token-uri (uint) (response (optional (string-ascii 256)) uint))

        ;; Owner of a given token identifier
        (get-owner (uint) (response (optional principal) uint))

        ;; Transfer from one principal to another
        (transfer (uint principal principal) (response bool uint))
    )
)

;; token definitions
(define-non-fungible-token dataset-token uint)

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-token-owner (err u101))
(define-constant err-token-not-found (err u102))
(define-constant err-not-authorized (err u103))
(define-constant err-already-exists (err u104))
(define-constant err-invalid-parent (err u105))
(define-constant err-access-denied (err u106))

;; data vars
(define-data-var last-token-id uint u0)

;; data maps
;; Dataset metadata storage
(define-map datasets
    uint  ;; token-id
    {
        creator: principal,
        name: (string-ascii 64),
        description: (string-utf8 256),
        data-hash: (buff 32),  ;; IPFS or similar hash
        created-at: uint,
        is-derivative: bool,
        parent-id: (optional uint)
    }
)

;; Derivative tracking - maps parent dataset to all its derivatives
(define-map derivatives
    uint  ;; parent-token-id
    (list 100 uint)  ;; list of derivative token-ids
)

;; Access rights management
(define-map access-rights
    { dataset-id: uint, researcher: principal }
    {
        can-read: bool,
        can-derive: bool,
        granted-by: principal,
        granted-at: uint
    }
)

;; Collaboration proposals for governance
(define-map collaboration-proposals
    uint  ;; proposal-id
    {
        dataset-id: uint,
        proposer: principal,
        researcher: principal,
        access-level: (string-ascii 20),
        status: (string-ascii 20),  ;; pending, approved, rejected
        votes-for: uint,
        votes-against: uint
    }
)

(define-data-var last-proposal-id uint u0)

;; Track who has voted on proposals
(define-map proposal-votes
    { proposal-id: uint, voter: principal }
    bool
)

;; SIP-009 NFT trait implementation
(define-read-only (get-last-token-id)
    (ok (var-get last-token-id))
)

(define-read-only (get-token-uri (token-id uint))
    (ok (some (concat "ipfs://dataset/" (uint-to-ascii token-id))))
)

(define-read-only (get-owner (token-id uint))
    (ok (nft-get-owner? dataset-token token-id))
)

(define-public (transfer (token-id uint) (sender principal) (recipient principal))
    (begin
        (asserts! (is-eq tx-sender sender) err-not-authorized)
        (asserts! (is-eq sender (unwrap! (nft-get-owner? dataset-token token-id) err-token-not-found)) err-not-token-owner)
        (nft-transfer? dataset-token token-id sender recipient)
    )
)

;; public functions

;; Mint a new original dataset NFT
(define-public (mint-dataset (name (string-ascii 64)) (description (string-utf8 256)) (data-hash (buff 32)))
    (let
        (
            (token-id (+ (var-get last-token-id) u1))
        )
        (try! (nft-mint? dataset-token token-id tx-sender))
        (map-set datasets token-id {
            creator: tx-sender,
            name: name,
            description: description,
            data-hash: data-hash,
            created-at: stacks-block-height,
            is-derivative: false,
            parent-id: none
        })
        (var-set last-token-id token-id)
        (ok token-id)
    )
)

;; Mint a derivative dataset from a parent dataset
(define-public (mint-derivative
    (parent-id uint)
    (name (string-ascii 64))
    (description (string-utf8 256))
    (data-hash (buff 32)))
    (let
        (
            (token-id (+ (var-get last-token-id) u1))
            (parent-data (unwrap! (map-get? datasets parent-id) err-invalid-parent))
            (current-derivatives (default-to (list) (map-get? derivatives parent-id)))
        )
        ;; Check if caller has derive permission
        (asserts! (or
            (is-eq tx-sender (get creator parent-data))
            (has-derive-access parent-id tx-sender)
        ) err-access-denied)

        (try! (nft-mint? dataset-token token-id tx-sender))
        (map-set datasets token-id {
            creator: tx-sender,
            name: name,
            description: description,
            data-hash: data-hash,
            created-at: stacks-block-height,
            is-derivative: true,
            parent-id: (some parent-id)
        })

        ;; Add to derivatives list
        (map-set derivatives parent-id (unwrap-panic (as-max-len? (append current-derivatives token-id) u100)))

        (var-set last-token-id token-id)
        (ok token-id)
    )
)

;; Grant access rights to a researcher (only dataset owner can grant)
(define-public (grant-access
    (dataset-id uint)
    (researcher principal)
    (can-read bool)
    (can-derive bool))
    (let
        (
            (dataset (unwrap! (map-get? datasets dataset-id) err-token-not-found))
        )
        (asserts! (is-eq tx-sender (get creator dataset)) err-not-token-owner)
        (ok (map-set access-rights
            { dataset-id: dataset-id, researcher: researcher }
            {
                can-read: can-read,
                can-derive: can-derive,
                granted-by: tx-sender,
                granted-at: stacks-block-height
            }
        ))
    )
)

;; Revoke access rights (only dataset owner can revoke)
(define-public (revoke-access (dataset-id uint) (researcher principal))
    (let
        (
            (dataset (unwrap! (map-get? datasets dataset-id) err-token-not-found))
        )
        (asserts! (is-eq tx-sender (get creator dataset)) err-not-token-owner)
        (ok (map-delete access-rights { dataset-id: dataset-id, researcher: researcher }))
    )
)

;; Create a collaboration proposal
(define-public (create-collaboration-proposal
    (dataset-id uint)
    (researcher principal)
    (access-level (string-ascii 20)))
    (let
        (
            (proposal-id (+ (var-get last-proposal-id) u1))
        )
        (asserts! (is-some (map-get? datasets dataset-id)) err-token-not-found)
        (map-set collaboration-proposals proposal-id {
            dataset-id: dataset-id,
            proposer: tx-sender,
            researcher: researcher,
            access-level: access-level,
            status: "pending",
            votes-for: u0,
            votes-against: u0
        })
        (var-set last-proposal-id proposal-id)
        (ok proposal-id)
    )
)

;; Vote on a collaboration proposal (dataset owner and stakeholders)
(define-public (vote-on-proposal (proposal-id uint) (vote-for bool))
    (let
        (
            (proposal (unwrap! (map-get? collaboration-proposals proposal-id) err-token-not-found))
            (dataset-id (get dataset-id proposal))
            (dataset (unwrap! (map-get? datasets dataset-id) err-token-not-found))
        )
        ;; Only dataset owner can vote for now (can be extended to include other stakeholders)
        (asserts! (is-eq tx-sender (get creator dataset)) err-not-authorized)
        (asserts! (is-none (map-get? proposal-votes { proposal-id: proposal-id, voter: tx-sender })) err-already-exists)

        (map-set proposal-votes { proposal-id: proposal-id, voter: tx-sender } true)
        (map-set collaboration-proposals proposal-id
            (merge proposal {
                votes-for: (if vote-for (+ (get votes-for proposal) u1) (get votes-for proposal)),
                votes-against: (if vote-for (get votes-against proposal) (+ (get votes-against proposal) u1))
            })
        )
        (ok true)
    )
)

;; Execute an approved collaboration proposal
(define-public (execute-proposal (proposal-id uint))
    (let
        (
            (proposal (unwrap! (map-get? collaboration-proposals proposal-id) err-token-not-found))
            (dataset-id (get dataset-id proposal))
        )
        (asserts! (is-eq (get status proposal) "pending") err-not-authorized)
        (asserts! (> (get votes-for proposal) (get votes-against proposal)) err-not-authorized)

        ;; Grant access based on access level
        (try! (grant-access
            dataset-id
            (get researcher proposal)
            true
            (is-eq (get access-level proposal) "full")
        ))

        (map-set collaboration-proposals proposal-id
            (merge proposal { status: "approved" })
        )
        (ok true)
    )
)

;; read only functions

;; Get dataset information
(define-read-only (get-dataset-info (token-id uint))
    (map-get? datasets token-id)
)

;; Get all derivatives of a dataset
(define-read-only (get-derivatives (parent-id uint))
    (default-to (list) (map-get? derivatives parent-id))
)

;; Check if a researcher has read access
(define-read-only (has-read-access (dataset-id uint) (researcher principal))
    (let
        (
            (dataset (unwrap! (map-get? datasets dataset-id) false))
            (access (map-get? access-rights { dataset-id: dataset-id, researcher: researcher }))
        )
        (or
            (is-eq researcher (get creator dataset))
            (match access rights (get can-read rights) false)
        )
    )
)

;; Check if a researcher has derive access
(define-read-only (has-derive-access (dataset-id uint) (researcher principal))
    (let
        (
            (dataset (unwrap! (map-get? datasets dataset-id) false))
            (access (map-get? access-rights { dataset-id: dataset-id, researcher: researcher }))
        )
        (or
            (is-eq researcher (get creator dataset))
            (match access rights (get can-derive rights) false)
        )
    )
)

;; Get access rights for a specific researcher and dataset
(define-read-only (get-access-rights (dataset-id uint) (researcher principal))
    (map-get? access-rights { dataset-id: dataset-id, researcher: researcher })
)

;; Get collaboration proposal details
(define-read-only (get-proposal (proposal-id uint))
    (map-get? collaboration-proposals proposal-id)
)

;; Get total number of datasets
(define-read-only (get-total-datasets)
    (ok (var-get last-token-id))
)

;; private functions

;; Helper function to convert uint to ascii (simplified version)
(define-private (uint-to-ascii (value uint))
    (if (<= value u9)
        (unwrap-panic (element-at "0123456789" value))
        "unknown"
    )
)

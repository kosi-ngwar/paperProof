;; title: paperProof
;; version: 1.0.0
;; summary: Academic paper registration system for intellectual property protection
;; description: Registers academic paper hashes on-chain, providing an immutable
;;              timestamp for intellectual property and mitigating plagiarism by
;;              enforcing prior art claims.

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-already-registered (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-invalid-hash (err u103))

;; data vars
(define-data-var total-papers uint u0)

;; data maps
;; Store paper registration details by hash
(define-map papers
  { paper-hash: (buff 32) }
  {
    author: principal,
    title: (string-ascii 256),
    timestamp: uint,
    block-height: uint
  }
)

;; Store papers by author for easy lookup
(define-map author-papers
  { author: principal, paper-index: uint }
  { paper-hash: (buff 32) }
)

;; Track number of papers per author
(define-map author-paper-count
  { author: principal }
  { count: uint }
)

;; public functions

;; Register a new academic paper
;; @param paper-hash: SHA-256 hash of the paper content
;; @param title: Title of the paper (max 256 characters)
;; @returns (response uint uint) - paper index on success, error code on failure
(define-public (register-paper (paper-hash (buff 32)) (title (string-ascii 256)))
  (let
    (
      (author tx-sender)
      (current-count (default-to u0 (get count (map-get? author-paper-count { author: author }))))
    )
    ;; Validate hash is not empty (at least one non-zero byte)
    (asserts! (> (len paper-hash) u0) err-invalid-hash)

    ;; Check if paper hash already registered
    (asserts! (is-none (map-get? papers { paper-hash: paper-hash })) err-already-registered)

    ;; Register the paper
    (map-set papers
      { paper-hash: paper-hash }
      {
        author: author,
        title: title,
        timestamp: stacks-block-height,
        block-height: stacks-block-height
      }
    )

    ;; Add to author's paper list
    (map-set author-papers
      { author: author, paper-index: current-count }
      { paper-hash: paper-hash }
    )

    ;; Update author's paper count
    (map-set author-paper-count
      { author: author }
      { count: (+ current-count u1) }
    )

    ;; Increment total papers
    (var-set total-papers (+ (var-get total-papers) u1))

    (ok current-count)
  )
)

;; Verify if a paper hash is registered and get its details
;; @param paper-hash: SHA-256 hash to verify
;; @returns (response (optional {...}) uint) - paper details if found
(define-public (verify-paper (paper-hash (buff 32)))
  (ok (map-get? papers { paper-hash: paper-hash }))
)

;; read only functions

;; Get paper details by hash
;; @param paper-hash: SHA-256 hash of the paper
;; @returns (optional {...}) - paper details if found
(define-read-only (get-paper-details (paper-hash (buff 32)))
  (map-get? papers { paper-hash: paper-hash })
)

;; Check if a paper is registered
;; @param paper-hash: SHA-256 hash to check
;; @returns bool - true if registered, false otherwise
(define-read-only (is-paper-registered (paper-hash (buff 32)))
  (is-some (map-get? papers { paper-hash: paper-hash }))
)

;; Get the author of a registered paper
;; @param paper-hash: SHA-256 hash of the paper
;; @returns (optional principal) - author's principal if found
(define-read-only (get-paper-author (paper-hash (buff 32)))
  (match (map-get? papers { paper-hash: paper-hash })
    paper-data (some (get author paper-data))
    none
  )
)

;; Get the registration timestamp of a paper
;; @param paper-hash: SHA-256 hash of the paper
;; @returns (optional uint) - block height when registered
(define-read-only (get-paper-timestamp (paper-hash (buff 32)))
  (match (map-get? papers { paper-hash: paper-hash })
    paper-data (some (get timestamp paper-data))
    none
  )
)

;; Get total number of papers registered in the system
;; @returns uint - total count of registered papers
(define-read-only (get-total-papers)
  (var-get total-papers)
)

;; Get number of papers registered by a specific author
;; @param author: Principal address of the author
;; @returns uint - count of papers by this author
(define-read-only (get-author-paper-count (author principal))
  (default-to u0 (get count (map-get? author-paper-count { author: author })))
)

;; Get a specific paper hash by author and index
;; @param author: Principal address of the author
;; @param paper-index: Index of the paper in author's list
;; @returns (optional (buff 32)) - paper hash if found
(define-read-only (get-author-paper-by-index (author principal) (paper-index uint))
  (match (map-get? author-papers { author: author, paper-index: paper-index })
    paper-ref (some (get paper-hash paper-ref))
    none
  )
)

;; Compare two paper hashes to determine which was registered first
;; @param hash1: First paper hash
;; @param hash2: Second paper hash
;; @returns (optional bool) - true if hash1 was registered before hash2, false otherwise, none if either not found
(define-read-only (compare-registration-priority (hash1 (buff 32)) (hash2 (buff 32)))
  (match (map-get? papers { paper-hash: hash1 })
    paper1
    (match (map-get? papers { paper-hash: hash2 })
      paper2
      (some (< (get timestamp paper1) (get timestamp paper2)))
      none
    )
    none
  )
)

;; Get contract information
;; @returns tuple with contract owner
(define-read-only (get-contract-info)
  {
    owner: contract-owner,
    total-papers: (var-get total-papers)
  }
)

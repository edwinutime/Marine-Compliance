;; Sustainable Fisheries Management System Smart Contract
;; A comprehensive smart contract for managing fishing certifications, monitoring sustainable practices,
;; tracking catch quotas, and incentivizing environmentally responsible fishing operations through
;; transparent certification and reward mechanisms

;; Contract authority - the regulatory body managing the fisheries system
(define-constant contract-authority tx-sender)

;; Authorization and existence error codes
(define-constant ERR-UNAUTHORIZED-ACCESS (err u100))
(define-constant ERR-FISHER-PROFILE-NOT-FOUND (err u101))
(define-constant ERR-FISHER-PROFILE-ALREADY-EXISTS (err u102))
(define-constant ERR-CERTIFICATION-RECORD-NOT-FOUND (err u106))
(define-constant ERR-CERTIFICATION-HAS-EXPIRED (err u107))

;; Validation error codes for input data
(define-constant ERR-INVALID-GEOGRAPHIC-COORDINATES (err u103))
(define-constant ERR-INVALID-CATCH-QUANTITY (err u104))
(define-constant ERR-INVALID-SPECIES-IDENTIFIER (err u111))
(define-constant ERR-INVALID-INPUT-DATA (err u114))

;; Operational error codes for business logic
(define-constant ERR-ANNUAL-QUOTA-EXCEEDED (err u105))
(define-constant ERR-SUSTAINABILITY-SCORE-TOO-LOW (err u108))
(define-constant ERR-REWARD-COMPUTATION-FAILED (err u109))
(define-constant ERR-TOKEN-TRANSFER-FAILED (err u110))
(define-constant ERR-FISHING-SEASON-CLOSED (err u112))
(define-constant ERR-FISHING-GEAR-NOT-APPROVED (err u113))

;; Certification and scoring thresholds
(define-constant minimum-certification-score u70)
(define-constant maximum-sustainability-score u100)
(define-constant certification-duration-days u365)
(define-constant sustainability-reward-multiplier u10)

;; Geographic boundary constraints for fishing zones
(define-constant maximum-latitude-degrees 90)
(define-constant minimum-latitude-degrees -90)
(define-constant maximum-longitude-degrees 180)
(define-constant minimum-longitude-degrees -180)

;; Operational limits for catch and quotas
(define-constant maximum-yearly-quota u1000000)
(define-constant maximum-single-catch-quantity u10000)
(define-constant maximum-environmental-impact-score u100)

;; Fisher profile registry mapping principal addresses to detailed fisher information
(define-map fisher-registry
    { fisher-principal: principal }
    {
        fisher-full-name: (string-ascii 50),
        registered-vessel-name: (string-ascii 50),
        fishing-license-id: (string-ascii 20),
        profile-creation-block: uint,
        profile-active-status: bool,
        cumulative-catch-weight: uint,
        current-sustainability-rating: uint,
        profile-last-modified-block: uint
    }
)

;; Certification records tracking issued sustainability certifications
(define-map certification-records
    { certification-identifier: uint }
    {
        certified-fisher-principal: principal,
        certification-issue-block: uint,
        certification-expiration-block: uint,
        certification-category: (string-ascii 30),
        awarded-sustainability-score: uint,
        certifying-authority-principal: principal,
        certification-active-status: bool
    }
)

;; Fishing activity transaction log for monitoring and compliance tracking
(define-map fishing-activity-log
    { activity-log-identifier: uint }
    {
        logging-fisher-principal: principal,
        fishing-activity-block: uint,
        caught-species-name: (string-ascii 30),
        catch-weight-quantity: uint,
        fishing-location-latitude: int,
        fishing-location-longitude: int,
        fishing-equipment-type: (string-ascii 30),
        activity-sustainability-rating: uint
    }
)

;; Species-specific quota and seasonal regulation management
(define-map species-regulation-quotas
    { regulated-species-name: (string-ascii 30) }
    {
        allocated-annual-quota: uint,
        quota-utilized-to-date: uint,
        fishing-season-opening-block: uint,
        fishing-season-closing-block: uint,
        minimum-legal-size-cm: uint
    }
)

;; Approved fishing equipment with environmental impact ratings
(define-map approved-fishing-equipment
    { equipment-type-name: (string-ascii 30) }
    {
        equipment-sustainability-rating: uint,
        equipment-approval-status: bool,
        equipment-environmental-impact: uint
    }
)

;; System-wide counters for unique identifier generation
(define-data-var next-available-certification-id uint u1)
(define-data-var next-available-activity-log-id uint u1)
(define-data-var registered-fisher-count uint u0)
(define-data-var cumulative-rewards-issued uint u0)

;; Validates that string input is not empty and contains meaningful data
(define-private (validate-standard-string-input (text-input (string-ascii 50)))
    (> (len text-input) u0)
)

;; Validates that shorter string fields contain valid data
(define-private (validate-short-string-input (text-input (string-ascii 30)))
    (> (len text-input) u0)
)

;; Validates fishing license format and non-empty status
(define-private (validate-license-identifier (license-input (string-ascii 20)))
    (> (len license-input) u0)
)

;; Validates that principal address is not the null/zero address
(define-private (validate-principal-address (address-input principal))
    (not (is-eq address-input 'SP000000000000000000002Q6VF78))
)

;; Validates sustainability score falls within acceptable certification range
(define-private (validate-sustainability-score (score-value uint))
    (and (>= score-value minimum-certification-score) (<= score-value maximum-sustainability-score))
)

;; Validates annual quota falls within reasonable operational limits
(define-private (validate-quota-amount (quota-value uint))
    (and (> quota-value u0) (<= quota-value maximum-yearly-quota))
)

;; Validates catch quantity is positive and within single-transaction limits
(define-private (validate-catch-quantity (quantity-value uint))
    (and (> quantity-value u0) (<= quantity-value maximum-single-catch-quantity))
)

;; Validates environmental impact score does not exceed maximum threshold
(define-private (validate-impact-rating (score-value uint))
    (<= score-value maximum-environmental-impact-score)
)

;; Registers a new commercial fisher in the sustainable fisheries management system
(define-public (register-new-fisher (full-name (string-ascii 50)) 
                                    (vessel-name (string-ascii 50)) 
                                    (license-identifier (string-ascii 20)))
    (let ((fisher-address tx-sender))
        ;; Validate all input parameters meet format requirements
        (asserts! (validate-standard-string-input full-name) ERR-INVALID-INPUT-DATA)
        (asserts! (validate-standard-string-input vessel-name) ERR-INVALID-INPUT-DATA)
        (asserts! (validate-license-identifier license-identifier) ERR-INVALID-INPUT-DATA)
        (asserts! (is-none (map-get? fisher-registry { fisher-principal: fisher-address })) ERR-FISHER-PROFILE-ALREADY-EXISTS)
        
        ;; Create new fisher profile with initial values
        (map-set fisher-registry 
            { fisher-principal: fisher-address }
            {
                fisher-full-name: full-name,
                registered-vessel-name: vessel-name,
                fishing-license-id: license-identifier,
                profile-creation-block: block-height,
                profile-active-status: true,
                cumulative-catch-weight: u0,
                current-sustainability-rating: u0,
                profile-last-modified-block: block-height
            }
        )
        (var-set registered-fisher-count (+ (var-get registered-fisher-count) u1))
        (ok fisher-address)
    )
)

;; Issues a sustainability certification to a verified fisher meeting compliance standards
(define-public (issue-sustainability-certification (fisher-address principal) 
                                                   (certification-category (string-ascii 30)) 
                                                   (awarded-score uint))
    (let ((new-certification-id (var-get next-available-certification-id))
          (issuance-block block-height)
          (expiration-block (+ block-height certification-duration-days)))
        ;; Verify issuer authorization and validate all parameters
        (asserts! (is-eq tx-sender contract-authority) ERR-UNAUTHORIZED-ACCESS)
        (asserts! (validate-principal-address fisher-address) ERR-INVALID-INPUT-DATA)
        (asserts! (validate-short-string-input certification-category) ERR-INVALID-INPUT-DATA)
        (asserts! (validate-sustainability-score awarded-score) ERR-SUSTAINABILITY-SCORE-TOO-LOW)
        (asserts! (is-some (map-get? fisher-registry { fisher-principal: fisher-address })) ERR-FISHER-PROFILE-NOT-FOUND)
        
        ;; Record the new certification with all relevant details
        (map-set certification-records
            { certification-identifier: new-certification-id }
            {
                certified-fisher-principal: fisher-address,
                certification-issue-block: issuance-block,
                certification-expiration-block: expiration-block,
                certification-category: certification-category,
                awarded-sustainability-score: awarded-score,
                certifying-authority-principal: tx-sender,
                certification-active-status: true
            }
        )
        (var-set next-available-certification-id (+ new-certification-id u1))
        (ok new-certification-id)
    )
)

;; Records a fishing activity with location, species, and equipment data for monitoring
(define-public (record-fishing-activity (species-name (string-ascii 30))
                                        (catch-quantity uint)
                                        (latitude-coordinate int)
                                        (longitude-coordinate int)
                                        (equipment-type (string-ascii 30)))
    (let ((new-log-id (var-get next-available-activity-log-id))
          (fisher-profile (unwrap! (map-get? fisher-registry { fisher-principal: tx-sender }) ERR-FISHER-PROFILE-NOT-FOUND))
          (species-quota-data (map-get? species-regulation-quotas { regulated-species-name: species-name }))
          (equipment-approval-data (map-get? approved-fishing-equipment { equipment-type-name: equipment-type })))
        
        ;; Validate all input parameters
        (asserts! (validate-short-string-input species-name) ERR-INVALID-INPUT-DATA)
        (asserts! (validate-catch-quantity catch-quantity) ERR-INVALID-CATCH-QUANTITY)
        (asserts! (validate-short-string-input equipment-type) ERR-INVALID-INPUT-DATA)
        
        ;; Verify geographic coordinates are within valid ranges
        (asserts! (and (<= latitude-coordinate maximum-latitude-degrees) (>= latitude-coordinate minimum-latitude-degrees)) ERR-INVALID-GEOGRAPHIC-COORDINATES)
        (asserts! (and (<= longitude-coordinate maximum-longitude-degrees) (>= longitude-coordinate minimum-longitude-degrees)) ERR-INVALID-GEOGRAPHIC-COORDINATES)
        
        ;; Verify catch does not exceed species quota if quota exists
        (match species-quota-data
            quota-record (asserts! (<= (+ (get quota-utilized-to-date quota-record) catch-quantity) 
                                      (get allocated-annual-quota quota-record)) ERR-ANNUAL-QUOTA-EXCEEDED)
            true
        )
        
        ;; Verify fishing equipment is approved for sustainable practices
        (match equipment-approval-data
            equipment-record (asserts! (get equipment-approval-status equipment-record) ERR-FISHING-GEAR-NOT-APPROVED)
            false
        )
        
        ;; Calculate sustainability score based on equipment environmental impact
        (let ((activity-sustainability-score (match equipment-approval-data
                                               equipment-record (get equipment-sustainability-rating equipment-record)
                                               u50)))
            
            ;; Create new activity log entry with all fishing details
            (map-set fishing-activity-log
                { activity-log-identifier: new-log-id }
                {
                    logging-fisher-principal: tx-sender,
                    fishing-activity-block: block-height,
                    caught-species-name: species-name,
                    catch-weight-quantity: catch-quantity,
                    fishing-location-latitude: latitude-coordinate,
                    fishing-location-longitude: longitude-coordinate,
                    fishing-equipment-type: equipment-type,
                    activity-sustainability-rating: activity-sustainability-score
                }
            )
            
            ;; Update fisher profile with new catch totals and recalculated sustainability rating
            (map-set fisher-registry
                { fisher-principal: tx-sender }
                (merge fisher-profile {
                    cumulative-catch-weight: (+ (get cumulative-catch-weight fisher-profile) catch-quantity),
                    current-sustainability-rating: (/ (+ (* (get current-sustainability-rating fisher-profile) (get cumulative-catch-weight fisher-profile))
                                                        (* activity-sustainability-score catch-quantity))
                                                     (+ (get cumulative-catch-weight fisher-profile) catch-quantity)),
                    profile-last-modified-block: block-height
                })
            )
            
            ;; Update species quota utilization if quota tracking exists
            (match species-quota-data
                quota-record (map-set species-regulation-quotas
                               { regulated-species-name: species-name }
                               (merge quota-record {
                                   quota-utilized-to-date: (+ (get quota-utilized-to-date quota-record) catch-quantity)
                               }))
                true
            )
            
            (var-set next-available-activity-log-id (+ new-log-id u1))
            (ok new-log-id)
        )
    )
)

;; Computes sustainability rewards based on fisher performance and compliance metrics
(define-public (compute-sustainability-reward (fisher-address principal))
    (let ((fisher-profile (unwrap! (map-get? fisher-registry { fisher-principal: fisher-address }) ERR-FISHER-PROFILE-NOT-FOUND))
          (sustainability-rating (get current-sustainability-rating fisher-profile))
          (total-catch (get cumulative-catch-weight fisher-profile)))
        ;; Validate fisher address and minimum sustainability requirements
        (asserts! (validate-principal-address fisher-address) ERR-INVALID-INPUT-DATA)
        (asserts! (>= sustainability-rating minimum-certification-score) ERR-SUSTAINABILITY-SCORE-TOO-LOW)
        
        ;; Calculate reward amount based on catch volume and sustainability performance
        (let ((calculated-reward-amount (* (* total-catch sustainability-rating) sustainability-reward-multiplier)))
            (asserts! (> calculated-reward-amount u0) ERR-REWARD-COMPUTATION-FAILED)
            (var-set cumulative-rewards-issued (+ (var-get cumulative-rewards-issued) calculated-reward-amount))
            (ok calculated-reward-amount)
        )
    )
)

;; Establishes species-specific quota limits and seasonal fishing restrictions
(define-public (establish-species-quota (species-name (string-ascii 30))
                                        (yearly-quota uint)
                                        (season-opening-block uint)
                                        (season-closing-block uint)
                                        (minimum-size-cm uint))
    (begin
        ;; Verify regulatory authority and validate all quota parameters
        (asserts! (is-eq tx-sender contract-authority) ERR-UNAUTHORIZED-ACCESS)
        (asserts! (validate-short-string-input species-name) ERR-INVALID-INPUT-DATA)
        (asserts! (validate-quota-amount yearly-quota) ERR-INVALID-INPUT-DATA)
        (asserts! (> season-closing-block season-opening-block) ERR-INVALID-INPUT-DATA)
        (asserts! (> minimum-size-cm u0) ERR-INVALID-INPUT-DATA)
        
        ;; Store species regulation data with quota and seasonal constraints
        (map-set species-regulation-quotas
            { regulated-species-name: species-name }
            {
                allocated-annual-quota: yearly-quota,
                quota-utilized-to-date: u0,
                fishing-season-opening-block: season-opening-block,
                fishing-season-closing-block: season-closing-block,
                minimum-legal-size-cm: minimum-size-cm
            }
        )
        (ok true)
    )
)

;; Registers approved fishing equipment with sustainability and environmental impact ratings
(define-public (register-approved-equipment (equipment-type (string-ascii 30))
                                           (sustainability-rating uint)
                                           (environmental-impact uint))
    (begin
        ;; Verify regulatory authority and validate equipment parameters
        (asserts! (is-eq tx-sender contract-authority) ERR-UNAUTHORIZED-ACCESS)
        (asserts! (validate-short-string-input equipment-type) ERR-INVALID-INPUT-DATA)
        (asserts! (validate-sustainability-score sustainability-rating) ERR-INVALID-INPUT-DATA)
        (asserts! (validate-impact-rating environmental-impact) ERR-INVALID-INPUT-DATA)
        
        ;; Store approved equipment data with sustainability metrics
        (map-set approved-fishing-equipment
            { equipment-type-name: equipment-type }
            {
                equipment-sustainability-rating: sustainability-rating,
                equipment-approval-status: true,
                equipment-environmental-impact: environmental-impact
            }
        )
        (ok true)
    )
)

;; Revokes a previously issued certification due to non-compliance or violations
(define-public (revoke-fisher-certification (certification-id uint))
    (let ((certification-data (unwrap! (map-get? certification-records { certification-identifier: certification-id }) ERR-CERTIFICATION-RECORD-NOT-FOUND)))
        ;; Verify regulatory authority and valid certification ID
        (asserts! (is-eq tx-sender contract-authority) ERR-UNAUTHORIZED-ACCESS)
        (asserts! (> certification-id u0) ERR-INVALID-INPUT-DATA)
        
        ;; Deactivate the certification while preserving historical record
        (map-set certification-records
            { certification-identifier: certification-id }
            (merge certification-data { certification-active-status: false })
        )
        (ok true)
    )
)

;; Checks if a fisher currently holds any valid, unexpired certifications
(define-read-only (verify-fisher-certification-status (fisher-address principal))
    (let ((max-certification-id (var-get next-available-certification-id)))
        (or 
            (check-certification-validity fisher-address u1 max-certification-id)
            (check-certification-validity fisher-address u2 max-certification-id)
            (check-certification-validity fisher-address u3 max-certification-id)
            (check-certification-validity fisher-address u4 max-certification-id)
            (check-certification-validity fisher-address u5 max-certification-id)
            (check-certification-validity fisher-address u6 max-certification-id)
            (check-certification-validity fisher-address u7 max-certification-id)
            (check-certification-validity fisher-address u8 max-certification-id)
            (check-certification-validity fisher-address u9 max-certification-id)
            (check-certification-validity fisher-address u10 max-certification-id)
        )
    )
)

;; Helper function verifying if specific certification ID is valid and unexpired for fisher
(define-private (check-certification-validity (fisher-address principal) (certification-id uint) (maximum-id uint))
    (if (>= certification-id maximum-id)
        false
        (match (map-get? certification-records { certification-identifier: certification-id })
            certification-data (and (is-eq (get certified-fisher-principal certification-data) fisher-address)
                                   (get certification-active-status certification-data)
                                   (> (get certification-expiration-block certification-data) block-height))
            false
        )
    )
)

;; Validates a specific certification's active status and expiration for a fisher
(define-read-only (validate-specific-certification (fisher-address principal) (certification-id uint))
    (match (map-get? certification-records { certification-identifier: certification-id })
        certification-data (and (is-eq (get certified-fisher-principal certification-data) fisher-address)
                               (get certification-active-status certification-data)
                               (> (get certification-expiration-block certification-data) block-height))
        false
    )
)

;; Retrieves complete profile information for a registered fisher
(define-read-only (get-fisher-profile-data (fisher-address principal))
    (map-get? fisher-registry { fisher-principal: fisher-address })
)

;; Retrieves detailed information about a specific certification record
(define-read-only (get-certification-details (certification-id uint))
    (map-get? certification-records { certification-identifier: certification-id })
)

;; Retrieves fishing activity log entry by its unique identifier
(define-read-only (get-activity-log-entry (log-id uint))
    (map-get? fishing-activity-log { activity-log-identifier: log-id })
)

;; Retrieves quota and regulatory information for a specific species
(define-read-only (get-species-quota-information (species-name (string-ascii 30)))
    (map-get? species-regulation-quotas { regulated-species-name: species-name })
)

;; Retrieves approval status and ratings for specific fishing equipment
(define-read-only (get-equipment-approval-data (equipment-type (string-ascii 30)))
    (map-get? approved-fishing-equipment { equipment-type-name: equipment-type })
)

;; Retrieves comprehensive statistics about the fisheries management system
(define-read-only (get-system-statistics)
    {
        total-registered-fishers: (var-get registered-fisher-count),
        next-certification-id: (var-get next-available-certification-id),
        next-activity-log-id: (var-get next-available-activity-log-id),
        total-rewards-distributed: (var-get cumulative-rewards-issued),
        regulatory-authority: contract-authority
    }
)
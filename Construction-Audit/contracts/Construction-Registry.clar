;; Construction Compliance Management System Smart Contract
;; A decentralized platform for managing construction project compliance, inspector certification, 
;; inspection processes, violation tracking, and regulatory oversight with automated compliance scoring

;; Contract owner and access control
(define-constant contract-administrator tx-sender)

;; Error constants for access control and validation
(define-constant ERR-UNAUTHORIZED-ACCESS (err u100))
(define-constant ERR-CONSTRUCTION-PROJECT-NOT-FOUND (err u101))
(define-constant ERR-CERTIFIED-INSPECTOR-NOT-FOUND (err u102))
(define-constant ERR-INVALID-PROJECT-STATUS (err u103))
(define-constant ERR-RESOURCE-ALREADY-EXISTS (err u104))
(define-constant ERR-INVALID-INPUT-PARAMETERS (err u105))
(define-constant ERR-INSUFFICIENT-INSPECTOR-STAKE (err u106))
(define-constant ERR-PROJECT-NOT-ACTIVE-STATUS (err u107))
(define-constant ERR-COMPLIANCE-VIOLATION-NOT-FOUND (err u108))

;; System counters for unique identifiers
(define-data-var total-registered-projects uint u0)
(define-data-var total-completed-inspections uint u0)
(define-data-var total-reported-violations uint u0)
(define-data-var minimum-required-inspector-stake uint u1000000)

;; Construction project lifecycle status constants
(define-constant project-status-awaiting-approval u0)
(define-constant project-status-construction-active u1)
(define-constant project-status-construction-completed u2)
(define-constant project-status-temporarily-suspended u3)
(define-constant project-status-permanently-cancelled u4)

;; Regulatory compliance status constants
(define-constant compliance-status-under-initial-review u0)
(define-constant compliance-status-fully-approved u1)
(define-constant compliance-status-rejected-noncompliant u2)
(define-constant compliance-status-pending-corrections u3)

;; Inspection result classification constants
(define-constant inspection-result-pending u0)
(define-constant inspection-result-passed u1)
(define-constant inspection-result-failed u2)
(define-constant inspection-result-conditional-pass u3)

;; Violation severity classification constants
(define-constant violation-severity-minor u1)
(define-constant violation-severity-moderate u2)
(define-constant violation-severity-major u3)
(define-constant violation-severity-critical u4)

;; Violation resolution status constants
(define-constant violation-status-currently-open u0)
(define-constant violation-status-successfully-resolved u1)
(define-constant violation-status-under-dispute u2)

;; Core data structure for construction project information
(define-map registered-construction-projects
  { construction-project-identifier: uint }
  {
    project-owner-principal: principal,
    project-display-name: (string-ascii 100),
    detailed-project-description: (string-ascii 500),
    construction-site-location: (string-ascii 200),
    current-project-status: uint,
    regulatory-compliance-status: uint,
    project-registration-timestamp: uint,
    last-status-update-timestamp: uint,
    estimated-completion-timestamp: uint,
    total-inspections-conducted: uint,
    successful-inspections-count: uint
  }
)

;; Certified inspector registry and qualifications
(define-map certified-construction-inspectors
  { inspector-wallet-address: principal }
  {
    inspector-full-name: (string-ascii 50),
    professional-license-identifier: (string-ascii 50),
    inspection-specialization-area: (string-ascii 100),
    inspector-active-status: bool,
    required-stake-amount: uint,
    lifetime-inspections-completed: uint,
    professional-reputation-score: uint,
    initial-registration-timestamp: uint
  }
)

;; Financial stake tracking for inspector accountability
(define-map inspector-financial-stakes
  { inspector-wallet-address: principal }
  { staked-amount-in-microstx: uint }
)

;; Detailed inspection records and results
(define-map construction-inspection-records
  { inspection-unique-identifier: uint }
  {
    associated-project-identifier: uint,
    conducting-inspector-address: principal,
    inspection-category-type: (string-ascii 50),
    inspection-outcome-result: uint,
    detailed-inspection-notes: (string-ascii 500),
    inspection-completion-timestamp: uint,
    cryptographic-verification-hash: (buff 32)
  }
)

;; Compliance violation tracking and management
(define-map construction-compliance-violations
  { violation-unique-identifier: uint }
  {
    violated-project-identifier: uint,
    reporting-inspector-address: principal,
    violation-category-classification: (string-ascii 100),
    violation-severity-level: uint,
    comprehensive-violation-description: (string-ascii 500),
    current-violation-status: uint,
    violation-report-timestamp: uint,
    violation-resolution-timestamp: (optional uint)
  }
)

;; Project management authorization system
(define-map project-management-authorizations
  { construction-project-identifier: uint, authorized-manager-address: principal }
  { management-permission-granted: bool }
)

;; Retrieve complete construction project details
(define-read-only (get-construction-project-details (construction-project-identifier uint))
  (map-get? registered-construction-projects { construction-project-identifier: construction-project-identifier })
)

;; Retrieve certified inspector profile information
(define-read-only (get-certified-inspector-profile (inspector-wallet-address principal))
  (map-get? certified-construction-inspectors { inspector-wallet-address: inspector-wallet-address })
)

;; Retrieve specific inspection record details
(define-read-only (get-inspection-record-details (inspection-unique-identifier uint))
  (map-get? construction-inspection-records { inspection-unique-identifier: inspection-unique-identifier })
)

;; Retrieve compliance violation information
(define-read-only (get-compliance-violation-details (violation-unique-identifier uint))
  (map-get? construction-compliance-violations { violation-unique-identifier: violation-unique-identifier })
)

;; Get current total registered projects count
(define-read-only (get-total-registered-projects-count)
  (var-get total-registered-projects)
)

;; Get current total completed inspections count
(define-read-only (get-total-completed-inspections-count)
  (var-get total-completed-inspections)
)

;; Get current total reported violations count
(define-read-only (get-total-reported-violations-count)
  (var-get total-reported-violations)
)

;; Verify project management permissions for user
(define-read-only (verify-project-management-authority (construction-project-identifier uint) (requesting-user-address principal))
  (let ((project-details (unwrap! (get-construction-project-details construction-project-identifier) false)))
    (or 
      (is-eq (get project-owner-principal project-details) requesting-user-address)
      (default-to false (get management-permission-granted (map-get? project-management-authorizations { construction-project-identifier: construction-project-identifier, authorized-manager-address: requesting-user-address })))
    )
  )
)

;; Validate inspector certification and active status
(define-read-only (validate-inspector-certification-status (inspector-wallet-address principal))
  (match (get-certified-inspector-profile inspector-wallet-address)
    inspector-profile-data (and 
      (get inspector-active-status inspector-profile-data)
      (>= (get staked-amount-in-microstx (default-to { staked-amount-in-microstx: u0 } (map-get? inspector-financial-stakes { inspector-wallet-address: inspector-wallet-address }))) (var-get minimum-required-inspector-stake))
    )
    false
  )
)

;; Calculate project compliance performance score
(define-read-only (calculate-project-compliance-performance-score (construction-project-identifier uint))
  (match (get-construction-project-details construction-project-identifier)
    project-performance-data 
      (let ((total-inspections-conducted (get total-inspections-conducted project-performance-data))
            (successful-inspections-count (get successful-inspections-count project-performance-data)))
        (if (is-eq total-inspections-conducted u0)
          u0
          (/ (* successful-inspections-count u100) total-inspections-conducted)
        )
      )
    u0
  )
)

;; Validate string input parameters for proper length and content
(define-private (validate-string-input-parameters (input-text (string-ascii 500)))
  (and (> (len input-text) u0) (<= (len input-text) u500))
)

;; Confirm construction project exists in registry
(define-private (confirm-project-exists-in-registry (construction-project-identifier uint))
  (is-some (get-construction-project-details construction-project-identifier))
)

;; Confirm certified inspector exists in registry
(define-private (confirm-inspector-exists-in-registry (inspector-wallet-address principal))
  (is-some (get-certified-inspector-profile inspector-wallet-address))
)

;; Confirm compliance violation exists in records
(define-private (confirm-violation-exists-in-records (violation-unique-identifier uint))
  (is-some (get-compliance-violation-details violation-unique-identifier))
)

;; Register new construction project with comprehensive details
(define-public (register-new-construction-project (project-display-name (string-ascii 100)) (detailed-project-description (string-ascii 500)) (construction-site-location (string-ascii 200)) (estimated-completion-timestamp uint))
  (let ((new-project-identifier (+ (var-get total-registered-projects) u1))
        (validated-project-name (if (and (> (len project-display-name) u0) (<= (len project-display-name) u100)) project-display-name ""))
        (validated-project-description (if (and (>= (len detailed-project-description) u0) (<= (len detailed-project-description) u500)) detailed-project-description ""))
        (validated-site-location (if (and (> (len construction-site-location) u0) (<= (len construction-site-location) u200)) construction-site-location "")))
    (begin
      (asserts! (> (len validated-project-name) u0) ERR-INVALID-INPUT-PARAMETERS)
      (asserts! (> (len validated-site-location) u0) ERR-INVALID-INPUT-PARAMETERS)
      (asserts! (> estimated-completion-timestamp stacks-block-height) ERR-INVALID-INPUT-PARAMETERS)
      
      (map-set registered-construction-projects
        { construction-project-identifier: new-project-identifier }
        {
          project-owner-principal: tx-sender,
          project-display-name: validated-project-name,
          detailed-project-description: validated-project-description,
          construction-site-location: validated-site-location,
          current-project-status: project-status-awaiting-approval,
          regulatory-compliance-status: compliance-status-under-initial-review,
          project-registration-timestamp: stacks-block-height,
          last-status-update-timestamp: stacks-block-height,
          estimated-completion-timestamp: estimated-completion-timestamp,
          total-inspections-conducted: u0,
          successful-inspections-count: u0
        }
      )
      
      (var-set total-registered-projects new-project-identifier)
      (ok new-project-identifier)
    )
  )
)

;; Register as certified construction inspector with professional credentials
(define-public (register-as-certified-inspector (inspector-full-name (string-ascii 50)) (professional-license-identifier (string-ascii 50)) (inspection-specialization-area (string-ascii 100)))
  (let ((required-stake-amount (var-get minimum-required-inspector-stake))
        (validated-inspector-name (if (and (> (len inspector-full-name) u0) (<= (len inspector-full-name) u50)) inspector-full-name ""))
        (validated-license-number (if (and (> (len professional-license-identifier) u0) (<= (len professional-license-identifier) u50)) professional-license-identifier ""))
        (validated-specialization (if (and (>= (len inspection-specialization-area) u0) (<= (len inspection-specialization-area) u100)) inspection-specialization-area "")))
    (begin
      (asserts! (> (len validated-inspector-name) u0) ERR-INVALID-INPUT-PARAMETERS)
      (asserts! (> (len validated-license-number) u0) ERR-INVALID-INPUT-PARAMETERS)
      (asserts! (is-none (get-certified-inspector-profile tx-sender)) ERR-RESOURCE-ALREADY-EXISTS)
      
      (try! (stx-transfer? required-stake-amount tx-sender (as-contract tx-sender)))
      
      (map-set certified-construction-inspectors
        { inspector-wallet-address: tx-sender }
        {
          inspector-full-name: validated-inspector-name,
          professional-license-identifier: validated-license-number,
          inspection-specialization-area: validated-specialization,
          inspector-active-status: true,
          required-stake-amount: required-stake-amount,
          lifetime-inspections-completed: u0,
          professional-reputation-score: u100,
          initial-registration-timestamp: stacks-block-height
        }
      )
      
      (map-set inspector-financial-stakes
        { inspector-wallet-address: tx-sender }
        { staked-amount-in-microstx: required-stake-amount }
      )
      
      (ok true)
    )
  )
)

;; Update construction project status with proper authorization
(define-public (update-construction-project-status (construction-project-identifier uint) (new-project-status uint))
  (let ((current-project-details (unwrap! (get-construction-project-details construction-project-identifier) ERR-CONSTRUCTION-PROJECT-NOT-FOUND)))
    (begin
      (asserts! (confirm-project-exists-in-registry construction-project-identifier) ERR-CONSTRUCTION-PROJECT-NOT-FOUND)
      (asserts! (verify-project-management-authority construction-project-identifier tx-sender) ERR-UNAUTHORIZED-ACCESS)
      (asserts! (<= new-project-status project-status-permanently-cancelled) ERR-INVALID-PROJECT-STATUS)
      
      (map-set registered-construction-projects
        { construction-project-identifier: construction-project-identifier }
        (merge current-project-details { 
          current-project-status: new-project-status, 
          last-status-update-timestamp: stacks-block-height 
        })
      )
      
      (ok true)
    )
  )
)

;; Conduct comprehensive construction inspection with detailed documentation
(define-public (conduct-comprehensive-construction-inspection 
                 (construction-project-identifier uint) 
                 (inspection-category-type (string-ascii 50)) 
                 (inspection-outcome-result uint) 
                 (detailed-inspection-notes (string-ascii 500))
                 (cryptographic-verification-hash (buff 32)))
  (let ((target-project-details (unwrap! (get-construction-project-details construction-project-identifier) ERR-CONSTRUCTION-PROJECT-NOT-FOUND))
        (new-inspection-identifier (+ (var-get total-completed-inspections) u1))
        (validated-inspection-type (if (and (> (len inspection-category-type) u0) (<= (len inspection-category-type) u50)) inspection-category-type ""))
        (validated-inspection-notes (if (and (>= (len detailed-inspection-notes) u0) (<= (len detailed-inspection-notes) u500)) detailed-inspection-notes ""))
        (validated-verification-hash (if (is-eq (len cryptographic-verification-hash) u32) cryptographic-verification-hash 0x00000000000000000000000000000000)))
    (begin
      (asserts! (confirm-project-exists-in-registry construction-project-identifier) ERR-CONSTRUCTION-PROJECT-NOT-FOUND)
      (asserts! (validate-inspector-certification-status tx-sender) ERR-UNAUTHORIZED-ACCESS)
      (asserts! (is-eq (get current-project-status target-project-details) project-status-construction-active) ERR-PROJECT-NOT-ACTIVE-STATUS)
      (asserts! (<= inspection-outcome-result inspection-result-conditional-pass) ERR-INVALID-INPUT-PARAMETERS)
      (asserts! (> (len validated-inspection-type) u0) ERR-INVALID-INPUT-PARAMETERS)
      
      (map-set construction-inspection-records
        { inspection-unique-identifier: new-inspection-identifier }
        {
          associated-project-identifier: construction-project-identifier,
          conducting-inspector-address: tx-sender,
          inspection-category-type: validated-inspection-type,
          inspection-outcome-result: inspection-outcome-result,
          detailed-inspection-notes: validated-inspection-notes,
          inspection-completion-timestamp: stacks-block-height,
          cryptographic-verification-hash: validated-verification-hash
        }
      )
      
      (let ((updated-total-inspections (+ (get total-inspections-conducted target-project-details) u1))
            (updated-successful-inspections (if (or (is-eq inspection-outcome-result inspection-result-passed) (is-eq inspection-outcome-result inspection-result-conditional-pass))
                              (+ (get successful-inspections-count target-project-details) u1)
                              (get successful-inspections-count target-project-details))))
        (map-set registered-construction-projects
          { construction-project-identifier: construction-project-identifier }
          (merge target-project-details {
            total-inspections-conducted: updated-total-inspections,
            successful-inspections-count: updated-successful-inspections,
            last-status-update-timestamp: stacks-block-height
          })
        )
      )
      
      (match (get-certified-inspector-profile tx-sender)
        current-inspector-profile
          (map-set certified-construction-inspectors
            { inspector-wallet-address: tx-sender }
            (merge current-inspector-profile {
              lifetime-inspections-completed: (+ (get lifetime-inspections-completed current-inspector-profile) u1)
            })
          )
        false
      )
      
      (var-set total-completed-inspections new-inspection-identifier)
      (ok new-inspection-identifier)
    )
  )
)

;; Report construction compliance violation with comprehensive details
(define-public (report-construction-compliance-violation 
                 (construction-project-identifier uint) 
                 (violation-category-classification (string-ascii 100)) 
                 (violation-severity-level uint) 
                 (comprehensive-violation-description (string-ascii 500)))
  (let ((target-project-details (unwrap! (get-construction-project-details construction-project-identifier) ERR-CONSTRUCTION-PROJECT-NOT-FOUND))
        (new-violation-identifier (+ (var-get total-reported-violations) u1))
        (validated-violation-type (if (and (> (len violation-category-classification) u0) (<= (len violation-category-classification) u100)) violation-category-classification ""))
        (validated-violation-description (if (and (> (len comprehensive-violation-description) u0) (<= (len comprehensive-violation-description) u500)) comprehensive-violation-description "")))
    (begin
      (asserts! (confirm-project-exists-in-registry construction-project-identifier) ERR-CONSTRUCTION-PROJECT-NOT-FOUND)
      (asserts! (validate-inspector-certification-status tx-sender) ERR-UNAUTHORIZED-ACCESS)
      (asserts! (and (>= violation-severity-level violation-severity-minor) (<= violation-severity-level violation-severity-critical)) ERR-INVALID-INPUT-PARAMETERS)
      (asserts! (> (len validated-violation-type) u0) ERR-INVALID-INPUT-PARAMETERS)
      (asserts! (> (len validated-violation-description) u0) ERR-INVALID-INPUT-PARAMETERS)
      
      (map-set construction-compliance-violations
        { violation-unique-identifier: new-violation-identifier }
        {
          violated-project-identifier: construction-project-identifier,
          reporting-inspector-address: tx-sender,
          violation-category-classification: validated-violation-type,
          violation-severity-level: violation-severity-level,
          comprehensive-violation-description: validated-violation-description,
          current-violation-status: violation-status-currently-open,
          violation-report-timestamp: stacks-block-height,
          violation-resolution-timestamp: none
        }
      )
      
      (if (>= violation-severity-level violation-severity-major)
        (map-set registered-construction-projects
          { construction-project-identifier: construction-project-identifier }
          (merge target-project-details { 
            regulatory-compliance-status: compliance-status-rejected-noncompliant,
            current-project-status: project-status-temporarily-suspended,
            last-status-update-timestamp: stacks-block-height
          })
        )
        (map-set registered-construction-projects
          { construction-project-identifier: construction-project-identifier }
          (merge target-project-details { 
            regulatory-compliance-status: compliance-status-pending-corrections,
            last-status-update-timestamp: stacks-block-height
          })
        )
      )
      
      (var-set total-reported-violations new-violation-identifier)
      (ok new-violation-identifier)
    )
  )
)

;; Resolve compliance violation with proper project authority
(define-public (resolve-compliance-violation (violation-unique-identifier uint))
  (let ((target-violation-details (unwrap! (get-compliance-violation-details violation-unique-identifier) ERR-COMPLIANCE-VIOLATION-NOT-FOUND)))
    (begin
      (asserts! (confirm-violation-exists-in-records violation-unique-identifier) ERR-COMPLIANCE-VIOLATION-NOT-FOUND)
      (asserts! (verify-project-management-authority (get violated-project-identifier target-violation-details) tx-sender) ERR-UNAUTHORIZED-ACCESS)
      (asserts! (is-eq (get current-violation-status target-violation-details) violation-status-currently-open) ERR-INVALID-PROJECT-STATUS)
      
      (map-set construction-compliance-violations
        { violation-unique-identifier: violation-unique-identifier }
        (merge target-violation-details {
          current-violation-status: violation-status-successfully-resolved,
          violation-resolution-timestamp: (some stacks-block-height)
        })
      )
      
      (ok true)
    )
  )
)

;; Grant project management authorization to additional users
(define-public (grant-project-management-authorization (construction-project-identifier uint) (authorized-manager-address principal))
  (let ((target-project-details (unwrap! (get-construction-project-details construction-project-identifier) ERR-CONSTRUCTION-PROJECT-NOT-FOUND))
        (validated-authorized-user (if (not (is-eq authorized-manager-address tx-sender)) authorized-manager-address tx-sender)))
    (begin
      (asserts! (confirm-project-exists-in-registry construction-project-identifier) ERR-CONSTRUCTION-PROJECT-NOT-FOUND)
      (asserts! (is-eq (get project-owner-principal target-project-details) tx-sender) ERR-UNAUTHORIZED-ACCESS)
      (asserts! (not (is-eq validated-authorized-user tx-sender)) ERR-INVALID-INPUT-PARAMETERS)
      
      (map-set project-management-authorizations
        { construction-project-identifier: construction-project-identifier, authorized-manager-address: validated-authorized-user }
        { management-permission-granted: true }
      )
      
      (ok true)
    )
  )
)

;; Revoke project management authorization from users
(define-public (revoke-project-management-authorization (construction-project-identifier uint) (authorized-manager-address principal))
  (let ((target-project-details (unwrap! (get-construction-project-details construction-project-identifier) ERR-CONSTRUCTION-PROJECT-NOT-FOUND))
        (authorization-key { construction-project-identifier: construction-project-identifier, authorized-manager-address: authorized-manager-address }))
    (begin
      (asserts! (confirm-project-exists-in-registry construction-project-identifier) ERR-CONSTRUCTION-PROJECT-NOT-FOUND)
      (asserts! (is-eq (get project-owner-principal target-project-details) tx-sender) ERR-UNAUTHORIZED-ACCESS)
      (asserts! (is-some (map-get? project-management-authorizations authorization-key)) ERR-UNAUTHORIZED-ACCESS)
      
      (map-delete project-management-authorizations authorization-key)
      
      (ok true)
    )
  )
)

;; Deactivate certified inspector and return stake
(define-public (deactivate-certified-inspector (inspector-wallet-address principal))
  (let ((target-inspector-profile (unwrap! (get-certified-inspector-profile inspector-wallet-address) ERR-CERTIFIED-INSPECTOR-NOT-FOUND))
        (validated-inspector-address inspector-wallet-address))
    (begin
      (asserts! (is-eq tx-sender contract-administrator) ERR-UNAUTHORIZED-ACCESS)
      (asserts! (confirm-inspector-exists-in-registry validated-inspector-address) ERR-CERTIFIED-INSPECTOR-NOT-FOUND)
      
      (map-set certified-construction-inspectors
        { inspector-wallet-address: validated-inspector-address }
        (merge target-inspector-profile { inspector-active-status: false })
      )
      
      (let ((current-stake-information (unwrap! (map-get? inspector-financial-stakes { inspector-wallet-address: validated-inspector-address }) ERR-CERTIFIED-INSPECTOR-NOT-FOUND)))
        (try! (as-contract (stx-transfer? (get staked-amount-in-microstx current-stake-information) tx-sender validated-inspector-address)))
        (map-delete inspector-financial-stakes { inspector-wallet-address: validated-inspector-address })
      )
      
      (ok true)
    )
  )
)

;; Update minimum required inspector stake amount
(define-public (update-minimum-required-inspector-stake (new-minimum-stake-amount uint))
  (begin
    (asserts! (is-eq tx-sender contract-administrator) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (> new-minimum-stake-amount u0) ERR-INVALID-INPUT-PARAMETERS)
    
    (var-set minimum-required-inspector-stake new-minimum-stake-amount)
    (ok true)
  )
)
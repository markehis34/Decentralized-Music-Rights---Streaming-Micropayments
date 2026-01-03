;; DeCanto - Decentralized Music Rights & Streaming Micropayments
;; A comprehensive platform for music distribution, rights management, and micropayment streaming

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-already-exists (err u103))
(define-constant err-invalid-amount (err u104))
(define-constant err-insufficient-balance (err u105))
(define-constant err-invalid-split (err u106))
(define-constant err-invalid-price (err u107))
(define-constant err-track-inactive (err u108))
(define-constant err-invalid-percentage (err u109))
(define-constant err-payment-failed (err u110))
(define-constant err-max-collaborators (err u111))

;; Track Status Constants
(define-constant status-active u1)
(define-constant status-paused u2)
(define-constant status-archived u3)

;; License Types
(define-constant license-streaming u1)
(define-constant license-download u2)
(define-constant license-commercial u3)
(define-constant license-remix u4)

;; Data Variables
(define-data-var track-counter uint u0)
(define-data-var album-counter uint u0)
(define-data-var playlist-counter uint u0)
(define-data-var stream-counter uint u0)
(define-data-var timestamp-counter uint u0)
(define-data-var platform-fee-percentage uint u5) ;; 5% platform fee

;; Platform Revenue
(define-data-var total-platform-revenue uint u0)

;; Data Maps

;; Music Track Registry
(define-map tracks
    { track-id: uint }
    {
        artist: principal,
        title: (string-ascii 100),
        album-id: (optional uint),
        duration: uint,
        genre: (string-ascii 50),
        ipfs-hash: (string-ascii 100),
        cover-art-hash: (string-ascii 100),
        upload-timestamp: uint,
        status: uint,
        streaming-price: uint,
        download-price: uint,
        total-streams: uint,
        total-downloads: uint,
        total-revenue: uint,
        is-explicit: bool
    }
)

;; Revenue Split Configuration (for collaborations)
(define-map track-collaborators
    { track-id: uint, collaborator: principal }
    {
        role: (string-ascii 50),
        split-percentage: uint,
        is-active: bool
    }
)

;; Track Rights & Licenses
(define-map track-licenses
    { track-id: uint, license-type: uint }
    {
        is-available: bool,
        price: uint,
        terms: (string-ascii 500)
    }
)

;; Albums
(define-map albums
    { album-id: uint }
    {
        artist: principal,
        title: (string-ascii 100),
        release-timestamp: uint,
        cover-art-hash: (string-ascii 100),
        track-count: uint,
        total-duration: uint,
        price: uint,
        total-sales: uint
    }
)

;; Album Track Listing
(define-map album-tracks
    { album-id: uint, track-number: uint }
    { track-id: uint }
)

;; User Playlists
(define-map playlists
    { playlist-id: uint }
    {
        creator: principal,
        name: (string-ascii 100),
        description: (string-ascii 500),
        is-public: bool,
        track-count: uint,
        created-timestamp: uint,
        followers: uint
    }
)

;; Playlist Tracks
(define-map playlist-tracks
    { playlist-id: uint, position: uint }
    { track-id: uint }
)

;; Streaming Records
(define-map streams
    { stream-id: uint }
    {
        track-id: uint,
        listener: principal,
        timestamp: uint,
        duration-played: uint,
        payment-amount: uint,
        device-type: (string-ascii 20)
    }
)

;; User Listening History
(define-map user-history
    { user: principal, history-id: uint }
    {
        track-id: uint,
        timestamp: uint,
        completed: bool
    }
)

;; Download Records
(define-map downloads
    { track-id: uint, buyer: principal }
    {
        purchase-timestamp: uint,
        price-paid: uint,
        license-type: uint
    }
)

;; Artist Profiles
(define-map artist-profiles
    { artist: principal }
    {
        name: (string-ascii 100),
        bio: (string-ascii 500),
        profile-image: (string-ascii 100),
        verified: bool,
        total-tracks: uint,
        total-streams: uint,
        total-earnings: uint,
        follower-count: uint
    }
)

;; User Subscriptions
(define-map subscriptions
    { user: principal }
    {
        tier: uint,
        start-timestamp: uint,
        expiry-timestamp: uint,
        is-active: bool,
        auto-renew: bool
    }
)

;; User Balances (for micropayments)
(define-map user-balances
    { user: principal }
    { balance: uint }
)

;; Artist Earnings (withdrawable)
(define-map artist-earnings
    { artist: principal }
    { 
        total-earned: uint,
        withdrawn: uint,
        pending: uint
    }
)

;; NFT Music Tokens (for unique/limited editions)
(define-map music-nfts
    { nft-id: uint }
    {
        track-id: uint,
        owner: principal,
        edition-number: uint,
        total-editions: uint,
        mint-timestamp: uint,
        royalty-percentage: uint
    }
)

;; User Likes/Favorites
(define-map user-favorites
    { user: principal, track-id: uint }
    { 
        added-timestamp: uint,
        is-favorited: bool
    }
)

;; Follower System
(define-map user-follows
    { follower: principal, following: principal }
    {
        followed-timestamp: uint,
        is-following: bool
    }
)

;; Helper Functions

;; Get current timestamp using counter (alternative to block-height)
(define-private (get-current-timestamp)
    (let ((current (var-get timestamp-counter)))
        (var-set timestamp-counter (+ current u1))
        current
    )
)

;; Calculate platform fee
(define-private (calculate-platform-fee (amount uint))
    (/ (* amount (var-get platform-fee-percentage)) u100)
)

;; Calculate artist payment after platform fee
(define-private (calculate-artist-payment (amount uint))
    (- amount (calculate-platform-fee amount))
)

;; Read-Only Functions

;; Get track details
(define-read-only (get-track-details (track-id uint))
    (map-get? tracks { track-id: track-id })
)

;; Get album details
(define-read-only (get-album-details (album-id uint))
    (map-get? albums { album-id: album-id })
)

;; Get playlist details
(define-read-only (get-playlist-details (playlist-id uint))
    (map-get? playlists { playlist-id: playlist-id })
)

;; Get artist profile
(define-read-only (get-artist-profile (artist principal))
    (map-get? artist-profiles { artist: artist })
)

;; Get user balance
(define-read-only (get-user-balance (user principal))
    (default-to { balance: u0 } (map-get? user-balances { user: user }))
)

;; Get artist earnings
(define-read-only (get-artist-earnings (artist principal))
    (default-to 
        { total-earned: u0, withdrawn: u0, pending: u0 }
        (map-get? artist-earnings { artist: artist })
    )
)

;; Get track collaborator info
(define-read-only (get-collaborator-info (track-id uint) (collaborator principal))
    (map-get? track-collaborators { track-id: track-id, collaborator: collaborator })
)

;; Get subscription status
(define-read-only (get-subscription (user principal))
    (map-get? subscriptions { user: user })
)

;; Check if user owns download
(define-read-only (has-download-access (track-id uint) (user principal))
    (is-some (map-get? downloads { track-id: track-id, buyer: user }))
)

;; Get track license info
(define-read-only (get-track-license (track-id uint) (license-type uint))
    (map-get? track-licenses { track-id: track-id, license-type: license-type })
)

;; Check if user favorited track
(define-read-only (is-track-favorited (user principal) (track-id uint))
    (match (map-get? user-favorites { user: user, track-id: track-id })
        fav (get is-favorited fav)
        false
    )
)

;; Check if user follows artist
(define-read-only (is-following (follower principal) (artist principal))
    (match (map-get? user-follows { follower: follower, following: artist })
        follow (get is-following follow)
        false
    )
)

;; Get platform statistics
(define-read-only (get-platform-stats)
    {
        total-tracks: (var-get track-counter),
        total-albums: (var-get album-counter),
        total-streams: (var-get stream-counter),
        platform-revenue: (var-get total-platform-revenue),
        platform-fee: (var-get platform-fee-percentage)
    }
)

;; Public Functions

;; Upload new track
(define-public (upload-track
    (title (string-ascii 100))
    (album-id (optional uint))
    (duration uint)
    (genre (string-ascii 50))
    (ipfs-hash (string-ascii 100))
    (cover-art-hash (string-ascii 100))
    (streaming-price uint)
    (download-price uint)
    (is-explicit bool))
    (let
        (
            (new-track-id (+ (var-get track-counter) u1))
            (current-time (get-current-timestamp))
            (artist-profile (get-artist-profile tx-sender))
        )
        ;; Validate prices
        (asserts! (> streaming-price u0) err-invalid-price)
        (asserts! (> download-price u0) err-invalid-price)
        
        ;; Create track
        (map-set tracks
            { track-id: new-track-id }
            {
                artist: tx-sender,
                title: title,
                album-id: album-id,
                duration: duration,
                genre: genre,
                ipfs-hash: ipfs-hash,
                cover-art-hash: cover-art-hash,
                upload-timestamp: current-time,
                status: status-active,
                streaming-price: streaming-price,
                download-price: download-price,
                total-streams: u0,
                total-downloads: u0,
                total-revenue: u0,
                is-explicit: is-explicit
            }
        )
        
        ;; Initialize artist as 100% collaborator
        (map-set track-collaborators
            { track-id: new-track-id, collaborator: tx-sender }
            {
                role: "artist",
                split-percentage: u100,
                is-active: true
            }
        )
        
        ;; Update artist profile
        (match artist-profile
            profile (map-set artist-profiles
                { artist: tx-sender }
                (merge profile { total-tracks: (+ (get total-tracks profile) u1) })
            )
            ;; Create profile if doesn't exist
            (map-set artist-profiles
                { artist: tx-sender }
                {
                    name: "",
                    bio: "",
                    profile-image: "",
                    verified: false,
                    total-tracks: u1,
                    total-streams: u0,
                    total-earnings: u0,
                    follower-count: u0
                }
            )
        )
        
        ;; Update counter
        (var-set track-counter new-track-id)
        
        (ok new-track-id)
    )
)

;; Add collaborator to track
(define-public (add-collaborator
    (track-id uint)
    (collaborator principal)
    (role (string-ascii 50))
    (split-percentage uint))
    (let
        (
            (track-data (unwrap! (map-get? tracks { track-id: track-id }) err-not-found))
            (existing-collab (get-collaborator-info track-id tx-sender))
        )
        ;; Verify caller is the artist
        (asserts! (is-eq tx-sender (get artist track-data)) err-unauthorized)
        
        ;; Validate percentage
        (asserts! (<= split-percentage u100) err-invalid-percentage)
        
        ;; Add collaborator
        (map-set track-collaborators
            { track-id: track-id, collaborator: collaborator }
            {
                role: role,
                split-percentage: split-percentage,
                is-active: true
            }
        )
        
        (ok true)
    )
)

;; Stream track (micropayment)
(define-public (stream-track (track-id uint) (duration-played uint) (device-type (string-ascii 20)))
    (let
        (
            (track-data (unwrap! (map-get? tracks { track-id: track-id }) err-not-found))
            (new-stream-id (+ (var-get stream-counter) u1))
            (current-time (get-current-timestamp))
            (payment-amount (get streaming-price track-data))
            (user-bal (get balance (get-user-balance tx-sender)))
            (platform-fee (calculate-platform-fee payment-amount))
            (artist-payment (calculate-artist-payment payment-amount))
            (artist (get artist track-data))
        )
        ;; Check track is active
        (asserts! (is-eq (get status track-data) status-active) err-track-inactive)
        
        ;; Check user balance
        (asserts! (>= user-bal payment-amount) err-insufficient-balance)
        
        ;; Deduct from user balance
        (map-set user-balances
            { user: tx-sender }
            { balance: (- user-bal payment-amount) }
        )
        
        ;; Add to platform revenue
        (var-set total-platform-revenue (+ (var-get total-platform-revenue) platform-fee))
        
        ;; Distribute payment to artist(s)
        (try! (distribute-track-earnings track-id artist-payment))
        
        ;; Record stream
        (map-set streams
            { stream-id: new-stream-id }
            {
                track-id: track-id,
                listener: tx-sender,
                timestamp: current-time,
                duration-played: duration-played,
                payment-amount: payment-amount,
                device-type: device-type
            }
        )
        
        ;; Update track stats
        (map-set tracks
            { track-id: track-id }
            (merge track-data {
                total-streams: (+ (get total-streams track-data) u1),
                total-revenue: (+ (get total-revenue track-data) payment-amount)
            })
        )
        
        ;; Update artist profile stats
        (let ((artist-profile (unwrap! (map-get? artist-profiles { artist: artist }) err-not-found)))
            (map-set artist-profiles
                { artist: artist }
                (merge artist-profile {
                    total-streams: (+ (get total-streams artist-profile) u1)
                })
            )
        )
        
        ;; Add to user history
        (map-set user-history
            { user: tx-sender, history-id: new-stream-id }
            {
                track-id: track-id,
                timestamp: current-time,
                completed: (>= duration-played (get duration track-data))
            }
        )
        
        ;; Update counters
        (var-set stream-counter new-stream-id)
        
        (ok new-stream-id)
    )
)

;; Download track
(define-public (download-track (track-id uint) (license-type uint))
    (let
        (
            (track-data (unwrap! (map-get? tracks { track-id: track-id }) err-not-found))
            (current-time (get-current-timestamp))
            (payment-amount (get download-price track-data))
            (user-bal (get balance (get-user-balance tx-sender)))
            (platform-fee (calculate-platform-fee payment-amount))
            (artist-payment (calculate-artist-payment payment-amount))
            (artist (get artist track-data))
        )
        ;; Check track is active
        (asserts! (is-eq (get status track-data) status-active) err-track-inactive)
        
        ;; Check user balance
        (asserts! (>= user-bal payment-amount) err-insufficient-balance)
        
        ;; Check not already downloaded
        (asserts! (is-none (map-get? downloads { track-id: track-id, buyer: tx-sender })) 
                  err-already-exists)
        
        ;; Deduct from user balance
        (map-set user-balances
            { user: tx-sender }
            { balance: (- user-bal payment-amount) }
        )
        
        ;; Add to platform revenue
        (var-set total-platform-revenue (+ (var-get total-platform-revenue) platform-fee))
        
        ;; Distribute payment to artist(s)
        (try! (distribute-track-earnings track-id artist-payment))
        
        ;; Record download
        (map-set downloads
            { track-id: track-id, buyer: tx-sender }
            {
                purchase-timestamp: current-time,
                price-paid: payment-amount,
                license-type: license-type
            }
        )
        
        ;; Update track stats
        (map-set tracks
            { track-id: track-id }
            (merge track-data {
                total-downloads: (+ (get total-downloads track-data) u1),
                total-revenue: (+ (get total-revenue track-data) payment-amount)
            })
        )
        
        (ok true)
    )
)

;; Distribute earnings to track collaborators
(define-private (distribute-track-earnings (track-id uint) (amount uint))
    (let
        (
            (track-data (unwrap! (map-get? tracks { track-id: track-id }) err-not-found))
            (artist (get artist track-data))
            (collab-info (get-collaborator-info track-id artist))
        )
        ;; Get artist's split percentage
        (match collab-info
            info
            (let
                (
                    (artist-share (/ (* amount (get split-percentage info)) u100))
                    (current-earnings (get-artist-earnings artist))
                )
                ;; Add to artist earnings
                (map-set artist-earnings
                    { artist: artist }
                    {
                        total-earned: (+ (get total-earned current-earnings) artist-share),
                        withdrawn: (get withdrawn current-earnings),
                        pending: (+ (get pending current-earnings) artist-share)
                    }
                )
                
                ;; Update artist profile
                (let ((artist-profile (unwrap! (map-get? artist-profiles { artist: artist }) err-not-found)))
                    (map-set artist-profiles
                        { artist: artist }
                        (merge artist-profile {
                            total-earnings: (+ (get total-earnings artist-profile) artist-share)
                        })
                    )
                )
                (ok true)
            )
            (ok true)
        )
    )
)

;; Deposit funds to user balance
(define-public (deposit-funds (amount uint))
    (let
        (
            (current-balance (get balance (get-user-balance tx-sender)))
        )
        (asserts! (> amount u0) err-invalid-amount)
        
        ;; In production, this would involve STX transfer
        ;; For now, we just update the balance
        (map-set user-balances
            { user: tx-sender }
            { balance: (+ current-balance amount) }
        )
        
        (ok true)
    )
)

;; Withdraw artist earnings
(define-public (withdraw-earnings (amount uint))
    (let
        (
            (earnings (get-artist-earnings tx-sender))
        )
        (asserts! (> amount u0) err-invalid-amount)
        (asserts! (<= amount (get pending earnings)) err-insufficient-balance)
        
        ;; In production, this would involve STX transfer
        ;; Update earnings record
        (map-set artist-earnings
            { artist: tx-sender }
            {
                total-earned: (get total-earned earnings),
                withdrawn: (+ (get withdrawn earnings) amount),
                pending: (- (get pending earnings) amount)
            }
        )
        
        (ok true)
    )
)

;; Create album
(define-public (create-album
    (title (string-ascii 100))
    (cover-art-hash (string-ascii 100))
    (price uint))
    (let
        (
            (new-album-id (+ (var-get album-counter) u1))
            (current-time (get-current-timestamp))
        )
        (asserts! (> price u0) err-invalid-price)
        
        (map-set albums
            { album-id: new-album-id }
            {
                artist: tx-sender,
                title: title,
                release-timestamp: current-time,
                cover-art-hash: cover-art-hash,
                track-count: u0,
                total-duration: u0,
                price: price,
                total-sales: u0
            }
        )
        
        (var-set album-counter new-album-id)
        (ok new-album-id)
    )
)

;; Add track to album
(define-public (add-track-to-album (album-id uint) (track-id uint) (track-number uint))
    (let
        (
            (album-data (unwrap! (map-get? albums { album-id: album-id }) err-not-found))
            (track-data (unwrap! (map-get? tracks { track-id: track-id }) err-not-found))
        )
        ;; Verify caller owns both
        (asserts! (is-eq tx-sender (get artist album-data)) err-unauthorized)
        (asserts! (is-eq tx-sender (get artist track-data)) err-unauthorized)
        
        ;; Add track to album
        (map-set album-tracks
            { album-id: album-id, track-number: track-number }
            { track-id: track-id }
        )
        
        ;; Update album
        (map-set albums
            { album-id: album-id }
            (merge album-data {
                track-count: (+ (get track-count album-data) u1),
                total-duration: (+ (get total-duration album-data) (get duration track-data))
            })
        )
        
        ;; Update track with album reference
        (map-set tracks
            { track-id: track-id }
            (merge track-data { album-id: (some album-id) })
        )
        
        (ok true)
    )
)

;; Create playlist
(define-public (create-playlist
    (name (string-ascii 100))
    (description (string-ascii 500))
    (is-public bool))
    (let
        (
            (new-playlist-id (+ (var-get playlist-counter) u1))
            (current-time (get-current-timestamp))
        )
        (map-set playlists
            { playlist-id: new-playlist-id }
            {
                creator: tx-sender,
                name: name,
                description: description,
                is-public: is-public,
                track-count: u0,
                created-timestamp: current-time,
                followers: u0
            }
        )
        
        (var-set playlist-counter new-playlist-id)
        (ok new-playlist-id)
    )
)

;; Add track to playlist
(define-public (add-track-to-playlist (playlist-id uint) (track-id uint) (position uint))
    (let
        (
            (playlist-data (unwrap! (map-get? playlists { playlist-id: playlist-id }) err-not-found))
            (track-data (unwrap! (map-get? tracks { track-id: track-id }) err-not-found))
        )
        ;; Verify caller owns playlist
        (asserts! (is-eq tx-sender (get creator playlist-data)) err-unauthorized)
        
        ;; Add track
        (map-set playlist-tracks
            { playlist-id: playlist-id, position: position }
            { track-id: track-id }
        )
        
        ;; Update playlist
        (map-set playlists
            { playlist-id: playlist-id }
            (merge playlist-data {
                track-count: (+ (get track-count playlist-data) u1)
            })
        )
        
        (ok true)
    )
)

;; Like/Favorite track
(define-public (toggle-favorite (track-id uint))
    (let
        (
            (current-time (get-current-timestamp))
            (existing-fav (map-get? user-favorites { user: tx-sender, track-id: track-id }))
        )
        ;; Verify track exists
        (asserts! (is-some (map-get? tracks { track-id: track-id })) err-not-found)
        
        (match existing-fav
            fav
            ;; Toggle existing favorite
            (map-set user-favorites
                { user: tx-sender, track-id: track-id }
                {
                    added-timestamp: (get added-timestamp fav),
                    is-favorited: (not (get is-favorited fav))
                }
            )
            ;; Create new favorite
            (map-set user-favorites
                { user: tx-sender, track-id: track-id }
                {
                    added-timestamp: current-time,
                    is-favorited: true
                }
            )
        )
        
        (ok true)
    )
)

;; Follow artist
(define-public (toggle-follow (artist principal))
    (let
        (
            (current-time (get-current-timestamp))
            (existing-follow (map-get? user-follows { follower: tx-sender, following: artist }))
            (artist-profile (unwrap! (map-get? artist-profiles { artist: artist }) err-not-found))
        )
        (match existing-follow
            follow
            (let
                (
                    (new-following-status (not (get is-following follow)))
                )
                ;; Toggle follow
                (map-set user-follows
                    { follower: tx-sender, following: artist }
                    {
                        followed-timestamp: (get followed-timestamp follow),
                        is-following: new-following-status
                    }
                )
                
                ;; Update artist follower count
                (map-set artist-profiles
                    { artist: artist }
                    (merge artist-profile {
                        follower-count: (if new-following-status
                            (+ (get follower-count artist-profile) u1)
                            (- (get follower-count artist-profile) u1)
                        )
                    })
                )
                (ok true)
            )
            ;; Create new follow
            (begin
                (map-set user-follows
                    { follower: tx-sender, following: artist }
                    {
                        followed-timestamp: current-time,
                        is-following: true
                    }
                )
                
                (map-set artist-profiles
                    { artist: artist }
                    (merge artist-profile {
                        follower-count: (+ (get follower-count artist-profile) u1)
                    })
                )
                (ok true)
            )
        )
    )
)

;; Update artist profile
(define-public (update-artist-profile
    (name (string-ascii 100))
    (bio (string-ascii 500))
    (profile-image (string-ascii 100)))
    (let
        (
            (existing-profile (get-artist-profile tx-sender))
        )
        (match existing-profile
            profile
            (map-set artist-profiles
                { artist: tx-sender }
                (merge profile {
                    name: name,
                    bio: bio,
                    profile-image: profile-image
                })
            )
            ;; Create new profile
            (map-set artist-profiles
                { artist: tx-sender }
                {
                    name: name,
                    bio: bio,
                    profile-image: profile-image,
                    verified: false,
                    total-tracks: u0,
                    total-streams: u0,
                    total-earnings: u0,
                    follower-count: u0
                }
            )
        )
        (ok true)
    )
)

;; Update track status
(define-public (update-track-status (track-id uint) (new-status uint))
    (let
        (
            (track-data (unwrap! (map-get? tracks { track-id: track-id }) err-not-found))
        )
        (asserts! (is-eq tx-sender (get artist track-data)) err-unauthorized)
        
        (map-set tracks
            { track-id: track-id }
            (merge track-data { status: new-status })
        )
        
        (ok true)
    )
)

;; Update track pricing
(define-public (update-track-pricing (track-id uint) (new-streaming-price uint) (new-download-price uint))
    (let
        (
            (track-data (unwrap! (map-get? tracks { track-id: track-id }) err-not-found))
        )
        (asserts! (is-eq tx-sender (get artist track-data)) err-unauthorized)
        (asserts! (> new-streaming-price u0) err-invalid-price)
        (asserts! (> new-download-price u0) err-invalid-price)
        
        (map-set tracks
            { track-id: track-id }
            (merge track-data {
                streaming-price: new-streaming-price,
                download-price: new-download-price
            })
        )
        
        (ok true)
    )
)

;; Set track license
(define-public (set-track-license
    (track-id uint)
    (license-type uint)
    (price uint)
    (terms (string-ascii 500)))
    (let
        (
            (track-data (unwrap! (map-get? tracks { track-id: track-id }) err-not-found))
        )
        (asserts! (is-eq tx-sender (get artist track-data)) err-unauthorized)
        (asserts! (> price u0) err-invalid-price)
        
        (map-set track-licenses
            { track-id: track-id, license-type: license-type }
            {
                is-available: true,
                price: price,
                terms: terms
            }
        )
        
        (ok true)
    )
)

;; Subscribe to platform (premium features)
(define-public (subscribe (tier uint) (duration uint))
    (let
        (
            (current-time (get-current-timestamp))
        )
        (map-set subscriptions
            { user: tx-sender }
            {
                tier: tier,
                start-timestamp: current-time,
                expiry-timestamp: (+ current-time duration),
                is-active: true,
                auto-renew: false
            }
        )
        
        (ok true)
    )
)

;; Admin function: Verify artist
(define-public (verify-artist (artist principal))
    (let
        (
            (artist-profile (unwrap! (map-get? artist-profiles { artist: artist }) err-not-found))
        )
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        
        (map-set artist-profiles
            { artist: artist }
            (merge artist-profile { verified: true })
        )
        
        (ok true)
    )
)

;; Admin function: Update platform fee
(define-public (update-platform-fee (new-fee uint))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (<= new-fee u50) err-invalid-percentage)
        
        (var-set platform-fee-percentage new-fee)
        (ok true)
    )
)

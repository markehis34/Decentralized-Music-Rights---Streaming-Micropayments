;; DeCanto Test Suite
;; Comprehensive tests for music streaming and rights management

;; Test constants
(define-constant test-artist tx-sender)
(define-constant test-listener 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
(define-constant test-collaborator 'ST1SJ3DTE5DN7X54YDH5D64R3BCB6A2AG2ZQ8YPD5)

;; Test 1: Upload track
(define-public (test-upload-track)
    (let
        (
            (result (contract-call? .decanto-music upload-track
                "Summer Vibes"
                none
                u180
                "Pop"
                "QmX7zK8k9..."
                "QmCoverArt..."
                u10
                u1000
                false
            ))
        )
        (print { test: "upload-track", result: result })
        result
    )
)

;; Test 2: Get track details
(define-public (test-get-track-details)
    (let
        (
            (track-details (contract-call? .decanto-music get-track-details u1))
        )
        (print { test: "get-track-details", result: track-details })
        (ok track-details)
    )
)

;; Test 3: Update artist profile
(define-public (test-update-artist-profile)
    (let
        (
            (result (contract-call? .decanto-music update-artist-profile
                "DJ SonicWave"
                "Electronic music producer from NYC"
                "QmProfilePic..."
            ))
        )
        (print { test: "update-artist-profile", result: result })
        result
    )
)

;; Test 4: Get artist profile
(define-public (test-get-artist-profile)
    (let
        (
            (profile (contract-call? .decanto-music get-artist-profile tx-sender))
        )
        (print { test: "get-artist-profile", result: profile })
        (ok profile)
    )
)

;; Test 5: Deposit funds (listener)
(define-public (test-deposit-funds)
    (let
        (
            (result (contract-call? .decanto-music deposit-funds u10000))
        )
        (print { test: "deposit-funds", result: result })
        result
    )
)

;; Test 6: Get user balance
(define-public (test-get-user-balance)
    (let
        (
            (balance (contract-call? .decanto-music get-user-balance tx-sender))
        )
        (print { test: "get-user-balance", result: balance })
        (ok balance)
    )
)

;; Test 7: Stream track
(define-public (test-stream-track)
    (let
        (
            (result (contract-call? .decanto-music stream-track
                u1
                u180
                "mobile"
            ))
        )
        (print { test: "stream-track", result: result })
        result
    )
)

;; Test 8: Download track
(define-public (test-download-track)
    (let
        (
            (result (contract-call? .decanto-music download-track u1 u2))
        )
        (print { test: "download-track", result: result })
        result
    )
)

;; Test 9: Check download access
(define-public (test-has-download-access)
    (let
        (
            (has-access (contract-call? .decanto-music has-download-access u1 tx-sender))
        )
        (print { test: "has-download-access", result: has-access })
        (ok has-access)
    )
)

;; Test 10: Add collaborator
(define-public (test-add-collaborator)
    (let
        (
            (result (contract-call? .decanto-music add-collaborator
                u1
                test-collaborator
                "producer"
                u30
            ))
        )
        (print { test: "add-collaborator", result: result })
        result
    )
)

;; Test 11: Get collaborator info
(define-public (test-get-collaborator-info)
    (let
        (
            (info (contract-call? .decanto-music get-collaborator-info u1 test-collaborator))
        )
        (print { test: "get-collaborator-info", result: info })
        (ok info)
    )
)

;; Test 12: Create album
(define-public (test-create-album)
    (let
        (
            (result (contract-call? .decanto-music create-album
                "Summer Hits 2024"
                "QmAlbumCover..."
                u5000
            ))
        )
        (print { test: "create-album", result: result })
        result
    )
)

;; Test 13: Get album details
(define-public (test-get-album-details)
    (let
        (
            (album-details (contract-call? .decanto-music get-album-details u1))
        )
        (print { test: "get-album-details", result: album-details })
        (ok album-details)
    )
)

;; Test 14: Add track to album
(define-public (test-add-track-to-album)
    (let
        (
            (result (contract-call? .decanto-music add-track-to-album u1 u1 u1))
        )
        (print { test: "add-track-to-album", result: result })
        result
    )
)

;; Test 15: Create playlist
(define-public (test-create-playlist)
    (let
        (
            (result (contract-call? .decanto-music create-playlist
                "My Workout Mix"
                "High energy tracks for the gym"
                true
            ))
        )
        (print { test: "create-playlist", result: result })
        result
    )
)

;; Test 16: Get playlist details
(define-public (test-get-playlist-details)
    (let
        (
            (playlist-details (contract-call? .decanto-music get-playlist-details u1))
        )
        (print { test: "get-playlist-details", result: playlist-details })
        (ok playlist-details)
    )
)

;; Test 17: Add track to playlist
(define-public (test-add-track-to-playlist)
    (let
        (
            (result (contract-call? .decanto-music add-track-to-playlist u1 u1 u1))
        )
        (print { test: "add-track-to-playlist", result: result })
        result
    )
)

;; Test 18: Toggle favorite
(define-public (test-toggle-favorite)
    (let
        (
            (result (contract-call? .decanto-music toggle-favorite u1))
        )
        (print { test: "toggle-favorite", result: result })
        result
    )
)

;; Test 19: Check if favorited
(define-public (test-is-track-favorited)
    (let
        (
            (is-favorited (contract-call? .decanto-music is-track-favorited tx-sender u1))
        )
        (print { test: "is-track-favorited", result: is-favorited })
        (ok is-favorited)
    )
)

;; Test 20: Follow artist
(define-public (test-toggle-follow)
    (let
        (
            (result (contract-call? .decanto-music toggle-follow test-collaborator))
        )
        (print { test: "toggle-follow", result: result })
        result
    )
)

;; Test 21: Check if following
(define-public (test-is-following)
    (let
        (
            (is-following (contract-call? .decanto-music is-following tx-sender test-collaborator))
        )
        (print { test: "is-following", result: is-following })
        (ok is-following)
    )
)

;; Test 22: Update track status
(define-public (test-update-track-status)
    (let
        (
            (result (contract-call? .decanto-music update-track-status u1 u2))
        )
        (print { test: "update-track-status", result: result })
        result
    )
)

;; Test 23: Update track pricing
(define-public (test-update-track-pricing)
    (let
        (
            (result (contract-call? .decanto-music update-track-pricing u1 u15 u1500))
        )
        (print { test: "update-track-pricing", result: result })
        result
    )
)

;; Test 24: Set track license
(define-public (test-set-track-license)
    (let
        (
            (result (contract-call? .decanto-music set-track-license
                u1
                u3
                u5000
                "Commercial use allowed with attribution"
            ))
        )
        (print { test: "set-track-license", result: result })
        result
    )
)

;; Test 25: Get track license
(define-public (test-get-track-license)
    (let
        (
            (license (contract-call? .decanto-music get-track-license u1 u3))
        )
        (print { test: "get-track-license", result: license })
        (ok license)
    )
)

;; Test 26: Subscribe to platform
(define-public (test-subscribe)
    (let
        (
            (result (contract-call? .decanto-music subscribe u2 u365))
        )
        (print { test: "subscribe", result: result })
        result
    )
)

;; Test 27: Get subscription status
(define-public (test-get-subscription)
    (let
        (
            (subscription (contract-call? .decanto-music get-subscription tx-sender))
        )
        (print { test: "get-subscription", result: subscription })
        (ok subscription)
    )
)

;; Test 28: Get artist earnings
(define-public (test-get-artist-earnings)
    (let
        (
            (earnings (contract-call? .decanto-music get-artist-earnings tx-sender))
        )
        (print { test: "get-artist-earnings", result: earnings })
        (ok earnings)
    )
)

;; Test 29: Withdraw earnings
(define-public (test-withdraw-earnings)
    (let
        (
            (result (contract-call? .decanto-music withdraw-earnings u50))
        )
        (print { test: "withdraw-earnings", result: result })
        result
    )
)

;; Test 30: Get platform stats
(define-public (test-get-platform-stats)
    (let
        (
            (stats (contract-call? .decanto-music get-platform-stats))
        )
        (print { test: "get-platform-stats", result: stats })
        (ok stats)
    )
)

;; Run all tests
(define-public (run-all-tests)
    (begin
        (print "=== Starting DeCanto Platform Tests ===")
        
        (print "Test 1: Upload Track")
        (unwrap-panic (test-upload-track))
        
        (print "Test 2: Get Track Details")
        (unwrap-panic (test-get-track-details))
        
        (print "Test 3: Update Artist Profile")
        (unwrap-panic (test-update-artist-profile))
        
        (print "Test 4: Get Artist Profile")
        (unwrap-panic (test-get-artist-profile))
        
        (print "Test 5: Deposit Funds")
        (unwrap-panic (test-deposit-funds))
        
        (print "Test 6: Get User Balance")
        (unwrap-panic (test-get-user-balance))
        
        (print "Test 7: Stream Track")
        (unwrap-panic (test-stream-track))
        
        (print "Test 8: Download Track")
        (unwrap-panic (test-download-track))
        
        (print "Test 9: Check Download Access")
        (unwrap-panic (test-has-download-access))
        
        (print "Test 10: Add Collaborator")
        (unwrap-panic (test-add-collaborator))
        
        (print "Test 11: Get Collaborator Info")
        (unwrap-panic (test-get-collaborator-info))
        
        (print "Test 12: Create Album")
        (unwrap-panic (test-create-album))
        
        (print "Test 13: Get Album Details")
        (unwrap-panic (test-get-album-details))
        
        (print "Test 14: Add Track to Album")
        (unwrap-panic (test-add-track-to-album))
        
        (print "Test 15: Create Playlist")
        (unwrap-panic (test-create-playlist))
        
        (print "Test 16: Get Playlist Details")
        (unwrap-panic (test-get-playlist-details))
        
        (print "Test 17: Add Track to Playlist")
        (unwrap-panic (test-add-track-to-playlist))
        
        (print "Test 18: Toggle Favorite")
        (unwrap-panic (test-toggle-favorite))
        
        (print "Test 19: Check if Favorited")
        (unwrap-panic (test-is-track-favorited))
        
        (print "Test 20: Follow Artist")
        (unwrap-panic (test-toggle-follow))
        
        (print "Test 21: Check if Following")
        (unwrap-panic (test-is-following))
        
        (print "Test 22: Update Track Status")
        (unwrap-panic (test-update-track-status))
        
        (print "Test 23: Update Track Pricing")
        (unwrap-panic (test-update-track-pricing))
        
        (print "Test 24: Set Track License")
        (unwrap-panic (test-set-track-license))
        
        (print "Test 25: Get Track License")
        (unwrap-panic (test-get-track-license))
        
        (print "Test 26: Subscribe to Platform")
        (unwrap-panic (test-subscribe))
        
        (print "Test 27: Get Subscription")
        (unwrap-panic (test-get-subscription))
        
        (print "Test 28: Get Artist Earnings")
        (unwrap-panic (test-get-artist-earnings))
        
        (print "Test 29: Withdraw Earnings")
        (unwrap-panic (test-withdraw-earnings))
        
        (print "Test 30: Get Platform Stats")
        (unwrap-panic (test-get-platform-stats))
        
        (print "=== All Tests Completed Successfully ===")
        (ok true)
    )
)

;; Quick smoke test
(define-public (run-smoke-test)
    (begin
        (print "=== Running Smoke Test ===")
        
        (print "1. Upload track")
        (unwrap-panic (test-upload-track))
        
        (print "2. Deposit funds")
        (unwrap-panic (test-deposit-funds))
        
        (print "3. Stream track")
        (unwrap-panic (test-stream-track))
        
        (print "4. Create playlist")
        (unwrap-panic (test-create-playlist))
        
        (print "5. Add to favorites")
        (unwrap-panic (test-toggle-favorite))
        
        (print "=== Smoke Test Passed ===")
        (ok true)
    )
)

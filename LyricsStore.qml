pragma Singleton

import QtQuick

Singleton {
    id: store

    // Public read-only API. The UI binds to these.
    readonly property string currentLyrics: _currentLyrics
    readonly property bool loading: _loading

    // Private state
    property var _cache: ({})
    property string _currentLyrics: ""
    property bool _loading: false
    property string _pendingTrackId: ""

    function updateTrack(artist, title, album, duration) {
        if (!artist || !title) {
            _currentLyrics = ""
            return
        }

        const trackId = [artist, title, album || "", duration || 0].join("::")

        // Cache hit: instant update, no network
        if (_cache[trackId] !== undefined) {
            _currentLyrics = _cache[trackId]
            _loading = false
            return
        }

        // Cache miss: fetch in background
        _loading = true
        _currentLyrics = ""
        _pendingTrackId = trackId

        const xhr = new XMLHttpRequest()
        xhr.onreadystatechange = () => {
            if (xhr.readyState !== XMLHttpRequest.DONE) return

            // Race condition guard: ignore stale responses
            if (store._pendingTrackId !== trackId) return

            _loading = false

            if (xhr.status === 200) {
                try {
                    const data = JSON.parse(xhr.responseText)
                    const lyrics = data.syncedLyrics || data.plainLyrics || ""
                    _cache[trackId] = lyrics
                    _currentLyrics = lyrics
                } catch (e) {
                    // Negative cache: don't spam LRCLIB with malformed responses
                    _cache[trackId] = ""
                    _currentLyrics = ""
                }
            } else {
                // Negative cache: 404s or server errors
                _cache[trackId] = ""
                _currentLyrics = ""
            }
        }

        const url =
            "https://lrclib.net/api/get" +
            "?artist_name=" + encodeURIComponent(artist) +
            "&track_name=" + encodeURIComponent(title) +
            "&album_name=" + encodeURIComponent(album || "") +
            "&duration=" + (duration || 0)

        xhr.open("GET", url)
        xhr.setRequestHeader("Accept", "application/json")
        xhr.send()
    }

    function clear() {
        _currentLyrics = ""
        _loading = false
        _pendingTrackId = ""
    }
}
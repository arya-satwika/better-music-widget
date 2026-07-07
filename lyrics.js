function getLyrics() {
    if (!trackTitle || trackTitle === "No track playing") return

    var requestedTrack = trackTitle
    var requestedArtist = trackArtist

    var apiUrl = "https://lrclib.net/api/get?"
        + "track_name=" + encodeURIComponent(trackTitle)
        + "&artist_name=" + encodeURIComponent(trackArtist)
        + "&album_name=" + encodeURIComponent(albumName)

    var xhr = new XMLHttpRequest()
    xhr.open("GET", apiUrl, true)
    xhr.setRequestHeader("User-Agent", "NoctaliaLyricsWidget/1.0")

    xhr.onreadystatechange = function() {
        if (xhr.readyState !== XMLHttpRequest.DONE) return

        console.warn("Raw response:", xhr.responseText)

        // Ignore stale responses from a previous track
        if (requestedTrack !== trackTitle || requestedArtist !== trackArtist) return

        if (xhr.status === 200) {
            try {
                var response = JSON.parse(xhr.responseText)
                lyrics = response.plainLyrics || "No lyrics available"
            } catch (e) {
                console.error("Failed to parse LRCLIB response:", e)
                lyrics = "No lyrics available"
            }
        } else {
            lyrics = "No lyrics available"
        }
    }

    xhr.send()
}
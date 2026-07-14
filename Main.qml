import QtQuick
import Quickshell.Services.Mpris
import qs.Commons

Item{
    id: root

    property var pluginApi: null

    property MprisPlayer player: Mpris.players.values[1]

    property string trackTitle: player ? player.trackTitle : "No track playing"
    property string trackArtist: player ? player.trackArtist : "Unknown Artist"
    property string albumName: player ? player.trackAlbum : "Unknown Album"
    property string albumArt: player ? player.trackArtUrl : ""
    property real trackDuration: player ? player.length : 0
    property string lyrics: "-"

    function getLyrics(){
        if (!player) return
        lyrics = lyrics === "-" ? "loading Lyrics..." : lyrics
        var apiUrl = "https://lrclib.net/api/get?"
            + "track_name=" + encodeURIComponent(trackTitle)
            + "&artist_name=" + encodeURIComponent(trackArtist)
            + "&album_name=" + encodeURIComponent(albumName)
            + "&duration=" + (trackDuration || 0)

        var xhr = new XMLHttpRequest()
        xhr.open("GET", apiUrl, true)
        xhr.setRequestHeader("User-Agent", "NoctaliaLyricsWidget/1.0")
        xhr.onreadystatechange = function () {
          if (xhr.readyState !== XMLHttpRequest.DONE) return


          if (xhr.status === 200) {
              try {
                  var response = JSON.parse(xhr.responseText)
                  lyrics = response.plainLyrics
                      || "No lyrics available"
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

    function clearLyrics() {
        lyrics = "-"
    }
}
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets
import Quickshell.Services.Mpris
import qs.Commons
import qs.Widgets

Item {
  id: root

  property var pluginApi: null

  readonly property var geometryPlaceholder: panelContainer
  readonly property bool allowAttach: true

  property real contentPreferredWidth: 500 * Style.uiScaleRatio
  property real contentPreferredHeight: 900 * Style.uiScaleRatio
  property MprisPlayer player: Mpris.players.values[1] ?? null
// property string lyrics: BarWidget.lyrics
property string trackTitle: player ? player.trackTitle : "No track playing"
property string trackArtist: player ? player.trackArtist : "Unknown Artist"
property string albumName: player ? player.trackAlbum : "Unknown Album"
property string lyrics: ""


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

Component.onCompleted: {
    getLyrics()
}

Connections {
    target: LyricsStore
    function onCurrentLyricsChanged() {
        lyrics = LyricsStore.currentLyrics
    }
}
  Rectangle {
    id: panelContainer
    anchors.fill: parent
    color: "transparent"

    ColumnLayout {
      anchors {
        fill: parent
        margins: Style.marginXL
      }
      spacing: Style.marginXL

      // Header
      NText {
        text: "Music"
        pointSize: Style.fontSizeXL
        font.weight: Font.Bold
        color: Color.mOnSurface
      }
      // music player box
      ColumnLayout {
        Layout.fillWidth: true
        Layout.fillHeight: true
        spacing: Style.marginM

        ClippingWrapperRectangle{
          anchors{
            horizontalCenter: parent.horizontalCenter
          }
          radius: Style.radiusL
          width: 300 * Style.uiScaleRatio
          height: 300 * Style.uiScaleRatio
          // color: Color.mSurfaceVariant
          Image {
            anchors.fill: parent
            source: player ? player.trackArtUrl : ""
            fillMode: Image.PreserveAspectCrop
            sourceSize.width: parent.width
            sourceSize.height: parent.height
          }

        }


        NText {
          Layout.alignment: Qt.AlignHCenter
          text: trackTitle
          pointSize: Style.fontSizeL
          font.weight: Font.Medium
          color: Color.mPrimary
        }

        NText {
          Layout.alignment: Qt.AlignHCenter
          text: trackArtist
          pointSize: Style.fontSizeM
          color: Color.mOnSurfaceVariant
          horizontalAlignment: Text.AlignHCenter
          wrapMode: Text.WordWrap
          Layout.fillWidth: true
        }
      }
      // Lyrics box
      Rectangle {
        Layout.fillWidth: true
        Layout.fillHeight: true
        color: Color.mSurfaceVariant
        radius: Style.radiusL

        ColumnLayout {
          anchors {
            fill: parent
            margins: Style.marginL
          }
          spacing: Style.marginM

          // Lyrics content
          Rectangle{
            Layout.fillWidth: true
            Layout.fillHeight: true
            color: Color.mSurface
            radius: Style.radiusM

            NText {
              anchors.centerIn: parent
              text: LyricsStore.loading 
                    ? "loading Lyrics..."
                    : LyricsStore.currentLyrics
              pointSize: Style.fontSizeM
              color: Color.mOnSurfaceVariant
              horizontalAlignment: Text.AlignHCenter
              wrapMode: Text.WordWrap
              Layout.fillWidth: true
            }
          }
          NIcon {
            Layout.alignment: Qt.AlignHCenter
            icon: "noctalia"
            pointSize: Style.fontSizeXXL * 2
          }

          NText {
            Layout.alignment: Qt.AlignHCenter
            text: "OH ddddd gooood" || "Plugin"
            pointSize: Style.fontSizeL
            font.weight: Font.Medium
            color: Color.mPrimary
          }

          NText {
            Layout.alignment: Qt.AlignHCenter
            text: pluginApi?.manifest?.description || ""
            pointSize: Style.fontSizeM
            color: Color.mOnSurfaceVariant
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.WordWrap
            Layout.fillWidth: true
          }
        }
      }
    }
  }
}
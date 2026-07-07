import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.Commons
import qs.Widgets
import Quickshell.Services.Mpris

Item {
  id: root

  property var pluginApi: null
  property ShellScreen screen
  property string widgetId: ""
  property string section: ""
  property int sectionWidgetIndex: -1
  property int sectionWidgetsCount: 0

  // Per-screen bar properties
  readonly property string screenName: screen?.name ?? ""
  readonly property string barPosition: Settings.getBarPositionForScreen(screenName)
  readonly property bool isBarVertical: barPosition === "left" || barPosition === "right"
  readonly property real capsuleHeight: Style.getCapsuleHeightForScreen(screenName)
  readonly property real barFontSize: Style.getBarFontSizeForScreen(screenName)

  readonly property real contentWidth: isBarVertical ? capsuleHeight : layout.implicitWidth + Style.marginM * 2
  readonly property real contentHeight: isBarVertical ? layout.implicitHeight + Style.marginM * 2 : capsuleHeight

property MprisPlayer player: Mpris.players.values[1] ?? null
// property string lyrics: ""
// property string trackTitle: player ? player.trackTitle : "No track playing"
// property string trackArtist: player ? player.trackArtist : "Unknown Artist"
// property string albumName: player ? player.trackAlbum : "Unknown Album"
// property string balls: "bitch ass"

// function getLyrics() {
//     if (!trackTitle || trackTitle === "No track playing") return

//     var requestedTrack = trackTitle
//     var requestedArtist = trackArtist

//     var apiUrl = "https://lrclib.net/api/get?"
//         + "track_name=" + encodeURIComponent(trackTitle)
//         + "&artist_name=" + encodeURIComponent(trackArtist)
//         + "&album_name=" + encodeURIComponent(albumName)

//     var xhr = new XMLHttpRequest()
//     xhr.open("GET", apiUrl, true)
//     xhr.setRequestHeader("User-Agent", "NoctaliaLyricsWidget/1.0")

//     xhr.onreadystatechange = function() {
//         if (xhr.readyState !== XMLHttpRequest.DONE) return

//         console.warn("Raw response:", xhr.responseText)

//         // Ignore stale responses from a previous track
//         if (requestedTrack !== trackTitle || requestedArtist !== trackArtist) return

//         if (xhr.status === 200) {
//             try {
//                 var response = JSON.parse(xhr.responseText)
//                 lyrics = response.plainLyrics || "No lyrics available"
//             } catch (e) {
//                 console.error("Failed to parse LRCLIB response:", e)
//                 lyrics = "No lyrics available"
//             }
//         } else {
//             lyrics = "No lyrics available"
//         }
//     }

//     xhr.send()
// }

Component.onCompleted: {
    getLyrics()
}

Connections {
    target: player
    function onMetadataChanged() {
        LyricsStore.updateTrack(
            mprisPlayer.artist,
            mprisPlayer.title,
            mprisPlayer.album,
            mprisPlayer.length
        )
    }
}
  implicitWidth: contentWidth
  implicitHeight: contentHeight

  Rectangle {
    id: visualCapsule
    x: Style.pixelAlignCenter(parent.width, width)
    y: Style.pixelAlignCenter(parent.height, height)
    width: root.contentWidth
    height: root.contentHeight
    color: mouseArea.containsMouse ? Color.mHover : Style.capsuleColor
    radius: Style.radiusL
    border.color: Style.capsuleBorderColor
    border.width: Style.capsuleBorderWidth

    Item {
      id: layout
      anchors.centerIn: parent
      implicitWidth: rowLayout.visible ? rowLayout.implicitWidth : colLayout.implicitWidth
      implicitHeight: rowLayout.visible ? rowLayout.implicitHeight : colLayout.implicitHeight

      RowLayout {
        id: rowLayout
        visible: !root.isBarVertical
        spacing: Style.marginS

        NIcon {
          icon: "external-links"
          color: Color.mPrimary
        }

      }
      ColumnLayout {
        id: colLayout
        visible: root.isBarVertical
        spacing: Style.marginS

        NIcon {
          icon: "external-links"
          color: Color.mPrimary
        }

      }
    }
  }

  MouseArea {
    id: mouseArea
    anchors.fill: parent
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor

    onClicked: {
      if (pluginApi) {
        pluginApi.openPanel(root.screen, root)
      }
    }
  }
}
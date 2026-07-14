import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets
import Quickshell.Services.Mpris
import qs.Commons
import qs.Widgets
import "."
// import "lyrics.js" as LyricsStore

Item {
  id: root

  property var pluginApi: null

  readonly property var geometryPlaceholder: panelContainer
  readonly property bool allowAttach: true

  property real contentPreferredWidth: 500 * Style.uiScaleRatio
  property real contentPreferredHeight: 900 * Style.uiScaleRatio
  // FIX: Use .get() instead of .values[], and handle null
  property MprisPlayer player: Mpris.players.values[1]

  property string lyric: pluginApi.mainInstance.lyrics

  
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
         Layout.fillWidth: true
        //  Layout.fillHeight: true
          radius: Style.radiusL
          width: 300 * Style.uiScaleRatio
          height: 300 * Style.uiScaleRatio
          // color: Color.mSurfaceVariant
          Image {
            anchors.fill: parent
            source: pluginApi.mainInstance.albumArt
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
              text: pluginApi.mainInstance.lyrics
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
}
/*
    alpbahOS video wallpaper (R51, cosmetic). QML only: Qt Multimedia (ffmpeg backend) plays a muted looping file.
    SPDX-License-Identifier: GPL-2.0-or-later
*/
import QtQuick
import QtMultimedia
import org.kde.plasma.plasmoid

WallpaperItem {
    id: root

    Rectangle { anchors.fill: parent; color: "#0b1014" }

    MediaPlayer {
        id: player
        source: root.configuration.VideoUrl
        loops: MediaPlayer.Infinite
        videoOutput: output
        audioOutput: AudioOutput { muted: true; volume: 0 }
        Component.onCompleted: play()
    }
    VideoOutput {
        id: output
        anchors.fill: parent
        fillOutput: root.configuration.FillMode === 2
        // 0 stretch, 1 fit, 2 crop (fillOutput)
        endOfStreamPolicy: VideoOutput.KeepLastFrame
    }
}

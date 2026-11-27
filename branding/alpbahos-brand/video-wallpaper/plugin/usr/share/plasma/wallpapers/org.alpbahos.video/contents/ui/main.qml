/*
    alpbahOS video wallpaper (R51, cosmetic). QML only: Qt Multimedia (ffmpeg backend) plays a muted looping file.
    VIDEO-WP-PAUSE-01 (2026-11-26): the video pauses while a maximized or full-screen window covers the desktop
    (games, browsers), so it does not decode in the background. NVIDIA has no VA-API here, so decoding is on the CPU.
    SPDX-License-Identifier: GPL-2.0-or-later
*/
import QtQuick
import QtMultimedia
import org.kde.plasma.plasmoid
import org.kde.taskmanager as TaskManager

WallpaperItem {
    id: root

    Rectangle { anchors.fill: parent; color: "#0b1014" }

    TaskManager.VirtualDesktopInfo { id: desktopInfo }
    TaskManager.ActivityInfo { id: activityInfo }
    TaskManager.TasksModel {
        id: tasks
        groupMode: TaskManager.TasksModel.GroupDisabled
        virtualDesktop: desktopInfo.currentDesktop
        activity: activityInfo.currentActivity
        filterByVirtualDesktop: true
        filterByActivity: true
        filterMinimized: true
    }
    property int coveringWindows: 0
    Instantiator {
        model: tasks
        delegate: QtObject {
            readonly property bool covers: model.IsMaximized === true || model.IsFullScreen === true
            onCoversChanged: root.coveringWindows += covers ? 1 : -1
            Component.onCompleted: if (covers) root.coveringWindows += 1
            Component.onDestruction: if (covers) root.coveringWindows -= 1
        }
    }
    readonly property bool covered: coveringWindows > 0
    // GAMEMODE-01: "Oyun Modu" stops the video while it is on (config key Paused)
    readonly property bool shouldPlay: !covered && !root.configuration.Paused
    onShouldPlayChanged: shouldPlay ? player.play() : player.pause()

    MediaPlayer {
        id: player
        source: root.configuration.VideoUrl
        loops: MediaPlayer.Infinite
        videoOutput: output
        audioOutput: AudioOutput { muted: true; volume: 0 }
        Component.onCompleted: if (root.shouldPlay) play()
    }
    VideoOutput {
        id: output
        anchors.fill: parent
        // FillMode: 0 stretch, 1 fit, 2 crop (default). Qt 6.11 VideoOutput has fillMode, not fillOutput.
        fillMode: root.configuration.FillMode === 0 ? VideoOutput.Stretch
                : root.configuration.FillMode === 1 ? VideoOutput.PreserveAspectFit
                : VideoOutput.PreserveAspectCrop
    }
}

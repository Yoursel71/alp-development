# Video wallpaper plugin (R51)
`plugin/` = QML-only Plasma wallpaper type `org.alpbahos.video` (Qt Multimedia, ffmpeg backend, muted loop).
The two 1080p pixel-art loops (gol, deniz; 15 fps, 12 s) are not in git; `scripts/rebuild/r51/r51-root.sh video`
copies them from `~/alpbahOS-wallpapers/animated/*-pixel-loop-1080p.mp4` into
`/usr/share/alpbahos/animated-wallpapers/{gol,deniz}.mp4`. Default stays the static brand wallpaper.

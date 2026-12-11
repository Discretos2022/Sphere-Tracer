ffmpeg -framerate 30 -start_number 0 -i "output/ground_explosion_%d.png" \
    -frames:v 200 \
    -c:v libx264 -pix_fmt yuv420p \
    -crf 18 output.mp4
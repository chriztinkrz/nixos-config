function stop-rec --description "stop recording and transcode for WhatsApp"
    killall -s INT gpu-screen-recorder
    notify-send 'recording stopped'
    sleep 1

    set -l dir "$HOME/Videos/gpu-screen-recorder"
    set -l raw "$dir/raw.mp4"
    set -l stamp (date '+%d.%m.%Y_%I-%M%p')
    set -l out "$dir/$stamp.mp4"

    if ffmpeg -vaapi_device /dev/dri/renderD128 -i "$raw" \
        -vf 'format=nv12,hwupload' \
        -c:v h264_vaapi -profile:v main \
        -c:a aac -b:a 128k -movflags +faststart "$out"
        rm -f "$raw"
    else
        notify-send 'VA-API failed, falling back to CPU encode'
        if ffmpeg -i "$raw" -c:v libx264 -preset veryfast -profile:v main -pix_fmt yuv420p \
            -c:a aac -b:a 128k -movflags +faststart "$out"
            rm -f "$raw"
        end
    end
end

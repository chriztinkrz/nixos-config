function start-rec --description "start screen recording with active audio sink"
    set -l out_dir "$HOME/Videos/gpu-screen-recorder"
    mkdir -p "$out_dir"

    set -l audio_src (pactl get-default-sink).monitor
    if test -z "$audio_src" -o "$audio_src" = ".monitor"
        set audio_src "default_output"
    end

    gpu-screen-recorder -w screen -f 60 -fm cfr -c mp4 -fallback-cpu-encoding yes \
        -a "$audio_src" -o "$out_dir/raw.mp4" $argv &
    notify-send 'recording started'
end

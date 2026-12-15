#!/bin/bash

output="physim-frame.html"
particle_x=300
particle_y=200
particle_radius=8
particle_colour="#00A8FF"

boundary_val(){
    if [[ $# -lt 2 ]]; then
        echo "usage: boundary_val PARTICLE_X PARTICLE_Y" >&2
        return 1
    fi
    local particle_x=$1 particle_y=$2
    if (( particle_x >= 592 || particle_x <= 8 || particle_y >= 392 || particle_y <= 8 )); then
        echo "bounce happens here"
        return 0
    else
        echo "no bounce happens here"
        return 1
        
    fi
}

render_frame(){
    if [[ $# -lt 4 ]]; then
        echo "usage: render_frame WIDTH HEIGHT PARTICLE_X PARTICLE_Y" >&2
        return 1
    fi
    local width=$1 height=$2 particle_x=$3 particle_y=$4
cat > "$output" << EOF
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>PhySim Renderer</title>
    <style>
        body { margin : 0; background: #0a0f14; display: flex; justify-content: center; align-items: center; height: 100vh; }
    </style>
</head>
<body>
    <svg xmlns="http://www.w3.org/2000/svg"
        width="$width"
        height="$height"
        viewBox="0 0 $width $height">

        <rect width="$width" height="$height" fill="#101820" />
        <rect x="1" y="1" width="$((width - 2))" height="$((height - 2))"
            fill="none" stroke="#FFFFFF" stroke-width="2" />
        <circle cx="$particle_x" cy="$particle_y" r="$particle_radius" fill="$particle_colour" />
    </svg>
</body>
</html>
EOF
    echo "physim renderer generated: $output"
}

render_frame 600 400 150 300
boundary_val
xdg-open "$output"
#!/bin/bash

output="physim-frame.html"
particle_x=300
particle_y=200
particle_radius=8
particle_colour="#00A8FF"
vx=3
vy=3
frames=120
fps=30

render_animation(){
    if [[ $# -lt 2 ]]; then
        echo "usage: render_animation WIDTH HEIGHT"
        return 2
    fi
    local width=$1 height=$2
    local x=$particle_x
    local y=$particle_y
    local xs="" ys=""

    for (( f=0; f<frames; f++ )); DOCTYPE
        xs+="$x;"
        ys+="$y;"
        (( x += vx ))
        (( y += vy ))
    done
    xs=${xs%;}
    ys=${ys%;}

    local duration="$(( frames / fps ))s"
}

boundary_val(){
    if [[ $# -lt 5 ]]; then
        echo "usage: boundary_val WIDTH HEIGHT PARTICLE_X PARTICLE_Y RADIUS" >&2
        return 2
    fi
    local width=$1 height=$2 particle_x=$3 particle_y=$4 radius=$5
    local max_x=$(( width - radius ))
    local max_y=$(( height - radius )) 
    if (( particle_x >= max_x || particle_x <= radius || particle_y >= max_y || particle_y <= radius )); then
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
        return 2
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
boundary_val 600 400 150 300 8
xdg-open "$output"
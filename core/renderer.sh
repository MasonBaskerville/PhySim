#!/bin/bash
width=1200
height=900
output="physim-frame.html"
particle_x=300
particle_y=200
particle_radius=8
particle_colour="#00A8FF"
vx=3
vy=3
frames=1000
fps=60

render_animation(){
    if [[ $# -lt 2 ]]; then
        echo "usage: render_animation WIDTH HEIGHT" >&2
        return 2
    fi

    local width=$1
    local height=$2
    local x=$particle_x
    local y=$particle_y
    local xs=""
    local ys=""
    local max_x=$((width - particle_radius))
    local max_y=$((height - particle_radius))

    for (( f=0; f<frames; f++ )); do
        xs+="$x;"
        ys+="$y;"
        (( x += vx ))
        (( y += vy ))

        if boundary_val "$width" "$height" "$x" "$y" "$particle_radius"; then
            if (( x >= max_x )); then
                x=$max_x
                if (( vx > 0 )); then
                    vx=$((-vx))
                fi
            elif (( x <= particle_radius )); then
                x=$particle_radius
                if (( vx < 0 )); then
                    vx=$((-vx))
                fi
            fi

            if (( y >= max_y )); then
                y=$max_y
                if (( vy > 0 )); then
                    vy=$((-vy))
                fi
            elif (( y <= particle_radius )); then
                y=$particle_radius
                if (( vy < 0 )); then
                    vy=$((-vy))
                fi
            fi
        fi
    done

    xs=${xs%;}
    ys=${ys%;}

    printf '%s\n' "$xs"
    printf '%s\n' "$ys"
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
        #echo "bounce happens here"
        return 0
    else
        #echo "no bounce happens here"
        return 1
        
    fi
}


render_frame(){
    if [[ $# -lt 5 ]]; then
        echo "usage: render_frame WIDTH HEIGHT XS YS DURATION" >&2
        return 2
    fi
    local width=$1 height=$2 xs=$3 ys=$4 duration=$5
    animation_data=$(render_animation "$width" "$height")
    #mapfile -t coordinates < <(render_animation)
    #xs=${coordinates[0]}
    #ys=${coordinates[1]}
cat > "$output" << EOF
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>PhySim Renderer</title>
    <style>
        body { margin : 0; background: #0a0f14; display: flex; justify-content: flex-start; padding-left: 8px; box-sizing: border-box; align-items: center; height: 100vh; }
    </style>
</head>
<style>
    .grid-container {
        display: grid;
        grid-template-columns: 7fr 3fr;
        gap: 20px;
        width: 100%;
    }
    .simulation{
        padding: 20px;
    }
    .options1{
        padding: 20px;
    }
    .textstyle{
        color:white
    }
    .slider-container{
        position: relative;
        width: 300px;
        margin-top:35px;
        display: flex;
        align-items: center;
        gap: 10px;
    }
    .slider-container label {
        font-weight: bold;
        color:white;
    }
    .slider-wrapper{
        position: relative;
        felx: 1;
        color:white
    }
    input[type="range"]{
        width: 100%;
        margin: 0;
        color:white;
    }
    output{
        position: absolute;
        top: -30px;
        transform : translateX(-50%);
        padding: 2px 6px;
        border-radius: 4px;
        font-size: 14px;
        pointer-events: none;
    }
</style>
<body>
    <div class="grid-container">

        <div class="simulation">
            <svg xmlns="http://www.w3.org/2000/svg"

                width="$width"
                height="$height"
                viewBox="0 0 $width $height">

                <rect width="$width" height="$height" fill="#101820" />

                <rect x="1" y="1" width="$((width - 2))" height="$((height - 2))"
                    fill="none" stroke="#FFFFFF" stroke-width="2" />

                <circle cx="$particle_x" cy="$particle_y" r="$particle_radius" fill="$particle_colour">
                    <animate attributeName="cx" values="$xs" dur="$duration" repeatCount="indefinite" calcMode="linear" />
                    <animate attributeName="cy" values="$ys" dur="$duration" repeatCount="indefinite" calcMode="linear" />
                </circle>
            </svg>
        </div>

        <div class="options1">
            <h1 style="color:white; font-size:50px; padding-left:100px;">PhySim</h1>
            <div class="particles">
                <h3 class="textstyle">particles: 1</h3>
                <h3 class="textstyle">velocity:  $vx</h3>
                <h3 class="textstyle">radius: $particle_radius</h3>
                <h3 class="textstyle">simulation length: $fps s </h3>
                <div class="slider-container">
                    <label for="particles">Particles:</label>
                    <div class="slider-wrapper">
                        <input type="range" id="particles" min="0" max="100" value="50">
                        <output id="particles-bubble">50</output>
                    </div>
                </div>
                <script>
                    const slider = document.getElementById('particles');
                    const bubble = document.getElementById('particles-bubble');
                    function updateBubble(){
                        const min = slider.min ? Number(slider.min) : 0;
                        const max = slider.max ? Number(slider.max) : 100;
                        const val = Number(slider.value);
                        const percent = ((val-min)*100)/(max-min);
                        bubble.textContent = val;
                        bubble.style.left = 'calc(\${percent}% + (\${8 - percent * 0.16}px))';
    
                    }
                    slider.addEventListener('input', updateBubble);
                    updateBubble();
                </script>
            </div>
        </div>
        
    </div>
</body>
</html>
EOF
    echo "physim renderer generated: $output"
}

duration_ms=$((frames * 1000 / fps))
printf -v duration '%d.%03ds' \
    "$((duration_ms / 1000))" \
    "$((duration_ms % 1000))"

mapfile -t animation_data < <(
    render_animation "$width" "$height"
)

render_frame \
    "$width" \
    "$height" \
    "${animation_data[0]}" \
    "${animation_data[1]}" \
    "$duration"

xdg-open "$output"
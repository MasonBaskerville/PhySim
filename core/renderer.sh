width=600
height=400
output="physim-frame.html"
particle_x=300
particle_y=200
particle_radius=8
particle_colour="#00A8FF"

cat > "$output" << EOF
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>PhySim Renderer</title>
    <style>
        body { margin: 0; background: #0a0f14; display: flex; justify-content: center; align-items: center; height: 100vh; }
    </style>
</head>
<body>
    <svg xmlns="https://w3.org"
        width="$width"
        height="$height"
        viewBox="0 0 $width $height">

        <!-- Background -->
        <rect
            width="$width"
            height="$height"
            fill="#101820"
        />

        <!-- Simulation boundary -->
        <rect
            x="1"
            y="1"
            width="$((width - 2))"
            height="$((height - 2))"
            fill="none"
            stroke="#FFFFFF"
            stroke-width="2"
        />

        <!-- Particle -->
        <circle
            cx="$particle_x"
            cy="$particle_y"
            r="$particle_radius"
            fill="$particle_colour"
        />
    </svg>
</body>
</html>
EOF

echo "PhySim renderer generated: $output"
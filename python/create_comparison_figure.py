from PIL import Image, ImageDraw, ImageFont
from pathlib import Path

# Project paths
project_dir = Path(__file__).resolve().parent.parent
image_dir = project_dir / "data" / "images"

# Images to include
images = [
    ("Original Image", "flower_8x8.png"),
    ("Received - No Error", "reconstructed_no_error.png"),
    ("Received - Uncorrected", "reconstructed_uncorrected.png"),
    ("Received - Corrected", "reconstructed_corrected.png"),
    ("Difference - Uncorrected", "difference_uncorrected.png"),
    ("Difference - Corrected", "difference_corrected.png"),
]

# Figure settings
canvas_width = 1200
canvas_height = 850
panel_width = 360
panel_height = 370
image_size = 256

figure = Image.new(
    "RGB",
    (canvas_width, canvas_height),
    "white"
)

draw = ImageDraw.Draw(figure)
font = ImageFont.load_default()

# Main title
draw.text(
    (canvas_width // 2, 20),
    "HAMMING ERROR CORRECTION - IMAGE COMPARISON",
    fill="black",
    font=font,
    anchor="mt"
)

# Draw six image panels
for index, (title, filename) in enumerate(images):

    image_path = image_dir / filename

    if not image_path.exists():
        raise FileNotFoundError(f"Missing image: {image_path}")

    img = Image.open(image_path).convert("L")

    if img.size != (8, 8):
        raise ValueError(f"Unexpected dimensions: {filename}")

    # Enlarge image using nearest-neighbor interpolation
    img = img.resize(
        (image_size, image_size),
        Image.Resampling.NEAREST
    )

    img = img.convert("RGB")

    # Panel position
    row = index // 3
    col = index % 3

    x = 30 + col * panel_width
    y = 75 + row * panel_height

    # Panel heading
    draw.text(
        (x + panel_width // 2, y),
        title,
        fill="black",
        font=font,
        anchor="mt"
    )

    # Center image in panel
    image_x = x + (panel_width - image_size) // 2
    image_y = y + 35

    figure.paste(img, (image_x, image_y))

    # Panel border
    draw.rectangle(
        (
            image_x,
            image_y,
            image_x + image_size,
            image_y + image_size
        ),
        outline="black",
        width=2
    )

# Save figure
output_path = image_dir / "image_comparison_figure.png"
figure.save(output_path)

print("COMPARISON FIGURE CREATED SUCCESSFULLY")
print("Output:", output_path)
print("Figure dimensions:", figure.size)
print("Number of panels:", len(images))

from PIL import Image
from pathlib import Path

# Project paths
project_dir = Path(__file__).resolve().parent.parent

input_mem = project_dir / "data" / "images" / "reconstructed_image_8x8.mem"
output_image = project_dir / "data" / "images" / "reconstructed_image_8x8.png"

# Read the recovered pixel values
pixels = []

with open(input_mem, "r") as file:
    for line in file:
        value = line.strip()

        if value:
            pixels.append(int(value, 16))

# Check that exactly 64 pixels are available
if len(pixels) != 64:
    raise ValueError(
        f"Expected 64 pixels, but found {len(pixels)}"
    )

# Create an 8 x 8 grayscale image
img = Image.new("L", (8, 8))

# Insert the recovered pixel values
img.putdata(pixels)

# Save the reconstructed image
img.save(output_image)

# Display results
print("IMAGE RECONSTRUCTION SUCCESSFUL")
print("Image dimensions:", img.size)
print("Number of recovered pixels:", len(pixels))
print("Bits per pixel: 8")
print("Output image:", output_image)

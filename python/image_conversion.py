
from PIL import Image
from pathlib import Path

# Project paths
project_dir = Path(__file__).resolve().parent.parent

input_image = project_dir / "data" / "images" / "flower_cropped.png"
output_image = project_dir / "data" / "images" / "flower_8x8.png"
output_mem = project_dir / "data" / "images" / "image_8x8.mem"

# Read the input image
img = Image.open(input_image)

# Convert to 8-bit grayscale
img = img.convert("L")

# Resize to 8 x 8 pixels
img = img.resize((8, 8), Image.Resampling.LANCZOS)

# Save the 8 x 8 grayscale image
img.save(output_image)

# Extract 64 pixel values in row-major order
pixels = list(img.getdata())

# Write hexadecimal pixel values
with open(output_mem, "w") as file:
    for pixel in pixels:
        file.write(f"{pixel:02X}\n")

# Display results
print("IMAGE CONVERSION SUCCESSFUL")
print("Image dimensions:", img.size)
print("Number of pixels:", len(pixels))
print("Bits per pixel: 8")
print("Total data bits:", len(pixels) * 8)
print("Memory file:", output_mem)

print("\nHexadecimal pixel values:")
for row in range(8):
    print(" ".join(f"{pixels[row * 8 + col]:02X}" for col in range(8)))

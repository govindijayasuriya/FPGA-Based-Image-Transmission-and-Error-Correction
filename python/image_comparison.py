from PIL import Image, ImageChops
from pathlib import Path

# Project paths
project_dir = Path(__file__).resolve().parent.parent

original_path = project_dir / "data" / "images" / "flower_8x8.png"
reconstructed_path = project_dir / "data" / "images" / "reconstructed_image_8x8.png"

# Check that both images exist
if not original_path.exists():
    raise FileNotFoundError("Original image not found.")

if not reconstructed_path.exists():
    raise FileNotFoundError("Reconstructed image not found.")

# Open both images as grayscale
original = Image.open(original_path).convert("L")
reconstructed = Image.open(reconstructed_path).convert("L")

# Check image dimensions
if original.size != reconstructed.size:
    raise ValueError("Image dimensions do not match.")

# Calculate pixel differences
difference = ImageChops.difference(original, reconstructed)

difference_pixels = list(difference.getdata())

total_difference = sum(difference_pixels)
max_difference = max(difference_pixels)
different_pixels = sum(1 for value in difference_pixels if value != 0)

# Calculate mean absolute error
mae = total_difference / len(difference_pixels)

# Save difference image
difference_path = project_dir / "data" / "images" / "image_difference.png"
difference.save(difference_path)

# Display results
print("IMAGE COMPARISON RESULTS")
print("------------------------")
print("Image dimensions:", original.size)
print("Total pixels:", len(difference_pixels))
print("Different pixels:", different_pixels)
print("Total absolute difference:", total_difference)
print("Maximum pixel difference:", max_difference)
print("Mean absolute error:", round(mae, 2))

if different_pixels == 0:
    print("RESULT: Images are identical.")
else:
    print("RESULT: Images are different.")

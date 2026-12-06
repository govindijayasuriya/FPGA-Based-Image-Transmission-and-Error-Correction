from PIL import Image, ImageChops
from pathlib import Path
import math

# Project paths
project_dir = Path(__file__).resolve().parent.parent
image_dir = project_dir / "data" / "images"

# Original image
original_path = image_dir / "flower_8x8.png"
original = Image.open(original_path).convert("L")

# Reconstructed images
images = {
    "No Error": "reconstructed_no_error.png",
    "Uncorrected": "reconstructed_uncorrected.png",
    "Corrected": "reconstructed_corrected.png"
}

print("IMAGE QUALITY COMPARISON")
print("=" * 65)

for label, filename in images.items():

    image_path = image_dir / filename

    if not image_path.exists():
        raise FileNotFoundError(f"Image not found: {image_path}")

    reconstructed = Image.open(image_path).convert("L")

    if reconstructed.size != original.size:
        raise ValueError(f"Dimension mismatch: {filename}")

    # Get pixel values
    original_pixels = list(original.get_flattened_data())
    reconstructed_pixels = list(reconstructed.get_flattened_data())

    total_pixels = len(original_pixels)

    # Calculate pixel recovery accuracy
    matching_pixels = sum(
        1 for a, b in zip(original_pixels, reconstructed_pixels)
        if a == b
    )

    accuracy = (matching_pixels / total_pixels) * 100

    # Calculate squared errors
    squared_errors = [
        (a - b) ** 2
        for a, b in zip(original_pixels, reconstructed_pixels)
    ]

    mse = sum(squared_errors) / total_pixels

    # Calculate PSNR
    if mse == 0:
        psnr = float("inf")
    else:
        psnr = 10 * math.log10((255 ** 2) / mse)

    # Generate difference image
    difference = ImageChops.difference(original, reconstructed)

    difference_path = image_dir / f"difference_{label.lower().replace(' ', '_')}.png"
    difference.save(difference_path)

    # Display results
    print(f"\n{label}")
    print("-" * 40)
    print(f"Matching pixels: {matching_pixels}/{total_pixels}")
    print(f"Pixel recovery accuracy: {accuracy:.2f}%")
    print(f"MSE: {mse:.2f}")

    if math.isinf(psnr):
        print("PSNR: Infinity (identical images)")
    else:
        print(f"PSNR: {psnr:.2f} dB")

print("\n" + "=" * 65)
print("IMAGE COMPARISON COMPLETED")

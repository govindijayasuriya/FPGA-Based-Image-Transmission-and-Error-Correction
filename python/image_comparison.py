from PIL import Image, ImageChops
from pathlib import Path
import math
import csv
import matplotlib.pyplot as plt

# Project paths
project_dir = Path(__file__).resolve().parent.parent
image_dir = project_dir / "data" / "images"

# Output paths
csv_path = image_dir / "image_quality_results.csv"

# Original image
original_path = image_dir / "flower_8x8.png"
original = Image.open(original_path).convert("L")

# Reconstructed images
images = {
    "No Error": "reconstructed_no_error.png",
    "Uncorrected": "reconstructed_uncorrected.png",
    "Corrected": "reconstructed_corrected.png"
}

# Store all numerical results
results = []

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

    # Calculate absolute errors
    absolute_errors = [
        abs(a - b)
        for a, b in zip(original_pixels, reconstructed_pixels)
    ]

    # Calculate squared errors
    squared_errors = [
        (a - b) ** 2
        for a, b in zip(original_pixels, reconstructed_pixels)
    ]

    # Pixel recovery accuracy
    matching_pixels = sum(
        1 for a, b in zip(original_pixels, reconstructed_pixels)
        if a == b
    )

    accuracy = (matching_pixels / total_pixels) * 100

    # Calculate MAE, MSE and RMSE
    mae = sum(absolute_errors) / total_pixels
    mse = sum(squared_errors) / total_pixels
    rmse = math.sqrt(mse)

    # Calculate PSNR
    if mse == 0:
        psnr = float("inf")
    else:
        psnr = 10 * math.log10((255 ** 2) / mse)

    # Generate difference image
    difference = ImageChops.difference(original, reconstructed)

    difference_path = image_dir / (
        f"difference_{label.lower().replace(' ', '_')}.png"
    )
    difference.save(difference_path)

    # Save results
    results.append({
        "Scenario": label,
        "Matching Pixels": matching_pixels,
        "Total Pixels": total_pixels,
        "Pixel Recovery Accuracy (%)": accuracy,
        "MAE": mae,
        "MSE": mse,
        "RMSE": rmse,
        "PSNR (dB)": "Infinity" if math.isinf(psnr) else psnr
    })

    # Display results
    print(f"\n{label}")
    print("-" * 40)
    print(f"Matching pixels: {matching_pixels}/{total_pixels}")
    print(f"Pixel recovery accuracy: {accuracy:.2f}%")
    print(f"MAE: {mae:.2f}")
    print(f"MSE: {mse:.2f}")
    print(f"RMSE: {rmse:.2f}")

    if math.isinf(psnr):
        print("PSNR: Infinity (identical images)")
    else:
        print(f"PSNR: {psnr:.2f} dB")

# Export results to CSV
with open(csv_path, "w", newline="") as csvfile:
    fieldnames = results[0].keys()
    writer = csv.DictWriter(csvfile, fieldnames=fieldnames)
    writer.writeheader()
    writer.writerows(results)

print(f"\nCSV results saved: {csv_path}")

# Prepare graph data
labels = [r["Scenario"] for r in results]
accuracy_values = [r["Pixel Recovery Accuracy (%)"] for r in results]
mse_values = [r["MSE"] for r in results]
psnr_values = [
    float("nan") if r["PSNR (dB)"] == "Infinity"
    else r["PSNR (dB)"]
    for r in results
]

# Graph 1: Pixel Recovery Accuracy
plt.figure(figsize=(8, 5))
bars = plt.bar(labels, accuracy_values)
plt.title("Pixel Recovery Accuracy Comparison")
plt.xlabel("Transmission Scenario")
plt.ylabel("Accuracy (%)")
plt.ylim(0, 110)
plt.grid(axis="y", alpha=0.3)

for bar, value in zip(bars, accuracy_values):
    plt.text(
        bar.get_x() + bar.get_width() / 2,
        bar.get_height() + 2,
        f"{value:.2f}%",
        ha="center"
    )

plt.tight_layout()
plt.savefig(image_dir / "accuracy_comparison.png", dpi=300)
plt.close()

# Graph 2: Mean Squared Error
plt.figure(figsize=(8, 5))
bars = plt.bar(labels, mse_values)
plt.title("Mean Squared Error Comparison")
plt.xlabel("Transmission Scenario")
plt.ylabel("MSE")
plt.grid(axis="y", alpha=0.3)

for bar, value in zip(bars, mse_values):
    plt.text(
        bar.get_x() + bar.get_width() / 2,
        bar.get_height(),
        f"{value:.2f}",
        ha="center",
        va="bottom"
    )

plt.tight_layout()
plt.savefig(image_dir / "mse_comparison.png", dpi=300)
plt.close()

# Graph 3: PSNR
# Infinite PSNR is represented by a capped bar and an infinity label.
finite_psnr = [
    value for value in psnr_values if math.isfinite(value)
]

psnr_cap = max(finite_psnr, default=0) + 5

plot_psnr = [
    psnr_cap if not math.isfinite(value) else value
    for value in psnr_values
]

plt.figure(figsize=(8, 5))
bars = plt.bar(labels, plot_psnr)
plt.title("Peak Signal-to-Noise Ratio Comparison")
plt.xlabel("Transmission Scenario")
plt.ylabel("PSNR (dB)")
plt.grid(axis="y", alpha=0.3)

for bar, original_value in zip(bars, psnr_values):
    if math.isinf(original_value):
        text = "Infinity"
    else:
        text = f"{original_value:.2f} dB"

    plt.text(
        bar.get_x() + bar.get_width() / 2,
        bar.get_height(),
        text,
        ha="center",
        va="bottom"
    )

plt.tight_layout()
plt.savefig(image_dir / "psnr_comparison.png", dpi=300)
plt.close()

print("\nGRAPHS GENERATED SUCCESSFULLY")
print("- accuracy_comparison.png")
print("- mse_comparison.png")
print("- psnr_comparison.png")

print("\n" + "=" * 65)
print("IMAGE QUALITY ANALYSIS COMPLETED SUCCESSFULLY")

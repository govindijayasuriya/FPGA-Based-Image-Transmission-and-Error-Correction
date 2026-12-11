from PIL import Image
from pathlib import Path

# Project paths
project_dir = Path(__file__).resolve().parent.parent

simulation_dir = project_dir / "data" / "images" / "simulation_outputs"
output_dir = project_dir / "data" / "images"

# Simulation input and output files
files = {
    "received_no_error.mem": "reconstructed_no_error.png",
    "received_uncorrected.mem": "reconstructed_uncorrected.png",
    "received_corrected.mem": "reconstructed_corrected.png"
}

for input_name, output_name in files.items():

    input_mem = simulation_dir / input_name
    output_image = output_dir / output_name

    pixels = []

    # Read pixel values
    with open(input_mem, "r") as file:
        for line in file:
            value = line.strip()

            if value:
                pixel = int(value, 16)

                if not 0 <= pixel <= 255:
                    raise ValueError(f"Invalid pixel value: {value}")

                pixels.append(pixel)

    # Validate pixel count
    if len(pixels) != 64:
        raise ValueError(
            f"{input_name}: Expected 64 pixels, found {len(pixels)}"
        )

    # Reconstruct 8x8 grayscale image
    img = Image.new("L", (8, 8))
    img.putdata(pixels)
    img.save(output_image)

    print(f"Reconstructed: {output_name}")
    print(f"Pixels: {len(pixels)}")
    print("-" * 35)

print("ALL IMAGE RECONSTRUCTIONS SUCCESSFUL")

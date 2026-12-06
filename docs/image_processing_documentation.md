# Image Processing and Result Analysis

## 1. Introduction

This section describes the Python-based image processing and result analysis performed for the FPGA Hamming Encoder and Decoder project.

The objective was to convert an input image into pixel data, process the received simulation outputs, reconstruct the images, and evaluate the effectiveness of error correction.

Python, the Pillow library and Matplotlib were used for image conversion, reconstruction, comparison, numerical analysis and visualization.

## 2. Software and Tools

- Python 3.12.10
- Pillow 13.0.0
- Matplotlib 3.11.2
- Visual Studio Code / Python scripts
- Xilinx Vivado simulation outputs
- PowerShell

## 3. Original Image Conversion

The original image was converted into an 8 × 8 grayscale image.

Each pixel was represented using 8 bits, giving 256 possible grayscale intensity values (0–255).

Image specifications:

| Parameter | Value |
|---|---|
| Image dimensions | 8 × 8 |
| Total pixels | 64 |
| Bits per pixel | 8 |
| Total image data | 512 bits |
| Pixel format | 8-bit grayscale |

The pixel values were converted into hexadecimal format and saved in:

`data/images/image_8x8.mem`

This memory file was used as the original image reference.

## 4. Image Reconstruction

The Python reconstruction script reads the simulation output memory files and converts the hexadecimal pixel values back into grayscale images.

Three simulation outputs were reconstructed:

1. `received_no_error.mem`
2. `received_uncorrected.mem`
3. `received_corrected.mem`

The reconstructed images were saved as:

- `reconstructed_no_error.png`
- `reconstructed_uncorrected.png`
- `reconstructed_corrected.png`

Each reconstructed image contains 64 pixels arranged in an 8 × 8 grayscale format.

## 5. Image Comparison and Evaluation

The reconstructed images were compared with the original 8 × 8 grayscale image.

Five evaluation metrics were calculated to assess the quality of the reconstructed images: Pixel Recovery Accuracy, Mean Absolute Error (MAE), Mean Squared Error (MSE), Root Mean Squared Error (RMSE), and Peak Signal-to-Noise Ratio (PSNR).

### 5.1 Pixel Recovery Accuracy

Pixel recovery accuracy measures the percentage of pixels whose reconstructed intensity values exactly match the original values.

Formula:

Accuracy (%) = (Number of matching pixels / Total number of pixels) × 100

A higher percentage indicates better pixel recovery.

### 5.2 Mean Absolute Error (MAE)

Mean Absolute Error measures the average absolute difference between the original and reconstructed pixel values.

Formula:

MAE = (1/N) × Σ|Iᵢ − Rᵢ|

Where:

- N = Total number of pixels
- Iᵢ = Original pixel intensity
- Rᵢ = Reconstructed pixel intensity

A lower MAE indicates a smaller average pixel difference. An MAE of zero means the images are identical.

### 5.3 Mean Squared Error (MSE)

MSE measures the average squared difference between original and reconstructed pixel values.

Formula:

MSE = (1/N) × Σ(Iᵢ − Rᵢ)²

Where:

- N = Total number of pixels
- Iᵢ = Original pixel intensity
- Rᵢ = Reconstructed pixel intensity

A lower MSE indicates a smaller difference between the images.

### 5.4 Root Mean Squared Error (RMSE)

Root Mean Squared Error is the square root of the Mean Squared Error.

Formula:

RMSE = √MSE

RMSE represents the error in the same intensity units as the original pixel values. A lower RMSE indicates better reconstruction quality.

### 5.5 Peak Signal-to-Noise Ratio (PSNR)

PSNR measures image reconstruction quality in decibels (dB).

Formula:

PSNR = 10 × log₁₀(MAX² / MSE)

For an 8-bit grayscale image, MAX = 255.

When MSE is zero, PSNR is infinite because the reconstructed image is identical to the original. This is mathematically expected because division by zero occurs in the PSNR formula.

## 6. Experimental Results

The following results were obtained from the Python image comparison script.

| Evaluation Metric | No Error | Uncorrected | Corrected |
|---|---:|---:|---:|
| Matching pixels | 64/64 | 0/64 | 64/64 |
| Pixel recovery accuracy | 100% | 0% | 100% |
| MAE | 0.00 | 32.00 | 0.00 |
| MSE | 0.00 | 1024.00 | 0.00 |
| RMSE | 0.00 | 32.00 | 0.00 |
| PSNR | Infinity | 18.03 dB | Infinity |

### 6.1 No-Error Transmission

The received image without injected errors matched the original image.

- Matching pixels: 64 out of 64
- Pixel recovery accuracy: 100%
- MAE: 0
- MSE: 0
- RMSE: 0
- PSNR: Infinity

This confirms that the image data was reconstructed correctly in the no-error case.

### 6.2 Uncorrected Transmission

The uncorrected received image showed differences from the original image.

The simulation output contained a bit-flipping error corresponding to bit 5 (mask 0x20) in each pixel.

Consequently, all 64 pixel values differed from their original values.

- Matching pixels: 0 out of 64
- Pixel recovery accuracy: 0%
- MAE: 32
- MSE: 1024
- RMSE: 32
- PSNR: 18.03 dB

This demonstrates the effect of the injected errors on the transmitted image.

### 6.3 Corrected Transmission

After error correction, the reconstructed image matched the original image exactly.

- Matching pixels: 64 out of 64
- Pixel recovery accuracy: 100%
- MAE: 0
- MSE: 0
- RMSE: 0
- PSNR: Infinity

This demonstrates successful recovery of the original pixel values for the tested error pattern.

### 6.4 Result Analysis

The no-error and corrected transmission cases produced identical results, with all 64 pixels matching the original image.

In the uncorrected case, every pixel differed from its original value by 32 due to the injected bit-flipping error. This resulted in an MAE of 32, MSE of 1024 and RMSE of 32.

The corrected output restored all pixel values in this experiment. Therefore, the error correction process successfully recovered the original 8 × 8 image for the tested error pattern.

These results apply to the tested image and simulated error pattern. They do not establish performance for every possible image or error pattern.

## 7. Visual Comparison

The comparison figure contains six panels:

1. Original Image
2. Received Image – No Error
3. Received Image – Uncorrected
4. Received Image – Corrected
5. Difference Image – Uncorrected
6. Difference Image – Corrected

The difference images were generated using pixel-wise image subtraction.

The uncorrected difference image shows the pixel differences caused by the injected errors. The corrected difference image is completely black, indicating zero pixel differences.

**Figure 1: Hamming Error Correction – Image Comparison**

![Hamming Error Correction Image Comparison](../data/images/image_comparison_figure.png)

### 7.1 Image Quality Comparison Graphs

Three additional graphs were generated using Matplotlib to visualize the numerical image quality results.

**Figure 2: Pixel Recovery Accuracy Comparison**

![Pixel Recovery Accuracy](../data/images/accuracy_comparison.png)

This graph shows that both the no-error and corrected transmissions achieved 100% pixel recovery accuracy, while the uncorrected transmission achieved 0%.

**Figure 3: Mean Squared Error Comparison**

![MSE Comparison](../data/images/mse_comparison.png)

The uncorrected transmission produced an MSE of 1024, while the no-error and corrected transmissions produced an MSE of zero.

**Figure 4: Peak Signal-to-Noise Ratio Comparison**

![PSNR Comparison](../data/images/psnr_comparison.png)

The uncorrected transmission achieved approximately 18.03 dB PSNR. The no-error and corrected images have infinite PSNR because their MSE is zero.

For visualization only, infinite PSNR values are represented using capped bar heights and labelled as Infinity in the graph. These capped heights are not actual PSNR measurements. The actual infinite values are preserved in the CSV results.

## 8. CSV Result Export

All numerical image quality results were exported into a CSV file for record keeping and further analysis.

Output file:

`data/images/image_quality_results.csv`

The CSV contains the following information:

- Scenario
- Matching Pixels
- Total Pixels
- Pixel Recovery Accuracy (%)
- MAE
- MSE
- RMSE
- PSNR (dB)

The exported results are:

| Scenario | Accuracy | MAE | MSE | RMSE | PSNR |
|---|---:|---:|---:|---:|---:|
| No Error | 100% | 0 | 0 | 0 | Infinity |
| Uncorrected | 0% | 32 | 1024 | 32 | 18.03 dB |
| Corrected | 100% | 0 | 0 | 0 | Infinity |

The CSV stores infinite PSNR values as `Infinity`, preserving the actual numerical result rather than replacing it with an arbitrary finite value.

## 9. Python Implementation Files

The following Python scripts and output files were developed:

| File | Purpose |
|---|---|
| `python/image_conversion.py` | Converts the original image into hexadecimal pixel memory data |
| `python/image_reconstruction.py` | Reconstructs images from simulation output memory files |
| `python/image_comparison.py` | Calculates pixel recovery accuracy, MAE, MSE, RMSE and PSNR; exports CSV results and generates comparison graphs |
| `python/create_comparison_figure.py` | Generates the six-panel comparison figure |
| `data/images/image_quality_results.csv` | Stores all numerical image quality results |
| `data/images/accuracy_comparison.png` | Compares pixel recovery accuracy |
| `data/images/mse_comparison.png` | Compares Mean Squared Error |
| `data/images/psnr_comparison.png` | Compares Peak Signal-to-Noise Ratio |

## 10. Conclusion

The Python image processing and result analysis successfully demonstrated the effect of error injection and error correction on image transmission.

The no-error and corrected images achieved 100% pixel recovery accuracy, with MAE, MSE and RMSE values of zero and infinite PSNR.

The uncorrected image achieved 0% exact pixel recovery accuracy for the tested error pattern, with an MAE of 32, MSE of 1024, RMSE of 32 and PSNR of approximately 18.03 dB.

The results confirm that the integrated system successfully restored all 64 original pixel values in this experiment.

The numerical results were exported into a CSV file, and comparison graphs were generated to provide a visual representation of the image quality measurements.

These results apply to the tested 8 × 8 image and the particular simulated error pattern; they do not establish performance for every possible image or error pattern.
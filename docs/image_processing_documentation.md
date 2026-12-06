\# Image Processing and Result Analysis



\## 1. Introduction



This section describes the Python-based image processing and result analysis performed for the FPGA Hamming Encoder and Decoder project.



The objective was to convert an input image into pixel data, process the received simulation outputs, reconstruct the images, and evaluate the effectiveness of error correction.



Python and the Pillow library were used for image conversion, reconstruction, comparison, and visualization.



\## 2. Software and Tools



\- Python 3.12.10

\- Pillow 13.0.0

\- Visual Studio Code / Python scripts

\- Xilinx Vivado simulation outputs

\- PowerShell



\## 3. Original Image Conversion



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



`data/images/image\_8x8.mem`



This memory file was used as the original image reference.



\## 4. Image Reconstruction



The Python reconstruction script reads the simulation output memory files and converts the hexadecimal pixel values back into grayscale images.



Three simulation outputs were reconstructed:



1\. `received\_no\_error.mem`

2\. `received\_uncorrected.mem`

3\. `received\_corrected.mem`



The reconstructed images were saved as:



\- `reconstructed\_no\_error.png`

\- `reconstructed\_uncorrected.png`

\- `reconstructed\_corrected.png`



Each reconstructed image contains 64 pixels arranged in an 8 × 8 grayscale format.



\## 5. Image Comparison and Evaluation



The reconstructed images were compared with the original 8 × 8 grayscale image.



Three evaluation metrics were calculated.



\### 5.1 Pixel Recovery Accuracy



Pixel recovery accuracy measures the percentage of pixels whose reconstructed intensity values exactly match the original values.



Formula:



Accuracy (%) = (Number of matching pixels / Total number of pixels) × 100



\### 5.2 Mean Squared Error (MSE)



MSE measures the average squared difference between original and reconstructed pixel values.



Formula:



MSE = (1/N) × Σ(Iᵢ − Rᵢ)²



Where:



\- N = Total number of pixels

\- Iᵢ = Original pixel intensity

\- Rᵢ = Reconstructed pixel intensity



A lower MSE indicates a smaller difference between the images.



\### 5.3 Peak Signal-to-Noise Ratio (PSNR)



PSNR measures image reconstruction quality in decibels.



Formula:



PSNR = 10 × log₁₀(MAX² / MSE)



For an 8-bit grayscale image, MAX = 255.



When MSE is zero, PSNR is infinite because the reconstructed image is identical to the original.



\## 6. Experimental Results



The following results were obtained from the Python image comparison script.



| Evaluation Metric | No Error | Uncorrected | Corrected |

|---|---:|---:|---:|

| Matching pixels | 64/64 | 0/64 | 64/64 |

| Pixel recovery accuracy | 100% | 0% | 100% |

| MSE | 0.00 | 1024.00 | 0.00 |

| PSNR | Infinity | 18.03 dB | Infinity |



\### 6.1 No-Error Transmission



The received image without injected errors matched the original image.



\- Matching pixels: 64 out of 64

\- Pixel recovery accuracy: 100%

\- MSE: 0

\- PSNR: Infinity



This confirms that the image data was reconstructed correctly in the no-error case.



\### 6.2 Uncorrected Transmission



The uncorrected received image showed differences from the original image.



The simulation output contained a bit-flipping error corresponding to bit 5 (mask 0x20) in each pixel.



Consequently, all 64 pixel values differed from their original values.



\- Matching pixels: 0 out of 64

\- Pixel recovery accuracy: 0%

\- MSE: 1024

\- PSNR: 18.03 dB



This demonstrates the effect of the injected errors on the transmitted image.



\### 6.3 Corrected Transmission



After error correction, the reconstructed image matched the original image exactly.



\- Matching pixels: 64 out of 64

\- Pixel recovery accuracy: 100%

\- MSE: 0

\- PSNR: Infinity



This demonstrates successful recovery of the original pixel values for the tested error pattern.



\## 7. Visual Comparison



The comparison figure contains six panels:



1\. Original Image

2\. Received Image – No Error

3\. Received Image – Uncorrected

4\. Received Image – Corrected

5\. Difference Image – Uncorrected

6\. Difference Image – Corrected



The difference images were generated using pixel-wise image subtraction.



The uncorrected difference image shows the pixel differences caused by the injected errors. The corrected difference image is completely black, indicating zero pixel differences.



\*\*Figure 1: Hamming Error Correction – Image Comparison\*\*



![Hamming Error Correction Image Comparison](../data/images/image_comparison_figure.png)


\## 8. Python Implementation Files



The following Python scripts were developed:



| Script | Purpose |

|---|---|

| `python/image\_conversion.py` | Converts the original image into hexadecimal pixel memory data |

| `python/image\_reconstruction.py` | Reconstructs images from simulation output memory files |

| `python/image\_comparison.py` | Calculates accuracy, MSE and PSNR |

| `python/create\_comparison\_figure.py` | Generates the six-panel comparison figure |



\## 9. Conclusion



The Python image processing and result analysis successfully demonstrated the effect of error injection and error correction on image transmission.



The no-error and corrected images achieved 100% pixel recovery accuracy, with an MSE of zero. The uncorrected image achieved 0% exact pixel recovery accuracy for the tested error pattern.



The results confirm that the integrated system successfully restored all 64 original pixel values in this experiment.



These results apply to the tested 8 × 8 image and the particular simulated error pattern; they do not establish performance for every possible image or error pattern.



